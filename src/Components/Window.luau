--!strict
local StatusBar = require(script.Parent.StatusBar)
local Identity = require(script.Parent.Identity)
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Tab = require(script.Parent.Tab)
local Core = script.Parent.Parent.Core
local UI = require(Core.UI)
local Notification = require(script.Parent.Notification)
local Keybind = require(script.Parent.Keybind)
local Dialog = require(script.Parent.Dialog)
local TeachingTip = require(script.Parent.TeachingTip)
local Actions = require(script.Parent.Actions)
local TitleSearch = require(script.Parent.TitleSearch)
local CommandBar = require(script.Parent.CommandBar)
local Purgare = require(Core.Purgare)
local Nuntiare = require(Core.Nuntiare)
local Shortcuts = require(Core.Shortcuts)
local Reactive = require(Core.Reactive)
local Motion = require(Core.Motion)
local Theme = require(Core.Theme)
local Appearance = require(Core.Appearance)
local Glass = require(Core.Glass)
export type AppearanceSettings = Appearance.Settings
export type Backdrop = Appearance.Backdrop
local Layout = require(Core.WindowLayout)

export type SearchOptions = TitleSearch.Options
export type FlyoutOptions = {
	Anchor: GuiObject,
	Width: number?,
	Height: number?,
	-- Add your own instances to the frame. They are destroyed with the flyout.
	Build: (content: Frame, close: () -> ()) -> (),
	Paint: ((Frame, typeof(Theme.Dark)) -> ())?,
}
-- The restored bounds in logical pixels, ready for JSON. Without X and Y the window is centered.
export type Placement = { X: number?, Y: number?, Width: number, Height: number, Maximized: boolean? }
export type NotificationPosition = Notification.Position
export type Options = {
	Parent: Instance?,
	Title: string,
	Subtitle: string?,
	Icon: string?,
	Theme: Theme.Name?,
	Accent: Theme.Accent?,
	AccentTitleBar: boolean?,
	Acrylic: boolean?,
	GlassBlur: boolean?,
	Backdrop: Appearance.Backdrop?,
	TransparencyEffects: boolean?,
	AppearanceChanged: ((Appearance.Settings) -> ())?,
	Size: Vector2?,
	Scale: number?,
	Motion: UI.MotionMode?,
	DisplayOrder: number?,
	ToggleKey: (Enum.KeyCode | Enum.UserInputType)?,
	NotificationPosition: Notification.Position?,
	-- Runs after the player moves, resizes, maximizes or restores the window.
	PlacementChanged: ((Placement) -> ())?,
	Resizable: boolean?,
	SidebarCollapsed: boolean?,
	NavigationMode: ("Left" | "Top")?,
	Search: (boolean | SearchOptions)?,
	BackButton: boolean?,
	Profile: { Name: string, Detail: string, Image: string? }?,
}
export type Window = {
	Content: Frame,
	AppearanceChanged: Nuntiare.Signal<Appearance.Settings>,
	PlacementChanged: Nuntiare.Signal<Placement>,
	TabChanged: Nuntiare.Signal<Tab.Tab?>,
	Destroying: Nuntiare.Signal<()>,
	Notify: (self: Window, config: Notification.Options) -> UI.Handle,
	Dialog: (self: Window, config: Dialog.Options) -> UI.Handle,
	TeachingTip: (self: Window, config: TeachingTip.Options) -> UI.Handle,
	MenuFlyout: (self: Window, config: Actions.MenuFlyoutOptions) -> UI.Handle,
	CommandBarFlyout: (self: Window, config: CommandBar.FlyoutOptions) -> UI.Handle,
	Flyout: (self: Window, config: FlyoutOptions) -> UI.Handle,
	AddAccelerator: (self: Window, chord: string, callback: () -> ()) -> UI.Handle,
	GoBack: (self: Window) -> boolean,
	CanGoBack: (self: Window) -> boolean,
	Navigation: Frame,
	AddStatusBar: (Window, StatusBar.Options) -> StatusBar.Handle,
	AddTab: (self: Window, options: Tab.Options) -> Tab.Tab,
	AddGroup: (self: Window, options: Tab.GroupOptions) -> Tab.Group,
	AddHeader: (self: Window, title: string) -> Tab.Header,
	AddSeparator: (self: Window) -> Tab.Separator,
	SelectTab: (self: Window, target: number | string | Tab.Tab) -> boolean,
	GetSelectedTab: (self: Window) -> Tab.Tab?,
	SetMotion: (self: Window, mode: UI.MotionMode) -> (),
	GetAppearance: (self: Window) -> Appearance.Settings,
	ApplyAppearance: (self: Window, settings: Appearance.Settings) -> (),
	GetPalette: (self: Window) -> typeof(Theme.Dark),
	GetTransparencyEffects: (self: Window) -> boolean,
	GetMotion: (self: Window) -> UI.MotionMode,
	SetScale: (self: Window, factor: number?) -> (),
	GetScale: (self: Window) -> number,
	SetTheme: (self: Window, name: Theme.Name) -> (),
	GetTheme: (self: Window) -> Theme.Name,
	SetAccent: (self: Window, color: Theme.Accent?) -> (),
	GetAccent: (self: Window) -> Color3,
	GetResolvedAccent: (self: Window) -> Color3,
	SetAccentTitleBar: (self: Window, enabled: boolean) -> (),
	GetAccentTitleBar: (self: Window) -> boolean,
	SetTitle: (self: Window, title: string) -> (),
	SetVisible: (self: Window, value: boolean) -> (),
	IsVisible: (self: Window) -> boolean,
	SetMinimized: (self: Window, value: boolean) -> (),
	SetSidebarCollapsed: (self: Window, value: boolean) -> (),
	SetToggleKey: (self: Window, key: (Enum.KeyCode | Enum.UserInputType)?) -> (),
	GetToggleKey: (self: Window) -> (Enum.KeyCode | Enum.UserInputType)?,
	SetNotificationPosition: (self: Window, position: Notification.Position) -> (),
	GetPlacement: (self: Window) -> Placement,
	SetPlacement: (self: Window, placement: Placement) -> (),
	Destroy: (self: Window) -> (),
}
local motion = Theme.Motion
local windows = 0
-- Focus is local to windows mounted under the same GUI parent.
type FocusEntry = { setActive: (boolean) -> (), gui: ScreenGui, base: number }
local groups: { [Instance]: { FocusEntry } } = setmetatable({}, { __mode = "k" }) :: any
local function trackFocus(owner: Purgare.Purgare, parent: Instance, shell: Frame, gui: ScreenGui)
	local stack = groups[parent] or {}
	local active, setActive = Reactive.signal(true)
	local entry: FocusEntry = { setActive = setActive, gui = gui, base = gui.DisplayOrder }
	local function focus(visible: boolean)
		local index = table.find(stack, entry)
		if index then
			table.remove(stack, index)
		end
		if visible then
			-- Raise within the requested layer, keeping explicitly higher layers above it.
			local slot = #stack + 1
			while slot > 1 and stack[slot - 1].base > entry.base do
				slot -= 1
			end
			table.insert(stack, slot, entry)
		end
		local updateActive = visible or active()
		local order = -math.huge
		for i, item in stack do
			order = math.max(item.base, order + 1)
			item.gui.DisplayOrder = order
			if updateActive then
				item.setActive(if visible then item == entry else i == #stack)
			end
		end
		if not visible then
			setActive(false)
		end
	end
	groups[parent] = stack
	focus(true)
	owner:Connect(shell.InputBegan, function(event)
		if
			event.UserInputType == Enum.UserInputType.MouseButton1
			or event.UserInputType == Enum.UserInputType.Touch
		then
			focus(true)
		end
	end)
	owner:Add(function()
		focus(false)
	end)
	return active, focus
end

local function build(owner: Purgare.Purgare, options: Options): Window
	windows += 1
	owner:Add(function()
		windows -= 1
	end)
	local parent = options.Parent or Players.LocalPlayer:WaitForChild("PlayerGui")
	local themeName: Theme.Name = if options.Theme and Theme.Palettes[options.Theme] then options.Theme else "Dark"
	local customAccent: Theme.FrozenAccent? = Theme.snapshotAccent(options.Accent)
	local backdrop: Appearance.Backdrop = options.Backdrop or (if options.Acrylic then "Acrylic" else "Solid")
	local transparency = options.TransparencyEffects
	local glassEnabled, setGlassEnabled = Reactive.signal(options.GlassBlur == true)
	local requestedMotion = options.Motion
	local prefersReduced = false
	local preferredAlpha = 1
	local recent: { string } = {}
	local revision, setRevision = Reactive.signal(0)
	local function opacityPreference(): number
		if transparency ~= nil then
			return if transparency then 1 else 0
		end
		return preferredAlpha
	end
	local function material(): number
		if Theme.Palettes[themeName].IsContrast or backdrop == "Solid" then
			return 0
		end
		return opacityPreference() * (if backdrop == "Mica" then 0.045 else 0.12)
	end
	local amount, setAmount = Reactive.signal(material())
	local acrylicAmount, setAcrylicAmount = Reactive.signal(if backdrop == "Acrylic" then material() * 0.55 else 0)
	local function resolvePalette(): typeof(Theme.Dark)
		return Theme.withMaterial(Theme.Palettes[themeName], customAccent, material())
	end
	local palette, setPalette = Reactive.signal(resolvePalette())
	local function updateMaterials()
		local alpha = material()
		setAmount(alpha)
		setAcrylicAmount(if backdrop == "Acrylic" then alpha * 0.55 else 0)
		setPalette(resolvePalette())
	end
	local function bind(paint: (typeof(Theme.Dark)) -> ())
		Reactive.effect(owner, function()
			paint(palette())
		end)
	end
	local mode: UI.MotionMode = options.Motion or "Full"
	local continuousMotion, setContinuousMotion = Reactive.signal(mode == "Full")
	local function getMotion(): UI.MotionMode
		return mode
	end
	local running: { [Instance]: Motion.Stop } = {}
	owner:Add(function()
		for _, stop in running do
			stop()
		end
		table.clear(running)
	end)
	local function animate(target: Instance, duration: number, goal: { [string]: any })
		local previous = running[target]
		if previous then
			previous()
		end
		if mode == "Off" then
			running[target] = nil
			for key, value in goal do
				(target :: any)[key] = value
			end
			return
		end
		running[target] = Motion.to(target, goal, duration)
	end
	local create = Reactive.create
	local gui = create(owner, "ScreenGui", nil, function(g: ScreenGui)
		g.Name = "Vitra"
		g.ResetOnSpawn = false
		-- Keep the window above the default mobile movement controls.
		g.DisplayOrder = options.DisplayOrder or 1
		g.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end)
	local function frame(container: Instance, name: string): Frame
		return create(owner, "Frame", container, function(f: Frame)
			f.Name = name
			f.Size = UDim2.fromScale(1, 1)
			f.BackgroundTransparency = 1
			f.BorderSizePixel = 0
		end)
	end
	local safe = frame(gui, "SafeArea")
	local view = frame(safe, "Canvas")
	local scaler = create(owner, "UIScale", view, function(v: UIScale)
		v.Scale = 1
	end)
	local viewport, setViewport = Reactive.signal(safe.AbsoluteSize)
	local scaleOverride, setScaleOverride = Reactive.signal(options.Scale)
	local touchOnly = UI.isTouchOnly()
	local function scale(): number
		return Layout.scale(viewport(), scaleOverride(), touchOnly)
	end
	Reactive.effect(owner, function()
		local factor = scale()
		scaler.Scale = factor
		view.Size = UDim2.fromScale(1 / factor, 1 / factor)
	end)
	-- Notifications have their own layer, so they still show while the window is hidden.
	local toastGui = create(owner, "ScreenGui", nil, function(g: ScreenGui)
		g.Name = "VitraNotifications"
		g.ResetOnSpawn = false
		g.DisplayOrder = (options.DisplayOrder or 1) + 100
		g.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
		g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end)
	local toastView = frame(toastGui, "ToastCanvas")
	local toastScaler = create(owner, "UIScale", toastView, function(v: UIScale)
		v.Name = "ToastScale"
	end)
	Reactive.effect(owner, function()
		local factor = scale()
		toastScaler.Scale = factor
		toastView.Size = UDim2.fromScale(1 / factor, 1 / factor)
	end)
	local shell = frame(view, "Window")
	shell.Active = true
	shell.ZIndex = 2
	shell.BackgroundTransparency = 0
	local shellCorner = UI.corner(owner, shell, Theme.Radius.Surface)
	local active, focus = trackFocus(owner, parent, shell, gui)
	local isMaximized, setMaximized = Reactive.signal(false)
	local accented, setAccented = Reactive.signal(options.AccentTitleBar == true)
	local function captionInk(p: typeof(Theme.Dark))
		local ink = if accented() then Theme.accentInk(p.AccentBase) else p.TextPrimary
		return if active() or p.IsContrast
			then ink
			elseif accented() then ink:Lerp(p.AccentBase, 0.38)
			else p.TextTertiary
	end
	local header = frame(shell, "TitleBar")
	local headerCorner = UI.corner(owner, header, Theme.Radius.Surface)
	-- Paint one continuous rim above both panes. A stroke on the shell itself
	-- sits behind the opaque content and disappears along the right edge.
	local outline = frame(shell, "WindowBorder")
	outline.ZIndex = 5
	local outlineCorner = UI.corner(owner, outline, Theme.Radius.Surface)
	local rim = UI.hairline(owner, outline, scale)
	header.Size = UDim2.new(1, 0, 0, Layout.Header)
	-- The back button pushes the pane button and title along. Top navigation has no pane button.
	local backWidth = if options.BackButton and options.NavigationMode ~= "Top" then 40 else 0
	local leading = Layout.Rail + backWidth
	local drag = frame(header, "DragRegion")
	drag.Active = true
	drag.Position = UDim2.fromOffset(leading, 0)
	drag.Size = UDim2.new(1, (if options.Resizable == false then -144 else -188) - backWidth, 1, 0)
	local hasWindowIcon = options.Icon ~= nil and options.Icon ~= ""
	local isGlyphWindowIcon = hasWindowIcon
		and ((options.Icon :: string):sub(1, 6) == "vitra:" or UI.isGlyphName(options.Icon :: string))
	local inset = if hasWindowIcon then 32 else 0
	if hasWindowIcon and not isGlyphWindowIcon then
		local icon = options.Icon :: string
		create(owner, "ImageLabel", drag, function(i: ImageLabel)
			i.Name = "Icon"
			i.BackgroundTransparency = 1
			i.Size = UDim2.fromOffset(16, 16)
			i.Position = UDim2.fromOffset(0, 16)
			i.Image = icon
			i.ScaleType = Enum.ScaleType.Fit
		end)
	end
	local function caption(value: string, secondary: boolean)
		local label = create(owner, "TextLabel", drag, function(l: TextLabel)
			l.Name = if secondary then "Subtitle" else "Title"
			l.BackgroundTransparency = 1
			l.Text = value
			l.TextTruncate = Enum.TextTruncate.AtEnd
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.Font = Theme.Typography.Body
			l.FontFace = Theme.Typography.BodyFace
			l.TextSize = Theme.Typography.CaptionSize
			l.Position = UDim2.fromOffset(inset, 14)
			l.Size = UDim2.new(1, -inset, 0, 20)
		end)
		bind(function(p)
			label.TextColor3 = if secondary and active() and not accented() then p.TextSecondary else captionInk(p)
		end)
		return label
	end
	local primary = caption(options.Title, false)
	-- A narrow window can leave room for little more than an ellipsis. Hide the title then.
	local MIN_TITLE = 48
	local function alignTitle()
		local room = drag.AbsoluteSize.X / scale() - inset
		primary.Visible = room >= MIN_TITLE
			or room >= UI.measure(primary.Text, primary.TextSize, Theme.Typography.Body, Vector2.new(10000, 20)).X
	end
	owner:Connect(primary:GetPropertyChangedSignal("Text"), alignTitle)
	owner:Connect(drag:GetPropertyChangedSignal("AbsoluteSize"), alignTitle)
	Reactive.effect(owner, alignTitle)
	if options.Subtitle then
		local subtitle = caption(options.Subtitle, true)
		local subtitleWidth =
			UI.measure(options.Subtitle, subtitle.TextSize, Theme.Typography.Body, Vector2.new(10000, 20)).X
		local function align()
			local width = math.min(
				math.ceil(primary.TextBounds.X / scale()) + 2,
				math.max(0, drag.AbsoluteSize.X / scale() - inset)
			)
			primary.Size = UDim2.new(1, -inset, 0, 20)
			local start = inset + width + 8
			subtitle.Position = UDim2.fromOffset(start, 14)
			subtitle.Visible = drag.AbsoluteSize.X / scale() >= start + subtitleWidth + 2
			subtitle.Size = UDim2.new(1, -start, 0, 20)
		end
		owner:Connect(primary:GetPropertyChangedSignal("TextBounds"), align)
		owner:Connect(drag:GetPropertyChangedSignal("AbsoluteSize"), align)
		Reactive.effect(owner, align)
	end

	local isTouch = UI.isTouchOnly()
	local capW = 46
	local capH = Layout.Header
	local closeCorner: UICorner? = nil
	local function control(
		name: string,
		position: UDim2,
		destructive: boolean?,
		floating: boolean?
	): (TextButton, () -> boolean)
		local button = create(owner, "TextButton", header, function(b: TextButton)
			b.Name = name
			b.AutoButtonColor = false
			b.BackgroundTransparency = 1
			b.BorderSizePixel = 0
			b.Size = if floating then UDim2.fromOffset(40, if isTouch then 40 else 36) else UDim2.fromOffset(capW, capH)
			b.Position = position
			b.Font = Theme.Typography.Body
			b.TextSize = 16
			b.Text = ""
		end)
		if floating then
			UI.corner(owner, button, Theme.Radius.Control)
		elseif destructive then
			local c = UI.corner(owner, button, Theme.Radius.Surface)
			closeCorner = c
			c.TopLeftRadius = UDim.new(0, 0)
			c.BottomLeftRadius = UDim.new(0, 0)
			c.BottomRightRadius = UDim.new(0, 0)
		end
		local over, pressed = false, false
		local lastPalette: typeof(Theme.Dark)? = nil
		local function isHot()
			return destructive == true and (over or pressed)
		end
		local function update(snap: boolean?)
			local p = palette()
			if button.Interactable == false then
				over, pressed = false, false
			end
			local goalColor = if destructive
				then (if pressed then p.ClosePressed elseif over then p.CloseHover else p.SubtleFillHover)
				else (if pressed then p.SubtleFillPressed else p.SubtleFillHover)
			local goalTrans = if over or pressed
				then (if destructive
					then 0
					elseif pressed then p.SubtleFillPressedTransparency
					else p.SubtleFillHoverTransparency)
				else 1
			if accented() and not destructive then
				-- A dark hover wash behind white captions, and vice versa.
				goalColor = if captionInk(p) == Color3.new() then Color3.new(1, 1, 1) else Color3.new()
				goalTrans = if pressed then 0.79 elseif over then 0.87 else 1
			end
			if snap then
				local stop = running[button]
				if stop then
					stop()
					running[button] = nil
				end
				button.BackgroundColor3 = goalColor
				button.BackgroundTransparency = goalTrans
			else
				animate(button, if pressed then motion.Press else motion.Hover, {
					BackgroundTransparency = goalTrans,
					BackgroundColor3 = goalColor,
				})
			end
		end
		bind(function(p)
			local snap = lastPalette ~= nil and lastPalette ~= p
			lastPalette = p
			update(snap or (not over and not pressed))
		end)
		owner:Connect(button.MouseEnter, function()
			over = true
			update()
		end)
		owner:Connect(button.MouseLeave, function()
			over, pressed = false, false
			update()
		end)
		owner:Connect(button.MouseButton1Down, function()
			pressed = true
			update()
		end)
		owner:Connect(button.MouseButton1Up, function()
			pressed = false
			update()
		end)
		return button, isHot
	end
	local capY = if isTouch then 4 else 6
	local topNav = options.NavigationMode == "Top"
	local menu = control("ToggleNavigation", UDim2.fromOffset(4 + backWidth, capY), false, true)
	local backButton: TextButton? = nil
	if options.BackButton then
		backButton = control("NavigateBack", UDim2.fromOffset(4, capY), false, true)
	end
	local minimize = control("Minimize", UDim2.new(1, -capW * 2, 0, 0))
	local maximize = control("Maximize", UDim2.new(1, -capW * 2, 0, 0))
	maximize.Visible = options.Resizable ~= false
	if maximize.Visible then
		minimize.Position = UDim2.new(1, -capW * 3, 0, 0)
	end
	local close, closeHot = control("Close", UDim2.new(1, -capW, 0, 0), true)
	menu.Visible = not topNav
	local footer, setFooter = Reactive.signal(0)
	local status: StatusBar.Handle? = nil
	local clip = frame(shell, "Body")
	clip.Position = UDim2.fromOffset(0, Layout.Header)
	clip.Size = UDim2.new(1, 0, 1, -Layout.Header)
	clip.ClipsDescendants = true
	local body = frame(clip, "BodyLayout")
	local navigation = frame(body, "Navigation")
	navigation.ClipsDescendants = true
	navigation.ZIndex = 4
	local dismissPane = create(owner, "TextButton", body, function(b: TextButton)
		b.Name = "DismissNavigation"
		b.Size = UDim2.fromScale(1, 1)
		b.BackgroundTransparency = 1
		b.Text = ""
		b.AutoButtonColor = false
		b.Selectable = false
		b.Visible = false
		b.ZIndex = 3
	end)
	-- Beside the pane rather than inside it, because the pane clips its items and would cut the shadow.
	local navSurface = frame(body, "PaneSurface")
	local navCorner = UI.corner(owner, navSurface, Theme.Radius.Surface)
	navCorner.TopLeftRadius = UDim.new(0, 0)
	navSurface.ZIndex = 3
	navSurface.BackgroundTransparency = 0
	local navStroke = UI.hairline(owner, navSurface, scale)
	UI.acrylic(owner, navSurface, acrylicAmount)
	local content = frame(body, "Content")
	content.BackgroundTransparency = 0
	content.ClipsDescendants = true
	local contentCorner = UI.corner(owner, content, Theme.Radius.Surface)
	-- The top right and bottom left meet flat edges inside the window.
	contentCorner.TopRightRadius = UDim.new(0, 0)
	contentCorner.BottomLeftRadius = UDim.new(0, 0)
	-- Crisp 1px top & left separator lines plus seamless 8px curved top-left corner arc.
	local contentTopEdge = frame(body, "ContentTopEdge")
	contentTopEdge.BackgroundTransparency = 0
	local contentLeftEdge = frame(body, "ContentLeftEdge")
	contentLeftEdge.BackgroundTransparency = 0
	local contentCornerClip = frame(body, "ContentCornerClip")
	contentCornerClip.ClipsDescendants = true
	local contentCornerArc = frame(contentCornerClip, "Arc")
	contentCornerArc.Size = UDim2.fromOffset(Theme.Radius.Surface * 2, Theme.Radius.Surface * 2)
	UI.corner(owner, contentCornerArc, if UI.hasInnerStroke then Theme.Radius.Surface else Theme.Radius.Surface - 1)
	local contentCornerStroke = UI.hairline(owner, contentCornerArc, scale)
	local grip = frame(shell, "Resize")
	grip.Size = UDim2.fromOffset(32, 32)
	grip.AnchorPoint = Vector2.one
	grip.Position = UDim2.fromScale(1, 1)
	grip.ZIndex = 3
	grip.Active = true
	local gripLines: { Frame } = {}
	for i = 1, 2 do
		local line = frame(grip, "Line")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromOffset(21 + i * 3, 21 + i * 3)
		line.Size = UDim2.fromOffset(15 - i * 5, 1)
		line.Rotation = -45
		line.BackgroundTransparency = 1
		table.insert(gripLines, line)
	end
	owner:Connect(grip.MouseEnter, function()
		for _, line in gripLines do
			animate(line, motion.Hover, { BackgroundTransparency = 0 })
		end
	end)
	owner:Connect(grip.MouseLeave, function()
		for _, line in gripLines do
			animate(line, motion.Hover, { BackgroundTransparency = 1 })
		end
	end)
	bind(function(p)
		UI.paintFlyout(p, navSurface, navStroke)
		-- Keep the tint and page layer independent of camera effects.
		local alpha = amount()
		shell.BackgroundColor3 = p.LayerFillAlt
		shell.BackgroundTransparency = alpha
		content.BackgroundTransparency = alpha * 0.6
		header.BackgroundColor3 = p.AccentBase
		header.BackgroundTransparency = if accented() then 0 else 1
		-- SurfaceStrokeColorDefault, the gray Windows draws around its windows.
		rim.Color = if accented() then p.AccentBase else p.DialogStroke
		rim.Transparency = if accented() then 0 else p.DialogStrokeTransparency
		content.BackgroundColor3 = p.LayerFillDefault
		contentTopEdge.BackgroundColor3 = p.LayerStroke
		contentLeftEdge.BackgroundColor3 = p.LayerStroke
		contentCornerStroke.Color = p.LayerStroke
		for _, line in gripLines do
			line.BackgroundColor3 = p.StrokeStrong
		end
	end)
	local open, expanded = 1, 1
	local layout: () -> ()
	local moveWindow = UI.transition(owner, 1, function(value)
		open = value
		layout()
	end, false, getMotion)
	local movePane = UI.transition(owner, 1, function(value)
		expanded = value
		layout()
	end, false, getMotion)
	local requested = options.Size or Vector2.new(760, 540)
	local origin: Vector2? = nil
	local position, full = Vector2.zero, requested
	local minimized = false
	local maximized = false
	local function placement(): Placement
		local at = origin
		return {
			X = at and at.X,
			Y = at and at.Y,
			Width = requested.X,
			Height = requested.Y,
			Maximized = maximized,
		}
	end
	local appearanceChanged = Nuntiare.new("Snapshot") :: Nuntiare.Signal<Appearance.Settings>
	local placementChanged = Nuntiare.new("Snapshot") :: Nuntiare.Signal<Placement>
	local tabChanged = Nuntiare.new("Snapshot") :: Nuntiare.Signal<Tab.Tab?>
	local destroying = Nuntiare.new("Snapshot") :: Nuntiare.Signal<()>
	owner:Add(appearanceChanged)
	owner:Add(placementChanged)
	owner:Add(tabChanged)
	owner:Add(destroying)
	if options.AppearanceChanged then
		owner:Connect(appearanceChanged, options.AppearanceChanged)
	end
	if options.PlacementChanged then
		owner:Connect(placementChanged, options.PlacementChanged)
	end
	local destroyingFired = false
	local function destroyWindow()
		if destroyingFired or owner:IsDestroyed() then
			return
		end
		destroyingFired = true
		destroying:Fire()
		owner:Destroy()
	end
	local function placed()
		placementChanged:Fire(placement())
	end
	local function updateGlass()
		local enabled = glassEnabled() and acrylicAmount() > 0 and gui.Enabled and not minimized
		if enabled and not owner:Get("glass") then
			Glass.attach(owner:Extend("glass"), shell)
		elseif not enabled then
			owner:RemoveKey("glass")
		end
	end
	Reactive.effect(owner, updateGlass)
	owner:Connect(gui:GetPropertyChangedSignal("Enabled"), updateGlass)
	local collapsed = options.SidebarCollapsed == true
	local compact: boolean? = nil
	local minimal: boolean? = nil
	local resizeEdges: { Frame } = {}
	local paneOpen, setPaneOpen = Reactive.signal(false)
	local inLayout = false
	local search: TitleSearch.Handle? = nil
	layout = function()
		if inLayout then
			return
		end
		inLayout = true
		local size = viewport() / scale()
		if size.X <= 0 or size.Y <= 0 then
			inLayout = false
			return
		end
		local visible: Vector2
		position, full, visible = Layout.fit(size, requested, origin, open, maximized)
		local narrow = not topNav and Layout.isCompact(full)
		local hiddenRail = topNav or full.X < Layout.MinimalWidth
		if compact ~= narrow or hiddenRail ~= minimal then
			minimal = hiddenRail
			collapsed = if compact == nil and options.SidebarCollapsed ~= nil then options.SidebarCollapsed else narrow
			compact = narrow
			movePane(if collapsed then 0 else 1, 0)
		end
		local factor = scale()
		local width = if hiddenRail then 0 elseif narrow then Layout.Rail else Layout.sidebar(full.X, expanded)
		local paneWidth = if narrow
			then math.round(width + (math.min(232, full.X * 0.82) - width) * expanded)
			else width
		local overlay = narrow and expanded > 0
		if not overlay then
			setPaneOpen(false)
		end
		dismissPane.Visible = overlay
		navSurface.Visible = overlay
		navigation.Visible = topNav or paneWidth > 0
		navigation.Active = overlay
		local radius = UDim.new(0, if maximized then 0 else Theme.Radius.Surface)
		shellCorner.CornerRadius = radius
		outlineCorner.CornerRadius = radius
		headerCorner.TopLeftRadius = radius
		headerCorner.TopRightRadius = radius
		-- With a status bar, the page and the pane end above the window's own corners.
		local lower = if footer() > 0 then UDim.new() else radius
		contentCorner.BottomRightRadius = lower
		contentCorner.BottomLeftRadius = if hiddenRail then lower else UDim.new()
		navCorner.BottomLeftRadius = lower
		if closeCorner then
			closeCorner.TopRightRadius = radius
		end
		outline.Visible = not maximized
		shell.Position = Layout.pixels(position, viewport(), factor)
		shell.Size = Layout.pixels(visible, viewport(), factor)
		if search then
			search.layout(full.X)
		end
		clip.Visible = open > 0
		local lowerRadius =
			UDim.new(0, math.clamp(Theme.Radius.Surface - (visible.Y - Layout.Header), 0, Theme.Radius.Surface))
		headerCorner.BottomLeftRadius = if maximized then radius else lowerRadius
		headerCorner.BottomRightRadius = if maximized then radius else lowerRadius
		-- Reveal a fixed layout so minimizing cannot reflow rows or reset scroll.
		body.Size = UDim2.new(1, 0, 0, math.max(0, full.Y - Layout.Header - footer()))
		grip.Visible = options.Resizable ~= false and open == 1 and not minimized and not maximized
		for _, edge in resizeEdges do
			edge.Visible = grip.Visible
		end
		navigation.Size = if topNav then UDim2.new(1, 0, 0, 48) else UDim2.new(0, paneWidth, 1, 0)
		navSurface.Size = navigation.Size
		if overlay then
			setPaneOpen(true)
		end
		local navHeight = if topNav then 48 else 0
		content.Position = UDim2.fromOffset(width, navHeight)
		content.Size = UDim2.new(1, -width, 1, -navHeight)
		local hairline = Theme.StrokeWidth / factor
		local r = if hiddenRail then 0 else Theme.Radius.Surface
		contentCorner.TopLeftRadius = UDim.new(0, r)
		contentLeftEdge.Visible = not hiddenRail
		contentCornerClip.Visible = not hiddenRail
		local bodyH = math.max(1, full.Y - Layout.Header - footer())
		contentTopEdge.Position = UDim2.fromOffset(width + r, navHeight)
		contentTopEdge.Size = UDim2.new(1, -width - r, hairline / bodyH, 0)
		contentLeftEdge.Position = UDim2.fromOffset(width, r)
		contentLeftEdge.Size = UDim2.new(hairline / math.max(1, full.X), 0, 1, -r)
		contentCornerClip.Position = UDim2.fromOffset(width, 0)
		contentCornerClip.Size = UDim2.fromOffset(r, r)
		contentCornerArc.Position = if UI.hasInnerStroke
			then UDim2.fromOffset(0, 0)
			else UDim2.fromScale(hairline / math.max(1, r), hairline / math.max(1, r))
		contentCornerArc.Size = UDim2.fromOffset(r * 2, r * 2)
		for i, line in gripLines do
			line.Size = UDim2.fromScale((15 - i * 5) / 32, math.max(1, hairline) / 32)
		end
		inLayout = false
	end

	type Gesture = { input: InputObject, edge: Vector2?, start: Vector2, pos: Vector2, size: Vector2 }
	local gesture: Gesture? = nil
	local function point(input: InputObject): Vector2
		return Vector2.new(input.Position.X, input.Position.Y)
	end
	local function capture(region: Frame, edge: Vector2?)
		owner:Connect(region.InputBegan, function(input)
			local kind = input.UserInputType
			if
				maximized
				or gesture
				or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch)
			then
				return
			end
			if edge and not grip.Visible then
				return
			end
			gesture = { input = input, edge = edge, start = point(input), pos = position, size = full }
		end)
	end
	capture(drag, nil)
	if options.Resizable ~= false then
		capture(grip, Vector2.one)
		-- Keep all but one pixel outside the client area, clear of caption buttons and scrollbars.
		for _, side in
			{
				Vector2.new(-1, 0),
				Vector2.new(1, 0),
				Vector2.new(0, -1),
				Vector2.new(0, 1),
				Vector2.new(-1, -1),
				Vector2.new(1, -1),
				Vector2.new(-1, 1),
				Vector2.one,
			}
		do
			local zone = frame(shell, "ResizeEdge" .. side.X .. "_" .. side.Y)
			local width = if isTouch then 12 else 6
			zone.Active = true
			zone.ZIndex = 6
			zone.AnchorPoint = Vector2.new(if side.X < 0 then 1 else 0, if side.Y < 0 then 1 else 0)
			zone.Position = UDim2.new(math.max(0, side.X), -side.X, math.max(0, side.Y), -side.Y)
			zone.Size = UDim2.new(
				if side.X == 0 then 1 else 0,
				if side.X == 0 then 0 else width,
				if side.Y == 0 then 1 else 0,
				if side.Y == 0 then 0 else width
			)
			table.insert(resizeEdges, zone)
			capture(zone, side)
		end
	end
	owner:Connect(Input.InputChanged, function(input)
		local g = gesture
		if not g then
			return
		end
		if g.input.UserInputType == Enum.UserInputType.Touch then
			if input ~= g.input then
				return
			end
		elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local delta = (point(input) - g.start) / scale()
		if g.edge then
			origin, requested = Layout.resize(viewport() / scale(), g.pos, g.size, delta, g.edge)
		else
			origin = g.pos + delta
		end
		layout()
		origin = position
	end)
	owner:Connect(Input.InputEnded, function(input: InputObject)
		local g = gesture
		if
			g
			and (
				input == g.input
				or (
					g.input.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseButton1
				)
			)
		then
			gesture = nil
			if g.pos ~= position or g.size ~= full then
				placed()
			end
		end
	end)
	owner:Connect(Input.WindowFocusReleased, function()
		gesture = nil
	end)
	Reactive.effect(owner, layout)
	owner:Connect(safe:GetPropertyChangedSignal("AbsoluteSize"), function()
		gesture = nil
		setViewport(safe.AbsoluteSize)
	end)
	local previewVersion, setPreviewVersion = Reactive.signal(0)
	local ctx: UI.Context = {
		owner = owner,
		preview = function(name: Theme.Name)
			previewVersion()
			local base = Theme.Palettes[name]
			local alpha = if base.IsContrast then 0 else amount()
			return Theme.withMaterial(base, customAccent, alpha), accented(), alpha
		end,
		view = view,
		shell = shell,
		palette = palette,
		scale = scale,
		canUseShortcuts = function()
			return active() and gui.Enabled and not minimized and not paneOpen()
		end,
		tabViews = {},
		motion = getMotion,
		continuousMotion = continuousMotion,
		acrylic = acrylicAmount,
		textRevision = revision,

		sequence = 0,
		stack = Notification.stack(owner, toastView, options.NotificationPosition),
	}
	owner:Connect(Input.InputEnded, function(key)
		if ctx.capturedInput == key then
			ctx.capturedInput = nil
		end
	end)
	local root: UI.Scope = { owner = owner, host = view, ctx = ctx }
	-- Tooltips on a notification belong to its layer. Everything else is shared with the window.
	local toastRoot: UI.Scope = {
		owner = owner,
		host = toastView,
		ctx = setmetatable({ view = toastView }, { __index = ctx, __newindex = ctx }) :: any,
	}
	UI.shadow(root, body, navSurface, Theme.Radius.Surface, 3, nil, nil, nil, nil, function()
		return if paneOpen() then 1 else 0
	end)
	UI.windowShadow(root, shell, function()
		return if isMaximized() then 0 elseif active() then 1 else 0.45
	end)
	for _, capBtn in { menu, minimize, maximize, close } do
		UI.focusRing(root, capBtn, Theme.Radius.Control)
	end
	UI.tooltip(root, menu, function()
		return if collapsed then "Expand navigation" else "Collapse navigation"
	end)
	UI.tooltip(root, minimize, function()
		return if minimized then "Restore" else "Minimize"
	end)
	UI.tooltip(root, maximize, function()
		return if maximized then "Restore down" else "Maximize"
	end)
	UI.tooltip(root, close, "Close")
	if isGlyphWindowIcon then
		UI.glyph(root, drag, options.Icon :: string, 0, 16, function(p)
			return if accented() then captionInk(p) else p.AccentText
		end, 16)
	end
	-- Crisp integer-aligned vector caption glyphs (never drop edges on fractional scaling).
	UI.glyph(root, menu, "menu", 12, 10, captionInk, 16)
	local minBar = UI.frame(root, minimize, "Bar", UDim2.fromOffset(10, 1))
	minBar.AnchorPoint = Vector2.new(0.5, 0.5)
	minBar.Position = UDim2.fromScale(0.5, 0.5)
	minBar.BackgroundTransparency = 0
	local restoreBar = UI.frame(root, minimize, "RestoreBar", UDim2.fromOffset(1, 10))
	restoreBar.AnchorPoint = Vector2.new(0.5, 0.5)
	restoreBar.Position = UDim2.fromScale(0.5, 0.5)
	restoreBar.BackgroundTransparency = 0
	restoreBar.Visible = false
	-- Four explicit solid edges guarantee maximize box never loses top/right borders like UIStroke.
	local sqFrame = UI.frame(root, maximize, "Square", UDim2.fromOffset(10, 10))
	sqFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	sqFrame.Position = UDim2.fromScale(0.5, 0.5)
	local sqEdges: { Frame } = {}
	local function makeEdge(container: Instance, x: number, y: number, w: number, h: number)
		local e = create(owner, "Frame", container, function(f: Frame)
			f.BorderSizePixel = 0
			f.BackgroundTransparency = 0
			f.Position = UDim2.fromOffset(x, y)
			f.Size = UDim2.fromOffset(w, h)
		end)
		table.insert(sqEdges, e)
		return e
	end
	local sqTop = makeEdge(sqFrame, 0, 0, 10, 1)
	local sqBot = makeEdge(sqFrame, 0, 9, 10, 1)
	sqBot.AnchorPoint = Vector2.new(0, 1)
	sqBot.Position = UDim2.fromScale(0, 1)
	local sqLeft = makeEdge(sqFrame, 0, 0, 1, 10)
	local sqRight = makeEdge(sqFrame, 9, 0, 1, 10)
	sqRight.AnchorPoint = Vector2.new(1, 0)
	sqRight.Position = UDim2.fromScale(1, 0)
	local back = UI.frame(root, maximize, "RestoreCorner", UDim2.fromOffset(9, 9))
	back.AnchorPoint = Vector2.new(0.5, 0.5)
	back.Position = UDim2.new(0.5, 1, 0.5, -1)
	back.Visible = false
	local backTop = makeEdge(back, 0, 0, 9, 1)
	local backRight = makeEdge(back, 8, 0, 1, 9)
	backRight.AnchorPoint = Vector2.new(1, 0)
	backRight.Position = UDim2.fromScale(1, 0)
	local closeLines: { Frame } = {}
	for _, angle in { 45, -45 } do
		local bar = UI.frame(root, close, "Path", UDim2.fromScale(13 / capW, 1.35 / capH))
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Rotation = angle
		bar.BackgroundTransparency = 0
		UI.round(root, bar, "Pill")
		table.insert(closeLines, bar)
	end
	local function paintCloseGlyph()
		local p = palette()
		local c = if not closeHot()
			then captionInk(p)
			elseif p.IsContrast then p.TextOnAccent
			else Color3.new(1, 1, 1)
		for _, bar in closeLines do
			bar.BackgroundColor3 = c
		end
	end
	local function layoutCaptionStrokes()
		-- Whole screen pixels: one up to 175%, as Windows draws them. Scale sizes keep a fractional
		-- interface scale from truncating or doubling them.
		local pixels = math.max(1, math.floor(scale() + 0.25))
		local t = Theme.StrokeWidth * pixels / scale()
		local ct = 1.25 * t
		local sqDim = if maximized then 8 else 10
		minBar.Size = UDim2.fromScale(10 / capW, t / capH)
		restoreBar.Size = UDim2.fromScale(t / capW, 10 / capH)
		sqTop.Size = UDim2.new(1, 0, t / sqDim, 0)
		sqBot.Size = UDim2.new(1, 0, t / sqDim, 0)
		sqLeft.Size = UDim2.new(t / sqDim, 0, 1, 0)
		sqRight.Size = UDim2.new(t / sqDim, 0, 1, 0)
		backTop.Size = UDim2.new(1, 0, t / 9, 0)
		backRight.Size = UDim2.new(t / 9, 0, 1, 0)
		for _, bar in closeLines do
			bar.Size = UDim2.fromScale(13 / capW, ct / capH)
		end
	end
	owner:Connect(close.MouseEnter, paintCloseGlyph)
	owner:Connect(close.MouseLeave, paintCloseGlyph)
	owner:Connect(close.MouseButton1Down, paintCloseGlyph)
	owner:Connect(close.MouseButton1Up, paintCloseGlyph)
	bind(function(p)
		minBar.BackgroundColor3 = captionInk(p)
		restoreBar.BackgroundColor3 = captionInk(p)
		for _, e in sqEdges do
			e.BackgroundColor3 = captionInk(p)
		end
		layoutCaptionStrokes()
		paintCloseGlyph()
	end)
	Reactive.effect(owner, layoutCaptionStrokes)
	local function switchMaximized()
		if options.Resizable == false then
			return
		end
		gesture = nil
		maximized = not maximized
		setMaximized(maximized)
		back.Visible = maximized
		sqFrame.Size = if maximized then UDim2.fromOffset(8, 8) else UDim2.fromOffset(10, 10)
		sqFrame.Position = if maximized then UDim2.new(0.5, -1, 0.5, 1) else UDim2.fromScale(0.5, 0.5)
		layoutCaptionStrokes()
		layout()
	end
	local function toggleMaximize()
		switchMaximized()
		placed()
	end
	local lastTitleClick = 0
	local lastTitlePos = Vector2.zero
	local function onDoubleClick(region: Frame)
		owner:Connect(region.InputBegan, function(input)
			if options.Resizable == false or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			local now = os.clock()
			local pos = point(input)
			if now - lastTitleClick <= 0.32 and (pos - lastTitlePos).Magnitude <= 6 then
				lastTitleClick = 0
				toggleMaximize()
			else
				lastTitleClick = now
				lastTitlePos = pos
			end
		end)
	end
	onDoubleClick(drag)
	owner:Connect(maximize.Activated, toggleMaximize)
	local profile = options.Profile
	if profile then
		local avatar = Identity.portrait(root, navigation, 36, profile.Name, profile.Image)
		local name = UI.label(root, navigation, profile.Name, false)
		local detail = UI.label(root, navigation, profile.Detail, true)
		name.FontFace = Theme.Typography.SemiBoldFace
		name.TextSize = Theme.Typography.BodySize
		detail.TextSize = Theme.Typography.CaptionSize
		if topNav then
			UI.tooltip(root, avatar, profile.Name .. " · " .. profile.Detail)
		end
		local function resizeProfile()
			local width = navigation.AbsoluteSize.X / scale()
			if topNav then
				avatar.Position = UDim2.new(1, -44, 0, 6)
				avatar.Visible = true
				name.Visible = false
				detail.Visible = false
				return
			end
			local visible = width >= 140
			local showAvatar = width >= 108
			local avatarSize = 36
			local opacity = math.clamp((width - 108) / 56, 0, 1)
			name.TextTransparency = 1 - opacity
			detail.TextTransparency = 1 - opacity
			avatar.Visible = showAvatar
			avatar.Size = UDim2.fromOffset(avatarSize, avatarSize)
			avatar.Position = UDim2.fromOffset(12, math.round((56 - avatarSize) / 2))
			local left = if showAvatar then 12 + avatarSize + 10 else 12
			name.Position = UDim2.fromOffset(left, 11)
			detail.Position = UDim2.fromOffset(left, 29)
			name.Size = UDim2.new(1, -left - 10, 0, 18)
			detail.Size = name.Size
			name.Visible = visible
			detail.Visible = visible
		end
		owner:Connect(navigation:GetPropertyChangedSignal("AbsoluteSize"), resizeProfile)
		resizeProfile()
	end
	local function setCollapsed(value: boolean)
		if owner:IsDestroyed() or collapsed == value then
			return
		end
		collapsed = value
		movePane(if value then 0 else 1, if value then motion.Control else motion.Slide)
	end
	local function dismissNavigation()
		if compact then
			setCollapsed(true)
		end
	end
	owner:Connect(dismissPane.Activated, dismissNavigation)
	local tabs = Tab.attach(owner, navigation, content, ctx, profile ~= nil, dismissNavigation, topNav, function(tab)
		if not owner:IsDestroyed() then
			tabChanged:Fire(tab)
		end
	end)
	if backButton then
		local button = backButton
		UI.focusRing(root, button, Theme.Radius.Control)
		UI.tooltip(root, button, "Back")
		local arrow = UI.glyph(root, button, "arrowLeft", 12, 10, function(p)
			local ink = captionInk(p)
			return if tabs.canGoBack()
				then ink
				elseif p.IsContrast then (if accented() then ink else p.TextDisabled)
				else ink:Lerp(if accented() then p.AccentBase else p.LayerFillAlt, 0.64)
		end, 16)
		UI.pressShift(root, button, arrow, -2, 0)
		Reactive.effect(owner, function()
			local enabled = tabs.canGoBack()
			button.Interactable = enabled
			button.Selectable = enabled
			if not enabled then
				button.BackgroundTransparency = 1
			end
		end)
		owner:Connect(button.Activated, function()
			tabs.goBack()
		end)
		-- Alt+Left, as in WinUI.
		owner:Connect(Input.InputBegan, function(key, processed)
			if processed or key.KeyCode ~= Enum.KeyCode.Left or ctx.popup or not ctx.canUseShortcuts() then
				return
			end
			if
				(Input:IsKeyDown(Enum.KeyCode.LeftAlt) or Input:IsKeyDown(Enum.KeyCode.RightAlt))
				and not Input:GetFocusedTextBox()
			then
				tabs.goBack()
			end
		end)
	end
	local searchOptions = options.Search
	if searchOptions then
		search = TitleSearch.new(root, {
			header = header,
			drag = drag,
			options = if type(searchOptions) == "table" then searchOptions else {},
			pages = tabs.pages,
			onNavigate = dismissNavigation,
			title = primary,
			leading = leading,
			ink = captionInk,
			backing = function(p)
				return if accented() then p.AccentBase else p.LayerFillAlt
			end,
			inset = inset,
			captions = (if options.Resizable == false then 2 else 3) * capW,
			capture = function(region: Frame)
				capture(region, nil)
				onDoubleClick(region)
			end,
		})
		layout()
	end
	Reactive.effect(owner, function()
		if paneOpen() then
			local keys = owner:Extend("paneKeys")
			UI.trapFocus(keys, ctx, navigation, tabs.getSelectedButton, menu)
			keys:Connect(Input.InputBegan, function(event)
				if event.KeyCode == Enum.KeyCode.Escape and active() and not ctx.popup then
					dismissNavigation()
				end
			end)
		else
			owner:RemoveKey("paneKeys")
		end
	end)
	local function resize(factor: number?)
		gesture = nil
		UI.dismiss(ctx)
		-- Keep a dragged window centered on the same screen point as it zooms.
		if origin and not maximized then
			local nextScale = Layout.scale(viewport(), factor, touchOnly)
			origin = (position + full / 2) * (scale() / nextScale) - full / 2
		end
		setScaleOverride(factor)
	end
	local function snapshot(): Appearance.Settings
		return {
			Theme = themeName,
			Accent = Appearance.encode(customAccent),
			AccentTitleBar = accented(),
			Backdrop = backdrop,
			GlassBlur = glassEnabled(),
			TransparencyEffects = transparency,
			Scale = scaleOverride(),
			Motion = requestedMotion,
			RecentColors = table.clone(recent),
		}
	end
	local function changed()
		appearanceChanged:Fire(snapshot())
	end
	local function refresh()
		mode = requestedMotion or (if prefersReduced then "Reduced" else "Full")
		setContinuousMotion(mode == "Full")
		updateMaterials()
		setPreviewVersion(previewVersion() + 1)
		changed()
	end
	local observing = false
	Appearance.observe(owner, "ReducedMotionEnabled", function(value)
		if prefersReduced == (value == true) then
			return
		end
		prefersReduced = value == true
		if not requestedMotion then
			mode = if prefersReduced then "Reduced" else "Full"
			setContinuousMotion(mode == "Full")
			if observing then
				changed()
			end
		end
	end)
	Appearance.observe(owner, "PreferredTransparency", function(value)
		if type(value) == "number" and preferredAlpha ~= value then
			preferredAlpha = math.clamp(value, 0, 1)
			updateMaterials()
			if observing and transparency == nil then
				changed()
			end
		end
	end)
	-- TextService and the renderer already apply PreferredTextSize.
	Appearance.observe(owner, "PreferredTextSize", function()
		setRevision(revision() + 1)
	end)
	observing = true
	local toggleKey: (Enum.KeyCode | Enum.UserInputType)? = nil
	local window: Window
	window = {
		AppearanceChanged = appearanceChanged,
		PlacementChanged = placementChanged,
		TabChanged = tabChanged,
		Destroying = destroying,
		Notify = function(_self: Window, config: Notification.Options)
			return Notification.new(toastRoot, config)
		end,
		Dialog = function(_self: Window, config: Dialog.Options)
			return Dialog.new(root, config)
		end,
		TeachingTip = function(_self: Window, config: TeachingTip.Options)
			return TeachingTip.new(root, config)
		end,
		MenuFlyout = function(_self: Window, config: Actions.MenuFlyoutOptions)
			return Actions.menuFlyout(root, config)
		end,
		CommandBarFlyout = function(_self: Window, config: CommandBar.FlyoutOptions)
			return CommandBar.flyout(root, config)
		end,
		AddAccelerator = function(_self: Window, chord: string, callback: () -> ())
			assert(string.find(chord, "%S"), "Accelerator requires a key")
			local scope = UI.child(root)
			Shortcuts.bind(scope, chord, callback)
			return {
				Destroy = function(_: unknown)
					scope.owner:Destroy()
				end,
			}
		end,
		Flyout = function(_self: Window, config: FlyoutOptions)
			local pop = UI.popup(root, config.Anchor, config.Width or 280, config.Height or 160)
			local function close()
				pop.owner:Destroy()
			end
			if not pop.owner:IsDestroyed() then
				local ok, problem = pcall(function()
					config.Build(pop.host :: Frame, close)
					local paint = config.Paint
					if paint and not pop.owner:IsDestroyed() then
						UI.paint(pop, function(p)
							paint(pop.host :: Frame, p)
						end)
					end
				end)
				if not ok then
					close()
					error(problem, 2)
				end
			end
			return {
				Destroy = function(_: unknown)
					close()
				end,
			}
		end,
		GoBack = function(_self: Window)
			return tabs.goBack()
		end,
		CanGoBack = function(_self: Window)
			return tabs.canGoBack()
		end,
		AddStatusBar = function(_: Window, o: StatusBar.Options)
			if status then
				status:Destroy()
			end
			setFooter(32)
			local result = StatusBar.new({ owner = owner, ctx = ctx, host = clip }, o, function()
				status = nil
				if not owner:IsDestroyed() then
					setFooter(0)
				end
			end)
			status = result
			return result
		end,
		AddTab = function(_self: Window, config: Tab.Options): Tab.Tab
			return tabs.addTab(config)
		end,
		AddGroup = function(_self: Window, config: Tab.GroupOptions): Tab.Group
			return tabs.addGroup(config)
		end,
		AddHeader = function(_self: Window, title: string): Tab.Header
			return tabs.addHeader(title)
		end,
		AddSeparator = function(_self: Window): Tab.Separator
			return tabs.addSeparator()
		end,
		SelectTab = function(_self: Window, target: number | string | Tab.Tab): boolean
			return tabs.selectTab(target)
		end,
		GetSelectedTab = function(_self: Window): Tab.Tab?
			return tabs.getSelectedTab()
		end,
		Content = content,
		Navigation = navigation,
		GetMotion = getMotion,
		GetAppearance = snapshot,
		GetPalette = function(_)
			return palette()
		end,
		GetTransparencyEffects = function()
			return opacityPreference() > 0
		end,
		ApplyAppearance = function(_, settings: Appearance.Settings)
			if owner:IsDestroyed() then
				return
			end
			local accent, history = Appearance.validate(settings)
			if
				settings.Theme == themeName
				and settings.AccentTitleBar == accented()
				and settings.Backdrop == backdrop
				and (settings.GlassBlur == true) == glassEnabled()
				and settings.TransparencyEffects == transparency
				and settings.Motion == requestedMotion
				and settings.Scale == scaleOverride()
				and Appearance.sameAccent(customAccent, accent)
				and table.concat(recent) == table.concat(history)
			then
				return
			end
			themeName, customAccent, recent = settings.Theme, accent, history
			backdrop, transparency, requestedMotion = settings.Backdrop, settings.TransparencyEffects, settings.Motion
			setGlassEnabled(settings.GlassBlur == true)
			setAccented(settings.AccentTitleBar)
			if scaleOverride() ~= settings.Scale then
				resize(settings.Scale)
			end
			refresh()
		end,
		SetMotion = function(_, nextMode: UI.MotionMode)
			local valid = nextMode == "Full" or nextMode == "Reduced" or nextMode == "Off"
			assert(valid, "Invalid motion mode")
			if owner:IsDestroyed() or requestedMotion == nextMode then
				return
			end
			requestedMotion = nextMode
			refresh()
		end,
		GetScale = scale,
		SetScale = function(_, factor: number?)
			if owner:IsDestroyed() or factor ~= factor or factor == scaleOverride() then
				return
			end
			resize(factor)
			changed()
		end,
		SetTheme = function(_, name: Theme.Name)
			if owner:IsDestroyed() then
				return
			end
			if themeName == name then
				return
			end
			themeName = if Theme.Palettes[name] then name else "Dark"
			refresh()
		end,
		GetTheme = function(): Theme.Name
			return themeName
		end,
		SetAccent = function(_, value: Theme.Accent?)
			if owner:IsDestroyed() then
				return
			end
			local nextAccent = Theme.snapshotAccent(value)
			if Appearance.sameAccent(customAccent, nextAccent) then
				return
			end
			customAccent = nextAccent
			if value then
				local hex = (if type(value) == "table" then value.Accent else value):ToHex()
				local index = table.find(recent, hex)
				if index then
					table.remove(recent, index)
				end
				table.insert(recent, 1, hex)
				if #recent > 6 then
					table.remove(recent)
				end
			end
			refresh()
		end,
		GetAccent = function(_self: Window): Color3
			local selected = customAccent
			return if type(selected) == "table" then selected.Accent else selected or palette().AccentFillDefault
		end,
		SetAccentTitleBar = function(_self: Window, enabled: boolean)
			if not owner:IsDestroyed() and enabled ~= accented() then
				setAccented(enabled)
				changed()
			end
		end,
		GetAccentTitleBar = function(_self: Window)
			return accented()
		end,
		GetResolvedAccent = function(_self: Window): Color3
			return palette().AccentFillDefault
		end,
		SetTitle = function(_self: Window, value: string)
			if not owner:IsDestroyed() then
				primary.Text = value
				if search then
					search.layout(full.X)
				end
			end
		end,
		SetVisible = function(_self: Window, value: boolean)
			if owner:IsDestroyed() then
				return
			end
			if not value then
				dismissNavigation()
				gesture = nil
				UI.dismiss(ctx)
			end
			gui.Enabled = value
			focus(value)
		end,
		IsVisible = function(_self: Window): boolean
			return not owner:IsDestroyed() and gui.Enabled ~= false
		end,
		SetMinimized = function(_self: Window, value: boolean)
			if owner:IsDestroyed() or minimized == value then
				return
			end
			gesture = nil
			UI.dismiss(ctx)
			if value then
				dismissNavigation()
			end
			minimized = value
			updateGlass()
			restoreBar.Visible = value
			minimize.Name = if value then "Restore" else "Minimize"
			grip.Visible = false
			moveWindow(if value then 0 else 1, if value then motion.Control else motion.Slide)
		end,
		SetSidebarCollapsed = function(_self: Window, value: boolean)
			setCollapsed(value)
		end,
		SetToggleKey = function(_self: Window, key: (Enum.KeyCode | Enum.UserInputType)?)
			toggleKey = key
			if key == nil then
				owner:RemoveKey("toggleKey")
			elseif not owner:Get("toggleKey") and not owner:IsDestroyed() then
				owner:Set(
					"toggleKey",
					Input.InputBegan:Connect(function(event, processed)
						-- The key press that records a new toggle key must not also use it.
						if processed or event == ctx.capturedInput or Keybind.identify(event) ~= toggleKey then
							return
						end
						if Input:GetFocusedTextBox() ~= nil or ctx.capture ~= nil then
							return
						end
						window:SetVisible(not window:IsVisible())
					end)
				)
			end
		end,
		GetToggleKey = function(_self: Window)
			return toggleKey
		end,
		SetNotificationPosition = function(_self: Window, value: Notification.Position)
			if not owner:IsDestroyed() then
				ctx.stack.place(value)
			end
		end,
		GetPlacement = function(_self: Window): Placement
			return placement()
		end,
		SetPlacement = function(_self: Window, value: Placement)
			if owner:IsDestroyed() then
				return
			end
			for _, number: any in { value.Width or false, value.Height or false, value.X or 0, value.Y or 0 } :: { any } do
				assert(type(number) == "number" and math.abs(number) < math.huge, "Invalid window placement")
			end
			gesture = nil
			requested = Vector2.new(value.Width, value.Height)
			origin = if value.X and value.Y then Vector2.new(value.X, value.Y) else nil
			if (value.Maximized == true) ~= maximized then
				switchMaximized()
			end
			layout()
		end,
		Destroy = function(_self: Window)
			destroyWindow()
		end,
	}
	owner:Connect(menu.Activated, function()
		window:SetSidebarCollapsed(not collapsed)
	end)
	owner:Connect(minimize.Activated, function()
		window:SetMinimized(not minimized)
	end)
	owner:Connect(close.Activated, function()
		window:Destroy()
	end)
	owner:Connect(gui.Destroying, function()
		-- External removal locks the ScreenGui's Parent during Destroying.
		-- Let that removal finish before the owner releases the same instance.
		task.defer(destroyWindow)
	end)
	window:SetToggleKey(options.ToggleKey)
	gui.Parent = parent
	toastGui.Parent = parent
	setViewport(safe.AbsoluteSize)
	layout()
	return window
end

local function new(options: Options): Window
	local owner = Purgare.new()
	local ok, result = pcall(build, owner, options)
	if not ok then
		owner:Destroy()
		error(result, 2)
	end
	return result
end
return table.freeze({
	new = new,
	count = function(): number
		return windows
	end,
})
