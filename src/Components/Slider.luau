--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Toggle = require(script.Parent.Toggle)
local input = game:GetService("UserInputService")
export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Min: number,
	Max: number,
	Default: number?,
	Rounding: number?,
	Callback: ((number) -> ())?,
	-- Puts a switch beside the slider, for a feature with one amount to set.
	Switch: Toggle.SwitchOptions?,
}
export type TrackExtra = {
	inline: boolean?,
	trackHeight: number?,
	hideFill: boolean?,
	gradient: ((ColorSequence) -> ())?,
	-- Draws the slider in WinUI's disabled colors while false. It can still be used.
	active: (() -> boolean)?,
}
-- The track runs past the thumb's center by this much at both ends, as in WinUI.
local THUMB_INSET = 9
local function track(s: UI.Scope, host: GuiObject, o: Options, inline: boolean?, extra: TrackExtra?)
	local min, max = o.Min, o.Max
	local digits = math.clamp(math.floor(o.Rounding or 0), 0, 6)
	local scale = 10 ^ digits
	local read: () -> number
	local write: (number) -> ()
	local function normalize(n: number): number
		if n ~= n then
			return min
		elseif n <= min then
			return min
		elseif n >= max then
			return max
		end
		local rounded = math.clamp(math.round(n * scale) / scale, min, max)
		return if rounded == 0 then 0 else rounded
	end
	read, write = Flux.signal(normalize(o.Default or min))
	if not inline then
		local label = UI.label(s, host, o.Title, false)
		label.Size = UDim2.new(1, -64, 0, 20)
	end
	local function set(n: number, silent: boolean?)
		if n ~= n then
			return
		end
		local value = normalize(n)
		if value == read() or s.owner:IsDestroyed() then
			return
		end
		write(value)
		if not silent and o.Callback then
			o.Callback(value)
		end
	end
	local display = UI.sliderNumber(s, host, "SliderNumber", digits, read, function(value)
		set(value)
	end)
	local textService = game:GetService("TextService")
	local fmt = "%." .. digits .. "f"
	local function measure(n: number)
		return textService:GetTextSize(
			string.format(fmt, n),
			Theme.Typography.CaptionSize,
			Theme.Typography.Body,
			Vector2.new(1000, 34)
		).X
	end
	local width = if inline then math.clamp(math.ceil(math.max(measure(min), measure(max))) + 12, 44, 104) else 60
	display.Size = UDim2.fromOffset(width, if inline then 30 else 20)
	display.Position = UDim2.new(1, -width, 0, if inline then 2 else 0)
	local hit = UI.frame(s, host, "Drag", UDim2.new(1, if inline then -width - 4 else 0, 0, 32))
	hit.Position = UDim2.fromOffset(0, if inline then 1 else 20)
	hit.Active = true
	local barH = if extra and extra.trackHeight then extra.trackHeight else 4
	local bar = UI.frame(s, hit, "Track", UDim2.new(1, -4, 0, barH))
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.new(0, 2, 0.5, 0)
	bar.BackgroundTransparency = 0
	UI.round(s, bar, "Pill")
	local fill = UI.frame(s, bar, "Fill", UDim2.fromScale(0, 1))
	fill.BackgroundTransparency = if extra and extra.hideFill then 1 else 0
	UI.round(s, fill, "Pill")
	local thumb = UI.frame(s, bar, "Thumb", UDim2.fromOffset(22, 22))
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.ZIndex = 2
	UI.thumbShadow(s, thumb)
	local thumbStroke = UI.surface(s, thumb, "Pill")
	local dot = UI.frame(s, thumb, "Dot", UDim2.fromOffset(10, 10))
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.BackgroundTransparency = 0
	UI.round(s, dot, "Pill")
	local barGradient: UIGradient? = nil
	local barStroke: UIStroke? = nil
	local dotStroke: UIStroke? = nil
	if extra and extra.gradient then
		local grad = Flux.create(s.owner, "UIGradient", bar, function(g: UIGradient)
			g.Name = "TrackGradient"
		end)
		barGradient = grad
		barStroke = UI.hairline(s.owner, bar, s.ctx.scale)
		dotStroke = UI.hairline(s.owner, dot, s.ctx.scale)
		extra.gradient(ColorSequence.new(Color3.new(1, 1, 1)))
	end
	UI.paint(s, function(p)
		if extra and extra.active and not extra.active() then
			p = Theme.disabled(p)
		end
		bar.BackgroundColor3 = if barGradient then Color3.new(1, 1, 1) else p.SliderTrack
		if barStroke then
			barStroke.Color = p.StrokeDefault
			barStroke.Transparency = if p.IsDark then 0.45 else 0.15
		end
		if dotStroke then
			dotStroke.Color = p.StrokeDefault
			dotStroke.Transparency = if p.IsDark then 0.55 else 0.30
		end
		-- A disabled fill is the background color in contrast themes. Show the whole track instead.
		fill.BackgroundColor3 = if p.AccentFillDefault == p.CardFillDefault then p.SliderTrack else p.AccentFillDefault
		dot.BackgroundColor3 = p.AccentFillDefault
		thumb.BackgroundColor3 = p.ControlSolid
		thumbStroke.Color = p.StrokeDefault
		thumbStroke.Transparency = if p.IsDark then 0 else 0.45
	end)
	-- Keep the value attached to the thumb as the panel moves or scrolls.
	local tip: TextLabel? = nil
	local scroll = if inline then host:FindFirstAncestorWhichIsA("ScrollingFrame") else nil
	if inline then
		local bubble = UI.label(s, thumb, "", false, "SliderValue")
		bubble.TextXAlignment = Enum.TextXAlignment.Center
		bubble.TextSize = Theme.Typography.CaptionSize
		bubble.AnchorPoint = Vector2.new(0.5, 1)
		bubble.Position = UDim2.new(0.5, 0, 0, -6)
		bubble.ZIndex = 4
		bubble.Visible = false
		local tipStroke = UI.surface(s, bubble, Theme.Radius.Control)
		UI.tooltipShadow(s, bubble)
		UI.paint(s, function(p)
			UI.paintFlyout(p, bubble, tipStroke)
		end)
		tip = bubble
	end
	local zoom = UI.tween(s, dot)
	local hover = false
	local drag: InputObject? = nil
	local function positionTip()
		if not tip or not drag then
			return
		end
		local f = s.ctx.scale()
		local below = scroll and thumb.AbsolutePosition.Y - scroll.AbsolutePosition.Y < 36 * f
		local shift = 0
		if scroll and scroll.AbsoluteSize and scroll.AbsoluteSize.X > 0 then
			local half = tip.Size.X.Offset * 0.5
			local center = (thumb.AbsolutePosition.X + thumb.AbsoluteSize.X * 0.5 - scroll.AbsolutePosition.X) / f
			local right = scroll.AbsoluteSize.X / f
			if center - half < 4 then
				shift = math.ceil(4 - (center - half))
			elseif center + half > right - 4 then
				shift = -math.ceil(center + half - (right - 4))
			end
		end
		tip.AnchorPoint = Vector2.new(0.5, if below then 0 else 1)
		tip.Position = if below then UDim2.new(0.5, shift, 1, 6) else UDim2.new(0.5, shift, 0, -6)
	end
	local function updateDot()
		if tip then
			tip.Visible = drag ~= nil
			positionTip()
		end
		local target = if drag then 8 elseif hover then 14 else 10
		zoom({ Size = UDim2.fromOffset(target, target) }, if drag then Theme.Motion.Press else Theme.Motion.Control)
	end
	s.owner:Give(hit.MouseEnter:Connect(function()
		hover = true
		updateDot()
	end))
	s.owner:Give(hit.MouseLeave:Connect(function()
		hover = false
		updateDot()
	end))
	Flux.effect(s.owner, function()
		local value = read()
		local span = max - min
		local ratio = if span > 0 then (value - min) / span else 0
		local inset = THUMB_INSET * (1 - 2 * ratio)
		fill.Size = UDim2.new(ratio, inset, 1, 0)
		thumb.Position = UDim2.new(ratio, inset, 0.5, 0)
		if tip then
			tip.Text = string.format(fmt, value)
			local bounds = game:GetService("TextService")
				:GetTextSize(tip.Text, tip.TextSize, tip.Font, Vector2.new(1000, 28))
			tip.Size = UDim2.fromOffset(math.max(36, math.ceil(bounds.X) + 18), 28)
			positionTip()
		end
	end)
	local function move(key: InputObject)
		local inset = THUMB_INSET * s.ctx.scale()
		local travel = bar.AbsoluteSize.X - inset * 2
		if travel > 0 then
			set(min + (max - min) * (key.Position.X - bar.AbsolutePosition.X - inset) / travel)
		end
	end
	s.owner:Give(hit.InputBegan:Connect(function(key)
		if
			not drag
			and (key.UserInputType == Enum.UserInputType.Touch or key.UserInputType == Enum.UserInputType.MouseButton1)
		then
			drag = key
			updateDot()
			move(key)
		end
	end))
	s.owner:Give(input.InputChanged:Connect(function(key)
		local d = drag
		if
			d
			and (
				key == d
				or (
					d.UserInputType == Enum.UserInputType.MouseButton1
					and key.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			move(key)
		end
	end))
	s.owner:Give(input.InputEnded:Connect(function(key)
		local d = drag
		if not d then
			return
		end
		if
			key == d
			or (
				d.UserInputType == Enum.UserInputType.MouseButton1
				and key.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			drag = nil
			updateDot()
		end
	end))
	s.owner:Give(input.WindowFocusReleased:Connect(function()
		drag = nil
		updateDot()
	end))
	UI.onDisabled(s, function()
		drag, hover = nil, false
		updateDot()
	end)
	return {
		SetValue = function(_, v: number, silent: boolean?)
			set(v, silent)
		end,
		GetValue = function(_self: unknown)
			return read()
		end,
		SetGradient = function(_self: unknown, seq: ColorSequence)
			if barGradient then
				barGradient.Color = seq
			end
		end,
		SetTrackTransparency = function(_self: unknown, seq: NumberSequence)
			if barGradient then
				barGradient.Transparency = seq
			end
		end,
		GetTrack = function(_self: unknown): Frame
			return bar
		end,
		SetDotColor = function(_self: unknown, color: Color3)
			dot.BackgroundColor3 = color
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
-- The switch's button reaches this far past the switch on both sides, for its focus ring.
local SWITCH_PAD = 8
-- Narrower rows leave out On and Off to keep room for the name.
local SWITCH_TEXT_WIDTH = 480
local function switchRoom(width: number): number
	return if width < SWITCH_TEXT_WIDTH then 56 else 104
end
local function withSwitch<T>(handle: T, control: { read: () -> boolean, set: (boolean) -> () }?)
	local h: any = handle
	-- A slider without a switch is always on.
	h.IsOn = function(_: unknown): boolean
		return control == nil or control.read()
	end
	h.SetOn = function(_: unknown, on: boolean)
		if control then
			control.set(on)
		end
	end
	return h :: T & { IsOn: (self: any) -> boolean, SetOn: (self: any, on: boolean) -> () }
end
local function new(parent: UI.Scope, o: Options)
	assert(o.Max > o.Min, "Slider Max must exceed Min")
	local options = o.Switch
	local beside = if options then switchRoom else nil
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description, nil, nil, nil, beside)
	local host = UI.frame(s, s.host, "Slider", UDim2.fromOffset(0, 0))
	UI.trailing(s, host, nil, nil, beside)
	if not options then
		return withSwitch(track(s, host, o, true), nil)
	end
	local control = Toggle.switch(s, "SliderSwitch", options, SWITCH_PAD)
	local button = control.button
	-- Level with the slider, or with the name when a narrow card puts the slider under it.
	local function place()
		local w = s.host.AbsoluteSize.X / s.ctx.scale()
		local text = w >= SWITCH_TEXT_WIDTH
		control.state.Visible = text
		button.Size = UDim2.fromOffset(if text then 104 else 56, UI.controlHeight() + 4)
		button.AnchorPoint = Vector2.new(1, 0.5)
		button.Position = UDim2.new(1, SWITCH_PAD - 16, if w < 350 then 0 else 0.5, if w < 350 then 20 else 0)
	end
	Flux.effect(s.owner, place)
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	return withSwitch(track(s, host, o, true, { active = control.read }), control)
end
return table.freeze({ new = new, track = track })
