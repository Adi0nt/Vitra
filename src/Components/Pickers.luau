--!strict
local input = game:GetService("UserInputService")
local UI = require(script.Parent.Parent.Core.UI)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
export type Options = {
	Title: string,
	Description: string?,
	Icon: string?,
	Default: string?,
	Callback: ((string) -> ())?,
}
local months = {
	"January",
	"February",
	"March",
	"April",
	"May",
	"June",
	"July",
	"August",
	"September",
	"October",
	"November",
	"December",
}
local lengths = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
local function days(y: number, m: number)
	if m == 2 and y % 4 == 0 and (y % 100 ~= 0 or y % 400 == 0) then
		return 29
	end
	return lengths[m]
end
local function validDate(v: string): boolean
	local year, month, day = v:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	local y, m, d = tonumber(year) or 0, tonumber(month) or 0, tonumber(day) or 0
	return y >= 1900 and y <= 2100 and m >= 1 and m <= 12 and d >= 1 and d <= days(y, m)
end
local function validTime(v: string): boolean
	local h, m = v:match("^(%d%d):(%d%d)$")
	return (tonumber(h) or 24) < 24 and (tonumber(m) or 60) < 60
end
local function shiftMonth(year: number, month: number, delta: number): (number, number)
	local total = (year - 1900) * 12 + month - 1 + delta
	return 1900 + math.floor(total / 12), total % 12 + 1
end
local function firstWeekday(year: number, month: number): number
	-- Jan 1, 1900 was Monday. Count Gregorian leap days before this year.
	local y = year - 1
	local offset = year - 1900 + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400) - 460 + 1
	for i = 1, month - 1 do
		offset += days(year, i)
	end
	return offset % 7
end
local function center(s: UI.Scope, parent: GuiObject, text: string, name: string?)
	local label = UI.label(s, parent, text, false, name)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	return label
end
local function hairlineRule(s: UI.Scope, parent: GuiObject, name: string, pos: UDim2, size: UDim2)
	local rule = UI.frame(s, parent, name, size)
	rule.Position = pos
	rule.BackgroundTransparency = 0
	UI.paint(s, function(p)
		rule.BackgroundColor3 = p.CardStroke
	end)
	return rule
end
local function calendar(pop: UI.Scope, current: string, commit: (string) -> ())
	local year = tonumber(current:sub(1, 4)) or 2000
	local month = tonumber(current:sub(6, 7)) or 1
	local heading = UI.label(pop, pop.host, "", false, "MonthTitle")
	heading.Size = UDim2.new(1, -80, 0, 32)
	heading.Position = UDim2.fromOffset(8, 0)
	heading.FontFace = Theme.Typography.SemiBoldFace
	local prev = UI.ghostButton(pop, pop.host, "PreviousMonth", UDim2.fromOffset(32, 32))
	local nextMonth = UI.ghostButton(pop, pop.host, "NextMonth", UDim2.fromOffset(32, 32))
	prev.Position = UDim2.new(1, -68, 0, 0)
	nextMonth.Position = UDim2.new(1, -32, 0, 0)
	local function ink(p: typeof(Theme.Dark)): Color3
		return p.StrokeStrong
	end
	UI.caret(pop, prev, "caretUp", ink)
	UI.caret(pop, nextMonth, "caretDown", ink)
	UI.tooltip(pop, prev, "Previous month")
	UI.tooltip(pop, nextMonth, "Next month")
	hairlineRule(pop, pop.host, "CalendarRule", UDim2.fromOffset(0, 38), UDim2.new(1, 0, 0, 1))
	for i, day in { "Su", "Mo", "Tu", "We", "Th", "Fr", "Sa" } do
		local l = UI.label(pop, pop.host, day, false)
		l.TextSize = Theme.Typography.CaptionSize
		l.FontFace = Theme.Typography.SemiBoldFace
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.Position = UDim2.new((i - 1) / 7, 0, 0, 42)
		l.Size = UDim2.new(1 / 7, 0, 0, 26)
	end
	-- Keep six distinct hit rows even when a landscape flyout is height-limited.
	local viewport = Reactive.create(pop.owner, "ScrollingFrame", pop.host, function(f: ScrollingFrame)
		f.Name = "CalendarViewport"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Position = UDim2.fromOffset(0, 70)
		f.Size = UDim2.new(1, 0, 1, -70)
		f.ScrollingDirection = Enum.ScrollingDirection.Y
		f.CanvasSize = UDim2.new()
		f.ClipsDescendants = true
		f.Selectable = false
	end)
	UI.adaptiveScroll(pop, viewport, 3)
	local grid = UI.frame(pop, viewport, "CalendarGrid", UDim2.fromScale(1, 1))
	type Cell = { button: TextButton, stroke: UIStroke, iso: string, inMonth: boolean }
	local cells: { Cell } = {}
	local hovered: number? = nil
	local held: number? = nil
	-- Today selected is a filled circle with a second ring just inside its edge.
	local ring = UI.frame(pop, grid, "TodayRing", UDim2.fromOffset(30, 30))
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.ZIndex = 2
	ring.Visible = false
	UI.round(pop, ring, "Pill")
	local ringStroke = UI.hairline(pop.owner, ring, pop.ctx.scale)
	local today = os.date("%Y-%m-%d") :: string
	local function paintCell(index: number)
		local cell = cells[index]
		if not cell or not cell.button.Visible then
			return
		end
		local p = UI.palette(pop)
		local chosen = cell.iso == current
		local isToday = cell.iso == today
		local down = held == index
		local hot = hovered == index or down
		-- WinUI fills today and outlines the selected day.
		if isToday then
			cell.button.BackgroundTransparency = 0
			cell.button.BackgroundColor3 = if down
				then p.AccentFillPressed
				elseif hot then p.AccentFillHover
				else p.AccentFillDefault
			cell.button.TextColor3 = p.TextOnAccent
			ringStroke.Color = p.TextOnAccent
			ring.Position = cell.button.Position
			ring.Visible = chosen
		else
			cell.button.BackgroundTransparency = if down
				then p.SubtleFillPressedTransparency
				elseif hot then p.SubtleFillHoverTransparency
				else 1
			cell.button.BackgroundColor3 = if down then p.SubtleFillPressed else p.SubtleFillHover
			-- Days of other months are quieter until the pointer reaches them.
			cell.button.TextColor3 = if chosen
				then (if down then p.AccentTextPressed else p.AccentText)
				elseif down then (if cell.inMonth then p.TextSecondary else p.TextTertiary)
				elseif cell.inMonth or hot then p.TextPrimary
				else p.TextSecondary
		end
		cell.stroke.Color = if hot then p.AccentFillHover else p.AccentFillDefault
		cell.stroke.Transparency = if chosen and not isToday then 0 else 1
	end
	local compactMonth = false
	local function monthTitle(): string
		local name = months[month]
		return (if compactMonth then name:sub(1, 3) else name) .. " " .. tostring(year)
	end
	local function render()
		local rawW = pop.host.AbsoluteSize.X / pop.ctx.scale()
		compactMonth = rawW > 0 and rawW < 185
		heading.Text = monthTitle()
		ring.Visible = false
		prev.Visible = year > 1900 or month > 1
		nextMonth.Visible = year < 2100 or month < 12
		local lead = firstWeekday(year, month)
		local monthDays = days(year, month)
		local prevYear, prevMonth = shiftMonth(year, month, -1)
		local prevDays = if prevYear >= 1900 then days(prevYear, prevMonth) else 0
		local nextYear, nextMonthNum = shiftMonth(year, month, 1)
		for index = 1, 42 do
			local slot = index - 1
			local cellYear, cellMonth, cellDay = year, month, slot - lead + 1
			local inMonth = true
			if cellDay < 1 then
				inMonth = false
				cellYear, cellMonth, cellDay = prevYear, prevMonth, prevDays + cellDay
			elseif cellDay > monthDays then
				inMonth = false
				cellYear, cellMonth, cellDay = nextYear, nextMonthNum, cellDay - monthDays
			end
			local cell = cells[index]
			local valid = cellYear >= 1900 and cellYear <= 2100 and cellDay >= 1
			cell.inMonth = inMonth
			cell.button.Visible = valid
			if valid then
				cell.iso = string.format("%04d-%02d-%02d", cellYear, cellMonth, cellDay)
				cell.button.Name = if inMonth then "Day" .. cellDay else "Adj" .. cell.iso
				cell.button.Text = tostring(cellDay)
				if cell.iso == current then
					pop.initialSelection = cell.button
				end
				paintCell(index)
			else
				cell.iso = ""
			end
		end
	end
	for index = 1, 42 do
		local slot = index - 1
		local b = Reactive.create(pop.owner, "TextButton", grid, function(v: TextButton)
			v.Name = "Cell" .. index
			v.AnchorPoint = Vector2.new(0.5, 0.5)
			v.Position = UDim2.fromScale((slot % 7 + 0.5) / 7, (math.floor(slot / 7) + 0.5) / 6)
			v.Size = UDim2.fromOffset(34, 34)
			v.AutoButtonColor = false
			v.BorderSizePixel = 0
			v.Text = ""
			v.TextSize = Theme.Typography.BodySize
			v.FontFace = Theme.Typography.BodyFace
		end)
		UI.round(pop, b, "Pill")
		UI.focusRing(pop, b, "Pill")
		local stroke = UI.hairline(pop.owner, b, pop.ctx.scale)
		stroke.Transparency = 1
		local cell: Cell = { button = b, stroke = stroke, iso = "", inMonth = true }
		cells[index] = cell
		pop.owner:Connect(b.MouseEnter, function()
			hovered = index
			paintCell(index)
		end)
		pop.owner:Connect(b.MouseLeave, function()
			if hovered == index then
				hovered = nil
			end
			if held == index then
				held = nil
			end
			paintCell(index)
		end)
		pop.owner:Connect(b.MouseButton1Down, function()
			held = index
			paintCell(index)
		end)
		pop.owner:Connect(b.MouseButton1Up, function()
			held = nil
			paintCell(index)
		end)
		pop.owner:Connect(b.Activated, function()
			if b.Visible and cell.iso ~= "" then
				commit(cell.iso)
			end
		end)
	end
	local slide = UI.tween(pop, grid)
	local function change(delta: number)
		local n = math.clamp((year - 1900) * 12 + month - 1 + delta, 0, 201 * 12 - 1)
		month = n % 12 + 1
		year = 1900 + math.floor(n / 12)
		hovered, held = nil, nil
		render()
		grid.Position = UDim2.fromOffset(0, delta * 7)
		slide({ Position = UDim2.new() }, Theme.Motion.Slide)
	end
	pop.owner:Connect(prev.Activated, function()
		change(-1)
	end)
	pop.owner:Connect(nextMonth.Activated, function()
		change(1)
	end)
	Reactive.effect(pop.owner, render)
	local function resize()
		local available = viewport.AbsoluteSize / pop.ctx.scale()
		local rawW = available.X
		local height = math.max(6 * 24, math.floor(available.Y))
		viewport.ScrollingEnabled = height > available.Y
		viewport.CanvasSize = UDim2.fromOffset(0, height)
		grid.Size = UDim2.new(1, 0, 0, height)
		local diameter = math.clamp(math.floor(math.min(rawW / 7, height / 6)) - 2, 1, 40)
		for _, cell in cells do
			cell.button.Size = UDim2.fromOffset(diameter, diameter)
		end
		ring.Size = UDim2.fromOffset(math.max(1, diameter - 4), math.max(1, diameter - 4))
		local nextCompact = rawW > 0 and rawW < 185
		if nextCompact ~= compactMonth then
			compactMonth = nextCompact
			heading.Text = monthTitle()
		end
	end
	pop.owner:Connect(viewport:GetPropertyChangedSignal("AbsoluteSize"), resize)
	resize()
	return function(value: string)
		current = value
		year = tonumber(value:sub(1, 4)) :: number
		month = tonumber(value:sub(6, 7)) :: number
		render()
	end
end

local function inline(parent: UI.Scope, o: Options)
	local current = o.Default or os.date("%Y-%m-%d") :: string
	assert(validDate(current), "Invalid calendar default")
	local s = UI.row(parent, o.Title, 0)
	s.host.Size = UDim2.new(1, 0, 0, 382)
	local title = UI.label(s, s.host, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.Position = UDim2.fromOffset(16, 10)
	title.Size = UDim2.new(1, -110, 0, 24)
	local today = UI.ghostButton(s, s.host, "Today", UDim2.fromOffset(72, 28))
	today.Position = UDim2.new(1, -84, 0, 8)
	today.Text = "Today"
	today.TextSize = Theme.Typography.BodySize
	today.FontFace = Theme.Typography.BodyFace
	UI.paint(s, function(p)
		today.TextColor3 = p.AccentText
	end)
	local body = UI.frame(s, s.host, "CalendarView", UDim2.new(1, -32, 0, 328))
	body.Position = UDim2.new(0.5, 0, 0, 42)
	body.AnchorPoint = Vector2.new(0.5, 0)
	local function layoutHeader()
		local rawW = s.host.AbsoluteSize.X / s.ctx.scale()
		if rawW > 0 and rawW < 220 then
			s.host.Size = UDim2.new(1, 0, 0, 408)
			title.Size = UDim2.new(1, -32, 0, 24)
			today.Position = UDim2.fromOffset(12, 34)
			body.Position = UDim2.new(0.5, 0, 0, 68)
		else
			s.host.Size = UDim2.new(1, 0, 0, 382)
			title.Size = UDim2.new(1, -110, 0, 24)
			today.Position = UDim2.new(1, -84, 0, 8)
			body.Position = UDim2.new(0.5, 0, 0, 42)
		end
	end
	layoutHeader()
	s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), layoutHeader)
	Reactive.create(s.owner, "UISizeConstraint", body, function(c: UISizeConstraint)
		c.MaxSize = Vector2.new(336, 328)
	end)
	local show: (string) -> ()
	local function set(v: string)
		if s.owner:IsDestroyed() or not validDate(v) then
			return
		end
		local changed = current ~= v
		current = v
		show(v)
		if changed and o.Callback then
			o.Callback(v)
		end
	end
	show = calendar(UI.child(s, body), current, set)
	s.owner:Connect(today.Activated, function()
		set(os.date("%Y-%m-%d") :: string)
	end)
	return {
		GetValue = function(_: unknown)
			return current
		end,
		SetValue = function(_: unknown, v: string)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

-- WinUI picker flyouts end in two equal icon buttons under a divider.
local FOOTER = 41
local function pickerFooter(pop: UI.Scope, accept: () -> ())
	hairlineRule(pop, pop.host, "PickerFooterRule", UDim2.new(0, 0, 1, -37), UDim2.new(1, 0, 0, 1))
	local function part(name: string, icon: string, right: boolean, run: () -> ())
		local b = UI.ghostButton(pop, pop.host, name, UDim2.new(0.5, -2, 0, 32))
		b.Position = UDim2.new(if right then 0.5 else 0, if right then 2 else 0, 1, -32)
		local glyph = UI.glyph(pop, b, icon, 0, 0, nil, 16)
		glyph.AnchorPoint = Vector2.new(0.5, 0.5)
		glyph.Position = UDim2.fromScale(0.5, 0.5)
		pop.owner:Connect(b.Activated, function()
			run()
		end)
		return b
	end
	local confirm = part("Accept", "check", false, accept)
	pop.initialSelection = pop.initialSelection or confirm
	part("Dismiss", "close", true, function()
		pop.owner:Destroy()
	end)
end
type Column = {
	name: string,
	x: number,
	width: number,
	-- The value this many rows away, or nil past the end of the range.
	text: (offset: number) -> string?,
	move: (delta: number) -> (),
}
-- WinUI's looping selector: the choice stays under a fixed band and the values move past it.
local function wheels(pop: UI.Scope, columns: { Column }, accept: () -> ())
	local rows: { () -> () } = {}
	local radius, rowHeight, selectedTop = 3, 40, 120
	local function refresh()
		for _, update in rows do
			update()
		end
	end
	local band = UI.frame(pop, pop.host, "PickerSelection", UDim2.new(1, 0, 0, 40))
	band.BackgroundTransparency = 0
	UI.round(pop, band, Theme.Radius.Control)
	UI.paint(pop, function(p)
		band.BackgroundColor3 = p.AccentFillDefault
	end)
	local dragging: { event: InputObject, y: number, column: Column }? = nil
	-- A drag ends over a row, which must not also count as a tap on it.
	local dragged = false
	for i, column in columns do
		if i > 1 then
			hairlineRule(pop, pop.host, "PickerColumnRule", UDim2.new(column.x, 0, 0, 0), UDim2.new(0, 1, 1, -37))
		end
		for offset = -3, 3 do
			local b = UI.ghostButton(pop, pop.host, column.name .. "Step" .. offset, UDim2.new(column.width, -2, 0, 40))
			b.FontFace = Theme.Typography.BodyFace
			b.TextSize = Theme.Typography.BodySize
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.ZIndex = 2
			UI.paint(pop, function(p)
				b.TextColor3 = if offset == 0 then p.TextOnAccent else p.TextPrimary
			end)
			table.insert(rows, function()
				local value = column.text(offset)
				b.Visible = math.abs(offset) <= radius and value ~= nil
				b.Size = UDim2.new(column.width, -2, 0, rowHeight)
				b.Position = UDim2.new(column.x, 1, 0, selectedTop + offset * rowHeight)
				b.Text = value or ""
			end)
			pop.owner:Connect(b.Activated, function()
				if b.Visible and offset ~= 0 and not dragged then
					column.move(offset)
					refresh()
				end
			end)
			pop.owner:Connect(b.InputBegan, function(event)
				dragged = false
				if
					event.UserInputType == Enum.UserInputType.Touch
					or event.UserInputType == Enum.UserInputType.MouseButton1
				then
					dragging = { event = event, y = event.Position.Y, column = column }
				end
			end)
			pop.owner:Connect(b.InputChanged, function(event)
				if event.UserInputType == Enum.UserInputType.MouseWheel then
					column.move(if event.Position.Z > 0 then -1 else 1)
					refresh()
				end
			end)
		end
	end
	pop.owner:Connect(input.InputChanged, function(event: InputObject)
		local d = dragging
		if
			d
			and (
				event == d.event
				or (
					d.event.UserInputType == Enum.UserInputType.MouseButton1
					and event.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			local pitch = rowHeight * pop.ctx.scale()
			local delta = math.round((d.y - event.Position.Y) / pitch)
			if delta ~= 0 then
				dragged = true
				d.y -= delta * pitch
				d.column.move(delta)
				refresh()
			end
		end
	end)
	pop.owner:Connect(input.InputEnded, function(event: InputObject)
		local d = dragging
		if d and (event == d.event or event.UserInputType == d.event.UserInputType) then
			dragging = nil
		end
	end)
	-- Reserve the footer first, then show a centered odd number of complete rows.
	local function layoutRows()
		local available = math.max(0, math.floor(pop.host.AbsoluteSize.Y / pop.ctx.scale()) - FOOTER)
		radius = if available >= 7 * 32 then 3 elseif available >= 5 * 30 then 2 else 1
		rowHeight = math.min(40, math.floor(available / (2 * radius + 1)))
		selectedTop = math.floor((available - rowHeight) / 2)
		band.Size = UDim2.new(1, 0, 0, rowHeight)
		band.Position = UDim2.fromOffset(0, selectedTop)
		refresh()
	end
	pop.owner:Connect(pop.host:GetPropertyChangedSignal("AbsoluteSize"), layoutRows)
	layoutRows()
	pickerFooter(pop, accept)
end
local function dateFields(pop: UI.Scope, current: string, commit: (string) -> ())
	local y = tonumber(current:sub(1, 4)) :: number
	local m = tonumber(current:sub(6, 7)) :: number
	local d = tonumber(current:sub(9, 10)) :: number
	local function fit()
		d = math.min(d, days(y, m))
	end
	wheels(pop, {
		{
			name = "Month",
			x = 0,
			width = 0.46,
			text = function(offset: number)
				return months[(m - 1 + offset) % 12 + 1]
			end,
			move = function(delta: number)
				m = (m - 1 + delta) % 12 + 1
				fit()
			end,
		},
		{
			name = "Day",
			x = 0.46,
			width = 0.22,
			text = function(offset: number)
				return tostring((d - 1 + offset) % days(y, m) + 1)
			end,
			move = function(delta: number)
				d = (d - 1 + delta) % days(y, m) + 1
			end,
		},
		{
			name = "Year",
			x = 0.68,
			width = 0.32,
			text = function(offset: number)
				local year = y + offset
				return if year >= 1900 and year <= 2100 then tostring(year) else nil
			end,
			move = function(delta: number)
				y = math.clamp(y + delta, 1900, 2100)
				fit()
			end,
		},
	}, function()
		commit(string.format("%04d-%02d-%02d", y, m, d))
	end)
end
local function time(pop: UI.Scope, current: string, commit: (string) -> ())
	local value = { tonumber(current:sub(1, 2)) or 0, tonumber(current:sub(4, 5)) or 0 }
	local columns: { Column } = {}
	for i, name in { "Hour", "Minute" } do
		local count = if i == 1 then 24 else 60
		columns[i] = {
			name = name,
			x = (i - 1) * 0.5,
			width = 0.5,
			text = function(offset: number)
				return string.format("%02d", (value[i] + offset) % count)
			end,
			move = function(delta: number)
				value[i] = (value[i] + delta) % count
			end,
		}
	end
	wheels(pop, columns, function()
		commit(string.format("%02d:%02d", value[1], value[2]))
	end)
end

local function new(parent: UI.Scope, o: Options, isDate: boolean, fields: boolean?)
	local valid = if isDate then validDate else validTime
	local current = o.Default or (if isDate then os.date("%Y-%m-%d") :: string else "09:00")
	assert(valid(current), "Invalid picker default")
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	-- Date and time fields are split into one segment per part. The calendar field is a single value.
	local segmented = fields == true or not isDate
	local button = UI.button(
		s,
		s.host,
		if fields then "DatePicker" elseif isDate then "CalendarDatePicker" else "TimePicker",
		false,
		if segmented then 0 else 12,
		if segmented then 0 else 36
	)
	UI.trailing(s, button, function(maxW: number, narrow: boolean)
		return if narrow then maxW elseif segmented then 220 else 184
	end)
	local display: (string) -> ()
	if segmented then
		button.Text = ""
		local labels: { TextLabel } = {}
		local names = if fields then { "MonthField", "DayField", "YearField" } else { "HourField", "MinuteField" }
		local starts = if fields then { 0, 0.46, 0.68 } else { 0, 0.5 }
		for i, x in starts do
			local label = center(s, button, "", names[i])
			label.Position = UDim2.fromScale(x, 0)
			label.Size = UDim2.fromScale((starts[i + 1] or 1) - x, 1)
			label.TextTruncate = Enum.TextTruncate.AtEnd
			labels[i] = label
			if i > 1 then
				hairlineRule(s, button, "FieldDivider", UDim2.new(x, 0, 0, 1), UDim2.new(0, 1, 1, -2))
			end
		end
		display = function(v: string)
			if not fields then
				labels[1].Text, labels[2].Text = v:sub(1, 2), v:sub(4, 5)
				return
			end
			local month = months[tonumber(v:sub(6, 7)) :: number]
			-- "September" needs 84px. Shorten every month together so the field stays steady.
			labels[1].Text = if button.Size.X.Offset * 0.46 >= 84 then month else month:sub(1, 3)
			labels[2].Text = tostring(tonumber(v:sub(9, 10)))
			labels[3].Text = v:sub(1, 4)
		end
		s.owner:Connect(button:GetPropertyChangedSignal("Size"), function()
			display(current)
		end)
	else
		button.TextXAlignment = Enum.TextXAlignment.Left
		local icon = UI.glyph(s, button, "calendar", 0, 0, function(p)
			return p.TextSecondary
		end, 16)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(1, 9, 0.5, 0)
		display = function(v: string)
			button.Text = v
		end
	end
	display(current)
	local function set(v: string)
		if s.owner:IsDestroyed() or not valid(v) then
			return
		end
		if s.ctx.popupAnchor == button then
			UI.dismiss(s.ctx)
		end
		if current == v then
			return
		end
		current = v
		display(v)
		if o.Callback then
			o.Callback(v)
		end
	end
	s.owner:Connect(button.Activated, function()
		local pop = UI.popup(
			s,
			button,
			if segmented then (if fields then 296 else 242) else 304,
			-- Seven 40px rows and the footer, or a month of 40px days.
			if segmented then 8 + 7 * 40 + FOOTER else 16 + 70 + 6 * 42,
			{ pad = if segmented then 4 else 8 }
		)
		if pop.owner:IsDestroyed() then
			return
		end
		if fields then
			dateFields(pop, current, set)
		elseif isDate then
			calendar(pop, current, set)
		else
			time(pop, current, set)
		end
	end)
	return {
		GetValue = function(_: unknown)
			return current
		end,
		SetValue = function(_, v: string)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, inline = inline })
