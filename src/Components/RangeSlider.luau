--!strict
local input = game:GetService("UserInputService")
local textService = game:GetService("TextService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Min: number,
	Max: number,
	DefaultLow: number?,
	DefaultHigh: number?,
	Rounding: number?,
	Callback: ((number, number) -> ())?,
}

-- The track runs past the thumb's center by this much at both ends, as in WinUI.
local THUMB_INSET = 9
local function thumbX(ratio: number): UDim
	return UDim.new(ratio, THUMB_INSET * (1 - 2 * ratio))
end

local function new(parent: UI.Scope, o: Options)
	assert(o.Max > o.Min, "RangeSlider Max must exceed Min")
	local min, max = o.Min, o.Max
	local digits = math.clamp(math.floor(o.Rounding or 0), 0, 6)
	local scaleFactor = 10 ^ digits
	local function normalize(n: number): number
		if n ~= n then
			return min
		end
		local rounded = math.clamp(math.round(math.clamp(n, min, max) * scaleFactor) / scaleFactor, min, max)
		return if rounded == 0 then 0 else rounded
	end
	local initLow = normalize(o.DefaultLow or min)
	local initHigh = math.max(initLow, normalize(o.DefaultHigh or max))
	local lowSig, setLow = Flux.signal(initLow)
	local highSig, setHigh = Flux.signal(initHigh)

	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local host = UI.frame(s, s.host, "RangeSlider", UDim2.new())
	UI.trailing(s, host)
	local activeThumb: ("low" | "high")? = nil
	local function set(lo: number, hi: number, silent: boolean?)
		if s.owner:IsDestroyed() then
			return
		end
		local nextLo = normalize(lo)
		local nextHi = normalize(hi)
		if nextLo > nextHi then
			if activeThumb == "low" then
				nextLo = nextHi
			else
				nextHi = nextLo
			end
		end
		if nextLo == lowSig() and nextHi == highSig() then
			return
		end
		setLow(nextLo)
		setHigh(nextHi)
		if not silent and o.Callback then
			o.Callback(nextLo, nextHi)
		end
	end
	local display = UI.frame(s, host, "RangeValue", UDim2.new())
	local lowBox = UI.sliderNumber(s, display, "RangeLow", digits, lowSig, function(n)
		set(math.min(n, highSig()), highSig())
	end)
	local highBox = UI.sliderNumber(s, display, "RangeHigh", digits, highSig, function(n)
		set(lowSig(), math.max(n, lowSig()))
	end)
	lowBox.Size = UDim2.new(0.5, -6, 1, 0)
	highBox.Size = lowBox.Size
	highBox.Position = UDim2.new(0.5, 6, 0, 0)
	local dash = UI.label(s, display, "–", true, "RangeSeparator")
	dash.TextXAlignment = Enum.TextXAlignment.Center
	dash.Size = UDim2.new(0, 12, 1, 0)
	dash.Position = UDim2.new(0.5, -6, 0, 0)
	-- Reserve the widest endpoint pair once so dragging never moves the track.
	local formatPair = "%." .. digits .. "f – %." .. digits .. "f"
	local function pairWidth(value: number)
		local text = string.format(formatPair, value, value)
		return textService:GetTextSize(
			text,
			Theme.Typography.CaptionSize,
			Theme.Typography.Body,
			Vector2.new(10000, 34)
		).X
	end
	local valueWidth = math.max(76, math.ceil(math.max(pairWidth(min), pairWidth(max))) + 20)
	local hit = UI.frame(s, host, "RangeDrag", UDim2.new())
	local function layoutRange()
		if host.Size.X.Offset < valueWidth + 76 then
			display.Size = UDim2.new(1, 0, 0, 20)
			display.Position = UDim2.fromOffset(0, -4)
			hit.Size = UDim2.new(1, 0, 0, 22)
			hit.Position = UDim2.fromOffset(0, 14)
		else
			display.Size = UDim2.fromOffset(valueWidth, 30)
			display.Position = UDim2.new(1, -valueWidth, 0, 2)
			hit.Size = UDim2.new(1, -(valueWidth + 4), 0, 32)
			hit.Position = UDim2.fromOffset(0, 1)
		end
	end
	layoutRange()
	s.owner:Give(host:GetPropertyChangedSignal("Size"):Connect(layoutRange))
	hit.Active = true
	local bar = UI.frame(s, hit, "RangeTrack", UDim2.new(1, -4, 0, 4))
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.new(0, 2, 0.5, 0)
	bar.BackgroundTransparency = 0
	UI.round(s, bar, "Pill")
	local fill = UI.frame(s, bar, "RangeFill", UDim2.fromScale(0, 1))
	fill.BackgroundTransparency = 0
	UI.round(s, fill, "Pill")

	local function makeThumb(name: string)
		local thumb = UI.frame(s, bar, name, UDim2.fromOffset(22, 22))
		thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		thumb.ZIndex = 2
		UI.thumbShadow(s, thumb)
		local stroke = UI.surface(s, thumb, "Pill")
		local dot = UI.frame(s, thumb, "Dot", UDim2.fromOffset(10, 10))
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.BackgroundTransparency = 0
		UI.round(s, dot, "Pill")
		return thumb, stroke, dot, UI.tween(s, dot)
	end
	local lowThumb, lowStroke, lowDot, lowZoom = makeThumb("LowThumb")
	local highThumb, highStroke, highDot, highZoom = makeThumb("HighThumb")
	local scroll = host:FindFirstAncestorWhichIsA("ScrollingFrame")
	local tip = UI.label(s, bar, "", false, "RangeTip")
	tip.TextXAlignment = Enum.TextXAlignment.Center
	tip.TextSize = Theme.Typography.CaptionSize
	tip.AnchorPoint = Vector2.new(0.5, 1)
	tip.ZIndex = 5
	tip.Visible = false
	local tipStroke = UI.surface(s, tip, Theme.Radius.Control)
	UI.tooltipShadow(s, tip)

	UI.paint(s, function(p)
		bar.BackgroundColor3 = p.SliderTrack
		-- A disabled fill is the background color in contrast themes. Show the whole track instead.
		fill.BackgroundColor3 = if p.AccentFillDefault == p.CardFillDefault then p.SliderTrack else p.AccentFillDefault
		lowDot.BackgroundColor3 = p.AccentFillDefault
		highDot.BackgroundColor3 = p.AccentFillDefault
		lowThumb.BackgroundColor3 = p.ControlSolid
		highThumb.BackgroundColor3 = p.ControlSolid
		lowStroke.Color = p.StrokeDefault
		lowStroke.Transparency = if p.IsDark then 0 else 0.45
		highStroke.Color = lowStroke.Color
		highStroke.Transparency = lowStroke.Transparency
		UI.paintFlyout(p, tip, tipStroke)
	end)

	local dragInput: InputObject? = nil
	local hoverThumb: ("low" | "high")? = nil
	local function updateTip()
		local which = activeThumb
		tip.Visible = which ~= nil
		if not which then
			return
		end
		local val = if which == "low" then lowSig() else highSig()
		local thumb = if which == "low" then lowThumb else highThumb
		tip.Text = string.format("%." .. digits .. "f", val)
		local bounds = textService:GetTextSize(tip.Text, tip.TextSize, tip.Font, Vector2.new(1000, 28))
		tip.Size = UDim2.fromOffset(math.max(36, math.ceil(bounds.X) + 18), 28)
		local ratio = if max > min then (val - min) / (max - min) else 0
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
		local x = thumbX(ratio)
		tip.Position = UDim2.new(x.Scale, x.Offset + shift, if below then 1 else 0, if below then 14 else -14)
	end
	local function updateDots()
		local ld = if activeThumb == "low" then 8 elseif hoverThumb == "low" then 14 else 10
		local hd = if activeThumb == "high" then 8 elseif hoverThumb == "high" then 14 else 10
		lowZoom(
			{ Size = UDim2.fromOffset(ld, ld) },
			if activeThumb == "low" then Theme.Motion.Press else Theme.Motion.Control
		)
		highZoom(
			{ Size = UDim2.fromOffset(hd, hd) },
			if activeThumb == "high" then Theme.Motion.Press else Theme.Motion.Control
		)
		lowThumb.ZIndex = if activeThumb == "low" then 3 else 2
		highThumb.ZIndex = if activeThumb == "high" then 3 else 2
		updateTip()
	end
	Flux.effect(s.owner, function()
		local lo, hi = lowSig(), highSig()
		local span = max - min
		local r1 = if span > 0 then (lo - min) / span else 0
		local r2 = if span > 0 then (hi - min) / span else 1
		local x1, x2 = thumbX(r1), thumbX(r2)
		fill.Position = UDim2.new(x1, UDim.new())
		fill.Size = UDim2.new(x2 - x1, UDim.new(1, 0))
		lowThumb.Position = UDim2.new(x1, UDim.new(0.5, 0))
		highThumb.Position = UDim2.new(x2, UDim.new(0.5, 0))
		updateTip()
	end)
	local function pointerRatio(key: InputObject): number
		local inset = THUMB_INSET * s.ctx.scale()
		local travel = bar.AbsoluteSize.X - inset * 2
		return if travel > 0 then math.clamp((key.Position.X - bar.AbsolutePosition.X - inset) / travel, 0, 1) else 0
	end
	local function move(key: InputObject)
		if bar.AbsoluteSize.X <= 0 or not activeThumb then
			return
		end
		local value = min + (max - min) * pointerRatio(key)
		if activeThumb == "low" then
			set(math.min(value, highSig()), highSig())
		else
			set(lowSig(), math.max(value, lowSig()))
		end
	end
	s.owner:Give(lowThumb.MouseEnter:Connect(function()
		hoverThumb = "low"
		updateDots()
	end))
	s.owner:Give(highThumb.MouseEnter:Connect(function()
		hoverThumb = "high"
		updateDots()
	end))
	s.owner:Give(hit.MouseLeave:Connect(function()
		hoverThumb = nil
		updateDots()
	end))
	s.owner:Give(hit.InputBegan:Connect(function(key)
		if
			not dragInput
			and (key.UserInputType == Enum.UserInputType.Touch or key.UserInputType == Enum.UserInputType.MouseButton1)
		then
			local val = min + (max - min) * pointerRatio(key)
			local distLow = math.abs(val - lowSig())
			local distHigh = math.abs(val - highSig())
			activeThumb = if distLow < distHigh
				then "low"
				elseif distHigh < distLow then "high"
				elseif val < lowSig() then "low"
				else "high"
			dragInput = key
			move(key)
			updateDots()
		end
	end))
	s.owner:Give(input.InputChanged:Connect(function(key)
		local d = dragInput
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
		local d = dragInput
		if
			d
			and (
				key == d
				or (
					d.UserInputType == Enum.UserInputType.MouseButton1
					and key.UserInputType == Enum.UserInputType.MouseButton1
				)
			)
		then
			dragInput = nil
			activeThumb = nil
			updateDots()
		end
	end))
	s.owner:Give(input.WindowFocusReleased:Connect(function()
		dragInput = nil
		activeThumb = nil
		updateDots()
	end))
	UI.onDisabled(s, function()
		dragInput, activeThumb, hoverThumb = nil, nil, nil
		updateDots()
	end)
	return {
		GetValue = function(_: unknown): (number, number)
			return lowSig(), highSig()
		end,
		SetValue = function(_, lo: number, hi: number)
			set(lo, hi)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
