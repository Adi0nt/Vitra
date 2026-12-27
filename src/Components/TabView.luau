--!strict
local input = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type TabItemOptions = {
	Id: string?,
	Title: string,
	Icon: string?,
	Body: string?,
	Closable: boolean?,
}
export type TabItemHandle = {
	Id: string,
	Content: Frame,
	Select: (self: TabItemHandle) -> (),
	Destroy: (self: TabItemHandle) -> (),
}
export type Options = {
	Title: string?,
	Tabs: { TabItemOptions },
	Default: string?,
	Height: number?,
	OnAdd: ((self: any) -> ())?,
	Callback: ((string) -> ())?,
}

local STRIP_PADDING = 8
-- Contrast themes draw TabViewBorderBrush in the highlight color.
local function outline(p: typeof(Theme.Dark)): Color3
	return if p.IsContrast then p.AccentFillDefault else p.StrokeDefault
end
local function new(parent: UI.Scope, o: Options)
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "TabView", 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local root = UI.frame(s, s.host, "TabView", UDim2.new(1, 0, 0, 0))
	root.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, root, 0)
	Reactive.create(s.owner, "UIPadding", root, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 16)
		p.PaddingRight = UDim.new(0, 16)
		p.PaddingTop = UDim.new(0, if hasTitle then 10 else 12)
		p.PaddingBottom = UDim.new(0, 12)
	end)
	if hasTitle then
		local heading = UI.label(s, root, o.Title :: string, false)
		heading.FontFace = Theme.Typography.SemiBoldFace
		heading.LayoutOrder = 0
		Reactive.create(s.owner, "UIPadding", heading, function(p: UIPadding)
			p.PaddingBottom = UDim.new(0, 8)
		end)
	end
	-- 32px tabs under 8px of the strip (TabViewHeaderPadding).
	local header = UI.frame(s, root, "TabStrip", UDim2.new(1, 0, 0, STRIP_PADDING + 32))
	header.LayoutOrder = 1
	header.ZIndex = 2
	-- The strip shows the window base, so the selected tab reads as part of the page under it.
	header.BackgroundTransparency = 0
	local stripCorner = UI.corner(s.owner, header, Theme.Radius.Surface)
	stripCorner.BottomLeftRadius = UDim.new(0, 0)
	stripCorner.BottomRightRadius = UDim.new(0, 0)
	local addSpace = if o.OnAdd then 40 else 0
	local rail = Reactive.create(s.owner, "ScrollingFrame", header, function(f: ScrollingFrame)
		f.Name = "TabButtons"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ScrollingDirection = Enum.ScrollingDirection.X
		f.CanvasSize = UDim2.fromOffset(0, 0)
		f.AutomaticCanvasSize = Enum.AutomaticSize.X
		f.ScrollBarThickness = 0
		-- Studio still draws a bar with no thickness as a thin line.
		f.ScrollBarImageTransparency = 1
		f.Size = UDim2.new(1, -addSpace, 1, 0)
	end)
	Reactive.create(s.owner, "UIPadding", rail, function(p: UIPadding)
		p.PaddingTop = UDim.new(0, STRIP_PADDING)
	end)
	Reactive.create(s.owner, "UIListLayout", rail, function(l: UIListLayout)
		l.FillDirection = Enum.FillDirection.Horizontal
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Padding = UDim.new(0, 0)
	end)
	-- The selected document and its page share a surface. A clipped bridge
	-- covers the seam only under the visible portion of the selected tab.
	local seam = UI.frame(s, header, "TabSeam", UDim2.new(1, -addSpace, 0, 7))
	seam.Position = UDim2.new(0, 0, 1, -5)
	seam.ClipsDescendants = true
	seam.ZIndex = 3
	local bridge = UI.frame(s, seam, "TabBridge", UDim2.new())
	bridge.BackgroundTransparency = 0
	local curves: { Frame } = {}
	for _, right in { false, true } do
		local wing = UI.frame(s, bridge, "TabCurve", UDim2.fromOffset(5, 5))
		wing.Position = UDim2.new(if right then 1 else 0, if right then 0 else -5, 0, 0)
		wing.BackgroundTransparency = 0
		wing.ClipsDescendants = true
		local cutout = UI.frame(s, wing, "Cutout", UDim2.fromOffset(10, 10))
		cutout.Position = UDim2.fromOffset(if right then 0 else -5, -5)
		cutout.BackgroundTransparency = 0
		UI.round(s, cutout, "Pill")
		table.insert(curves, wing)
		table.insert(curves, cutout)
	end
	local pane = UI.frame(s, root, "TabContent", UDim2.new(1, 0, 0, o.Height or 88))
	pane.LayoutOrder = 2
	pane.BackgroundTransparency = 0
	local paneStroke = UI.surface(s, pane, Theme.Radius.Control)
	local paneCorner = pane:FindFirstChildOfClass("UICorner")
	if paneCorner then
		paneCorner.TopLeftRadius = UDim.new(0, 0)
	end
	UI.paint(s, function(p)
		header.BackgroundColor3 = p.LayerFillAlt
		pane.BackgroundColor3 = p.LayerFillDefault
		paneStroke.Color = outline(p)
		bridge.BackgroundColor3 = pane.BackgroundColor3
		for i, part in curves do
			part.BackgroundColor3 = if i % 2 == 1 then pane.BackgroundColor3 else p.LayerFillAlt
			-- The curves have no outline, so they would cut the visible one of a contrast theme.
			part.Visible = not p.IsContrast
		end
	end)

	type Entry = {
		id: string,
		button: TextButton,
		content: Frame,
		closable: boolean,
		owner: any,
		handle: TabItemHandle,
		separator: Frame,
		hover: () -> boolean,
	}
	local entries: { Entry } = {}
	local selectedSig, setSelected = Reactive.signal(nil :: Entry?)
	local serial = 0
	local function placeBridge()
		local item = selectedSig()
		bridge.Visible = item ~= nil
		if item then
			local f = s.ctx.scale()
			local x = (item.button.AbsolutePosition.X - rail.AbsolutePosition.X) / f
			local w = item.button.AbsoluteSize.X / f
			bridge.Position = UDim2.fromOffset(math.round(x) + 1, 0)
			bridge.Size = UDim2.fromOffset(math.max(0, math.round(w) - 2), 7)
		end
	end
	Reactive.effect(s.owner, placeBridge)
	s.owner:Connect(rail:GetPropertyChangedSignal("CanvasPosition"), placeBridge)
	local function revealSelected()
		local entry = selectedSig()
		if not entry then
			return
		end
		local railW = rail.AbsoluteSize.X
		if railW <= 0 or entry.button.AbsoluteSize.X <= 0 then
			return
		end
		local left = entry.button.AbsolutePosition.X - rail.AbsolutePosition.X + rail.CanvasPosition.X
		local right = left + entry.button.AbsoluteSize.X
		local curX = rail.CanvasPosition.X
		if left < curX or right - left >= railW then
			rail.CanvasPosition = Vector2.new(math.max(0, left), 0)
		elseif right > curX + railW then
			rail.CanvasPosition = Vector2.new(math.max(0, right - railW), 0)
		end
	end
	-- Keep the selected tab joined to the page and scroll the strip with
	-- buttons on overflow, without drawing a scrollbar through the join.
	local function scrollButton(forward: boolean)
		local b =
			UI.ghostButton(s, header, if forward then "NextTabPage" else "PreviousTabPage", UDim2.fromOffset(32, 24))
		b.Position = if forward
			then UDim2.new(1, -addSpace - 32, 0, STRIP_PADDING + 4)
			else UDim2.fromOffset(0, STRIP_PADDING + 4)
		UI.glyph(s, b, if forward then "chevronRight" else "chevronLeft", 10, 6, function(p)
			return p.TextSecondary
		end, 12)
		UI.tooltip(s, b, if forward then "Scroll tabs right" else "Scroll tabs left")
		s.owner:Connect(b.Activated, function()
			local overlap = 24 * s.ctx.scale()
			local step = math.max(overlap, rail.AbsoluteSize.X - overlap)
			local limit = math.max(0, rail.AbsoluteCanvasSize.X - rail.AbsoluteSize.X)
			local x = rail.CanvasPosition.X + (if forward then step else -step)
			rail.CanvasPosition = Vector2.new(math.clamp(x, 0, limit), 0)
		end)
		return b
	end
	local leftButton, rightButton = scrollButton(false), scrollButton(true)
	local addButton: TextButton? = nil
	local function fitStrip()
		local available = header.AbsoluteSize.X / s.ctx.scale() - addSpace
		local overflow = available >= 96 and rail.AbsoluteCanvasSize.X / s.ctx.scale() > available + 1
		local inset = if overflow then 36 else 0
		leftButton.Visible = overflow
		rightButton.Visible = overflow
		rail.Position = UDim2.fromOffset(inset, 0)
		rail.Size = UDim2.new(1, -addSpace - inset * 2, 1, 0)
		seam.Position = UDim2.new(0, inset, 1, -5)
		seam.Size = UDim2.new(1, -addSpace - inset * 2, 0, 7)
		if addButton then
			-- The add button follows the last tab until the strip overflows.
			local used = 0
			for _, entry in entries do
				used += entry.button.Size.X.Offset
			end
			if overflow then
				used = available
			end
			addButton.Position = UDim2.new(0, math.min(used, math.max(0, available)) + 4, 0, STRIP_PADDING + 4)
		end
		revealSelected()
		placeBridge()
	end
	Reactive.effect(s.owner, fitStrip)
	s.owner:Connect(header:GetPropertyChangedSignal("AbsoluteSize"), fitStrip)
	s.owner:Connect(rail:GetPropertyChangedSignal("AbsoluteCanvasSize"), fitStrip)
	local function selectEntry(entry: Entry?)
		if s.owner:IsDestroyed() or (entry and entry.owner:IsDestroyed()) or selectedSig() == entry then
			return
		end
		-- fitStrip observes the selection and reveals it once the insets are set.
		setSelected(entry)
		if entry and o.Callback then
			o.Callback(entry.id)
		end
	end
	s.owner:Connect(rail:GetPropertyChangedSignal("AbsoluteSize"), revealSelected)

	-- Dividers sit between resting tabs only. The selected and hovered tabs draw their own edges.
	local function paintSeparators()
		local selected = selectedSig()
		for i, entry in entries do
			local nextEntry = entries[i + 1]
			local plain = entry ~= selected and not entry.hover()
			local plainNext = nextEntry == nil or (nextEntry ~= selected and not nextEntry.hover())
			entry.separator.Visible = plain and plainNext
		end
	end
	local function addTab(cfg: TabItemOptions): TabItemHandle
		serial += 1
		local tabOwner = s.owner:Extend()
		local sub: UI.Scope = { owner = tabOwner, ctx = s.ctx, host = rail }
		local id = cfg.Id or cfg.Title
		local hasIcon = cfg.Icon ~= nil and cfg.Icon ~= ""
		local closable = cfg.Closable == true
		local width = 8 + (if hasIcon then 26 else 0) + UI.textWidth(cfg.Title, Theme.Typography.CaptionSize) + 2
		width = math.clamp(width + (if closable then 40 else 8), 100, 240)
		local btn = Reactive.create(tabOwner, "TextButton", rail, function(b: TextButton)
			b.Name = "Tab_" .. id
			b.AutoButtonColor = false
			b.Text = ""
			b.BorderSizePixel = 0
			b.BackgroundTransparency = 0
			b.LayoutOrder = serial
			b.Size = UDim2.fromOffset(width, 32)
		end)
		local corner = UI.corner(tabOwner, btn, Theme.Radius.Surface)
		corner.BottomLeftRadius = UDim.new(0, 0)
		corner.BottomRightRadius = UDim.new(0, 0)
		UI.focusRing(sub, btn, Theme.Radius.Control)
		local stroke = UI.hairline(tabOwner, btn, s.ctx.scale)
		local function syncBridge()
			local selected = selectedSig()
			if selected and selected.button == btn then
				placeBridge()
			end
		end
		tabOwner:Connect(btn:GetPropertyChangedSignal("AbsolutePosition"), syncBridge)
		tabOwner:Connect(btn:GetPropertyChangedSignal("AbsoluteSize"), syncBridge)
		local hover, down = UI.pointer(sub, btn)
		local x = 8
		if hasIcon then
			UI.icon(sub, btn, cfg.Icon, x, 8, function(p)
				return if selectedSig() and (selectedSig() :: Entry).id == id then p.TextPrimary else p.TextSecondary
			end, 16)
			x += 26
		end
		local label = UI.label(sub, btn, cfg.Title, false)
		label.TextSize = Theme.Typography.CaptionSize
		label.Position = UDim2.fromOffset(x, 0)
		label.Size = UDim2.new(1, -x - (if closable then 38 else 8), 1, 0)
		local bodyFrame =
			UI.frame({ owner = tabOwner, ctx = s.ctx, host = pane }, pane, "Page_" .. id, UDim2.fromScale(1, 1))
		Reactive.create(tabOwner, "UIPadding", bodyFrame, function(p: UIPadding)
			p.PaddingLeft = UDim.new(0, 12)
			p.PaddingRight = UDim.new(0, 12)
			p.PaddingTop = UDim.new(0, 10)
			p.PaddingBottom = UDim.new(0, 10)
		end)
		if cfg.Body and cfg.Body ~= "" then
			local bodyText = UI.label({ owner = tabOwner, ctx = s.ctx, host = bodyFrame }, bodyFrame, cfg.Body, true)
			bodyText.Size = UDim2.fromScale(1, 1)
			bodyText.TextYAlignment = Enum.TextYAlignment.Top
			bodyText.TextWrapped = true
			bodyText.TextTruncate = Enum.TextTruncate.None
		end
		local separator = UI.frame(sub, btn, "TabSeparator", UDim2.new())
		separator.AnchorPoint = Vector2.new(1, 0)
		separator.Position = UDim2.new(1, 0, 0, 8)
		separator.BackgroundTransparency = 0
		local entry: Entry
		local function paint()
			local active = selectedSig() == entry
			local p = UI.palette(s)
			btn.BackgroundColor3 = if active
				then p.LayerFillDefault
				elseif down() then p.SubtleFillPressed
				else p.SubtleFillHover
			btn.BackgroundTransparency = if active
				then 0
				elseif down() then p.SubtleFillPressedTransparency
				elseif hover() then p.SubtleFillHoverTransparency
				else 1
			stroke.Color = outline(p)
			stroke.Transparency = if active then 0 else 1
			label.TextColor3 = if active then p.TextPrimary elseif down() then p.TextTertiary else p.TextSecondary
			separator.BackgroundColor3 = p.Divider
			separator.Size = UDim2.new(Theme.StrokeWidth / s.ctx.scale() / width, 0, 1, -16)
			bodyFrame.Visible = active
		end
		local handle: TabItemHandle = {
			Id = id,
			Content = bodyFrame,
			Select = function(_: TabItemHandle)
				selectEntry(entry)
			end,
			Destroy = function(_: TabItemHandle)
				local idx = table.find(entries, entry)
				if not idx or tabOwner:IsDestroyed() then
					return
				end
				local focused = guiService.SelectedObject
				local restore = focused and (focused == btn or focused:IsDescendantOf(btn) or focused:IsDescendantOf(bodyFrame))
				table.remove(entries, idx)
				paintSeparators()
				local wasSel = selectedSig() == entry
				if wasSel then
					setSelected(nil)
				end
				tabOwner:Destroy()
				if wasSel and #entries > 0 then
					selectEntry(entries[math.min(idx, #entries)])
				end
				local nextEntry = selectedSig()
				if restore and nextEntry and not s.owner:IsDestroyed() then
					guiService.SelectedObject = nextEntry.button
				end
			end,
		}
		entry = {
			id = id,
			button = btn,
			content = bodyFrame,
			closable = closable,
			owner = tabOwner,
			handle = handle,
			separator = separator,
			hover = hover,
		}
		if closable then
			local closeBtn = UI.ghostButton(sub, btn, "CloseTab_" .. id, UDim2.fromOffset(32, 24))
			closeBtn.AnchorPoint = Vector2.new(1, 0.5)
			closeBtn.Position = UDim2.new(1, -4, 0.5, 0)
			UI.glyph(sub, closeBtn, "close", 10, 6, function(p)
				return p.TextSecondary
			end, 12)
			UI.tooltip(sub, closeBtn, "Close tab")
			tabOwner:Connect(closeBtn.Activated, function()
				handle:Destroy()
			end)
		end
		tabOwner:Connect(btn.Activated, function()
			selectEntry(entry)
		end)
		table.insert(entries, entry)
		Reactive.effect(tabOwner, paint)
		-- Reads the hover signals and the selection of every tab present at the time.
		Reactive.effect(tabOwner, paintSeparators)
		if not selectedSig() then
			selectEntry(entry)
		end
		return handle
	end

	local selfHandle: any
	if o.OnAdd then
		local onAdd = o.OnAdd
		local addBtn = UI.ghostButton(s, header, "AddTabButton", UDim2.fromOffset(32, 24))
		addButton = addBtn
		UI.glyph(s, addBtn, "add", 10, 6, function(p)
			return p.TextSecondary
		end, 12)
		UI.tooltip(s, addBtn, "Add tab")
		s.owner:Connect(addBtn.Activated, function()
			onAdd(selfHandle)
		end)
	end
	for _, cfg in o.Tabs do
		addTab(cfg)
	end
	fitStrip()
	if o.Default then
		for _, entry in entries do
			if entry.id == o.Default then
				selectEntry(entry)
				break
			end
		end
	end
	selfHandle = {
		AddTab = function(_: unknown, cfg: TabItemOptions): TabItemHandle
			return addTab(cfg)
		end,
		Select = function(_: unknown, id: string)
			for _, entry in entries do
				if entry.id == id then
					selectEntry(entry)
					return
				end
			end
		end,
		GetSelected = function(_: unknown): string?
			local cur = selectedSig()
			return if cur then cur.id else nil
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
	-- Route shortcuts to one visible strip per window. Selection wins over
	-- pointer history, including when multiple TabViews share a page.
	local views = s.ctx.tabViews
	table.insert(views, root)
	local function unregister()
		local index = table.find(views, root)
		if index then
			table.remove(views, index)
		end
	end
	s.owner:Add(unregister)
	s.owner:Connect(root.InputBegan, function(event)
		if event.UserInputType == Enum.UserInputType.MouseButton1 or event.UserInputType == Enum.UserInputType.Touch then
			unregister()
			table.insert(views, 1, root)
		end
	end)
	s.owner:Connect(input.InputBegan, function(event: InputObject, processed: boolean)
		local key = event.KeyCode
		if event.UserInputType ~= Enum.UserInputType.Keyboard
			or (key ~= Enum.KeyCode.Tab and key ~= Enum.KeyCode.W and key ~= Enum.KeyCode.F4 and key ~= Enum.KeyCode.T)
			or not (input:IsKeyDown(Enum.KeyCode.LeftControl) or input:IsKeyDown(Enum.KeyCode.RightControl))
			or s.ctx.popup or s.ctx.capture or event == s.ctx.capturedInput
			or not s.ctx.canUseShortcuts() or input:GetFocusedTextBox() or guiService.MenuIsOpen
		then
			return
		end
		local focused = guiService.SelectedObject
		if focused and not focused:IsDescendantOf(s.ctx.view) then
			return
		end
		-- Core UI consumes Tab, and directional GUI navigation can consume W
		-- before InputBegan, even with Control held.
		if processed and key ~= Enum.KeyCode.Tab and not (key == Enum.KeyCode.W and focused) then
			return
		end
		local target: Frame? = nil
		for _, view in views do
			if UI.visibleIn(view, s.ctx.view) then
				target = target or view
				if focused and focused:IsDescendantOf(view) then
					target = view
					break
				end
			end
		end
		if target ~= root then
			return
		end
		local entry = selectedSig()
		if key == Enum.KeyCode.T then
			if not o.OnAdd then
				return
			end
			o.OnAdd(selfHandle)
		elseif entry and key == Enum.KeyCode.Tab then
			local backwards = input:IsKeyDown(Enum.KeyCode.LeftShift) or input:IsKeyDown(Enum.KeyCode.RightShift)
			local index = table.find(entries, entry) :: number
			selectEntry(entries[(index - 1 + (if backwards then -1 else 1)) % #entries + 1])
		elseif entry and entry.closable then
			entry.handle:Destroy()
		else
			return
		end
		local selected = selectedSig()
		if focused and selected and not s.owner:IsDestroyed() and not s.ctx.popup then
			guiService.SelectedObject = selected.button
		end
	end)
	return selfHandle
end

return table.freeze({ new = new })
