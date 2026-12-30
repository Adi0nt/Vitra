--!strict
local Actions = require(script.Parent.Actions)
local Identity = require(script.Parent.Identity)
local Core = script.Parent.Parent.Core
local Section = require(script.Parent.Section)
local UI = require(Core.UI)
local Purgare = require(Core.Purgare)
local Motion = require(Core.Motion)
local Reactive = require(Core.Reactive)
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
export type GroupOptions = {
	Title: string,
	Icon: string?,
	Expanded: boolean?,
	-- The group is also a page. Its content is on Group.Page.
	Page: boolean?,
	Columns: number?,
	FullWidth: boolean?,
}
export type Group = {
	Page: Tab?,
	AddTab: (self: Group, options: Options) -> Tab,
	AddGroup: (self: Group, options: GroupOptions) -> Group,
	SetExpanded: (self: Group, value: boolean) -> (),
	IsExpanded: (self: Group) -> boolean,
	Destroy: (self: Group) -> (),
}
export type Header = {
	SetTitle: (self: Header, title: string) -> (),
	Destroy: (self: Header) -> (),
}
export type Separator = { Destroy: (self: Separator) -> () }
export type Page = { Title: string, Group: string?, Tab: Tab }

type Item = {
	button: TextButton,
	setActive: (boolean) -> (),
	setIndent: (number) -> (),
	setBadge: (BadgeValue, BadgeKind) -> (),
}
-- One row of the pane. Order is the order of this tree, depth first.
type Node = { button: GuiObject, entry: any?, group: any? }
type GroupEntry = {
	owner: Purgare.Purgare,
	item: Item,
	title: string,
	icon: string?,
	parent: GroupEntry?,
	children: { Node },
	page: any?,
	handle: any,
	pageToggle: GuiObject?,
	expanded: boolean,
	amount: number,
	chevron: Frame,
	closed: Frame,
	opened: Frame,
	move: (number, number, number?) -> (),
}
type Entry = {
	button: TextButton,
	handle: Tab,
	owner: Purgare.Purgare,
	title: string,
	icon: string?,
	-- The group this sits inside, and the group it is the page of.
	group: GroupEntry?,
	own: GroupEntry?,
}
-- A first-level item. Top navigation lays these out and moves the rest to overflow.
type Top = { button: TextButton, title: string, entry: Entry?, group: GroupEntry? }

local create = Reactive.create
local motion = Theme.Motion
local ITEM_HEIGHT = 36
local ITEM_GAP = 4
local ITEM_STRIDE = ITEM_HEIGHT + ITEM_GAP
local HEADER_HEIGHT = 40
local SEPARATOR_HEIGHT = 8
local INDENT = 28
-- The easing of NavigationView's selection indicator, which stretches to the new item for 200ms and
-- then lets go of the old one over 400ms.
local STRETCH = Motion.bezier(0.9, 0.1, 1, 0.2)
local RELEASE = Motion.bezier(0.1, 0.9, 0.2, 1)
-- Below this logical pane width, labels, headers and nested items are hidden.
local OPEN_WIDTH = 140
local function depthOf(group: GroupEntry?): number
	local depth = 0
	while group do
		depth += 1
		group = group.parent
	end
	return depth
end
-- A nested item without an icon lines its label up with its group's.
local function indentFor(group: GroupEntry?, icon: string?): number
	return (depthOf(group) - (if icon and icon ~= "" then 0 else 1)) * INDENT
end

local function list(owner: Purgare.Purgare, parent: Frame, name: string, inset: number, gap: number): ScrollingFrame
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
	parent: Purgare.Purgare,
	navigation: Frame,
	content: Frame,
	ctx: UI.Context,
	profile: boolean,
	onInvoke: () -> (),
	horizontal: boolean?,
	onSelect: ((Tab?) -> ())?
)
	local rail = list(parent, navigation, "TabList", 4, ITEM_GAP)
	local footer = list(parent, navigation, "FooterItems", 4, ITEM_GAP)
	rail.Selectable = false
	footer.Selectable = false
	local railPad = create(parent, "UIPadding", rail, function() end)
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
		if navigation.AbsoluteSize.X / factor >= OPEN_WIDTH then
			hideTooltip(ownerEntry)
			return
		end
		tooltipOwner = ownerEntry
		tooltip.Text = labelText
		local bounds = UI.measure(labelText, tooltip.TextSize, tooltip.FontFace, Vector2.new(320, 28))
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
	local groups: { GroupEntry } = {}
	local tops: { Top } = {}
	-- Everything stacked in the rail, used to find how far down an item sits.
	local rows: { GuiObject } = {}
	local roots: { Node } = {}
	local function renumber()
		local order = 0
		local function walk(nodes: { Node })
			for _, node in nodes do
				order += 1
				node.button.LayoutOrder = order
				local group: GroupEntry? = node.group
				if group then
					walk(group.children)
				end
			end
		end
		walk(roots)
	end
	local function addNode(owner: Purgare.Purgare, group: GroupEntry?, node: Node)
		local siblings = if group then group.children else roots
		table.insert(siblings, node)
		owner:Add(function()
			local index = table.find(siblings, node)
			if index then
				table.remove(siblings, index)
			end
		end)
		renumber()
	end
	local current, choose = Reactive.signal(nil :: Entry?)
	-- Pages visited before this one, newest last.
	local history: { Entry } = {}
	local canGoBack, setCanGoBack = Reactive.signal(false)
	local returning = false
	local function syncHistory()
		while #history > 0 and history[#history] == current() do
			table.remove(history)
		end
		setCanGoBack(#history > 0)
	end
	local function paneOpen(): boolean
		return navigation.AbsoluteSize.X / ctx.scale() >= OPEN_WIDTH
	end
	-- A page hidden in a closed group is represented by the nearest group still showing.
	local function anchor(entry: Entry): TextButton
		local button, group = entry.button, entry.group
		while group and (horizontal or button.Visible == false) do
			button, group = group.item.button, group.parent
		end
		return button
	end
	local function childItems(group: GroupEntry): { Actions.MenuItem }
		local items: { Actions.MenuItem } = {}
		local function pageItem(entry: Entry)
			table.insert(items, {
				Title = entry.title,
				Icon = entry.icon,
				Callback = function()
					entry.handle:Select()
					onInvoke()
				end,
			})
		end
		if group.page then
			pageItem(group.page)
			if #group.children > 0 then
				table.insert(items, { Separator = true })
			end
		end
		for _, node in group.children do
			local sub: GroupEntry? = node.group
			if node.entry then
				pageItem(node.entry)
			elseif sub then
				local nested = childItems(sub)
				if #nested > 0 then
					table.insert(items, { Title = sub.title, Icon = sub.icon, Items = nested })
				end
			end
		end
		return items
	end
	local overflow: { Actions.MenuItem } = {}
	-- Top navigation items are as wide as their icon, label and badge.
	local natural: { [GuiObject]: number } = {}
	local more: TextButton? = nil
	if horizontal then
		local button = UI.ghostButton(navScope, navigation, "NavigationOverflow", UDim2.fromOffset(36, 36))
		UI.glyph(navScope, button, "more", 10, 10, nil, 16)
		UI.tooltip(navScope, button, "More pages")
		parent:Connect(button.Activated, function()
			if #overflow > 0 then
				Actions.menuFlyout(navScope, { Anchor = button, Items = overflow })
			end
		end)
		more = button
	end
	local function positionRail()
		local width = navigation.AbsoluteSize.X / ctx.scale()
		local collapsed = width < OPEN_WIDTH
		local fraction = math.clamp((width - Layout.Rail) / (176 - Layout.Rail), 0, 1)
		local top = if profile then 8 + math.round(56 * fraction) else 8
		local edge = 4 + math.round(4 * fraction)
		rail.Position = UDim2.fromOffset(edge, top)
		footer.Visible = footCount > 0
		local wanted = footCount * ITEM_STRIDE
		if horizontal then
			wanted = 0
			for _, v in entries do
				if v.button.Parent == footer then
					wanted += natural[v.button] + ITEM_GAP
				end
			end
		end
		local reserve =
			math.min(wanted, math.floor((if horizontal then width else navigation.AbsoluteSize.Y / ctx.scale()) * 0.45))
		if horizontal and more then
			local endPad = if profile then 52 else 4
			local space = math.max(0, width - endPad - reserve - 4)
			local buttons: { Top } = {}
			for _, v in tops do
				if v.button.Parent == rail then
					table.insert(buttons, v)
				end
			end
			local total = -ITEM_GAP
			for _, v in buttons do
				total += natural[v.button] + ITEM_GAP
			end
			local usable = math.max(1, space - (if total > space then 40 else 0))
			local selected = current()
			local active: number? = nil
			if selected then
				local shownBy = anchor(selected)
				for i, v in buttons do
					if v.button == shownBy then
						active = i
					end
				end
			end
			-- Show what fits in order, but always keep the current page on the bar.
			local fits: { [number]: boolean } = {}
			local filled = 0
			local function fill(kept: number?)
				table.clear(fits)
				filled = 0
				if kept then
					fits[kept] = true
					filled = natural[buttons[kept].button] + ITEM_GAP
				end
				for i, v in buttons do
					if i ~= kept then
						local wide = natural[v.button]
						if filled + wide > usable then
							break
						end
						fits[i] = true
						filled += wide + ITEM_GAP
					end
				end
			end
			fill(nil)
			if #buttons > 0 and (next(fits) == nil or (active and not fits[active])) then
				fill(active or 1)
			end
			table.clear(overflow)
			for i, v in buttons do
				local shown = fits[i] == true
				v.button.Visible = shown
				v.button.Size = UDim2.fromOffset(math.min(natural[v.button], usable), ITEM_HEIGHT)
				if not shown then
					local entry, group = v.entry, v.group
					if group and group.page and #group.children == 0 then
						entry, group = group.page, nil
					end
					local target: Entry? = entry
					table.insert(overflow, {
						Title = v.title,
						Items = if group then childItems(group) else nil,
						Callback = if target
							then function()
								target.handle:Select()
								onInvoke()
							end
							else nil,
					})
				end
			end
			more.Visible = #overflow > 0
			more.Position = UDim2.fromOffset(4 + math.min(filled, usable), 6)
			rail.Position = UDim2.fromOffset(4, 6)
			rail.Size = UDim2.new(0, usable, 1, -12)
			footer.Position = UDim2.new(1, -reserve - endPad, 0, 6)
			footer.Size = UDim2.new(0, reserve, 1, -12)
		else
			-- Without a footer the list scrolls to the bottom edge, with the margin inside it.
			local below = if footCount > 0 then 8 + reserve else 0
			railPad.PaddingBottom = UDim.new(0, if footCount > 0 then 0 else 8)
			rail.Size = UDim2.new(1, -edge * 2, 1, -top - below)
			footer.Position = UDim2.new(0, edge, 1, -reserve - 8)
			footer.Size = UDim2.new(1, -edge * 2, 0, reserve)
		end
		lane.Position = rail.Position
		lane.Size = if footCount > 0
			then UDim2.new(1, -edge * 2, 1, if horizontal then -12 else -top - 8)
			else rail.Size
		if not collapsed or width < Layout.Rail then
			hideTooltip(nil)
		end
	end
	positionRail()
	parent:Connect(navigation:GetPropertyChangedSignal("AbsoluteSize"), positionRail)
	rail.Visible = true
	UI.adaptiveScroll(navScope, rail, 2)
	UI.adaptiveScroll(navScope, footer, 2)

	-- A single indicator can travel through intervening rows without being clipped.
	local offset, stretch, travel = 0, 0, 0
	local function placeIndicator()
		local item = current()
		pill.Visible = item ~= nil
		if item then
			local button = anchor(item)
			if horizontal then
				pill.Size = UDim2.fromOffset(16 + stretch, 3)
				pill.Position = UDim2.fromOffset(
					math.round(
						(button.AbsolutePosition.X - rail.AbsolutePosition.X) / ctx.scale()
							+ (button.Size.X.Offset - 16 - stretch) / 2
							+ offset
					),
					ITEM_HEIGHT - 2
				)
				return
			end
			local y = (button.AbsolutePosition.Y - rail.AbsolutePosition.Y) / ctx.scale()
			pill.Size = UDim2.fromOffset(3, 16 + stretch)
			pill.Position = UDim2.fromOffset(0, math.round(y + ITEM_HEIGHT / 2 + offset))
		end
	end
	local moveIndicator = UI.transition(parent, 1, function(t)
		local front = travel * (1 - STRETCH(math.min(1, t * 3)))
		local back = travel * (1 - RELEASE(math.max(0, t * 3 - 1) / 2))
		offset = (front + back) / 2
		stretch = math.round(math.abs(back - front))
		placeIndicator()
	end, false, ctx.motion, true)
	Reactive.effect(parent, function()
		local p = ctx.palette()
		pill.BackgroundColor3 = p.AccentFillDefault
		UI.paintFlyout(p, tooltip, tooltipStroke)
		tooltip.TextColor3 = p.TextPrimary
	end)
	local function refreshGroups()
		local open = not horizontal and paneOpen()
		local selected = current()
		for _, group in groups do
			-- A row is only as open as every group around it.
			local amount, around = 1, group :: GroupEntry?
			while around do
				amount *= around.amount
				around = around.parent
			end
			for _, child in group.children do
				child.button.Visible = open and amount > 0
				child.button.Size = UDim2.new(1, 0, 0, math.round(ITEM_HEIGHT * amount))
			end
		end
		local shownBy = if selected then anchor(selected) else nil
		for _, group in groups do
			group.chevron.Visible = (horizontal == true or open) and (group.page == nil or #group.children > 0)
			if group.pageToggle then
				group.pageToggle.Visible = group.chevron.Visible
			end
			group.opened.Visible = horizontal == true or group.expanded
			group.closed.Visible = not group.opened.Visible
			group.item.setActive(shownBy == group.item.button)
		end
		placeIndicator()
	end
	local function reveal()
		local selected = current()
		if not selected then
			return
		end
		local button = anchor(selected)
		local target = if button.Parent == footer then footer else rail
		if horizontal and target == rail then
			positionRail()
			rail.CanvasPosition = Vector2.zero
			return
		end
		-- Offsets are summed here because AbsolutePosition lags behind a layout change.
		local before = 0
		if target == footer then
			for _, v in entries do
				if v == selected then
					break
				end
				if v.button.Parent == footer then
					before += if horizontal then natural[v.button] + ITEM_GAP else ITEM_STRIDE
				end
			end
		else
			for _, row in rows do
				if row.Visible ~= false and row.LayoutOrder < button.LayoutOrder then
					before += row.Size.Y.Offset + ITEM_GAP
				end
			end
		end
		if horizontal then
			local x = before * ctx.scale()
			local limit = x + natural[button] * ctx.scale() - target.AbsoluteSize.X
			target.CanvasPosition =
				Vector2.new(math.max(0, math.clamp(target.CanvasPosition.X, math.min(x, limit), x)), 0)
			return
		end
		local height = target.AbsoluteSize.Y
		if height <= 0 then
			return
		end
		-- CanvasPosition and AbsoluteSize both use screen pixels under UIScale.
		local top = before * ctx.scale()
		local bottom = top + ITEM_HEIGHT * ctx.scale()
		if target == rail then
			-- Keep the margin the list has at its end, so the item does not touch the edge.
			bottom += railPad.PaddingBottom.Offset * ctx.scale()
		end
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
		-- Selecting a page from code or search opens its groups. The first page keeps their setting.
		if previous then
			local group = item.group
			while group do
				if not group.expanded then
					group.expanded = true
					group.move(1, 0)
				end
				group = group.parent
			end
		end
		travel = 0
		if previous then
			local from, to = anchor(previous), anchor(item)
			-- An item in the overflow menu has no place on the bar to leave from or go to.
			if from.Visible ~= false and to.Visible ~= false then
				local gap = from.AbsolutePosition - to.AbsolutePosition
				travel = (if horizontal then gap.X + (from.AbsoluteSize.X - to.AbsoluteSize.X) / 2 else gap.Y)
						/ ctx.scale()
					+ offset
			end
		end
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
		if previous and not returning then
			table.insert(history, previous)
			if #history > 50 then
				table.remove(history, 1)
			end
		end
		choose(item)
		syncHistory()
		refreshGroups()
		moveIndicator(1, if travel ~= 0 then motion.Indicator else 0, 0)
		reveal()
		if onSelect then
			onSelect(item.handle)
		end
	end
	parent:Connect(footer:GetPropertyChangedSignal("AbsoluteSize"), reveal)
	parent:Connect(rail:GetPropertyChangedSignal("AbsoluteSize"), reveal)
	parent:Connect(rail:GetPropertyChangedSignal("AbsoluteCanvasSize"), reveal)
	parent:Add(function()
		choose(nil)
		table.clear(entries)
		table.clear(groups)
		table.clear(tops)
		table.clear(rows)
		table.clear(roots)
		table.clear(history)
	end)

	local function track(owner: Purgare.Purgare, row: GuiObject)
		table.insert(rows, row)
		owner:Add(function()
			local index = table.find(rows, row)
			if index then
				table.remove(rows, index)
			end
		end)
	end
	local function addTop(owner: Purgare.Purgare, top: Top)
		table.insert(tops, top)
		owner:Add(function()
			local index = table.find(tops, top)
			if index then
				table.remove(tops, index)
			end
		end)
	end

	-- One navigation item: a page or the header of a group.
	local function navItem(
		owner: Purgare.Purgare,
		list_: ScrollingFrame,
		label: string,
		icon: string?,
		nested: boolean,
		trailing: number
	): Item
		local scope: UI.Scope = { owner = owner, ctx = ctx, host = content }
		local active, hover, pressed = false, false, false
		local indent = 0
		local hasIcon = icon ~= nil and icon ~= ""
		local inset = if horizontal and not hasIcon then 12 else 40
		local pressedSig, setPressedSig = Reactive.signal(false)
		local button = create(owner, "TextButton", list_, function(b: TextButton)
			b.Name = label
			b.Size = UDim2.new(1, 0, 0, ITEM_HEIGHT)
			b.AutoButtonColor = false
			b.BorderSizePixel = 0
			b.BackgroundTransparency = 1
			b.Text = ""
			b.ClipsDescendants = true
		end)
		UI.corner(owner, button, Theme.Radius.Control)
		UI.focusRing(scope, button, Theme.Radius.Control)
		local function text(value: string, initial: boolean)
			return create(owner, "TextLabel", button, function(l: TextLabel)
				l.Name = if initial then "Initial" else "Label"
				l.BackgroundTransparency = 1
				l.Position = UDim2.fromOffset(if initial then 0 else inset, 0)
				l.Size = if initial then UDim2.fromOffset(40, ITEM_HEIGHT) else UDim2.new(1, -inset - 8, 1, 0)
				l.Font = if initial then Theme.Typography.Heading else Theme.Typography.Body
				l.FontFace = if initial then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
				l.TextSize = Theme.Typography.BodySize
				l.TextXAlignment = if initial then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
				l.TextTruncate = Enum.TextTruncate.AtEnd
				l.Text = value
			end)
		end
		local title = text(label, false)
		local badgeValue: BadgeValue = nil
		local badgeKind: BadgeKind = "Accent"
		local badge, drawBadge = Identity.badge(scope, button)
		local function paintBadge()
			local collapsed = navigation.AbsoluteSize.X / ctx.scale() <= Layout.Rail + 48
			local width = drawBadge(badgeValue, badgeKind, collapsed)
			local used = indent + trailing + inset - 40
			if horizontal then
				natural[button] = inset
					+ UI.textWidth(label)
					+ 14
					+ trailing
					+ (if badgeValue == nil then 0 elseif badgeValue == "dot" then 16 else width + 8)
			end
			if badgeValue == nil then
				title.Size = UDim2.new(1, -(48 + used), 1, 0)
			elseif badgeValue == "dot" then
				badge.AnchorPoint = if collapsed then Vector2.new(0.5, 0.5) else Vector2.new(1, 0.5)
				-- Stay clear of a group's chevron.
				badge.Position = if collapsed then UDim2.fromOffset(29, 10) else UDim2.new(1, -12 - trailing, 0.5, 0)
				title.Size = UDim2.new(1, -(68 + used), 1, 0)
			else
				badge.AnchorPoint = if collapsed then Vector2.new(1, 0) else Vector2.new(1, 0.5)
				badge.Position = if collapsed then UDim2.new(1, -2, 0, 4) else UDim2.new(1, -8 - trailing, 0.5, 0)
				title.Size = UDim2.new(1, -(56 + width + used), 1, 0)
			end
		end
		local normalGlyph: Frame? = nil
		local filledGlyph: Frame? = nil
		local image: ImageLabel? = nil
		local initialLabel: TextLabel? = nil
		if icon and icon ~= "" and (icon:sub(1, 6) == "vitra:" or UI.isGlyphName(icon)) then
			local function ink(p: Palette)
				return if pressedSig() then p.TextSecondary else p.TextPrimary
			end
			normalGlyph = UI.glyph(scope, button, icon, 12, 10, ink, 16)
			local filled = UI.filledGlyph(icon)
			if filled then
				filledGlyph = UI.glyph(scope, button, filled, 12, 10, ink, 16)
			end
		elseif icon and icon ~= "" then
			image = create(owner, "ImageLabel", button, function(i: ImageLabel)
				i.Name = "Icon"
				i.BackgroundTransparency = 1
				i.Position = UDim2.fromOffset(12, 10)
				i.Size = UDim2.fromOffset(16, 16)
				i.ScaleType = Enum.ScaleType.Fit
				i.Image = icon
			end)
		elseif not nested and not horizontal then
			-- A nested item without an icon lines its label up with its group's.
			local first = utf8.codepoint(label, 1)
			initialLabel = text(string.upper(utf8.char(first)), true)
		end
		local function resize()
			local width = navigation.AbsoluteSize.X / ctx.scale()
			title.Visible = width > Layout.Rail + 48
			title.TextTransparency = 1 - math.clamp((width - 96) / 64, 0, 1)
			paintBadge()
		end
		resize()
		owner:Connect(navigation:GetPropertyChangedSignal("AbsoluteSize"), resize)
		local lastPalette: Palette? = nil
		local tint, cancelTint = UI.tween(scope, button)
		local function update(p: Palette, snap: boolean?)
			local color = if pressed then p.TextSecondary else p.TextPrimary
			title.TextColor3 = color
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
			-- The selected item rests on the hover fill and lightens under the pointer.
			local tertiary = if active then hover and not pressed else pressed
			local goalColor = if tertiary then p.SubtleFillPressed else p.SubtleFillHover
			local goalTrans = if active
					or hover
					or pressed
				then (if tertiary then p.SubtleFillPressedTransparency else p.SubtleFillHoverTransparency)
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
		local entry: Item = {
			button = button,
			setActive = function(value: boolean)
				active = value
				update(ctx.palette())
			end,
			setIndent = function(value: number)
				indent = value
				title.Position = UDim2.fromOffset(40 + value, 0)
				local glyph: GuiObject? = normalGlyph or image
				if glyph then
					glyph.Position = UDim2.fromOffset(12 + value, 10)
				end
				if filledGlyph then
					filledGlyph.Position = UDim2.fromOffset(12 + value, 10)
				end
				if initialLabel then
					initialLabel.Position = UDim2.fromOffset(value, 0)
				end
				paintBadge()
			end,
			setBadge = function(value: BadgeValue, kind: BadgeKind)
				badgeValue, badgeKind = value, kind
				paintBadge()
				if horizontal then
					positionRail()
				end
			end,
		}
		if horizontal then
			owner:Add(function()
				natural[button] = nil
			end)
		end
		owner:Connect(button.Activated, function()
			hideTooltip(entry :: any)
		end)
		owner:Connect(button.MouseEnter, function()
			hover = true
			update(ctx.palette())
			showTooltip(entry :: any, button, label)
		end)
		owner:Connect(button.MouseLeave, function()
			hover, pressed = false, false
			setPressedSig(false)
			update(ctx.palette())
			hideTooltip(entry :: any)
		end)
		owner:Connect(button.MouseButton1Down, function()
			pressed = true
			setPressedSig(true)
			update(ctx.palette())
		end)
		owner:Connect(button.MouseButton1Up, function()
			pressed = false
			setPressedSig(false)
			update(ctx.palette())
		end)
		UI.paint(scope, function(p)
			local snap = lastPalette ~= nil and lastPalette ~= p
			lastPalette = p
			update(p, snap or (not hover and not pressed and not active))
		end)
		return entry
	end

	-- group is the one the page sits inside; own is the group it is the page of.
	local function build(owner: Purgare.Purgare, options: Options, group: GroupEntry?, own: GroupEntry?): Entry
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
			local wide, writeWide = Reactive.signal(false)
			sectionHost = left
			secondHost = function()
				return if wide() then right else left
			end
			setWide = writeWide
			Reactive.effect(owner, function()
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
		local active = false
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
		owner:Connect(page:GetPropertyChangedSignal("CanvasPosition"), scrollState)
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
			local gutter = if compact then 14 elseif cw < 640 then Theme.Space.Page else 36
			local margin = if options.FullWidth then gutter else math.max(gutter, math.floor((cw - 1000) / 2))
			if setWide then
				setWide(cw - 2 * margin >= 792)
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
			rule.Position = UDim2.fromOffset(0, topY - 1)
			rule.Size = UDim2.new(1, 0, 0, 1)
			place(progress)
			page.Size = UDim2.new(1, -padLeft - 4, 1, -topY)
		end
		layoutPage()
		owner:Connect(content:GetPropertyChangedSignal("AbsoluteSize"), layoutPage)
		local inFooter = options.Footer == true and group == nil and own == nil
		if inFooter then
			footCount += 1
			positionRail()
			owner:Add(function()
				footCount -= 1
				if not parent:IsDestroyed() then
					positionRail()
				end
			end)
		end
		-- A group's page shares the group's row.
		local nav = if own
			then own.item
			else navItem(owner, if inFooter then footer else rail, options.Title, options.Icon, group ~= nil, 0)
		local button = nav.button
		local badgeValue: BadgeValue = options.Badge
		local badgeKind: BadgeKind = options.BadgeKind or "Accent"
		nav.setBadge(badgeValue, badgeKind)
		if group and not own and not horizontal then
			nav.setIndent(indentFor(group, options.Icon))
		end
		UI.paint(scope, function(p)
			fade.BackgroundColor3 = p.LayerFillDefault
			rule.BackgroundColor3 = p.Divider
		end)
		local function activate(value: boolean)
			active = value
			page.Visible = value
			heading.Visible = value
			scrollState()
			enter(1, if value then motion.Slide else 0, 0)
			nav.setActive(value)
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
				nav.setBadge(badgeValue, badgeKind)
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
				if own then
					own.page = nil
					nav.setActive(false)
					nav.setBadge(nil, "Accent")
				end
				local wasSelected = current() == item
				if wasSelected then
					choose(nil)
					moveIndicator(1, 0)
				end
				hideTooltip(nav :: any)
				for i = #history, 1, -1 do
					if history[i] == item then
						table.remove(history, i)
					end
				end
				syncHistory()
				owner:Destroy()
				refreshGroups()
				if horizontal then
					positionRail()
				end
				if wasSelected and #entries > 0 then
					selectEntry(entries[math.min(index, #entries)])
				elseif wasSelected and onSelect then
					onSelect(nil)
				end
			end,
		}
		item = {
			handle = handle,
			owner = owner,
			button = button,
			title = options.Title,
			icon = options.Icon,
			group = group,
			own = own,
		}
		if own then
			own.page = item
		else
			addNode(owner, group, { button = button, entry = item })
			if not inFooter then
				track(owner, button)
				if not group then
					addTop(owner, { button = button, title = options.Title, entry = item })
				end
			end
		end
		owner:Connect(button:GetPropertyChangedSignal("AbsolutePosition"), function()
			if active then
				placeIndicator()
			end
		end)
		Reactive.effect(owner, function()
			local nextActive = current() == item
			if nextActive ~= active then
				activate(nextActive)
			end
		end)
		if not own then
			owner:Connect(button.Activated, function()
				handle:Select()
				onInvoke()
			end)
		end
		return item
	end

	local function add(options: Options, group: GroupEntry?, own: GroupEntry?): Tab
		assert(not parent:IsDestroyed(), "Cannot add a tab to a destroyed window")
		assert(string.find(options.Title, "%S"), "Tab requires a nonempty Title")
		local owner = (if own then own.owner else parent):Extend()
		local ok, item = pcall(build, owner, options, group, own)
		if not ok then
			owner:Destroy()
			error(item, 2)
		end
		table.insert(entries, item)
		refreshGroups()
		if horizontal then
			positionRail()
		end
		if not current() then
			selectEntry(item)
		end
		return item.handle
	end
	local function buildGroup(owner: Purgare.Purgare, options: GroupOptions, inside: GroupEntry?): GroupEntry
		local scope: UI.Scope = { owner = owner, ctx = ctx, host = navigation }
		local nav = navItem(owner, rail, options.Title, options.Icon, inside ~= nil, 20)
		if inside and not horizontal then
			nav.setIndent(indentFor(inside, options.Icon))
		end
		-- A group with a page opens from its chevron without leaving the current page.
		local pageToggle: TextButton? = nil
		if options.Page and not horizontal then
			local hit = UI.ghostButton(scope, nav.button, "ChevronToggle", UDim2.fromOffset(28, 28))
			hit.Position = UDim2.new(1, -32, 0.5, -14)
			hit.Selectable = false
			pageToggle = hit
		end
		-- Two glyphs rather than a rotation, which the scrolling pane would not clip.
		local chevron = UI.frame(scope, pageToggle or nav.button, "Chevron", UDim2.fromOffset(12, 12))
		chevron.Position = if pageToggle then UDim2.fromOffset(8, 8) else UDim2.new(1, -24, 0.5, -6)
		local closed = UI.glyph(scope, chevron, "down", 0, 0, nil, 12)
		local opened = UI.glyph(scope, chevron, "up", 0, 0, nil, 12)
		local expanded = options.Expanded == true
		local group: GroupEntry = {
			owner = owner,
			item = nav,
			title = options.Title,
			icon = options.Icon,
			parent = inside,
			children = {},
			page = nil,
			handle = nil,
			pageToggle = pageToggle,
			expanded = expanded,
			amount = if expanded then 1 else 0,
			chevron = chevron,
			closed = closed,
			opened = opened,
			move = function() end,
		}
		group.move = UI.transition(owner, group.amount, function(value)
			group.amount = value
			refreshGroups()
		end, false, ctx.motion)
		addNode(owner, inside, { button = nav.button, group = group })
		track(owner, nav.button)
		if not inside then
			addTop(owner, { button = nav.button, title = options.Title, group = group })
		end
		local function flip()
			group.expanded = not group.expanded
			group.move(if group.expanded then 1 else 0, motion.Control)
			refreshGroups()
			reveal()
		end
		if pageToggle then
			owner:Connect(pageToggle.Activated, flip)
		end
		owner:Connect(nav.button.Activated, function()
			local page: Entry? = group.page
			if horizontal or not paneOpen() then
				if page and #group.children == 0 then
					page.handle:Select()
					onInvoke()
					return
				end
				local items = childItems(group)
				if #items > 0 then
					Actions.menuFlyout(navScope, { Anchor = nav.button, AlignLeft = true, Items = items })
				end
				return
			end
			-- The first click on a page group goes to its page; the next one folds it.
			if page and current() ~= page then
				page.handle:Select()
				if #group.children == 0 then
					onInvoke()
				elseif not group.expanded then
					flip()
				end
				return
			end
			flip()
		end)
		owner:Connect(nav.button:GetPropertyChangedSignal("AbsolutePosition"), placeIndicator)
		return group
	end
	-- Whether a page is the group's own, or anywhere below it.
	local function within(entry: Entry, group: GroupEntry): boolean
		if entry.own == group then
			return true
		end
		local around = entry.group
		while around and around ~= group do
			around = around.parent
		end
		return around == group
	end
	local function addGroup(options: GroupOptions, inside: GroupEntry?): Group
		assert(not parent:IsDestroyed(), "Cannot add a group to a destroyed window")
		assert(string.find(options.Title, "%S"), "Group requires a nonempty Title")
		local owner = (if inside then inside.owner else parent):Extend()
		local ok, group = pcall(buildGroup, owner, options, inside)
		if not ok then
			owner:Destroy()
			error(group, 2)
		end
		table.insert(groups, group)
		local page: Tab? = nil
		if options.Page then
			page = add({
				Title = options.Title,
				Icon = options.Icon,
				Columns = options.Columns,
				FullWidth = options.FullWidth,
			}, inside, group)
		end
		refreshGroups()
		if horizontal then
			positionRail()
		end
		local function set(value: boolean)
			if owner:IsDestroyed() or group.expanded == value then
				return
			end
			group.expanded = value
			group.move(if value then 1 else 0, motion.Control)
			refreshGroups()
		end
		local function destroy()
			if not table.find(groups, group) then
				return
			end
			-- Leave the group first so its own pages are never selected in passing.
			local selected = current()
			if selected and within(selected, group) then
				for _, entry in entries do
					if not within(entry, group) then
						selectEntry(entry)
						break
					end
				end
			end
			for i = #group.children, 1, -1 do
				local node = group.children[i]
				if node then
					if node.entry then
						node.entry.handle:Destroy()
					else
						node.group.handle:Destroy()
					end
				end
			end
			if group.page then
				group.page.handle:Destroy()
			end
			table.remove(groups, table.find(groups, group) :: number)
			owner:Destroy()
			refreshGroups()
			if horizontal then
				positionRail()
			end
		end
		local handle: Group = {
			Page = page,
			AddTab = function(_self: Group, config: Options): Tab
				assert(not owner:IsDestroyed(), "Cannot add a tab to a destroyed group")
				return add(config, group)
			end,
			AddGroup = function(_self: Group, config: GroupOptions): Group
				assert(not owner:IsDestroyed(), "Cannot add a group to a destroyed group")
				return addGroup(config, group)
			end,
			SetExpanded = function(_self: Group, value: boolean)
				set(value)
			end,
			IsExpanded = function(_self: Group)
				return group.expanded
			end,
			Destroy = function(_self: Group)
				destroy()
			end,
		}
		group.handle = handle
		return handle
	end
	-- Headers and separators only show in an open side pane.
	local function addDecoration(name: string, height: number, make: (Purgare.Purgare, UI.Scope, Frame) -> ())
		assert(not parent:IsDestroyed(), "Cannot add to a destroyed window")
		local owner = parent:Extend()
		local scope: UI.Scope = { owner = owner, ctx = ctx, host = navigation }
		local row = UI.frame(scope, rail, name, UDim2.new(1, 0, 0, height))
		addNode(owner, nil, { button = row })
		make(owner, scope, row)
		local function resize()
			row.Visible = not horizontal and paneOpen()
		end
		resize()
		owner:Connect(navigation:GetPropertyChangedSignal("AbsoluteSize"), resize)
		track(owner, row)
		return owner
	end
	local function addHeader(title: string): Header
		local label: TextLabel
		local owner = addDecoration("NavigationHeader", HEADER_HEIGHT, function(_, scope, row)
			label = UI.label(scope, row, title, false, "HeaderText")
			label.FontFace = Theme.Typography.SemiBoldFace
			label.Position = UDim2.fromOffset(12, 4)
			label.Size = UDim2.new(1, -20, 1, -4)
			UI.paint(scope, function(p)
				label.TextColor3 = p.TextSecondary
			end)
		end)
		return {
			SetTitle = function(_self: Header, value: string)
				if not owner:IsDestroyed() then
					label.Text = value
				end
			end,
			Destroy = function(_self: Header)
				owner:Destroy()
			end,
		}
	end
	local function addSeparator(): Separator
		local owner = addDecoration("NavigationSeparator", SEPARATOR_HEIGHT, function(_, scope, row)
			local line = UI.frame(scope, row, "Rule", UDim2.new(1, 0, 0, 1))
			line.Position = UDim2.fromOffset(0, 3)
			line.BackgroundTransparency = 0
			UI.paint(scope, function(p)
				line.BackgroundColor3 = p.Divider
			end)
		end)
		return {
			Destroy = function(_self: Separator)
				owner:Destroy()
			end,
		}
	end
	-- Every page with its title, for the title bar search.
	local function pages(): { Page }
		local result: { Page } = {}
		for _, entry in entries do
			local names: { string } = {}
			local group = entry.group
			while group do
				table.insert(names, 1, group.title)
				group = group.parent
			end
			table.insert(result, {
				Title = entry.title,
				Group = if #names > 0 then table.concat(names, " › ") else nil,
				Tab = entry.handle,
			})
		end
		return result
	end
	parent:Connect(navigation:GetPropertyChangedSignal("AbsoluteSize"), refreshGroups)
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
	local function goBack(): boolean
		local target = table.remove(history)
		if not target or parent:IsDestroyed() then
			return false
		end
		returning = true
		selectEntry(target)
		returning = false
		syncHistory()
		return true
	end
	local function getSelectedTab(): Tab?
		local entry = current()
		return if entry then entry.handle else nil
	end
	local function getSelectedButton(): TextButton?
		local selected = current()
		return if selected then anchor(selected) else nil
	end
	return {
		addTab = function(options: Options): Tab
			return add(options)
		end,
		selectTab = selectTab,
		getSelectedTab = getSelectedTab,
		getSelectedButton = getSelectedButton,
		addGroup = addGroup,
		addHeader = addHeader,
		addSeparator = addSeparator,
		pages = pages,
		goBack = goBack,
		canGoBack = canGoBack,
	}
end
return table.freeze({ attach = attach })
