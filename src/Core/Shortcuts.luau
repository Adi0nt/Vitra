--!strict
-- Keyboard chords such as "Ctrl+Shift+S", and the accelerators that work anywhere in a window.
local UI = require(script.Parent.UI)
local Maid = require(script.Parent.Maid)
local input = game:GetService("UserInputService")

local aliases: { [string]: string } = {
	enter = "return",
	esc = "escape",
	del = "delete",
	ins = "insert",
	["0"] = "zero",
	["1"] = "one",
	["2"] = "two",
	["3"] = "three",
	["4"] = "four",
	["5"] = "five",
	["6"] = "six",
	["7"] = "seven",
	["8"] = "eight",
	["9"] = "nine",
	[","] = "comma",
	["."] = "period",
	["/"] = "slash",
	["-"] = "minus",
	["="] = "equals",
}

local function matches(chord: string, key: Enum.KeyCode): boolean
	local parts = string.split(string.lower((chord:gsub("%s+", ""))), "+")
	local name = table.remove(parts) or ""
	name = aliases[name] or name
	if name ~= string.lower(key.Name) then
		return false
	end
	local K = Enum.KeyCode
	local function held(a: Enum.KeyCode, b: Enum.KeyCode): boolean
		return input:IsKeyDown(a) or input:IsKeyDown(b)
	end
	for _, part in parts do
		if part ~= "ctrl" and part ~= "shift" and part ~= "alt" then
			return false
		end
	end
	return (table.find(parts, "ctrl") ~= nil) == held(K.LeftControl, K.RightControl)
		and (table.find(parts, "shift") ~= nil) == held(K.LeftShift, K.RightShift)
		and (table.find(parts, "alt") ~= nil) == held(K.LeftAlt, K.RightAlt)
end

-- One key runs one command. The most recently registered one that is available wins.
local function dispatch(ctx: UI.Context, event: InputObject)
	local registry = ctx.accelerators
	if
		not registry
		or ctx.handledKey == event
		or ctx.popup
		or ctx.capture
		or not ctx.canUseShortcuts()
		or input:GetFocusedTextBox()
	then
		return
	end
	local entries = registry.entries
	for i = #entries, 1, -1 do
		local entry = entries[i]
		if matches(entry.chord, event.KeyCode) and (not entry.enabled or entry.enabled()) then
			entry.run()
			return
		end
	end
end

-- Registers a chord for as long as the scope lives. The window only listens while one exists.
local function bind(s: UI.Scope, chord: string, run: () -> (), enabled: (() -> boolean)?)
	local ctx = s.ctx
	local registry = ctx.accelerators
	if not registry then
		local listener = Maid.new()
		registry = { entries = {}, listener = listener }
		ctx.accelerators = registry
		listener:Give(input.InputBegan:Connect(function(event, processed)
			if not processed then
				dispatch(ctx, event)
			end
		end))
	end
	local active = registry :: UI.Accelerators
	local entry = { chord = chord, run = run, enabled = enabled }
	table.insert(active.entries, entry)
	s.owner:Give(function()
		local index = table.find(active.entries, entry)
		if index then
			table.remove(active.entries, index)
		end
		if #active.entries == 0 and ctx.accelerators == active then
			ctx.accelerators = nil
			active.listener:Destroy()
		end
	end)
end

return table.freeze({ matches = matches, bind = bind })
