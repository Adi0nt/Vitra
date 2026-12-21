--!strict
local DataGrid = require(script.Parent.DataGrid)
local Splitter = require(script.Parent.Splitter)
local Toolbar = require(script.Parent.Toolbar)
local TextBlock = require(script.Parent.TextBlock)
local PropertyGrid = require(script.Parent.PropertyGrid)
local Gestures = require(script.Parent.Gestures)
local ScrollViewer = require(script.Parent.ScrollViewer)
local Identity = require(script.Parent.Identity)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Gallery = require(script.Parent.Gallery)
local SelectorBar = require(script.Parent.SelectorBar)
local Pickers = require(script.Parent.Pickers)
local AutoSuggest = require(script.Parent.AutoSuggest)
local BreadcrumbBar = require(script.Parent.BreadcrumbBar)
local CommandBar = require(script.Parent.CommandBar)
local NavigationExtras = require(script.Parent.NavigationExtras)
local RangeSlider = require(script.Parent.RangeSlider)
local TreeView = require(script.Parent.TreeView)
local TagBox = require(script.Parent.TagBox)
local ListView = require(script.Parent.ListView)
local TabView = require(script.Parent.TabView)
local SplitView = require(script.Parent.SplitView)
local ItemsRepeater = require(script.Parent.ItemsRepeater)
local Actions = require(script.Parent.Actions)
local InfoBar = require(script.Parent.InfoBar)
local Choice = require(script.Parent.Choice)
local Feedback = require(script.Parent.Feedback)
local NumberBox = require(script.Parent.NumberBox)
local Paragraph = require(script.Parent.Paragraph)
local Button = require(script.Parent.Button)
local Toggle = require(script.Parent.Toggle)
local Slider = require(script.Parent.Slider)
local Dropdown = require(script.Parent.Dropdown)
local Input = require(script.Parent.Input)
local JsonEditor = require(script.Parent.JsonEditor)
local Keybind = require(script.Parent.Keybind)
local ColorPicker = require(script.Parent.ColorPicker)
local ThemePicker = require(script.Parent.ThemePicker)
local Maid = require(script.Parent.Parent.Core.Maid)
type TrailingBuilder = (Frame, Maid.Maid, ((typeof(Theme.Dark)) -> ()) -> ()) -> ()
export type SettingsCardOptions = {
	Title: string,
	Icon: string?,
	Description: string?,
	Trailing: TrailingBuilder?,
	Action: string?,
	Callback: (() -> ())?,
}
export type SettingsCardHandle = { Content: Frame, Destroy: (self: SettingsCardHandle) -> () }

export type Options = { Title: string?, Description: string? }
export type ExpanderOptions = {
	HeaderBuilder: ((Frame) -> ())?,
	Trailing: TrailingBuilder?,
	Description: string?,
	Title: string,
	Icon: string?,
	Default: boolean?,
	Callback: ((boolean) -> ())?,
}
export type ControlOptions = {
	Tooltip: (string | (() -> string))?,
	TooltipPlacement: ("Top" | "Bottom" | "Left" | "Right")?,
	ContextFlyout: { Actions.MenuItem }?,
}
local function decorate(s: UI.Scope, o: ControlOptions?)
	local target = s.lastControl
	s.lastControl = nil
	if not target or not o then
		return
	end
	if o.Tooltip then
		UI.tooltip(target, target.host, o.Tooltip, o.TooltipPlacement)
	end
	local items = o.ContextFlyout
	if items then
		target.owner:Give(target.host.InputBegan:Connect(function(e)
			if e.UserInputType == Enum.UserInputType.MouseButton2 then
				Actions.menuFlyout(target, { Items = items, Position = Vector2.new(e.Position.X, e.Position.Y) })
			end
		end))
	end
end
local function withVisibility<T>(s: UI.Scope, handle: T): T
	local row = s.lastRow
	s.lastRow = nil
	if row and type(handle) == "table" then
		local h: any = handle
		if h.SetVisible == nil then
			h.SetVisible = function(_: unknown, visible: boolean)
				row.setVisible(visible)
			end
		end
		if h.IsVisible == nil then
			h.IsVisible = function(_: unknown): boolean
				return row.isVisible()
			end
		end
	end
	return handle
end
local function trailing(s: UI.Scope, build: TrailingBuilder?, action: string?): Frame
	local mount = UI.frame(s, s.host, "SettingsControl", UDim2.new())
	UI.trailing(s, mount, function(maxW: number)
		return if action then math.max(64, UI.textWidth(action) + 24) else maxW
	end)
	if build then
		build(mount, s.owner, function(paint)
			UI.paint(s, paint)
		end)
	end
	return mount
end
local function settingsCard(parent: UI.Scope, o: SettingsCardOptions): SettingsCardHandle
	assert(not (o.Action and o.Trailing), "Choose either Action or Trailing")
	local row = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local mount = trailing(row, o.Trailing, o.Action)
	if o.Action then
		local button = UI.button(row, mount, o.Action, false)
		button.Size = UDim2.fromScale(1, 1)
		row.owner:Give(button.Activated:Connect(function()
			if o.Callback then
				o.Callback()
			end
		end))
	end
	return {
		Content = mount,
		Destroy = function()
			row.owner:Destroy()
		end,
	}
end
local function controls(s: UI.Scope)
	local result = {
		AddSettingsCard = function(_, o: SettingsCardOptions & ControlOptions)
			return settingsCard(s, o)
		end,
		AddThemePicker = function(_, o: ThemePicker.Options & ControlOptions)
			return ThemePicker.new(s, o)
		end,
		AddSwipeControl = function(_, o: Gestures.SwipeOptions & ControlOptions)
			return Gestures.swipe(s, o)
		end,
		AddSemanticZoom = function(_, o: Gestures.ZoomOptions & ControlOptions)
			return Gestures.zoom(s, o)
		end,
		AddRepeatButton = function(_, o: Gestures.RepeatOptions & ControlOptions)
			return Gestures.repeatButton(s, o)
		end,
		AddScrollViewer = function(_, o: ScrollViewer.Options & ControlOptions)
			return ScrollViewer.new(s, o)
		end,
		AddPropertyGrid = function(_, o: PropertyGrid.Options & ControlOptions)
			return PropertyGrid.new(s, o)
		end,
		AddTextBlock = function(_, o: TextBlock.Options & ControlOptions)
			return TextBlock.new(s, o)
		end,
		AddSelectableTextBlock = function(_, o: TextBlock.Options & ControlOptions)
			return TextBlock.new(s, o, true)
		end,
		AddToolbar = function(_, o: Toolbar.Options & ControlOptions)
			return Toolbar.new(s, o)
		end,
		AddDataGrid = function(_, o: DataGrid.Options & ControlOptions)
			return DataGrid.new(s, o)
		end,
		AddPersonPicture = function(_, o: Identity.PersonOptions & ControlOptions)
			return Identity.person(s, o)
		end,
		AddInfoBadge = function(_, o: Identity.BadgeOptions & ControlOptions)
			return Identity.info(s, o)
		end,
		AddGridView = function(_, o: Gallery.Options & ControlOptions)
			return Gallery.new(s, o, false)
		end,
		AddFlipView = function(_, o: Gallery.Options & ControlOptions)
			return Gallery.new(s, o, true)
		end,
		AddCalendarView = function(_, o: Pickers.Options & ControlOptions)
			return Pickers.inline(s, o)
		end,
		AddDatePicker = function(_, o: Pickers.Options & ControlOptions)
			return Pickers.new(s, o, true, true)
		end,
		AddCalendarDatePicker = function(_, o: Pickers.Options & ControlOptions)
			return Pickers.new(s, o, true)
		end,
		AddTimePicker = function(_, o: Pickers.Options & ControlOptions)
			return Pickers.new(s, o, false)
		end,
		AddSelectorBar = function(_, o: SelectorBar.Options & ControlOptions)
			return SelectorBar.new(s, o)
		end,
		AddDropDownButton = function(_, o: Actions.MenuOptions & ControlOptions)
			return Actions.dropdown(s, o)
		end,
		AddToggleButton = function(_, options: Actions.ToggleOptions & ControlOptions)
			return Actions.toggle(s, options)
		end,
		AddMenuBar = function(_, options: Actions.BarOptions & ControlOptions)
			return Actions.bar(s, options)
		end,
		AddToggleSplitButton = function(_, options: Actions.ToggleSplitOptions & ControlOptions)
			return Actions.toggleSplit(s, options)
		end,
		AddSplitButton = function(_, options: Actions.SplitOptions & ControlOptions)
			return Actions.split(s, options)
		end,
		AddHyperlinkButton = function(_, options: Actions.LinkOptions & ControlOptions)
			return Actions.link(s, options)
		end,
		AddInfoBar = function(_, options: InfoBar.Options & ControlOptions)
			return InfoBar.new(s, options)
		end,
		AddCheckBox = function(_, options: Choice.CheckOptions & ControlOptions)
			return Choice.check(s, options)
		end,
		AddRadioButtons = function(_, options: Choice.RadioOptions & ControlOptions)
			return Choice.radio(s, options)
		end,
		AddNumberBox = function(_, options: NumberBox.Options & ControlOptions)
			return NumberBox.new(s, options)
		end,
		AddRatingControl = function(_, options: Feedback.RatingOptions & ControlOptions)
			return Feedback.rating(s, options)
		end,
		AddProgressBar = function(_, options: Feedback.ProgressOptions & ControlOptions)
			return Feedback.progress(s, options)
		end,
		AddProgressRing = function(_, options: Feedback.RingOptions & ControlOptions)
			return Feedback.progressRing(s, options)
		end,
		AddPasswordBox = function(_, options: Input.PasswordOptions & ControlOptions)
			return Input.password(s, options)
		end,
		AddJsonEditor = function(_, options: JsonEditor.Options & ControlOptions)
			return JsonEditor.new(s, options)
		end,
		AddTextArea = function(_, options: Input.TextAreaOptions & ControlOptions)
			return Input.textArea(s, options)
		end,
		AddListView = function(_, options: ListView.Options & ControlOptions)
			return ListView.new(s, options)
		end,
		AddTabView = function(_, options: TabView.Options & ControlOptions)
			return TabView.new(s, options)
		end,
		AddSplitView = function(_, options: SplitView.Options & ControlOptions)
			return SplitView.new(s, options)
		end,
		AddItemsRepeater = function(_, options: ItemsRepeater.Options<any> & ControlOptions)
			return ItemsRepeater.new(s, options)
		end,
		AddAutoSuggestBox = function(_, options: AutoSuggest.Options & ControlOptions)
			return AutoSuggest.new(s, options)
		end,
		AddBreadcrumbBar = function(_, options: BreadcrumbBar.Options & ControlOptions)
			return BreadcrumbBar.new(s, options)
		end,
		AddCommandBar = function(_, options: CommandBar.Options & ControlOptions)
			return CommandBar.new(s, options)
		end,
		AddPipsPager = function(_, options: NavigationExtras.PipsOptions & ControlOptions)
			return NavigationExtras.pipsPager(s, options)
		end,
		AddSegmented = function(_, options: NavigationExtras.SegmentedOptions & ControlOptions)
			return NavigationExtras.segmented(s, options)
		end,
		AddRangeSlider = function(_, options: RangeSlider.Options & ControlOptions)
			return RangeSlider.new(s, options)
		end,
		AddTreeView = function(_, options: TreeView.Options & ControlOptions)
			return TreeView.new(s, options)
		end,
		AddTagBox = function(_, options: TagBox.Options & ControlOptions)
			return TagBox.new(s, options)
		end,
		AddParagraph = function(_, options: Paragraph.Options & ControlOptions)
			return Paragraph.new(s, options)
		end,
		AddDivider = function(_, options: (Paragraph.DividerOptions & ControlOptions)?)
			return Paragraph.divider(s, options)
		end,
		AddButton = function(_, options: Button.Options & ControlOptions)
			return Button.new(s, options)
		end,
		AddToggle = function(_, options: Toggle.Options & ControlOptions)
			return Toggle.new(s, options)
		end,
		AddSlider = function(_, options: Slider.Options & ControlOptions)
			return Slider.new(s, options)
		end,
		AddDropdown = function(_self: unknown, options: Dropdown.Options & ControlOptions)
			return (Dropdown.new(s, options))
		end,
		AddInput = function(_, options: Input.Options & ControlOptions)
			return Input.new(s, options)
		end,
		AddKeybind = function(_, options: Keybind.Options & ControlOptions)
			return Keybind.new(s, options)
		end,
		AddColorPalette = function(_, options: ColorPicker.PaletteOptions & ControlOptions)
			return ColorPicker.palette(s, options)
		end,
		AddColorPicker = function(_, options: ColorPicker.Options & ControlOptions)
			return ColorPicker.new(s, options)
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
	local raw: any = result
	for key, fn in raw do
		if type(key) == "string" and string.sub(key, 1, 3) == "Add" then
			raw[key] = function(self: unknown, ...: any)
				s.lastRow = nil
				local handle = (fn :: (unknown, ...unknown) -> unknown)(self, ...)
				decorate(s, ...)
				return withVisibility(s, handle)
			end
		end
	end
	return result
end

-- Splitter panes hold any control except another splitter or expander.
local function splitter(s: UI.Scope, o: Splitter.Options & ControlOptions)
	s.lastRow = nil
	local handle, pane = Splitter.new(s, o)
	decorate(s, o)
	return withVisibility(
		s,
		setmetatable({
			Controls = function(_: unknown, frame: Frame)
				return controls(pane(frame))
			end,
		}, { __index = handle })
	)
end
export type SplitterHandle = typeof(splitter(nil :: any, nil :: any))
local function withSplitters(s: UI.Scope)
	return setmetatable({
		AddSplitter = function(_: unknown, o: Splitter.Options & ControlOptions)
			return splitter(s, o)
		end,
		AddGridSplitter = function(_: unknown, o: Splitter.Options & ControlOptions)
			return splitter(s, o)
		end,
	}, { __index = controls(s) })
end

export type SettingsExpanderOptions = ExpanderOptions
local function expander(parent: UI.Scope, o: ExpanderOptions, settings: boolean?)
	local s = UI.row(parent, o.Title, 0)
	-- Only the chevron lights up. The header itself keeps the card fill, as in WinUI.
	local header = UI.plainButton(s, s.host, "Expand_" .. o.Title, UDim2.new(1, -8, 0, 48))
	header.Position = UDim2.fromOffset(4, 4)
	local hover, down = UI.pointer(s, header)
	local measured: GuiObject? = nil
	if (settings or o.Trailing) and not o.HeaderBuilder then
		-- Use the same wrapping and narrow layout as a standalone settings row.
		local host = UI.frame(s, s.host, "SettingsHeader", UDim2.new(1, -36, 0, 0))
		local row = UI.row(UI.child(s, host), o.Title, 60, o.Icon, o.Description, not o.Trailing, 16)
		measured = row.host
		if o.Trailing then
			trailing(row, o.Trailing)
		end
	elseif o.HeaderBuilder then
		local content = UI.frame(s, header, "CustomHeader", UDim2.new(1, -54, 1, 0))
		content.Position = UDim2.fromOffset(12, 0)
		o.HeaderBuilder(content)
	else
		local icon = UI.icon(s, header, o.Icon, 12, 14, nil, 20)
		local inset = if icon then 48 else 12
		local title = UI.label(s, header, o.Title, false)
		title.Position = UDim2.fromOffset(inset, 0)
		title.Size = UDim2.new(1, -inset - 42, 1, 0)
		title.TextWrapped = true
		if o.Description then
			title.Position = UDim2.fromOffset(inset, 4)
			title.Size = UDim2.new(1, -inset - 42, 0, 20)
			local caption = UI.label(s, header, o.Description, true)
			caption.TextSize = Theme.Typography.CaptionSize
			caption.Position = UDim2.fromOffset(inset, 24)
			caption.Size = UDim2.new(1, -inset - 42, 0, 18)
		end
	end
	local plate = UI.frame(s, header, "ChevronPlate", UDim2.fromOffset(32, 32))
	plate.AnchorPoint = Vector2.new(1, 0.5)
	plate.Position = UDim2.new(1, -4, 0.5, 0)
	UI.round(s, plate, Theme.Radius.Control)
	UI.paint(s, function(p)
		plate.BackgroundColor3 = if down() then p.SubtleFillPressed else p.SubtleFillHover
		plate.BackgroundTransparency = if down()
			then p.SubtleFillPressedTransparency
			elseif hover() then p.SubtleFillHoverTransparency
			else 1
	end)
	local arrow = UI.glyph(s, plate, "down", 10, 10, nil, 12)
	local clip = UI.frame(s, s.host, "ExpanderClip", UDim2.new(1, 0, 0, 0))
	clip.Position = UDim2.fromOffset(0, 56)
	clip.ClipsDescendants = true
	local line = UI.cardDivider(s, clip, "ExpanderRule")
	line.ZIndex = 2
	clip.BackgroundTransparency = 0.48
	UI.paint(s, function(p)
		clip.BackgroundColor3 = p.LayerFillDefault
	end)
	local body = UI.frame(s, clip, "ExpandedContent", UDim2.new(1, 0, 0, 0))
	if settings then
		body.Position = UDim2.fromOffset(24, 0)
		body.Size = UDim2.new(1, -24, 0, 0)
	end
	body.AutomaticSize = Enum.AutomaticSize.Y
	local list = UI.list(s, body, 0)
	local child: UI.Scope = { host = body, owner = s.owner, ctx = s.ctx, dividers = {} }
	local opened = o.Default == true
	local amount = if opened then 1 else 0
	local function layout()
		local height = math.round((list.AbsoluteContentSize or Vector2.zero).Y / s.ctx.scale() * amount)
		clip.Size = UDim2.new(1, 0, 0, height)
		clip.Visible = amount > 0
		local top = if measured then measured.Size.Y.Offset else 56
		if measured then
			header.Size = UDim2.new(1, -8, 0, top - 8)
			clip.Position = UDim2.fromOffset(0, top)
		end
		s.host.Size = UDim2.new(1, 0, 0, top + height)
		arrow.Rotation = 180 * amount
	end
	if measured then
		s.owner:Give(measured:GetPropertyChangedSignal("Size"):Connect(layout))
	end
	s.owner:Give(list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(layout))
	Flux.effect(s.owner, layout)
	local move = UI.transition(s.owner, amount, function(t)
		amount = t
		layout()
	end, false, s.ctx.motion)
	local function set(v: boolean)
		if opened == v or s.owner:IsDestroyed() then
			return
		end
		local anchor = s.ctx.popupAnchor
		if not v and anchor and anchor:IsDescendantOf(body) then
			UI.dismiss(s.ctx)
		end
		opened = v
		move(if v then 1 else 0, if v then Theme.Motion.Slide else Theme.Motion.Control)
		if o.Callback then
			o.Callback(v)
		end
	end
	s.owner:Give(header.Activated:Connect(function()
		set(not opened)
	end))
	return {
		Content = withSplitters(child),
		GetValue = function(_: unknown)
			return opened
		end,
		SetValue = function(_, v: boolean)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
local function new(parent: UI.Scope, o: Options?, column: (() -> GuiObject)?)
	local s = UI.child(parent)
	s.ctx.sequence += 1
	local group = UI.frame(s, parent.host, "Section", UDim2.new(1, 0, 0, 0))
	if column then
		Flux.effect(s.owner, function()
			group.Parent = column()
		end)
	end
	group.AutomaticSize = Enum.AutomaticSize.Y
	group.LayoutOrder = s.ctx.sequence
	Flux.create(s.owner, "UISizeConstraint", group, function(c: UISizeConstraint)
		c.MaxSize = Vector2.new(if s.page and s.page.wide then 100000 else 1000, 100000)
	end)
	UI.list(s, group, 8)
	local title = if o then o.Title else nil
	local description = if o then o.Description else nil
	if (title and title ~= "") or (description and description ~= "") then
		local head = UI.frame(s, group, "Header", UDim2.new(1, 0, 0, 0))
		head.AutomaticSize = Enum.AutomaticSize.Y
		head.LayoutOrder = 0
		UI.list(s, head, 2)
		Flux.create(s.owner, "UIPadding", head, function(p: UIPadding)
			p.PaddingBottom = UDim.new(0, 2)
		end)
		if title and title ~= "" then
			local header = UI.label(s, head, title, false)
			header.FontFace = Theme.Typography.SemiBoldFace
			header.TextSize = Theme.Typography.SectionSize
			UI.wrap(header)
		end
		if description and description ~= "" then
			local desc = UI.label(s, head, description, true, "SectionDescription")
			desc.LayoutOrder = 1
			UI.wrap(desc)
		end
	end
	local card = UI.frame(s, group, "Card", UDim2.new(1, 0, 0, 0))
	card.LayoutOrder = 1
	card.AutomaticSize = Enum.AutomaticSize.Y
	UI.round(s, card, Theme.Radius.Surface)
	card.BackgroundTransparency = 0
	local rows = UI.frame(s, card, "CardRows", UDim2.new(1, 0, 0, 0))
	rows.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, rows, 0)
	-- Keep the outline out of the list and above full-width row backgrounds.
	local border = UI.frame(s, card, "CardBorder", UDim2.fromScale(1, 1))
	border.ZIndex = 2
	UI.round(s, border, Theme.Radius.Surface)
	local stroke = UI.hairline(s.owner, border, s.ctx.scale)
	s.dividers = {}
	UI.paint(s, function(p)
		card.BackgroundColor3 = p.CardFillDefault
		-- CardStrokeColorDefault is uniform. A gradient fades partway down tall cards.
		stroke.Color = p.CardStroke
	end)
	s.host = rows
	return setmetatable({
		AddSettingsExpander = function(_: unknown, options: SettingsExpanderOptions & ControlOptions)
			s.lastRow = nil
			local handle = expander(s, options, true)
			decorate(s, options)
			return withVisibility(s, handle)
		end,
		AddExpander = function(_: unknown, options: ExpanderOptions & ControlOptions)
			s.lastRow = nil
			local handle = expander(s, options)
			decorate(s, options)
			return withVisibility(s, handle)
		end,
	}, { __index = withSplitters(s) })
end
export type Section = typeof(new(nil :: any, nil))
export type SettingsExpanderHandle = typeof(((nil :: any) :: Section):AddSettingsExpander({ Title = "" }))
return table.freeze({ new = new })
