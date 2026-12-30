--!native
--!optimize 2
-- Fluere: fast, strictly typed, fine-grained reactive state graph for Roblox
-- and Luau. https://github.com/struere/fluere (MIT)
--
-- Design & guarantees:
--   * Glitch-free push-pull propagation (Clean / Check / Dirty state machine
--     with per-dependency version stamps and early cutoff on equal values).
--   * Dynamic dependency tracking with positional O(1) steady-state fast path
--     and automatic unlinking when conditional branches change.
--   * Adaptive O(1) subscriber indexing for high fan-out nodes (>= 16 subs)
--     with zero hash overhead on small nodes.
--   * Iterative propagation and dependency checks: updating a settled chain
--     uses constant stack however deep it is (first evaluation still nests,
--     because each computed's function calls the next).
--   * Computed errors are cached like values and re-thrown to every reader
--     until a dependency changes, so readers may catch them and fall back.
--   * Cycle detection in computeds without corrupting graph or tracking state.
--   * Runaway effect loop detection with bounded flush passes.
--   * Error isolation in effects and cleanups (warns with full traceback;
--     sibling effects and remaining cleanups always run).
--   * :Destroy() unlinks graph edges and drops callbacks (sources and computeds
--     keep their last value readable); Purgare-compatible handles throughout.

local Fluere = {}
Fluere.VERSION = "0.1.2"

local hasDebugTraceback = type(debug) == "table" and type(debug.traceback) == "function"
local warnFn: (...any) -> () = if type(warn) == "function" then warn else print

local function errorHandler(err: any): string
	if hasDebugTraceback then
		return debug.traceback(tostring(err), 2)
	end
	return tostring(err)
end

-- Node kind tags.
local KIND_SOURCE = 1
local KIND_COMPUTED = 2
local KIND_EFFECT = 3
local KIND_SCOPE = 4

-- Bitmask flags shared across reactive nodes.
local FLAG_CLEAN = 0
local FLAG_CHECK = 1
local FLAG_DIRTY = 2
local FLAG_EVALUATING = 4
local FLAG_DESTROYED = 8
local FLAG_QUEUED = 16
local FLAG_ERROR = 32

local STATE_MASK = 3 -- FLAG_CHECK | FLAG_DIRTY

local SUB_INDEX_THRESHOLD = 16
local SCOPE_COMPACT_MIN_DEAD = 16
local MAX_FLUSH_PASSES = 100
-- Luau allows about 200 nested pcalls; stop with a clear error well before that.
local MAX_NESTING = 150

-- Active tracking & ownership context (stack-saved across nested calls).
local activeSub: any = nil
local activeTrackIndex = 0
local activeSeen: { [any]: number }? = nil
local activeOwner: any = nil

-- Batching and double-buffered effect flush queues.
local batchDepth = 0
local nesting = 0
local flushing = false
local queueA: { any } = table.create(16)
local queueB: { any } = table.create(16)
local pendingQueue: { any } = queueA
local pendingLen = 0

-- Reusable iterative stack for downstream dirty/check propagation.
local propStack: { any } = table.create(64)

-- Reusable stack for iterative upstream dependency checks. Nested checks push
-- above the frames already in use.
local checkStack: { any } = table.create(64)
local checkCursor: { number } = table.create(64)
local checkTop = 0

-- Forward declarations.
local detachFromScope: (scope: any, child: any) -> ()

-- Subscriber list management on producers (Source / Computed).
local function addSub(producer: any, sub: any)
	local subs = producer._subs
	if not subs then
		subs = table.create(4)
		producer._subs = subs
	end
	local len = producer._subsCount + 1
	subs[len] = sub
	producer._subsCount = len

	local index = producer._subIndex
	if index then
		index[sub] = len
	elseif len >= SUB_INDEX_THRESHOLD then
		local map: { [any]: number } = {}
		for i = 1, len do
			map[subs[i]] = i
		end
		producer._subIndex = map
	end
end

local function removeSub(producer: any, sub: any)
	local subs = producer._subs
	if not subs then
		return
	end
	local len = producer._subsCount
	if len == 0 then
		return
	end

	local index = producer._subIndex
	local slot: number? = nil
	if index then
		slot = index[sub]
		if slot == nil then
			return
		end
		index[sub] = nil
	else
		for i = 1, len do
			if subs[i] == sub then
				slot = i
				break
			end
		end
		if slot == nil then
			return
		end
	end

	if slot < len then
		local last = subs[len]
		subs[slot] = last
		if index then
			index[last] = slot
		end
	end
	subs[len] = nil
	producer._subsCount = len - 1
end

-- Removes `producer` from `sub._deps` when `producer:Destroy()` is called.
local function removeDep(sub: any, producer: any)
	local deps = sub._deps
	if not deps then
		return
	end
	local len = sub._depsLen
	if len == 0 then
		return
	end
	local depVers = sub._depVers
	-- Moving the last dependency into the gap would hide it from a check that has
	-- already passed this slot. An effect has no flag for being checked, so it
	-- always keeps the gap; its next run closes it.
	local evaluating = sub._kind == KIND_EFFECT or bit32.band(sub._flags, FLAG_EVALUATING) ~= 0
	for i = 1, len do
		if deps[i] == producer then
			if evaluating then
				deps[i] = false
				depVers[i] = 0
				sub._hasDeadDep = true
			else
				if i < len then
					deps[i] = deps[len]
					depVers[i] = depVers[len]
				end
				deps[len] = nil
				depVers[len] = nil
				sub._depsLen = len - 1
			end
			return
		end
	end
end

local function unlinkAllDeps(sub: any)
	local deps = sub._deps
	if not deps then
		return
	end
	local len = sub._depsLen
	local depVers = sub._depVers
	for i = 1, len do
		local dep = deps[i]
		deps[i] = nil
		depVers[i] = nil
		if dep then
			removeSub(dep, sub)
		end
	end
	sub._deps = false
	sub._depVers = false
	sub._depsLen = 0
	sub._hasDeadDep = false
end

local function unlinkAllSubs(producer: any)
	local subs = producer._subs
	if not subs then
		return
	end
	local len = producer._subsCount
	producer._subs = false
	producer._subsCount = 0
	producer._subIndex = false
	for i = 1, len do
		local sub = subs[i]
		subs[i] = nil
		if sub then
			removeDep(sub, producer)
		end
	end
end

-- Records a dependency read on the currently active subscriber.
-- Returns the slot index in `activeSub._deps` (or 0 if ignored).
local function trackDep(producer: any): number
	local sub = activeSub
	if bit32.band(sub._flags, FLAG_DESTROYED) ~= 0 then
		return 0
	end

	local deps = sub._deps
	local depVers = sub._depVers
	if not deps then
		deps = table.create(4)
		depVers = table.create(4)
		sub._deps = deps
		sub._depVers = depVers
	end

	local idx = activeTrackIndex + 1
	local depsLen = sub._depsLen

	-- Positional fast path: same dependency in the same order as last run.
	if idx <= depsLen and deps[idx] == producer then
		depVers[idx] = producer._version
		activeTrackIndex = idx
		if activeSeen ~= nil then
			activeSeen[producer] = idx
		end
		return idx
	end

	-- Duplicate read check within the current pass.
	if activeTrackIndex > 0 then
		if activeSeen ~= nil then
			local existing = activeSeen[producer]
			if existing ~= nil then
				return existing
			end
		elseif activeTrackIndex <= 16 then
			for i = 1, activeTrackIndex do
				if deps[i] == producer then
					return i
				end
			end
		else
			local seen: { [any]: number } = {}
			for i = 1, activeTrackIndex do
				local d = deps[i]
				if d then
					seen[d] = i
				end
			end
			activeSeen = seen
			local existing = seen[producer]
			if existing ~= nil then
				return existing
			end
		end
	end

	-- Check if already subscribed at a later slot from the previous run (reordered).
	for j = idx + 1, depsLen do
		if deps[j] == producer then
			deps[j] = deps[idx]
			depVers[j] = depVers[idx]
			deps[idx] = producer
			depVers[idx] = producer._version
			activeTrackIndex = idx
			if activeSeen ~= nil then
				activeSeen[producer] = idx
			end
			return idx
		end
	end

	-- New dependency: displace any remaining old dep at `idx` to the tail.
	if idx <= depsLen then
		local tail = depsLen + 1
		deps[tail] = deps[idx]
		depVers[tail] = depVers[idx]
		sub._depsLen = tail
	else
		sub._depsLen = idx
	end
	deps[idx] = producer
	depVers[idx] = producer._version
	activeTrackIndex = idx
	if activeSeen ~= nil then
		activeSeen[producer] = idx
	end
	addSub(producer, sub)
	return idx
end

local function endTrack(sub: any, prevSub: any, prevIdx: number, prevSeen: { [any]: number }?)
	if bit32.band(sub._flags, FLAG_DESTROYED) ~= 0 then
		unlinkAllDeps(sub)
		activeSub = prevSub
		activeTrackIndex = prevIdx
		activeSeen = prevSeen
		return
	end

	local kept = activeTrackIndex
	local depsLen = sub._depsLen
	local deps = sub._deps
	local depVers = sub._depVers
	if deps then
		if kept < depsLen then
			for i = kept + 1, depsLen do
				local oldDep = deps[i]
				deps[i] = nil
				depVers[i] = nil
				if oldDep then
					removeSub(oldDep, sub)
				end
			end
			depsLen = kept
			sub._depsLen = kept
		end
		if sub._hasDeadDep then
			local write = 0
			for i = 1, depsLen do
				local d = deps[i]
				if d then
					write += 1
					if write ~= i then
						deps[write] = d
						depVers[write] = depVers[i]
					end
				end
			end
			for i = write + 1, depsLen do
				deps[i] = nil
				depVers[i] = nil
			end
			sub._depsLen = write
			sub._hasDeadDep = false
		end
	end

	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
end

-- Queues `eff` for the next flush pass. Testing QUEUED rather than the dirty
-- state lets an effect dropped by the runaway guard wake again later.
local function schedule(eff: any, flags: number)
	if bit32.band(flags, FLAG_QUEUED) == 0 then
		eff._flags = bit32.bor(flags, FLAG_QUEUED)
		pendingLen += 1
		pendingQueue[pendingLen] = eff
	else
		eff._flags = flags
	end
end

-- Iterative push phase: marks direct subscribers DIRTY, transitive ones CHECK,
-- and schedules affected Effects onto pendingQueue.
local function propagate(source: any)
	local subs = source._subs
	local subsLen = source._subsCount
	if not subs or subsLen == 0 then
		return
	end

	local top = 0
	for i = 1, subsLen do
		local sub = subs[i]
		local flags = sub._flags
		if bit32.band(flags, FLAG_DESTROYED) == 0 then
			local state = bit32.band(flags, STATE_MASK)
			local nextFlags = bit32.bor(bit32.band(flags, bit32.bnot(FLAG_CHECK)), FLAG_DIRTY)
			if sub._kind == KIND_EFFECT then
				schedule(sub, nextFlags)
			elseif state ~= FLAG_DIRTY then
				sub._flags = nextFlags
				if state == FLAG_CLEAN and sub._subsCount > 0 then
					top += 1
					propStack[top] = sub
				end
			end
		end
	end

	while top > 0 do
		local node = propStack[top]
		propStack[top] = nil
		top -= 1

		local childSubs = node._subs
		local childLen = node._subsCount
		for i = 1, childLen do
			local sub = childSubs[i]
			local flags = sub._flags
			if bit32.band(flags, FLAG_DESTROYED) == 0 then
				local clean = bit32.band(flags, STATE_MASK) == FLAG_CLEAN
				if sub._kind == KIND_EFFECT then
					schedule(sub, if clean then bit32.bor(flags, FLAG_CHECK) else flags)
				elseif clean then
					sub._flags = bit32.bor(flags, FLAG_CHECK)
					if sub._subsCount > 0 then
						top += 1
						propStack[top] = sub
					end
				end
			end
		end
	end
end

-- Evaluates a computed and stores its value or error. Never throws.
local function evaluate(node: any)
	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen
	local prevOwner = activeOwner
	local prevDepth = batchDepth

	local hadError = bit32.band(node._flags, FLAG_ERROR) ~= 0
	node._flags = FLAG_EVALUATING

	activeSub = node
	activeTrackIndex = 0
	activeSeen = nil
	activeOwner = nil
	batchDepth = prevDepth + 1

	local ok, result
	if nesting >= MAX_NESTING then
		ok = false
		result = `Fluere: more than {MAX_NESTING} unread computeds nested in one read; read them as you create them`
	else
		nesting += 1
		ok, result = pcall(node._fn)
		nesting -= 1
	end

	-- Leaves tracking suspended for the equality function below.
	endTrack(node, nil, 0, nil)

	if ok then
		local prev = node._value
		local changed = true
		if node._version ~= 0 and not hadError then
			local eq = node._isEqual
			if eq then
				local eqOk, equal = pcall(eq, prev, result)
				if eqOk then
					changed = not equal
				else
					ok = false
					result = equal
				end
			else
				changed = not (prev == result or (prev ~= prev and result ~= result))
			end
		end
		if ok and changed then
			node._value = result
			node._version += 1
		end
	end

	-- Keeps DESTROYED, and any DIRTY/CHECK mark a write inside fn caused.
	local flags = bit32.band(node._flags, bit32.bnot(FLAG_EVALUATING))
	if ok then
		node._error = false
		node._flags = flags
	else
		node._error = result
		node._version += 1
		node._flags = bit32.bor(flags, FLAG_ERROR)
	end

	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
	activeOwner = prevOwner
	batchDepth = prevDepth
end

-- Brings a computed up to date, walking upstream iteratively. Never throws:
-- a failure is left on the node as FLAG_ERROR.
local function refresh(root: any)
	local rootState = bit32.band(root._flags, STATE_MASK)
	if rootState == FLAG_CLEAN then
		return
	end
	if rootState ~= FLAG_CHECK then
		evaluate(root)
		return
	end

	local base = checkTop
	checkTop = base + 1
	checkStack[checkTop] = root
	checkCursor[checkTop] = 1
	root._flags = bit32.bor(root._flags, FLAG_EVALUATING)
	-- True when the dependency under the cursor has just been brought up to date.
	local settled = false

	while checkTop > base do
		local at = checkTop
		local node = checkStack[at]
		local flags = node._flags
		local done = true

		if bit32.band(flags, FLAG_DESTROYED) == 0 then
			if bit32.band(flags, FLAG_DIRTY) ~= 0 then
				evaluate(node)
			else
				local cursor = checkCursor[at]
				local deps = node._deps
				if not deps or cursor > node._depsLen then
					-- Nothing upstream changed: early cutoff.
					node._flags = bit32.band(flags, bit32.bnot(FLAG_CHECK + FLAG_EVALUATING))
				else
					local dep = deps[cursor]
					local depFlags = if dep then dep._flags else 0
					if dep and dep._version ~= node._depVers[cursor] then
						evaluate(node)
					elseif dep and dep._kind == KIND_COMPUTED and bit32.band(depFlags, FLAG_EVALUATING) ~= 0 then
						-- A cycle: re-running raises it if the read still happens.
						evaluate(node)
					elseif
						dep
						and not settled
						and dep._kind == KIND_COMPUTED
						and bit32.band(depFlags, STATE_MASK) ~= 0
					then
						done = false
						checkTop = at + 1
						checkStack[checkTop] = dep
						checkCursor[checkTop] = 1
						dep._flags = bit32.bor(depFlags, FLAG_EVALUATING)
					else
						done = false
						settled = false
						checkCursor[at] = cursor + 1
					end
				end
			end
		end

		if done then
			checkStack[at] = nil
			checkTop = at - 1
			settled = true
		end
	end
end

-- Whether any dependency of a CHECK effect really changed.
local function effectNeedsRun(eff: any): boolean
	local i = 1
	while i <= eff._depsLen do
		local dep = eff._deps[i]
		if dep then
			if dep._kind == KIND_COMPUTED then
				refresh(dep)
			end
			local flags = eff._flags
			if bit32.band(flags, FLAG_DESTROYED) ~= 0 then
				return false
			end
			if bit32.band(flags, FLAG_DIRTY) ~= 0 or dep._version ~= eff._depVers[i] then
				return true
			end
		end
		i += 1
	end
	return false
end

-- Cleanup execution helpers (error-isolated, LIFO).
local function readMember(item: any, name: string): any
	return item[name]
end

-- A method of `item`, or nil. Engine objects throw on a missing member instead of
-- returning nil: an RBXScriptConnection has Disconnect but no Destroy.
local function methodOf(item: any, name: string): any
	local ok, method = pcall(readMember, item, name)
	return if ok and type(method) == "function" then method else nil
end

local function invokeCleanup(item: any)
	if type(item) == "function" then
		item()
	else
		local cleanup = methodOf(item, "Destroy") or methodOf(item, "Disconnect")
		if cleanup then
			cleanup(item)
		end
	end
end

local function invokeCleanupSafe(item: any)
	-- Reads made while cleaning up must not subscribe whoever triggered it, and what the
	-- cleanup creates must not belong to them.
	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen
	local prevOwner = activeOwner
	activeSub = nil
	activeTrackIndex = 0
	activeSeen = nil
	activeOwner = nil

	local ok, err
	if type(item) == "function" then
		ok, err = xpcall(item, errorHandler)
	else
		ok, err = xpcall(invokeCleanup, errorHandler, item)
	end

	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
	activeOwner = prevOwner
	if not ok then
		warnFn("Fluere cleanup error:", err)
	end
end

local function drainCleanups(list: { any })
	local i = #list
	while i >= 1 do
		local item = list[i]
		list[i] = nil
		if item then
			invokeCleanupSafe(item)
		end
		i -= 1
	end
end

local function runEffect(eff: any)
	local flags = eff._flags
	if bit32.band(flags, FLAG_DESTROYED) ~= 0 then
		return
	end

	-- Verify dependencies when only marked CHECK (allows early cutoff).
	if bit32.band(flags, FLAG_DIRTY) == 0 then
		if bit32.band(flags, FLAG_CHECK) == 0 then
			return
		end
		if not effectNeedsRun(eff) then
			eff._flags = bit32.band(eff._flags, bit32.bnot(FLAG_CHECK))
			return
		end
	end

	-- Run previous cleanups before re-executing the effect body.
	local cleanups = eff._cleanups
	if cleanups and #cleanups > 0 then
		drainCleanups(cleanups)
		if bit32.band(eff._flags, FLAG_DESTROYED) ~= 0 then
			return
		end
	end

	-- Clear dirty/check before running so self-mutations during the run can re-dirty eff.
	eff._flags = bit32.bor(bit32.band(eff._flags, bit32.bnot(STATE_MASK)), FLAG_EVALUATING)

	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen
	local prevOwner = activeOwner

	activeSub = eff
	activeTrackIndex = 0
	activeSeen = nil
	activeOwner = eff

	local ok, result = xpcall(eff._fn, errorHandler)

	endTrack(eff, prevSub, prevIdx, prevSeen)
	activeOwner = prevOwner

	eff._flags = bit32.band(eff._flags, bit32.bnot(FLAG_EVALUATING))

	if not ok then
		warnFn("Fluere effect error:", result)
		if bit32.band(eff._flags, FLAG_DESTROYED) ~= 0 then
			if eff._cleanups and #eff._cleanups > 0 then
				drainCleanups(eff._cleanups)
			end
			eff._cleanups = false
		end
		return
	end

	if bit32.band(eff._flags, FLAG_DESTROYED) ~= 0 then
		if type(result) == "function" then
			invokeCleanupSafe(result)
		end
		if eff._cleanups and #eff._cleanups > 0 then
			drainCleanups(eff._cleanups)
		end
		eff._cleanups = false
		return
	end

	if type(result) == "function" then
		local list = eff._cleanups
		if not list then
			list = table.create(2)
			eff._cleanups = list
		end
		table.insert(list, result)
	end
end

local function drainEffects(): string?
	if flushing or pendingLen == 0 then
		return nil
	end
	flushing = true
	local passes = 0
	while pendingLen > 0 do
		passes += 1
		if passes > MAX_FLUSH_PASSES then
			-- Dropped effects stay dirty, so the next change upstream runs them.
			for i = 1, pendingLen do
				local eff = pendingQueue[i]
				pendingQueue[i] = nil
				eff._flags = bit32.band(eff._flags, bit32.bnot(FLAG_QUEUED))
			end
			pendingLen = 0
			flushing = false
			return `Fluere: runaway effect loop detected (exceeded {MAX_FLUSH_PASSES} flush passes)`
		end

		local batch = pendingQueue
		local len = pendingLen
		pendingQueue = if batch == queueA then queueB else queueA
		pendingLen = 0

		for i = 1, len do
			local eff = batch[i]
			batch[i] = nil
			eff._flags = bit32.band(eff._flags, bit32.bnot(FLAG_QUEUED))
			if bit32.band(eff._flags, FLAG_DESTROYED) == 0 then
				runEffect(eff)
			end
		end
	end
	flushing = false
	return nil
end

-- Source metatable & methods.
local SourceMT = {}
SourceMT.__index = SourceMT

function SourceMT:Get(): any
	if activeSub ~= nil and self._flags == 0 then
		trackDep(self)
	end
	return self._value
end

function SourceMT:Peek(): any
	return self._value
end

-- Calls a source's equality function inside an effect or computed, which its reads must
-- not subscribe.
local function equalUntracked(eq: any, prev: any, value: any): any
	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen
	activeSub = nil
	activeTrackIndex = 0
	activeSeen = nil
	local ok, result = pcall(eq, prev, value)
	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
	if not ok then
		error(result, 0)
	end
	return result
end

-- `Source:Set` for the setter from `signal` and for Update. Returns a runaway loop's
-- message for them to raise. Set repeats the body: calling this made it 15% to 22%
-- slower under Lune.
local function write(src: any, value: any): string?
	if src._flags ~= 0 then
		return nil
	end
	local prev = src._value
	local eq = src._isEqual
	if eq then
		local same = if activeSub == nil then eq(prev, value) else equalUntracked(eq, prev, value)
		if same then
			return nil
		end
	elseif prev == value or (prev ~= prev and value ~= value) then
		return nil
	end
	src._value = value
	src._version += 1
	propagate(src)
	if batchDepth == 0 and pendingLen > 0 and not flushing then
		return drainEffects()
	end
	return nil
end

function SourceMT:Set(value: any)
	if self._flags ~= 0 then
		return
	end
	local prev = self._value
	local eq = self._isEqual
	if eq then
		local same = if activeSub == nil then eq(prev, value) else equalUntracked(eq, prev, value)
		if same then
			return
		end
	elseif prev == value or (prev ~= prev and value ~= value) then
		return
	end
	self._value = value
	self._version += 1
	propagate(self)
	if batchDepth == 0 and pendingLen > 0 and not flushing then
		local problem = drainEffects()
		if problem then
			error(problem, 2)
		end
	end
end

function SourceMT:Update(fn: (any) -> any): any
	if self._flags ~= 0 then
		return self._value
	end
	if type(fn) ~= "function" then
		error("Fluere: Source:Update expects a function", 2)
	end
	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen
	activeSub = nil
	activeTrackIndex = 0
	activeSeen = nil
	local ok, nextValue = pcall(fn, self._value)
	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
	if not ok then
		error(nextValue, 0)
	end
	local problem = write(self, nextValue)
	if problem then
		error(problem, 2)
	end
	return self._value
end

function SourceMT:Destroy()
	if self._flags ~= 0 then
		return
	end
	self._flags = FLAG_DESTROYED
	self._isEqual = false
	unlinkAllSubs(self)
end

-- Computed metatable & methods.
local ComputedMT = {}
ComputedMT.__index = ComputedMT

-- Shared slow path: brings `self` up to date, then returns or re-throws.
local function settle(self: any, slot: number): any
	refresh(self)
	-- The reader may have been destroyed while its dependency was evaluated.
	if slot ~= 0 and activeSub._depVers then
		activeSub._depVers[slot] = self._version
	end
	if batchDepth == 0 and pendingLen > 0 and not flushing then
		local problem = drainEffects()
		if problem then
			error(problem, 0)
		end
	end
	if bit32.band(self._flags, FLAG_ERROR) ~= 0 then
		error(self._error, 0)
	end
	return self._value
end

function ComputedMT:Get(): any
	local flags = self._flags
	if flags == 0 then
		if activeSub ~= nil then
			trackDep(self)
		end
		return self._value
	end
	if bit32.band(flags, FLAG_DESTROYED) ~= 0 then
		return self._value
	end
	local slot = if activeSub ~= nil then trackDep(self) else 0
	if bit32.band(flags, FLAG_EVALUATING) ~= 0 then
		-- Tracked first, so the reader wakes once the cycle is broken.
		error("Fluere: cyclic dependency detected in computed", 2)
	end
	return settle(self, slot)
end

function ComputedMT:Peek(): any
	local flags = self._flags
	if flags == 0 or bit32.band(flags, FLAG_DESTROYED) ~= 0 then
		return self._value
	end
	if bit32.band(flags, FLAG_EVALUATING) ~= 0 then
		error("Fluere: cyclic dependency detected in computed", 2)
	end
	return settle(self, 0)
end

function ComputedMT:Destroy()
	if bit32.band(self._flags, FLAG_DESTROYED) ~= 0 then
		return
	end
	self._flags = FLAG_DESTROYED
	local parent = self._parent
	if parent then
		detachFromScope(parent, self)
	end
	self._fn = false
	self._isEqual = false
	self._error = false
	unlinkAllDeps(self)
	unlinkAllSubs(self)
end

-- Effect metatable & methods.
local EffectMT = {}
EffectMT.__index = EffectMT

function EffectMT:Destroy()
	if bit32.band(self._flags, FLAG_DESTROYED) ~= 0 then
		return
	end
	self._flags = bit32.bor(bit32.band(self._flags, FLAG_EVALUATING), FLAG_DESTROYED)

	local parent = self._parent
	if parent then
		detachFromScope(parent, self)
	end

	unlinkAllDeps(self)
	self._fn = false

	local cleanups = self._cleanups
	if cleanups then
		self._cleanups = false
		drainCleanups(cleanups)
	end
end

function EffectMT:IsDestroyed(): boolean
	return bit32.band(self._flags, FLAG_DESTROYED) ~= 0
end

local DEAD_EFFECT = table.freeze(setmetatable({
	_kind = KIND_EFFECT,
	_flags = FLAG_DESTROYED,
	_fn = false,
	_deps = false,
	_depVers = false,
	_depsLen = 0,
	_hasDeadDep = false,
	_cleanups = false,
	_parent = false,
	_parentSlot = 0,
}, EffectMT))

-- Scope metatable & methods.
local ScopeMT = {}
ScopeMT.__index = ScopeMT

local function compactScope(scope: any)
	local items = scope._items
	local len = scope._len
	local write = 0
	for i = 1, len do
		local item = items[i]
		if item then
			write += 1
			if write ~= i then
				items[write] = item
				if type(item) == "table" and item._parent == scope then
					item._parentSlot = write
				end
			end
		end
	end
	for i = write + 1, len do
		items[i] = nil
	end
	scope._len = write
	scope._dead = 0
end

detachFromScope = function(scope: any, child: any)
	local slot = child._parentSlot
	child._parent = false
	child._parentSlot = 0
	if scope._destroyed then
		return
	end
	local items = scope._items
	if items and slot > 0 and items[slot] == child then
		items[slot] = false
		local dead = scope._dead + 1
		scope._dead = dead
		if dead >= SCOPE_COMPACT_MIN_DEAD and dead * 2 >= scope._len then
			compactScope(scope)
		end
	end
end

local function isCleanup(cleanup: any): boolean
	local t = type(cleanup)
	return t == "function"
		or ((t == "table" or t == "userdata") and (methodOf(cleanup, "Destroy") or methodOf(cleanup, "Disconnect")) ~= nil)
end

local function attachToScope(scope: any, item: any)
	local items = scope._items
	if not items then
		items = table.create(4)
		scope._items = items
	end
	local slot = scope._len + 1
	items[slot] = item
	scope._len = slot
	if type(item) == "table" and item._parent == false then
		local mt = getmetatable(item)
		if mt == EffectMT or mt == ComputedMT or mt == ScopeMT then
			item._parent = scope
			item._parentSlot = slot
		end
	end
end

-- Hands a new node to the running effect or scope, which destroys it on re-run
-- or teardown.
local function adopt(node: any)
	local owner = activeOwner
	if owner == nil then
		return
	end
	if owner._kind == KIND_EFFECT then
		local list = owner._cleanups
		if not list then
			list = table.create(2)
			owner._cleanups = list
		end
		table.insert(list, node)
	elseif not owner._destroyed then
		attachToScope(owner, node)
	end
end

function ScopeMT:Add(cleanup: any)
	if not isCleanup(cleanup) then
		error("Fluere: Scope:Add expects a function, Destroy-able, or Disconnect-able", 2)
	end
	if self._destroyed then
		invokeCleanupSafe(cleanup)
		return
	end
	attachToScope(self, cleanup)
end

-- Also returns a runaway loop's message for the public function to raise.
local function createEffect(fn: () -> (() -> ())?, ownerScope: any): (any, string?)
	local eff = setmetatable({
		_kind = KIND_EFFECT,
		_flags = FLAG_DIRTY,
		_fn = fn,
		_deps = false,
		_depVers = false,
		_depsLen = 0,
		_hasDeadDep = false,
		_cleanups = false,
		_parent = false,
		_parentSlot = 0,
	}, EffectMT)

	if ownerScope then
		attachToScope(ownerScope, eff)
	elseif activeOwner ~= nil then
		if activeOwner._kind == KIND_SCOPE and activeOwner._destroyed then
			return DEAD_EFFECT
		end
		adopt(eff)
	end

	local prevDepth = batchDepth
	batchDepth = prevDepth + 1
	runEffect(eff)
	batchDepth = prevDepth

	if batchDepth == 0 and pendingLen > 0 and not flushing then
		return eff, drainEffects()
	end
	return eff, nil
end

function ScopeMT:Effect(fn: () -> (() -> ())?): any
	if type(fn) ~= "function" then
		error("Fluere: Scope:Effect expects a function", 2)
	end
	if self._destroyed then
		return DEAD_EFFECT
	end
	local eff, problem = createEffect(fn, self)
	if problem then
		error(problem, 2)
	end
	return eff
end

function ScopeMT:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true

	local parent = self._parent
	if parent then
		detachFromScope(parent, self)
	end

	local items = self._items
	local len = self._len
	self._items = false
	self._len = 0
	self._dead = 0

	if items then
		for i = len, 1, -1 do
			local item = items[i]
			items[i] = nil
			if item then
				if type(item) == "table" and item._parent == self then
					item._parent = false
					item._parentSlot = 0
				end
				invokeCleanupSafe(item)
			end
		end
	end
end

function ScopeMT:IsDestroyed(): boolean
	return self._destroyed
end

-- Public constructors & utilities.

-- Field names matter here: a method whose name shares a hash slot with two or more fields
-- is slower to call. Check a change with tools/slots.luau in struere/discere.
local function createSource(initial: any, equals: any): any
	return setmetatable({
		_kind = KIND_SOURCE,
		_flags = FLAG_CLEAN,
		_value = initial,
		_version = 1,
		_isEqual = if equals ~= nil then equals else false,
		_subs = false,
		_subsCount = 0,
		_subIndex = false,
	}, SourceMT)
end

function Fluere.source(initial: any, equals: any): any
	if equals ~= nil and type(equals) ~= "function" then
		error("Fluere.source: equals must be a function or nil", 2)
	end
	return createSource(initial, equals)
end

function Fluere.signal(initial: any, equals: any): (() -> any, (any) -> ())
	if equals ~= nil and type(equals) ~= "function" then
		error("Fluere.source: equals must be a function or nil", 2)
	end
	local src = createSource(initial, equals)
	local function get(): any
		if activeSub ~= nil and src._flags == 0 then
			trackDep(src)
		end
		return src._value
	end
	local function set(value: any)
		local problem = write(src, value)
		if problem then
			error(problem, 2)
		end
	end
	return get, set
end

function Fluere.computed(fn: () -> any, equals: any): any
	if type(fn) ~= "function" then
		error("Fluere.computed expects a function", 2)
	end
	if equals ~= nil and type(equals) ~= "function" then
		error("Fluere.computed: equals must be a function or nil", 2)
	end
	local node = setmetatable({
		_kind = KIND_COMPUTED,
		_flags = FLAG_DIRTY,
		_value = nil,
		_error = false,
		_version = 0,
		_fn = fn,
		_isEqual = if equals ~= nil then equals else false,
		_deps = false,
		_depVers = false,
		_depsLen = 0,
		_hasDeadDep = false,
		_subs = false,
		_subsCount = 0,
		_subIndex = false,
		_parent = false,
		_parentSlot = 0,
	}, ComputedMT)
	adopt(node)
	return node
end

function Fluere.effect(fn: () -> (() -> ())?): any
	if type(fn) ~= "function" then
		error("Fluere.effect expects a function", 2)
	end
	local eff, problem = createEffect(fn, nil)
	if problem then
		error(problem, 2)
	end
	return eff
end

function Fluere.onCleanup(fn: () -> ())
	if type(fn) ~= "function" then
		error("Fluere.onCleanup expects a function", 2)
	end
	local owner = activeOwner
	if owner == nil then
		error("Fluere.onCleanup must be called inside an effect or scope", 2)
	end
	if owner._kind == KIND_EFFECT then
		if bit32.band(owner._flags, FLAG_DESTROYED) ~= 0 then
			invokeCleanupSafe(fn)
			return
		end
		local list = owner._cleanups
		if not list then
			list = table.create(2)
			owner._cleanups = list
		end
		table.insert(list, fn)
	elseif owner._kind == KIND_SCOPE then
		if owner._destroyed then
			invokeCleanupSafe(fn)
			return
		end
		attachToScope(owner, fn)
	end
end

local function finishScope(
	scope: any,
	prevOwner: any,
	prevSub: any,
	prevIdx: number,
	prevSeen: { [any]: number }?,
	ok: boolean,
	...: any
): ...any
	activeOwner = prevOwner
	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
	if not ok then
		scope:Destroy()
		error((...), 0)
	end
	return scope, ...
end

function Fluere.scope(fn: (any) -> ...any): ...any
	if type(fn) ~= "function" then
		error("Fluere.scope expects a function", 2)
	end
	local scope = setmetatable({
		_kind = KIND_SCOPE,
		_destroyed = false,
		_items = false,
		_len = 0,
		_dead = 0,
		_parent = false,
		_parentSlot = 0,
	}, ScopeMT)

	adopt(scope)

	local prevOwner = activeOwner
	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen

	activeOwner = scope
	activeSub = nil
	activeTrackIndex = 0
	activeSeen = nil

	return finishScope(scope, prevOwner, prevSub, prevIdx, prevSeen, pcall(fn, scope))
end

local function finishBatch(prevDepth: number, ok: boolean, ...: any): ...any
	batchDepth = prevDepth
	if batchDepth == 0 and pendingLen > 0 and not flushing then
		local problem = drainEffects()
		if problem then
			-- Level 3 is the caller of batch: a variadic function is never inlined.
			error(problem, 3)
		end
	end
	if not ok then
		error((...), 0)
	end
	return ...
end

function Fluere.batch(fn: () -> ...any): ...any
	if type(fn) ~= "function" then
		error("Fluere.batch expects a function", 2)
	end
	local prevDepth = batchDepth
	batchDepth = prevDepth + 1
	return finishBatch(prevDepth, pcall(fn))
end

function Fluere.flush()
	local problem = drainEffects()
	if problem then
		error(problem, 2)
	end
end

local function finishUntrack(
	prevSub: any,
	prevIdx: number,
	prevSeen: { [any]: number }?,
	ok: boolean,
	...: any
): ...any
	activeSub = prevSub
	activeTrackIndex = prevIdx
	activeSeen = prevSeen
	if not ok then
		error((...), 0)
	end
	return ...
end

function Fluere.untrack(fn: () -> ...any): ...any
	if type(fn) ~= "function" then
		error("Fluere.untrack expects a function", 2)
	end
	local prevSub = activeSub
	local prevIdx = activeTrackIndex
	local prevSeen = activeSeen
	activeSub = nil
	activeTrackIndex = 0
	activeSeen = nil
	return finishUntrack(prevSub, prevIdx, prevSeen, pcall(fn))
end

function Fluere.peek(node: any): any
	if node.Peek == ComputedMT.Peek then
		local flags = node._flags
		if bit32.band(flags, FLAG_EVALUATING + FLAG_DESTROYED) == FLAG_EVALUATING then
			error("Fluere: cyclic dependency detected in computed", 2)
		end
	end
	return node:Peek()
end

export type EqualityFn<T> = (T, T) -> boolean

export type Cleanup =
	(() -> ())
	| { Destroy: (self: any) -> () }
	| { Disconnect: (self: any) -> () }
	| Instance
	| RBXScriptConnection

export type EffectFn = (() -> (() -> ())?) | (() -> ())

export type Source<T> = {
	Get: (self: Source<T>) -> T,
	Set: (self: Source<T>, value: T) -> (),
	Update: (self: Source<T>, fn: (T) -> T) -> T,
	Peek: (self: Source<T>) -> T,
	Destroy: (self: Source<T>) -> (),
}

export type Computed<T> = {
	Get: (self: Computed<T>) -> T,
	Peek: (self: Computed<T>) -> T,
	Destroy: (self: Computed<T>) -> (),
}

export type Readable<T> = {
	Get: (self: any) -> T,
	Peek: (self: any) -> T,
}

export type Effect = {
	Destroy: (self: Effect) -> (),
	IsDestroyed: (self: Effect) -> boolean,
}

export type Scope = {
	Add: (self: Scope, cleanup: Cleanup) -> (),
	Effect: (self: Scope, fn: EffectFn) -> Effect,
	Destroy: (self: Scope) -> (),
	IsDestroyed: (self: Scope) -> boolean,
}

export type Fluere = {
	VERSION: string,
	source: <T>(initial: T, equals: EqualityFn<T>?) -> Source<T>,
	signal: <T>(initial: T, equals: EqualityFn<T>?) -> (() -> T, (T) -> ()),
	computed: <T>(fn: () -> T, equals: EqualityFn<T>?) -> Computed<T>,
	effect: (fn: EffectFn) -> Effect,
	onCleanup: (fn: () -> ()) -> (),
	scope: <R...>(fn: (Scope) -> R...) -> (Scope, R...),
	batch: <R...>(fn: () -> R...) -> R...,
	flush: () -> (),
	untrack: <R...>(fn: () -> R...) -> R...,
	peek: <T>(node: Source<T> | Computed<T>) -> T,
}

return (Fluere :: any) :: Fluere
