--!native
--!optimize 2
-- Purgare: fast, strictly typed cleanup and resource lifecycle management for
-- Roblox. https://github.com/struere/purgare (MIT)
--
-- Lifecycle guarantees:
--   * Deterministic LIFO cleanup order (reverse acquisition order), preserved
--     even across arbitrary Remove, Detach, and keyed Set replacements.
--   * Error isolation: a throwing cleanup callback (or throwing __index at
--     teardown) warns with a full traceback and never prevents remaining tasks
--     from cleaning or leaves the cleaner stuck in a cleaning state.
--   * Self-cancelling thread safety: a tracked thread that calls Clean/Destroy
--     does not crash with "cannot cancel thread"; cancellation is deferred so
--     it cancels only if the thread yields later and is a no-op if it finishes.
--   * Auto-pruning async tasks: Spawn, Delay, Defer, Once, and AddPromise all
--     detach automatically when completed/settled (in O(1) via slot hints), so
--     long-lived cleaners never accumulate dead threads, connections, or promises.
--   * Leak-proof post-Destroy semantics: Clean() resets the cleaner for reuse;
--     Destroy() permanently tears it down so any late async Add/Set/Connect/
--     Spawn/Delay/Defer/AddPromise/Extend immediately cleans or skips the late
--     resource instead of leaking it.
--   * Re-entrancy safe: recursive Clean() is a no-op; Remove/Detach during
--     cleanup skips pending tasks; Add/Set/helpers during cleanup prune stale
--     keys and are drained cleanly.
--   * Zero steady-state backing allocations: pooled packed flat arrays
--     `[obj, kind, ...]`, pooled lazy key maps, integer dispatch tags, a
--     7-field false-sentinel instance layout (8-slot Luau DUPTABLE), and
--     adaptive O(1) indexing for large cleaners under heavy Remove/Detach.

local Purgare = {}
Purgare.__index = Purgare
Purgare.VERSION = "0.1.2"

local hasTask = type(task) == "table" and type(task.cancel) == "function"
local taskCancel: (thread) -> () = if hasTask then task.cancel else coroutine.close
local taskSpawn: (any, ...any) -> thread = if hasTask and type(task.spawn) == "function"
	then task.spawn :: any
	else function(fn: any, ...: any): thread
		local co = coroutine.create(fn)
		coroutine.resume(co, ...)
		return co
	end
local taskDelay: ((number, any, ...any) -> thread)? = if hasTask and type(task.delay) == "function"
	then task.delay :: any
	else nil
local taskDefer: ((any, ...any) -> thread)? = if hasTask and type(task.defer) == "function"
	then task.defer :: any
	else nil
local hasDebugTraceback = type(debug) == "table" and type(debug.traceback) == "function"
local warnFn: (...any) -> () = if type(warn) == "function" then warn else print

local function errorHandler(err: any): string
	if hasDebugTraceback then
		return debug.traceback(tostring(err), 2)
	end
	return tostring(err)
end

local function noop() end

local DEAD_CONNECTION = table.freeze({
	Connected = false,
	Disconnect = noop,
})

local DEAD_THREAD = coroutine.create(noop)
coroutine.resume(DEAD_THREAD)

-- Built-in cleanup dispatch tags (numbers); custom disposers store a function
-- directly (`kind(obj)`) and custom method names store a string (`obj[kind](obj)`).
-- Instance and table `:Destroy()` share KIND_DESTROY; RBXScriptConnection and
-- table `:Disconnect()` share KIND_DISCONNECT for single-branch dispatch.
local KIND_NONE = 0
local KIND_FN = 1
local KIND_DESTROY = 2
local KIND_DISCONNECT = 3
local KIND_THREAD = 4
local KIND_CHILD = 5
local KIND_RENDER_STEP = 6
local KIND_LOWER_DESTROY = 7
local KIND_LOWER_DISCONNECT = 8
local KIND_CLEAN = 9
local KIND_CLEANUP = 10
local KIND_DO_CLEANING = 11
local KIND_CANCEL = 12
local KIND_UPPER_CANCEL = 13

-- Bitmask encoded in `_state` so the common alive/unindexed/non-cleaning path
-- is a single `state ~= 0` check:
--   bit 0 (1): cleaning
--   bit 1 (2): indexed (has an active entry in weak-keyed `objIndex` map)
--   bit 2 (4): destroyed (checked as `state >= 4`)
local STATE_IDLE = 0
local STATE_CLEANING = 1
local STATE_INDEXED = 2
local STATE_DESTROYED = 4

local MAX_REENTRANT_CLEAN_STEPS = 10000
local INDEX_THRESHOLD_LEN = 64 -- 32 live+dead items before lazily building O(1) object index
local COMPACT_MIN_DEAD = 16

-- Weak-keyed side-table holding lazy `object -> slot` indices ONLY for large
-- cleaners (>= 32 items) that actually call Remove(obj)/Detach(obj). Keeps
-- Purgare at 7 fields (8-slot DUPTABLE) with zero overhead on normal cleaners.
-- Each inner index is also weak-keyed (`WEAK_KEYS_MT`) so removed duplicates
-- (`-1`) are immediately GC-eligible without waiting for compaction or Clean().
local WEAK_KEYS_MT = table.freeze({ __mode = "k" })
local objIndex: { [any]: { [any]: number } } = setmetatable({}, WEAK_KEYS_MT) :: any

-- Bounded pools for cleared internal backing tables (never exposed to callers).
-- One hot slot plus a small overflow stack eliminates heap allocations and
-- array/hash resizes across steady-state Clean() and Destroy() cycles while
-- bounding retained empty buffer memory.
local MAX_ITEMS_POOL = 31
local MAX_POOLED_ITEMS_LEN = 256
local hotItems: { any }? = nil
local freeItems: { { any } } = table.create(MAX_ITEMS_POOL)
local freeItemsCount = 0

local MAX_KEYS_POOL = 15
local hotKeys: { [any]: number }? = nil
local freeKeys: { { [any]: number } } = table.create(MAX_KEYS_POOL)
local freeKeysCount = 0

local function acquireItems(): { any }
	local items = hotItems
	if items ~= nil then
		hotItems = nil
		return items
	end
	if freeItemsCount > 0 then
		items = freeItems[freeItemsCount]
		freeItems[freeItemsCount] = nil :: any
		freeItemsCount -= 1
		return items :: { any }
	end
	return table.create(8)
end

local function releaseItems(items: { any }, peakLen: number)
	table.clear(items)
	if peakLen > MAX_POOLED_ITEMS_LEN then
		return
	end
	if hotItems == nil then
		hotItems = items
	elseif freeItemsCount < MAX_ITEMS_POOL then
		freeItemsCount += 1
		freeItems[freeItemsCount] = items
	end
end

local function acquireKeys(): { [any]: number }
	local keys = hotKeys
	if keys ~= nil then
		hotKeys = nil
		return keys
	end
	if freeKeysCount > 0 then
		keys = freeKeys[freeKeysCount]
		freeKeys[freeKeysCount] = nil :: any
		freeKeysCount -= 1
		return keys :: { [any]: number }
	end
	return {}
end

local function releaseKeys(keys: { [any]: number })
	table.clear(keys)
	if hotKeys == nil then
		hotKeys = keys
	elseif freeKeysCount < MAX_KEYS_POOL then
		freeKeysCount += 1
		freeKeys[freeKeysCount] = keys
	end
end

local runService: any = nil
local function getRunService(): any
	if runService == nil then
		if game == nil then
			return nil
		end
		runService = game:GetService("RunService")
	end
	return runService
end

local function cancelIfSuspended(t: thread)
	if coroutine.status(t) == "suspended" then
		taskCancel(t)
	end
end

local function cancelThread(t: thread)
	local status = coroutine.status(t)
	if status == "suspended" then
		taskCancel(t)
	elseif status ~= "dead" and taskDefer ~= nil then
		-- Thread is "running" or "normal" (currently on the call stack).
		-- Calling task.cancel synchronously would throw "cannot cancel thread".
		taskDefer(cancelIfSuspended, t)
	end
end

local function detectMethodSafe(object: any): number?
	local ok, v = pcall(function()
		return object.Destroy
	end)
	if ok and type(v) == "function" then
		return KIND_DESTROY
	end
	ok, v = pcall(function()
		return object.Disconnect
	end)
	if ok and type(v) == "function" then
		return KIND_DISCONNECT
	end
	ok, v = pcall(function()
		return object.destroy
	end)
	if ok and type(v) == "function" then
		return KIND_LOWER_DESTROY
	end
	ok, v = pcall(function()
		return object.disconnect
	end)
	if ok and type(v) == "function" then
		return KIND_LOWER_DISCONNECT
	end
	ok, v = pcall(function()
		return object.Clean
	end)
	if ok and type(v) == "function" then
		return KIND_CLEAN
	end
	ok, v = pcall(function()
		return object.Cleanup
	end)
	if ok and type(v) == "function" then
		return KIND_CLEANUP
	end
	ok, v = pcall(function()
		return object.DoCleaning
	end)
	if ok and type(v) == "function" then
		return KIND_DO_CLEANING
	end
	ok, v = pcall(function()
		return object.cancel
	end)
	if ok and type(v) == "function" then
		return KIND_CANCEL
	end
	ok, v = pcall(function()
		return object.Cancel
	end)
	if ok and type(v) == "function" then
		return KIND_UPPER_CANCEL
	end
	return nil
end

-- Errors here report the caller of Add or Set, two levels up. The unused `...` keeps
-- that true: Luau never inlines a variadic function, and inlining would remove a level.
-- Raising in Add and Set instead costs Set 8-10% as native code.
local function resolveKindSlow(object: any, cleanup: any, ...: any): any
	if cleanup ~= nil then
		local ct = type(cleanup)
		if ct == "function" then
			return cleanup
		elseif ct == "string" then
			local ot = type(object)
			if ot == "table" or ot == "userdata" then
				local ok, method = pcall(function()
					return object[cleanup]
				end)
				if ok and type(method) == "function" then
					return cleanup
				end
			end
			error(`Purgare: cleanup method "{cleanup}" is not a function on {typeof(object)}`, 3)
		end
		error(`Purgare: cleanup must be a string or function, got {typeof(cleanup)}`, 3)
	end

	local t = type(object)
	if t == "table" then
		local mt = getmetatable(object)
		local kind: number? = nil
		if mt == nil or type(mt) ~= "table" or type(mt.__index) ~= "function" then
			if type(object.destroy) == "function" then
				kind = KIND_LOWER_DESTROY
			elseif type(object.disconnect) == "function" then
				kind = KIND_LOWER_DISCONNECT
			elseif type(object.Clean) == "function" then
				kind = KIND_CLEAN
			elseif type(object.Cleanup) == "function" then
				kind = KIND_CLEANUP
			elseif type(object.DoCleaning) == "function" then
				kind = KIND_DO_CLEANING
			elseif type(object.cancel) == "function" then
				kind = KIND_CANCEL
			elseif type(object.Cancel) == "function" then
				kind = KIND_UPPER_CANCEL
			end
		else
			kind = detectMethodSafe(object)
		end
		if kind ~= nil then
			return kind
		end
		if type(mt) == "table" and mt.__call ~= nil then
			return KIND_FN
		end
		error(
			"Purgare: table has no recognised cleanup method (Destroy, Disconnect, Clean, Cleanup, cancel, or __call)",
			3
		)
	elseif t == "userdata" then
		local rbxType = typeof(object)
		if rbxType == "Instance" then
			return KIND_DESTROY
		elseif rbxType == "RBXScriptConnection" then
			return KIND_DISCONNECT
		end
		local kind = detectMethodSafe(object)
		if kind ~= nil then
			return kind
		end
		error(`Purgare: unsupported userdata type "{rbxType}"`, 3)
	end
	error(`Purgare: cannot clean value of type "{typeof(object)}"`, 3)
end

-- Module-level thunks keep method lookup INSIDE xpcall so a throwing __index
-- or mutated method can never escape error isolation.
local function callDestroy(obj: any)
	obj:Destroy()
end

local function callDisconnect(obj: any)
	obj:Disconnect()
end

local function runItem(obj: any, kind: any)
	if kind == KIND_FN then
		obj()
	elseif kind == KIND_DESTROY then
		obj:Destroy()
	elseif kind == KIND_DISCONNECT then
		obj:Disconnect()
	elseif kind == KIND_THREAD then
		cancelThread(obj)
	elseif kind == KIND_CHILD then
		obj._parent = false
		obj._parentIndex = 0
		obj:Destroy()
	elseif kind == KIND_RENDER_STEP then
		local rs = getRunService()
		if rs == nil then
			error("Purgare: BindToRenderStep requires RunService", 2)
		end
		rs:UnbindFromRenderStep(obj)
	elseif kind == KIND_LOWER_DESTROY then
		obj:destroy()
	elseif kind == KIND_LOWER_DISCONNECT then
		obj:disconnect()
	elseif kind == KIND_CLEAN then
		obj:Clean()
	elseif kind == KIND_CLEANUP then
		obj:Cleanup()
	elseif kind == KIND_DO_CLEANING then
		obj:DoCleaning()
	elseif kind == KIND_CANCEL then
		obj:cancel()
	elseif kind == KIND_UPPER_CANCEL then
		obj:Cancel()
	elseif type(kind) == "function" then
		kind(obj)
	elseif type(kind) == "string" then
		obj[kind](obj)
	end
end

local function runSafe(obj: any, kind: any)
	local ok: boolean, err: any
	if kind == KIND_FN then
		ok, err = xpcall(obj, errorHandler)
	elseif kind == KIND_DESTROY then
		ok, err = xpcall(callDestroy, errorHandler, obj)
	elseif kind == KIND_DISCONNECT then
		ok, err = xpcall(callDisconnect, errorHandler, obj)
	else
		ok, err = xpcall(runItem, errorHandler, obj, kind)
	end
	if not ok then
		warnFn("Purgare cleanup error:\n" .. tostring(err))
	end
end

local function pruneStaleKeys(keys: { [any]: number }, len: number)
	for k, s in keys do
		if s > len then
			keys[k] = nil
		end
	end
end

local function indexAdd(self: any, obj: any, slot: number)
	local idx = objIndex[self]
	if idx == nil then
		return
	end
	if idx[obj] == nil then
		idx[obj] = slot
	else
		-- Duplicate object: mark -1 so Remove/Detach scans for the newest slot.
		idx[obj] = -1
	end
end

local function buildObjIndex(self: any): { [any]: number }
	local items = self._items
	local len = self._size
	local idx: { [any]: number } = setmetatable({}, WEAK_KEYS_MT) :: any
	for i = 1, len, 2 do
		if items[i + 1] ~= KIND_NONE then
			local obj = items[i]
			if idx[obj] == nil then
				idx[obj] = i
			else
				idx[obj] = -1
			end
		end
	end
	objIndex[self] = idx
	self._state = bit32.bor(self._state, STATE_INDEXED)
	return idx
end

-- Slow-path bookkeeping executed ONLY when `_state ~= STATE_IDLE` (cleaning or
-- indexed) on a live insertion. Never runs on the common `state == 0` path.
local function onInsertNonIdle(self: any, state: number, obj: any, slot: number)
	if bit32.band(state, STATE_CLEANING) ~= 0 and self._named then
		pruneStaleKeys(self._named, slot - 1)
	end
	if bit32.band(state, STATE_INDEXED) ~= 0 then
		indexAdd(self, obj, slot)
	end
end

local function compact(self: any)
	local items = self._items
	local len = self._size
	local keys = self._named
	local remap: { [number]: number }? = if keys then {} else nil
	local idx = if bit32.band(self._state, STATE_INDEXED) ~= 0 then objIndex[self] else nil
	if idx ~= nil then
		table.clear(idx)
	end
	local write = 0
	for read = 1, len, 2 do
		local kind = items[read + 1]
		if kind ~= KIND_NONE then
			local dst = write + 1
			write += 2
			local obj = items[read]
			if remap ~= nil then
				remap[read] = dst
			end
			if idx ~= nil then
				if idx[obj] == nil then
					idx[obj] = dst
				else
					idx[obj] = -1
				end
			end
			if dst ~= read then
				items[dst] = obj
				items[dst + 1] = kind
				items[read] = nil
				items[read + 1] = nil
				if kind == KIND_CHILD then
					obj._parentIndex = dst
				end
			end
		else
			items[read] = nil
			items[read + 1] = nil
		end
	end
	if remap ~= nil then
		for k, oldSlot in keys do
			keys[k] = remap[oldSlot]
		end
	end
	self._size = write
	self._dead = 0
end

local function clearSlot(self: any, slot: number, knownKey: any?): (any, any)
	local items = self._items
	local obj = items[slot]
	local kind = items[slot + 1]
	local keys = self._named
	if keys then
		if knownKey ~= nil then
			keys[knownKey] = nil
		else
			for k, s in keys do
				if s == slot then
					keys[k] = nil
					break
				end
			end
		end
	end
	local state = self._state
	if bit32.band(state, STATE_INDEXED) ~= 0 then
		local idx = objIndex[self]
		if idx ~= nil and idx[obj] == slot then
			idx[obj] = nil
		end
	end
	if kind == KIND_CHILD then
		obj._parent = false
		obj._parentIndex = 0
	end
	local len = self._size
	if slot == len - 1 then
		items[slot] = nil
		items[slot + 1] = nil
		local newLen = len - 2
		while newLen > 0 and items[newLen] == KIND_NONE do
			items[newLen - 1] = nil
			items[newLen] = nil
			newLen -= 2
			self._dead -= 1
		end
		self._size = newLen
	else
		items[slot] = false
		items[slot + 1] = KIND_NONE
		local dead = self._dead + 1
		self._dead = dead
		if dead >= COMPACT_MIN_DEAD and dead * 4 >= len and bit32.band(state, STATE_CLEANING) == 0 then
			compact(self)
		end
	end
	return obj, kind
end

local function findLastSlot(self: any, object: any): number?
	local len = self._size
	if len == 0 then
		return nil
	end
	local items = self._items
	local state = self._state
	local dupIdx: { [any]: number }? = nil
	if bit32.band(state, STATE_INDEXED) ~= 0 then
		local idx = objIndex[self]
		if idx ~= nil then
			local slot = idx[object]
			if slot == nil then
				return nil
			end
			if slot > 0 then
				if slot <= len and items[slot] == object and items[slot + 1] ~= KIND_NONE then
					return slot
				end
				idx[object] = nil
				return nil
			end
			-- `slot == -1`: duplicate object; fall through to reverse scan.
			dupIdx = idx
		end
	elseif len >= INDEX_THRESHOLD_LEN and bit32.band(state, STATE_CLEANING) == 0 then
		local idx = buildObjIndex(self)
		local slot = idx[object]
		if slot == nil then
			return nil
		end
		if slot > 0 then
			return slot
		end
		dupIdx = idx
	end
	for i = len - 1, 1, -2 do
		if items[i] == object and items[i + 1] ~= KIND_NONE then
			return i
		end
	end
	if dupIdx ~= nil then
		dupIdx[object] = nil
	end
	return nil
end

-- O(1) fast-path detach using a recorded slot hint; falls back to `findLastSlot`
-- (which itself is O(1) on indexed large cleaners) if compaction shifted slots.
local function detachHint(self: any, object: any, hintSlot: number): boolean
	local len = self._size
	if len == 0 then
		return false
	end
	local items = self._items
	if hintSlot <= len and items[hintSlot] == object and items[hintSlot + 1] ~= KIND_NONE then
		clearSlot(self, hintSlot, nil)
		return true
	end
	local slot = findLastSlot(self, object)
	if slot == nil then
		return false
	end
	clearSlot(self, slot, nil)
	return true
end

-- Module-level thread runners for Defer and Spawn (zero closures per call).
local function runTrackedThread(cleaner: any, hintSlot: number, fn: (...any) -> (), ...: any)
	local t = coroutine.running()
	local ok, err = xpcall(fn, errorHandler, ...)
	detachHint(cleaner, t, hintSlot)
	if not ok then
		warnFn("Purgare task error:\n" .. tostring(err))
	end
end

local activeSpawnThread: thread? = nil

local function runSpawnedThread(cleaner: any, fn: (...any) -> (), ...: any)
	local t = coroutine.running()
	activeSpawnThread = t
	local ok, err = xpcall(fn, errorHandler, ...)
	if activeSpawnThread == t then
		-- Finished synchronously before Spawn returned; never added to cleaner.
		activeSpawnThread = nil
	else
		cleaner:Detach(t)
	end
	if not ok then
		warnFn("Purgare task error:\n" .. tostring(err))
	end
end

local function setParentNil(inst: any)
	inst.Parent = nil
end

local function isAlreadyDestroyedInstance(instance: any): boolean
	if typeof(instance) ~= "Instance" or instance == game or instance.Parent ~= nil then
		return false
	end
	-- On Roblox, a live unparented Instance accepts `inst.Parent = nil` as a no-op,
	-- while a destroyed Instance throws "The Parent property of ... is locked".
	local ok = pcall(setParentNil, instance)
	return not ok
end

-- Field names matter here: a method whose name shares a hash slot with two or more fields
-- is slower to call. Check a change with tools/slots.luau in struere/discere.
-- Kept to 7 fields (7/8 load factor in an 8-slot Luau hash table) with non-nil
-- sentinels (`false` / `0`) so internal reads hit the table slot directly with
-- zero `__index` metatable fallthrough and zero rehash on `Extend()`.
-- `_items` packs `[obj1, kind1, obj2, kind2, ...]`.
function Purgare.new()
	return setmetatable({
		_items = false,
		_size = 0,
		_dead = 0,
		_named = false,
		_state = STATE_IDLE,
		_parent = false,
		_parentIndex = 0,
	}, Purgare)
end

function Purgare.is(value: unknown): boolean
	return type(value) == "table" and getmetatable(value :: any) == Purgare
end

function Purgare:Add(object: any, cleanup: any): any
	local kind: any
	if cleanup == nil then
		local t = type(object)
		if t == "function" then
			kind = KIND_FN
		elseif t == "table" then
			local mt = getmetatable(object)
			if mt == nil or type(mt) ~= "table" or type(mt.__index) ~= "function" then
				if type(object.Destroy) == "function" then
					kind = KIND_DESTROY
				elseif type(object.Disconnect) == "function" then
					kind = KIND_DISCONNECT
				else
					kind = resolveKindSlow(object, nil)
				end
			else
				kind = resolveKindSlow(object, nil)
			end
		elseif t == "thread" then
			kind = KIND_THREAD
		else
			kind = resolveKindSlow(object, nil)
		end
	else
		kind = resolveKindSlow(object, cleanup)
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		runSafe(object, kind)
		return object
	end
	local items = self._items
	if not items then
		items = hotItems
		if items ~= nil then
			hotItems = nil
		else
			items = acquireItems()
		end
		self._items = items
		items[1] = object
		items[2] = kind
		self._size = 2
		if state ~= STATE_IDLE then
			onInsertNonIdle(self, state, object, 1)
		end
		return object
	end
	local len = self._size
	local slot = len + 1
	items[slot] = object
	items[len + 2] = kind
	self._size = len + 2
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, object, slot)
	end
	return object
end

-- Whether `key` already holds `object`. While cleaning, a key can outlive its slot.
local function isKeyed(self: any, key: any, object: any): boolean
	local keys = self._named
	local slot = keys and keys[key]
	return slot ~= nil and slot ~= false and slot < self._size and self._items[slot] == object
end

function Purgare:Set(key: any, object: any, cleanup: any): any
	if key == nil then
		error("Purgare: Set key cannot be nil", 2)
	end
	if object == nil then
		self:RemoveKey(key)
		return nil
	end

	local kind: any
	if cleanup == nil then
		local t = type(object)
		if t == "function" then
			kind = KIND_FN
		elseif t == "table" then
			local mt = getmetatable(object)
			if mt == nil or type(mt) ~= "table" or type(mt.__index) ~= "function" then
				if type(object.Destroy) == "function" then
					kind = KIND_DESTROY
				elseif type(object.Disconnect) == "function" then
					kind = KIND_DISCONNECT
				end
			end
		elseif t == "thread" then
			kind = KIND_THREAD
		end
		if kind == nil then
			-- Its cleanup may have been given to an earlier Set, so look there first.
			if isKeyed(self, key, object) then
				return object
			end
			kind = resolveKindSlow(object, nil)
		end
	else
		kind = resolveKindSlow(object, cleanup)
	end

	local state = self._state
	if state >= STATE_DESTROYED then
		runSafe(object, kind)
		return object
	end

	local keys = self._named
	if keys then
		local len = self._size
		if state ~= STATE_IDLE and bit32.band(state, STATE_CLEANING) ~= 0 then
			pruneStaleKeys(keys, len)
		end
		local existingSlot = keys[key]
		if existingSlot ~= nil then
			local items = self._items
			local oldObj = items[existingSlot]
			if oldObj == object and cleanup == nil then
				return object
			end
			-- Fast path: replacing top-of-stack key updates in-place with zero map churn.
			if existingSlot == len - 1 then
				local oldKind = items[len]
				if oldKind == KIND_CHILD then
					oldObj._parent = false
					oldObj._parentIndex = 0
				end
				if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
					local idx = objIndex[self]
					if idx ~= nil then
						if idx[oldObj] == existingSlot then
							idx[oldObj] = nil
						end
						indexAdd(self, object, existingSlot)
					end
				end
				items[existingSlot] = object
				items[len] = kind
				if oldKind == KIND_DESTROY then
					local ok, err = xpcall(callDestroy, errorHandler, oldObj)
					if not ok then
						warnFn("Purgare cleanup error:\n" .. tostring(err))
					end
				elseif oldKind ~= KIND_NONE then
					runSafe(oldObj, oldKind)
				end
				return object
			end
			local oldKind: any
			oldObj, oldKind = clearSlot(self, existingSlot, key)
			len = self._size
			local slot = len + 1
			items[slot] = object
			items[len + 2] = kind
			self._size = len + 2
			keys[key] = slot
			if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
				indexAdd(self, object, slot)
			end
			if oldKind ~= KIND_NONE then
				runSafe(oldObj, oldKind)
			end
			return object
		end
	else
		keys = hotKeys
		if keys ~= nil then
			hotKeys = nil
		else
			keys = acquireKeys()
		end
		self._named = keys
	end

	local items = self._items
	if not items then
		items = hotItems
		if items ~= nil then
			hotItems = nil
		else
			items = acquireItems()
		end
		self._items = items
		items[1] = object
		items[2] = kind
		self._size = 2
		keys[key] = 1
		if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
			indexAdd(self, object, 1)
		end
		return object
	end
	local len = self._size
	local slot = len + 1
	items[slot] = object
	items[len + 2] = kind
	self._size = len + 2
	keys[key] = slot
	if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
		indexAdd(self, object, slot)
	end
	return object
end

function Purgare:Get(key: any): any
	local keys = self._named
	if not keys or key == nil then
		return nil
	end
	local slot = keys[key]
	if slot == nil or slot > self._size then
		return nil
	end
	local items = self._items
	if items[slot + 1] == KIND_NONE then
		return nil
	end
	return items[slot]
end

function Purgare:Remove(object: any): boolean
	if object == nil then
		return false
	end
	local slot = findLastSlot(self, object)
	if slot == nil then
		return false
	end
	local obj, kind = clearSlot(self, slot, nil)
	runSafe(obj, kind)
	return true
end

function Purgare:RemoveKey(key: any): boolean
	local keys = self._named
	if not keys or key == nil then
		return false
	end
	local slot = keys[key]
	if slot == nil then
		return false
	end
	if slot > self._size then
		keys[key] = nil
		return false
	end
	local obj, kind = clearSlot(self, slot, key)
	runSafe(obj, kind)
	return true
end

function Purgare:Detach(object: any): boolean
	if object == nil then
		return false
	end
	local slot = findLastSlot(self, object)
	if slot == nil then
		return false
	end
	clearSlot(self, slot, nil)
	return true
end

function Purgare:DetachKey(key: any): any
	local keys = self._named
	if not keys or key == nil then
		return nil
	end
	local slot = keys[key]
	if slot == nil then
		return nil
	end
	if slot > self._size then
		keys[key] = nil
		return nil
	end
	local obj = clearSlot(self, slot, key)
	return obj
end

function Purgare:Connect(signal: any, fn: (...any) -> ()): any
	if type(fn) ~= "function" then
		error(`Purgare: Connect expected function, got {typeof(fn)}`, 2)
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		return DEAD_CONNECTION
	end
	local conn = signal:Connect(fn)
	state = self._state
	if state >= STATE_DESTROYED then
		runSafe(conn, KIND_DISCONNECT)
		return conn
	end
	local items = self._items
	if not items then
		items = hotItems
		if items ~= nil then
			hotItems = nil
		else
			items = acquireItems()
		end
		self._items = items
		items[1] = conn
		items[2] = KIND_DISCONNECT
		self._size = 2
		if state ~= STATE_IDLE then
			onInsertNonIdle(self, state, conn, 1)
		end
		return conn
	end
	local len = self._size
	local slot = len + 1
	items[slot] = conn
	items[len + 2] = KIND_DISCONNECT
	self._size = len + 2
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, conn, slot)
	end
	return conn
end

function Purgare:Once(signal: any, fn: (...any) -> ()): any
	if type(fn) ~= "function" then
		error(`Purgare: Once expected function, got {typeof(fn)}`, 2)
	end
	if self._state >= STATE_DESTROYED then
		return DEAD_CONNECTION
	end
	local fired = false
	local conn: any = nil
	local hintSlot = 0
	conn = signal:Once(function(...: any)
		fired = true
		if conn ~= nil and hintSlot ~= 0 then
			detachHint(self, conn, hintSlot)
		end
		fn(...)
	end)
	if not fired and conn ~= nil then
		local state = self._state
		if state >= STATE_DESTROYED then
			runSafe(conn, KIND_DISCONNECT)
		else
			local items = self._items
			if not items then
				items = acquireItems()
				self._items = items
				items[1] = conn
				items[2] = KIND_DISCONNECT
				self._size = 2
				hintSlot = 1
			else
				local len = self._size
				hintSlot = len + 1
				items[hintSlot] = conn
				items[len + 2] = KIND_DISCONNECT
				self._size = len + 2
			end
			if state ~= STATE_IDLE then
				onInsertNonIdle(self, state, conn, hintSlot)
			end
		end
	end
	return conn
end

function Purgare:ConnectParallel(signal: any, fn: (...any) -> ()): any
	if type(fn) ~= "function" then
		error(`Purgare: ConnectParallel expected function, got {typeof(fn)}`, 2)
	end
	if self._state >= STATE_DESTROYED then
		return DEAD_CONNECTION
	end
	local conn = signal:ConnectParallel(fn)
	local state = self._state
	if state >= STATE_DESTROYED then
		runSafe(conn, KIND_DISCONNECT)
		return conn
	end
	local items = self._items
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = conn
		items[2] = KIND_DISCONNECT
		self._size = 2
		if state ~= STATE_IDLE then
			onInsertNonIdle(self, state, conn, 1)
		end
		return conn
	end
	local len = self._size
	local slot = len + 1
	items[slot] = conn
	items[len + 2] = KIND_DISCONNECT
	self._size = len + 2
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, conn, slot)
	end
	return conn
end

function Purgare:BindToRenderStep(name: string, priority: number, fn: (number) -> ())
	if type(name) ~= "string" then
		error(`Purgare: BindToRenderStep expected string name, got {typeof(name)}`, 2)
	end
	if type(priority) ~= "number" then
		error(`Purgare: BindToRenderStep expected number priority, got {typeof(priority)}`, 2)
	end
	if type(fn) ~= "function" then
		error(`Purgare: BindToRenderStep expected function, got {typeof(fn)}`, 2)
	end
	if self._state >= STATE_DESTROYED then
		return
	end
	local rs = getRunService()
	if rs == nil then
		error("Purgare: BindToRenderStep requires RunService", 2)
	end
	rs:BindToRenderStep(name, priority, fn)
	local state = self._state
	if state >= STATE_DESTROYED then
		rs:UnbindFromRenderStep(name)
		return
	end
	local items = self._items
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = name
		items[2] = KIND_RENDER_STEP
		self._size = 2
		if state ~= STATE_IDLE then
			onInsertNonIdle(self, state, name, 1)
		end
		return
	end
	local len = self._size
	local slot = len + 1
	items[slot] = name
	items[len + 2] = KIND_RENDER_STEP
	self._size = len + 2
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, name, slot)
	end
end

function Purgare:Construct(class: any, ...: any): any
	local obj: any
	local ct = type(class)
	if ct == "table" then
		if type(class.new) == "function" then
			obj = class.new(...)
		else
			obj = class(...)
		end
	elseif ct == "function" then
		obj = class(...)
	else
		error(`Purgare: Construct expected table or function, got {typeof(class)}`, 2)
	end
	return self:Add(obj)
end

function Purgare:Clone(instance: any): any
	local cloned = instance:Clone()
	if cloned == nil then
		error("Purgare: Clone failed (Instance is not Archivable)", 2)
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		runSafe(cloned, KIND_DESTROY)
		return cloned
	end
	local items = self._items
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = cloned
		items[2] = KIND_DESTROY
		self._size = 2
		if state ~= STATE_IDLE then
			onInsertNonIdle(self, state, cloned, 1)
		end
		return cloned
	end
	local len = self._size
	local slot = len + 1
	items[slot] = cloned
	items[len + 2] = KIND_DESTROY
	self._size = len + 2
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, cloned, slot)
	end
	return cloned
end

function Purgare:Spawn(fn: (...any) -> (), ...: any): thread
	if type(fn) ~= "function" then
		error(`Purgare: Spawn expected function, got {typeof(fn)}`, 2)
	end
	if self._state >= STATE_DESTROYED then
		return DEAD_THREAD
	end
	local prev = activeSpawnThread
	activeSpawnThread = nil
	local thread = taskSpawn(runSpawnedThread, self, fn, ...)
	activeSpawnThread = prev
	if coroutine.status(thread) ~= "dead" then
		local state = self._state
		if state >= STATE_DESTROYED then
			cancelThread(thread)
		else
			local items = self._items
			local slot: number
			if not items then
				items = acquireItems()
				self._items = items
				items[1] = thread
				items[2] = KIND_THREAD
				self._size = 2
				slot = 1
			else
				local len = self._size
				slot = len + 1
				items[slot] = thread
				items[len + 2] = KIND_THREAD
				self._size = len + 2
			end
			if state ~= STATE_IDLE then
				onInsertNonIdle(self, state, thread, slot)
			end
		end
	end
	return thread
end

function Purgare:Delay(seconds: number, fn: (...any) -> (), ...: any): thread
	if type(seconds) ~= "number" then
		error(`Purgare: Delay expected number seconds, got {typeof(seconds)}`, 2)
	end
	if type(fn) ~= "function" then
		error(`Purgare: Delay expected function, got {typeof(fn)}`, 2)
	end
	if taskDelay == nil then
		error("Purgare: Delay requires task.delay", 2)
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		return DEAD_THREAD
	end
	local hintSlot = self._size + 1
	local thread: thread
	thread = (taskDelay :: any)(seconds, function(...: any)
		local ok, err = xpcall(fn, errorHandler, ...)
		detachHint(self, thread, hintSlot)
		if not ok then
			warnFn("Purgare task error:\n" .. tostring(err))
		end
	end, ...)
	local items = self._items
	local slot: number
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = thread
		items[2] = KIND_THREAD
		self._size = 2
		slot = 1
	else
		local len = self._size
		slot = len + 1
		items[slot] = thread
		items[len + 2] = KIND_THREAD
		self._size = len + 2
	end
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, thread, slot)
	end
	return thread
end

function Purgare:Defer(fn: (...any) -> (), ...: any): thread
	if type(fn) ~= "function" then
		error(`Purgare: Defer expected function, got {typeof(fn)}`, 2)
	end
	if taskDefer == nil then
		error("Purgare: Defer requires task.defer", 2)
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		return DEAD_THREAD
	end
	local hintSlot = self._size + 1
	local thread = (taskDefer :: any)(runTrackedThread, self, hintSlot, fn, ...)
	local items = self._items
	local slot: number
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = thread
		items[2] = KIND_THREAD
		self._size = 2
		slot = 1
	else
		local len = self._size
		slot = len + 1
		items[slot] = thread
		items[len + 2] = KIND_THREAD
		self._size = len + 2
	end
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, thread, slot)
	end
	return thread
end

function Purgare:AddPromise(promise: any): any
	if
		type(promise) ~= "table"
		or type(promise.getStatus) ~= "function"
		or type(promise.finally) ~= "function"
		or type(promise.cancel) ~= "function"
	then
		error("Purgare: AddPromise expected a Promise with getStatus, finally, and cancel", 2)
	end
	if promise:getStatus() ~= "Started" then
		return promise
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		runSafe(promise, KIND_CANCEL)
		return promise
	end
	local hintSlot: number
	local items = self._items
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = promise
		items[2] = KIND_CANCEL
		self._size = 2
		hintSlot = 1
	else
		local len = self._size
		hintSlot = len + 1
		items[hintSlot] = promise
		items[len + 2] = KIND_CANCEL
		self._size = len + 2
	end
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, promise, hintSlot)
	end
	local observer = promise:finally(function()
		detachHint(self, promise, hintSlot)
	end)
	if type(observer) == "table" and type(observer.catch) == "function" then
		observer:catch(noop)
	end
	return promise
end

function Purgare:Extend(key: any?)
	local state = self._state
	if state >= STATE_DESTROYED then
		return setmetatable({
			_items = false,
			_size = 0,
			_dead = 0,
			_named = false,
			_state = STATE_DESTROYED,
			_parent = false,
			_parentIndex = 0,
		}, Purgare)
	end
	if key ~= nil then
		local keys = self._named
		local oldObj: any = nil
		local oldKind: any = KIND_NONE
		if keys then
			local len = self._size
			if state ~= STATE_IDLE and bit32.band(state, STATE_CLEANING) ~= 0 then
				pruneStaleKeys(keys, len)
			end
			local existingSlot = keys[key]
			if existingSlot ~= nil then
				oldObj, oldKind = clearSlot(self, existingSlot, key)
			end
		else
			keys = hotKeys
			if keys ~= nil then
				hotKeys = nil
			else
				keys = acquireKeys()
			end
			self._named = keys
		end
		local items = self._items
		local slot: number
		if not items then
			items = hotItems
			if items ~= nil then
				hotItems = nil
			else
				items = acquireItems()
			end
			self._items = items
			slot = 1
			self._size = 2
		else
			local len = self._size
			slot = len + 1
			self._size = len + 2
		end
		local child = setmetatable({
			_items = false,
			_size = 0,
			_dead = 0,
			_named = false,
			_state = STATE_IDLE,
			_parent = self,
			_parentIndex = slot,
		}, Purgare)
		items[slot] = child
		items[slot + 1] = KIND_CHILD
		keys[key] = slot
		if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
			indexAdd(self, child, slot)
		end
		if oldKind ~= KIND_NONE then
			runSafe(oldObj, oldKind)
		end
		return child
	end
	local items = self._items
	if not items then
		items = hotItems
		if items ~= nil then
			hotItems = nil
		else
			items = acquireItems()
		end
		self._items = items
		local child = setmetatable({
			_items = false,
			_size = 0,
			_dead = 0,
			_named = false,
			_state = STATE_IDLE,
			_parent = self,
			_parentIndex = 1,
		}, Purgare)
		items[1] = child
		items[2] = KIND_CHILD
		self._size = 2
		if state ~= STATE_IDLE then
			onInsertNonIdle(self, state, child, 1)
		end
		return child
	end
	local len = self._size
	local slot = len + 1
	local child = setmetatable({
		_items = false,
		_size = 0,
		_dead = 0,
		_named = false,
		_state = STATE_IDLE,
		_parent = self,
		_parentIndex = slot,
	}, Purgare)
	items[slot] = child
	items[len + 2] = KIND_CHILD
	self._size = len + 2
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, child, slot)
	end
	return child
end

function Purgare:AttachToInstance(instance: any): any
	if instance == nil then
		error("Purgare: AttachToInstance expected an Instance", 2)
	end
	if self._state >= STATE_DESTROYED then
		return DEAD_CONNECTION
	end
	if isAlreadyDestroyedInstance(instance) then
		self:Destroy()
		return DEAD_CONNECTION
	end
	local destroying = instance.Destroying
	if destroying == nil then
		error(`Purgare: AttachToInstance expected an Instance with Destroying, got {typeof(instance)}`, 2)
	end
	local conn = destroying:Connect(function()
		self:Destroy()
	end)
	local state = self._state
	if state >= STATE_DESTROYED then
		runSafe(conn, KIND_DISCONNECT)
		return conn
	end
	local items = self._items
	local slot: number
	if not items then
		items = acquireItems()
		self._items = items
		items[1] = conn
		items[2] = KIND_DISCONNECT
		self._size = 2
		slot = 1
	else
		local len = self._size
		slot = len + 1
		items[slot] = conn
		items[len + 2] = KIND_DISCONNECT
		self._size = len + 2
	end
	if state ~= STATE_IDLE then
		onInsertNonIdle(self, state, conn, slot)
	end
	return conn
end

function Purgare:WrapClean(): () -> ()
	return function()
		self:Clean()
	end
end

function Purgare:WrapDestroy(): () -> ()
	return function()
		self:Destroy()
	end
end

local function drain(self: any): number
	local items = self._items
	local len = self._size
	local peak = len
	local reentrant = 0
	while len > 0 do
		local slot = len - 1
		local kind = items[len]
		local obj = items[slot]
		local expectedLen = len - 2
		self._size = expectedLen
		if kind == KIND_FN then
			obj()
		elseif kind == KIND_DESTROY then
			obj:Destroy()
		elseif kind == KIND_DISCONNECT then
			obj:Disconnect()
		elseif kind == KIND_THREAD then
			cancelThread(obj)
		elseif kind == KIND_CHILD then
			-- Drain child directly inside parent's active xpcall (zero nested
			-- xpcalls across arbitrarily deep Extend() trees). Re-anchor `child`
			-- at `slot..len` while its own `_size > 0` so if a task inside `child`
			-- throws, parent's retry loop finishes draining `child` first.
			-- `_parentIndex` stays: a callback that takes the child out of this slot resets it.
			obj._parent = false
			-- The child may also be inside its own Clean(), which releases its array itself.
			local retried = bit32.band(obj._state, STATE_CLEANING) ~= 0
			local childLen = obj._size
			local childPeak = childLen
			if childLen > 0 then
				items[slot] = obj
				items[len] = KIND_CHILD
				self._size = len
				obj._state = STATE_DESTROYED + STATE_CLEANING
				childPeak = drain(obj)
				obj._dead = 0
				if obj._parentIndex == slot then
					if self._size == len then
						self._size = expectedLen
					else
						clearSlot(self, slot, nil)
					end
				end
			end
			obj._parentIndex = 0
			obj._state = STATE_DESTROYED
			objIndex[obj] = nil
			local childItems = obj._items
			if childItems then
				obj._items = false
				if retried then
					table.clear(childItems)
				else
					releaseItems(childItems, childPeak)
				end
			end
			local childKeys = obj._named
			if childKeys then
				obj._named = false
				releaseKeys(childKeys)
			end
		elseif kind == KIND_NONE then
			self._dead -= 1
		else
			runItem(obj, kind)
		end
		local curLen = self._size
		if curLen > expectedLen then
			reentrant += 1
			if reentrant > MAX_REENTRANT_CLEAN_STEPS then
				warnFn("Purgare: Clean exceeded maximum re-entrant steps; discarding remaining tasks")
				self._size = 0
				self._dead = 0
				return peak
			end
			if curLen > peak then
				peak = curLen
			end
		end
		len = curLen
	end
	return peak
end

function Purgare:Clean()
	local state = self._state
	if state ~= STATE_IDLE and bit32.band(state, STATE_CLEANING) ~= 0 then
		return
	end
	local len = self._size
	if len == 0 then
		if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
			objIndex[self] = nil
			self._state = bit32.band(state, bit32.bnot(STATE_INDEXED))
		end
		return
	end
	if state ~= STATE_IDLE and bit32.band(state, STATE_INDEXED) ~= 0 then
		objIndex[self] = nil
		state = bit32.band(state, bit32.bnot(STATE_INDEXED))
	end
	self._state = state + STATE_CLEANING
	local items = self._items
	local peakLen = len
	if len == 2 then
		-- Single-item fast path: bypass drain() loop while keeping every method
		-- lookup strictly inside xpcall.
		local obj = items[1]
		local kind = items[2]
		self._size = 0
		if kind == KIND_FN then
			local ok, err = xpcall(obj, errorHandler)
			if not ok then
				warnFn("Purgare cleanup error:\n" .. tostring(err))
			end
		elseif kind == KIND_DESTROY then
			local ok, err = xpcall(callDestroy, errorHandler, obj)
			if not ok then
				warnFn("Purgare cleanup error:\n" .. tostring(err))
			end
		elseif kind == KIND_DISCONNECT then
			local ok, err = xpcall(callDisconnect, errorHandler, obj)
			if not ok then
				warnFn("Purgare cleanup error:\n" .. tostring(err))
			end
		elseif kind == KIND_CHILD then
			-- drain() finishes a child that is already inside its own Clean().
			self._size = len
		elseif kind ~= KIND_NONE then
			local ok, err = xpcall(runItem, errorHandler, obj, kind)
			if not ok then
				warnFn("Purgare cleanup error:\n" .. tostring(err))
			end
		end
	end
	if self._size > 0 then
		local maxRetries = (len // 2) + MAX_REENTRANT_CLEAN_STEPS
		local retries = 0
		while self._size > 0 do
			local ok, res = xpcall(drain, errorHandler, self)
			if ok then
				if (res :: number) > peakLen then
					peakLen = res :: number
				end
			else
				warnFn("Purgare cleanup error:\n" .. tostring(res))
				if self._size > peakLen then
					peakLen = self._size
				end
				retries += 1
				if retries > maxRetries then
					warnFn("Purgare: Clean exceeded maximum re-entrant error retries; discarding remaining tasks")
					self._size = 0
					self._dead = 0
					break
				end
			end
		end
	end
	self._dead = 0
	self._items = false
	releaseItems(items, peakLen)
	local keys = self._named
	if keys then
		self._named = false
		releaseKeys(keys)
	end
	if self._state >= STATE_DESTROYED then
		self._state = STATE_DESTROYED
	else
		self._state = STATE_IDLE
	end
end

function Purgare:Destroy()
	local parent = self._parent
	if parent then
		local slot = self._parentIndex
		self._parent = false
		self._parentIndex = 0
		if slot ~= 0 and parent._items and parent._items[slot] == self then
			clearSlot(parent, slot, nil)
		end
	end
	local state = self._state
	if state >= STATE_DESTROYED then
		return
	end
	if state ~= STATE_IDLE then
		if bit32.band(state, STATE_CLEANING) ~= 0 then
			self._state = bit32.bor(state, STATE_DESTROYED)
			return
		end
		if bit32.band(state, STATE_INDEXED) ~= 0 then
			objIndex[self] = nil
		end
	end
	self._state = STATE_DESTROYED
	if self._size > 0 then
		self:Clean()
	else
		local items = self._items
		if items then
			self._items = false
			releaseItems(items, 0)
		end
		local keys = self._named
		if keys then
			self._named = false
			releaseKeys(keys)
		end
	end
end

function Purgare:Count(): number
	return (self._size // 2) - self._dead
end

function Purgare:IsCleaning(): boolean
	return bit32.band(self._state, STATE_CLEANING) ~= 0
end

function Purgare:IsDestroyed(): boolean
	return self._state >= STATE_DESTROYED
end

export type Connection = {
	Connected: boolean,
	Disconnect: (self: any) -> (),
}

export type Connectable<T...> = {
	Connect: (self: any, callback: (T...) -> ()) -> any,
}

export type Onceable<T...> = {
	Once: (self: any, callback: (T...) -> ()) -> any,
}

export type ParallelConnectable<T...> = {
	ConnectParallel: (self: any, callback: (T...) -> ()) -> any,
}

export type CleanupMethod<T = any> = string | ((T) -> ())

export type Constructible<T, A...> = { new: (A...) -> T } | (A...) -> T

export type PromiseLike = {
	getStatus: (self: any) -> string,
	finally: (self: any, fn: (...any) -> ...any) -> any,
	cancel: (self: any) -> (),
}

export type Purgare = {
	Add: <T>(self: Purgare, object: T, cleanup: CleanupMethod<T>?) -> T,
	Set: <T>(self: Purgare, key: any, object: T, cleanup: CleanupMethod<T>?) -> T,
	Get: (self: Purgare, key: any) -> any,
	Remove: (self: Purgare, object: any) -> boolean,
	RemoveKey: (self: Purgare, key: any) -> boolean,
	Detach: (self: Purgare, object: any) -> boolean,
	DetachKey: (self: Purgare, key: any) -> any,
	Connect: <T...>(self: Purgare, signal: Connectable<T...>, fn: (T...) -> ()) -> Connection,
	Once: <T...>(self: Purgare, signal: Onceable<T...>, fn: (T...) -> ()) -> Connection,
	ConnectParallel: <T...>(self: Purgare, signal: ParallelConnectable<T...>, fn: (T...) -> ()) -> Connection,
	BindToRenderStep: (self: Purgare, name: string, priority: number, fn: (deltaTime: number) -> ()) -> (),
	Construct: <T, A...>(self: any, class: Constructible<T, A...>, A...) -> T,
	Clone: <T>(self: Purgare, instance: T & Instance) -> T,
	Spawn: <A..., R...>(self: any, fn: (A...) -> R..., A...) -> thread,
	Delay: <A..., R...>(self: any, seconds: number, fn: (A...) -> R..., A...) -> thread,
	Defer: <A..., R...>(self: any, fn: (A...) -> R..., A...) -> thread,
	AddPromise: <P>(self: Purgare, promise: P & PromiseLike) -> P,
	Extend: (self: Purgare, key: any?) -> Purgare,
	AttachToInstance: (self: Purgare, instance: Instance) -> Connection,
	WrapClean: (self: Purgare) -> () -> (),
	WrapDestroy: (self: Purgare) -> () -> (),
	Clean: (self: Purgare) -> (),
	Destroy: (self: Purgare) -> (),
	Count: (self: Purgare) -> number,
	IsCleaning: (self: Purgare) -> boolean,
	IsDestroyed: (self: Purgare) -> boolean,
}

export type PurgareModule = {
	VERSION: string,
	new: () -> Purgare,
	is: (value: unknown) -> boolean,
}

return (Purgare :: any) :: PurgareModule
