--!strict
-- Keyboard chords such as "Ctrl+Shift+S", and the accelerators that work anywhere in a window.
local UI = require(script.Parent.UI)
local Premere = require(script.Parent.Premere)
local input = game:GetService("UserInputService")

-- An accelerator is also the text a menu shows, so one that is not a chord simply never runs.
local parsed: { [string]: { chord: Premere.ParsedChord? } } = {}
local function parse(chord: string): Premere.ParsedChord?
	local known = parsed[chord]
	if not known then
		local ok, result = pcall(Premere.parseChord, chord)
		known = { chord = if ok then result else nil }
		parsed[chord] = known
	end
	return known.chord
end

local function matches(chord: string, key: Enum.KeyCode): boolean
	local wanted = parse(chord)
	if not wanted then
		return false
	end
	local K = Enum.KeyCode
	local function held(a: Enum.KeyCode, b: Enum.KeyCode): boolean
		return input:IsKeyDown(a) or input:IsKeyDown(b)
	end
	return Premere.matchesChord(wanted, key, {
		ctrl = held(K.LeftControl, K.RightControl),
		shift = held(K.LeftShift, K.RightShift),
		alt = held(K.LeftAlt, K.RightAlt),
	})
end

-- One router per window. The most recently registered chord that is available wins, and the router
-- only listens while it has one. An open menu or a recording keybind takes the key first.
local function routerFor(ctx: UI.Context): Premere.Router
	local existing = ctx.shortcuts
	if existing then
		return existing
	end
	local router = Premere.newRouter({
		Input = {
			InputBegan = {
				Connect = function(_, listener: (InputObject, boolean) -> ())
					return input.InputBegan:Connect(function(event, processed)
						if ctx.handledKey ~= event and not ctx.popup and not ctx.capture and ctx.canUseShortcuts() then
							listener(event, processed)
						end
					end)
				end,
			},
			IsKeyDown = function(_, key: Enum.KeyCode)
				return input:IsKeyDown(key)
			end,
			GetFocusedTextBox = function()
				return input:GetFocusedTextBox()
			end,
		},
	})
	ctx.shortcuts = router
	return router
end

-- Registers a chord for as long as the scope lives.
local function bind(s: UI.Scope, chord: string, run: () -> (), enabled: (() -> boolean)?)
	local wanted = parse(chord)
	if wanted then
		s.owner:Add(routerFor(s.ctx):Bind(wanted, run, { enabled = enabled }))
	end
end

return table.freeze({ matches = matches, bind = bind })
