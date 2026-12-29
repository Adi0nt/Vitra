--!native
--!optimize 2
-- Premere: fast, strictly typed keyboard chords, priority action routing,
-- keybind capture, and mouse/touch drag-gesture recognizers for Roblox and Luau.
-- https://github.com/struere/premere (MIT)
--
-- Design guarantees:
--   * Zero dependencies: single standalone module compatible with Roblox and Lune.
--   * Strict chord parsing: whitespace-tolerant, case-insensitive, canonical
--     formatting, bitmask matching, and fail-fast rejection of invalid or
--     duplicate modifiers and missing keys.
--   * Priority + LIFO routing: O(1) key-bucket dispatch with pre-sorted
--     descending priority and registration order (LIFO), active context stack,
--     TextBox and gameProcessed gating, xpcall error isolation, and lazy
--     InputBegan connect/disconnect with zero idle overhead.
--   * Purgare-compatible handles: Binding, Router, Capture, and DragRecognizer
--     all implement idempotent :Destroy().
--   * Unified mouse & touch dragging: MouseButton1 travel slop, Touch
--     hold-to-drag that yields back to scrolling on early swipe, UIScale-aware
--     scale multiplier, Escape/WindowFocusReleased cancellation, and click
--     suppression via :WasDragged() / :Suppressed().

export type Modifiers = {
	ctrl: boolean?,
	shift: boolean?,
	alt: boolean?,
	meta: boolean?,
}

export type ParsedChord = {
	key: Enum.KeyCode,
	ctrl: boolean,
	shift: boolean,
	alt: boolean,
	meta: boolean,
	mask: number,
	canonical: string,
}

export type InputConnection = {
	Disconnect: (self: any) -> (),
}

export type InputSignal = {
	Connect: (self: any, fn: (...any) -> ()) -> any,
}

export type InputAdapter = {
	InputBegan: InputSignal?,
	InputChanged: InputSignal?,
	InputEnded: InputSignal?,
	WindowFocusReleased: InputSignal?,
	IsKeyDown: ((self: any, keyCode: Enum.KeyCode) -> boolean)?,
	GetFocusedTextBox: ((self: any) -> any)?,
}

export type BindOptions = {
	enabled: (() -> boolean)?,
	context: string?,
	priority: number?,
	allowInTextBox: boolean?,
	allowProcessed: boolean?,
}

export type Binding = {
	Chord: ParsedChord,
	SetEnabled: (self: Binding, enabled: boolean) -> (),
	IsEnabled: (self: Binding) -> boolean,
	Destroy: (self: Binding) -> (),
}

export type RouterOptions = {
	Input: (UserInputService | InputAdapter)?,
}

export type Router = {
	Bind: (self: Router, chord: string | ParsedChord, callback: () -> (), options: BindOptions?) -> Binding,
	PushContext: (self: Router, name: string) -> (),
	PopContext: (self: Router, name: string?) -> string?,
	HasContext: (self: Router, name: string) -> boolean,
	GetContext: (self: Router) -> string?,
	Dispatch: (
		self: Router,
		keyCode: Enum.KeyCode,
		modifiers: Modifiers?,
		gameProcessed: boolean?,
		inTextBox: boolean?
	) -> boolean,
	BindingCount: (self: Router) -> number,
	IsDestroyed: (self: Router) -> boolean,
	Destroy: (self: Router) -> (),
}

export type CaptureKey = Enum.KeyCode | Enum.UserInputType

export type CaptureOptions = {
	onCapture: (key: CaptureKey) -> (),
	onCancel: (() -> ())?,
	cancelKey: Enum.KeyCode?,
	allowMouse: boolean?,
	allowProcessed: boolean?,
	filter: ((key: CaptureKey, input: any) -> boolean)?,
	Input: (UserInputService | InputAdapter)?,
}

export type Capture = {
	Start: (self: Capture) -> (),
	Cancel: (self: Capture) -> (),
	IsCapturing: (self: Capture) -> boolean,
	Destroy: (self: Capture) -> (),
}

export type DragState<T = any> = {
	input: any,
	inputType: Enum.UserInputType,
	payload: T,
	startPosition: Vector2,
	position: Vector2,
	delta: Vector2,
	totalDelta: Vector2,
	scale: number,
}

export type DragOptions<T = any> = {
	onStart: ((state: DragState<T>) -> ())?,
	onMove: ((state: DragState<T>) -> ())?,
	onEnd: ((state: DragState<T>) -> ())?,
	onCancel: ((state: DragState<T>) -> ())?,
	mouseSlop: number?,
	touchSlop: number?,
	touchHold: number?,
	scale: (() -> number)?,
	cancelKey: Enum.KeyCode?,
	Input: (UserInputService | InputAdapter)?,
}

export type DragRecognizer<T = any> = {
	Press: (self: DragRecognizer<T>, input: any, payload: T?) -> boolean,
	Cancel: (self: DragRecognizer<T>) -> (),
	IsDragging: (self: DragRecognizer<T>) -> boolean,
	IsPending: (self: DragRecognizer<T>) -> boolean,
	WasDragged: (self: DragRecognizer<T>) -> boolean,
	Suppressed: (self: DragRecognizer<T>, input: any?) -> boolean,
	Destroy: (self: DragRecognizer<T>) -> (),
}

export type Premere = {
	VERSION: string,
	parseChord: (chord: string) -> ParsedChord,
	formatChord: (parsed: ParsedChord) -> string,
	matchesChord: (chord: string | ParsedChord, keyCode: Enum.KeyCode, modifiers: Modifiers) -> boolean,
	newRouter: (options: RouterOptions?) -> Router,
	newCapture: (options: CaptureOptions) -> Capture,
	newDrag: <T>(options: DragOptions<T>?) -> DragRecognizer<T>,
}

local Premere = {}
Premere.VERSION = "0.1.1"

local MOD_CTRL = 1
local MOD_SHIFT = 2
local MOD_ALT = 4
local MOD_META = 8

local PHASE_IDLE = 0
local PHASE_PENDING = 1
local PHASE_DRAGGING = 2

local DEFAULT_MOUSE_SLOP = 5
local DEFAULT_TOUCH_SLOP = 10
local DEFAULT_TOUCH_HOLD = 0.4

local hasTask = type(task) == "table"
local taskCancel: (thread) -> () = if hasTask and type(task.cancel) == "function"
	then task.cancel
	else coroutine.close
local taskDelay: ((number, any, ...any) -> thread)? = if hasTask and type(task.delay) == "function"
	then task.delay :: any
	else nil
local hasDebugTraceback = type(debug) == "table" and type(debug.traceback) == "function"
local warnFn: (...any) -> () = if type(warn) == "function" then warn else print

local function noop() end

local function errorHandler(err: any): string
	if hasDebugTraceback then
		return debug.traceback(tostring(err), 2)
	end
	return tostring(err)
end

local function safeCall(contextLabel: string, fn: (...any) -> ...any, ...: any): (boolean, any)
	local ok, result = xpcall(fn, errorHandler, ...)
	if not ok then
		warnFn(`Premere {contextLabel} error:\n{result}`)
	end
	return ok, result
end

local function safeDisconnect(conn: any)
	if conn ~= nil and type(conn.Disconnect) == "function" then
		conn:Disconnect()
	end
end

local function safeCancelThread(thread: thread?)
	if thread ~= nil and coroutine.status(thread) == "suspended" then
		taskCancel(thread)
	end
end

local cachedDefaultInput: any = nil
local function resolveInput(explicit: any): any
	if explicit ~= nil then
		return explicit
	end
	if cachedDefaultInput ~= nil then
		return cachedDefaultInput
	end
	local ok, service = pcall(function()
		return game:GetService("UserInputService")
	end)
	if ok and service ~= nil then
		cachedDefaultInput = service
		return service
	end
	return nil
end

local KC_LCTRL: Enum.KeyCode?
local KC_RCTRL: Enum.KeyCode?
local KC_LSHIFT: Enum.KeyCode?
local KC_RSHIFT: Enum.KeyCode?
local KC_LALT: Enum.KeyCode?
local KC_RALT: Enum.KeyCode?
local KC_LMETA: Enum.KeyCode?
local KC_RMETA: Enum.KeyCode?
local KC_LSUPER: Enum.KeyCode?
local KC_RSUPER: Enum.KeyCode?
local KC_ESCAPE: Enum.KeyCode?
local KC_UNKNOWN: Enum.KeyCode?

local UIT_KEYBOARD: Enum.UserInputType?
local UIT_MOUSE1: Enum.UserInputType?
local UIT_MOUSE2: Enum.UserInputType?
local UIT_MOUSE3: Enum.UserInputType?
local UIT_MOUSEMOVE: Enum.UserInputType?
local UIT_TOUCH: Enum.UserInputType?

local MODIFIER_OF_KEY: { [number]: number } = {}
local KEY_BY_LOWER: { [string]: Enum.KeyCode } = {}
local CANONICAL_KEY_NAME: { [number]: string } = {}

local MODIFIER_MASK: { [string]: number } = {
	ctrl = MOD_CTRL,
	control = MOD_CTRL,
	ctl = MOD_CTRL,
	shift = MOD_SHIFT,
	alt = MOD_ALT,
	option = MOD_ALT,
	opt = MOD_ALT,
	meta = MOD_META,
	cmd = MOD_META,
	command = MOD_META,
	super = MOD_META,
	win = MOD_META,
	windows = MOD_META,
}

do
	local keyByName: { [string]: Enum.KeyCode } = {}
	for _, item in Enum.KeyCode:GetEnumItems() do
		local name = item.Name
		keyByName[name] = item
		if name ~= "Unknown" then
			KEY_BY_LOWER[string.lower(name)] = item
		end
	end

	KC_LCTRL = keyByName.LeftControl
	KC_RCTRL = keyByName.RightControl
	KC_LSHIFT = keyByName.LeftShift
	KC_RSHIFT = keyByName.RightShift
	KC_LALT = keyByName.LeftAlt
	KC_RALT = keyByName.RightAlt
	KC_LMETA = keyByName.LeftMeta
	KC_RMETA = keyByName.RightMeta
	KC_LSUPER = keyByName.LeftSuper
	KC_RSUPER = keyByName.RightSuper
	KC_ESCAPE = keyByName.Escape
	KC_UNKNOWN = keyByName.Unknown

	local uitByName: { [string]: Enum.UserInputType } = {}
	for _, item in Enum.UserInputType:GetEnumItems() do
		uitByName[item.Name] = item
	end

	UIT_KEYBOARD = uitByName.Keyboard
	UIT_MOUSE1 = uitByName.MouseButton1
	UIT_MOUSE2 = uitByName.MouseButton2
	UIT_MOUSE3 = uitByName.MouseButton3
	UIT_MOUSEMOVE = uitByName.MouseMovement
	UIT_TOUCH = uitByName.Touch

	-- The modifier each physical modifier key holds down, by KeyCode value.
	local function bindMod(item: Enum.KeyCode?, mask: number)
		if item ~= nil then
			MODIFIER_OF_KEY[item.Value] = mask
		end
	end
	bindMod(KC_LCTRL, MOD_CTRL)
	bindMod(KC_RCTRL, MOD_CTRL)
	bindMod(KC_LSHIFT, MOD_SHIFT)
	bindMod(KC_RSHIFT, MOD_SHIFT)
	bindMod(KC_LALT, MOD_ALT)
	bindMod(KC_RALT, MOD_ALT)
	bindMod(KC_LMETA, MOD_META)
	bindMod(KC_RMETA, MOD_META)
	bindMod(KC_LSUPER, MOD_META)
	bindMod(KC_RSUPER, MOD_META)

	-- Compact pair strings keep [top level] small and avoid dozens of inlined pcall closures.
	local keyAliasSpec =
		"0 Zero 1 One 2 Two 3 Three 4 Four 5 Five 6 Six 7 Seven 8 Eight 9 Nine "
		.. ", Comma . Period / Slash - Minus = Equals ; Semicolon ' Quote [ LeftBracket ] RightBracket "
		.. "\\ BackSlash ` Backquote plus Plus "
		.. "esc Escape enter Return ret Return del Delete ins Insert "
		.. "bs Backspace bksp Backspace pgup PageUp pgdn PageDown pgdown PageDown "
		.. "spc Space spacebar Space "
		.. "arrowleft Left arrowright Right arrowup Up arrowdown Down"
	for aliasName, keyName in string.gmatch(keyAliasSpec, "(%S+) (%S+)") do
		local item = keyByName[keyName]
		if item ~= nil then
			KEY_BY_LOWER[aliasName] = item
		end
	end

	local canonicalSpec =
		"Zero 0 One 1 Two 2 Three 3 Four 4 Five 5 Six 6 Seven 7 Eight 8 Nine 9 "
		.. "Comma , Period . Slash / Minus - Equals = Semicolon ; Quote ' LeftBracket [ RightBracket ] "
		.. "BackSlash \\ Backquote ` Escape Esc Return Enter Delete Del Insert Ins"
	for keyName, display in string.gmatch(canonicalSpec, "(%S+) (%S+)") do
		local item = keyByName[keyName]
		if item ~= nil then
			CANONICAL_KEY_NAME[item.Value] = display
		end
	end
end

-- ============================================================================
-- Chord parsing, formatting, and matching
-- ============================================================================

local function formatCanonical(key: Enum.KeyCode, ctrl: boolean, shift: boolean, alt: boolean, meta: boolean): string
	local keyName = CANONICAL_KEY_NAME[key.Value] or key.Name
	if not ctrl and not shift and not alt and not meta then
		return keyName
	end
	local prefix = ""
	if ctrl then
		prefix = "Ctrl+"
	end
	if shift then
		prefix ..= "Shift+"
	end
	if alt then
		prefix ..= "Alt+"
	end
	if meta then
		prefix ..= "Meta+"
	end
	return prefix .. keyName
end

local function trimBounds(str: string, startIdx: number, endIdx: number): (number, number)
	while startIdx <= endIdx and string.byte(str, startIdx) <= 32 do
		startIdx += 1
	end
	while endIdx >= startIdx and string.byte(str, endIdx) <= 32 do
		endIdx -= 1
	end
	return startIdx, endIdx
end

-- Returns the parsed chord, or nil and a message, so each public function can raise
-- the error at its own caller.
local function readChord(chord: string): (ParsedChord?, string?)
	if type(chord) ~= "string" then
		return nil, `Premere.parseChord: expected string, got {typeof(chord)}`
	end

	local len = #chord
	local trimStart, trimEnd = trimBounds(chord, 1, len)
	if trimStart > trimEnd then
		return nil, "Premere.parseChord: chord string is empty"
	end

	local mask = 0
	local key: Enum.KeyCode? = nil
	local pos = trimStart

	while true do
		local plusIdx = string.find(chord, "+", pos, true)
		local segEnd = if plusIdx ~= nil then plusIdx - 1 else trimEnd
		local a, b = trimBounds(chord, pos, segEnd)

		if a > b then
			if plusIdx == nil then
				return nil, `Premere.parseChord: missing key in "{chord}"`
			end
			return nil, `Premere.parseChord: empty token in "{chord}"`
		end

		local token = string.lower(string.sub(chord, a, b))

		if plusIdx ~= nil then
			-- Every token before the final '+' must be a unique modifier.
			local bit = MODIFIER_MASK[token]
			if bit == nil then
				return nil, `Premere.parseChord: invalid modifier "{string.sub(chord, a, b)}" in "{chord}"`
			end
			if bit32.band(mask, bit) ~= 0 then
				return nil, `Premere.parseChord: duplicate modifier "{string.sub(chord, a, b)}" in "{chord}"`
			end
			mask += bit
			pos = plusIdx + 1
			if pos > trimEnd then
				return nil, `Premere.parseChord: missing key in "{chord}"`
			end
		else
			-- Final token must be a valid non-modifier key.
			if MODIFIER_MASK[token] ~= nil then
				return nil, `Premere.parseChord: missing key (ended with modifier "{string.sub(chord, a, b)}") in "{chord}"`
			end
			local resolved = KEY_BY_LOWER[token]
			if resolved == nil then
				return nil, `Premere.parseChord: unknown key "{string.sub(chord, a, b)}" in "{chord}"`
			end
			key = resolved
			break
		end
	end

	local finalKey = key :: Enum.KeyCode
	local ctrl = bit32.band(mask, MOD_CTRL) ~= 0
	local shift = bit32.band(mask, MOD_SHIFT) ~= 0
	local alt = bit32.band(mask, MOD_ALT) ~= 0
	local meta = bit32.band(mask, MOD_META) ~= 0

	return table.freeze({
		key = finalKey,
		ctrl = ctrl,
		shift = shift,
		alt = alt,
		meta = meta,
		mask = mask,
		canonical = formatCanonical(finalKey, ctrl, shift, alt, meta),
	}),
		nil
end

local function parseChord(chord: string): ParsedChord
	local parsed, err = readChord(chord)
	if parsed == nil then
		error(err, 2)
	end
	return parsed
end

local function formatChord(parsed: ParsedChord): string
	if type(parsed) ~= "table" or parsed.key == nil then
		error("Premere.formatChord: expected ParsedChord", 2)
	end
	if type(parsed.canonical) == "string" and table.isfrozen(parsed) then
		return parsed.canonical
	end
	return formatCanonical(
		parsed.key,
		if parsed.ctrl then true else false,
		if parsed.shift then true else false,
		if parsed.alt then true else false,
		if parsed.meta then true else false
	)
end

local function modifiersToMask(modifiers: Modifiers?): number
	if modifiers == nil then
		return 0
	end
	local mask = 0
	if modifiers.ctrl then
		mask += MOD_CTRL
	end
	if modifiers.shift then
		mask += MOD_SHIFT
	end
	if modifiers.alt then
		mask += MOD_ALT
	end
	if modifiers.meta then
		mask += MOD_META
	end
	return mask
end

local function matchesChord(chord: string | ParsedChord, keyCode: Enum.KeyCode, modifiers: Modifiers): boolean
	local parsed: any = chord
	if type(chord) == "string" then
		local err: string?
		parsed, err = readChord(chord)
		if parsed == nil then
			error(err, 2)
		end
	end
	if parsed.key ~= keyCode then
		return false
	end
	if modifiers == nil then
		return not parsed.ctrl and not parsed.shift and not parsed.alt and not parsed.meta
	end
	local ctrl = if modifiers.ctrl then true else false
	local shift = if modifiers.shift then true else false
	local alt = if modifiers.alt then true else false
	local meta = if modifiers.meta then true else false
	return parsed.ctrl == ctrl and parsed.shift == shift and parsed.alt == alt and parsed.meta == meta
end

Premere.parseChord = parseChord
Premere.formatChord = formatChord
Premere.matchesChord = matchesChord

-- ============================================================================
-- Priority action router
-- ============================================================================

local function readModifiersMask(input: any): number
	local isKeyDown = input.IsKeyDown
	if type(isKeyDown) ~= "function" then
		return 0
	end
	local mask = 0
	if (KC_LCTRL ~= nil and isKeyDown(input, KC_LCTRL)) or (KC_RCTRL ~= nil and isKeyDown(input, KC_RCTRL)) then
		mask += MOD_CTRL
	end
	if (KC_LSHIFT ~= nil and isKeyDown(input, KC_LSHIFT)) or (KC_RSHIFT ~= nil and isKeyDown(input, KC_RSHIFT)) then
		mask += MOD_SHIFT
	end
	if (KC_LALT ~= nil and isKeyDown(input, KC_LALT)) or (KC_RALT ~= nil and isKeyDown(input, KC_RALT)) then
		mask += MOD_ALT
	end
	if
		(KC_LMETA ~= nil and isKeyDown(input, KC_LMETA))
		or (KC_RMETA ~= nil and isKeyDown(input, KC_RMETA))
		or (KC_LSUPER ~= nil and isKeyDown(input, KC_LSUPER))
		or (KC_RSUPER ~= nil and isKeyDown(input, KC_RSUPER))
	then
		mask += MOD_META
	end
	return mask
end

local BindingMT = {}
BindingMT.__index = BindingMT

function BindingMT:SetEnabled(enabled: boolean)
	if self._alive then
		self._enabled = if enabled then true else false
	end
end

function BindingMT:IsEnabled(): boolean
	return self._alive and self._enabled
end

function BindingMT:Destroy()
	if not self._alive then
		return
	end
	self._alive = false
	self._enabled = false

	local router = self._router
	self._router = nil
	self._callback = noop
	self._predicate = nil

	if router ~= nil and not router._destroyed then
		local keyValue = self._keyValue
		local bucket = router._byKey[keyValue]
		if bucket ~= nil then
			local len = #bucket
			for i = 1, len do
				if bucket[i] == self then
					table.remove(bucket, i)
					if len == 1 then
						router._byKey[keyValue] = nil
					end
					break
				end
			end
		end

		router._bindingCount -= 1
		if router._bindingCount == 0 and router._conn ~= nil then
			safeDisconnect(router._conn)
			router._conn = nil
		end
	end
end

local RouterMT = {}
RouterMT.__index = RouterMT

local function dispatchRouter(
	self: any,
	keyCode: Enum.KeyCode,
	modMask: number,
	gameProcessed: boolean,
	inTextBox: boolean
): boolean
	if self._destroyed or self._bindingCount == 0 then
		return false
	end

	local bucket = self._byKey[keyCode.Value]
	if bucket == nil then
		return false
	end

	local contextCounts = self._contextCounts
	-- Bucket is maintained in descending (priority, order) order, so the first
	-- eligible binding is guaranteed to be the single winner.
	local i = 1
	while i <= #bucket do
		local b = bucket[i]
		if b._alive and b._enabled and b._mask == modMask then
			if (not gameProcessed or b._allowProcessed) and (not inTextBox or b._allowInTextBox) then
				local ctx = b._context
				if ctx == nil or (contextCounts[ctx] or 0) > 0 then
					local pred = b._predicate
					local allowed = true
					if pred ~= nil then
						local ok, res = safeCall("binding enabled predicate", pred)
						if self._destroyed then
							return false
						end
						allowed = ok and (if res then true else false)
						if not b._alive then
							-- Predicate destroyed this binding; bucket shifted down.
							continue
						end
						-- It may have added or destroyed others ahead of this one.
						i = table.find(bucket, b) or i
					end
					if allowed and b._enabled and (ctx == nil or (contextCounts[ctx] or 0) > 0) then
						safeCall("binding callback", b._callback)
						return true
					end
				end
			end
		end
		i += 1
	end

	return false
end

local function ensureRouterConnected(self: any): string?
	if self._conn ~= nil or self._destroyed then
		return nil
	end
	local input = self._input
	local signal = input.InputBegan
	if signal == nil then
		return "Premere: Input adapter is missing InputBegan signal"
	end
	local conn = signal:Connect(function(inputObj: any, gameProcessed: boolean)
		if self._destroyed or self._bindingCount == 0 then
			return
		end
		if inputObj == nil or inputObj.UserInputType ~= UIT_KEYBOARD then
			return
		end
		local keyCode = inputObj.KeyCode
		if keyCode == nil or self._byKey[keyCode.Value] == nil then
			return
		end
		local modMask = readModifiersMask(input)
		-- A modifier key is already down when its own press arrives. Not counting it
		-- lets a chord such as "LeftShift" or "Ctrl+LeftShift" match.
		local own = MODIFIER_OF_KEY[keyCode.Value]
		if own ~= nil then
			modMask = bit32.band(modMask, bit32.bnot(own))
		end
		local inTextBox = false
		local getFocused = input.GetFocusedTextBox
		if type(getFocused) == "function" then
			inTextBox = getFocused(input) ~= nil
		end
		dispatchRouter(self, keyCode, modMask, if gameProcessed then true else false, inTextBox)
	end)
	-- A custom adapter's Connect may call back into the router.
	if self._destroyed or self._conn ~= nil or self._bindingCount == 0 then
		safeDisconnect(conn)
	else
		self._conn = conn
	end
	return nil
end

function RouterMT:Bind(chord: string | ParsedChord, callback: () -> (), options: BindOptions?): Binding
	if self._destroyed then
		error("Premere: cannot Bind on a destroyed Router", 2)
	end
	if type(callback) ~= "function" then
		error(`Premere: Bind callback must be a function, got {typeof(callback)}`, 2)
	end

	local parsed: any = chord
	if type(chord) == "string" then
		local err: string?
		parsed, err = readChord(chord)
		if parsed == nil then
			error(err, 2)
		end
	end
	if type(parsed) ~= "table" or parsed.key == nil then
		error("Premere: Bind chord must be a chord string or ParsedChord", 2)
	end

	local opts = options
	local priority = 0
	local predicate: (() -> boolean)? = nil
	local context: string? = nil
	local allowInTextBox = false
	local allowProcessed = false

	if opts ~= nil then
		if opts.priority ~= nil then
			if type(opts.priority) ~= "number" or opts.priority ~= opts.priority then
				error("Premere: Bind options.priority must be a finite number", 2)
			end
			priority = opts.priority
		end
		if opts.enabled ~= nil then
			if type(opts.enabled) ~= "function" then
				error("Premere: Bind options.enabled must be a function", 2)
			end
			predicate = opts.enabled
		end
		if opts.context ~= nil then
			if type(opts.context) ~= "string" then
				error("Premere: Bind options.context must be a string", 2)
			end
			context = opts.context
		end
		allowInTextBox = if opts.allowInTextBox then true else false
		allowProcessed = if opts.allowProcessed then true else false
	end

	self._nextOrder += 1
	local order = self._nextOrder
	local mask = if type(parsed.mask) == "number"
		then parsed.mask
		else modifiersToMask(parsed :: any)

	local keyValue = parsed.key.Value
	local binding = setmetatable({
		Chord = parsed,
		_router = self,
		_key = parsed.key,
		_keyValue = keyValue,
		_mask = mask,
		_priority = priority,
		_order = order,
		_callback = callback,
		_predicate = predicate,
		_context = context,
		_allowInTextBox = allowInTextBox,
		_allowProcessed = allowProcessed,
		_enabled = true,
		_alive = true,
	}, BindingMT)

	local bucket = self._byKey[keyValue]
	if bucket == nil then
		self._byKey[keyValue] = { binding }
	else
		-- Insert before the first binding with priority <= new priority so equal
		-- priorities stay in strict LIFO order (highest order first).
		local insertAt = #bucket + 1
		for i = 1, #bucket do
			if bucket[i]._priority <= priority then
				insertAt = i
				break
			end
		end
		table.insert(bucket, insertAt, binding)
	end

	self._bindingCount += 1
	if self._bindingCount == 1 then
		-- Undo the insert if connecting fails, so the router is left clean.
		local ok, err = pcall(ensureRouterConnected, self)
		if not ok or err ~= nil then
			BindingMT.Destroy(binding)
			error(err, if ok then 2 else 0)
		end
	end

	return (binding :: any) :: Binding
end

function RouterMT:PushContext(name: string)
	if self._destroyed then
		error("Premere: cannot PushContext on a destroyed Router", 2)
	end
	if type(name) ~= "string" or name == "" then
		error("Premere: context name must be a non-empty string", 2)
	end
	table.insert(self._contextStack, name)
	self._contextCounts[name] = (self._contextCounts[name] or 0) + 1
end

function RouterMT:PopContext(name: string?): string?
	local stack = self._contextStack
	local len = #stack
	if len == 0 then
		return nil
	end
	if name == nil then
		local popped = stack[len]
		stack[len] = nil
		local count = (self._contextCounts[popped] or 1) - 1
		self._contextCounts[popped] = if count > 0 then count else nil
		return popped
	end
	for i = len, 1, -1 do
		if stack[i] == name then
			table.remove(stack, i)
			local count = (self._contextCounts[name] or 1) - 1
			self._contextCounts[name] = if count > 0 then count else nil
			return name
		end
	end
	return nil
end

function RouterMT:HasContext(name: string): boolean
	return (self._contextCounts[name] or 0) > 0
end

function RouterMT:GetContext(): string?
	local stack = self._contextStack
	return stack[#stack]
end

function RouterMT:Dispatch(
	keyCode: Enum.KeyCode,
	modifiers: Modifiers?,
	gameProcessed: boolean?,
	inTextBox: boolean?
): boolean
	return dispatchRouter(
		self,
		keyCode,
		modifiersToMask(modifiers),
		if gameProcessed then true else false,
		if inTextBox then true else false
	)
end

function RouterMT:BindingCount(): number
	return self._bindingCount
end

function RouterMT:IsDestroyed(): boolean
	return self._destroyed
end

function RouterMT:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true

	if self._conn ~= nil then
		safeDisconnect(self._conn)
		self._conn = nil
	end

	for _, bucket in self._byKey do
		for i = 1, #bucket do
			local b = bucket[i]
			b._alive = false
			b._enabled = false
			b._router = nil
			b._callback = noop
			b._predicate = nil
		end
	end

	table.clear(self._byKey)
	table.clear(self._contextStack)
	table.clear(self._contextCounts)
	self._bindingCount = 0
end

function Premere.newRouter(options: RouterOptions?): Router
	local input = resolveInput(if options ~= nil then options.Input else nil)
	if input == nil then
		error("Premere: no Input adapter provided and UserInputService is unavailable", 2)
	end
	local self = setmetatable({
		_input = input,
		_byKey = {},
		_contextStack = {},
		_contextCounts = {},
		_bindingCount = 0,
		_nextOrder = 0,
		_conn = nil,
		_destroyed = false,
	}, RouterMT)
	return (self :: any) :: Router
end

-- ============================================================================
-- Keybind capture
-- ============================================================================

local function isMouseButton(inputType: Enum.UserInputType): boolean
	return inputType == UIT_MOUSE1 or inputType == UIT_MOUSE2 or inputType == UIT_MOUSE3
end

local CaptureMT = {}
CaptureMT.__index = CaptureMT

local function stopCaptureConnection(self: any)
	self._capturing = false
	if self._conn ~= nil then
		safeDisconnect(self._conn)
		self._conn = nil
	end
end

function CaptureMT:Start()
	if self._destroyed then
		error("Premere: cannot Start a destroyed Capture", 2)
	end
	if self._capturing then
		return
	end
	local signal = self._input.InputBegan
	if signal == nil then
		error("Premere: Input adapter is missing InputBegan signal", 2)
	end
	self._capturing = true
	self._generation += 1
	local generation = self._generation
	local ok, conn = pcall(signal.Connect, signal, function(inputObj: any, gameProcessed: boolean)
		if generation ~= self._generation or not self._capturing or self._destroyed or inputObj == nil then
			return
		end

		local inputType = inputObj.UserInputType
		local cancelKey = self._cancelKey
		if inputType == UIT_KEYBOARD and cancelKey ~= nil and cancelKey ~= KC_UNKNOWN and inputObj.KeyCode == cancelKey then
			stopCaptureConnection(self)
			if self._onCancel ~= nil then
				safeCall("capture onCancel", self._onCancel)
			end
			return
		end

		if gameProcessed and not self._allowProcessed then
			return
		end

		local captured: CaptureKey? = nil
		if inputType == UIT_KEYBOARD then
			local keyCode = inputObj.KeyCode
			if keyCode == nil or keyCode == KC_UNKNOWN then
				return
			end
			captured = keyCode
		elseif self._allowMouse and isMouseButton(inputType) then
			captured = inputType
		else
			return
		end

		local filter = self._filter
		if filter ~= nil then
			local ok, accepted = safeCall("capture filter", filter, captured, inputObj)
			if generation ~= self._generation or not self._capturing or self._destroyed then
				return
			end
			if not ok or not accepted then
				return
			end
		end

		stopCaptureConnection(self)
		safeCall("capture onCapture", self._onCapture, captured)
	end)
	if not ok then
		if generation == self._generation then
			self._capturing = false
		end
		error(conn, 0)
	end
	if generation == self._generation and self._capturing and not self._destroyed then
		self._conn = conn
	else
		safeDisconnect(conn)
	end
end

function CaptureMT:Cancel()
	if not self._capturing then
		return
	end
	stopCaptureConnection(self)
	if self._onCancel ~= nil then
		safeCall("capture onCancel", self._onCancel)
	end
end

function CaptureMT:IsCapturing(): boolean
	return self._capturing
end

function CaptureMT:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	stopCaptureConnection(self)
	self._onCapture = noop
	self._onCancel = nil
	self._filter = nil
end

function Premere.newCapture(options: CaptureOptions): Capture
	if type(options) ~= "table" then
		error("Premere.newCapture: options table is required", 2)
	end
	if type(options.onCapture) ~= "function" then
		error("Premere.newCapture: options.onCapture must be a function", 2)
	end
	if options.onCancel ~= nil and type(options.onCancel) ~= "function" then
		error("Premere.newCapture: options.onCancel must be a function", 2)
	end
	if options.filter ~= nil and type(options.filter) ~= "function" then
		error("Premere.newCapture: options.filter must be a function", 2)
	end

	local input = resolveInput(options.Input)
	if input == nil then
		error("Premere: no Input adapter provided and UserInputService is unavailable", 2)
	end
	local cancelKey = if options.cancelKey ~= nil then options.cancelKey else KC_ESCAPE

	local self = setmetatable({
		_input = input,
		_onCapture = options.onCapture,
		_onCancel = options.onCancel,
		_cancelKey = cancelKey,
		_allowMouse = if options.allowMouse then true else false,
		_allowProcessed = if options.allowProcessed then true else false,
		_filter = options.filter,
		_capturing = false,
		_generation = 0,
		_destroyed = false,
		_conn = nil,
	}, CaptureMT)

	return (self :: any) :: Capture
end

-- ============================================================================
-- Unified mouse & touch drag recognizer
-- ============================================================================

local function readPosition(inputObj: any, fallback: Vector2?): Vector2
	if inputObj ~= nil then
		local pos = inputObj.Position
		if pos ~= nil then
			if typeof(pos) == "Vector2" then
				return pos
			end
			return Vector2.new(pos.X, pos.Y)
		end
	end
	return fallback or Vector2.new(0, 0)
end

local function readScale(scaleFn: (() -> number)?): number
	if scaleFn == nil then
		return 1
	end
	local ok, value = safeCall("drag scale", scaleFn)
	if ok and type(value) == "number" and value > 0 and value == value and value ~= math.huge then
		return value
	end
	return 1
end

local DragMT = {}
DragMT.__index = DragMT

local function disconnectDragListeners(self: any)
	safeCancelThread(self._holdThread)
	self._holdThread = nil

	safeDisconnect(self._changedConn)
	self._changedConn = nil

	safeDisconnect(self._endedConn)
	self._endedConn = nil

	safeDisconnect(self._beganConn)
	self._beganConn = nil

	safeDisconnect(self._focusConn)
	self._focusConn = nil
end

local function makeDragState(self: any, pos: Vector2, prevPos: Vector2, scale: number): DragState<any>
	local startPos = self._startPos
	return {
		input = self._activeInput,
		inputType = self._activeType,
		payload = self._payload,
		startPosition = startPos,
		position = pos,
		delta = Vector2.new((pos.X - prevPos.X) / scale, (pos.Y - prevPos.Y) / scale),
		totalDelta = Vector2.new((pos.X - startPos.X) / scale, (pos.Y - startPos.Y) / scale),
		scale = scale,
	}
end

local function resetPendingOrActive(self: any)
	self._session += 1
	disconnectDragListeners(self)
	self._phase = PHASE_IDLE
	self._activeInput = nil
	self._activeType = nil
	self._payload = nil
end

local function beginDrag(self: any, pos: Vector2, scale: number)
	self._holdThread = nil
	self._phase = PHASE_DRAGGING
	self._wasDragged = true
	self._suppressedInput = self._activeInput
	local state = makeDragState(self, pos, self._startPos, scale)
	self._lastPos = pos
	if self._onStart ~= nil then
		safeCall("drag onStart", self._onStart, state)
	end
end

local function matchesTrackedMove(self: any, inputObj: any): boolean
	if inputObj == nil then
		return false
	end
	if self._activeType == UIT_MOUSE1 then
		return inputObj.UserInputType == UIT_MOUSEMOVE or inputObj == self._activeInput
	end
	return inputObj == self._activeInput
end

local function matchesTrackedEnd(self: any, inputObj: any): boolean
	if inputObj == nil then
		return false
	end
	if self._activeType == UIT_MOUSE1 then
		return inputObj == self._activeInput or inputObj.UserInputType == UIT_MOUSE1
	end
	return inputObj == self._activeInput
end

function DragMT:Press(inputObj: any, payload: any?): boolean
	if self._destroyed then
		error("Premere: cannot Press on a destroyed DragRecognizer", 2)
	end
	if self._phase ~= PHASE_IDLE or inputObj == nil then
		return false
	end

	local inputType = inputObj.UserInputType
	if inputType ~= UIT_MOUSE1 and inputType ~= UIT_TOUCH then
		return false
	end

	local startPos = readPosition(inputObj, nil)
	self._session += 1
	local session = self._session

	self._phase = PHASE_PENDING
	self._activeInput = inputObj
	self._activeType = inputType
	self._payload = payload
	self._startPos = startPos
	self._lastPos = startPos
	self._wasDragged = false
	self._suppressedInput = nil

	local adapter = self._input

	if adapter.InputChanged ~= nil then
		self._changedConn = adapter.InputChanged:Connect(function(changed: any)
			if self._destroyed or self._session ~= session or self._phase == PHASE_IDLE then
				return
			end
			if not matchesTrackedMove(self, changed) then
				return
			end

			local pos = readPosition(changed, self._lastPos)
			local s = readScale(self._scaleFn)
			if self._destroyed or self._session ~= session then
				return
			end

			if self._phase == PHASE_PENDING then
				local dx = pos.X - self._startPos.X
				local dy = pos.Y - self._startPos.Y
				local distSq = dx * dx + dy * dy

				if self._activeType == UIT_MOUSE1 then
					local threshold = self._mouseSlop * s
					if distSq >= threshold * threshold then
						beginDrag(self, pos, s)
					end
				else
					-- Touch moved past touchSlop before hold completed: cancel
					-- silently so the swipe continues scrolling naturally.
					local threshold = self._touchSlop * s
					if distSq > threshold * threshold then
						resetPendingOrActive(self)
					else
						self._lastPos = pos
					end
				end
			elseif self._phase == PHASE_DRAGGING then
				local prevPos = self._lastPos
				self._lastPos = pos
				if self._onMove ~= nil then
					local state = makeDragState(self, pos, prevPos, s)
					safeCall("drag onMove", self._onMove, state)
				end
			end
		end)
	end

	if adapter.InputEnded ~= nil then
		self._endedConn = adapter.InputEnded:Connect(function(ended: any)
			if self._destroyed or self._session ~= session or self._phase == PHASE_IDLE then
				return
			end
			if not matchesTrackedEnd(self, ended) then
				return
			end

			if self._phase == PHASE_DRAGGING then
				local pos = readPosition(ended, self._lastPos)
				local s = readScale(self._scaleFn)
				if self._destroyed or self._session ~= session or self._phase ~= PHASE_DRAGGING then
					return
				end
				local state = makeDragState(self, pos, self._lastPos, s)
				resetPendingOrActive(self)
				if self._onEnd ~= nil then
					safeCall("drag onEnd", self._onEnd, state)
				end
			else
				resetPendingOrActive(self)
			end
		end)
	end

	local cancelKey = self._cancelKey
	if adapter.InputBegan ~= nil and cancelKey ~= nil and cancelKey ~= KC_UNKNOWN then
		self._beganConn = adapter.InputBegan:Connect(function(began: any)
			if self._destroyed or self._session ~= session or self._phase == PHASE_IDLE then
				return
			end
			if began ~= nil and began.UserInputType == UIT_KEYBOARD and began.KeyCode == cancelKey then
				self:Cancel()
			end
		end)
	end

	if adapter.WindowFocusReleased ~= nil then
		self._focusConn = adapter.WindowFocusReleased:Connect(function()
			if self._destroyed or self._session ~= session or self._phase == PHASE_IDLE then
				return
			end
			self:Cancel()
		end)
	end

	if inputType == UIT_TOUCH then
		local hold = self._touchHold
		if hold <= 0 then
			local s = readScale(self._scaleFn)
			if not self._destroyed and self._session == session and self._phase == PHASE_PENDING then
				beginDrag(self, startPos, s)
			end
		elseif taskDelay ~= nil then
			self._holdThread = taskDelay(hold, function()
				if self._destroyed or self._session ~= session or self._phase ~= PHASE_PENDING then
					return
				end
				self._holdThread = nil
				local s = readScale(self._scaleFn)
				if not self._destroyed and self._session == session and self._phase == PHASE_PENDING then
					beginDrag(self, self._lastPos, s)
				end
			end)
		else
			resetPendingOrActive(self)
			error("Premere: task.delay is unavailable for touch hold-to-drag", 2)
		end
	end

	return true
end

function DragMT:Cancel()
	if self._phase == PHASE_IDLE then
		return
	end
	if self._phase == PHASE_DRAGGING then
		local session = self._session
		local s = readScale(self._scaleFn)
		if self._destroyed or self._session ~= session or self._phase ~= PHASE_DRAGGING then
			return
		end
		local state = makeDragState(self, self._lastPos, self._lastPos, s)
		resetPendingOrActive(self)
		if self._onCancel ~= nil then
			safeCall("drag onCancel", self._onCancel, state)
		end
	else
		resetPendingOrActive(self)
	end
end

function DragMT:IsDragging(): boolean
	return self._phase == PHASE_DRAGGING
end

function DragMT:IsPending(): boolean
	return self._phase == PHASE_PENDING
end

function DragMT:WasDragged(): boolean
	return self._wasDragged
end

function DragMT:Suppressed(inputObj: any?): boolean
	if not self._wasDragged then
		return false
	end
	if inputObj == nil then
		return true
	end
	local suppressed = self._suppressedInput
	if suppressed == nil then
		return true
	end
	if inputObj == suppressed then
		return true
	end
	return suppressed.UserInputType == UIT_MOUSE1 and inputObj.UserInputType == UIT_MOUSE1
end

function DragMT:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	resetPendingOrActive(self)
	self._wasDragged = false
	self._suppressedInput = nil
	self._onStart = nil
	self._onMove = nil
	self._onEnd = nil
	self._onCancel = nil
	self._scaleFn = nil
end

function Premere.newDrag<T>(options: DragOptions<T>?): DragRecognizer<T>
	local opts = options or ({} :: any)
	if type(opts) ~= "table" then
		error("Premere.newDrag: options must be a table or nil", 2)
	end

	local mouseSlop = if opts.mouseSlop ~= nil then opts.mouseSlop else DEFAULT_MOUSE_SLOP
	local touchSlop = if opts.touchSlop ~= nil then opts.touchSlop else DEFAULT_TOUCH_SLOP
	local touchHold = if opts.touchHold ~= nil then opts.touchHold else DEFAULT_TOUCH_HOLD

	if type(mouseSlop) ~= "number" or mouseSlop < 0 or mouseSlop ~= mouseSlop then
		error("Premere.newDrag: options.mouseSlop must be a non-negative number", 2)
	end
	if type(touchSlop) ~= "number" or touchSlop < 0 or touchSlop ~= touchSlop then
		error("Premere.newDrag: options.touchSlop must be a non-negative number", 2)
	end
	if type(touchHold) ~= "number" or touchHold < 0 or touchHold ~= touchHold then
		error("Premere.newDrag: options.touchHold must be a non-negative number", 2)
	end

	local input = resolveInput(opts.Input)
	if input == nil then
		error("Premere: no Input adapter provided and UserInputService is unavailable", 2)
	end
	local cancelKey = if opts.cancelKey ~= nil then opts.cancelKey else KC_ESCAPE

	local self = setmetatable({
		_input = input,
		_onStart = opts.onStart,
		_onMove = opts.onMove,
		_onEnd = opts.onEnd,
		_onCancel = opts.onCancel,
		_mouseSlop = mouseSlop,
		_touchSlop = touchSlop,
		_touchHold = touchHold,
		_scaleFn = opts.scale,
		_cancelKey = cancelKey,
		_phase = PHASE_IDLE,
		_session = 0,
		_activeInput = nil,
		_activeType = nil,
		_payload = nil,
		_startPos = Vector2.new(0, 0),
		_lastPos = Vector2.new(0, 0),
		_wasDragged = false,
		_suppressedInput = nil,
		_holdThread = nil,
		_changedConn = nil,
		_endedConn = nil,
		_beganConn = nil,
		_focusConn = nil,
		_destroyed = false,
	}, DragMT)

	return (self :: any) :: DragRecognizer<T>
end

return (Premere :: any) :: Premere
