--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Flux = require(script.Parent.Parent.Core.Flux)

export type ToggleOptions = {
	Title: string,
	Label: string,
	Description: string?,
	Icon: string?,
	Default: boolean?,
	Callback: ((boolean) -> ())?,
}
export type LinkOptions = { Title: string, Callback: () -> () }
export type Action = { Title: string, Icon: string?, Swatch: Color3?, Callback: () -> () }
export type MenuItem = {
	Title: string?,
	Icon: string?,
	Swatch: Color3?,
	Separator: boolean?,
	Checked: boolean?,
	Disabled: boolean?,
	Callback: (() -> ())?,
}
export type MenuFlyoutOptions = {
	Anchor: GuiObject?,
	Position: Vector2?,
	Width: number?,
	AlignLeft: boolean?,
	Items: { MenuItem },
}
export type SplitOptions = {
	Title: string,
	Label: string,
	Description: string?,
	Icon: string?,
	Callback: () -> (),
	Items: { Action },
	Style: ("Standard" | "Accent")?,
}

local function toggle(parent: UI.Scope, o: ToggleOptions)
	local s = UI.row(parent, o.Label, 60, o.Icon, o.Description)
	local read, write = Flux.signal(o.Default == true)
	local button = UI.button(s, s.host, o.Title, false, nil, nil, nil, read)
	local width = game:GetService("TextService")
		:GetTextSize(o.Title, button.TextSize, button.Font, Vector2.new(1000, 34)).X
	UI.trailing(s, button, function()
		return math.max(96, math.ceil(width) + 32)
	end)
	local function set(v: boolean)
		if s.owner:IsDestroyed() or read() == v then
			return
		end
		write(v)
		if o.Callback then
			o.Callback(v)
		end
	end
	s.owner:Give(button.Activated:Connect(function()
		set(not read())
	end))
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

local function link(parent: UI.Scope, o: LinkOptions)
	local s = UI.row(parent, o.Title, 0)
	s.host.Size = UDim2.new(1, 0, 0, 48)
	local width = game:GetService("TextService")
		:GetTextSize(o.Title, Theme.Typography.BodySize, Theme.Typography.Body, Vector2.new(1000, 34)).X
	local b = UI.ghostButton(s, s.host, o.Title, UDim2.new(1, -16, 0, 32))
	b.Position = UDim2.fromOffset(8, 8)
	Flux.create(s.owner, "UISizeConstraint", b, function(c: UISizeConstraint)
		c.MaxSize = Vector2.new(math.ceil(width) + 20, 32)
	end)
	local label = UI.label(s, b, o.Title, false)
	label.Position = UDim2.fromOffset(8, 0)
	label.Size = UDim2.new(1, -16, 1, 0)
	local down, hover = false, false
	local function paint()
		local p = s.ctx.palette()
		label.TextColor3 = if down then p.AccentTextPressed elseif hover then p.AccentTextHover else p.AccentText
	end
	Flux.effect(s.owner, paint)
	s.owner:Give(b.MouseButton1Down:Connect(function()
		down = true
		paint()
	end))
	local function release()
		down = false
		paint()
	end
	s.owner:Give(b.MouseButton1Up:Connect(release))
	s.owner:Give(b.MouseEnter:Connect(function()
		hover = true
		paint()
	end))
	s.owner:Give(b.MouseLeave:Connect(function()
		hover = false
		release()
	end))
	s.owner:Give(b.Activated:Connect(function()
		o.Callback()
	end))
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function fillMenu(pop: UI.Scope, items: { MenuItem })
	local list = UI.scroll(pop, pop.host)
	local rows: { TextButton } = {}
	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, 2)
	end
	for i, item in items do
		if item.Separator then
			local wrap = UI.frame(pop, list, "MenuSeparator", UDim2.new(1, 0, 0, 9))
			wrap.LayoutOrder = i
			local rule = UI.frame(pop, wrap, "Rule", UDim2.new(1, -16, 0, 1))
			rule.Position = UDim2.fromOffset(8, 4)
			rule.BackgroundTransparency = 0
			UI.paint(pop, function(p)
				rule.BackgroundColor3 = p.Divider
			end)
			continue
		end
		local titleText = item.Title or ""
		local disabled = item.Disabled == true
		local row = UI.ghostButton(pop, list, titleText, UDim2.new(1, 0, 0, 34))
		rows[i] = row
		row.LayoutOrder = i
		row.Interactable = not disabled
		local hasIcon = item.Icon ~= nil and item.Icon ~= ""
		local hasCheck = item.Checked ~= nil
		local inset = if hasCheck or hasIcon or item.Swatch then 38 else 12
		if item.Checked then
			UI.glyph(pop, row, "check", 11, 10, function(p)
				return if disabled then p.TextDisabled else p.TextPrimary
			end, 14)
		elseif item.Swatch then
			local chip = UI.frame(pop, row, "MenuSwatch", UDim2.fromOffset(16, 16))
			chip.Position = UDim2.fromOffset(11, 9)
			UI.surface(pop, chip, Theme.Radius.Control)
			chip.BackgroundColor3 = item.Swatch
		elseif hasIcon then
			UI.icon(pop, row, item.Icon, 10, 8, function(p)
				return if disabled then p.TextDisabled else p.TextPrimary
			end, 18)
		end
		local label = UI.label(pop, row, titleText, false)
		label.Position = UDim2.fromOffset(inset, 0)
		label.Size = UDim2.new(1, -inset - 8, 1, 0)
		if disabled then
			UI.paint(pop, function(p)
				label.TextColor3 = p.TextDisabled
			end)
		end
		pop.owner:Give(row.Activated:Connect(function()
			if disabled then
				return
			end
			pop.owner:Destroy()
			if item.Callback then
				item.Callback()
			end
		end))
	end
	return list, rows
end

local function menuHeight(items: { MenuItem }, start: number?): number
	local h = 12
	for i = start or 1, #items do
		local item = items[i]
		h += (if item.Separator then 9 else 34) + (if i < #items then 2 else 0)
	end
	return math.min(264, h)
end

local function menuFlyout(parent: UI.Scope, o: MenuFlyoutOptions): UI.Handle
	assert(#o.Items > 0, "MenuFlyout requires at least one item")
	local items = table.clone(o.Items)
	local tempOwner: any = nil
	local anchor = o.Anchor
	if not anchor and o.Position then
		local pos = o.Position
		local f = parent.ctx.scale()
		local origin = parent.ctx.view.AbsolutePosition
		local fork = parent.owner:Fork()
		tempOwner = fork
		anchor = Flux.create(fork, "Frame", parent.ctx.view, function(dot: Frame)
			dot.Name = "MenuAnchor"
			dot.BackgroundTransparency = 1
			dot.BorderSizePixel = 0
			dot.Size = UDim2.fromOffset(1, 1)
			dot.Position = UDim2.fromOffset(math.round((pos.X - origin.X) / f), math.round((pos.Y - origin.Y) / f))
		end)
	end
	local pop = UI.popup(parent, anchor, o.Width or 212, menuHeight(items), {
		pad = 6,
		alignLeft = o.AlignLeft,
		lightDismiss = true,
	})
	if tempOwner then
		if pop.owner:IsDestroyed() then
			tempOwner:Destroy()
		else
			pop.owner:Give(function()
				tempOwner:Destroy()
			end)
		end
	end
	if not pop.owner:IsDestroyed() then
		fillMenu(pop, items)
	end
	return {
		Destroy = function(_self: unknown)
			pop.owner:Destroy()
		end,
	}
end

local function menu(s: UI.Scope, host: GuiObject, more: TextButton, arrow: Frame, items: { Action })
	local turn = UI.tween(s, arrow)
	s.owner:Give(more.Activated:Connect(function()
		local pop = UI.popup(
			s,
			host,
			math.max(196, math.round(host.AbsoluteSize.X / s.ctx.scale())),
			math.min(248, 38 * #items + 8),
			{ pad = 6 }
		)
		if pop.owner:IsDestroyed() then
			return
		end
		turn({ Rotation = 180 }, Theme.Motion.Control)
		pop.owner:Give(function()
			turn({ Rotation = 0 }, Theme.Motion.Control)
		end)
		fillMenu(pop, items)
	end))
end

export type BarOptions = { Menus: { { Title: string, Items: { Action } } } }
local function bar(parent: UI.Scope, o: BarOptions)
	assert(#o.Menus > 0, "MenuBar requires menus")
	for _, m in o.Menus do
		assert(#m.Items > 0, "MenuBar requires actions in each menu")
	end
	local s = UI.row(parent, "MenuBar", 0)
	s.host.Size = UDim2.new(1, 0, 0, 46)
	local rail = Flux.create(s.owner, "ScrollingFrame", s.host, function(v: ScrollingFrame)
		v.Name = "MenuHeaders"
		v.Position = UDim2.fromOffset(8, 6)
		v.Size = UDim2.new(1, -16, 0, 36)
		v.BackgroundTransparency = 1
		v.BorderSizePixel = 0
		v.ScrollingDirection = Enum.ScrollingDirection.X
		v.ScrollBarThickness = 2
	end)
	local headers: { TextButton } = {}
	local function open(i: number)
		local button = headers[i]
		local items = o.Menus[i].Items
		local pop = UI.popup(s, button, 214, math.min(248, 38 * #items + 8), { pad = 6, alignLeft = true })
		if pop.owner:IsDestroyed() then
			return
		end
		fillMenu(pop, items)
		-- The flyout backdrop blocks the original headers. Mirror their hit areas
		-- above it so pointer movement can switch menus without a second click.
		local overlay = pop.overlay :: Frame
		for j, header in headers do
			local hit = Flux.create(pop.owner, "TextButton", overlay, function(v: TextButton)
				v.Name = "MenuHit_" .. o.Menus[j].Title
				v.Text = ""
				v.AutoButtonColor = false
				v.BackgroundTransparency = 1
				v.ZIndex = 2
			end)
			if i == j then
				UI.round(pop, hit, Theme.Radius.Control)
				UI.paint(pop, function(p)
					hit.BackgroundColor3 = p.SubtleFillHover
					hit.BackgroundTransparency = p.SubtleFillHoverTransparency
				end)
			end
			local function place()
				local scale = s.ctx.scale()
				local left = math.max(header.AbsolutePosition.X, rail.AbsolutePosition.X)
				local right = math.min(
					header.AbsolutePosition.X + header.AbsoluteSize.X,
					rail.AbsolutePosition.X + rail.AbsoluteSize.X
				)
				hit.Position = UDim2.fromOffset(
					(left - overlay.AbsolutePosition.X) / scale,
					(header.AbsolutePosition.Y - overlay.AbsolutePosition.Y) / scale
				)
				hit.Size = UDim2.fromOffset(math.max(0, right - left) / scale, header.AbsoluteSize.Y / scale)
			end
			place()
			pop.owner:Give(header:GetPropertyChangedSignal("AbsolutePosition"):Connect(place))
			pop.owner:Give(rail:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
			if i ~= j then
				pop.owner:Give(hit.MouseEnter:Connect(function()
					open(j)
				end))
			end
			pop.owner:Give(hit.Activated:Connect(function()
				open(j)
			end))
		end
	end
	local x = 0
	for i, m in o.Menus do
		local width = math.ceil(
			game:GetService("TextService")
				:GetTextSize(m.Title, Theme.Typography.BodySize, Theme.Typography.Body, Vector2.new(1000, 32)).X
		) + 26
		local button = UI.ghostButton(s, rail, "Menu_" .. m.Title, UDim2.fromOffset(width, 32))
		headers[i] = button
		button.Position = UDim2.fromOffset(x, 0)
		button.Text = m.Title
		button.FontFace = Theme.Typography.BodyFace
		button.TextSize = Theme.Typography.BodySize
		UI.paint(s, function(p)
			button.TextColor3 = p.TextPrimary
			rail.ScrollBarImageColor3 = p.StrokeStrong
		end)
		s.owner:Give(button.Activated:Connect(function()
			open(i)
		end))
		x += width + 2
	end
	rail.CanvasSize = UDim2.fromOffset(x, 0)
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

export type MenuOptions = {
	Title: string,
	Label: string,
	Description: string?,
	Icon: string?,
	Items: { Action },
	Style: ("Standard" | "Accent")?,
}
local function dropdown(parent: UI.Scope, o: MenuOptions)
	assert(#o.Items > 0, "DropDownButton requires menu actions")
	local s = UI.row(parent, o.Label, 60, o.Icon, o.Description)
	local accent = o.Style == "Accent"
	local button = UI.button(s, s.host, o.Title, accent, 10, 32)
	button.TextXAlignment = Enum.TextXAlignment.Left
	UI.trailing(s, button)
	local arrow = UI.glyph(s, button, "down", 0, 0, function(p)
		return if accent then p.TextOnAccent else p.TextSecondary
	end, 16)
	arrow.AnchorPoint = Vector2.new(0, 0.5)
	arrow.Position = UDim2.new(1, 8, 0.5, 0)
	menu(s, button, button, arrow, table.clone(o.Items))
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

export type ToggleSplitOptions = ToggleOptions & { Items: { Action } }
local function splitParts(
	parent: UI.Scope,
	o: SplitOptions | ToggleSplitOptions,
	accent: boolean,
	checked: (() -> boolean)?
)
	assert(#o.Items > 0, "SplitButton requires at least one menu action")
	local items = table.clone(o.Items)
	local s = UI.row(parent, o.Label, 60, o.Icon, o.Description)
	local host = UI.frame(s, s.host, if checked then "ToggleSplitButton" else "SplitButton", UDim2.new())
	UI.trailing(s, host)
	local main = UI.button(s, host, o.Title, accent, nil, nil, nil, checked)
	local more = UI.button(s, host, if checked then "ToggleSplitMenu" else "SplitMenu", accent, 0, 0, nil, checked)
	main.Size = UDim2.new(1, -37, 1, 0)
	more.Text = ""
	more.Size = UDim2.fromOffset(36, 34)
	more.Position = UDim2.new(1, -36, 0, 0)
	local left = main:FindFirstChildOfClass("UICorner")
	local right = more:FindFirstChildOfClass("UICorner")
	if left and right then
		left.TopRightRadius = UDim.new(0, 0)
		left.BottomRightRadius = UDim.new(0, 0)
		right.TopLeftRadius = UDim.new(0, 0)
		right.BottomLeftRadius = UDim.new(0, 0)
	end
	local arrow = UI.glyph(s, more, "down", 10, 9, function(p)
		return if accent or (checked and checked()) then p.TextOnAccent else p.TextPrimary
	end, 16)
	menu(s, host, more, arrow, items)
	return s, main
end

local function split(parent: UI.Scope, o: SplitOptions)
	local s, main = splitParts(parent, o, o.Style == "Accent", nil)
	s.owner:Give(main.Activated:Connect(function()
		UI.dismiss(s.ctx)
		o.Callback()
	end))
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function toggleSplit(parent: UI.Scope, o: ToggleSplitOptions)
	local read, write = Flux.signal(o.Default == true)
	local s, main = splitParts(parent, o, false, read)
	local function set(v: boolean)
		if s.owner:IsDestroyed() or read() == v then
			return
		end
		write(v)
		if o.Callback then
			o.Callback(v)
		end
	end
	s.owner:Give(main.Activated:Connect(function()
		UI.dismiss(s.ctx)
		set(not read())
	end))
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_: unknown, v: boolean)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({
	toggle = toggle,
	link = link,
	split = split,
	dropdown = dropdown,
	bar = bar,
	toggleSplit = toggleSplit,
	fillMenu = fillMenu,
	menuFlyout = menuFlyout,
	menuHeight = menuHeight,
})
