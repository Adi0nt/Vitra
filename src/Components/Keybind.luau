--!strict
local textService = game:GetService("TextService")
local input = game:GetService("UserInputService")
local Flux = require(script.Parent.Parent.Core.Flux)
local UI = require(script.Parent.Parent.Core.UI)
type Key = Enum.KeyCode | Enum.UserInputType
export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: Key?,
	Mode: ("Toggle" | "Hold")?,
	Callback: ((boolean) -> ())?,
	-- Runs when the player records another key or clears it.
	Changed: ((Key?) -> ())?,
}
local keyNames: { [string]: string } = {
	MouseButton1 = "Left mouse button",
	MouseButton2 = "Right mouse button",
	MouseButton3 = "Middle mouse button",
	Return = "Enter",
	Escape = "Esc",
	LeftControl = "Left Ctrl",
	RightControl = "Right Ctrl",
	LeftSuper = "Left Windows",
	RightSuper = "Right Windows",
	Zero = "0",
	One = "1",
	Two = "2",
	Three = "3",
	Four = "4",
	Five = "5",
	Six = "6",
	Seven = "7",
	Eight = "8",
	Nine = "9",
}
-- Enum names read as code. Show what is printed on the key, or the name as separate words.
local function describe(key: Key): string
	local name = key.Name
	return keyNames[name] or (name:gsub("(%l)(%u)", "%1 %2"))
end
local function identify(i: InputObject): Key?
	local kind = i.UserInputType
	-- Key code 0 is a key Roblox does not know. Its name has changed, so compare the value.
	if kind == Enum.UserInputType.Keyboard and i.KeyCode.Value ~= 0 then
		return i.KeyCode
	end
	if
		kind == Enum.UserInputType.MouseButton1
		or kind == Enum.UserInputType.MouseButton2
		or kind == Enum.UserInputType.MouseButton3
	then
		return kind
	end
	return nil
end
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local keySig, setKey = Flux.signal(o.Default :: Key?)
	local capturingSig, setCapturing = Flux.signal(false)
	local b = UI.button(s, s.host, "Bind", false, nil, nil, function(p)
		return if capturingSig() then p.AccentFillDefault else nil
	end)
	local over = UI.pointer(s, b)
	local active, down = false, false
	local function widthFor(maxW: number): number
		local label = if capturingSig()
			then "Press a key..."
			else (if keySig() then describe(keySig() :: Key) else "Click to bind")
		local size = textService:GetTextSize(label, b.TextSize, b.Font, Vector2.new(1000, 34))
		return math.min(math.max(math.ceil(size.X) + 24, 64), maxW)
	end
	local refresh = UI.trailing(s, b, widthFor)
	Flux.effect(s.owner, function()
		local listening = capturingSig()
		local current = keySig()
		b.Text = if listening then "Press a key..." else (if current then describe(current) else "Click to bind")
		refresh()
	end)
	local function change(value: boolean)
		if active == value then
			return
		end
		active = value
		if o.Callback then
			o.Callback(value)
		end
	end
	local function release()
		down = false
		if o.Mode == "Hold" then
			change(false)
		end
	end
	local function cancel()
		s.ctx.capture = nil
		setCapturing(false)
	end
	local function set(v: Key?)
		down = false
		setKey(v)
		if s.ctx.capture == cancel then
			cancel()
		end
		change(false)
	end
	s.owner:Give(b.Activated:Connect(function()
		UI.dismiss(s.ctx)
		release()
		s.ctx.capture = cancel
		setCapturing(true)
	end))
	s.owner:Give(input.InputBegan:Connect(function(i, processed)
		local k = identify(i)
		if s.ctx.capture then
			if s.ctx.capture == cancel and k then
				s.ctx.capturedInput = i
				local clicked = k.EnumType == Enum.UserInputType
				-- Clicking away gives up. Left click works the window itself, so it is never recorded.
				if k == Enum.KeyCode.Escape or k == Enum.UserInputType.MouseButton1 or (clicked and not over()) then
					cancel()
				else
					local previous = keySig()
					local recorded: Key? = if k == Enum.KeyCode.Backspace then nil else k
					set(recorded)
					if o.Changed and recorded ~= previous then
						o.Changed(recorded)
					end
				end
			end
			return
		end
		if
			i == s.ctx.capturedInput
			or processed
			or s.ctx.popup
			or not UI.isEnabled(s)
			or down
			or not k
			or k ~= keySig()
			or input:GetFocusedTextBox()
		then
			return
		end
		down = true
		change(if o.Mode == "Hold" then true else not active)
	end))
	s.owner:Give(input.InputEnded:Connect(function(i)
		if down and identify(i) == keySig() then
			release()
		end
	end))
	s.owner:Give(input.WindowFocusReleased:Connect(function()
		if s.ctx.capture == cancel then
			cancel()
		end
		release()
	end))
	s.owner:Give(function()
		if s.ctx.capture == cancel then
			s.ctx.capture = nil
		end
		release()
	end)
	UI.onDisabled(s, function()
		if s.ctx.capture == cancel then
			cancel()
		end
		release()
	end)
	return {
		SetValue = function(_, v: Key?)
			set(v)
		end,
		GetValue = function(_self: unknown)
			return keySig()
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, identify = identify })
