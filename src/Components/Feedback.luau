--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Flux = require(script.Parent.Parent.Core.Flux)

local function watchMotion(s: UI.Scope, refresh: () -> ())
	local continuousMotion = s.ctx.continuousMotion
	if continuousMotion then
		local last = continuousMotion()
		Flux.effect(s.owner, function()
			local enabled = continuousMotion()
			if enabled ~= last then
				last = enabled
				refresh()
			end
		end)
	end
end

export type ProgressState = "Normal" | "Error" | "Paused"
export type ProgressOptions = {
	State: ProgressState?,
	Title: string,
	Icon: string?,
	Description: string?,
	Default: number?,
	Indeterminate: boolean?,
}
export type RingOptions = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: number?,
	Indeterminate: boolean?,
}
export type RatingOptions = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: number?,
	Callback: ((number) -> ())?,
}

local function progress(parent: UI.Scope, o: ProgressOptions)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local host = UI.frame(s, s.host, "ProgressBar", UDim2.new())
	UI.trailing(s, host)
	local track = UI.frame(s, host, "ProgressTrack", UDim2.new(1, -52, 0, 2))
	track.Position = UDim2.fromOffset(0, 16)
	track.BackgroundTransparency = 0
	track.ClipsDescendants = true
	UI.round(s, track, "Pill")
	local fill = UI.frame(s, track, "ProgressFill", UDim2.fromOffset(0, 4))
	fill.Position = UDim2.fromOffset(0, -1)
	fill.BackgroundTransparency = 0
	UI.round(s, fill, "Pill")
	local label = UI.label(s, host, "", true, "Percent")
	label.Size = UDim2.fromOffset(48, 34)
	label.Position = UDim2.new(1, -48, 0, 0)
	label.TextXAlignment = Enum.TextXAlignment.Right
	local state, setState = Flux.signal(o.State or "Normal" :: ProgressState)
	UI.paint(s, function(p)
		track.BackgroundColor3 = p.SliderTrack
		fill.BackgroundColor3 = if state() == "Paused"
			then p.StatusWarning
			elseif state() == "Error" then p.StatusError
			else p.AccentFillDefault
	end)
	local value = 0
	local indeterminate = o.Indeterminate == true
	local slideTween: Tween? = nil
	local function stopSlide()
		if slideTween then
			slideTween:Cancel()
			slideTween:Destroy()
			slideTween = nil
		end
	end
	s.owner:Give(stopSlide)
	local move = UI.transition(s.owner, 0, function(t)
		if not indeterminate then
			fill.Position = UDim2.fromOffset(0, -1)
			fill.Size = UDim2.new(t, 0, 0, 4)
			fill.Visible = t > 0
		end
	end, true, s.ctx.motion)
	local function applyMode(isIndeterminate: boolean)
		indeterminate = isIndeterminate
		label.Visible = not indeterminate
		track.Size = if indeterminate then UDim2.new(1, 0, 0, 2) else UDim2.new(1, -52, 0, 2)
		stopSlide()
		if indeterminate then
			fill.Visible = true
			fill.Size = UDim2.new(0.35, 0, 0, 4)
			if state() ~= "Normal" or s.ctx.motion and s.ctx.motion() ~= "Full" then
				fill.Position = UDim2.new(0.325, 0, 0, -1)
				return
			end
			fill.Position = UDim2.new(-0.35, 0, 0, -1)
			local tween = game:GetService("TweenService"):Create(
				fill,
				TweenInfo.new(1.1, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, -1),
				{ Position = UDim2.new(1, 0, 0, -1) }
			)
			slideTween = tween
			tween:Play()
		else
			label.Text = tostring(math.round(value)) .. "%"
			move(value / 100, 0)
		end
	end
	local function set(v: number, snap: boolean)
		if v ~= v or s.owner:IsDestroyed() then
			return
		end
		value = math.clamp(v, 0, 100)
		label.Text = tostring(math.round(value)) .. "%"
		if not indeterminate then
			move(value / 100, if snap then 0 else Theme.Motion.Slide)
		end
	end
	if o.Default then
		value = math.clamp(if o.Default == o.Default then o.Default else 0, 0, 100)
	end
	applyMode(indeterminate)
	watchMotion(s, function()
		if indeterminate then
			applyMode(true)
		end
	end)
	return {
		SetState = function(_: unknown, v: ProgressState)
			if not s.owner:IsDestroyed() then
				setState(v)
				applyMode(indeterminate)
			end
		end,
		GetValue = function(_: unknown)
			return value
		end,
		SetValue = function(_, v: number)
			set(v, false)
		end,
		IsIndeterminate = function(_: unknown)
			return indeterminate
		end,
		SetIndeterminate = function(_, active: boolean)
			if not s.owner:IsDestroyed() and indeterminate ~= active then
				applyMode(active)
			end
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function rating(parent: UI.Scope, o: RatingOptions)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local host = UI.frame(s, s.host, "Rating", UDim2.new())
	UI.trailing(s, host, function()
		return 150
	end)
	local initial = o.Default or 0
	local read, write = Flux.signal(if initial == initial then math.clamp(math.round(initial), 0, 5) else 0)
	local preview, point = Flux.signal(0)
	local function set(v: number)
		if s.owner:IsDestroyed() or v ~= v then
			return
		end
		v = math.clamp(math.round(v), 0, 5)
		if read() == v then
			return
		end
		write(v)
		if o.Callback then
			o.Callback(v)
		end
	end
	for i = 1, 5 do
		local b = UI.ghostButton(s, host, "Star" .. i, UDim2.new(0.2, 0, 1, 0))
		b.Position = UDim2.fromScale((i - 1) / 5, 0)
		local function star(filled: boolean)
			local icon = UI.glyph(s, b, if filled then "starFilled" else "star", 0, 0, function(p)
				return if filled then p.AccentFillDefault else p.TextSecondary
			end, 22)
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
			return icon
		end
		local empty, full = star(false), star(true)
		Flux.effect(s.owner, function()
			local count = if preview() > 0 then preview() else read()
			empty.Visible = i > count
			full.Visible = i <= count
		end)
		s.owner:Give(b.MouseEnter:Connect(function()
			point(i)
		end))
		s.owner:Give(b.MouseLeave:Connect(function()
			if preview() == i then
				point(0)
			end
		end))
		s.owner:Give(b.Activated:Connect(function()
			point(0)
			set(if read() == i then 0 else i)
		end))
	end
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: number)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
-- The clamped gradient blends its last texels. Ending the arc early leaves those fully clear,
-- otherwise a faint full ring shows behind it.
local ARC_END = 0.96
local function progressRing(parent: UI.Scope, o: RingOptions)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description, true)
	local host = UI.frame(s, s.host, "ProgressRing", UDim2.fromOffset(80, 32))
	host.AnchorPoint = Vector2.new(1, 0.5)
	host.Position = UDim2.new(1, -16, 0.5, 0)
	local label = UI.label(s, host, "", true, "RingPercent")
	label.Size = UDim2.fromOffset(44, 32)
	label.TextXAlignment = Enum.TextXAlignment.Right
	local spinner = UI.frame(s, host, "RingSpinner", UDim2.fromOffset(28, 28))
	spinner.AnchorPoint = Vector2.new(0.5, 0.5)
	spinner.Position = UDim2.new(1, -14, 0.5, 0)
	local useConical = UI.hasInnerStroke and UI.hasConicalGradient
	local trackSize = if useConical then 28 else 22
	-- Native Inner stroke + Conical gradient uses one ring and updates only Scale (zero sequence rebuilds).
	-- Fallback keeps two clipped 22px half-circles for Lune / older engines.
	local track = UI.frame(s, spinner, "RingTrack", UDim2.fromOffset(trackSize, trackSize))
	track.AnchorPoint = Vector2.new(0.5, 0.5)
	track.Position = UDim2.fromScale(0.5, 0.5)
	UI.round(s, track, "Pill")
	local trackStroke = Flux.create(s.owner, "UIStroke", track, function(st: UIStroke)
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Thickness = 3
		if useConical then
			(st :: any).BorderStrokePosition = (Enum :: any).BorderStrokePosition.Inner
		end
	end)
	local render: (number) -> ()
	if useConical then
		local arc = UI.frame(s, spinner, "ConicalArc", UDim2.fromOffset(28, 28))
		arc.AnchorPoint = Vector2.new(0.5, 0.5)
		arc.Position = UDim2.fromScale(0.5, 0.5)
		UI.round(s, arc, "Pill")
		local stroke = Flux.create(s.owner, "UIStroke", arc, function(st: UIStroke)
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Thickness = 3
			(st :: any).BorderStrokePosition = (Enum :: any).BorderStrokePosition.Inner
		end)
		local grad: any = Flux.create(s.owner, "UIGradient", stroke, function(g: any)
			UI.configureConical(g)
			g.Rotation = -90
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(ARC_END - 0.01, 0),
				NumberSequenceKeypoint.new(ARC_END + 0.01, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
		end)
		UI.paint(s, function(p)
			stroke.Color = p.AccentFillDefault
		end)
		render = function(ratio: number)
			local clamped = math.clamp(ratio, 0, 1)
			arc.Visible = clamped > 0
			if clamped >= 1 then
				grad.Enabled = false
			elseif clamped > 0 then
				grad.Enabled = true
				grad.Scale = math.max(0.001, clamped / ARC_END)
			end
		end
	else
		local function half(name: string, right: boolean): UIGradient
			local clip = UI.frame(s, spinner, name .. "Clip", UDim2.fromScale(0.5, 1))
			clip.Position = UDim2.fromScale(if right then 0.5 else 0, 0)
			clip.ClipsDescendants = true
			local arc = UI.frame(s, clip, name .. "Arc", UDim2.fromOffset(22, 22))
			arc.Position = UDim2.fromOffset(if right then -11 else 3, 3)
			UI.round(s, arc, "Pill")
			local stroke = Flux.create(s.owner, "UIStroke", arc, function(st: UIStroke)
				st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				st.Thickness = 3
			end)
			local grad = Flux.create(s.owner, "UIGradient", stroke, function(g: UIGradient)
				g.Transparency = if right
					then NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.499, 0),
						NumberSequenceKeypoint.new(0.501, 1),
						NumberSequenceKeypoint.new(1, 1),
					})
					else NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.499, 1),
						NumberSequenceKeypoint.new(0.501, 0),
						NumberSequenceKeypoint.new(1, 0),
					})
			end)
			UI.paint(s, function(p)
				stroke.Color = p.AccentFillDefault
			end)
			return grad
		end
		local rightGrad = half("Right", true)
		local leftGrad = half("Left", false)
		render = function(ratio: number)
			local clamped = math.clamp(ratio, 0, 1)
			local deg = clamped * 360
			rightGrad.Rotation = math.min(180, deg)
			leftGrad.Rotation = math.max(0, deg - 180)
		end
	end
	UI.paint(s, function(p)
		trackStroke.Color = p.SliderTrack
		trackStroke.Transparency = if p.IsDark then 0.55 else 0.45
	end)
	local value = 0
	local indeterminate = o.Indeterminate == true
	local spinTween: Tween? = nil
	local function stopSpin()
		if spinTween then
			spinTween:Cancel()
			spinTween:Destroy()
			spinTween = nil
		end
	end
	s.owner:Give(stopSpin)
	local move = UI.transition(s.owner, 0, function(t)
		if not indeterminate then
			render(t)
		end
	end, true, s.ctx.motion)
	local function applyMode(isIndeterminate: boolean)
		indeterminate = isIndeterminate
		label.Visible = not indeterminate
		-- WinUI only shows the remaining track when there is a value to compare it with.
		track.Visible = not indeterminate
		stopSpin()
		if indeterminate then
			spinner.Rotation = 0
			render(0.28)
			if s.ctx.motion and s.ctx.motion() ~= "Full" then
				return
			end
			local tween = game:GetService("TweenService"):Create(
				spinner,
				TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
				{ Rotation = 360 }
			)
			spinTween = tween
			tween:Play()
		else
			spinner.Rotation = 0
			label.Text = tostring(math.round(value)) .. "%"
			move(value / 100, 0)
		end
	end
	local function set(v: number, snap: boolean)
		if v ~= v or s.owner:IsDestroyed() then
			return
		end
		value = math.clamp(v, 0, 100)
		label.Text = tostring(math.round(value)) .. "%"
		if not indeterminate then
			move(value / 100, if snap then 0 else Theme.Motion.Slide)
		end
	end
	local hasDesc = o.Description ~= nil and o.Description ~= ""
	local function alignInline()
		local w = s.host.AbsoluteSize.X / s.ctx.scale()
		host.Position = if hasDesc and w > 0 and w < 350 then UDim2.new(1, -16, 0, 29) else UDim2.new(1, -16, 0.5, 0)
	end
	alignInline()
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(alignInline))
	if o.Default then
		value = math.clamp(if o.Default == o.Default then o.Default else 0, 0, 100)
	end
	applyMode(indeterminate)
	watchMotion(s, function()
		if indeterminate then
			applyMode(true)
		end
	end)
	return {
		GetValue = function(_: unknown)
			return value
		end,
		SetValue = function(_, v: number)
			set(v, false)
		end,
		IsIndeterminate = function(_: unknown)
			return indeterminate
		end,
		SetIndeterminate = function(_, active: boolean)
			if not s.owner:IsDestroyed() and indeterminate ~= active then
				applyMode(active)
			end
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ progress = progress, rating = rating, progressRing = progressRing })
