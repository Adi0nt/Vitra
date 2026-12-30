--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Motion = require(script.Parent.Parent.Core.Motion)
local Theme = require(script.Parent.Parent.Core.Theme)
local Reactive = require(script.Parent.Parent.Core.Reactive)

local function watchMotion(s: UI.Scope, refresh: () -> ())
	local continuousMotion = s.ctx.continuousMotion
	if continuousMotion then
		local last = continuousMotion()
		Reactive.effect(s.owner, function()
			local enabled = continuousMotion()
			if enabled ~= last then
				last = enabled
				refresh()
			end
		end)
	end
end

-- A repeating linear clock for indeterminate motion. It returns start and stop.
local function loop(s: UI.Scope, seconds: number, apply: (number) -> ()): (() -> (), () -> ())
	local current: Motion.Stop? = nil
	local function stop()
		if current then
			current()
			current = nil
		end
	end
	s.owner:Add(stop)
	return function()
		stop()
		current = Motion.loop(seconds, apply)
	end, stop
end
-- Close to the storyboards' cubic-bezier(0.4, 0, 0.6, 1).
local function ease(x: number): number
	local t = math.clamp(x, 0, 1)
	return t * t * (3 - 2 * t)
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
	-- A 1px track behind a 3px indicator.
	local lane = UI.frame(s, host, "ProgressLane", UDim2.new(1, -52, 0, 3))
	lane.Position = UDim2.new(0, 0, 0.5, -1)
	lane.ClipsDescendants = true
	local track = UI.frame(s, lane, "ProgressTrack", UDim2.new(1, 0, 0, 1))
	track.Position = UDim2.fromOffset(0, 1)
	track.BackgroundTransparency = 0
	UI.round(s, track, "Pill")
	local second = UI.frame(s, lane, "ProgressTrail", UDim2.new(0.6, 0, 1, 0))
	second.BackgroundTransparency = 0
	UI.round(s, second, "Pill")
	local fill = UI.frame(s, lane, "ProgressFill", UDim2.fromScale(0, 1))
	fill.BackgroundTransparency = 0
	UI.round(s, fill, "Pill")
	local label = UI.label(s, host, "", true, "Percent")
	label.Size = UDim2.new(0, 48, 1, 0)
	label.Position = UDim2.new(1, -48, 0, 0)
	label.TextXAlignment = Enum.TextXAlignment.Right
	local state, setState = Reactive.signal(o.State or "Normal" :: ProgressState)
	UI.paint(s, function(p)
		track.BackgroundColor3 = p.SliderTrack
		fill.BackgroundColor3 = if state() == "Paused"
			then p.StatusWarning
			elseif state() == "Error" then p.StatusError
			else p.AccentFillDefault
		second.BackgroundColor3 = fill.BackgroundColor3
	end)
	local value = 0
	local indeterminate = o.Indeterminate == true
	-- Two indicators chase each other over two seconds. The second starts at 0.75s.
	local startSlide, stopSlide = loop(s, 2, function(t)
		fill.Position = UDim2.fromScale(-0.4 + 1.4 * ease(t / 0.75), 0)
		second.Position = UDim2.fromScale(-0.6 + 1.6 * ease((t - 0.375) / 0.625), 0)
	end)
	local move = UI.transition(s.owner, 0, function(t)
		if not indeterminate then
			fill.Position = UDim2.new()
			fill.Size = UDim2.fromScale(t, 1)
			fill.Visible = t > 0
		end
	end, true, s.ctx.motion)
	local function applyMode(isIndeterminate: boolean)
		indeterminate = isIndeterminate
		label.Visible = not indeterminate
		lane.Size = UDim2.new(1, if indeterminate then 0 else -52, 0, 3)
		track.Visible = not indeterminate
		second.Visible = false
		stopSlide()
		if indeterminate then
			fill.Visible = true
			if state() ~= "Normal" then
				-- A paused or failed operation holds a full bar.
				fill.Position = UDim2.new()
				fill.Size = UDim2.fromScale(1, 1)
				return
			end
			fill.Size = UDim2.fromScale(0.4, 1)
			if s.ctx.motion and s.ctx.motion() ~= "Full" then
				fill.Position = UDim2.fromScale(0.3, 0)
				return
			end
			fill.Position = UDim2.fromScale(-0.4, 0)
			second.Position = UDim2.fromScale(-0.6, 0)
			second.Visible = true
			startSlide()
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
		return 112
	end)
	local initial = o.Default or 0
	local read, write = Reactive.signal(if initial == initial then math.clamp(math.round(initial), 0, 5) else 0)
	local preview, point = Reactive.signal(0)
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
	-- Stars grow as the pointer nears them, from 16px to 25.6px, by the formula WinUI animates them with.
	local stars: { { button: TextButton, icons: { Frame } } } = {}
	local function swell(pointer: number?)
		local scale = s.ctx.scale()
		local motion = if s.ctx.motion then s.ctx.motion() else "Full"
		for _, entry in stars do
			local size = 16
			if pointer and motion == "Full" then
				local b = entry.button
				local distance = (b.AbsolutePosition.X + b.AbsoluteSize.X / 2 - pointer) / scale
				size = math.round(32 * math.max(0.8 - 0.0004 * distance * distance, 0.5))
			end
			for _, icon in entry.icons do
				icon.Size = UDim2.fromOffset(size, size)
			end
		end
	end
	-- Leaving a star is reported before entering the next one, so the reset waits for that.
	local leaveKey = {}
	local function rest()
		point(0)
		swell(nil)
	end
	UI.onDisabled(s, rest)
	for i = 1, 5 do
		local b = UI.plainButton(s, host, "Star" .. i, UDim2.new(0, 24, 1, 0))
		-- 16px stars with 8px between them, flush with both ends of the control.
		b.Position = UDim2.fromOffset((i - 1) * 24 - 4, 0)
		local function star(filled: boolean)
			local icon = UI.glyph(s, b, if filled then "starFilled" else "star", 0, 0, function(p)
				return if filled then p.AccentFillDefault else p.TextSecondary
			end, 16)
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
			return icon
		end
		local empty, full = star(false), star(true)
		stars[i] = { button = b, icons = { empty, full } }
		Reactive.effect(s.owner, function()
			local count = if preview() > 0 then preview() else read()
			empty.Visible = i > count
			full.Visible = i <= count
		end)
		s.owner:Connect(b.MouseEnter, function()
			s.owner:RemoveKey(leaveKey)
			point(i)
		end)
		s.owner:Connect(b.MouseMoved, function(x: number)
			swell(x)
		end)
		s.owner:Connect(b.MouseLeave, function()
			if preview() == i then
				s.owner:Set(
					leaveKey,
					task.delay(0.05, function()
						s.owner:DetachKey(leaveKey)
						rest()
					end)
				)
			end
		end)
		s.owner:Connect(b.Activated, function()
			point(0)
			set(if read() == i then 0 else i)
		end)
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
	local spinner = UI.frame(s, host, "RingSpinner", UDim2.fromOffset(32, 32))
	spinner.AnchorPoint = Vector2.new(1, 0.5)
	spinner.Position = UDim2.fromScale(1, 0.5)
	local useConical = UI.hasInnerStroke and UI.hasConicalGradient
	-- Native Inner stroke + Conical gradient uses one ring and updates only Scale (zero sequence rebuilds).
	-- Fallback keeps two clipped 24px half-circles for Lune / older engines.
	local render: (number) -> ()
	if useConical then
		local arc = UI.frame(s, spinner, "ConicalArc", UDim2.fromOffset(32, 32))
		arc.AnchorPoint = Vector2.new(0.5, 0.5)
		arc.Position = UDim2.fromScale(0.5, 0.5)
		UI.round(s, arc, "Pill")
		local stroke = Reactive.create(s.owner, "UIStroke", arc, function(st: UIStroke)
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Thickness = 4
			(st :: any).BorderStrokePosition = (Enum :: any).BorderStrokePosition.Inner
		end)
		local grad: any = Reactive.create(s.owner, "UIGradient", stroke, function(g: any)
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
			local arc = UI.frame(s, clip, name .. "Arc", UDim2.fromOffset(24, 24))
			arc.Position = UDim2.fromOffset(if right then -12 else 4, 4)
			UI.round(s, arc, "Pill")
			local stroke = Reactive.create(s.owner, "UIStroke", arc, function(st: UIStroke)
				st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				st.Thickness = 4
			end)
			local grad = Reactive.create(s.owner, "UIGradient", stroke, function(g: UIGradient)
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
	local value = 0
	local indeterminate = o.Indeterminate == true
	-- The arc grows to half the ring and shrinks away again while the ring turns.
	local startSpin, stopSpin = loop(s, 2, function(t)
		spinner.Rotation = 900 * t
		render(math.max(0.01, 0.5 * ease(1 - math.abs(2 * t - 1))))
	end)
	local move = UI.transition(s.owner, 0, function(t)
		if not indeterminate then
			render(t)
		end
	end, true, s.ctx.motion)
	local function applyMode(isIndeterminate: boolean)
		indeterminate = isIndeterminate
		label.Visible = not indeterminate
		stopSpin()
		if indeterminate then
			spinner.Rotation = 0
			render(0.28)
			if s.ctx.motion and s.ctx.motion() ~= "Full" then
				return
			end
			startSpin()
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
	s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), alignInline)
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
