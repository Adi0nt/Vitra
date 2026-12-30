--!strict
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type PipsOptions = {
	Title: string,
	Description: string?,
	Icon: string?,
	Count: number,
	Default: number?,
	Wrap: boolean?,
	Callback: ((number) -> ())?,
}

export type SegmentedItem = string | { Title: string, Icon: string? }
export type SegmentedOptions = {
	Title: string,
	Description: string?,
	Icon: string?,
	Values: { SegmentedItem },
	Default: string?,
	Callback: ((string) -> ())?,
}

local function pipsPager(parent: UI.Scope, o: PipsOptions)
	local count = math.max(1, math.floor(o.Count))
	local initial = math.clamp(math.floor(o.Default or 1), 1, count)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local host = UI.frame(s, s.host, "PipsPager", UDim2.new())
	local read, write = Reactive.signal(initial)
	local pipOwner = s.owner:Extend()

	local function layoutHost(maxW: number, narrow: boolean): number
		local ideal = math.min(count * 16 + 64, maxW)
		return if narrow then maxW else ideal
	end
	local refresh = UI.trailing(s, host, layoutHost)
	local prevBtn = UI.plainButton(s, host, "PrevPage", UDim2.fromOffset(28, 28))
	prevBtn.AnchorPoint = Vector2.new(0, 0.5)
	prevBtn.Position = UDim2.fromScale(0, 0.5)
	local nextBtn = UI.plainButton(s, host, "NextPage", UDim2.fromOffset(28, 28))
	nextBtn.AnchorPoint = Vector2.new(1, 0.5)
	nextBtn.Position = UDim2.fromScale(1, 0.5)
	-- These buttons have no fill in WinUI. Only the caret changes color.
	local function caret(button: TextButton, name: string, available: () -> boolean)
		local hover = UI.pointer(s, button)
		UI.caret(s, button, name, function(p)
			return if not available()
				then p.StrokeStrongDisabled
				elseif hover() then p.TextSecondary
				else p.StrokeStrong
		end)
	end
	caret(prevBtn, "caretLeft", function()
		return o.Wrap == true or read() > 1
	end)
	caret(nextBtn, "caretRight", function()
		return o.Wrap == true or read() < count
	end)
	UI.tooltip(s, prevBtn, "Previous page")
	UI.tooltip(s, nextBtn, "Next page")
	local strip = UI.frame(s, host, "Pips", UDim2.new(1, -60, 1, 0))
	strip.Position = UDim2.fromOffset(30, 0)
	Reactive.create(s.owner, "UIListLayout", strip, function(l: UIListLayout)
		l.FillDirection = Enum.FillDirection.Horizontal
		l.HorizontalAlignment = Enum.HorizontalAlignment.Center
		l.VerticalAlignment = Enum.VerticalAlignment.Center
		l.SortOrder = Enum.SortOrder.LayoutOrder
	end)

	local function set(nextIndex: number)
		if s.owner:IsDestroyed() then
			return
		end
		local idx = math.clamp(math.floor(nextIndex), 1, count)
		if idx == read() then
			return
		end
		write(idx)
		if o.Callback then
			o.Callback(idx)
		end
	end
	local function step(delta: number)
		local target = read() + delta
		if o.Wrap then
			target = (target - 1) % count + 1
		end
		set(target)
	end
	local function rebuildPips()
		pipOwner:Clean()
		local sub: UI.Scope = { owner = pipOwner, ctx = s.ctx, host = strip }
		for i = 1, count do
			local btn = UI.plainButton(sub, strip, "Pip_" .. i, UDim2.fromOffset(16, 20))
			btn.LayoutOrder = i
			local dot = UI.frame(sub, btn, "Dot", UDim2.fromOffset(4, 4))
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Position = UDim2.fromScale(0.5, 0.5)
			dot.BackgroundTransparency = 0
			UI.round(sub, dot, "Pill")
			local tween = UI.tween(sub, dot)
			local hover, setHover = Reactive.signal(false)
			Reactive.effect(pipOwner, function()
				local active = read() == i
				local p = UI.palette(s)
				dot.BackgroundColor3 = if hover() then p.TextSecondary else p.StrokeStrong
				local d = if active then 6 elseif hover() then 5 else 4
				tween({ Size = UDim2.fromOffset(d, d) }, Theme.Motion.Control)
			end)
			pipOwner:Connect(btn.MouseEnter, function()
				setHover(true)
			end)
			pipOwner:Connect(btn.MouseLeave, function()
				setHover(false)
			end)
			pipOwner:Connect(btn.Activated, function()
				set(i)
			end)
		end
		refresh()
	end
	Reactive.effect(s.owner, function()
		prevBtn.Interactable = o.Wrap == true or read() > 1
		nextBtn.Interactable = o.Wrap == true or read() < count
	end)
	s.owner:Connect(prevBtn.Activated, function()
		step(-1)
	end)
	s.owner:Connect(nextBtn.Activated, function()
		step(1)
	end)
	rebuildPips()
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: number)
			set(v)
		end,
		SetCount = function(_, nextCount: number)
			if s.owner:IsDestroyed() then
				return
			end
			count = math.max(1, math.floor(nextCount))
			if read() > count then
				write(count)
			end
			rebuildPips()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function segmented(parent: UI.Scope, o: SegmentedOptions)
	local names: { string } = {}
	local icons: { string? } = {}
	local indices: { [string]: number } = {}
	for i, entry in o.Values do
		local title = if type(entry) == "string" then entry else entry.Title
		local icon = if type(entry) == "string" then nil else entry.Icon
		assert(title:find("%S") and not indices[title], "Segmented requires unique labels")
		names[i] = title
		icons[i] = icon
		indices[title] = i
	end
	local initial = o.Default or names[1]
	assert(indices[initial], "Segmented requires a valid selection")
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local track = UI.frame(s, s.host, "Segmented", UDim2.new())
	track.BackgroundTransparency = 0
	local trackStroke = UI.surface(s, track, Theme.Radius.Control)
	local itemWidths: { number } = {}
	local totalIdeal = 6
	for i, name in names do
		local hasIcon = icons[i] ~= nil and icons[i] ~= ""
		local textW = math.ceil(
			UI.measure(name, Theme.Typography.BodySize, Theme.Typography.Heading, Vector2.new(300, 28)).X
		)
		local w = math.max(48, textW + (if hasIcon then 38 else 22))
		itemWidths[i] = w
		totalIdeal += w
	end
	UI.trailing(s, track, function(maxW: number, narrow: boolean)
		return if narrow then maxW else math.min(totalIdeal, maxW)
	end)
	local thumb = UI.frame(s, track, "ActiveSegment", UDim2.new(1 / #names, -6, 1, -6))
	thumb.Position = UDim2.fromOffset(3, 3)
	thumb.BackgroundTransparency = 0
	thumb.ZIndex = 1
	local thumbStroke = UI.surface(s, thumb, Theme.Radius.Control - 1)
	local pill = UI.frame(s, thumb, "SegmentIndicator", UDim2.fromOffset(16, 3))
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.fromScale(0.5, 1)
	pill.BackgroundTransparency = 0
	UI.round(s, pill, "Pill")
	local read, write = Reactive.signal(initial)
	local slide, cancel = UI.tween(s, thumb)
	local function placeThumb(snap: boolean)
		local i = indices[read()]
		local w = if track.AbsoluteSize.X > 0 then track.AbsoluteSize.X / s.ctx.scale() else totalIdeal
		local slot = (w - 6) / #names
		local goalPos = UDim2.fromOffset(3 + math.round((i - 1) * slot), 3)
		local goalSize = UDim2.new(0, math.max(1, math.round(slot)), 1, -6)
		if snap then
			cancel()
			thumb.Position = goalPos
			thumb.Size = goalSize
		else
			slide({ Position = goalPos, Size = goalSize }, Theme.Motion.Control)
		end
	end
	local function set(v: string)
		if s.owner:IsDestroyed() or not indices[v] or read() == v then
			return
		end
		write(v)
		placeThumb(false)
		if o.Callback then
			o.Callback(v)
		end
	end
	UI.paint(s, function(p)
		track.BackgroundColor3 = p.ControlAlt
		trackStroke.Color = p.StrokeDefault
		thumb.BackgroundColor3 = p.ControlFillDefault
		thumbStroke.Color = p.StrokeDefault
		pill.BackgroundColor3 = p.AccentFillDefault
	end)
	for i, name in names do
		local btn = UI.ghostButton(s, track, "Seg_" .. name, UDim2.new(1 / #names, -6, 1, -6))
		btn.Position = UDim2.new((i - 1) / #names, 3, 0, 3)
		btn.ZIndex = 2
		local icon = icons[i]
		local hasIcon = icon ~= nil and icon ~= ""
		local lbl = UI.label(s, btn, name, false)
		lbl.TextSize = Theme.Typography.BodySize
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		local textW = math.ceil(
			UI.measure(name, Theme.Typography.BodySize, Theme.Typography.Heading, Vector2.new(300, 28)).X
		)
		local glyph: GuiObject? = nil
		if hasIcon then
			glyph = UI.icon(s, btn, icon, 0, 6, function(p)
				return if read() == name then p.TextPrimary else p.TextSecondary
			end, 16)
			local groupW = 16 + 5 + textW
			if glyph then
				glyph.AnchorPoint = Vector2.new(0.5, 0.5)
				glyph.Position = UDim2.new(0.5, -math.round((groupW - 16) / 2), 0.5, 0)
			end
			lbl.AnchorPoint = Vector2.new(0.5, 0.5)
			lbl.Position = UDim2.new(0.5, math.round((groupW - textW) / 2), 0.5, 0)
			lbl.Size = UDim2.fromOffset(textW + 2, 20)
		else
			lbl.Size = UDim2.fromScale(1, 1)
		end
		Reactive.effect(s.owner, function()
			local active = read() == name
			local p = UI.palette(s)
			lbl.TextColor3 = if active then p.TextPrimary else p.TextSecondary
		end)
		s.owner:Connect(btn.Activated, function()
			set(name)
		end)
	end
	s.owner:Connect(track:GetPropertyChangedSignal("AbsoluteSize"), function()
		placeThumb(true)
	end)
	placeThumb(true)
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: string)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ pipsPager = pipsPager, segmented = segmented })
