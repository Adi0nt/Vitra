--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Reactive = require(script.Parent.Parent.Core.Reactive)

export type CheckOptions = { Title: string, Default: boolean?, Callback: ((boolean) -> ())? }
export type RadioOptions = { Title: string, Values: { string }, Default: string?, Callback: ((string) -> ())? }

local function stack(s: UI.Scope, pad: number, inset: number)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local body = UI.frame(s, s.host, "Choices", UDim2.new(1, -8 - inset, 0, 0))
	body.Position = UDim2.fromOffset(inset, pad)
	body.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, body, 0)
	local gap = UI.frame(s, body, "BottomInset", UDim2.fromOffset(1, pad))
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
	local b = UI.plainButton(s, s.host, if radio then "Radio_" .. text else "Check_" .. text, UDim2.new(1, 0, 0, 32))
	b.LayoutOrder = order
	b.AutomaticSize = Enum.AutomaticSize.Y
	local hover, down = UI.pointer(s, b)
	local label = UI.label(s, b, text, false)
	label.Position = UDim2.fromOffset(36, 6)
	-- The bottom padding is part of the label, so the first line stays level with the mark.
	label.Size = UDim2.new(1, -44, 0, 26)
	UI.wrap(label)
	Reactive.create(s.owner, "UIPadding", label, function(p: UIPadding)
		p.PaddingBottom = UDim.new(0, 6)
	end)
	if radio then
		local mark = UI.frame(s, b, "RadioMark", UDim2.fromOffset(20, 20))
		mark.Position = UDim2.fromOffset(8, 6)
		mark.BackgroundTransparency = 0
		UI.round(s, mark, "Pill")
		local border = UI.hairline(s.owner, mark, s.ctx.scale)
		local dot = UI.frame(s, mark, "RadioDot", UDim2.fromOffset(12, 12))
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.BackgroundTransparency = 0
		UI.round(s, dot, "Pill")
		local zoom = UI.tween(s, dot)
		UI.paint(s, function(p)
			local on = selected()
			mark.BackgroundColor3 = if on
				then (if down() then p.AccentFillPressed elseif hover() then p.AccentFillHover else p.AccentFillDefault)
				else (if down() then p.ControlAltPressed elseif hover() then p.ControlAltHover else p.ControlAlt)
			border.Color = if on then mark.BackgroundColor3 elseif down() then p.StrokeStrongDisabled else p.StrokeStrong
			-- Holding an empty button previews the dot, which grows from 4px.
			local preview = down() and not on
			if preview and not dot.Visible then
				dot.Size = UDim2.fromOffset(4, 4)
			end
			dot.Visible = on or preview
			dot.BackgroundColor3 = p.TextOnAccent
			local d = if down() then 10 elseif hover() then 14 else 12
			zoom({ Size = UDim2.fromOffset(d, d) }, Theme.Motion.Control)
		end)
	else
		local box = UI.checkBox(s, b, "CheckMark", Theme.Radius.Control, selected, hover, down)
		box.Position = UDim2.fromOffset(8, 6)
	end
	s.owner:Connect(b.Activated, function()
		selectValue()
	end)
end

local function check(parent: UI.Scope, o: CheckOptions)
	local s = UI.row(parent, o.Title, 0)
	-- The box shares a column with the icons of the rows around it.
	stack(s, ((s.height or Theme.Row.Item) - 32) / 2, 10)
	local read, write = Reactive.signal(o.Default == true)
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
	stack(s, 8, 8)
	local header = UI.frame(s, s.host, "GroupTitle", UDim2.new(1, 0, 0, 28))
	header.AutomaticSize = Enum.AutomaticSize.Y
	local heading = UI.label(s, header, o.Title, false)
	heading.Position = UDim2.fromOffset(8, 2)
	heading.Size = UDim2.new(1, -16, 0, 20)
	UI.wrap(heading)
	heading.FontFace = Theme.Typography.SemiBoldFace
	local read, write = Reactive.signal(initial)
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
