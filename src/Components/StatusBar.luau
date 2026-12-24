--!strict
local TweenService = game:GetService("TweenService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
export type Kind = "Info" | "Success" | "Warning" | "Error"
export type Segment = {
	Text: string?,
	Icon: string?,
	Progress: number?,
	Busy: boolean?,
	Kind: Kind?,
	Tooltip: string?,
	Separator: boolean?,
	Width: (number | "Auto")?,
}
export type Options = { Segments: { Segment } }
export type Handle = { SetSegments: (unknown, { Segment }) -> (), Destroy: (unknown) -> () }
type Cell = { key: string, scope: UI.Scope, frame: Frame, update: (Segment) -> () }
local kindIcons: { [string]: string } = {
	Info = "info",
	Success = "checkCircle",
	Warning = "warning",
	Error = "errorCircle",
}
local function iconFor(v: Segment): string
	return v.Icon or (if v.Kind then kindIcons[v.Kind] else "")
end
-- Everything that changes a cell's instances. Text, width and progress update in place.
local function signature(v: Segment): string
	if v.Separator then
		return "|"
	end
	return iconFor(v) .. "/" .. (v.Kind or "") .. (if v.Busy then "/busy" elseif v.Progress then "/bar" else "")
end
local function build(parent: UI.Scope, host: Frame, key: string, v: Segment): Cell
	local s = UI.child(parent, host)
	local frame = UI.frame(s, host, "Segment", UDim2.new())
	frame.ClipsDescendants = true
	if v.Separator then
		local line = UI.frame(s, frame, "Separator", UDim2.fromOffset(1, 16))
		line.Position = UDim2.new(0.5, 0, 0, 8)
		line.BackgroundTransparency = 0
		UI.paint(s, function(p)
			line.BackgroundColor3 = p.Divider
		end)
		return { key = key, scope = s, frame = frame, update = function() end }
	end
	local kind = v.Kind
	local icon = UI.icon(s, frame, iconFor(v), 12, 8, function(p)
		return UI.toneColor(p, kind or "Secondary")
	end, 16)
	local x = if icon then 34 else 12
	local label = UI.label(s, frame, "", true)
	label.Position = UDim2.fromOffset(x, 0)
	label.Size = UDim2.new(1, -x - 8, 1, 0)
	local fill: Frame? = nil
	if v.Busy or v.Progress then
		local bar = UI.frame(s, frame, "Progress", UDim2.new(0, 0, 0, 2))
		bar.Position = UDim2.new(0, 0, 1, -2)
		bar.BackgroundTransparency = 0
		UI.round(s, bar, "Pill")
		UI.paint(s, function(p)
			bar.BackgroundColor3 = if kind then UI.toneColor(p, kind) else p.AccentFillDefault
		end)
		fill = bar
		if v.Busy then
			bar.Size = UDim2.new(0.35, 0, 0, 2)
			local slide: Tween? = nil
			local function stop()
				if slide then
					slide:Cancel()
					slide:Destroy()
					slide = nil
				end
			end
			s.owner:Give(stop)
			Flux.effect(s.owner, function()
				stop()
				if s.ctx.continuousMotion and not s.ctx.continuousMotion() then
					bar.Position = UDim2.new(0.325, 0, 1, -2)
					return
				end
				bar.Position = UDim2.new(-0.35, 0, 1, -2)
				local tween = TweenService:Create(
					bar,
					TweenInfo.new(1.1, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut, -1),
					{ Position = UDim2.new(1, 0, 1, -2) }
				)
				slide = tween
				tween:Play()
			end)
		end
	end
	local tip: string? = nil
	UI.tooltip(s, frame, function()
		return tip or (if label.TextFits == false then label.Text else "")
	end, "Top")
	return {
		key = key,
		scope = s,
		frame = frame,
		update = function(segment)
			tip = segment.Tooltip
			label.Text = segment.Text or ""
			if fill and not segment.Busy then
				fill.Size = UDim2.new(math.clamp(segment.Progress or 0, 0, 1), 0, 0, 2)
			end
		end,
	}
end
local HEIGHT = 32
local function new(parent: UI.Scope, o: Options, closed: () -> ()): Handle
	local s = UI.child(parent)
	s.owner:Give(closed)
	local host = UI.frame(s, parent.host, "StatusBar", UDim2.new(1, 0, 0, HEIGHT))
	host.Position = UDim2.new(0, 0, 1, -HEIGHT)
	host.ClipsDescendants = true
	host.ZIndex = 5
	-- The footer edge spans the window, unlike the inset separators inside cards.
	local top = UI.frame(s, host, "Top", UDim2.new(1, 0, 0, 1))
	top.BackgroundTransparency = 0
	UI.paint(s, function(p)
		top.BackgroundColor3 = p.LayerStroke
		-- As a share of the bar. An offset under one unit is cut to nothing above 100% scale.
		top.Size = UDim2.fromScale(1, Theme.StrokeWidth / s.ctx.scale() / HEIGHT)
	end)
	local cells: { Cell } = {}
	local function width(v: Segment): number?
		if v.Width == "Auto" then
			-- Step in 8px units so counters do not shift their neighbours every update.
			local content = UI.textWidth(v.Text or "", Theme.Typography.CaptionSize)
			return math.ceil((content + (if iconFor(v) ~= "" then 34 else 12) + 12) / 8) * 8
		elseif type(v.Width) == "number" then
			return v.Width
		end
		return if v.Separator then 12 else nil
	end
	local function update(_: unknown, segments: { Segment })
		if s.owner:IsDestroyed() then
			return
		end
		while #cells > #segments do
			local cell = table.remove(cells)
			if cell then
				cell.scope.owner:Destroy()
			end
		end
		local widths: { number | false } = {}
		local units, fixed = 0, 0
		for i, v in segments do
			local w = width(v)
			widths[i] = w or false
			if w then
				fixed += w
			else
				units += 1
			end
		end
		local fraction, offset = 0, 0
		for i, v in segments do
			local key = signature(v)
			local cell = cells[i]
			if not cell or cell.key ~= key then
				if cell then
					cell.scope.owner:Destroy()
				end
				cell = build(s, host, key, v)
				cells[i] = cell
			end
			cell.update(v)
			local w = widths[i]
			local f = if w then 0 else 1 / math.max(1, units)
			local dx = if w then w else -fixed * f
			cell.frame.Size = UDim2.new(f, dx, 1, 0)
			cell.frame.Position = UDim2.new(fraction, offset, 0, 0)
			fraction += f
			offset += dx
		end
	end
	update(nil, o.Segments)
	return {
		SetSegments = update,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
