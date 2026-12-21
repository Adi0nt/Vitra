--!strict
local Actions = require(script.Parent.Actions)
local Identity = require(script.Parent.Identity)
local Core = script.Parent.Parent.Core
local Section = require(script.Parent.Section)
local UI = require(Core.UI)
local Maid = require(Core.Maid)
local Flux = require(Core.Flux)
local Theme = require(Core.Theme)
local Layout = require(Core.WindowLayout)

type Palette = typeof(Theme.Dark)
export type BadgeKind = Identity.BadgeKind
export type BadgeValue = Identity.BadgeValue
export type Options = {
	Title: string,
	Icon: string?,
	Badge: BadgeValue?,
	BadgeKind: BadgeKind?,
	Columns: number?,
	Footer: boolean?,
	FullWidth: boolean?,
}
export type Tab = {
	Content: ScrollingFrame,
	AddSection: (self: Tab, options: Section.Options?) -> Section.Section,
	SetBadge: (self: Tab, value: BadgeValue, kind: BadgeKind?) -> (),
	GetBadge: (self: Tab) -> (BadgeValue, BadgeKind),
	Select: (self: Tab) -> (),
	IsSelected: (self: Tab) -> boolean,
	Destroy: (self: Tab) -> (),
}

type Entry = {
	button: TextButton,
	handle: Tab,
	owner: Maid.Maid,
}

local create = Flux.create
local motion = Theme.Motion
local ITEM_HEIGHT = 38
local ITEM_GAP = 4
local ITEM_STRIDE = ITEM_HEIGHT + ITEM_GAP

local function list(owner: Maid.Maid, parent: Frame, name: string, inset: number, gap: number): ScrollingFrame
	local scroll = create(owner, "ScrollingFrame", parent, function(s: ScrollingFrame)
		s.Name = name
		s.BackgroundTransparency = 1
		s.BorderSizePixel = 0
		s.Position = UDim2.fromOffset(inset, inset)
		s.Size = UDim2.new(1, -2 * inset, 1, -2 * inset)
		s.ScrollingDirection = Enum.ScrollingDirection.Y
		s.CanvasSize = UDim2.fromOffset(0, 0)
		s.AutomaticCanvasSize = Enum.AutomaticSize.Y
		s.Visible = false
	end)
	create(owner, "UIListLayout", scroll, function(layout: UIListLayout)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, gap)
	end)
	return scroll
end

local function attach(
	parent: Maid.Maid,
	navigation: Frame,
	content: Frame,
	ctx: UI.Context,
	profile: boolean,
	onInvoke: () -> (),
	horizontal: boolean?
)
	local rail = list(parent, navigation, "TabList", 4, ITEM_GAP)
	local footer = list(parent, navigation, "FooterItems", 4, ITEM_GAP)
	rail.Selectable = false
	footer.Selectable = false
	local footCount = 0
	if horizontal then
		for _, bar in { rail, footer } do
			bar.ScrollingDirection = Enum.ScrollingDirection.X
			bar.AutomaticCanvasSize = Enum.AutomaticSize.X
			local layout = bar:FindFirstChildOfClass("UIListLayout")
			if layout then
				layout.FillDirection = Enum.FillDirection.Horizontal
			end
		end
	end
	local navScope: UI.Scope = { owner = parent, ctx = ctx, host = navigation }
	local lane = UI.frame(navScope, navigation, "IndicatorLane", rail.Size)
	lane.ClipsDescendants = true
	lane.ZIndex = 3
	local pill = UI.frame(navScope, lane, "Indicator", UDim2.fromOffset(3, 16))
	pill.AnchorPoint = Vector2.new(0, 0.5)
	pill.BackgroundTransparency = 0
	pill.Visible = false
	UI.round(navScope, pill, "Pill")
	local tooltip = create(parent, "TextLabel", ctx.view, function(l: TextLabel)
		l.Name = "NavTooltip"
		l.Visible = false
		l.Active = false
		l.ZIndex = 90
		l.BackgroundTransparency = 0
		l.BorderSizePixel = 0
		l.Font = Theme.Typography.Body
		l.FontFace = Theme.Typography.BodyFace
		l.TextSize = Theme.Typography.CaptionSize
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.Size = UDim2.fromOffset(64, 28)
	end)
	UI.corner(parent, tooltip, Theme.Radius.Control)
	UI.tooltipShadow({ owner = parent, ctx = ctx, host = navigation }, tooltip)
	local tooltipStroke = UI.hairline(parent, tooltip, ctx.scale)
	local tooltipOwner: Entry? = nil
	local function hideTooltip(ownerEntry: Entry?)
		if ownerEntry == nil or tooltipOwner == ownerEntry then
			tooltipOwner = nil
			tooltip.Visible = false
		end
	end
	local function showTooltip(ownerEntry: Entry, button: TextButton, labelText: string)
		local factor = ctx.scale()
		if navigation.AbsoluteSize.X / factor >= 140 then
			hideTooltip(ownerEntry)
			return
		end
		tooltipOwner = ownerEntry
		tooltip.Text = labelText
		local textService = game:GetService("TextService")
		local bounds = textService:GetTextSize(labelText, tooltip.TextSize, tooltip.Font, Vector2.new(320, 28))
		local w = math.max(40, math.ceil(bounds.X) + 18)
		local viewSize = ctx.view.AbsoluteSize / factor
		local x = (button.AbsolutePosition.X + button.AbsoluteSize.X - ctx.view.AbsolutePosition.X) / factor + 8
		local y = (button.AbsolutePosition.Y + button.AbsoluteSize.Y * 0.5 - ctx.view.AbsolutePosition.Y) / factor - 14
		tooltip.Size = UDim2.fromOffset(w, 28)
		tooltip.Position = Layout.pixels(
			Vector2.new(
				math.clamp(x, 4, math.max(4, viewSize.X - w - 4)),
				math.clamp(y, 4, math.max(4, viewSize.Y - 32))
			),
			ctx.view.AbsoluteSize,
			factor
		)
		tooltip.Visible = true
	end
	local entries: { Entry } = {}
	local current, choose = Flux.signal(nil :: Entry?)
	local overflow: { Actions.MenuItem } = {}
	local more: TextButton? = nil
	if horizontal then
		local button = UI.ghostButton(navScope, navigation, "NavigationOverflow", UDim2.fromOffset(36, 36))
		UI.glyph(navScope, button, "more", 9, 9, nil, 18)
		UI.tooltip(navScope, button, "More pages")
		parent:Give(button.Activated:Connect(function()
			if #overflow > 0 then
				Actions.menuFlyout(navScope, { Anchor = button, Items = overflow })
			end
		end))
		more = button
	end
	local function positionRail()
		local width = navigation.AbsoluteSize.X / ctx.scale()
		local collapsed = width < 140
		local fraction = math.clamp((width - Layout.Rail) / (176 - Layout.Rail), 0, 1)
		local top = if profile then 8 + math.round(56 * fraction) else 8
		local edge = 4 + math.round(4 * fraction)
		rail.Position = UDim2.fromOffset(edge, top)
		rail.Size = UDim2.new(1, -edge * 2, 1, -top - 8)
		footer.Visible = footCount > 0
		local reserve = math.min(
			footCount * (if horizontal then 152 + ITEM_GAP else ITEM_STRIDE),
			math.floor((if horizontal then width else navigation.AbsoluteSize.Y / ctx.scale()) * 0.45)
		)
		if horizontal and more then
			local endPad = if profile then 52 else 4
			local space = math.max(0, width - endPad - reserve - 4)
			local buttons: { Entry } = {}
			for _, v in entries do
				if v.button.Parent == rail then
					table.insert(buttons, v)
				end
			end
			local stride = 152 + ITEM_GAP
			local clipped = #buttons * stride > space + ITEM_GAP
			local usable = math.max(0, space - (if clipped then 40 else 0))
			local capacity = math.max(1, math.floor((usable + ITEM_GAP) / stride))
			local selected = current()
			local active = if selected then table.find(buttons, selected) else nil
			table.clear(overflow)
			for i, v in buttons do
				local shown = i <= capacity
				if active and active > capacity then
					shown = i < capacity or i == active
				end
				v.button.Visible = shown
				v.button.Size = UDim2.fromOffset(math.min(152, usable), ITEM_HEIGHT)
				if not shown then
					table.insert(overflow, {
						Title = v.handle.Content.Name,
						Callback = function()
							v.handle:Select()
							onInvoke()
						end,
					})
				end
			end
			more.Visible = #overflow > 0
			more.Position = UDim2.fromOffset(usable + 6, 6)
			rail.Position = UDim2.fromOffset(4, 4)
			rail.Size = UDim2.new(0, usable, 1, -8)
			footer.Position = UDim2.new(1, -reserve - endPad, 0, 4)
			footer.Size = UDim2.new(0, reserve, 1, -8)
		else
			rail.Size = UDim2.new(1, -edge * 2, 1, -top - 8 - reserve)
			footer.Position = UDim2.new(0, edge, 1, -reserve - 8)
			footer.Size = UDim2.new(1, -edge * 2, 0, reserve)
		end
		lane.Position = rail.Position
		lane.Size = if footCount > 0 then UDim2.new(1, -edge * 2, 1, if horizontal then -8 else -top - 8) else rail.Size
		if not collapsed or width < Layout.Rail then
			hideTooltip(nil)
		end
	end
	positionRail()
	parent:Give(navigation:GetPropertyChangedSignal("AbsoluteSize"):Connect(positionRail))
	rail.Visible = true
	UI.adaptiveScroll(navScope, rail, 2)
	UI.adaptiveScroll(navScope, footer, 2)

	local serial = 0
	-- A single indicator can travel through intervening rows without being clipped.
	local offset, travel = 0, 0
	local function placeIndicator()
		local item = current()
		pill.Visible = item ~= nil
		if item then
			if horizontal then
				pill.Size = UDim2.fromOffset(24, 3)
				pill.Position = UDim2.fromOffset(
					math.round((item.button.AbsolutePosition.X - rail.AbsolutePosition.X) / ctx.scale() + 64),
					ITEM_HEIGHT - 2
				)
				return
			end
			local y = (item.button.AbsolutePosition.Y - rail.AbsolutePosition.Y) / ctx.scale()
			pill.Position = UDim2.fromOffset(0, math.round(y + ITEM_HEIGHT / 2 + offset))
		end
	end
	local moveIndicator = UI.transition(parent, 1, function(t)
		offset = travel * (1 - t)
		local stretch = math.min(math.abs(travel) * 0.55, 28) * 4 * t * (1 - t)
		pill.Size = UDim2.fromOffset(3, 16 + math.round(stretch))
		placeIndicator()
	end, false, ctx.motion)
	Flux.effect(parent, function()
		local p = ctx.palette()
		pill.BackgroundColor3 = p.AccentFillDefault
		UI.paintFlyout(p, tooltip, tooltipStroke)
		tooltip.TextColor3 = p.TextPrimary
	end)
	local function reveal()
		local selected = current()
		if not selected then
			return
		end
		local target = if selected.button.Parent == footer then footer else rail
		local index = 0
		for _, v in entries do
			if v.button.Parent == target then
				index += 1
			end
			if v == selected then
				break
			end
		end
		if horizontal and target == rail then
			positionRail()
			rail.CanvasPosition = Vector2.zero
			return
		end
		if horizontal then
			local x = (index - 1) * (152 + ITEM_GAP) * ctx.scale()
			local limit = x + 152 * ctx.scale() - target.AbsoluteSize.X
			target.CanvasPosition =
				Vector2.new(math.max(0, math.clamp(target.CanvasPosition.X, math.min(x, limit), x)), 0)
			return
		end
		if index == 0 then
			return
		end
		local height = target.AbsoluteSize.Y
		if height <= 0 then
			return
		end
		-- CanvasPosition and AbsoluteSize both use screen pixels under UIScale.
		local top = (index - 1) * ITEM_STRIDE * ctx.scale()
		local bottom = top + ITEM_HEIGHT * ctx.scale()
		local y = target.CanvasPosition.Y
		if top < y or bottom > y + height then
			target.CanvasPosition = Vector2.new(0, if top < y then top else bottom - height)
		end
	end
	local function selectEntry(item: Entry)
		if current() == item or parent:IsDestroyed() or item.owner:IsDestroyed() then
			return
		end
		if current() then
			UI.dismiss(ctx)
		end
		local previous = current()
		travel = if previous
			then (previous.button.AbsolutePosition.Y - item.button.AbsolutePosition.Y) / ctx.scale() + offset
			else 0
		-- A clicked list holds the selection for its arrow keys. Once its page hides, Roblox would
		-- pass that selection to a neighbour and draw a focus ring for a mouse user.
		local guiService = game:GetService("GuiService")
		local selected = guiService.SelectedObject
		if selected then
			local last = game:GetService("UserInputService"):GetLastInputType().Name
			local pointer = last:find("^Mouse") ~= nil or last == "Touch"
			if selected == ctx.pointerFocus or (pointer and selected:IsDescendantOf(ctx.view)) then
				guiService.SelectedObject = nil
				ctx.pointerFocus = nil
			end
		end
		choose(item)
		moveIndicator(1, if travel ~= 0 then motion.Slide else 0, 0)
		reveal()
	end
	parent:Give(footer:GetPropertyChangedSignal("AbsoluteSize"):Connect(reveal))
	parent:Give(rail:GetPropertyChangedSignal("AbsoluteSize"):Connect(reveal))
	parent:Give(rail:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(reveal))
	parent:Give(function()
		choose(nil)
		table.clear(entries)
	end)

	local function build(owner: Maid.Maid, options: Options): Entry
		serial += 1
		local scope: UI.Scope = { owner = owner, ctx = ctx, host = content }
		local page = list(owner, content, options.Title, 24, Theme.Space.Page)
		UI.adaptiveScroll(scope, page, 3)
		-- A gamepad can select the page itself to scroll text that has no controls.
		UI.focusRing(scope, page, Theme.Radius.Control)
		local sectionHost: GuiObject = page
		local secondHost: (() -> GuiObject)? = nil
		local setWide: ((boolean) -> ())? = nil
		local sectionCount = 0
		if options.Columns == 2 then
			local columns = UI.frame(scope, page, "Columns", UDim2.new(1, 0, 0, 0))
			columns.AutomaticSize = Enum.AutomaticSize.Y
			UI.list(scope, columns, 16).FillDirection = Enum.FillDirection.Horizontal
			local function stack(order: number)
				local frame = UI.frame(scope, columns, "Column" .. order, UDim2.new(0.5, -8, 0, 0))
				frame.LayoutOrder = order
				frame.AutomaticSize = Enum.AutomaticSize.Y
				UI.list(scope, frame, Theme.Space.Page)
				return frame
			end
			local left, right = stack(1), stack(2)
			local wide, writeWide = Flux.signal(false)
			sectionHost = left
			secondHost = function()
				return if wide() then right else left
			end
			setWide = writeWide
			Flux.effect(owner, function()
				right.Visible = wide()
				left.Size = if wide() then UDim2.new(0.5, -8, 0, 0) else UDim2.new(1, 0, 0, 0)
			end)
		end
		local pagePad = create(owner, "UIPadding", page, function(p: UIPadding)
			p.PaddingLeft = UDim.new(0, 2)
			p.PaddingTop = UDim.new(0, 2)
			p.PaddingRight = UDim.new(0, 17)
			p.PaddingBottom = UDim.new(0, 20)
		end)
		local pageInfo: UI.Page = {
			view = page,
			list = page:FindFirstChildOfClass("UIListLayout") :: UIListLayout,
			inset = function()
				return pagePad.PaddingTop.Offset + pagePad.PaddingBottom.Offset
			end,
			wide = options.FullWidth,
		}
		local heading = UI.label(scope, content, options.Title, false, "PageTitle")
		heading.Visible = false
		heading.FontFace = Theme.Typography.SemiBoldFace
		local padLeft, topY, titleY = 22, 68, 18
		local active, hover, pressed = false, false, false
		local pressedSig, setPressedSig = Flux.signal(false)
		-- Fade against the page surface without rasterizing text into a CanvasGroup.
		local fade = UI.frame(scope, content, "PageFade", UDim2.new(1, -4, 1, -4))
		fade.Position = UDim2.fromOffset(2, 2)
		fade.ZIndex = 3
		fade.Visible = false
		UI.round(scope, fade, Theme.Radius.Surface)
		local rule = UI.frame(scope, content, "HeaderDivider", UDim2.new())
		rule.Visible = false
		local function scrollState()
			local amount = math.clamp(page.CanvasPosition.Y / (12 * ctx.scale()), 0, 1)
			rule.Visible = active and amount > 0
			rule.BackgroundTransparency = 1 - amount
		end
		owner:Give(page:GetPropertyChangedSignal("CanvasPosition"):Connect(scrollState))
		local progress = 1
		local function place(progressValue: number)
			progress = progressValue
			local shift = math.round((1 - progress) * (if topY < 50 then 12 else 28))
			heading.Position = UDim2.fromOffset(padLeft + 2, titleY + math.round(shift * 0.4))
			page.Position = UDim2.fromOffset(padLeft, topY + shift)
			fade.BackgroundTransparency = progress
			fade.Visible = active and progress < 1
		end
		local enter = UI.transition(owner, 1, place, false, ctx.motion)
		local function layoutPage()
			local cw = content.AbsoluteSize.X / ctx.scale()
			local compact = cw > 0 and cw < 420
			local short = content.AbsoluteSize.Y / ctx.scale() < 340
			-- Keep the title and cards on the same center line at the 1000px card cap.
			local gutter = if compact then 14 else 24
			local margin = if options.FullWidth then gutter else math.max(gutter, math.floor((cw - 1000) / 2))
			if setWide then
				setWide(cw - 2 * margin >= 816)
			end
			local top = if short then 6 elseif compact then 12 else 18
			local titleHeight = if short then 28 else 36
			heading.TextSize = if short then Theme.Typography.HeadingSize else Theme.Typography.TitleSize
			titleY = top
			heading.Size = UDim2.new(1, -2 * margin, 0, titleHeight)
			padLeft = margin - 2
			topY = top + titleHeight + (if short then 6 else 14)
			pagePad.PaddingRight = UDim.new(0, margin - 4)
			pagePad.PaddingBottom = UDim.new(0, if compact then 16 else 20)
			rule.Position = UDim2.fromOffset(margin, topY - 2)
			rule.Size = UDim2.new(1, -2 * margin, 0, 1)
			place(progress)
			page.Size = UDim2.new(1, -padLeft - 4, 1, -topY - 6)
		end
		layoutPage()
		owner:Give(content:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutPage))
		if options.Footer then
			footCount += 1
			positionRail()
			owner:Give(function()
				footCount -= 1
				if not parent:IsDestroyed() then
					positionRail()
				end
			end)
		end
		local button = create(owner, "TextButton", if options.Footer then footer else rail, function(b: TextButton)
			b.Name = options.Title
			b.Size = if horizontal then UDim2.fromOffset(152, ITEM_HEIGHT) else UDim2.new(1, 0, 0, ITEM_HEIGHT)
			b.LayoutOrder = serial
			b.AutoButtonColor = false
			b.BorderSizePixel = 0
			b.BackgroundTransparency = 1
			b.Text = ""
			b.ClipsDescendants = true
		end)
		UI.corner(owner, button, Theme.Radius.Control)
		UI.focusRing(scope, button, Theme.Radius.Control)
		local function text(value: string, icon: boolean)
			return create(owner, "TextLabel", button, function(l: TextLabel)
				l.Name = if icon then "Initial" else "Label"
				l.BackgroundTransparency = 1
				l.Position = UDim2.fromOffset(if icon then 0 else 40, 0)
				l.Size = if icon then UDim2.fromOffset(40, ITEM_HEIGHT) else UDim2.new(1, -48, 1, 0)
				l.Font = if icon then Theme.Typography.Heading else Theme.Typography.Body
				l.FontFace = if icon then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
				l.TextSize = Theme.Typography.BodySize
				l.TextXAlignment = if icon then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
				l.TextTruncate = Enum.TextTruncate.AtEnd
				l.Text = value
			end)
		end
		local title = text(options.Title, false)
		local badgeValue: BadgeValue = options.Badge
		local badgeKind: BadgeKind = options.BadgeKind or "Accent"
		local badge, drawBadge = Identity.badge(scope, button)
		local function paintBadge()
			local collapsed = navigation.AbsoluteSize.X / ctx.scale() <= Layout.Rail + 48
			local width = drawBadge(badgeValue, badgeKind, collapsed)
			if badgeValue == nil then
				title.Size = UDim2.new(1, -48, 1, 0)
			elseif badgeValue == "dot" then
				badge.AnchorPoint = if collapsed then Vector2.new(0.5, 0.5) else Vector2.new(1, 0.5)
				badge.Position = if collapsed then UDim2.fromOffset(29, 10) else UDim2.new(1, -12, 0.5, 0)
				title.Size = UDim2.new(1, -68, 1, 0)
			else
				badge.AnchorPoint = if collapsed then Vector2.new(1, 0) else Vector2.new(1, 0.5)
				badge.Position = if collapsed then UDim2.new(1, -2, 0, 4) else UDim2.new(1, -8, 0.5, 0)
				title.Size = UDim2.new(1, -(56 + width), 1, 0)
			end
		end
		local function resize()
			local width = navigation.AbsoluteSize.X / ctx.scale()
			title.Visible = width > Layout.Rail + 48
			title.TextTransparency = 1 - math.clamp((width - 96) / 64, 0, 1)
			paintBadge()
		end
		resize()
		owner:Give(navigation:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize))
		local normalGlyph: Frame? = nil
		local filledGlyph: Frame? = nil
		local image: ImageLabel? = nil
		local initialLabel: TextLabel? = nil
		local icon = options.Icon
		if icon and icon ~= "" and (icon:sub(1, 6) == "vitra:" or UI.isGlyphName(icon)) then
			local function ink(p: Palette)
				return if pressedSig() then p.TextSecondary else p.TextPrimary
			end
			normalGlyph = UI.glyph(scope, button, icon, 10, 9, ink, 20)
			local filled = UI.filledGlyph(icon)
			if filled then
				filledGlyph = UI.glyph(scope, button, filled, 10, 9, ink, 20)
			end
		elseif icon and icon ~= "" then
			image = create(owner, "ImageLabel", button, function(i: ImageLabel)
				i.Name = "Icon"
				i.BackgroundTransparency = 1
				i.Position = UDim2.fromOffset(11, 10)
				i.Size = UDim2.fromOffset(18, 18)
				i.ScaleType = Enum.ScaleType.Fit
				i.Image = icon
			end)
		else
			local first = utf8.codepoint(options.Title, 1)
			initialLabel = text(string.upper(utf8.char(first)), true)
		end
		local lastPalette: Palette? = nil
		local tint, cancelTint = UI.tween(scope, button)
		local function update(p: Palette, snap: boolean?)
			fade.BackgroundColor3 = p.LayerFillDefault
			rule.BackgroundColor3 = p.CardStroke
			local color = if pressed then p.TextSecondary else p.TextPrimary
			title.TextColor3 = color
			title.FontFace = if active then Theme.Typography.MediumFace else Theme.Typography.BodyFace
			if image then
				image.ImageColor3 = color
			end
			if initialLabel then
				initialLabel.TextColor3 = color
			end
			if normalGlyph and filledGlyph then
				normalGlyph.Visible = not active
				filledGlyph.Visible = active
			end
			paintBadge()
			local goalColor = if pressed then p.SubtleFillPressed else p.SubtleFillHover
			local goalTrans = if active
					or hover
					or pressed
				then (if pressed
					then p.SubtleFillPressedTransparency
					elseif active and hover then p.SubtleFillHoverTransparency - 0.035
					else p.SubtleFillHoverTransparency)
				else 1
			if snap then
				cancelTint()
				button.BackgroundColor3 = goalColor
				button.BackgroundTransparency = goalTrans
			else
				tint({
					BackgroundColor3 = goalColor,
					BackgroundTransparency = goalTrans,
				}, if pressed then motion.Press else motion.Hover)
			end
		end
		local function activate(value: boolean)
			active = value
			page.Visible = value
			heading.Visible = value
			scrollState()
			enter(1, if value then motion.Slide else 0, 0)
			update(ctx.palette())
		end
		local item: Entry
		local handle: Tab = {
			Content = page,
			AddSection = function(_self: Tab, config: Section.Options?)
				sectionCount += 1
				local column = if sectionCount % 2 == 0 then secondHost else nil
				return Section.new({ owner = owner, host = sectionHost, ctx = ctx, page = pageInfo }, config, column)
			end,
			SetBadge = function(_self: Tab, value: BadgeValue, kind: BadgeKind?)
				if owner:IsDestroyed() then
					return
				end
				badgeValue = value
				if kind then
					badgeKind = kind
				end
				paintBadge()
			end,
			GetBadge = function(_self: Tab)
				return badgeValue, badgeKind
			end,
			Select = function(_self: Tab)
				selectEntry(item)
			end,
			IsSelected = function(_self: Tab)
				return current() == item
			end,
			Destroy = function(_self: Tab)
				local index = table.find(entries, item)
				if not index then
					return
				end
				table.remove(entries, index)
				local wasSelected = current() == item
				if wasSelected then
					choose(nil)
					moveIndicator(1, 0)
				end
				hideTooltip(item)
				owner:Destroy()
				if horizontal then
					positionRail()
				end
				if wasSelected and #entries > 0 then
					selectEntry(entries[math.min(index, #entries)])
				end
			end,
		}
		item = { handle = handle, owner = owner, button = button }
		owner:Give(button:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
			if active then
				placeIndicator()
			end
		end))
		Flux.effect(owner, function()
			local nextActive = current() == item
			if nextActive ~= active then
				activate(nextActive)
			end
		end)
		owner:Give(button.Activated:Connect(function()
			hideTooltip(item)
			handle:Select()
			onInvoke()
		end))
		owner:Give(button.MouseEnter:Connect(function()
			hover = true
			update(ctx.palette())
			showTooltip(item, button, options.Title)
		end))
		owner:Give(button.MouseLeave:Connect(function()
			hover, pressed = false, false
			setPressedSig(false)
			update(ctx.palette())
			hideTooltip(item)
		end))
		owner:Give(button.MouseButton1Down:Connect(function()
			pressed = true
			setPressedSig(true)
			update(ctx.palette())
		end))
		owner:Give(button.MouseButton1Up:Connect(function()
			pressed = false
			setPressedSig(false)
			update(ctx.palette())
		end))
		UI.paint(scope, function(p)
			local snap = lastPalette ~= nil and lastPalette ~= p
			lastPalette = p
			update(p, snap or (not hover and not pressed and not active))
		end)
		return item
	end

	local function add(options: Options): Tab
		assert(not parent:IsDestroyed(), "Cannot add a tab to a destroyed window")
		assert(string.find(options.Title, "%S"), "Tab requires a nonempty Title")
		local owner = parent:Fork()
		local ok, item = pcall(build, owner, options)
		if not ok then
			owner:Destroy()
			error(item, 2)
		end
		table.insert(entries, item)
		if horizontal then
			positionRail()
		end
		if not current() then
			selectEntry(item)
		end
		return item.handle
	end
	local function selectTab(target: number | string | Tab): boolean
		if parent:IsDestroyed() then
			return false
		end
		if type(target) == "number" then
			local entry = entries[target]
			if not entry then
				return false
			end
			selectEntry(entry)
			return true
		elseif type(target) == "string" then
			for _, entry in entries do
				if entry.handle.Content.Name == target then
					selectEntry(entry)
					return true
				end
			end
			return false
		end
		for _, entry in entries do
			if entry.handle == target then
				selectEntry(entry)
				return true
			end
		end
		return false
	end
	local function getSelectedTab(): Tab?
		local entry = current()
		return if entry then entry.handle else nil
	end
	local function getSelectedButton(): TextButton?
		local selected = current()
		return if selected then selected.button else nil
	end
	return add, selectTab, getSelectedTab, getSelectedButton
end
return table.freeze({ attach = attach })
