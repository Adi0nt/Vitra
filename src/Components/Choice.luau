--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Flux = require(script.Parent.Parent.Core.Flux)

export type CheckOptions = { Title: string, Default: boolean?, Callback: ((boolean) -> ())? }
export type RadioOptions = { Title: string, Values: { string }, Default: string?, Callback: ((string) -> ())? }

local function stack(s: UI.Scope)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local body = UI.frame(s, s.host, "Choices", UDim2.new(1, -16, 0, 0))
	body.Position = UDim2.fromOffset(8, 8)
	body.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, body, 0)
	local gap = UI.frame(s, body, "BottomInset", UDim2.fromOffset(1, 8))
	gap.LayoutOrder = 1000000
	s.host = body
end

local function choice(
	s: UI.Scope,
	text: string,
	order: number,
	radio: boolean,
	selected: () -> boolean,
	selectValue: () -> ()
)
	local b = UI.ghostButton(s, s.host, if radio then "Radio_" .. text else "Check_" .. text, UDim2.new(1, 0, 0, 36))
	b.LayoutOrder = order
	b.AutomaticSize = Enum.AutomaticSize.Y
	local mark = UI.frame(s, b, if radio then "RadioMark" else "CheckMark", UDim2.fromOffset(18, 18))
	mark.Position = UDim2.fromOffset(9, 9)
	UI.round(s, mark, if radio then "Pill" else Theme.Radius.Control)
	local border = UI.hairline(s.owner, mark, s.ctx.scale)
	local label = UI.label(s, b, text, false)
	label.Position = UDim2.fromOffset(39, 8)
	-- The bottom padding is part of the label, so the first line stays level with the mark.
	label.Size = UDim2.new(1, -47, 0, 28)
	UI.wrap(label)
	Flux.create(s.owner, "UIPadding", label, function(p: UIPadding)
		p.PaddingBottom = UDim.new(0, 8)
	end)
	local symbol: Frame
	if radio then
		symbol = UI.frame(s, mark, "RadioDot", UDim2.fromOffset(8, 8))
		symbol.AnchorPoint = Vector2.new(0.5, 0.5)
		symbol.Position = UDim2.fromScale(0.5, 0.5)
		symbol.BackgroundTransparency = 0
		UI.round(s, symbol, "Pill")
	else
		symbol = UI.glyph(s, mark, "checkFilled", 2, 2, function(p)
			return p.TextOnAccent
		end, 14)
	end
	local zoom = UI.tween(s, symbol)
	local hover, pressed = false, false
	local function paint()
		local p = s.ctx.palette()
		local on = selected()
		mark.BackgroundTransparency = 0
		mark.BackgroundColor3 = if not on
			then (if pressed then p.ControlAltPressed elseif hover then p.ControlAltHover else p.ControlAlt)
			elseif pressed then p.AccentFillPressed
			elseif hover then p.AccentFillHover
			else p.AccentFillDefault
		border.Color = if on then mark.BackgroundColor3 else p.StrokeStrong
		symbol.Visible = on
		if radio then
			symbol.BackgroundColor3 = p.TextOnAccent
			local d = if pressed then 6 elseif hover then 10 else 8
			zoom({ Size = UDim2.fromOffset(d, d) }, Theme.Motion.Hover)
		end
	end
	Flux.effect(s.owner, paint)
	s.owner:Give(b.MouseEnter:Connect(function()
		hover = true
		paint()
	end))
	s.owner:Give(b.MouseLeave:Connect(function()
		hover, pressed = false, false
		paint()
	end))
	s.owner:Give(b.MouseButton1Down:Connect(function()
		pressed = true
		paint()
	end))
	s.owner:Give(b.MouseButton1Up:Connect(function()
		pressed = false
		paint()
	end))
	s.owner:Give(b.Activated:Connect(function()
		selectValue()
	end))
end

local function check(parent: UI.Scope, o: CheckOptions)
	local s = UI.row(parent, o.Title, 0)
	stack(s)
	local read, write = Flux.signal(o.Default == true)
	local function set(value: boolean)
		if s.owner:IsDestroyed() or value == read() then
			return
		end
		write(value)
		if o.Callback then
			o.Callback(value)
		end
	end
	choice(s, o.Title, 1, false, read, function()
		set(not read())
	end)
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: boolean)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function radio(parent: UI.Scope, o: RadioOptions)
	local items = table.clone(o.Values)
	local valid: { [string]: boolean } = {}
	for _, v in items do
		assert(v:find("%S") and not valid[v], "Radio buttons require unique, nonempty labels")
		valid[v] = true
	end
	local initial = o.Default or items[1]
	assert(valid[initial], "Radio buttons require a valid selection")
	local s = UI.row(parent, o.Title, 0)
	stack(s)
	local header = UI.frame(s, s.host, "GroupTitle", UDim2.new(1, 0, 0, 28))
	header.AutomaticSize = Enum.AutomaticSize.Y
	local heading = UI.label(s, header, o.Title, false)
	heading.Position = UDim2.fromOffset(8, 2)
	heading.Size = UDim2.new(1, -16, 0, 20)
	UI.wrap(heading)
	heading.FontFace = Theme.Typography.SemiBoldFace
	local read, write = Flux.signal(initial)
	local function set(v: string)
		if s.owner:IsDestroyed() or not valid[v] or read() == v then
			return
		end
		write(v)
		if o.Callback then
			o.Callback(v)
		end
	end
	for i, v in items do
		choice(s, v, i, true, function()
			return read() == v
		end, function()
			set(v)
		end)
	end
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: string)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ check = check, radio = radio })
