--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Reactive = require(script.Parent.Parent.Core.Reactive)

export type Options = {
	Title: string,
	Description: string?,
	Icon: string?,
	Min: number,
	Max: number,
	Step: number?,
	Integer: boolean?,
	Default: number?,
	Callback: ((number) -> ())?,
}
local function finite(v: number): boolean
	return v == v and math.abs(v) < math.huge
end
local function new(parent: UI.Scope, o: Options)
	local step = o.Step or 1
	local lo, hi = o.Min, o.Max
	assert(
		finite(lo) and finite(hi) and lo < hi and finite(step) and step > 0,
		"NumberBox requires finite ascending limits and a positive step"
	)
	if o.Integer then
		assert(lo % 1 == 0 and hi % 1 == 0 and step % 1 == 0, "Integer mode requires whole limits and step")
	end
	local function normalize(v: number)
		return math.clamp(if o.Integer then math.round(v) else v, lo, hi)
	end
	local initial = o.Default or lo
	assert(finite(initial), "NumberBox requires a finite default")
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local box, shell = UI.field(s, s.host, "")
	UI.trailing(s, shell, function(maxW: number, narrow: boolean)
		return if narrow then maxW else 164
	end)
	-- Two 32px spin buttons with 4px margins, increase first as in WinUI's inline placement.
	box.Size = UDim2.new(1, -76, 1, 0)
	local read, write = Reactive.signal(normalize(initial))
	local function set(v: number)
		if s.owner:IsDestroyed() then
			return
		end
		local value = if finite(v) then normalize(v) else read()
		box.Text = tostring(value)
		if value == read() then
			return
		end
		write(value)
		if o.Callback then
			o.Callback(value)
		end
	end
	set(read())
	s.owner:Connect(box.FocusLost, function()
		set(tonumber(box.Text) or read())
	end)
	local function spin(up: boolean)
		local draft = tonumber(box.Text)
		local value = if draft and finite(draft) then normalize(draft) else read()
		set(tonumber(string.format("%.14g", value + (if up then step else -step))) or read())
	end
	s.owner:Connect(box.InputBegan, function(key)
		if box:IsFocused() and (key.KeyCode == Enum.KeyCode.Up or key.KeyCode == Enum.KeyCode.Down) then
			spin(key.KeyCode == Enum.KeyCode.Up)
		end
	end)
	for _, up in { true, false } do
		local b = UI.ghostButton(s, shell, if up then "Increment" else "Decrement", UDim2.new(0, 32, 1, -8))
		b.AnchorPoint = Vector2.new(0, 0.5)
		b.Position = UDim2.new(1, if up then -72 else -36, 0.5, 0)
		local function enabled()
			return if up then read() < hi else read() > lo
		end
		local arrow = UI.glyph(s, b, if up then "up" else "down", 0, 0, function(p)
			return if enabled() then p.TextSecondary else p.TextDisabled
		end, 12)
		arrow.AnchorPoint = Vector2.new(0.5, 0.5)
		arrow.Position = UDim2.fromScale(0.5, 0.5)
		UI.tooltip(s, b, if up then "Increase" else "Decrease")
		Reactive.effect(s.owner, function()
			b.Interactable = enabled()
		end)
		s.owner:Connect(b.Activated, function()
			if enabled() then
				spin(up)
			end
		end)
	end
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: number)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
