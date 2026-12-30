--!strict
local Purgare = require(script.Parent.Parent.Core.Purgare)
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Shortcuts = require(script.Parent.Parent.Core.Shortcuts)

export type ToggleOptions = {
	Title: string,
	Label: string,
	Description: string?,
	Icon: string?,
	Default: boolean?,
	Callback: ((boolean) -> ())?,
}
export type LinkOptions = { Title: string, Callback: () -> () }
export type Action = {
	Title: string,
	Icon: string?,
	Swatch: Color3?,
	-- A chord such as "Ctrl+S" that works while the control is on screen.
	Accelerator: string?,
	Callback: () -> (),
}
export type MenuItem = {
	Title: string?,
	Icon: string?,
	Swatch: Color3?,
	Separator: boolean?,
	Checked: boolean?,
	Toggle: boolean?,
	RadioGroup: string?,
	Accelerator: string?,
	Items: { MenuItem }?,
	CheckedChanged: ((boolean) -> ())?,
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
	local read, write = Reactive.signal(o.Default == true)
	local button = UI.button(s, s.host, o.Title, false, nil, nil, nil, read)
	local width = UI.measure(o.Title, button.TextSize, button.FontFace, Vector2.new(1000, 32)).X
	UI.trailing(s, button, function()
		return math.max(96, math.ceil(width) + 24)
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
	s.owner:Connect(button.Activated, function()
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

local function link(parent: UI.Scope, o: LinkOptions)
	local s = UI.row(parent, o.Title, 0)
	local height = s.height or Theme.Row.Item
	s.host.Size = UDim2.new(1, 0, 0, height)
	local width = UI.measure(o.Title, Theme.Typography.BodySize, Theme.Typography.Body, Vector2.new(1000, 32)).X
	local b = UI.ghostButton(s, s.host, o.Title, UDim2.new(1, -16, 0, 32))
	b.Position = UDim2.fromOffset(8, (height - 32) / 2)
	Reactive.create(s.owner, "UISizeConstraint", b, function(c: UISizeConstraint)
		c.MaxSize = Vector2.new(math.ceil(width) + 20, 32)
	end)
	local label = UI.label(s, b, o.Title, false)
	label.Position = UDim2.fromOffset(8, 0)
	label.Size = UDim2.new(1, -16, 1, 0)
	local hover, down = UI.pointer(s, b)
	UI.paint(s, function(p)
		label.TextColor3 = if down() then p.AccentTextPressed elseif hover() then p.AccentTextHover else p.AccentText
	end)
	s.owner:Connect(b.Activated, function()
		o.Callback()
	end)
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

-- WinUI menus inset their items by 4px and leave the same gap between them.
local MENU_PAD = 4
-- WinUI uses narrow rows for a mouse and taller ones for touch.
local function menuRow(): number
	return if UI.isTouchOnly() then 36 else 28
end
local function menuHeight(items: { MenuItem }, start: number?): number
	local h, rowH = 2 * MENU_PAD, menuRow()
	for i = start or 1, #items do
		local item = items[i]
		h += (if item.Separator then 1 else rowH) + (if i < #items then MENU_PAD else 0)
	end
	return math.min(504, h)
end

local MENU_WIDTH, MENU_MAX_WIDTH = 212, 380
local function suffixWidth(accelerator: string): number
	local size =
		UI.measure(accelerator, Theme.Typography.CaptionSize, Theme.Typography.Body, Vector2.new(300, 20))
	return math.clamp(size.X + 4, 32, 96)
end
-- Commands at one level share a leading gutter once any of them needs it.
local function menuInset(items: { MenuItem }): number
	for _, item in items do
		if item.Checked ~= nil or item.Toggle or item.RadioGroup or item.Swatch or (item.Icon and item.Icon ~= "") then
			return 39
		end
	end
	return 12
end
-- Grow past the usual width so a command is not cut off by its shortcut.
local function menuWidth(items: { MenuItem }): number
	local inset, widest = menuInset(items), MENU_WIDTH
	for _, item in items do
		if item.Title then
			local title = UI.measure(
				item.Title,
				Theme.Typography.BodySize,
				Theme.Typography.Body,
				Vector2.new(MENU_MAX_WIDTH, 20)
			).X
			local trailing = if item.Items then 36 elseif item.Accelerator then suffixWidth(item.Accelerator) + 24 else 8
			widest = math.max(widest, inset + math.ceil(title) + 4 + trailing + 12)
		end
	end
	return math.min(widest, MENU_MAX_WIDTH)
end

local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")

local function fillMenu(
	pop: UI.Scope,
	items: { MenuItem },
	root: UI.Scope?,
	back: (() -> ())?,
	cascade: boolean?
): (ScrollingFrame, { TextButton })
	local top = root or pop
	local rowH = menuRow()
	local list = UI.scroll(pop, pop.host)
	local rows: { TextButton } = {}
	local selects: { [TextButton]: (boolean, boolean?) -> () } = {}
	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, MENU_PAD)
	end
	-- The list reaches the menu's edges, so separators span the full width and rows inset themselves.
	list.Position = UDim2.fromOffset(-MENU_PAD, 0)
	list.Size = UDim2.new(1, 2 * MENU_PAD, 1, 0)
	UI.padText(pop, list, MENU_PAD, MENU_PAD)
	local child: UI.Scope? = nil
	local current: TextButton? = nil
	local hoverKey = {}
	local function cancel()
		pop.owner:RemoveKey(hoverKey)
	end
	local function closeChild()
		cancel()
		if child then
			child.owner:Destroy()
			child = nil
		end
		if current and not pop.owner:IsDestroyed() then
			selects[current](false)
		end
		current = nil
		list.Visible = true
	end
	local commands: { [number]: () -> () } = {}
	pop.owner:Connect(input.InputBegan, function(e: InputObject, processed: boolean)
		if processed or child or input:GetFocusedTextBox() or top.owner:IsDestroyed() or not e.KeyCode then
			return
		end
		if back and (e.KeyCode == Enum.KeyCode.Left or e.KeyCode == Enum.KeyCode.DPadLeft) then
			back()
			return
		end
		for i, item in items do
			if item.Disabled or item.Separator then
				continue
			end
			local k = e.KeyCode
			if
				(item.Accelerator and Shortcuts.matches(item.Accelerator, k))
				or (
					gui.SelectedObject == rows[i]
					and (
						(item.Items and (k == Enum.KeyCode.Right or k == Enum.KeyCode.DPadRight))
						or k == Enum.KeyCode.Return
					)
				)
			then
				-- The menu closes here, so the window must not run the same key again.
				top.ctx.handledKey = e
				commands[i]()
				return
			end
		end
	end)
	if back and not cascade then
		local previous = UI.ghostButton(pop, list, "MenuBack", UDim2.new(1, 0, 0, rowH))
		previous.LayoutOrder = 0
		UI.glyph(pop, previous, "chevronLeft", 11, (rowH - 12) / 2, nil, 12)
		local caption = UI.label(pop, previous, "Back", false)
		caption.Position = UDim2.fromOffset(36, 0)
		caption.Size = UDim2.new(1, -48, 1, 0)
		pop.owner:Connect(previous.Activated, function()
			back()
		end)
	end
	local inset = menuInset(items)
	for i, item in items do
		if item.Separator then
			local wrap = UI.frame(pop, list, "MenuSeparator", UDim2.new(1, 0, 0, 1))
			wrap.LayoutOrder = i
			local rule = UI.frame(pop, wrap, "Rule", UDim2.new(1, 2 * MENU_PAD, 1, 0))
			rule.Position = UDim2.fromOffset(-MENU_PAD, 0)
			rule.BackgroundTransparency = 0
			UI.paint(pop, function(p)
				rule.BackgroundColor3 = p.Divider
				rule.Size = UDim2.new(1, 2 * MENU_PAD, Theme.StrokeWidth / pop.ctx.scale(), 0)
			end)
			continue
		end
		local titleText = item.Title or ""
		local disabled = item.Disabled == true
		local row, select = UI.ghostButton(pop, list, titleText, UDim2.new(1, 0, 0, rowH))
		rows[i] = row
		selects[row] = select
		row.LayoutOrder = i
		row.Interactable = not disabled
		row.Selectable = not disabled
		local hasIcon = item.Icon ~= nil and item.Icon ~= ""
		if item.RadioGroup and item.Checked then
			local dot = UI.frame(pop, row, "Radio", UDim2.fromOffset(6, 6))
			dot.Position = UDim2.fromOffset(14, (rowH - 6) / 2)
			dot.BackgroundTransparency = 0
			UI.round(pop, dot, "Pill")
			UI.paint(pop, function(p)
				dot.BackgroundColor3 = if disabled then p.TextDisabled else p.TextPrimary
			end)
		elseif item.Checked then
			UI.glyph(pop, row, "check", 13, (rowH - 12) / 2, function(p)
				return if disabled then p.TextDisabled else p.TextPrimary
			end, 12)
		elseif item.Swatch then
			local chip = UI.frame(pop, row, "MenuSwatch", UDim2.fromOffset(16, 16))
			chip.Position = UDim2.fromOffset(11, (rowH - 16) / 2)
			UI.surface(pop, chip, Theme.Radius.Control)
			chip.BackgroundColor3 = item.Swatch
		elseif hasIcon then
			UI.icon(pop, row, item.Icon, 11, (rowH - 16) / 2, function(p)
				return if disabled then p.TextDisabled else p.TextPrimary
			end, 16)
		end
		local label = UI.label(pop, row, titleText, false)
		label.Position = UDim2.fromOffset(inset, 0)
		label.Size = UDim2.new(1, -inset - 8, 1, 0)
		if item.Items then
			local arrow = UI.glyph(pop, row, "chevronRight", 0, 0, function(p)
				return if disabled then p.TextDisabled else p.TextSecondary
			end, 12)
			arrow.Position = UDim2.new(1, -23, 0.5, -6)
			label.Size = UDim2.new(1, -inset - 36, 1, 0)
		elseif item.Accelerator then
			local suffix = UI.label(pop, row, item.Accelerator, true)
			local width = suffixWidth(item.Accelerator)
			suffix.TextSize = Theme.Typography.CaptionSize
			suffix.TextXAlignment = Enum.TextXAlignment.Right
			suffix.Position = UDim2.new(1, -width - 11, 0, 0)
			suffix.Size = UDim2.new(0, width, 1, 0)
			label.Size = UDim2.new(1, -inset - width - 24, 1, 0)
			if disabled then
				UI.paint(pop, function(p)
					suffix.TextColor3 = p.TextDisabled
				end)
			end
		end
		if disabled then
			UI.paint(pop, function(p)
				label.TextColor3 = p.TextDisabled
			end)
		end
		local function openSub(focus: boolean)
			local nested = item.Items
			if disabled or not nested or current == row then
				return
			end
			closeChild()
			local sub = UI.child(pop)
			current = row
			child = sub
			-- The parent item stays lit while its submenu is open.
			select(true)
			local overlay = top.overlay
			local scale = pop.ctx.scale()
			local bounds = pop.ctx.view.AbsoluteSize / scale
			local pos = (row.AbsolutePosition - pop.ctx.view.AbsolutePosition) / scale
			local right = pos.X + row.AbsoluteSize.X / scale + 4
			local width = menuWidth(nested)
			local side = overlay ~= nil
				and not UI.isTouchOnly()
				and (right + width + 8 <= bounds.X or pos.X >= width + 8)
			if side and overlay then
				local h = math.min(menuHeight(nested), math.max(36, bounds.Y - 16))
				local panel = UI.frame(sub, overlay, "SubMenu", UDim2.fromOffset(width, h))
				panel.ZIndex = pop.host.ZIndex + 5
				panel.Active = true
				panel.Position = UDim2.fromOffset(
					if right + width + 8 <= bounds.X then right else pos.X - width - 4,
					math.clamp(pos.Y - MENU_PAD, 8, math.max(8, bounds.Y - h - 8))
				)
				panel.BackgroundTransparency = 0
				UI.round(sub, panel, Theme.Radius.Surface)
				local stroke = UI.hairline(sub.owner, panel, sub.ctx.scale)
				UI.paint(sub, function(p)
					UI.paintFlyout(p, panel, stroke)
				end)
				UI.shadow(sub, overlay, panel, Theme.Radius.Surface, panel.ZIndex - 1)
				UI.acrylic(sub.owner, panel, pop.ctx.acrylic)
				sub.host = UI.frame(sub, panel, "SubMenuInner", UDim2.new(1, -2 * MENU_PAD, 1, -2 * MENU_PAD))
				sub.host.Position = UDim2.fromOffset(MENU_PAD, MENU_PAD)
				sub.host.ZIndex = panel.ZIndex + 1
				local open = UI.transition(
					sub.owner,
					0,
					UI.unfold(panel, sub.host, panel.Position, panel.Size, Vector2.new(width, h), MENU_PAD),
					false,
					sub.ctx.motion
				)
				open(1, Theme.Motion.Slide)
			else
				list.Visible = false
			end
			local _, buttons = fillMenu(sub, nested, top, function()
				closeChild()
				gui.SelectedObject = row
			end, side)
			if focus then
				for j, entry in nested do
					if buttons[j] and not entry.Disabled then
						gui.SelectedObject = buttons[j]
						break
					end
				end
			end
		end
		pop.owner:Connect(row.MouseEnter, function()
			cancel()
			if current == row or UI.isTouchOnly() then
				return
			end
			if child or item.Items then
				pop.owner:Set(
					hoverKey,
					task.delay(0.25, function()
						pop.owner:DetachKey(hoverKey)
						closeChild()
						if item.Items and top.overlay then
							openSub(false)
						end
					end)
				)
			end
		end)
		pop.owner:Connect(row.MouseLeave, cancel)
		local function invoke()
			if disabled then
				return
			end
			if item.Items then
				openSub(gui.SelectedObject == row)
				return
			end
			if item.RadioGroup then
				for _, peer in items do
					if peer.RadioGroup == item.RadioGroup then
						peer.Checked = peer == item
					end
				end
			elseif item.Toggle then
				item.Checked = not item.Checked
			end
			top.owner:Destroy()
			if item.CheckedChanged then
				item.CheckedChanged(item.Checked == true)
			end
			if item.Callback then
				item.Callback()
			end
		end
		commands[i] = invoke
		pop.owner:Connect(row.Activated, function()
			invoke()
		end)
	end
	return list, rows
end

local function menuFlyout(parent: UI.Scope, o: MenuFlyoutOptions): UI.Handle
	assert(#o.Items > 0, "MenuFlyout requires at least one item")
	local items = table.clone(o.Items)
	local tempOwner: Purgare.Purgare? = nil
	local anchor = o.Anchor
	if not anchor and o.Position then
		local pos = o.Position
		local f = parent.ctx.scale()
		local origin = parent.ctx.view.AbsolutePosition
		local fork = parent.owner:Extend()
		tempOwner = fork
		anchor = Reactive.create(fork, "Frame", parent.ctx.view, function(dot: Frame)
			dot.Name = "MenuAnchor"
			dot.BackgroundTransparency = 1
			dot.BorderSizePixel = 0
			dot.Size = UDim2.fromOffset(1, 1)
			dot.Position = UDim2.fromOffset(math.round((pos.X - origin.X) / f), math.round((pos.Y - origin.Y) / f))
		end)
	end
	local pop = UI.popup(parent, anchor, o.Width or menuWidth(items), menuHeight(items), {
		pad = MENU_PAD,
		-- A context menu grows right and down from the pointer.
		alignLeft = if o.AlignLeft == nil then o.Anchor == nil else o.AlignLeft,
		lightDismiss = true,
		unfold = true,
	})
	if tempOwner then
		pop.owner:Add(tempOwner)
	end
	if not pop.owner:IsDestroyed() then
		fillMenu(pop, items, nil, nil)
	end
	return {
		Destroy = function(_self: unknown)
			pop.owner:Destroy()
		end,
	}
end

local function actionItems(actions: { Action }): { MenuItem }
	local result: { MenuItem } = {}
	for i, v in actions do
		result[i] = {
			Title = v.Title,
			Icon = v.Icon,
			Swatch = v.Swatch,
			Accelerator = v.Accelerator,
			Callback = v.Callback,
		}
	end
	return result
end
-- A menu's shortcuts also work while the menu is closed and its button is on screen.
local function bindActions(s: UI.Scope, items: { Action })
	for _, action in items do
		if action.Accelerator then
			Shortcuts.bind(s, action.Accelerator, action.Callback, function()
				return UI.visibleIn(s.host, s.ctx.view)
			end)
		end
	end
end
local function menu(s: UI.Scope, host: GuiObject, more: TextButton, arrow: Frame, items: { Action })
	bindActions(s, items)
	UI.pressChevron(s, more, arrow)
	s.owner:Connect(more.Activated, function()
		local entries = actionItems(items)
		local width = math.max(menuWidth(entries), math.round(host.AbsoluteSize.X / s.ctx.scale()))
		local pop = UI.popup(s, host, width, menuHeight(entries), { pad = MENU_PAD, unfold = true })
		if pop.owner:IsDestroyed() then
			return
		end
		fillMenu(pop, entries, nil, nil)
	end)
end

export type BarOptions = { Menus: { { Title: string, Items: { Action } } } }
local function bar(parent: UI.Scope, o: BarOptions)
	assert(#o.Menus > 0, "MenuBar requires menus")
	for _, m in o.Menus do
		assert(#m.Items > 0, "MenuBar requires actions in each menu")
	end
	local s = UI.row(parent, "MenuBar", 0)
	s.host.Size = UDim2.new(1, 0, 0, 46)
	local rail = Reactive.create(s.owner, "ScrollingFrame", s.host, function(v: ScrollingFrame)
		v.Name = "MenuHeaders"
		v.Position = UDim2.fromOffset(6, 7)
		v.Size = UDim2.new(1, -12, 0, 36)
		v.BackgroundTransparency = 1
		v.BorderSizePixel = 0
		v.ScrollingDirection = Enum.ScrollingDirection.X
		v.ScrollBarThickness = 2
	end)
	local headers: { TextButton } = {}
	local function open(i: number)
		local button = headers[i]
		local items = o.Menus[i].Items
		local entries = actionItems(items)
		local pop = UI.popup(
			s,
			button,
			menuWidth(entries),
			menuHeight(entries),
			{ pad = MENU_PAD, alignLeft = true, unfold = true }
		)
		if pop.owner:IsDestroyed() then
			return
		end
		fillMenu(pop, entries, nil, nil)
		-- The flyout backdrop blocks the original headers. Mirror their hit areas
		-- above it so pointer movement can switch menus without a second click.
		local overlay = pop.overlay :: Frame
		for j, header in headers do
			local hit = Reactive.create(pop.owner, "TextButton", overlay, function(v: TextButton)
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
			pop.owner:Connect(header:GetPropertyChangedSignal("AbsolutePosition"), place)
			pop.owner:Connect(rail:GetPropertyChangedSignal("AbsoluteSize"), place)
			if i ~= j then
				pop.owner:Connect(hit.MouseEnter, function()
					open(j)
				end)
			end
			pop.owner:Connect(hit.Activated, function()
				open(j)
			end)
		end
	end
	local x = 0
	for i, m in o.Menus do
		bindActions(s, m.Items)
		local width = math.ceil(
			UI.measure(m.Title, Theme.Typography.BodySize, Theme.Typography.Body, Vector2.new(1000, 32)).X
		) + 22
		local button = UI.ghostButton(s, rail, "Menu_" .. m.Title, UDim2.fromOffset(width, 32))
		headers[i] = button
		button.Position = UDim2.fromOffset(x, 0)
		button.Text = m.Title
		button.FontFace = Theme.Typography.BodyFace
		button.TextSize = Theme.Typography.BodySize
		local _, down = UI.pointer(s, button)
		UI.paint(s, function(p)
			button.TextColor3 = if down() then p.TextSecondary else p.TextPrimary
			rail.ScrollBarImageColor3 = p.StrokeStrong
		end)
		s.owner:Connect(button.Activated, function()
			open(i)
		end)
		x += width + 8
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
	local button = UI.button(s, s.host, o.Title, accent, 12, 31)
	button.TextXAlignment = Enum.TextXAlignment.Left
	UI.trailing(s, button, function(maxW: number, narrow: boolean)
		return if narrow then maxW else UI.textWidth(o.Title) + 43
	end)
	local arrow = UI.glyph(s, button, "down", 0, 0, function(p)
		return if accent then p.TextOnAccent else p.TextSecondary
	end, 12)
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
	UI.trailing(s, host, function(maxW: number, narrow: boolean)
		return if narrow then maxW else UI.textWidth(o.Title) + 24 + 36
	end)
	local main = UI.button(s, host, o.Title, accent, nil, nil, nil, checked)
	local more = UI.button(s, host, if checked then "ToggleSplitMenu" else "SplitMenu", accent, 0, 0, nil, checked)
	main.Size = UDim2.new(1, -36, 1, 0)
	more.Text = ""
	more.Size = UDim2.new(0, 35, 1, 0)
	more.Position = UDim2.new(1, -35, 0, 0)
	local left = main:FindFirstChildOfClass("UICorner")
	local right = more:FindFirstChildOfClass("UICorner")
	if left and right then
		left.TopRightRadius = UDim.new(0, 0)
		left.BottomRightRadius = UDim.new(0, 0)
		right.TopLeftRadius = UDim.new(0, 0)
		right.BottomLeftRadius = UDim.new(0, 0)
	end
	local arrow = UI.glyph(s, more, "down", 0, 0, function(p)
		return if accent or (checked and checked()) then p.TextOnAccent else p.TextSecondary
	end, 12)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.Position = UDim2.fromScale(0.5, 0.5)
	menu(s, host, more, arrow, items)
	return s, main
end

local function split(parent: UI.Scope, o: SplitOptions)
	local s, main = splitParts(parent, o, o.Style == "Accent", nil)
	s.owner:Connect(main.Activated, function()
		UI.dismiss(s.ctx)
		o.Callback()
	end)
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function toggleSplit(parent: UI.Scope, o: ToggleSplitOptions)
	local read, write = Reactive.signal(o.Default == true)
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
	s.owner:Connect(main.Activated, function()
		UI.dismiss(s.ctx)
		set(not read())
	end)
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
