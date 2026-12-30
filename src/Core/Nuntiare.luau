--!native
--!optimize 2
-- Nuntiare: a Signal whose listeners can yield and fail independently.
-- https://github.com/struere/nuntiare (MIT)
--
-- Delivery:
--   * Every `Connect`, `ConnectAsync` and `Once` callback starts on a pooled
--     coroutine. If it yields, the firing thread, the other listeners and later
--     calls carry on; an error is warned with a traceback and skips nothing.
--   * In Roblox mode (the default), `Fire` follows the place's signal behaviour, as a BindableEvent's Fire
--     does: listeners start at once under Immediate, or at the next resumption
--     point under Deferred (one deferred walk per Fire).
--   * `FireImmediate` starts listeners at once whatever the behaviour. Use it
--     when the engine has already deferred the call being passed on (a
--     RemoteEvent or UserInputService listener re-firing), so it is not
--     deferred a second time.
--
--   * Queued and Snapshot start immediately and drain same-signal nested
--     fires in FIFO order. Snapshot also fixes membership for each delivery.
--
-- Roblox dispatch rules, which hold across nested fires and yielding listeners:
--   * A Fire runs, in connection order, the listeners connected when it started.
--     One connected during it (reconnects and Once/Wait included) first runs in a
--     Fire that starts afterwards.
--   * A listener disconnected before its turn (or, when deferred, before
--     delivery) is skipped by every pending Fire.
--   * A `Once` or `Wait` listener is disconnected before its callback starts, so
--     it serves exactly one Fire.
--   * A disconnected connection holds no callback, signal or neighbour.

local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

local hasTask = type(task) == "table" and type(task.spawn) == "function"
local taskDefer: ((any, ...any) -> any)? = if hasTask and type(task.defer) == "function" then task.defer else nil
local taskDeferCall: (any, ...any) -> any = taskDefer :: any
local hasDebugTraceback = type(debug) == "table" and type(debug.traceback) == "function"
local warnFn: (...any) -> () = if type(warn) == "function" then warn else print

-- Outside Roblox there is no task scheduler to report a resumed waiter's error.
local function resumeWaiter(waiter: thread, ...: any)
	local ok, err = coroutine.resume(waiter, ...)
	if not ok then
		local message = if hasDebugTraceback then debug.traceback(waiter, tostring(err)) else tostring(err)
		warnFn("Signal listener error:\n" .. message)
	end
end

local taskSpawn: (any, ...any) -> any = if hasTask then task.spawn else resumeWaiter :: any

local function errorHandler(err: any): string
	if hasDebugTraceback then
		return debug.traceback(tostring(err), 2)
	end
	return tostring(err)
end

-- A small bounded pool of idle workers is kept: one hot slot (`freeThread`)
-- plus up to MAX_IDLE_POOL overflow slots for nested fires and recurring
-- yielding bursts. A worker returns itself only after its callback finishes,
-- so one suspended inside a callback never takes another call. An idle worker
-- holds no callback or arguments: `runPooled` has returned and its frame is
-- gone before `coroutine.yield()` suspends. If a callback kept its thread and
-- cancelled it after returning, `coroutine.resume` fails before setting
-- `workerEntered`, and a fresh worker runs the callback.
local MAX_IDLE_POOL = 7
local freeThread: thread? = nil
local idlePool: { thread } = table.create(MAX_IDLE_POOL)
local idleCount = 0
local workerEntered = false

local function runPooled(fn: (...any) -> (), ...: any)
	workerEntered = true
	local ok, err = xpcall(fn, errorHandler, ...)
	if not ok then
		warnFn("Signal listener error:\n" .. tostring(err))
	end
end

local function pooledWorker()
	local selfThread = coroutine.running()
	while true do
		runPooled(coroutine.yield())
		if freeThread == nil then
			freeThread = selfThread
		elseif idleCount < MAX_IDLE_POOL then
			idleCount += 1
			idlePool[idleCount] = selfThread
		end
	end
end

-- This module's own threads, created by its chunk. Roblox ties a coroutine,
-- and the connections, timers and coroutines made on it, to the script whose
-- thread created it. Once that script is destroyed, its connections stop
-- firing although they still read as Connected, and its timers never run
-- (observed in Studio). `threadFactory` never runs user code and only creates
-- coroutines on the module's behalf, so workers and self-healed `owner`
-- threads always remain module-owned with zero stack retention.
local createdThread: thread? = nil
local threadFactory = coroutine.create(function()
	local fn: any = coroutine.yield()
	while true do
		createdThread = coroutine.create(fn)
		fn = nil
		fn = coroutine.yield()
	end
end)
coroutine.resume(threadFactory)

local function createOwnedThread(fn: (...any) -> ...any): thread
	local ok = coroutine.resume(threadFactory, fn)
	local t = createdThread
	createdThread = nil
	if ok and t ~= nil then
		return t
	end
	return coroutine.create(fn)
end

local ownedDone = false
local ownedOk = false
local ownedResult: any = nil
local inOwner = false

local function execOwned(job: any, a: any, b: any, c: any)
	ownedOk, ownedResult = pcall(job, a, b, c)
	ownedDone = true
end

local function ownerLoop()
	while true do
		execOwned(coroutine.yield())
	end
end

local owner: thread = createOwnedThread(ownerLoop)
coroutine.resume(owner)

local function resetOwner()
	owner = createOwnedThread(ownerLoop)
	coroutine.resume(owner)
end

-- pcall preserves non-string error objects across coroutine.resume in Lune.
local function nestedOwner(job: any, a: any, b: any, c: any)
	return pcall(job, a, b, c)
end

-- Runs `job(a, b, c)` on this module's own thread and returns its first result.
-- Jobs must not yield; a yielding or externally-closed owner self-heals via
-- `threadFactory`, and no job arguments or results are retained while idle.
local function runOwned(job: (any, any, any) -> any, a: any?, b: any?, c: any?): any
	if inOwner then
		if coroutine.running() == owner then
			local result = job(a, b, c)
			return result
		end
		-- A job synchronously resumed another caller. The busy owner can't
		-- be resumed again, and running inline would inherit that caller's
		-- script lifetime. Keep this call's result separate from execOwned.
		local busy = owner
		local nested = createOwnedThread(nestedOwner)
		owner = nested
		local resumed, ok, result = coroutine.resume(nested, job, a, b, c)
		owner = busy
		if not resumed then
			error(ok, 2)
		elseif coroutine.status(nested) ~= "dead" then
			coroutine.close(nested)
			error("Signal: a runOwned job yielded", 2)
		elseif not ok then
			error(result, 2)
		end
		return result
	end
	inOwner = true
	ownedDone = false
	local resumed = coroutine.resume(owner, job, a, b, c)
	if not resumed then
		-- The owner thread was closed from outside before the job started:
		-- recreate a module-owned thread and retry once.
		resetOwner()
		ownedDone = false
		resumed = coroutine.resume(owner, job, a, b, c)
		if not resumed then
			inOwner = false
			return job(a, b, c)
		end
	end
	inOwner = false
	if not ownedDone then
		-- The job yielded (a bug): discard the suspended owner and replace it
		-- with a fresh module-owned thread so future jobs keep module ownership.
		local bad = owner
		resetOwner()
		coroutine.close(bad)
		error("Signal: a runOwned job yielded", 2)
	end
	local ok = ownedOk
	local result = ownedResult
	ownedResult = nil
	if not ok then
		error(result, 2)
	end
	return result
end

local function newWorker(): thread
	local thread = createOwnedThread(pooledWorker)
	coroutine.resume(thread)
	return thread
end

local function takeOverflowWorker(): thread
	if idleCount > 0 then
		local thread = idlePool[idleCount]
		idlePool[idleCount] = nil :: any
		idleCount -= 1
		return thread
	end
	return newWorker()
end

-- Starts `fn(...)` now, on its own thread. Returns once it finishes or yields.
-- Only this module's own workers are entered with coroutine.resume (cheaper than
-- task.spawn); the worker catches the callback's errors itself, so a failed
-- resume before entry means the idle worker was cancelled from outside.
local function spawnListener(fn: (...any) -> (), ...: any)
	local thread = freeThread
	if thread ~= nil then
		freeThread = nil
	else
		thread = takeOverflowWorker()
	end
	workerEntered = false
	local ok, err = coroutine.resume(thread :: thread, fn, ...)
	if not ok then
		if not workerEntered then
			thread = newWorker()
			ok, err = coroutine.resume(thread :: thread, fn, ...)
		end
		if not ok then
			warnFn("Signal listener error:\n" .. tostring(err))
		end
	end
end

-- How a standalone Fire delivers: nil until detected, then true when
-- BindableEvent listeners are deferred in this place.
local deferredFire: boolean? = nil

-- Observes a real BindableEvent: whether a listener ran before Fire returned.
-- Works for Immediate, Deferred, Default and AncestryDeferred (which defers
-- only ancestry events) without reading the place setting. Anything outside
-- Roblox, or a probe that fails, counts as Immediate.
local function detectDeferred(): boolean
	if taskDefer == nil or typeof(game) ~= "Instance" then
		return false
	end
	local ok, deferred = pcall(function()
		local probe = Instance.new("BindableEvent")
		local ran = false
		local conn = probe.Event:Connect(function()
			ran = true
		end)
		probe:Fire()
		-- Disconnecting first drops a deferred delivery still pending.
		conn:Disconnect()
		probe:Destroy()
		return not ran
	end)
	return ok and deferred == true
end

-- Private recycled node for `Wait()`, which never exposes its node to callers.
local freeWaitNode: any = nil

local function recycleWaitNode(node: any)
	if freeWaitNode == nil then
		node._reservedBy = false
		freeWaitNode = node
	end
end

local function unlinkNode(sig: any, node: any)
	node.Connected = false
	node._fn = nil
	node._signal = nil
	local prev = node._before
	local nextNode = node._after
	node._before = nil
	node._after = nil
	if prev then
		prev._after = nextNode
	elseif sig._head == node then
		sig._head = nextNode
	end
	if nextNode then
		nextNode._before = prev
	elseif sig._tail == node then
		sig._tail = prev
	end
	if node._mode ~= 0 then
		local remaining = sig._oneShots - 1
		sig._oneShots = remaining
		if remaining == 0 then
			sig._firstUnclaimed = false
		elseif sig._firstUnclaimed == node then
			sig._firstUnclaimed = nextNode
		end
	elseif sig._firstUnclaimed == node then
		sig._firstUnclaimed = nextNode
	end
	if sig._flat then
		sig._flat = false
	end
	local head = sig._head
	if head and not head._after and head._mode == 0 and head.Connected then
		sig._singleFn = head._fn
	else
		sig._singleFn = nil
	end
end

function Connection:Disconnect()
	local sig = self._signal
	if not sig then
		return
	end
	self.Connected = false
	self._fn = nil
	self._signal = nil
	local prev = self._before
	local nextNode = self._after
	self._before = nil
	self._after = nil
	if not prev and not nextNode then
		if sig._head == self then
			sig._head = false
			sig._tail = false
			sig._singleFn = nil
			if sig._flat then
				sig._flat = false
			end
			if self._mode ~= 0 then
				sig._oneShots = 0
				sig._firstUnclaimed = false
			end
		end
		return
	end
	if prev then
		prev._after = nextNode
	elseif sig._head == self then
		sig._head = nextNode
	end
	if nextNode then
		nextNode._before = prev
	elseif sig._tail == self then
		sig._tail = prev
	end
	if self._mode ~= 0 then
		local remaining = sig._oneShots - 1
		sig._oneShots = remaining
		if remaining == 0 then
			sig._firstUnclaimed = false
		elseif sig._firstUnclaimed == self then
			sig._firstUnclaimed = nextNode
		end
	elseif sig._firstUnclaimed == self then
		sig._firstUnclaimed = nextNode
	end
	if sig._flat then
		sig._flat = false
	end
	-- Removing from a multi-node list can only change _singleFn at 2 -> 1.
	if sig._head == sig._tail and sig._oneShots == 0 then
		sig._singleFn = sig._head._fn
	end
end

-- Kept to 7 fields (7/8 load factor in an 8-slot Luau hash table) and uses
-- `false` instead of `nil` for private absent references so reads hit the table
-- slot directly without falling through to `Signal.__index`. `_singleFn` stays
-- `nil` when unset for Celer's batch-dispatch contract.
export type DispatchMode = "Roblox" | "Queued" | "Snapshot"

local QueuedSignal: any
local SnapshotSignal: any

function Signal.new(mode: DispatchMode?)
	local signal: any = {
		_head = false,
		_tail = false,
		_singleFn = nil,
		_seq = 0,
		_oneShots = 0,
		_firstUnclaimed = false,
		_flat = false,
	}
	if mode == nil or mode == "Roblox" then
		return setmetatable(signal, Signal)
	end
	if mode == "Queued" then
		return setmetatable(signal, QueuedSignal)
	end
	if mode == "Snapshot" then
		return setmetatable(signal, SnapshotSignal)
	end
	error('Signal: expected "Roblox", "Queued" or "Snapshot"', 2)
end

-- Field names matter here: a method whose name shares a hash slot with two or more fields
-- is slower to call. Check a change with tools/slots.luau in struere/discere.
-- Modes: 0 Connect / ConnectAsync (identical delivery), 2 Once, 3 Wait.
-- Connected nodes use `false` for absent `_before`/`_after` (and `_reservedBy` on
-- one-shots) to avoid `Connection.__index` fallthrough; disconnecting clears
-- `_fn`, `_signal`, `_before` and `_after` to `nil` so nothing is retained.
function Signal:Connect(fn: (...any) -> ())
	if type(fn) ~= "function" then
		error(`Signal: Connect expected function, got {typeof(fn)}`, 2)
	end
	local seq = self._seq + 1
	self._seq = seq
	local tail = self._tail
	local node = setmetatable({
		_seq = seq,
		_signal = self,
		_fn = fn,
		_mode = 0,
		_before = tail,
		_after = false,
		Connected = true,
	}, Connection)
	if tail then
		tail._after = node
		self._singleFn = nil
		if self._flat then
			self._flat = false
		end
	else
		self._head = node
		self._singleFn = fn
	end
	self._tail = node
	return node
end

function Signal:ConnectAsync(fn: (...any) -> ())
	if type(fn) ~= "function" then
		error(`Signal: ConnectAsync expected function, got {typeof(fn)}`, 2)
	end
	local seq = self._seq + 1
	self._seq = seq
	local tail = self._tail
	local node = setmetatable({
		_seq = seq,
		_signal = self,
		_fn = fn,
		_mode = 0,
		_before = tail,
		_after = false,
		Connected = true,
	}, Connection)
	if tail then
		tail._after = node
		self._singleFn = nil
		if self._flat then
			self._flat = false
		end
	else
		self._head = node
		self._singleFn = fn
	end
	self._tail = node
	return node
end

function Signal:Once(fn: (...any) -> ())
	if type(fn) ~= "function" then
		error(`Signal: Once expected function, got {typeof(fn)}`, 2)
	end
	local seq = self._seq + 1
	self._seq = seq
	self._oneShots += 1
	local tail = self._tail
	local node = setmetatable({
		_seq = seq,
		_signal = self,
		_fn = fn,
		_mode = 2,
		_before = tail,
		_after = false,
		_reservedBy = false,
		Connected = true,
	}, Connection)
	if tail then
		tail._after = node
		self._singleFn = nil
		if self._flat then
			self._flat = false
		end
	else
		self._head = node
	end
	self._tail = node
	if not self._firstUnclaimed then
		self._firstUnclaimed = node
	end
	return node
end

function Signal:Wait()
	local running = coroutine.running()
	-- A failed yield would leave a waiter able to resume an unrelated
	-- suspension of this same thread on a later fire.
	if not coroutine.isyieldable() then
		error("Signal: Wait requires a yieldable thread", 2)
	end
	if running == owner then
		error("Signal: a runOwned job yielded", 2)
	end
	local seq = self._seq + 1
	self._seq = seq
	local tail = self._tail
	-- Only unreserved nodes enter the pool. Wait has no public Connected flag.
	local node = freeWaitNode
	if node ~= nil then
		freeWaitNode = nil
		node._seq = seq
		node._signal = self
		node._fn = running
		node._before = tail
		node._after = false
	else
		node = {
			_seq = seq,
			_signal = self,
			_fn = running,
			_mode = 3,
			_before = tail,
			_after = false,
			_reservedBy = false,
		}
	end
	if tail then
		tail._after = node
		self._oneShots += 1
		if not self._firstUnclaimed then
			self._firstUnclaimed = node
		end
		self._singleFn = nil
		if self._flat then
			self._flat = false
		end
	else
		self._head = node
		self._oneShots = 1
		self._firstUnclaimed = node
	end
	self._tail = node
	return coroutine.yield()
end

-- Pooled state tables for shared-thread batch dispatch (each <= 7 fields so
-- Luau allocates an 8-slot hash table; 0 allocations when no listener yields).
local freeFlatState: any = nil
local freeListState: any = nil

-- Packs `flat[1..n] = fn` and `flat[n+1..2n] = node` into one pure array.
-- Identity of `self._flat` also acts as the mutation version token: any Connect,
-- Once, Wait, Disconnect or DisconnectAll resets `self._flat = false`.
local function buildFlat(self: any): ({ any }, number)
	local count = 0
	local node: any = self._head
	while node do
		count += 1
		node = node._after
	end
	local flat = table.create(count * 2)
	local i = 0
	node = self._head
	while node do
		i += 1
		flat[i] = node._fn
		flat[count + i] = node
		node = node._after
	end
	self._flat = flat
	return flat, count
end

-- Shared-thread flat-array runners: run all synchronous listeners on a single
-- worker coroutine under a single xpcall. Loading `st.flat` into `fn` and
-- overwriting `fn` before calling ensures zero references to sibling callbacks
-- remain on the worker's stack if a listener suspends.
-- After handoff the worker sees false ~= nil, so the same comparison
-- detects both list mutation and resumption of a detached listener.
local detachedSignal = { _flat = false }

local function runFlat0(st: any)
	local n = st.n
	for i = st.idx, n do
		st.idx = i
		local fn: any = st.flat
		fn = fn[i]
		fn()
		if st.sig._flat ~= st.flat then
			st.mutated = true
			return
		end
	end
	st.done = true
end

local function runFlat1(st: any, a: any)
	local n = st.n
	for i = st.idx, n do
		st.idx = i
		local fn: any = st.flat
		fn = fn[i]
		fn(a)
		if st.sig._flat ~= st.flat then
			st.mutated = true
			return
		end
	end
	st.done = true
end

local function runFlat2(st: any, a: any, b: any)
	local n = st.n
	for i = st.idx, n do
		st.idx = i
		local fn: any = st.flat
		fn = fn[i]
		fn(a, b)
		if st.sig._flat ~= st.flat then
			st.mutated = true
			return
		end
	end
	st.done = true
end

local function runFlat3(st: any, a: any, b: any, c: any)
	local n = st.n
	for i = st.idx, n do
		st.idx = i
		local fn: any = st.flat
		fn = fn[i]
		fn(a, b, c)
		if st.sig._flat ~= st.flat then
			st.mutated = true
			return
		end
	end
	st.done = true
end

local function runFlatN(st: any, ...: any)
	local n = st.n
	for i = st.idx, n do
		st.idx = i
		local fn: any = st.flat
		fn = fn[i]
		fn(...)
		if st.sig._flat ~= st.flat then
			st.mutated = true
			return
		end
	end
	st.done = true
end

-- General linked-list shared-thread runner (handles Once, Wait, mid-fire
-- mutations, nested fires, yields and errors).
local function runList(st: any, ...: any)
	local last = st.last
	local reservation = st.reservation
	while true do
		local node = st.node
		if not node then
			st.done = true
			return
		end
		local seq = node._seq
		if seq > last then
			st.done = true
			return
		end
		local mode = node._mode
		local fn = node._fn
		local unlinked = false
		if mode == 0 then
			-- Only st may hold the connected cursor across the call. The
			-- dispatcher clears it on handoff if the listener suspends.
			node = nil
			fn(...)
			if st.handedOff then
				return
			end
			node = st.node
		elseif not node._reservedBy or node._reservedBy == reservation then
			unlinked = true
			local wasUnreserved = not node._reservedBy
			unlinkNode(st.sig, node)
			if mode == 2 then
				node = nil
				fn(...)
				if st.handedOff then
					return
				end
			else
				if coroutine.status(fn) == "suspended" then
					taskSpawn(fn, ...)
					if st.handedOff then
						if wasUnreserved then
							recycleWaitNode(node)
						end
						return
					end
				end
				if wasUnreserved then
					recycleWaitNode(node)
				end
			end
		end

		if not unlinked and node._signal ~= nil then
			st.anchor = node
			st.node = node._after
		else
			local anchor = st.anchor
			local nextNode = if anchor and anchor._signal ~= nil then anchor._after else st.sig._head
			while nextNode and nextNode._seq <= seq do
				nextNode = nextNode._after
			end
			st.node = nextNode
		end
	end
end

local function dispatchListFrom(self: any, node: any, anchor: any, last: number, reservation: number?, ...: any)
	while node and node._seq <= last do
		local st = freeListState
		if st ~= nil then
			freeListState = nil
			st.sig = self
			st.node = node
			st.anchor = anchor
			st.last = last
			st.reservation = reservation
			st.done = false
			st.handedOff = false
		else
			st = {
				sig = self,
				node = node,
				anchor = anchor,
				last = last,
				reservation = reservation,
				done = false,
				handedOff = false,
			}
		end
		spawnListener(runList, st, ...)
		if st.done then
			st.sig = nil
			st.node = nil
			st.anchor = nil
			freeListState = st
			return
		end
		local curNode = st.node
		anchor = st.anchor
		st.handedOff = true
		st.sig = nil
		st.node = nil
		st.anchor = nil
		local seq = curNode._seq
		if curNode._signal ~= nil then
			anchor = curNode
			node = curNode._after
		else
			node = if anchor and anchor._signal ~= nil then anchor._after else self._head
			while node and node._seq <= seq do
				node = node._after
			end
		end
	end
end

local function handoffFlatToList(self: any, flat: { any }, n: number, stoppedAt: number, last: number, ...: any)
	local curNode = flat[n + stoppedAt]
	local seq = curNode._seq
	local anchor: any = false
	local nextNode: any
	if curNode._signal ~= nil then
		anchor = curNode
		nextNode = curNode._after
	else
		if stoppedAt > 1 then
			local prevNode = flat[n + stoppedAt - 1]
			if prevNode._signal ~= nil then
				anchor = prevNode
			end
		end
		nextNode = if anchor then anchor._after else self._head
		while nextNode and nextNode._seq <= seq do
			nextNode = nextNode._after
		end
	end
	dispatchListFrom(self, nextNode, anchor, last, nil, ...)
end

local function dispatchFlat(self: any, last: number, ...: any)
	local flat = self._flat
	local n: number
	if flat then
		n = #flat // 2
	else
		flat, n = buildFlat(self)
	end
	local idx = 1
	local argc = select("#", ...)
	local runner: any = if argc == 0
		then runFlat0
		elseif argc == 1 then runFlat1
		elseif argc == 2 then runFlat2
		elseif argc == 3 then runFlat3
		else runFlatN

	local yields = 0
	while idx <= n do
		if idx == n then
			spawnListener(flat[idx], ...)
			return
		end
		local st = freeFlatState
		if st ~= nil then
			freeFlatState = nil
			st.sig = self
			st.flat = flat
			st.idx = idx
			st.n = n
			st.done = false
			st.mutated = false
		else
			st = {
				sig = self,
				flat = flat,
				idx = idx,
				n = n,
				done = false,
				mutated = false,
			}
		end
		spawnListener(runner, st, ...)
		if st.done then
			st.sig = nil
			st.flat = nil
			freeFlatState = st
			return
		end
		local stoppedAt = st.idx
		if st.mutated then
			st.sig = nil
			st.flat = nil
			freeFlatState = st
			handoffFlatToList(self, flat, n, stoppedAt, last, ...)
			return
		end
		-- Yielded or errored: detach `st` so a suspended worker retains nothing.
		st.sig = detachedSignal
		st.flat = nil
		if self._flat ~= flat then
			handoffFlatToList(self, flat, n, stoppedAt, last, ...)
			return
		end
		idx = stoppedAt + 1
		yields += 1
		-- On a yielding burst (>= 2 yields in one fire), dispatch remaining
		-- listeners directly via spawnListener to avoid allocating per-yield
		-- batch state tables.
		if yields >= 2 and idx <= n then
			for j = idx, n do
				spawnListener(flat[j], ...)
				if self._flat ~= flat then
					handoffFlatToList(self, flat, n, j, last, ...)
					return
				end
			end
			return
		end
	end
end

-- Starts the listeners now, whatever the place's signal behaviour: for a call
-- the engine has already delivered (and deferred, if the place defers).
local function fireImmediate(self: any, ...: any)
	local head = self._head
	if not head then
		return
	end
	if not head._after then
		local mode = head._mode
		if mode == 0 then
			spawnListener(head._fn, ...)
		elseif not head._reservedBy then
			local target = head._fn
			head._fn = nil
			head._signal = nil
			self._head = false
			self._tail = false
			self._oneShots = 0
			self._firstUnclaimed = false
			if mode == 2 then
				head.Connected = false
				head._before = nil
				head._after = nil
				spawnListener(target, ...)
			else
				-- A sole waiter has no neighbours or reservation to clear.
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
				if freeWaitNode == nil then
					freeWaitNode = head
				end
			end
		end
		return
	end
	if self._oneShots == 0 then
		dispatchFlat(self, self._seq, ...)
	else
		dispatchListFrom(self, head, false, self._seq, nil, ...)
	end
end

-- Roblox cancels a script's pending task.defer calls when it is destroyed.
-- Schedule from the module instead. One resume queues one delivery, preserving
-- FIFO with other deferred tasks. No payload survives on the idle stack.
local function deferLoop()
	while true do
		taskDeferCall(coroutine.yield())
	end
end

local scheduler = createOwnedThread(deferLoop)
coroutine.resume(scheduler)

local function deferOwned(...: any)
	if coroutine.status(scheduler) == "dead" then
		scheduler = createOwnedThread(deferLoop)
		coroutine.resume(scheduler)
	end
	local ok, err = coroutine.resume(scheduler, ...)
	if not ok and coroutine.status(scheduler) == "dead" then
		-- A failed coroutine can keep the arguments on its error stack.
		coroutine.close(scheduler)
	end
	return ok, err
end

-- Native deferred Once becomes visibly disconnected as soon as Fire returns.
-- Explicit Disconnect can still cancel the queued call. A new one-shot raises
-- _seq, so the cutoff that first claims it is a unique reservation. Starting
-- from `_firstUnclaimed` keeps repeated deferred Once+Fire O(1) amortized.
local function reserveOneShots(self: any, last: number)
	local node = self._firstUnclaimed
	while node do
		if node._mode >= 2 and not node._reservedBy then
			node._reservedBy = last
			node.Connected = false
		end
		node = node._after
	end
	self._firstUnclaimed = false
end

local function deliverSingle(node: any, ...: any)
	if node._signal ~= nil then
		spawnListener(node._fn, ...)
	end
end

local function deliverSingleOnce(node: any, ...: any)
	local sig = node._signal
	if sig ~= nil then
		local fn = node._fn
		unlinkNode(sig, node)
		spawnListener(fn, ...)
	end
end

local function deliverSingleWait(node: any, ...: any)
	local sig = node._signal
	if sig ~= nil then
		local thread = node._fn
		unlinkNode(sig, node)
		if coroutine.status(thread) == "suspended" then
			taskSpawn(thread, ...)
		end
		recycleWaitNode(node)
	end
end

local function deliverWalk(self: any, last: number, reservation: number?, ...: any)
	local head = self._head
	if not head then
		return
	end
	local seq = head._seq
	if seq > last then
		return
	end
	local nextNode = head._after
	if not nextNode or nextNode._seq > last then
		-- Exactly one eligible node for this fire (common in deferred Once queues).
		local mode = head._mode
		if mode == 0 then
			spawnListener(head._fn, ...)
		elseif not head._reservedBy or head._reservedBy == reservation then
			local target = head._fn
			unlinkNode(self, head)
			if mode == 2 then
				spawnListener(target, ...)
			else
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
				recycleWaitNode(head)
			end
		end
		return
	end
	if self._oneShots == 0 and self._seq == last then
		dispatchFlat(self, last, ...)
		return
	end
	dispatchListFrom(self, head, false, last, reservation, ...)
end

-- Standalone deferred fire, timed like BindableEvent:Fire under Deferred.
local function fireDeferred(self: any, ...: any)
	local head = self._head
	if not head then
		return
	end
	if not head._after then
		local mode = head._mode
		if mode == 0 then
			local ok, err = deferOwned(deliverSingle, head, ...)
			if not ok then
				error(err, 2)
			end
		elseif not head._reservedBy then
			local deliver = if mode == 2 then deliverSingleOnce else deliverSingleWait
			local ok, err = deferOwned(deliver, head, ...)
			if not ok then
				error(err, 2)
			end
			-- Commit only once scheduling succeeds. task.defer never runs inline.
			head._reservedBy = self._seq
			head.Connected = false
			self._firstUnclaimed = false
		end
		return
	end
	local last = self._seq
	if self._firstUnclaimed then
		local ok, err = deferOwned(deliverWalk, self, last, last, ...)
		if not ok then
			error(err, 2)
		end
		reserveOneShots(self, last)
	else
		local ok, err = deferOwned(deliverWalk, self, last, nil, ...)
		if not ok then
			error(err, 2)
		end
	end
end

-- Detects the place's signal behaviour on first Fire and self-patches
-- `Signal.Fire` so subsequent calls pay no behaviour check.
local function fireDetect(self: any, ...: any)
	local deferred = deferredFire
	if deferred == nil then
		deferred = detectDeferred()
		deferredFire = deferred
		Signal.Fire = if deferred then fireDeferred else fireImmediate
	end
	if deferred then
		-- Under pcall, fireDeferred adds no location of its own, so the error
		-- can be raised again at this function's caller.
		local ok, err = pcall(fireDeferred, self, ...)
		if not ok then
			error(err, 2)
		end
	else
		fireImmediate(self, ...)
	end
end

Signal.Fire = fireDetect
Signal.FireImmediate = fireImmediate

function Signal:DisconnectAll()
	local node = self._head
	if not node then
		return
	end
	while node do
		local nextNode = node._after
		node.Connected = false
		node._fn = nil
		node._before = nil
		node._after = nil
		node._signal = nil
		if node._mode == 3 and not node._reservedBy and freeWaitNode == nil then
			freeWaitNode = node
		end
		node = nextNode
	end
	self._head = false
	self._tail = false
	self._singleFn = nil
	self._oneShots = 0
	self._firstUnclaimed = false
	self._flat = false
end

Signal.Destroy = Signal.DisconnectAll

-- Snapshot owns an immutable array of callback values. The usual mutations
-- invalidate _flat for the next delivery without editing the array in use.
-- Claim one-shots up front, before another listener can disconnect them.
local function buildSnapshotFlat(self: any): ({ any }, number)
	local count = 0
	local node: any = self._head
	while node do
		count += 1
		node = node._after
	end
	local callbacks = table.create(count)
	local i = 0
	node = self._head
	while node do
		i += 1
		callbacks[i] = node._fn
		node = node._after
	end
	self._flat = callbacks
	return callbacks, count
end

local function snapshotCallbacks(self: any): ({ any }, number, boolean)
	local callbacks = {}
	local n = 0
	local hasWait = false
	local node: any = self._head
	while node do
		local nextNode = node._after
		n += 1
		callbacks[n] = node._fn
		if node._mode ~= 0 then
			unlinkNode(self, node)
			if node._mode == 3 then
				hasWait = true
				-- Only the waiter thread is in the snapshot, never the node.
				recycleWaitNode(node)
			end
		end
		node = nextNode
	end
	return callbacks, n, hasWait
end

local MAX_SNAP_STATES = 4
local freeSnapState: any = nil
local snapStatePool: { any } = table.create(MAX_SNAP_STATES)
local snapStateCount = 0

local function recycleSnapState(state: any)
	if freeSnapState == nil then
		freeSnapState = state
	elseif snapStateCount < MAX_SNAP_STATES then
		snapStateCount += 1
		snapStatePool[snapStateCount] = state
	end
end

-- Track the active Snapshot worker in module locals so Snapshot signals stay
-- 7-field tables and suspended workers retain no signal reference.
local activeSnapSig: any = nil
local activeSnapThread: thread? = nil

local function spawnSnapshot(self: any, fn: any, ...: any)
	local thread = freeThread
	if thread ~= nil then
		freeThread = nil
	else
		thread = takeOverflowWorker()
	end
	local prevSig = activeSnapSig
	local prevThread = activeSnapThread
	activeSnapSig = self
	activeSnapThread = thread
	workerEntered = false
	local ok, err = coroutine.resume(thread :: thread, fn, ...)
	if not ok then
		if not workerEntered then
			thread = newWorker()
			activeSnapThread = thread
			ok, err = coroutine.resume(thread :: thread, fn, ...)
		end
		if not ok then
			activeSnapSig = prevSig
			activeSnapThread = prevThread
			warnFn("Signal listener error:\n" .. tostring(err))
			return
		end
	end
	activeSnapSig = prevSig
	activeSnapThread = prevThread
end

-- Fixed-arity runners for function-only snapshots (no per-listener GETVARARGS
-- or waiter-thread checks). Overwriting `fn` drops the callbacks array before
-- invoking a potentially yielding listener.
local function runCallbacks0(state: any)
	local count = state.count
	for i = state.index, count do
		state.index = i
		local fn: any = state.callbacks
		fn = fn[i]
		fn()
		if not state.callbacks then
			recycleSnapState(state)
			return
		end
	end
	state.done = true
end

local function runCallbacks1(state: any, a: any)
	local count = state.count
	for i = state.index, count do
		state.index = i
		local fn: any = state.callbacks
		fn = fn[i]
		fn(a)
		if not state.callbacks then
			recycleSnapState(state)
			return
		end
	end
	state.done = true
end

local function runCallbacks2(state: any, a: any, b: any)
	local count = state.count
	for i = state.index, count do
		state.index = i
		local fn: any = state.callbacks
		fn = fn[i]
		fn(a, b)
		if not state.callbacks then
			recycleSnapState(state)
			return
		end
	end
	state.done = true
end

local function runCallbacks3(state: any, a: any, b: any, c: any)
	local count = state.count
	for i = state.index, count do
		state.index = i
		local fn: any = state.callbacks
		fn = fn[i]
		fn(a, b, c)
		if not state.callbacks then
			recycleSnapState(state)
			return
		end
	end
	state.done = true
end

local function runCallbacksN(state: any, ...: any)
	local count = state.count
	for i = state.index, count do
		state.index = i
		local fn: any = state.callbacks
		fn = fn[i]
		fn(...)
		if not state.callbacks then
			recycleSnapState(state)
			return
		end
	end
	state.done = true
end

local function runSnapshot(state: any, ...: any)
	local count = state.count
	for i = state.index, count do
		state.index = i
		-- Overwrite the array reference before invoking a yielding callback.
		local target: any = state.callbacks
		target = target[i]
		if type(target) == "thread" then
			if coroutine.status(target) == "suspended" then
				taskSpawn(target, ...)
			end
		else
			target(...)
		end
		if not state.callbacks then
			recycleSnapState(state)
			return
		end
	end
	state.done = true
end

local function fireSnapshotMulti(self: any, ...: any)
	local callbacks: { any }
	local count: number
	local hasWait = false
	if self._oneShots == 0 then
		local flat = self._flat
		if flat then
			callbacks = flat
			count = #flat
		else
			callbacks, count = buildSnapshotFlat(self)
		end
	else
		callbacks, count, hasWait = snapshotCallbacks(self)
	end
	local runner: any
	if hasWait then
		runner = runSnapshot
	else
		local argc = select("#", ...)
		runner = if argc == 0
			then runCallbacks0
			elseif argc == 1 then runCallbacks1
			elseif argc == 2 then runCallbacks2
			elseif argc == 3 then runCallbacks3
			else runCallbacksN
	end
	local index = 1
	local handoffs = 0
	while index <= count do
		if index == count then
			local target = callbacks[index]
			if hasWait and type(target) == "thread" then
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
			else
				spawnSnapshot(self, target, ...)
			end
			return
		end
		local state = freeSnapState
		if state ~= nil then
			freeSnapState = nil
			state.callbacks = callbacks
			state.index = index
			state.count = count
			state.done = false
		elseif snapStateCount > 0 then
			state = snapStatePool[snapStateCount]
			snapStatePool[snapStateCount] = nil
			snapStateCount -= 1
			state.callbacks = callbacks
			state.index = index
			state.count = count
			state.done = false
		else
			state = {
				callbacks = callbacks,
				index = index,
				count = count,
				done = false,
			}
		end
		spawnSnapshot(self, runner, state, ...)
		state.callbacks = nil
		if state.done then
			if freeSnapState == nil then
				freeSnapState = state
			elseif snapStateCount < MAX_SNAP_STATES then
				snapStateCount += 1
				snapStatePool[snapStateCount] = state
			end
			return
		end
		-- A yielded worker still owns its state and recycles it on exit.
		index = state.index + 1
		handoffs += 1
		if handoffs >= 2 and index <= count then
			-- Avoid another batch state for each remaining listener in a
			-- burst. Keep the same tracking for nested synchronous Fire.
			if hasWait then
				for i = index, count do
					local target = callbacks[i]
					if type(target) == "thread" then
						if coroutine.status(target) == "suspended" then
							taskSpawn(target, ...)
						end
					else
						spawnSnapshot(self, target, ...)
					end
				end
			else
				for i = index, count do
					spawnSnapshot(self, callbacks[i], ...)
				end
			end
			return
		end
	end
end

local function deliverQueued(self: any, ...: any)
	local head = self._head
	if not head then
		return
	end
	if not head._after then
		local mode = head._mode
		if mode == 0 then
			spawnListener(head._fn, ...)
		else
			local target = head._fn
			head._fn = nil
			head._signal = nil
			self._head = false
			self._tail = false
			self._oneShots = 0
			self._firstUnclaimed = false
			if mode == 2 then
				head.Connected = false
				head._before = nil
				head._after = nil
				spawnListener(target, ...)
			else
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
				if freeWaitNode == nil then
					freeWaitNode = head
				end
			end
		end
		return
	end
	if self._oneShots == 0 then
		dispatchFlat(self, self._seq, ...)
	else
		dispatchListFrom(self, head, false, self._seq, nil, ...)
	end
end

local function deliverSnapshot(self: any, ...: any)
	local head = self._head
	if not head then
		return
	end
	if not head._after then
		local mode = head._mode
		if mode == 0 then
			spawnSnapshot(self, head._fn, ...)
		else
			local target = head._fn
			head._fn = nil
			head._signal = nil
			self._head = false
			self._tail = false
			self._oneShots = 0
			self._firstUnclaimed = false
			if mode == 2 then
				head.Connected = false
				head._before = nil
				head._after = nil
				spawnSnapshot(self, target, ...)
			else
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
				if freeWaitNode == nil then
					freeWaitNode = head
				end
			end
		end
		return
	end
	fireSnapshotMulti(self, ...)
end

-- Limit total enqueues, not just queue length. A callback that continually
-- re-fires once would otherwise run forever with only one pending entry.
-- Queues are pure arrays with slot 1 storing the tail index (0 = overflow).
local MAX_NESTED_FIRES = 10000
local QUEUED_LIMIT = MAX_NESTED_FIRES * 2 + 1
local SNAPSHOT_LIMIT = MAX_NESTED_FIRES * 3 + 1

-- Track active ordered fires outside the signal table so Queued and Snapshot
-- signals keep the 7-field layout. The outermost fire uses `firingSig` /
-- `firingQueue`; deeper cross-signal fires use `firingMap`.
local firingSig: any = nil
local firingQueue: any = nil
local firingMap: { [any]: any } = {}
local freeQueue: any = nil

local function allocQueue(): { any }
	local q = freeQueue
	if q ~= nil then
		freeQueue = nil
	else
		q = table.create(10)
	end
	q[1] = 1
	return q
end

local function enqueueQueued(queue: { any }, ...: any)
	local tail = queue[1]
	if tail == 0 or tail >= QUEUED_LIMIT then
		queue[1] = 0
		return
	end
	local n = select("#", ...)
	queue[tail + 1] = n
	queue[tail + 2] = if n <= 1 then ... else table.pack(...)
	queue[1] = tail + 2
end

local function enqueueSnapshot(self: any, queue: { any }, ...: any)
	local tail = queue[1]
	if tail == 0 or tail >= SNAPSHOT_LIMIT then
		queue[1] = 0
		return
	end
	local n = select("#", ...)
	queue[tail + 1] = n
	queue[tail + 2] = if n <= 1 then ... else table.pack(...)
	queue[1] = tail + 3
	-- Only suspend a direct, yieldable Snapshot listener. Calls from other
	-- signals, Wait threads or non-yieldable contexts enqueue and return.
	local active = activeSnapThread
	if active and activeSnapSig == self and active == coroutine.running() and coroutine.isyieldable() then
		queue[tail + 3] = active
		coroutine.yield()
	end
end

local function drainQueued(self: any, queue: { any }): boolean
	local index = 2
	while index <= queue[1] do
		local n = queue[index]
		local payload = queue[index + 1]
		queue[index] = nil
		queue[index + 1] = nil
		index += 2
		if n == 1 then
			deliverQueued(self, payload)
		elseif n == 0 then
			deliverQueued(self)
		else
			deliverQueued(self, table.unpack(payload, 1, n))
		end
	end
	local tail = queue[1]
	if tail == 0 then
		return true
	end
	if tail <= 25 and freeQueue == nil then
		freeQueue = queue
	end
	return false
end

local function drainSnapshot(self: any, queue: { any }): boolean
	local index = 2
	while index <= queue[1] do
		local n = queue[index]
		local payload = queue[index + 1]
		local caller = queue[index + 2]
		queue[index] = nil
		queue[index + 1] = nil
		queue[index + 2] = nil
		index += 3
		if n == 1 then
			deliverSnapshot(self, payload)
		elseif n == 0 then
			deliverSnapshot(self)
		else
			deliverSnapshot(self, table.unpack(payload, 1, n))
		end
		-- Snapshot's calling listener can now observe its nested delivery.
		-- Resuming a worker can enqueue more fires, so keep draining iteratively.
		if queue[1] == 0 then
			return true
		end
		if caller and coroutine.status(caller) == "suspended" then
			local prevSig = activeSnapSig
			local prevThread = activeSnapThread
			activeSnapSig = self
			activeSnapThread = caller
			local ok, err = coroutine.resume(caller)
			activeSnapSig = prevSig
			activeSnapThread = prevThread
			if not ok then
				warnFn("Signal listener error:\n" .. tostring(err))
			end
		end
	end
	local tail = queue[1]
	if tail == 0 then
		return true
	end
	if tail <= 25 and freeQueue == nil then
		freeQueue = queue
	end
	return false
end

local function fireQueued(self: any, ...: any)
	if firingSig ~= nil then
		if firingSig == self then
			local q = firingQueue
			if q == nil then
				q = allocQueue()
				firingQueue = q
			end
			enqueueQueued(q, ...)
			return
		end
		local q = firingMap[self]
		if q ~= nil then
			if q == true then
				q = allocQueue()
				firingMap[self] = q
			end
			enqueueQueued(q, ...)
			return
		end
		local head = self._head
		if not head then
			return
		end
		firingMap[self] = true
		if not head._after and head._mode == 0 then
			spawnListener(head._fn, ...)
		else
			deliverQueued(self, ...)
		end
		local mq = firingMap[self]
		if mq ~= true then
			local overflow = drainQueued(self, mq)
			firingMap[self] = nil
			if overflow then
				error(`Signal: exceeded {MAX_NESTED_FIRES} nested fires`, 2)
			end
		else
			firingMap[self] = nil
		end
		return
	end
	local head = self._head
	if not head then
		return
	end
	firingSig = self
	if not head._after then
		local mode = head._mode
		if mode == 0 then
			spawnListener(head._fn, ...)
		else
			local target = head._fn
			head._fn = nil
			head._signal = nil
			self._head = false
			self._tail = false
			self._oneShots = 0
			self._firstUnclaimed = false
			if mode == 2 then
				head.Connected = false
				head._before = nil
				head._after = nil
				spawnListener(target, ...)
			else
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
				if freeWaitNode == nil then
					freeWaitNode = head
				end
			end
		end
	elseif self._oneShots == 0 then
		dispatchFlat(self, self._seq, ...)
	else
		dispatchListFrom(self, head, false, self._seq, nil, ...)
	end
	local q = firingQueue
	if q ~= nil then
		local overflow = drainQueued(self, q)
		firingQueue = nil
		firingSig = nil
		if overflow then
			error(`Signal: exceeded {MAX_NESTED_FIRES} nested fires`, 2)
		end
		return
	end
	firingSig = nil
end

local function fireSnapshotOrdered(self: any, ...: any)
	if firingSig ~= nil then
		if firingSig == self then
			local q = firingQueue
			if q == nil then
				q = allocQueue()
				firingQueue = q
			end
			enqueueSnapshot(self, q, ...)
			return
		end
		local q = firingMap[self]
		if q ~= nil then
			if q == true then
				q = allocQueue()
				firingMap[self] = q
			end
			enqueueSnapshot(self, q, ...)
			return
		end
		local head = self._head
		if not head then
			return
		end
		firingMap[self] = true
		if not head._after and head._mode == 0 then
			spawnSnapshot(self, head._fn, ...)
		else
			deliverSnapshot(self, ...)
		end
		local mq = firingMap[self]
		if mq ~= true then
			local overflow = drainSnapshot(self, mq)
			firingMap[self] = nil
			if overflow then
				error(`Signal: exceeded {MAX_NESTED_FIRES} nested fires`, 2)
			end
		else
			firingMap[self] = nil
		end
		return
	end
	local head = self._head
	if not head then
		return
	end
	firingSig = self
	if not head._after then
		local mode = head._mode
		if mode == 0 then
			spawnSnapshot(self, head._fn, ...)
		else
			local target = head._fn
			head._fn = nil
			head._signal = nil
			self._head = false
			self._tail = false
			self._oneShots = 0
			self._firstUnclaimed = false
			if mode == 2 then
				head.Connected = false
				head._before = nil
				head._after = nil
				spawnSnapshot(self, target, ...)
			else
				if coroutine.status(target) == "suspended" then
					taskSpawn(target, ...)
				end
				if freeWaitNode == nil then
					freeWaitNode = head
				end
			end
		end
	else
		fireSnapshotMulti(self, ...)
	end
	local q = firingQueue
	if q ~= nil then
		local overflow = drainSnapshot(self, q)
		firingQueue = nil
		firingSig = nil
		if overflow then
			error(`Signal: exceeded {MAX_NESTED_FIRES} nested fires`, 2)
		end
		return
	end
	firingSig = nil
end

-- Select dispatch once at construction. Both entry points respect FIFO so
-- FireImmediate cannot accidentally bypass a queue or invalidate a snapshot.
local function orderedMethods(fireFn: any)
	local methods = table.clone(Signal)
	methods.__index = methods
	methods.Fire = fireFn
	methods.FireImmediate = fireFn
	methods._deliver = fireFn
	return methods
end

QueuedSignal = orderedMethods(fireQueued)
SnapshotSignal = orderedMethods(fireSnapshotOrdered)

-- Test hook: force how `Fire` delivers ("Immediate" or "Deferred"), or pass
-- nil to detect it again on the next Fire. FireImmediate is unaffected.
function Signal._setFireBehavior(behavior: string?)
	if behavior == nil then
		deferredFire = nil
		Signal.Fire = fireDetect
	elseif behavior == "Immediate" then
		deferredFire = false
		Signal.Fire = fireImmediate
	elseif behavior == "Deferred" then
		if taskDefer == nil then
			error("Signal: Deferred fire needs task.defer", 2)
		end
		deferredFire = true
		Signal.Fire = fireDeferred
	else
		error(`Signal: unknown fire behavior {tostring(behavior)}`, 2)
	end
end

Signal.runOwned = runOwned

-- For libraries built on this module; not part of the stable API.
Signal._deliver = fireImmediate
Signal._spawn = spawnListener
Signal._runOwned = runOwned
Signal._errorHandler = errorHandler
Signal._warnFn = warnFn

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	ConnectAsync: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Wait: (self: Signal<T...>) -> T...,
	Fire: (self: Signal<T...>, T...) -> (),
	FireImmediate: (self: Signal<T...>, T...) -> (),
	DisconnectAll: (self: Signal<T...>) -> (),
	Destroy: (self: Signal<T...>) -> (),
}

export type Nuntiare = {
	new: <T...>(mode: DispatchMode?) -> Signal<T...>,
	runOwned: (job: (any, any, any) -> ...any, a: any?, b: any?, c: any?) -> any,
	_deliver: (self: any, ...any) -> (),
	_spawn: (fn: (...any) -> (), ...any) -> (),
	_runOwned: (job: (any, any, any) -> ...any, a: any?, b: any?, c: any?) -> any,
	_errorHandler: (err: any) -> string,
	_warnFn: (...any) -> (),
	_setFireBehavior: (behavior: string?) -> (),
}

return (Signal :: any) :: Nuntiare
