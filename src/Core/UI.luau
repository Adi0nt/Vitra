--!strict
local masks = require(script.Parent.IconMasks)
local Layout = require(script.Parent.WindowLayout)
local Purgare = require(script.Parent.Purgare)
local Premere = require(script.Parent.Premere)
local Motion = require(script.Parent.Motion)
local Theme = require(script.Parent.Theme)
local Reactive = require(script.Parent.Reactive)
local create = Reactive.create
local textService = game:GetService("TextService")
local input = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
type Palette = typeof(Theme.Dark)
type Painter = (Palette) -> ()
export type MotionMode = "Full" | "Reduced" | "Off"
export type Context = {
	owner: Purgare.Purgare?,
	preview: ((Theme.Name) -> (Palette, boolean, number))?,
	acrylic: (boolean | (() -> number))?,
	textRevision: (() -> number)?,
	motion: (() -> MotionMode)?,
	continuousMotion: (() -> boolean)?,
	view: Frame,
	shell: Frame?,
	palette: () -> Palette,
	scale: () -> number,
	canUseShortcuts: () -> boolean,
	tabViews: { Frame },
	popup: Purgare.Purgare?,
	popupAnchor: GuiObject?,
	-- A list that was clicked, not navigated to. It keeps arrow keys without showing focus.
	pointerFocus: GuiObject?,
	capturedInput: InputObject?,
	-- Chords that work anywhere in the window, and the last key an open menu consumed.
	shortcuts: Premere.Router?,
	handledKey: InputObject?,
	capture: (() -> ())?,
	stack: { frame: Frame, place: (any) -> (), from: UDim2, order: number },
	sequence: number,
}
export type DividerEntry = { row: Frame, line: Frame }
-- The scrolling page or splitter pane that a Height = "Fill" control stretches into.
export type Page = { view: GuiObject, list: UIListLayout, inset: () -> number, wide: boolean?, minimum: number? }
export type Tone = "Accent" | "Secondary" | "Info" | "Success" | "Warning" | "Error"
export type RowState = {
	setVisible: (boolean) -> (),
	isVisible: () -> boolean,
	setEnabled: (boolean) -> (),
	isEnabled: () -> boolean,
}
export type Scope = {
	owner: Purgare.Purgare,
	ctx: Context,
	host: GuiObject,
	page: Page?,
	surface: ("Dialog" | "Flyout")?,
	overlay: Frame?,
	resizePopup: ((number, number) -> ())?,
	initialSelection: GuiObject?,
	dividers: { DividerEntry }?,
	-- Each row is its own card, as in Windows Settings, instead of sharing one with dividers.
	cards: boolean?,
	-- How far an expander's surface reaches past its indented rows on the left and right.
	bleed: (() -> (number, number))?,
	-- False while this row, or an expander around it, is disabled.
	enabled: (() -> boolean)?,
	lastRow: RowState?,
	lastControl: Scope?,
	-- The least height a one-line row takes here.
	height: number?,
}
export type Handle = { Destroy: (self: unknown) -> () }
local UI = {}
-- Test actual property writes once. An enum can exist before its property is usable.
local function supports(className:string, configure:(any)->()):boolean
	local ok, probe=pcall(Instance.new,className,nil)
	if not ok then return false end
	local supported = typeof(probe)=="Instance" and pcall(configure,probe)
	probe:Destroy()
	return supported
end
local function shadowProperties(v:any,blur:number,offset:number)
	v.BlurRadius=UDim.new(0,blur)
	v.Offset=UDim2.fromOffset(0,offset)
	v.Spread=UDim2.fromOffset(0,0)
	v.ZIndex=-1
	v.Enabled=true
	v.ShowBehindParent=false
end
local hasNativeShadow=supports("UIShadow",function(v) shadowProperties(v,1,0) end)
local innerStrokeOk=supports("UIStroke",function(v)
	v.BorderStrokePosition=(Enum :: any).BorderStrokePosition.Inner
end)
local function configureConical(g:any)
	g.Type=(Enum :: any).GradientType.Conical
	g.TileMode=(Enum :: any).GradientTileMode.Clamp
	g.Scale=1
end
local function blurProperties(v: any)
	v.Strength = (Enum :: any).UIBlurStrength.Heavy
	v.Color = Color3.new(1, 1, 1)
	v.Transparency = 0
	v.Enabled = true
end
-- The Studio beta can expose the class even when the renderer skips blur.
-- Only enable this experimental treatment when explicitly requested in Studio.
local nativeBlur: boolean? = nil
function UI.acrylic(owner: Purgare.Purgare, panel: GuiObject, amount: (boolean | (() -> number))?)
	if not amount then return end
	local blur: any = nil
	Reactive.effect(owner, function()
		local alpha = if type(amount) == "function" then amount() else 0.065
		if alpha > 0 and nativeBlur == nil then
			nativeBlur = supports("UIBlur", blurProperties) and game:GetService("RunService"):IsStudio()
		end
		if alpha > 0 and nativeBlur and not blur then
			blur = create(owner, "UIBlur", panel, blurProperties)
		end
		if blur then blur.Enabled = alpha > 0 end
		panel.BackgroundTransparency = alpha
	end)
end
UI.hasNativeShadow=hasNativeShadow
UI.hasInnerStroke=innerStrokeOk
UI.hasConicalGradient=supports("UIGradient",configureConical)
UI.configureConical=configureConical
function UI.isTouchOnly(): boolean
	return input.TouchEnabled == true and input.MouseEnabled ~= true
end
-- WinUI controls are 32px tall. Touch-only devices get a 40px target.
function UI.controlHeight(): number
	return Theme.ControlHeight + (if UI.isTouchOnly() then 8 else 0)
end
-- Shared unparented WinUI 3 keyboard/gamepad focus visuals per window context and radius.
type FocusCache = { owner: Purgare.Purgare, rings: { [number | "Pill"]: Frame } }
local sharedFocusRings: { [Context]: FocusCache } = setmetatable({}, { __mode = "k" }) :: any
local function focusVisual(ctx: Context, radius: number | "Pill"): Frame
	local cache = sharedFocusRings[ctx]
	if not cache then
		local ringOwner = if ctx.owner then ctx.owner:Extend() else Purgare.new()
		cache = { owner = ringOwner, rings = {} }
		ringOwner:Add(function()
			if sharedFocusRings[ctx] == cache then
				sharedFocusRings[ctx] = nil
			end
		end)
		ringOwner:AttachToInstance(ctx.view)
		sharedFocusRings[ctx] = cache
	end
	local existing = cache.rings[radius]
	if existing then
		return existing
	end
	local ring = create(cache.owner, "Frame", nil, function(f: Frame)
		f.Name = "FocusVisual"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		-- FocusVisualMargin is -3: one pixel for the inner line, then two for the outer one.
		f.Size = UDim2.new(1, 2, 1, 2)
		f.Position = UDim2.fromOffset(-1, -1)
		f.ZIndex = 99
	end)
	UI.corner(cache.owner, ring, if radius == "Pill" then "Pill" else radius + 1)
	local stroke = create(cache.owner, "UIStroke", ring, function(l: UIStroke)
		l.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end)
	-- A thin line in the opposite color keeps the ring visible on accent fills.
	local inner = create(cache.owner, "Frame", ring, function(f: Frame)
		f.Name = "FocusInner"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Size = UDim2.fromScale(1, 1)
	end)
	UI.corner(cache.owner, inner, if radius == "Pill" then "Pill" else radius + 1)
	local innerStroke = UI.hairline(cache.owner, inner, ctx.scale)
	Reactive.effect(cache.owner, function()
		local p = ctx.palette()
		stroke.Color = p.FocusStroke
		stroke.Thickness = math.max(2, math.round(2 * ctx.scale())) / ctx.scale()
		innerStroke.Color = if p.IsContrast
			then p.LayerFillAlt
			elseif p.IsDark then Color3.new()
			else Color3.new(1, 1, 1)
		innerStroke.Transparency = if p.IsContrast then 0 else 0.3
	end)
	cache.rings[radius] = ring
	return ring
end
function UI.focusRing(s: Scope, target: GuiObject, radius: number | "Pill")
	local ok = pcall(function()
		local ring = focusVisual(s.ctx, radius)
		target.Selectable = true
		target.SelectionImageObject = ring
	end)
	if not ok then
		target.Selectable = true
	end
end
function UI.visibleIn(object: GuiObject, view: Frame): boolean
	local node: Instance? = object
	while node and node ~= view do
		if node:IsA("GuiObject") and (node.Visible == false or node.Interactable == false) then
			return false
		end
		node = node.Parent
	end
	return node == view
end

-- SelectionGroup only constrains navigation once selection is inside the group.
-- Move an existing keyboard/gamepad selection in, without showing rings for mouse users.
function UI.trapFocus(
	owner: Purgare.Purgare,
	ctx: Context,
	group: Frame,
	target: () -> GuiObject?,
	fallback: GuiObject?
)
	local previous = guiService.SelectedObject
	local box = input:GetFocusedTextBox()
	if box and box:IsDescendantOf(ctx.view) and not box:IsDescendantOf(group) then
		box:ReleaseFocus()
	end
	group.SelectionGroup = true
	group.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
	group.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
	group.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
	group.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
	local function redirect()
		if owner:IsDestroyed() or (ctx.popup and ctx.popup ~= owner) then
			return
		end
		local selected = guiService.SelectedObject
		if selected and selected:IsDescendantOf(ctx.view) and not selected:IsDescendantOf(group) then
			guiService.SelectedObject = target()
		end
	end
	owner:Add(function()
		group.SelectionGroup = false
		local selected = guiService.SelectedObject
		if selected and selected:IsDescendantOf(group) then
			local restore = previous and previous.Selectable and UI.visibleIn(previous, ctx.view)
				and not previous:IsDescendantOf(group)
			guiService.SelectedObject = if restore then previous else fallback
		end
	end)
	owner:Connect(guiService:GetPropertyChangedSignal("SelectedObject"), redirect)
	redirect()
end
function UI.child(s: Scope, host: GuiObject?): Scope
	return {
		owner = s.owner:Extend(),
		ctx = s.ctx,
		host = host or s.host,
		surface = s.surface,
		page = s.page,
		enabled = s.enabled,
	}
end
function UI.isEnabled(s: Scope): boolean
	return s.enabled == nil or s.enabled()
end
-- The window's palette, or its disabled brushes inside a disabled row.
function UI.palette(s: Scope): Palette
	local p = s.ctx.palette()
	return if UI.isEnabled(s) then p else Theme.disabled(p)
end
-- A disabled row stops sending pointer events, so hover, press and drag states must end here.
function UI.onDisabled(s: Scope, reset: () -> ())
	local enabled = s.enabled
	if enabled then
		Reactive.effect(s.owner, function()
			if not enabled() then
				reset()
			end
		end)
	end
end
function UI.toneColor(p: Palette, tone: Tone?): Color3
	return if tone == "Accent"
		then p.AccentText
		elseif tone == "Secondary" then p.TextSecondary
		elseif tone == "Info" then p.StatusInfo
		elseif tone == "Success" then p.StatusSuccess
		elseif tone == "Warning" then p.StatusWarning
		elseif tone == "Error" then p.StatusError
		else p.TextPrimary
end
-- GetTextSize only knows the fonts in Enum.Font, so a custom family goes through GetTextBoundsAsync.
-- That one does not yield here, because Vitra:SetFont loads the family first.
local bounds: GetTextBoundsParams? = nil
function UI.measure(text: string, size: number, font: Enum.Font | Font, room: Vector2): Vector2
	local kind = Theme.Typography
	local heavy = font == kind.Heading or (typeof(font) == "Font" and font.Weight.Value >= 600)
	if kind.Custom then
		local params = bounds or Instance.new("GetTextBoundsParams")
		bounds = params
		params.Text = text
		params.Size = size
		params.Font = if heavy then kind.SemiBoldFace else kind.BodyFace
		params.Width = room.X
		local ok, result = pcall(textService.GetTextBoundsAsync, textService, params)
		if ok then
			return result
		end
	end
	return textService:GetTextSize(text, size, if heavy then kind.Heading else kind.Body, room)
end
-- Pass semibold for headings. Bold is the nearest face Enum.Font has, and is never narrower.
function UI.textWidth(text: string, size: number?, semibold: boolean?): number
	return math.ceil(
		UI.measure(
			text,
			size or Theme.Typography.BodySize,
			if semibold then Theme.Typography.Heading else Theme.Typography.Body,
			Vector2.new(10000, 40)
		).X
	)
end
-- Give a row whatever height its page or pane has left. Subtract the row's own
-- measured height from the content so both numbers come from the same layout pass.
function UI.fillHeight(s: Scope, requested: number?, apply: (number) -> ())
	local page = s.page
	local minimum = requested or (if page then page.minimum else nil) or 240
	if not page then
		apply(minimum)
		return
	end
	local view, content = page.view, page.list
	local last = -1
	local function update()
		if s.owner:IsDestroyed() then
			return
		end
		local scale = s.ctx.scale()
		local others = ((content.AbsoluteContentSize or Vector2.zero).Y - s.host.AbsoluteSize.Y) / scale
		local height = math.max(
			minimum,
			math.floor(view.AbsoluteSize.Y / scale - page.inset() - math.max(0, others))
		)
		-- Roblox rounds sizes to whole pixels, so at a fractional scale each result can nudge the
		-- next measurement. Skip growth within one pixel, or the two never agree.
		if height < last or height > last + math.ceil(1 / scale) then
			last = height
			apply(height)
		end
	end
	-- Resizing inside a size event nests every descendant's own size events until
	-- Roblox drops them. Wait for the pass to finish and settle once.
	local queued = false
	local function queue()
		if queued then
			return
		end
		queued = true
		task.defer(function()
			queued = false
			update()
		end)
	end
	Reactive.effect(s.owner, update)
	s.owner:Connect(view:GetPropertyChangedSignal("AbsoluteSize"), queue)
	s.owner:Connect(view:GetPropertyChangedSignal("Visible"), queue)
	s.owner:Connect(content:GetPropertyChangedSignal("AbsoluteContentSize"), queue)
end
function UI.paint(s: Scope, fn: Painter)
	Reactive.effect(s.owner, function()
		fn(UI.palette(s))
	end)
end
function UI.tween(s: Scope, target: Instance)
	local current: Motion.Stop? = nil
	local function cancel()
		if current then
			current()
			current = nil
		end
	end
	s.owner:Add(cancel)
	return function(props: { [string]: any }, duration: number?)
		if s.owner:IsDestroyed() then
			return
		end
		cancel()
		local mode = if s.ctx.motion then s.ctx.motion() else "Full"
		if mode == "Off" or (mode == "Reduced" and (props.Position or props.Size or props.Rotation)) then
			for key, value in props do
				(target :: any)[key] = value
			end
			return
		end
		current = Motion.to(target, props, duration or Theme.Motion.Hover)
	end,
		cancel
end
-- A linear clock lets geometry and opacity share the same interruptible transition.
-- With `linear`, `apply` gets the clock itself and does its own easing.
function UI.transition(
	owner: Purgare.Purgare,
	initial: number,
	apply: (number) -> (),
	symmetric: boolean?,
	motion: (() -> MotionMode)?,
	linear: boolean?
)
	local current: Motion.Stop? = nil
	local value, start, goal = initial, initial, initial
	local function cancel()
		if current then
			current()
			current = nil
		end
	end
	owner:Add(cancel)
	return function(target: number, duration: number, from: number?)
		cancel()
		start, goal = from or value, target
		if duration <= 0 or start == goal or owner:IsDestroyed() or (motion and motion() ~= "Full") then
			start = goal
			value = goal
			apply(value)
			return
		end
		value = start
		apply(start)
		current = Motion.run(duration, function(x)
			local t = if linear
				then x
				elseif not symmetric and goal < start then 1 - Theme.Motion.Enter(1 - x)
				else Theme.Motion.Enter(x)
			value = start + (goal - start) * t
			apply(value)
		end)
	end
end

function UI.frame(s: Scope, parent: Instance, name: string, size: UDim2): Frame
	return create(s.owner, "Frame", parent, function(f: Frame)
		f.Name = name
		f.Size = size
		f.BorderSizePixel = 0
		f.BackgroundTransparency = 1
	end)
end
-- Offsets inherit the canvas UIScale once. Pills follow the smaller axis,
-- including during hover tweens and when a slider fill is shorter than its height.
function UI.corner(owner: Purgare.Purgare, f: GuiObject, radius: number | "Pill"): UICorner
	return create(owner, "UICorner", f, function(c: UICorner)
		c.CornerRadius = if radius == "Pill" then UDim.new(0.5, 0) else UDim.new(0, radius)
	end)
end
function UI.round(s: Scope, f: GuiObject, radius: number | "Pill")
	UI.corner(s.owner, f, radius)
end
function UI.hairline(owner: Purgare.Purgare, f: GuiObject, scale: () -> number): UIStroke
	local line = create(owner, "UIStroke", f, function(l: UIStroke)
		l.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		if innerStrokeOk then
			(l :: any).BorderStrokePosition = (Enum :: any).BorderStrokePosition.Inner
		end
	end)
	Reactive.effect(owner, function()
		line.Thickness = Theme.StrokeWidth / scale()
	end)
	return line
end
function UI.surface(s: Scope, f: GuiObject, radius: number | "Pill"): UIStroke
	UI.round(s, f, radius)
	local line = create(s.owner, "UIStroke", f, function(l: UIStroke)
		l.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		if innerStrokeOk then
			(l :: any).BorderStrokePosition = (Enum :: any).BorderStrokePosition.Inner
		end
	end)
	Reactive.effect(s.owner, function()
		line.Thickness = Theme.StrokeWidth / s.ctx.scale()
		line.Color = UI.palette(s).StrokeDefault
	end)
	f.BackgroundTransparency = 0
	return line
end
-- Opaque fallback for the WinUI acrylic surface. Its stroke is a
-- translucent overlay so it follows the fill rather than the content card.
function UI.paintFlyout(p: Palette, panel: GuiObject, stroke: UIStroke)
	panel.BackgroundColor3 = p.FlyoutFillDefault
	stroke.Color = if p.IsContrast then p.TextPrimary else Color3.new()
	stroke.Transparency = p.FlyoutStrokeTransparency
end
-- WinUI 3 elevation halo for floating surfaces (flyouts, dialogs, toasts).
-- Prefers native UIShadow (full client release); falls back to sibling frames when unavailable.
function UI.shadow(
	s: Scope,
	host: GuiObject,
	panel: GuiObject,
	radius: number,
	baseZ: number?,
	blur: number?,
	offsetY: number?,
	transparencyDark: number?,
	transparencyLight: number?,
	strength: (() -> number)?
)
	if hasNativeShadow then
		local sh: any = create(s.owner, "UIShadow", panel, function(v: any)
			v.Name = "ElevationShadow"
			shadowProperties(v,blur or 16,offsetY or 8)
		end)
		UI.paint(s, function(p)
			sh.Color = p.Shadow
			local alpha = if p.IsDark then (transparencyDark or 0.56) else (transparencyLight or 0.80)
			sh.Transparency = 1 - (1 - alpha) * (if strength then strength() else 1)
		end)
		return
	end
	local z = baseZ or 1
	local outer = create(s.owner, "Frame", host, function(f: Frame)
		f.Name = "ElevationOuter"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ZIndex = z
	end)
	UI.round(s, outer, radius + 1)
	local inner = create(s.owner, "Frame", host, function(f: Frame)
		f.Name = "ElevationSoft"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ZIndex = z
	end)
	UI.round(s, inner, radius + 3)
	local function sync()
		local p = panel.Position or UDim2.new()
		local sz = panel.Size or UDim2.new()
		outer.Position = UDim2.new(p.X.Scale, p.X.Offset - 1, p.Y.Scale, p.Y.Offset + 1)
		outer.Size = UDim2.new(sz.X.Scale, sz.X.Offset + 2, sz.Y.Scale, sz.Y.Offset + 2)
		inner.Position = UDim2.new(p.X.Scale, p.X.Offset - 3, p.Y.Scale, p.Y.Offset + 3)
		inner.Size = UDim2.new(sz.X.Scale, sz.X.Offset + 6, sz.Y.Scale, sz.Y.Offset + 6)
	end
	sync()
	s.owner:Connect(panel:GetPropertyChangedSignal("Position"), sync)
	s.owner:Connect(panel:GetPropertyChangedSignal("Size"), sync)
	UI.paint(s, function(p)
		outer.BackgroundColor3 = p.Shadow
		local opacity = if strength then strength() else 1
		outer.BackgroundTransparency = 1 - (1 - p.ShadowTransparency) * opacity
		inner.BackgroundColor3 = p.Shadow
		inner.BackgroundTransparency = 1 - math.max(0.04, 0.92 - p.ShadowTransparency) * opacity
	end)
end
-- Tooltip visibility and motion are inherited from the label. Avoid sibling
-- shadows here because hidden tooltips would otherwise leave a visible frame.
function UI.tooltipShadow(s: Scope, tip: TextLabel)
	if hasNativeShadow then
		UI.shadow(s, s.ctx.view, tip, Theme.Radius.Control, 1, 8, 2, 0.68, 0.86)
	end
end

-- A nine-slice keeps the blur radius constant as the window resizes when UIShadow is unavailable.
local function shadowMask(): EditableImage?
	local size = Vector2.new(64, 64)
	local image = game:GetService("AssetService"):CreateEditableImage({ Size = size })
	if not image then
		return nil
	end
	local pixels = buffer.create(64 * 64 * 4)
	for y = 0, 63 do
		for x = 0, 63 do
			local dx = math.max(0, math.abs(x - 31.5) - 6)
			local dy = math.max(0, math.abs(y - 31.5) - 6)
			local distance = math.max(0, math.sqrt(dx * dx + dy * dy) - Theme.Radius.Surface)
			local alpha = math.exp(-distance * distance / 90)
			buffer.writeu8(pixels, (y * 64 + x) * 4 + 3, math.round(255 * alpha))
		end
	end
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

function UI.windowShadow(s: Scope, shell: Frame, strength: () -> number)
	if hasNativeShadow then
		UI.shadow(s, s.ctx.view, shell, Theme.Radius.Surface, 1, 28, 8, 0.48, 0.78, strength)
		return
	end
	local ok, image = pcall(shadowMask)
	if not ok or not image then
		UI.shadow(s, s.ctx.view, shell, Theme.Radius.Surface, nil, nil, nil, nil, nil, strength)
		return
	end
	s.owner:Add(function()
		image:Destroy()
	end)
	local shadow = create(s.owner, "ImageLabel", s.ctx.view, function(v: ImageLabel)
		v.Name = "WindowShadow"
		v.BackgroundTransparency = 1
		v.ImageContent = Content.fromObject(image)
		v.ScaleType = Enum.ScaleType.Slice
		v.SliceCenter = Rect.new(31, 31, 33, 33)
		v.ZIndex = 1
	end)
	local function sync()
		shadow.Position = shell.Position + UDim2.fromOffset(-18, -13)
		shadow.Size = shell.Size + UDim2.fromOffset(36, 36)
	end
	sync()
	s.owner:Connect(shell:GetPropertyChangedSignal("Position"), sync)
	s.owner:Connect(shell:GetPropertyChangedSignal("Size"), sync)
	UI.paint(s, function(p)
		shadow.ImageTransparency = 1 - (1 - p.ShadowTransparency) * strength()
	end)
end

function UI.list(s: Scope, parent: GuiObject, gap: number)
	return create(s.owner, "UIListLayout", parent, function(l: UIListLayout)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Padding = UDim.new(0, gap)
	end)
end
function UI.label(s: Scope, parent: GuiObject, value: string, muted: boolean, name: string?): TextLabel
	local label = create(s.owner, "TextLabel", parent, function(l: TextLabel)
		l.Name = name or "Label"
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 0, 20)
		l.Text = value
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Font = Theme.Typography.Body
		l.FontFace = Theme.Typography.BodyFace
		l.TextSize = if muted then Theme.Typography.CaptionSize else Theme.Typography.BodySize
		l.TextTruncate = Enum.TextTruncate.AtEnd
	end)
	-- Effects have no guaranteed order. Once another painter has set the ink, a theme change
	-- must not put the default back over it.
	local applied: Color3? = nil
	UI.paint(s, function(p)
		if applied and label.TextColor3 ~= applied then
			return
		end
		label.TextColor3 = if muted then p.TextSecondary else p.TextPrimary
		applied = label.TextColor3
	end)
	return label
end
function UI.wrap(l: TextLabel)
	l.TextTruncate = Enum.TextTruncate.None
	l.TextWrapped = true
	l.AutomaticSize = Enum.AutomaticSize.Y
	-- A window resize can pass through a near-zero width. Roblox then keeps the
	-- one-character-per-line wrap after the width returns, so reflow on width change.
	local lastWidth = l.AbsoluteSize.X
	l:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local width = l.AbsoluteSize.X
		if width ~= lastWidth then
			l.TextWrapped = false
			l.TextWrapped = true
		end
		lastWidth = width
	end)
end
function UI.padText(s: Scope, object: GuiObject, left: number, right: number)
	create(s.owner, "UIPadding", object, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, left)
		p.PaddingRight = UDim.new(0, right)
	end)
end
-- WinUI elevation brushes transition over the first or last three pixels
-- of a control, 32px tall unless given. Cache the sequences across all buttons.
local function elevation(lightEdge: boolean, edgeAlpha: number, faceAlpha: number, accent: boolean, size: number?)
	local height = size or 32
	local edge = if lightEdge then Color3.new(1, 1, 1) else Color3.new()
	local face = if accent then Color3.new(1, 1, 1) else edge
	local function opacity(alpha: number)
		return 1 - alpha / 255
	end
	return {
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, edge),
			ColorSequenceKeypoint.new(1 / height, edge),
			ColorSequenceKeypoint.new(3 / height, face),
			ColorSequenceKeypoint.new(1, face),
		}),
		transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, opacity(edgeAlpha)),
			NumberSequenceKeypoint.new(1 / height, opacity(edgeAlpha)),
			NumberSequenceKeypoint.new(3 / height, opacity(faceAlpha)),
			NumberSequenceKeypoint.new(1, opacity(faceAlpha)),
		}),
	}
end
local darkControl = elevation(true, 0x18, 0x12, false)
local lightControl = elevation(false, 0x29, 0x0F, false)
local darkAccent = elevation(false, 0x23, 0x14, true)
local lightAccent = elevation(false, 0x66, 0x14, true)
local THUMB_SIZE = 22
local darkThumb = elevation(true, 0x18, 0x12, false, THUMB_SIZE)
local lightThumb = elevation(false, 0x29, 0x0F, false, THUMB_SIZE)

-- WinUI's slider thumb: a solid disc with an elevation border, and an accent dot inside.
function UI.sliderThumb(s: Scope, parent: GuiObject, name: string): (Frame, Frame)
	local thumb = UI.frame(s, parent, name, UDim2.fromOffset(THUMB_SIZE, THUMB_SIZE))
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.ZIndex = 2
	thumb.BackgroundTransparency = 0
	UI.round(s, thumb, "Pill")
	local stroke = UI.hairline(s.owner, thumb, s.ctx.scale)
	local edge = create(s.owner, "UIGradient", stroke, function(g: UIGradient)
		g.Name = "ThumbEdge"
	end)
	UI.paint(s, function(p)
		thumb.BackgroundColor3 = p.ControlSolid
		edge.Enabled = not p.IsContrast
		if p.IsContrast then
			stroke.Color = p.StrokeDefault
			return
		end
		local brush = if p.IsDark then darkThumb else lightThumb
		stroke.Color = Color3.new(1, 1, 1)
		edge.Rotation = if p.IsDark then 90 else -90
		edge.Color = brush.color
		edge.Transparency = brush.transparency
	end)
	local dot = UI.frame(s, thumb, "Dot", UDim2.fromOffset(10, 10))
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.BackgroundTransparency = 0
	UI.round(s, dot, "Pill")
	return thumb, dot
end
-- The accent a slider's dot and filled track take under the pointer and while dragged.
export type SliderState = "Rest" | "Hover" | "Pressed"
function UI.sliderAccent(p: Palette, state: SliderState): Color3
	return if state == "Pressed"
		then p.AccentFillPressed
		elseif state == "Hover" then p.AccentFillHover
		else p.AccentFillDefault
end

function UI.button(
	s: Scope,
	parent: GuiObject,
	text: string,
	accent: boolean,
	padLeft: number?,
	padRight: number?,
	borderOverride: ((Palette) -> Color3?)?,
	checked: (() -> boolean)?,
	-- Quiets the label while false. The button still works, so the label has to stay readable.
	active: (() -> boolean)?
): TextButton
	local b = create(s.owner, "TextButton", parent, function(v: TextButton)
		v.Name = text
		v.AutoButtonColor = false
		v.Text = text
		v.Font = Theme.Typography.Body
		v.FontFace = Theme.Typography.BodyFace
		v.TextSize = Theme.Typography.BodySize
		v.Size = UDim2.new(1, 0, 0, Theme.ControlHeight)
		v.BorderSizePixel = 0
		v.TextTruncate = Enum.TextTruncate.AtEnd
	end)
	UI.padText(s, b, padLeft or 8, padRight or 8)
	UI.round(s, b, Theme.Radius.Control)
	UI.focusRing(s, b, Theme.Radius.Control)
	local stroke = UI.hairline(s.owner, b, s.ctx.scale)
	local edge = create(s.owner, "UIGradient", stroke, function(g: UIGradient)
		g.Name = "ButtonEdge"
	end)
	local animate, cancelAnimate = UI.tween(s, b)
	local hover, down = false, false
	local lastPalette: Palette? = nil
	UI.onDisabled(s, function()
		hover, down = false, false
	end)
	local function update(p: Palette, snap: boolean?)
		local disabled = b.Interactable == false or not UI.isEnabled(s)
		local filled = accent or (checked ~= nil and checked())
		local highlighted = filled and not disabled
		local color = if disabled
			then (if filled then p.AccentFillDisabled else p.ControlFillDisabled)
			elseif s.surface then Theme.buttonFill(p, if s.surface == "Dialog" then p.LayerFillAlt else p.FlyoutFillDefault, highlighted, hover, down)
			elseif highlighted then (if down then p.AccentFillPressed elseif hover then p.AccentFillHover else p.AccentFillDefault)
			else (if down then p.ControlFillPressed elseif hover then p.ControlFillHover else p.ControlFillDefault)
		b.TextColor3 = if disabled
			then (if filled then p.TextOnAccentDisabled else p.TextDisabled)
			elseif highlighted then (if down then p.TextOnAccentSecondary else p.TextOnAccent)
			elseif down or (active and not active()) then p.TextSecondary
			elseif p.IsContrast then p.StrokeStrong
			else p.TextPrimary
		b.TextTransparency = 0
		local customBorder = if borderOverride then borderOverride(p) else nil
		edge.Enabled = not p.IsContrast and not disabled and not down and customBorder == nil
		if edge.Enabled then
			local brush = if highlighted then (if p.IsDark then darkAccent else lightAccent)
				else (if p.IsDark then darkControl else lightControl)
			edge.Rotation = if p.IsDark and not highlighted then 90 else -90
			edge.Color = brush.color
			edge.Transparency = brush.transparency
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Transparency = 0
		else
			stroke.Color = customBorder or p.StrokeDefault
			stroke.Transparency = if highlighted or (filled and not p.IsContrast) then 1 else 0
		end
		if snap then
			cancelAnimate()
			b.BackgroundColor3 = color
		else
			animate({ BackgroundColor3 = color }, if down then Theme.Motion.Press else Theme.Motion.Hover)
		end
	end
	UI.paint(s, function(p)
		local snap = lastPalette ~= nil and lastPalette ~= p
		lastPalette = p
		update(p, snap or (not hover and not down))
	end)
	s.owner:Connect(b:GetPropertyChangedSignal("Interactable"), function()
		if b.Interactable == false then
			hover, down = false, false
		end
		update(UI.palette(s), true)
	end)
	s.owner:Connect(b.MouseEnter, function()
		if b.Interactable == false then return end
		hover = true
		update(UI.palette(s))
	end)
	s.owner:Connect(b.MouseLeave, function()
		if b.Interactable == false then return end
		hover, down = false, false
		update(UI.palette(s))
	end)
	s.owner:Connect(b.MouseButton1Down, function()
		if b.Interactable == false then return end
		down = true
		update(UI.palette(s))
	end)
	s.owner:Connect(b.MouseButton1Up, function()
		if b.Interactable == false then return end
		down = false
		update(UI.palette(s))
	end)
	return b
end
-- Subtle ghost icon button (no border box), used for toast close & compact actions.
-- The second result keeps the button selected. As in WinUI, a selected item rests on the
-- hover fill and steps back to the lighter pressed fill under the pointer.
function UI.ghostButton(
	s: Scope,
	parent: GuiObject,
	name: string,
	size: UDim2,
	destructive: boolean?
): (TextButton, (active: boolean, snap: boolean?) -> ())
	local b = create(s.owner, "TextButton", parent, function(v: TextButton)
		v.Name = name
		v.AutoButtonColor = false
		v.Text = ""
		v.BackgroundTransparency = 1
		v.Size = size
		v.BorderSizePixel = 0
	end)
	UI.round(s, b, Theme.Radius.Control)
	UI.focusRing(s, b, Theme.Radius.Control)
	local animate, cancelAnimate = UI.tween(s, b)
	local hover, down, selected = false, false, false
	UI.onDisabled(s, function()
		hover, down = false, false
	end)
	local function update(p: Palette, snap: boolean?)
		local tertiary = if selected then hover and not down else down
		local goalColor = if destructive
			then (if down then p.ClosePressed else p.CloseHover)
			else (if tertiary then p.SubtleFillPressed else p.SubtleFillHover)
		local goalTrans = if hover or down or selected
			then (if destructive
				then 0
				elseif tertiary then p.SubtleFillPressedTransparency
				else p.SubtleFillHoverTransparency)
			else 1
		if snap then
			cancelAnimate()
			b.BackgroundColor3 = goalColor
			b.BackgroundTransparency = goalTrans
		else
			animate(
				{ BackgroundColor3 = goalColor, BackgroundTransparency = goalTrans },
				if down then Theme.Motion.Press else Theme.Motion.Hover
			)
		end
	end
	UI.paint(s, function(p)
		update(p, true)
	end)
	s.owner:Connect(b.MouseEnter, function()
		hover = true
		update(UI.palette(s))
	end)
	s.owner:Connect(b.MouseLeave, function()
		hover, down = false, false
		update(UI.palette(s))
	end)
	s.owner:Connect(b.MouseButton1Down, function()
		down = true
		update(UI.palette(s))
	end)
	s.owner:Connect(b.MouseButton1Up, function()
		down = false
		update(UI.palette(s))
	end)
	return b, function(active: boolean, snap: boolean?)
		if selected ~= active then
			selected = active
			update(UI.palette(s), snap)
		end
	end
end
-- Hover and press as signals, for content that changes color with its button.
function UI.pointer(s: Scope, b: GuiButton): (() -> boolean, () -> boolean)
	local hover, setHover = Reactive.signal(false)
	local down, setDown = Reactive.signal(false)
	s.owner:Connect(b.MouseEnter, function()
		setHover(true)
	end)
	s.owner:Connect(b.MouseLeave, function()
		setHover(false)
		setDown(false)
	end)
	s.owner:Connect(b.MouseButton1Down, function()
		setDown(true)
	end)
	s.owner:Connect(b.MouseButton1Up, function()
		setDown(false)
	end)
	UI.onDisabled(s, function()
		setHover(false)
		setDown(false)
	end)
	return hover, down
end
-- A hit area without a fill. WinUI check boxes, selector items and breadcrumbs only recolor their content.
function UI.plainButton(s: Scope, parent: GuiObject, name: string, size: UDim2): TextButton
	local b = create(s.owner, "TextButton", parent, function(v: TextButton)
		v.Name = name
		v.AutoButtonColor = false
		v.Text = ""
		v.BackgroundTransparency = 1
		v.Size = size
		v.BorderSizePixel = 0
	end)
	UI.round(s, b, Theme.Radius.Control)
	UI.focusRing(s, b, Theme.Radius.Control)
	return b
end
-- The 20px box shared by check boxes and multiple selection lists.
function UI.checkBox(
	s: Scope,
	parent: GuiObject,
	name: string,
	radius: number,
	checked: () -> boolean,
	hover: () -> boolean,
	down: () -> boolean
): Frame
	local box = UI.frame(s, parent, name, UDim2.fromOffset(20, 20))
	box.BackgroundTransparency = 0
	UI.round(s, box, radius)
	local border = UI.hairline(s.owner, box, s.ctx.scale)
	-- WinUI draws the mark from left to right, which a widening clip does as well.
	local clip = UI.frame(s, box, "CheckClip", UDim2.fromOffset(12, 12))
	clip.Position = UDim2.fromOffset(4, 4)
	clip.ClipsDescendants = true
	local mark = UI.glyph(s, clip, "check", 0, 0, function(p)
		return if down() then p.TextOnAccentSecondary else p.TextOnAccent
	end, 12)
	mark.Name = "CheckGlyph"
	local draw = UI.transition(s.owner, 1, function(t)
		clip.Size = UDim2.fromOffset(math.round(12 * t), 12)
	end, true, s.ctx.motion)
	local was = checked()
	UI.paint(s, function(p)
		local on = checked()
		if on ~= was then
			was = on
			-- Only for a click. A recycled row or a value set from code shows the mark at once.
			if on and hover() then
				draw(1, Theme.Motion.Control, 0)
			else
				draw(1, 0)
			end
		end
		box.BackgroundColor3 = if on
			then (if down() then p.AccentFillPressed elseif hover() then p.AccentFillHover else p.AccentFillDefault)
			else (if down() then p.ControlAltPressed elseif hover() then p.ControlAltHover else p.ControlAlt)
		border.Color = if on
			then box.BackgroundColor3
			elseif down() then p.StrokeStrongDisabled
			else p.StrokeStrong
		mark.Visible = on
	end)
	return box
end
-- WinUI's animated icons lean the way they point while their button is held.
function UI.pressShift(s: Scope, button: GuiButton, icon: GuiObject, x: number, y: number)
	local rest = icon.Position
	local move = UI.tween(s, icon)
	local function to(offset: UDim2)
		move({ Position = rest + offset }, Theme.Motion.Control)
	end
	s.owner:Connect(button.MouseButton1Down, function()
		to(UDim2.fromOffset(x, y))
	end)
	s.owner:Connect(button.MouseButton1Up, function()
		to(UDim2.new())
	end)
	s.owner:Connect(button.MouseLeave, function()
		to(UDim2.new())
	end)
end
-- The chevron dips and does not flip when the list opens.
function UI.pressChevron(s: Scope, button: GuiButton, chevron: GuiObject)
	UI.pressShift(s, button, chevron, 0, 2)
end
-- The solid 8px caret on WinUI's pagers and calendars. It shrinks to 87.5% while held.
function UI.caret(s: Scope, button: GuiButton, name: string, ink: (Palette) -> Color3): Frame
	local glyph = UI.glyph(s, button, name, 0, 0, ink, 8)
	glyph.AnchorPoint = Vector2.new(0.5, 0.5)
	glyph.Position = UDim2.fromScale(0.5, 0.5)
	local function resize(size: number)
		glyph.Size = UDim2.fromOffset(size, size)
	end
	s.owner:Connect(button.MouseButton1Down, function()
		resize(7)
	end)
	s.owner:Connect(button.MouseButton1Up, function()
		resize(8)
	end)
	s.owner:Connect(button.MouseLeave, function()
		resize(8)
	end)
	return glyph
end
export type CommandButton = {
	button: TextButton,
	width: number,
	isEnabled: () -> boolean,
	setEnabled: (boolean) -> (),
	isChecked: () -> boolean,
	setChecked: (boolean) -> (),
}
-- WinUI AppBarButton: a borderless command that can be disabled or stay checked.
function UI.commandButton(
	s: Scope,
	parent: GuiObject,
	name: string,
	title: string,
	icon: string?,
	iconOnly: boolean?,
	initial: { Disabled: boolean?, Checked: boolean?, Tooltip: string? }
): CommandButton
	local hasIcon = icon ~= nil and icon ~= ""
	local compact = hasIcon and iconOnly == true
	local textSize = Theme.Typography.CaptionSize
	local width = if compact then 36 else (if hasIcon then 30 else 10) + UI.textWidth(title, textSize) + 12
	local enabled, writeEnabled = Reactive.signal(initial.Disabled ~= true)
	local checked, writeChecked = Reactive.signal(initial.Checked == true)
	local button = UI.ghostButton(s, parent, name, UDim2.fromOffset(width, 36))
	local hover, down = UI.pointer(s, button)
	-- The accent plate covers the subtle fill, so it carries its own hover and press colors.
	local plate = UI.frame(s, button, "CheckedPlate", UDim2.fromScale(1, 1))
	plate.BackgroundTransparency = 0
	UI.round(s, plate, Theme.Radius.Control)
	local function ink(p: Palette): Color3
		if not enabled() then
			return if checked() then p.TextOnAccentDisabled else p.TextDisabled
		elseif checked() then
			return if down() then p.TextOnAccentSecondary else p.TextOnAccent
		end
		return if down() then p.TextSecondary else p.TextPrimary
	end
	UI.icon(s, button, icon, if compact then 10 else 8, 10, ink, 16)
	local label: TextLabel? = nil
	if not compact then
		local text = UI.label(s, button, title, false)
		text.TextSize = textSize
		text.Position = UDim2.fromOffset(if hasIcon then 30 else 10, 0)
		text.Size = UDim2.new(1, if hasIcon then -38 else -20, 1, 0)
		label = text
	end
	UI.paint(s, function(p)
		plate.BackgroundColor3 = if not enabled()
			then p.AccentFillDisabled
			elseif down() then p.AccentFillPressed
			elseif hover() then p.AccentFillHover
			else p.AccentFillDefault
		plate.Visible = checked()
		if label then
			label.TextColor3 = ink(p)
		end
		button.Interactable = enabled()
		button.Selectable = enabled()
		if not enabled() then
			button.BackgroundTransparency = 1
		end
	end)
	local tip = initial.Tooltip or (if compact then title else nil)
	if tip then
		UI.tooltip(s, button, tip)
	end
	return {
		button = button,
		width = width,
		isEnabled = enabled,
		setEnabled = writeEnabled,
		isChecked = checked,
		setChecked = writeChecked,
	}
end
-- The strong lower edge of a text control. WinUI draws it as part of the border, so it runs the
-- full width and bends with the corners. A strip that clips a rounded rectangle does the same.
function UI.underline(s: Scope, shell: Frame): (Palette, boolean, boolean, boolean?) -> ()
	local strip = UI.frame(s, shell, "Focus", UDim2.new())
	strip.AnchorPoint = Vector2.new(0, 1)
	strip.Position = UDim2.fromScale(0, 1)
	strip.ClipsDescendants = true
	local edge = UI.frame(s, strip, "FocusEdge", UDim2.new(1, 0, 0, Theme.Radius.Control * 4))
	edge.AnchorPoint = Vector2.new(0, 1)
	edge.Position = UDim2.fromScale(0, 1)
	edge.BackgroundTransparency = 0
	UI.round(s, edge, Theme.Radius.Control)
	local grow, stopGrow = UI.tween(s, strip)
	local tint, stopTint = UI.tween(s, edge)
	local thick = false
	-- An offset would round to one or two pixels depending on where the row lands at a fractional
	-- scale, so the height is a share of the field instead.
	local function thickness(): UDim2
		local scale = s.ctx.scale()
		local height = if shell.AbsoluteSize.Y > 0 then shell.AbsoluteSize.Y else Theme.ControlHeight * scale
		local pixels = if thick then math.max(2, math.round(2 * scale)) else Theme.StrokeWidth
		return UDim2.fromScale(1, pixels / height)
	end
	s.owner:Connect(shell:GetPropertyChangedSignal("AbsoluteSize"), function()
		stopGrow()
		strip.Size = thickness()
	end)
	return function(p: Palette, focused: boolean, visible: boolean, snap: boolean?)
		strip.Visible = visible
		thick = focused
		local color = if focused then (if p.IsContrast then p.FocusStroke else p.AccentFillDefault) else p.StrokeStrong
		local size = thickness()
		if snap then
			stopGrow()
			stopTint()
			strip.Size = size
			edge.BackgroundColor3 = color
		else
			grow({ Size = size }, Theme.Motion.Control)
			tint({ BackgroundColor3 = color }, Theme.Motion.Control)
		end
	end
end
-- WinUI 3 TextBox wrapped in an unpadded Frame, so the lower edge
-- follows the 4px corners without UIPadding offset hacks.
function UI.field(
	s: Scope,
	parent: GuiObject,
	placeholder: string,
	leftPad: number?,
	clearable: boolean?,
	numberName: string?,
	trailingIcon: string?,
	-- The surface behind the field, when it is not a card.
	backing: ((Palette) -> Color3)?,
	-- Reports whether the setting is in use. The value of an unused one is dimmed.
	active: (() -> boolean)?
): (TextBox, Frame)
	local shell = UI.frame(s, parent, "Field", UDim2.new(1, 0, 0, Theme.ControlHeight))
	local stroke = UI.surface(s, shell, Theme.Radius.Control)
	local box = create(s.owner, "TextBox", shell, function(b: TextBox)
		b.Name = numberName or "Input"
		b.BackgroundTransparency = 1
		b.Text = ""
		b.PlaceholderText = placeholder
		b.ClearTextOnFocus = false
		b.Font = Theme.Typography.Body
		b.FontFace = Theme.Typography.BodyFace
		b.TextSize = Theme.Typography.BodySize
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Size = UDim2.fromScale(1, 1)
		b.BorderSizePixel = 0
		b.ClipsDescendants = true
	end)
	UI.padText(s, box, leftPad or 11, if numberName then 3 else 7)
	-- AutoSuggestBox keeps its query icon in a 32px column at the end.
	local reserved = if trailingIcon then 32 else 0
	if trailingIcon then
		local icon = UI.glyph(s, shell, trailingIcon, 0, 0, function(p)
			return p.TextSecondary
		end, 12)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.new(1, -17, 0.5, 0)
		icon.ZIndex = 2
		box.Size = UDim2.new(1, -reserved, 1, 0)
	end
	local underline = UI.underline(s, shell)
	local tint, cancelTint = UI.tween(s, shell)
	local focused, hover = false, false
	UI.onDisabled(s, function()
		hover = false
	end)
	local clear: TextButton? = nil
	local function showClear()
		if clear then
			local visible = box.Text ~= "" and (focused or hover or input.TouchEnabled == true)
			clear.Visible = visible
			box.Size = UDim2.new(1, -reserved - (if visible then 30 else 0), 1, 0)
		end
	end
	if clearable then
		local button = UI.ghostButton(s, shell, "ClearText", UDim2.fromOffset(26, 24))
		button.AnchorPoint = Vector2.new(1, 0.5)
		button.Position = UDim2.new(1, -4 - reserved, 0.5, 0)
		button.ZIndex = 2
		UI.glyph(s, button, "close", 7, 6, function(p)
			return p.TextSecondary
		end, 12)
		UI.tooltip(s, button, "Clear")
		clear = button
		s.owner:Connect(box:GetPropertyChangedSignal("Text"), showClear)
		s.owner:Connect(button.Activated, function()
			box.Text = ""
			box:CaptureFocus()
		end)
	end
	local function paintFocus(p: Palette, snap: boolean?)
		showClear()
		local disabled = box.Interactable == false or not UI.isEnabled(s)
		local visible = numberName == nil or focused or hover
		if numberName then
			shell.BackgroundTransparency = if visible then 0 else 1
			stroke.Enabled = visible
		end
		box.TextColor3 = if disabled
			then p.TextDisabled
			elseif visible then p.TextPrimary
			elseif active and not active() then p.TextDisabled
			else p.TextSecondary
		box.PlaceholderColor3 = if disabled then p.TextDisabled else p.TextSecondary
		local fill = if disabled
			then p.ControlFillDisabled
			elseif focused then p.ControlFillFocused
			elseif backing then Theme.buttonFill(p, backing(p), false, hover, false)
			elseif hover then p.ControlFillHover
			else p.ControlFillDefault
		if snap then
			cancelTint()
			shell.BackgroundColor3 = fill
		else
			tint({ BackgroundColor3 = fill }, Theme.Motion.Hover)
		end
		underline(p, focused, visible and not disabled, snap)
	end
	s.owner:Connect(shell.MouseEnter, function()
		hover = true
		paintFocus(UI.palette(s))
	end)
	s.owner:Connect(shell.MouseLeave, function()
		hover = false
		paintFocus(UI.palette(s))
	end)
	s.owner:Connect(box.Focused, function()
		focused = true
		paintFocus(UI.palette(s))
	end)
	s.owner:Connect(box.FocusLost, function()
		focused = false
		paintFocus(UI.palette(s))
	end)
	s.owner:Connect(box:GetPropertyChangedSignal("Interactable"), function()
		paintFocus(UI.palette(s), true)
	end)
	UI.paint(s, function(p)
		paintFocus(p, true)
	end)
	return box, shell
end
-- Typed values go through the same setter as a drag. Keep partial input
-- local until focus leaves so a minus sign or decimal point can be entered.
function UI.sliderNumber(
	s: Scope,
	host: GuiObject,
	name: string,
	digits: number,
	read: () -> number,
	commit: (number) -> (),
	active: (() -> boolean)?
): Frame
	local box, shell = UI.field(s, host, "", 3, false, name, nil, nil, active)
	box.TextXAlignment = Enum.TextXAlignment.Center
	box.TextSize = Theme.Typography.CaptionSize
	local fmt = "%." .. digits .. "f"
	local function refresh()
		box.Text = string.format(fmt, read())
	end
	Reactive.effect(s.owner, refresh)
	s.owner:Connect(box.Focused, function()
		box.CursorPosition = #box.Text + 1
		box.SelectionStart = 1
		-- On mouse click, Roblox resets SelectionStart after Focused fires.
		task.defer(function()
			if not s.owner:IsDestroyed() and box:IsFocused() then
				box.CursorPosition = #box.Text + 1
				box.SelectionStart = 1
			end
		end)
	end)
	s.owner:Connect(box.FocusLost, function(_, key)
		if s.owner:IsDestroyed() then return end
		local n = tonumber(box.Text)
		if n and math.abs(n) < math.huge and not (key and key.KeyCode == Enum.KeyCode.Escape) then
			commit(n)
		end
		if not s.owner:IsDestroyed() then refresh() end
	end)
	return shell
end

-- One small alpha mask per live symbol, shared across windows and themes.
local images: { [string]: { image: EditableImage, count: number } } = {}
local editableUnavailable = false
-- Glyphs made from another mask. Rotated objects ignore clipping in scrolling panes, so "up"
-- is a flipped copy of "down". The bold marks stay legible on a 16px status disc.
local variants: { [string]: { from: string, bold: boolean? } } = {
	checkBold = { from = "check", bold = true },
	closeBold = { from = "close", bold = true },
	up = { from = "down" },
	caretUp = { from = "caretDown" },
}
-- The outlined chevrons stand in where masks are unavailable.
local caretFallbacks: { [string]: string } = {
	caretUp = "up",
	caretDown = "down",
	caretLeft = "chevronLeft",
	caretRight = "chevronRight",
}
local function decode(mask: string, variant: { from: string, bold: boolean? }?): EditableImage?
	local pixels = buffer.create(40 * 40 * 4)
	buffer.fill(pixels, 0, 255)
	local offset = 3
	for i = 1, #mask, 2 do
		local run = assert(tonumber(mask:sub(i, i + 1), 16))
		for _ = 0, math.floor(run / 16) do
			buffer.writeu8(pixels, offset, (run % 16) * 17)
			offset += 4
		end
	end
	if variant then
		local source = pixels
		pixels = buffer.create(40 * 40 * 4)
		for y = 0, 39 do
			buffer.copy(pixels, y * 160, source, (if variant.bold then y else 39 - y) * 160, 160)
		end
		if variant.bold then
			-- Spread each pixel to its neighbors, which adds a twentieth of the icon to every stroke.
			for y = 1, 38 do
				for x = 1, 38 do
					local at = (y * 40 + x) * 4 + 3
					buffer.writeu8(
						pixels,
						at,
						math.max(
							buffer.readu8(source, at),
							buffer.readu8(source, at - 4),
							buffer.readu8(source, at + 4),
							buffer.readu8(source, at - 160),
							buffer.readu8(source, at + 160)
						)
					)
				end
			end
		end
	end
	local size = Vector2.new(40, 40)
	local image = game:GetService("AssetService"):CreateEditableImage({ Size = size })
	if image then
		image:WritePixelsBuffer(Vector2.zero, size, pixels)
	end
	return image
end

local iconAliases: { [string]: string } = {
	user = "person",
	earth = "globe",
	world = "globe",
}
local function resolveGlyphName(name: string): string
	local key = name:match("^vitra:(.+)$") or name
	return iconAliases[key] or key
end

function UI.filledGlyph(name: string): string?
	local key = resolveGlyphName(name) .. "Filled"
	return if masks[key] then key else nil
end

function UI.isGlyphName(name: string): boolean
	local key = resolveGlyphName(name)
	return masks[key] ~= nil
		or variants[key] ~= nil
		or key == "infoMark"
		or key == "warningMark"
		or key == "star"
		or key == "starFilled"
		or key == "bug"
		or key == "sword"
		or key == "wind"
end

function UI.isImageIcon(icon: string): boolean
	return icon:sub(1, 13) == "rbxassetid://"
		or icon:sub(1, 11) == "rbxthumb://"
		or icon:sub(1, 11) == "rbxasset://"
		or icon:sub(1, 7) == "http://"
		or icon:sub(1, 8) == "https://"
end

-- Fluent System icons keep a margin inside their 20px grid. The Segoe Fluent Icons font that
-- WinUI measures fills its em, so a 16px WinUI icon has the ink of a 20px mask.
local inkScale: { [string]: number } = {
	add = 1.08,
	caretDown = 1.75,
	caretLeft = 1.75,
	caretRight = 1.75,
	caretUp = 1.75,
	check = 0.96,
	checkBold = 0.96,
	checkFilled = 0.96,
	chevronLeft = 1.15,
	chevronRight = 1.15,
	close = 1.15,
	closeBold = 1.15,
	down = 1.1,
	eye = 1.21,
	eyeOff = 1.21,
	info = 1.17,
	infoMark = 1,
	more = 1.2,
	search = 1.17,
	settings = 1.18,
	settingsFilled = 1.18,
	up = 1.1,
	warningMark = 1,
}
local function fluent(s: Scope, root: Frame, name: string, color: ((Palette) -> Color3)?): boolean
	if editableUnavailable then
		return false
	end
	local variant = variants[name]
	local mask = masks[if variant then variant.from else name]
	if not mask then
		return false
	end
	local entry = images[name]
	if not entry then
		local ok, image = pcall(decode, mask, variant)
		if not ok or not image then
			editableUnavailable = true
			return false
		end
		entry = { image = image, count = 0 }
		images[name] = entry
	end
	entry.count += 1
	s.owner:Add(function()
		entry.count -= 1
		if entry.count == 0 then
			images[name] = nil
			entry.image:Destroy()
		end
	end)
	local icon = create(s.owner, "ImageLabel", root, function(label: ImageLabel)
		label.Name = "FluentIcon"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.ScaleType = Enum.ScaleType.Fit
		label.ImageContent = Content.fromObject(entry.image)
	end)
	UI.paint(s, function(p)
		icon.ImageColor3 = if color then color(p) else p.TextPrimary
	end)
	return true
end

-- Monochrome Fluent-style vector glyphs on a 20px grid. A single effect
-- repaints every stroke/fill inside each glyph to avoid per-segment scopes.
-- Horizontal/vertical segments avoid half-pixel centering so lines never drop
-- out on fractional scaling or mobile viewports.
function UI.glyph(
	s: Scope,
	parent: GuiObject,
	name: string,
	x: number,
	y: number,
	colorOverride: ((Palette) -> Color3)?,
	sizePx: number?
): Frame
	name = resolveGlyphName(name)
	local size = sizePx or 20
	local glyph = UI.frame(s, parent, "Glyph", UDim2.fromOffset(size, size))
	glyph.Position = UDim2.fromOffset(x, y)
	-- Grow by whole pixels on each side so the ink stays centered and crisp.
	local dim = size + 2 * math.round(size * ((inkScale[name] or 1.25) - 1) / 2)
	local k = dim / 20
	local root = UI.frame(s, glyph, "Ink", UDim2.fromScale(dim / size, dim / size))
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	if fluent(s, root, name, colorOverride) then
		return glyph
	end
	if name ~= "starFilled" then
		name = name:gsub("Filled$", "")
	end
	name = caretFallbacks[name] or name
	if name == "star" or name == "starFilled" then
		local fallback = UI.label(s, root, utf8.char(if name == "star" then 0x2606 else 0x2605), false)
		fallback.TextSize = dim
		fallback.Size = UDim2.fromScale(1, 1)
		fallback.TextXAlignment = Enum.TextXAlignment.Center
		if colorOverride then
			UI.paint(s, function(p)
				fallback.TextColor3 = colorOverride(p)
			end)
		end
		return glyph
	end
	local strokes: { UIStroke } = {}
	local fills: { Frame } = {}
	local strokeThickness = math.max(1.25, 1.35 * k)
	local function box(px: number, py: number, w: number, h: number, r: number | "Pill")
		local f = UI.frame(s, root, "Outline", UDim2.fromOffset(math.round(w * k), math.round(h * k)))
		f.Position = UDim2.fromOffset(math.round(px * k), math.round(py * k))
		UI.round(s, f, if r == "Pill" then "Pill" else math.max(1, math.round(r * k)))
		local stroke = create(s.owner, "UIStroke", f, function(l: UIStroke)
			l.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			l.Thickness = strokeThickness
		end)
		table.insert(strokes, stroke)
		return f
	end
	local function solid(px: number, py: number, w: number, h: number, r: number | "Pill")
		local f =
			UI.frame(s, root, "Fill", UDim2.fromOffset(math.max(1, math.round(w * k)), math.max(1, math.round(h * k))))
		f.Position = UDim2.fromOffset(math.round(px * k), math.round(py * k))
		f.BackgroundTransparency = 0
		UI.round(s, f, if r == "Pill" then "Pill" else r * k)
		table.insert(fills, f)
		return f
	end
	local function hline(x1: number, x2: number, py: number, t: number?)
		local thickness = math.max(1.25, (t or 1.4) * k)
		local f = UI.frame(s, root, "Path", UDim2.new((x2 - x1) / 20, 0, thickness / dim, 0))
		f.Position = UDim2.fromScale(x1 / 20, py / 20)
		f.BackgroundTransparency = 0
		UI.round(s, f, "Pill")
		table.insert(fills, f)
		return f
	end
	local function vline(px: number, y1: number, y2: number, t: number?)
		local thickness = math.max(1.25, (t or 1.4) * k)
		local f = UI.frame(s, root, "Path", UDim2.new(thickness / dim, 0, (y2 - y1) / 20, 0))
		f.Position = UDim2.fromScale(px / 20, y1 / 20)
		f.BackgroundTransparency = 0
		UI.round(s, f, "Pill")
		table.insert(fills, f)
		return f
	end
	local function line(x1: number, y1: number, x2: number, y2: number, t: number?)
		local dx, dy = (x2 - x1) * k, (y2 - y1) * k
		local thickness = math.max(1.25, (t or 1.4) * k)
		local len = math.sqrt(dx * dx + dy * dy) + thickness * 0.4
		local f = UI.frame(s, root, "Path", UDim2.fromScale(len / dim, thickness / dim))
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale((x1 + x2) * 0.5 / 20, (y1 + y2) * 0.5 / 20)
		f.Rotation = math.deg(math.atan2(dy, dx))
		f.BackgroundTransparency = 0
		UI.round(s, f, "Pill")
		table.insert(fills, f)
		return f
	end
	if name == "calendar" then
		box(2, 4, 16, 14, 2)
		hline(2, 18, 8)
		vline(6, 2, 6)
		vline(14, 2, 6)
	elseif name == "clock" then
		box(2, 2, 16, 16, "Pill")
		line(10, 5, 10, 10)
		line(10, 10, 14, 12)
	elseif name == "settings" then
		box(4, 4, 12, 12, "Pill")
		box(8, 8, 4, 4, "Pill")
		for i = 0, 7 do
			local angle = i * math.pi / 4
			local dx, dy = math.cos(angle), math.sin(angle)
			line(10 + dx * 6, 10 + dy * 6, 10 + dx * 8.5, 10 + dy * 8.5, 2.5)
		end
	elseif name == "person" then
		box(6, 2, 8, 8, "Pill")
		box(3, 12, 14, 7, 4)
	elseif name == "edit" then
		line(4, 14, 14, 4, 1.3)
		line(14, 4, 17, 7, 1.3)
		line(17, 7, 7, 17, 1.3)
		line(7, 17, 3, 18, 1.3)
		line(3, 18, 4, 14, 1.3)
		line(12, 6, 15, 9, 1.2)
	elseif name == "people" then
		box(3, 2, 7, 7, "Pill")
		box(1, 11, 11, 6, 3)
		box(12, 4, 5, 5, "Pill")
		box(13, 11, 5, 5, 2)
	elseif name == "music" then
		solid(1, 13, 6, 5, "Pill")
		solid(12, 11, 6, 5, "Pill")
		vline(5.5, 5, 15)
		vline(16.5, 3, 13)
		line(6, 5, 17, 3, 2)
	elseif name == "volume" then
		hline(2, 5, 7)
		hline(2, 5, 12)
		vline(2, 7, 13)
		line(5, 7.5, 10, 3.5)
		line(5, 12.5, 10, 16.5)
		line(10, 3.5, 10, 16.5)
		for _, radius in { 4, 7 } do
			local wx, wy = 11 + radius * 0.8, 10 - radius * 0.6
			for step = -1, 2 do
				local angle = step * 0.322
				local nx, ny = 11 + radius * math.cos(angle), 10 + radius * math.sin(angle)
				line(wx, wy, nx, ny)
				wx, wy = nx, ny
			end
		end
	elseif name == "globe" then
		box(2, 2, 16, 16, "Pill")
		box(6.5, 2, 7, 16, "Pill")
		hline(2, 18, 9.5, 1.3)
	elseif name == "keyboard" then
		box(1.5, 4, 17, 12, 2)
		for row = 0, 1 do
			for col = 0, 4 do
				solid(3.5 + col * 3, 6 + row * 3, 1.5, 1.5, 0.5)
			end
		end
		hline(6, 14, 12.5)
	elseif name == "brush" then
		line(7, 11, 15, 2)
		line(15, 2, 18, 5)
		line(18, 5, 9, 13)
		line(7, 11, 9, 13)
		line(11, 7, 13, 9)
		line(7, 11, 4, 12)
		line(4, 12, 2, 18)
		line(2, 18, 8, 16)
		line(8, 16, 9, 13)
	elseif name == "bell" then
		line(3, 14, 5, 11)
		line(5, 11, 5, 7)
		line(5, 7, 6.5, 4)
		line(6.5, 4, 10, 2.5)
		line(10, 2.5, 13.5, 4)
		line(13.5, 4, 15, 7)
		line(15, 7, 15, 11)
		line(15, 11, 17, 14)
		line(3, 14, 17, 14)
		line(8, 17, 10, 18)
		line(10, 18, 12, 17)
	elseif name == "monitor" then
		box(1.5, 3, 17, 11, 2)
		vline(10 - (math.max(1.25, 1.5 * k) / k) * 0.5, 14, 17, 1.5)
		hline(6, 14, 17, 1.5)
	elseif name == "down" then
		line(5, 8, 10, 13, 1.5)
		line(10, 13, 15, 8, 1.5)
	elseif name == "up" then
		line(5, 13, 10, 8, 1.5)
		line(10, 8, 15, 13, 1.5)
	elseif name == "chevronRight" then
		line(8, 5, 13, 10, 1.5)
		line(13, 10, 8, 15, 1.5)
	elseif name == "chevronLeft" then
		line(12, 5, 7, 10, 1.5)
		line(7, 10, 12, 15, 1.5)
	elseif name == "more" then
		solid(3, 8.5, 3, 3, "Pill")
		solid(8.5, 8.5, 3, 3, "Pill")
		solid(14, 8.5, 3, 3, "Pill")
	elseif name == "lightbulb" then
		box(5, 2, 10, 10, "Pill")
		hline(7, 13, 14)
		hline(8, 12, 17)
	elseif name == "grid" then
		box(3, 3, 6, 6, 1)
		box(11, 3, 6, 6, 1)
		box(3, 11, 6, 6, 1)
		box(11, 11, 6, 6, 1)
	elseif name == "list" then
		solid(3, 4.5, 2.5, 2.5, "Pill")
		solid(3, 9, 2.5, 2.5, "Pill")
		solid(3, 13.5, 2.5, 2.5, "Pill")
		hline(8, 17, 5)
		hline(8, 17, 9.5)
		hline(8, 17, 14)
	elseif name == "eye" then
		box(2, 6, 16, 8, "Pill")
		solid(8, 8, 4, 4, "Pill")
	elseif name == "eyeOff" then
		box(2, 6, 16, 8, "Pill")
		solid(8, 8, 4, 4, "Pill")
		line(3, 17, 17, 3, 1.5)
	elseif name == "search" then
		box(3, 3, 11, 11, "Pill")
		line(12.5, 12.5, 17.5, 17.5, 1.6)
	elseif name == "check" then
		line(4.5, 10.5, 8.5, 14.5, 1.9)
		line(8.5, 14.5, 16, 6, 1.9)
	elseif name == "close" or name == "closeBold" then
		local weight = if name == "close" then 1.4 else 2.4
		line(5, 5, 15, 15, weight)
		line(15, 5, 5, 15, weight)
	elseif name == "minimize" then
		hline(5, 15, 10, 1.4)
	elseif name == "infoMark" or name == "warningMark" then
		-- The exclamation mark is the letter turned upside down.
		local flip = name == "warningMark"
		local dot = UI.frame(s, root, "Fill", UDim2.fromScale(2.2 / 20, 2.2 / 20))
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, (if flip then 14.4 else 5.6) / 20)
		dot.BackgroundTransparency = 0
		UI.round(s, dot, "Pill")
		table.insert(fills, dot)
		local stem = UI.frame(s, root, "Path", UDim2.fromScale(math.max(1.25, 2 * k) / dim, 6.4 / 20))
		stem.AnchorPoint = Vector2.new(0.5, 0)
		stem.Position = UDim2.fromScale(0.5, (if flip then 4.8 else 8.8) / 20)
		stem.BackgroundTransparency = 0
		UI.round(s, stem, "Pill")
		table.insert(fills, stem)
	elseif name == "warning" then
		line(10, 2, 1.5, 17, 1.8)
		line(1.5, 17, 18.5, 17, 1.8)
		line(18.5, 17, 10, 2, 1.8)
		solid(9, 7, 2, 5, "Pill")
		solid(9, 13, 2, 2, "Pill")
	elseif name == "menu" then
		hline(3, 17, 4.5, 1.6)
		hline(3, 17, 9.5, 1.6)
		hline(3, 17, 14.5, 1.6)
	elseif name == "bug" then
		box(5.5, 6.5, 9, 10.5, "Pill")
		box(7.5, 3, 5, 4, "Pill")
		hline(2, 5.5, 9.5, 1.3)
		hline(14.5, 18, 9.5, 1.3)
		hline(2, 5.5, 13.5, 1.3)
		hline(14.5, 18, 13.5, 1.3)
		vline(9.3, 8.5, 16, 1.2)
	elseif name == "sword" then
		line(15.5, 3.5, 6.5, 12.5, 1.6)
		line(13.5, 3.5, 16.5, 3.5, 1.5)
		line(16.5, 3.5, 16.5, 6.5, 1.5)
		line(5, 10.5, 9.5, 15, 1.6)
		line(3.5, 16.5, 7, 13, 1.8)
	elseif name == "wind" then
		hline(2, 14, 6.5, 1.5)
		box(12.5, 3.5, 4, 4, "Pill")
		hline(2, 17, 10.5, 1.5)
		hline(2, 12, 14.5, 1.5)
		box(10.5, 13.5, 4, 4, "Pill")
	else
		box(2, 2, 16, 16, "Pill")
		solid(9, 6, 2, 2, "Pill")
		vline(9, 9.5, 14.5, 1.8)
	end
	UI.paint(s, function(p)
		local color = if colorOverride then colorOverride(p) else p.TextPrimary
		for _, st in strokes do
			st.Color = color
		end
		for _, fl in fills do
			fl.BackgroundColor3 = color
		end
	end)
	return glyph
end
-- Unified icon helper supporting built-in Fluent names, "vitra:<name>", and image URLs.
function UI.icon(
	s: Scope,
	parent: GuiObject,
	icon: string?,
	x: number,
	y: number,
	colorOverride: ((Palette) -> Color3)?,
	sizePx: number?
): GuiObject?
	if not icon or icon == "" then
		return nil
	end
	if icon:sub(1, 6) == "vitra:" then
		return UI.glyph(s, parent, icon:sub(7), x, y, colorOverride, sizePx)
	end
	if UI.isImageIcon(icon) then
		local dim = sizePx or 18
		local image = create(s.owner, "ImageLabel", parent, function(i: ImageLabel)
			i.Name = "Icon"
			i.BackgroundTransparency = 1
			i.Position = UDim2.fromOffset(x, y)
			i.Size = UDim2.fromOffset(dim, dim)
			i.ScaleType = Enum.ScaleType.Fit
			i.Image = icon
		end)
		UI.paint(s, function(p)
			image.ImageColor3 = if colorOverride then colorOverride(p) else p.TextPrimary
		end)
		return image
	end
	return UI.glyph(s, parent, icon, x, y, colorOverride, sizePx)
end
-- Keep persistent selection separate from the ghost button's transient input states.
function UI.rowSelection(s: Scope, row: TextButton, select: (boolean, boolean?) -> ())
	local plate = UI.frame(s, row, "AlternatingRow", UDim2.fromScale(1, 1))
	UI.round(s, plate, Theme.Radius.Control)
	local mark = UI.frame(s, row, "Indicator", UDim2.fromOffset(3, 16))
	mark.AnchorPoint = Vector2.new(0, 0.5)
	mark.Position = UDim2.fromScale(0, 0.5)
	mark.BackgroundTransparency = 0
	mark.Visible = false
	UI.round(s, mark, "Pill")
	local stretch, stopStretch = UI.tween(s, mark)
	local function press(down: boolean)
		if mark.Visible then
			stretch({ Size = UDim2.fromOffset(3, if down then 10 else 16) }, Theme.Motion.Press)
		end
	end
	s.owner:Connect(row.MouseButton1Down, function() press(true) end)
	s.owner:Connect(row.MouseButton1Up, function() press(false) end)
	s.owner:Connect(row.MouseLeave, function() press(false) end)
	return function(active: boolean, alternating: boolean, snap: boolean)
		local p = UI.palette(s)
		plate.BackgroundColor3 = p.SubtleFillPressed
		plate.BackgroundTransparency = if alternating and not active then p.SubtleFillPressedTransparency else 1
		mark.BackgroundColor3 = p.AccentFillDefault
		select(active, snap)
		if snap then
			stopStretch()
			mark.Size = UDim2.fromOffset(3, 16)
		elseif active and not mark.Visible then
			mark.Size = UDim2.fromOffset(3, 8)
			stretch({ Size = UDim2.fromOffset(3, 16) }, Theme.Motion.Control)
		end
		mark.Visible = active
	end
end
-- Align separators with the content gutter and keep them one screen pixel
-- thick even when a row wraps or an expander changes height.
-- Runs from edge to edge of the card, like the top border of a SettingsExpander item.
function UI.cardDivider(s: Scope, row: Frame, name: string, bleed: (() -> (number, number))?): Frame
	local line = UI.frame(s, row, name, UDim2.new(1, 0, 0, 0))
	line.BackgroundTransparency = 0
	UI.paint(s, function(p)
		line.BackgroundColor3 = p.Divider
	end)
	local lastH, lastLeft, lastRight = -1, -1, -1
	local function thickness()
		local h = row.AbsoluteSize.Y
		local left, right = 0, 0
		if bleed then
			left, right = bleed()
		end
		if h > 0 and (h ~= lastH or left ~= lastLeft or right ~= lastRight) then
			lastH, lastLeft, lastRight = h, left, right
			line.Position = UDim2.fromOffset(-left, 0)
			line.Size = UDim2.new(1, left + right, Theme.StrokeWidth / h, 0)
		end
	end
	Reactive.effect(s.owner, thickness)
	s.owner:Connect(row:GetPropertyChangedSignal("AbsoluteSize"), thickness)
	return line
end

-- Where a row puts its 20px icon and the text beside it. A narrow row uses less of its width.
function UI.columns(width: number, icon: boolean): (number, number)
	if width < 350 then
		return 16, if icon then 52 else 16
	end
	return 18, if icon then 58 else 16
end
-- WinUI SettingsCard: a 4px corner, a hairline and the card fill.
function UI.card(s: Scope, row: Frame)
	UI.round(s, row, Theme.Radius.Control)
	row.BackgroundTransparency = 0
	-- Keep the outline above full-width backgrounds inside the row.
	local border = UI.frame(s, row, "CardBorder", UDim2.fromScale(1, 1))
	border.ZIndex = 2
	UI.round(s, border, Theme.Radius.Control)
	local stroke = UI.hairline(s.owner, border, s.ctx.scale)
	UI.paint(s, function(p)
		row.BackgroundColor3 = p.CardFillDefault
		stroke.Color = p.CardStroke
	end)
end
function UI.row(
	parent: Scope,
	title: string,
	height: number,
	icon: string?,
	description: string?,
	inlineControl: boolean?,
	inlineWidth: number?,
	-- The row draws its own surface, or none, so it gets no settings card.
	bare: boolean?,
	-- Room for a second control at the right, given the row's width.
	beside: ((number) -> number)?,
	-- The row is the top of a card that something else draws.
	header: boolean?
): Scope
	local s = UI.child(parent)
	local around = parent.enabled
	local ownEnabled, setOwnEnabled = Reactive.signal(true)
	local function enabled(): boolean
		return ownEnabled() and (around == nil or around())
	end
	s.enabled = enabled
	local row = UI.frame(s, parent.host, title, UDim2.new(1, 0, 0, height))
	row.Visible = true
	local isInline = inlineControl == true or height == 56
	if parent.cards and not bare then
		UI.card(s, row)
	end
	local rowMinimum = if header or (parent.cards and not bare) then Theme.Row.Card else Theme.Row.Item
	s.height = rowMinimum
	s.bleed = parent.bleed
	-- Only the group paints its background. A row never overlaps the
	-- outside corners or cuts a notch into the next row.
	local dividers = parent.dividers
	local function refreshDividers()
		if not dividers then
			return
		end
		local seen = false
		for _, entry in dividers do
			if entry.row.Visible ~= false then
				if entry.line.Visible ~= seen then
					entry.line.Visible = seen
				end
				seen = true
			elseif entry.line.Visible then
				entry.line.Visible = false
			end
		end
	end
	if dividers then
		local divider = UI.cardDivider(s, row, "Divider", parent.bleed)
		local hasPrior = false
		for i = #dividers, 1, -1 do
			if dividers[i].row.Visible ~= false then
				hasPrior = true
				break
			end
		end
		divider.Visible = hasPrior
		local entry: DividerEntry = { row = row, line = divider }
		table.insert(dividers, entry)
		s.owner:Add(function()
			if parent.owner:IsDestroyed() then
				return
			end
			local i = table.find(dividers, entry)
			if i then
				table.remove(dividers, i)
			end
			refreshDividers()
		end)
	end
	if dividers or parent.cards then
		parent.lastRow = {
			setVisible = function(visible: boolean)
				if s.owner:IsDestroyed() or row.Visible == visible then
					return
				end
				if not visible and s.ctx.popupAnchor and s.ctx.popupAnchor:IsDescendantOf(row) then
					UI.dismiss(s.ctx)
				end
				row.Visible = visible
				refreshDividers()
			end,
			isVisible = function(): boolean
				return not s.owner:IsDestroyed() and row.Visible ~= false
			end,
			setEnabled = function(value: boolean)
				if s.owner:IsDestroyed() or ownEnabled() == value then
					return
				end
				if not value then
					if s.ctx.popupAnchor and s.ctx.popupAnchor:IsDescendantOf(row) then
						UI.dismiss(s.ctx)
					end
					local box = input:GetFocusedTextBox()
					if box and box:IsDescendantOf(row) then
						box:ReleaseFocus()
					end
					local selected = guiService.SelectedObject
					if selected and selected:IsDescendantOf(row) then
						guiService.SelectedObject = nil
					end
				end
				-- Roblox applies this to everything inside the row.
				row.Interactable = value
				setOwnEnabled(value)
			end,
			isEnabled = function(): boolean
				return not s.owner:IsDestroyed() and enabled()
			end,
		}
	end
	s.host = row
	parent.lastControl = s
	s.ctx.sequence += 1
	row.LayoutOrder = s.ctx.sequence
	if height > 0 then
		local label = UI.label(s, row, title, false)
		local detail = if description and description ~= "" then UI.label(s, row, description, true) else nil
		local glyph = UI.icon(s, row, icon, 16, 20, nil, 20)
		local lastW, lastScale, lastRowH = -1, -1, -1
		local revision = -1
		local lastLabelW, lastLabelText, lastLabelExtra = -1, "", 0
		local lastMeasureW, lastMeasureText, lastExtra = -1, "", 0
		local function layout()
			local sc = s.ctx.scale()
			local w = row.AbsoluteSize.X / sc
			local nextRevision = if s.ctx.textRevision then s.ctx.textRevision() else 0
			if nextRevision ~= revision then
				revision = nextRevision
				lastW, lastLabelW, lastMeasureW = -1, -1, -1
			end
			local labelText = label.Text
			local detailText = if detail then detail.Text else ""
			if w == lastW and sc == lastScale and labelText == lastLabelText and detailText == lastMeasureText then
				return
			end
			lastW, lastScale = w, sc
			local narrow = w < 350 and not isInline
			local iconX, left = UI.columns(w, glyph ~= nil and w >= 235)
			local below = isInline and inlineWidth == nil and w < 350 and detail ~= nil
			local trailingW = if isInline then (inlineWidth or 104) else math.min(220, math.floor(w * 0.45)) + 32
			local labelOffset = -left - (if narrow then 16 else trailingW) - (if beside then beside(w) else 0)
			local labelWidth = math.max(1, math.floor(w + labelOffset) - 2)
			if labelWidth ~= lastLabelW or labelText ~= lastLabelText then
				local lMeasured =
					UI.measure(labelText, label.TextSize, label.FontFace, Vector2.new(labelWidth, 10000))
				lastLabelExtra = math.max(0, math.ceil(lMeasured.Y) + 2 - 20)
				lastLabelW = labelWidth
				lastLabelText = labelText
			end
			local labelExtra = lastLabelExtra
			if labelExtra > 0 then
				label.TextWrapped = true
				label.TextTruncate = Enum.TextTruncate.None
			else
				label.TextWrapped = false
				label.TextTruncate = Enum.TextTruncate.AtEnd
			end
			label.Size = UDim2.new(1, labelOffset, 0, 20 + labelExtra)
			local extra = 0
			if detail then
				local inset = if below then -32 else labelOffset
				local width = math.max(1, math.floor(w + inset) - 2)
				if width ~= lastMeasureW or detailText ~= lastMeasureText then
					local measured =
						UI.measure(detailText, detail.TextSize, detail.FontFace, Vector2.new(width, 10000))
					lastExtra = math.max(0, math.ceil(measured.Y) + 4 - 20)
					lastMeasureW = width
					lastMeasureText = detailText
				end
				extra = lastExtra
				detail.Size = UDim2.new(1, inset, 0, 20 + extra)
			else
				lastMeasureText = detailText
			end
			local rowH = (
				if narrow
					then (if detail then 98 else 78)
					elseif below then 76
					else math.max(rowMinimum, if detail then 56 else 0)
			) + labelExtra + extra + (if narrow and UI.isTouchOnly() then 6 else 0)
			if glyph then
				glyph.Visible = w >= 235
				glyph.Position =
					UDim2.fromOffset(iconX, if narrow then 11 elseif below then 20 else math.round((rowH - 20) / 2))
			end
			if narrow then
				label.Position = UDim2.fromOffset(left, 10)
				if detail then
					detail.Position = UDim2.fromOffset(left, 30 + labelExtra)
				end
			elseif below then
				label.Position = UDim2.fromOffset(left, 19)
				if detail then
					detail.Position = UDim2.fromOffset(16, 46 + labelExtra)
				end
			elseif detail then
				local blockH = 38 + labelExtra + extra
				local topY = math.max(9, math.round((rowH - blockH) / 2))
				label.Position = UDim2.fromOffset(left, topY)
				detail.Position = UDim2.fromOffset(left, topY + 18 + labelExtra)
			else
				label.Position = UDim2.fromOffset(left, math.round((rowH - (20 + labelExtra)) / 2))
			end
			if rowH ~= lastRowH then
				lastRowH = rowH
				row.Size = UDim2.new(1, 0, 0, rowH)
			end
		end
		if detail then
			detail.TextWrapped = true
			detail.TextTruncate = Enum.TextTruncate.None
		end
		Reactive.effect(s.owner, layout)
		s.owner:Connect(row:GetPropertyChangedSignal("AbsoluteSize"), layout)
	end
	return s
end
-- beside is the room a second control takes at the right. A narrow row keeps that one by the label.
function UI.trailing(
	s: Scope,
	v: GuiObject,
	preferredWidth: ((number, boolean) -> number)?,
	inset: number?,
	beside: ((number) -> number)?
): () -> ()
	local lastW, lastScale, lastRowH = -1, -1, -1
	local function layout()
		local sc = s.ctx.scale()
		local w = s.host.AbsoluteSize.X / sc
		local rowH = s.host.Size.Y.Offset
		if w == lastW and sc == lastScale and rowH == lastRowH then
			return
		end
		lastW, lastScale, lastRowH = w, sc, rowH
		local narrow = w < 350
		local maxW = if narrow then math.max(1, w - 32) else math.min(220, math.floor(w * 0.45))
		local width = if preferredWidth
			then math.clamp(preferredWidth(maxW, narrow), math.min(48, maxW), maxW)
			else maxW
		local controlH = UI.controlHeight()
		v.Size = UDim2.fromOffset(width, controlH)
		v.Position =
			UDim2.new(1, -width - (inset or 16) - (if beside and not narrow then beside(w) else 0), 0, if narrow then math.max(10, rowH - (controlH + 10)) else math.round((rowH - controlH) / 2))
	end
	Reactive.effect(s.owner, layout)
	s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), layout)
	s.owner:Connect(s.host:GetPropertyChangedSignal("Size"), layout)
	return layout
end
-- WinUI hides the indicator until the pointer enters the view or the view scrolls. Reserve the same
-- gutter while the thumb expands so wrapping stays stable. Views that also scroll sideways set both.
function UI.adaptiveScroll(s: Scope, scroll: ScrollingFrame, thin: number, both: boolean?)
	local fade = UI.tween(s, scroll)
	local hot, over = false, false
	local fadeKey = {}
	local function paint(scrolling: boolean)
		fade(
			{
				ScrollBarImageTransparency = if hot
					then 0.05
					elseif over or scrolling then 0.35
					else 1,
			},
			Theme.Motion.Control
		)
	end
	scroll.ScrollBarThickness = thin
	scroll.ScrollBarImageTransparency = 1
	scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
	UI.paint(s, function(p)
		scroll.ScrollBarImageColor3 = p.StrokeStrong
	end)
	s.owner:Connect(scroll.MouseEnter, function()
		over = true
		s.owner:RemoveKey(fadeKey)
		paint(false)
	end)
	s.owner:Connect(scroll.MouseMoved, function(x: number, y: number)
		local distance = scroll.AbsolutePosition.X + scroll.AbsoluteSize.X - x
		local bottom = scroll.AbsolutePosition.Y + scroll.AbsoluteSize.Y - (y or 0)
		local near = (both and bottom >= 0 and bottom <= 10 * s.ctx.scale())
			or distance >= 0 and distance <= 10 * s.ctx.scale()
		if hot == near then
			return
		end
		hot = near
		scroll.ScrollBarThickness = if hot then 7 else thin
		paint(false)
	end)
	s.owner:Connect(scroll.MouseLeave, function()
		over, hot = false, false
		scroll.ScrollBarThickness = thin
		paint(false)
	end)
	s.owner:Connect(scroll:GetPropertyChangedSignal("CanvasPosition"), function()
		if
			over
			or (
				scroll.AbsoluteCanvasSize.Y <= scroll.AbsoluteSize.Y
				and scroll.AbsoluteCanvasSize.X <= scroll.AbsoluteSize.X
			)
		then
			return
		end
		if not s.owner:Get(fadeKey) then
			paint(true)
		end
		s.owner:Set(
			fadeKey,
			task.delay(0.75, function()
				s.owner:DetachKey(fadeKey)
				paint(false)
			end)
		)
	end)
end

function UI.scroll(s: Scope, parent: GuiObject): ScrollingFrame
	local scroll = create(s.owner, "ScrollingFrame", parent, function(f: ScrollingFrame)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Size = UDim2.fromScale(1, 1)
		f.CanvasSize = UDim2.fromOffset(0, 0)
		f.AutomaticCanvasSize = Enum.AutomaticSize.Y
		f.ScrollingDirection = Enum.ScrollingDirection.Y
	end)
	UI.adaptiveScroll(s, scroll, 3)
	UI.list(s, scroll, 4)
	return scroll
end
function UI.dismiss(ctx: Context)
	if ctx.popup then
		ctx.popup:Destroy()
	end
	if ctx.capture then
		ctx.capture()
	end
end
-- WinUI menus open from half their height. The far edge moves away from the anchor and the items
-- slide along with it. Returns the panel's look at 0 (closed) to 1 (open).
function UI.unfold(
	panel: GuiObject,
	inner: GuiObject,
	goal: UDim2,
	full: UDim2,
	size: Vector2,
	pad: number,
	above: boolean?
): (number) -> ()
	return function(t: number)
		local moving = t < 1
		local hidden = math.round(size.Y / 2 * (1 - t))
		panel.ClipsDescendants = moving
		panel.Position = if above and moving then goal + UDim2.fromOffset(0, hidden) else goal
		panel.Size = if moving then UDim2.fromOffset(size.X, size.Y - hidden) else full
		inner.Position = UDim2.fromOffset(pad, if above then pad else pad - hidden)
		inner.Size = if moving
			then UDim2.new(1, -2 * pad, 0, size.Y - 2 * pad)
			else UDim2.new(1, -2 * pad, 1, -2 * pad)
	end
end
function UI.popup(
	parent: Scope,
	anchor: GuiObject?,
	width: number,
	height: number,
	options: {
		pad: number?,
		modal: boolean?,
		alignLeft: boolean?,
		lightDismiss: boolean?,
		escaped: (() -> ())?,
		cover: number?,
		-- Opens like a menu instead of sliding into place.
		unfold: boolean?,
	}?
): Scope
	local ctx = parent.ctx
	local isSameAnchor = anchor ~= nil and ctx.popupAnchor == anchor
	UI.dismiss(ctx)
	local s = UI.child(parent)
	if isSameAnchor then
		s.owner:Destroy()
		return s
	end
	ctx.popup = s.owner
	ctx.popupAnchor = anchor

	s.owner:Add(function()
		if ctx.popup == s.owner then
			ctx.popup = nil
			ctx.popupAnchor = nil
		end
	end)
	local modalHost: Frame = if options and options.modal and ctx.shell then ctx.shell else ctx.view
	-- Host blocker and panel as siblings so clicks/drags on non-button children
	-- (such as ColorPicker sliders) never bubble Activated to the Backdrop button.
	local overlay = UI.frame(s, modalHost, "PopupOverlay", UDim2.fromScale(1, 1))
	overlay.ZIndex = 100
	s.overlay = overlay
	s.surface = if options and options.modal then "Dialog" else "Flyout"
	local blocker = create(s.owner, "TextButton", overlay, function(b: TextButton)
		b.Name = "Backdrop"
		b.Text = ""
		b.Size = UDim2.fromScale(1, 1)
		b.ZIndex = 1
		b.AutoButtonColor = false
		b.Selectable = false
		b.BorderSizePixel = 0
	end)
	if options and options.modal and ctx.shell then
		UI.round(s, blocker, Theme.Radius.Surface)
	end
	local lightDismiss = anchor ~= nil or (options ~= nil and options.lightDismiss == true)
	UI.paint(s, function(p)
		blocker.BackgroundColor3 = p.Scrim
		blocker.BackgroundTransparency = if lightDismiss then 1 else p.ScrimTransparency
	end)
	if not lightDismiss then
		local dim = UI.tween(s, blocker)
		blocker.BackgroundTransparency = 1
		dim({ BackgroundTransparency = ctx.palette().ScrimTransparency }, Theme.Motion.Control)
	end
	if lightDismiss then
		s.owner:Connect(blocker.Activated, function()
			s.owner:Destroy()
		end)
	end
	-- Use a silent TextButton (not Frame) because Frame.Active does not stop
	-- Roblox from firing Activated on the Backdrop TextButton behind the panel.
	local panel = create(s.owner, "TextButton", overlay, function(v: TextButton)
		v.Name = "Flyout"
		v.Text = ""
		v.AutoButtonColor = false
		v.BorderSizePixel = 0
		v.BackgroundTransparency = 0
		v.Size = UDim2.fromOffset(width, height)
		v.Active = true
		v.Selectable = false
		v.ZIndex = 3
	end)
	if options and options.modal then
		UI.shadow(s, overlay, panel, Theme.Radius.Surface, 2, 28, 8, 0.48, 0.76)
	else
		UI.shadow(s, overlay, panel, Theme.Radius.Surface, 2)
	end
	UI.round(s, panel, Theme.Radius.Surface)
	local stroke = UI.hairline(s.owner, panel, ctx.scale)
	UI.paint(s, function(p)
		if options and options.modal then
			panel.BackgroundColor3 = p.DialogFill
			stroke.Color = p.DialogStroke
			stroke.Transparency = p.DialogStrokeTransparency
		else
			UI.paintFlyout(p, panel, stroke)
		end
	end)
	if not (options and options.modal) then UI.acrylic(s.owner, panel, ctx.acrylic) end
	local pad = if options and options.pad ~= nil then options.pad else 12
	local animate, cancelAnimate = UI.tween(s, panel)
	local entering = true
	-- ContentDialog settles from 105% around its center.
	local modal = options ~= nil and options.modal == true
	local zoom = if modal
		then create(s.owner, "UIScale", panel, function(v: UIScale)
			v.Name = "DialogScale"
		end)
		else nil
	local settle: ((number) -> ())? = nil
	local cover = if options then options.cover else nil
	local inner = UI.frame(s, panel, "Inner", UDim2.new(1, -2 * pad, 1, -2 * pad))
	inner.Position = UDim2.fromOffset(pad, pad)
	inner.ZIndex = 2
	local shown = 0
	local open = UI.transition(s.owner, 0, function(t)
		shown = t
		if settle then
			settle(t)
		end
	end, false, ctx.motion)
	local function place()
		local size = modalHost.AbsoluteSize / ctx.scale()
		local margin = if options and options.modal and ctx.shell then 12 else 8
		local w = math.min(width, math.max(0, size.X - 2 * margin))
		local h = math.min(height, math.max(0, size.Y - 2 * margin))
		local travel = 16
		local x, y = (size.X - w) / 2, (size.Y - h) / 2
		if anchor then
			travel = -8
			local pos = (anchor.AbsolutePosition - modalHost.AbsolutePosition) / ctx.scale()
			x = if options and options.alignLeft then pos.X else pos.X + anchor.AbsoluteSize.X / ctx.scale() - w
			y = pos.Y + anchor.AbsoluteSize.Y / ctx.scale() + 4
			if cover then
				y = pos.Y + anchor.AbsoluteSize.Y / ctx.scale() / 2 - cover
			elseif y + h > size.Y - margin then
				local above = pos.Y - h - 4
				if above >= margin then
					y = above
					travel = 8
				end
			end
		end
		local position = Vector2.new(
			math.clamp(x, margin, math.max(margin, size.X - w - margin)),
			math.clamp(y, margin, math.max(margin, size.Y - h - margin))
		)
		local full = Layout.pixels(Vector2.new(w, h), modalHost.AbsoluteSize, ctx.scale())
		panel.Size = full
		local goal = Layout.pixels(position, modalHost.AbsoluteSize, ctx.scale())
		if zoom then
			local scaled = zoom
			settle = function(t: number)
				local extra = 0.05 * (1 - t)
				scaled.Scale = 1 + extra
				panel.Position = goal - UDim2.fromOffset(w * extra / 2, h * extra / 2)
			end
			if entering then
				entering = false
				open(1, Theme.Motion.Slide)
			else
				settle(shown)
			end
		elseif cover and anchor then
			-- A combo box list unfolds from its box while the rows stay in place.
			local top = (anchor.AbsolutePosition.Y - modalHost.AbsolutePosition.Y) / ctx.scale()
			local bottom = top + anchor.AbsoluteSize.Y / ctx.scale()
			settle = function(t: number)
				local from = math.min(0, position.Y - top) * (1 - t)
				local to = math.max(0, position.Y + h - bottom) * (1 - t)
				local moving = t < 1
				panel.ClipsDescendants = moving
				panel.Position = if moving then UDim2.fromOffset(goal.X.Offset, goal.Y.Offset - from) else goal
				panel.Size = if moving then UDim2.fromOffset(w, h + from - to) else full
				inner.Position = UDim2.fromOffset(pad, pad + from)
				inner.Size = if moving then UDim2.new(1, -2 * pad, 0, h - 2 * pad) else UDim2.new(1, -2 * pad, 1, -2 * pad)
			end
			if entering then
				entering = false
				open(1, Theme.Motion.Slide)
			else
				settle(shown)
			end
		elseif anchor and options and options.unfold then
			settle = UI.unfold(panel, inner, goal, full, Vector2.new(w, h), pad, travel > 0)
			if entering then
				entering = false
				open(1, Theme.Motion.Slide)
			elseif settle then
				settle(shown)
			end
		elseif entering then
			entering = false
			panel.Position = Layout.pixels(position + Vector2.new(0, travel), modalHost.AbsoluteSize, ctx.scale())
			animate({ Position = goal }, if anchor then Theme.Motion.Control else Theme.Motion.Slide)
		else
			cancelAnimate()
			panel.Position = goal
		end
	end
	Reactive.effect(s.owner, place)
	s.resizePopup = function(nextWidth: number, nextHeight: number)
		if width ~= nextWidth or height ~= nextHeight then
			width, height = nextWidth, nextHeight
			place()
		end
	end
	s.owner:Connect(modalHost:GetPropertyChangedSignal("AbsoluteSize"), place)
	if anchor then
		s.owner:Connect(anchor:GetPropertyChangedSignal("AbsolutePosition"), place)
		s.owner:Connect(anchor:GetPropertyChangedSignal("AbsoluteSize"), place)
	end
	s.owner:Connect(input.InputBegan, function(key)
		if key.KeyCode == Enum.KeyCode.Escape then
			s.owner:Destroy()
			if options and options.escaped then
				options.escaped()
			end
		end
	end)
	s.host = inner
	if lightDismiss and guiService.SelectedObject and guiService.SelectedObject ~= ctx.pointerFocus then
		-- Callers populate the flyout after popup returns. Prefer its current
		-- value, then the first enabled action, once the contents are mounted.
		task.defer(function()
			if s.owner:IsDestroyed() then
				return
			end
			UI.trapFocus(s.owner, ctx, overlay, function()
				local preferred = s.initialSelection
				if preferred and UI.visibleIn(preferred, ctx.view) then
					return preferred
				end
				for _, child in s.host:GetDescendants() do
					if child:IsA("GuiButton") and child.Selectable and UI.visibleIn(child, ctx.view) then
						return child
					end
				end
				return nil
			end, nil)
		end)
	end
	return s
end

-- Single shared hover tooltip per window context mounted on ctx.view so it never
-- clips inside cards/title bars and avoids allocating dozens of hidden labels.
type SharedTip = { label: TextLabel, stroke: UIStroke, cleaner: Purgare.Purgare, owner: any }
local sharedTips: { [Context]: SharedTip } = setmetatable({}, { __mode = "k" }) :: any
local function ensureTooltip(s: Scope): SharedTip
	local existing = sharedTips[s.ctx]
	if existing then
		return existing
	end
	local tipOwner = if s.ctx.owner then s.ctx.owner:Extend() else Purgare.new()
	local tip = create(tipOwner, "TextLabel", s.ctx.view, function(l: TextLabel)
		l.Name = "HoverTooltip"
		l.Visible = false
		l.Active = false
		l.ZIndex = 96
		l.BackgroundTransparency = 0
		l.BorderSizePixel = 0
		l.Font = Theme.Typography.Body
		l.FontFace = Theme.Typography.BodyFace
		l.TextSize = Theme.Typography.CaptionSize
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.Size = UDim2.fromOffset(64, 26)
	end)
	local tipScope: Scope = { owner = tipOwner, ctx = s.ctx, host = s.ctx.view }
	UI.round(tipScope, tip, Theme.Radius.Control)
	UI.tooltipShadow(tipScope, tip)
	UI.acrylic(tipOwner, tip, s.ctx.acrylic)
	tip.TextTruncate = Enum.TextTruncate.AtEnd
	tip.TextWrapped = true
	local stroke = UI.hairline(tipOwner, tip, s.ctx.scale)
	UI.paint(tipScope, function(p)
		UI.paintFlyout(p, tip, stroke)
		tip.TextColor3 = p.TextPrimary
	end)
	local state: SharedTip = { label = tip, stroke = stroke, cleaner = tipOwner, owner = nil }
	tipOwner:Add(function()
		if sharedTips[s.ctx] == state then
			sharedTips[s.ctx] = nil
		end
	end)
	tipOwner:AttachToInstance(s.ctx.view)
	sharedTips[s.ctx] = state
	return state
end
-- Keep cursor feedback inside the control so a host game's MouseIcon stays intact.
function UI.resizeHint(s: Scope, grip: GuiObject, horizontal: boolean)
	local hintKey = {}
	local hint: Scope? = nil
	local function hide()
		if hint then
			s.owner:RemoveKey(hintKey)
			hint = nil
		end
	end
	s.owner:Connect(grip.MouseLeave, hide)
	s.owner:Connect(input.WindowFocusReleased, hide)
	s.owner:Connect(grip.MouseMoved, function(x: number, y: number)
		local sub = hint
		if not sub then
			local created: Scope = {
				owner = s.owner:Extend(hintKey),
				ctx = s.ctx,
				host = s.host,
				surface = s.surface,
				page = s.page,
				enabled = s.enabled,
			}
			local arrow = UI.frame(created, grip, "ResizeHint", UDim2.fromOffset(28, 14))
			created.host = arrow
			arrow.AnchorPoint = Vector2.new(0.5, 0.5)
			arrow.Rotation = if horizontal then 90 else 0
			arrow.ZIndex = 8
			UI.glyph(created, arrow, "chevronRight", 0, 0, nil, 14).Rotation = 180
			UI.glyph(created, arrow, "chevronRight", 14, 0, nil, 14)
			hint = created
			sub = created
		end
		local active = sub :: Scope
		local pos = (Vector2.new(x, y) - grip.AbsolutePosition) / s.ctx.scale()
		active.host.Position = if horizontal then UDim2.new(0, pos.X, 0.5, 0) else UDim2.new(0.5, 0, 0, pos.Y)
	end)
end

function UI.tooltip(s: Scope, target: GuiObject, textOrFn: string | () -> string, placement: string?)
	if UI.isTouchOnly() then
		return
	end
	local state = ensureTooltip(s)
	local token = {}
	local function cancel()
		if state.owner ~= token then
			return
		end
		state.cleaner:RemoveKey("timer")
		state.owner = nil
		state.label.Visible = false
	end
	s.owner:Add(cancel)
	s.owner:Connect(target.MouseEnter, function()
		if UI.isTouchOnly() then
			return
		end
		state.owner = token
		state.label.Visible = false
		state.cleaner:Set(
			"timer",
			task.delay(0.4, function()
				state.cleaner:DetachKey("timer")
				if state.owner ~= token or s.owner:IsDestroyed() or target.Visible == false then
					return
				end
				local labelText = if type(textOrFn) == "function" then textOrFn() else textOrFn
				if labelText == "" then
					return
				end
				local tip = state.label
				tip.Text = labelText
				local f = s.ctx.scale()
				-- Long values wrap at the WinUI 320px limit instead of losing their tail.
				local viewSize = s.ctx.view.AbsoluteSize / f
				local wrapWidth = math.max(1, math.min(320, viewSize.X - 24))
				local bounds = UI.measure(labelText, tip.TextSize, tip.FontFace, Vector2.new(wrapWidth, 10000))
				local w = math.max(40, math.ceil(bounds.X) + 18)
				local h = math.clamp(math.ceil(bounds.Y) + 14, 28, 220)
				local pos = (target.AbsolutePosition - s.ctx.view.AbsolutePosition) / f
				local tw, th = target.AbsoluteSize.X / f, target.AbsoluteSize.Y / f
				w = math.min(w, math.max(1, viewSize.X - 8), 338)
				local x = pos.X + (tw - w) * 0.5
				-- WinUI places a tooltip above its target unless there is no room.
				local y = pos.Y + th + 6
				if placement == "Right" or placement == "Left" then
					y = pos.Y + (th - h) / 2
					local left = pos.X - w - 6
					local right = pos.X + tw + 6
					x = if (placement == "Left" and left >= 4) or right + w > viewSize.X - 4 then left else right
				elseif (placement ~= "Bottom" or y + h > viewSize.Y - 4) and pos.Y - h - 6 >= 4 then
					y = pos.Y - h - 6
				end
				tip.Size = UDim2.fromOffset(w, h)
				tip.Position = Layout.pixels(
					Vector2.new(
						math.clamp(x, 4, math.max(4, viewSize.X - w - 4)),
						math.clamp(y, 4, math.max(4, viewSize.Y - h - 4))
					),
					s.ctx.view.AbsoluteSize,
					f
				)
				tip.Visible = true
			end)
		)
	end)
	s.owner:Connect(target.MouseLeave, cancel)
	s.owner:Connect(target.InputBegan, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			cancel()
		end
	end)
end
return table.freeze(UI)
