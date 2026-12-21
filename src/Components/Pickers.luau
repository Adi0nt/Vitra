--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Flux = require(script.Parent.Parent.Core.Flux)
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
	heading.Size = UDim2.new(1, -64, 0, 32)
	heading.Position = UDim2.fromOffset(6, 0)
	heading.FontFace = Theme.Typography.SemiBoldFace
	local prev = UI.ghostButton(pop, pop.host, "PreviousMonth", UDim2.fromOffset(28, 28))
	local nextMonth = UI.ghostButton(pop, pop.host, "NextMonth", UDim2.fromOffset(28, 28))
	prev.Position = UDim2.new(1, -58, 0, 2)
	nextMonth.Position = UDim2.new(1, -28, 0, 2)
	UI.glyph(pop, prev, "down", 6, 6, nil, 16).Rotation = 180
	UI.glyph(pop, nextMonth, "down", 6, 6, nil, 16)
	UI.tooltip(pop, prev, "Previous month")
	UI.tooltip(pop, nextMonth, "Next month")
	hairlineRule(pop, pop.host, "CalendarRule", UDim2.fromOffset(0, 36), UDim2.new(1, 0, 0, 1))
	for i, day in { "Su", "Mo", "Tu", "We", "Th", "Fr", "Sa" } do
		local l = UI.label(pop, pop.host, day, true)
		l.TextSize = Theme.Typography.CaptionSize
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.Position = UDim2.new((i - 1) / 7, 0, 0, 41)
		l.Size = UDim2.new(1 / 7, 0, 0, 22)
	end
	-- Keep six distinct hit rows even when a landscape flyout is height-limited.
	local viewport = Flux.create(pop.owner, "ScrollingFrame", pop.host, function(f: ScrollingFrame)
		f.Name = "CalendarViewport"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Position = UDim2.fromOffset(0, 65)
		f.Size = UDim2.new(1, 0, 1, -65)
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
	local today = os.date("%Y-%m-%d") :: string
	local function paintCell(index: number)
		local cell = cells[index]
		if not cell or not cell.button.Visible then
			return
		end
		local p = pop.ctx.palette()
		local chosen = cell.iso == current
		local isToday = cell.iso == today
		if chosen then
			cell.button.BackgroundTransparency = 0
			cell.button.BackgroundColor3 = p.AccentFillDefault
			cell.button.TextColor3 = p.TextOnAccent
			cell.button.FontFace = Theme.Typography.SemiBoldFace
			cell.stroke.Transparency = 1
		elseif isToday then
			cell.button.BackgroundTransparency = if hovered == index then p.SubtleFillHoverTransparency else 1
			cell.button.BackgroundColor3 = p.SubtleFillHover
			cell.button.TextColor3 = p.AccentText
			cell.button.FontFace = Theme.Typography.SemiBoldFace
			cell.stroke.Color = p.AccentFillDefault
			cell.stroke.Transparency = 0
		else
			cell.button.BackgroundTransparency = if hovered == index then p.SubtleFillHoverTransparency else 1
			cell.button.BackgroundColor3 = p.SubtleFillHover
			cell.button.TextColor3 = if cell.inMonth then p.TextPrimary else p.TextDisabled
			cell.button.FontFace = Theme.Typography.BodyFace
			cell.stroke.Transparency = 1
		end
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
		local b = Flux.create(pop.owner, "TextButton", grid, function(v: TextButton)
			v.Name = "Cell" .. index
			v.AnchorPoint = Vector2.new(0.5, 0.5)
			v.Position = UDim2.fromScale((slot % 7 + 0.5) / 7, (math.floor(slot / 7) + 0.5) / 6)
			v.Size = UDim2.fromOffset(34, 34)
			v.AutoButtonColor = false
			v.BorderSizePixel = 0
			v.Text = ""
			v.TextSize = Theme.Typography.BodySize
		end)
		UI.round(pop, b, "Pill")
		UI.focusRing(pop, b, "Pill")
		local stroke = UI.hairline(pop.owner, b, pop.ctx.scale)
		stroke.Transparency = 1
		local cell: Cell = { button = b, stroke = stroke, iso = "", inMonth = true }
		cells[index] = cell
		pop.owner:Give(b.MouseEnter:Connect(function()
			hovered = index
			paintCell(index)
		end))
		pop.owner:Give(b.MouseLeave:Connect(function()
			if hovered == index then
				hovered = nil
			end
			paintCell(index)
		end))
		pop.owner:Give(b.Activated:Connect(function()
			if b.Visible and cell.iso ~= "" then
				commit(cell.iso)
			end
		end))
	end
	local slide = UI.tween(pop, grid)
	local function change(delta: number)
		local n = math.clamp((year - 1900) * 12 + month - 1 + delta, 0, 201 * 12 - 1)
		month = n % 12 + 1
		year = 1900 + math.floor(n / 12)
		hovered = nil
		render()
		grid.Position = UDim2.fromOffset(0, delta * 7)
		slide({ Position = UDim2.new() }, Theme.Motion.Slide)
	end
	pop.owner:Give(prev.Activated:Connect(function()
		change(-1)
	end))
	pop.owner:Give(nextMonth.Activated:Connect(function()
		change(1)
	end))
	Flux.effect(pop.owner, render)
	local function resize()
		local available = viewport.AbsoluteSize / pop.ctx.scale()
		local rawW = available.X
		local height = math.max(6 * 24, math.floor(available.Y))
		viewport.ScrollingEnabled = height > available.Y
		viewport.CanvasSize = UDim2.fromOffset(0, height)
		grid.Size = UDim2.new(1, 0, 0, height)
		local diameter = math.clamp(math.floor(math.min(rawW / 7, height / 6)) - 2, 1, 34)
		for _, cell in cells do
			cell.button.Size = UDim2.fromOffset(diameter, diameter)
		end
		local nextCompact = rawW > 0 and rawW < 185
		if nextCompact ~= compactMonth then
			compactMonth = nextCompact
			heading.Text = monthTitle()
		end
	end
	pop.owner:Give(viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize))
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
	s.host.Size = UDim2.new(1, 0, 0, 344)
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
	local body = UI.frame(s, s.host, "CalendarView", UDim2.new(1, -32, 0, 290))
	body.Position = UDim2.new(0.5, 0, 0, 42)
	body.AnchorPoint = Vector2.new(0.5, 0)
	local function layoutHeader()
		local rawW = s.host.AbsoluteSize.X / s.ctx.scale()
		if rawW > 0 and rawW < 220 then
			s.host.Size = UDim2.new(1, 0, 0, 370)
			title.Size = UDim2.new(1, -32, 0, 24)
			today.Position = UDim2.fromOffset(12, 34)
			body.Position = UDim2.new(0.5, 0, 0, 68)
		else
			s.host.Size = UDim2.new(1, 0, 0, 344)
			title.Size = UDim2.new(1, -110, 0, 24)
			today.Position = UDim2.new(1, -84, 0, 8)
			body.Position = UDim2.new(0.5, 0, 0, 42)
		end
	end
	layoutHeader()
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutHeader))
	Flux.create(s.owner, "UISizeConstraint", body, function(c: UISizeConstraint)
		c.MaxSize = Vector2.new(336, 290)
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
	s.owner:Give(today.Activated:Connect(function()
		set(os.date("%Y-%m-%d") :: string)
	end))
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

local function dateFields(pop: UI.Scope, current: string, commit: (string) -> ())
	local y = tonumber(current:sub(1, 4)) :: number
	local m = tonumber(current:sub(6, 7)) :: number
	local d = tonumber(current:sub(9, 10)) :: number
	local rows: { () -> () } = {}
	local radius, rowHeight, selectedTop = 3, 34, 102
	local function refresh()
		d = math.min(d, days(y, m))
		for _, update in rows do
			update()
		end
	end
	local band = UI.frame(pop, pop.host, "DateSelection", UDim2.new(1, 0, 0, 34))
	band.BackgroundTransparency = 0
	UI.round(pop, band, Theme.Radius.Control)
	UI.paint(pop, function(p)
		band.BackgroundColor3 = p.AccentFillDefault
	end)
	for col, name in { "Month", "Day", "Year" } do
		local x = if col == 1 then 0 elseif col == 2 then 0.46 else 0.68
		local width = if col == 1 then 0.46 elseif col == 2 then 0.22 else 0.32
		for offset = -3, 3 do
			local b = UI.ghostButton(pop, pop.host, name .. "Step" .. offset, UDim2.new(width, -2, 0, 34))
			b.FontFace = if offset == 0 then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
			b.TextSize = Theme.Typography.BodySize
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.ZIndex = 2
			UI.paint(pop, function(p)
				b.TextColor3 = if offset == 0
					then p.TextOnAccent
					elseif math.abs(offset) == 3 then p.TextSecondary
					else p.TextPrimary
			end)
			local function value()
				if col == 1 then
					return (m - 1 + offset) % 12 + 1
				end
				if col == 2 then
					return (d - 1 + offset) % days(y, m) + 1
				end
				return y + offset
			end
			table.insert(rows, function()
				local n = value()
				b.Visible = math.abs(offset) <= radius and (col ~= 3 or (n >= 1900 and n <= 2100))
				b.Size = UDim2.new(width, -2, 0, rowHeight)
				b.Position = UDim2.new(x, 1, 0, selectedTop + offset * rowHeight)
				b.Text = if col == 1 then months[n] else tostring(n)
			end)
			pop.owner:Give(b.Activated:Connect(function()
				if not b.Visible or offset == 0 then
					return
				end
				if col == 1 then
					m = value()
				elseif col == 2 then
					d = value()
				else
					y = value()
				end
				refresh()
			end))
		end
	end
	-- Reserve the footer first, then show a centered odd number of complete rows.
	local function layoutRows()
		local available = math.max(0, math.floor(pop.host.AbsoluteSize.Y / pop.ctx.scale()) - 56)
		radius = if available >= 7 * 32 then 3 elseif available >= 5 * 30 then 2 else 1
		rowHeight = math.min(34, math.floor(available / (2 * radius + 1)))
		selectedTop = math.floor((available - rowHeight) / 2)
		band.Size = UDim2.new(1, 0, 0, rowHeight)
		band.Position = UDim2.fromOffset(0, selectedTop)
		refresh()
	end
	pop.owner:Give(pop.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutRows))
	layoutRows()
	hairlineRule(pop, pop.host, "DateFooterRule", UDim2.new(0, 0, 1, -50), UDim2.new(1, 0, 0, 1))
	local confirm = UI.button(pop, pop.host, "Set date", true)
	pop.initialSelection = confirm
	local cancel = UI.button(pop, pop.host, "Cancel", false)
	confirm.Size = UDim2.new(0.5, -4, 0, 34)
	cancel.Size = confirm.Size
	confirm.Position = UDim2.new(0, 0, 1, -34)
	cancel.Position = UDim2.new(0.5, 4, 1, -34)
	pop.owner:Give(confirm.Activated:Connect(function()
		commit(string.format("%04d-%02d-%02d", y, m, d))
	end))
	pop.owner:Give(cancel.Activated:Connect(function()
		pop.owner:Destroy()
	end))
end
local function time(pop: UI.Scope, current: string, commit: (string) -> ())
	local hour = tonumber(current:sub(1, 2)) or 0
	local minute = tonumber(current:sub(4, 5)) or 0
	local function column(hours: boolean)
		local value, write = Flux.signal(if hours then hour else minute)
		local title = UI.label(pop, pop.host, if hours then "Hour" else "Minute", true)
		title.Position = UDim2.fromScale(if hours then 0 else 0.5, 0)
		title.Size = UDim2.new(0.5, 0, 0, 24)
		title.TextXAlignment = Enum.TextXAlignment.Center
		local scroll = UI.scroll(pop, pop.host)
		scroll.ScrollBarThickness = 2
		scroll.ScrollBarImageTransparency = 0.55
		scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
		scroll.Position = UDim2.new(if hours then 0 else 0.5, 4, 0, 32)
		scroll.Size = UDim2.new(0.5, -6, 1, -80)
		for i = 0, (if hours then 23 else 59) do
			local row = UI.ghostButton(pop, scroll, (if hours then "Hour" else "Minute") .. i, UDim2.new(1, -2, 0, 32))
			if hours and i == hour then
				pop.initialSelection = row
			end
			row.LayoutOrder = i
			local mark = UI.frame(pop, row, "Selected", UDim2.fromScale(1, 1))
			mark.BackgroundTransparency = 0
			UI.round(pop, mark, Theme.Radius.Control)
			local label = center(pop, row, string.format("%02d", i))
			label.ZIndex = 2
			UI.paint(pop, function(p)
				mark.Visible = value() == i
				mark.BackgroundColor3 = p.AccentFillDefault
				label.TextColor3 = if value() == i then p.TextOnAccent else p.TextPrimary
			end)
			pop.owner:Give(row.Activated:Connect(function()
				write(i)
				if hours then
					hour = i
				else
					minute = i
				end
			end))
		end
		local function reveal()
			local y = (value() * 36 + 16) * pop.ctx.scale() - scroll.AbsoluteSize.Y / 2
			scroll.CanvasPosition = Vector2.new(0, math.max(0, y))
		end
		pop.owner:Give(scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(reveal))
		pop.owner:Give(scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(reveal))
		reveal()
	end
	column(true)
	column(false)
	hairlineRule(pop, pop.host, "TimeHeaderRule", UDim2.fromOffset(0, 27), UDim2.new(1, 0, 0, 1))
	local colRule = hairlineRule(pop, pop.host, "TimeColumnRule", UDim2.new(0.5, 0, 0, 0), UDim2.new(0, 1, 1, -43))
	colRule.AnchorPoint = Vector2.new(0.5, 0)
	hairlineRule(pop, pop.host, "TimeFooterRule", UDim2.new(0, 0, 1, -43), UDim2.new(1, 0, 0, 1))
	local confirm = UI.button(pop, pop.host, "Set time", true)
	local cancel = UI.button(pop, pop.host, "Cancel", false)
	confirm.Position = UDim2.new(0, 0, 1, -34)
	cancel.Position = UDim2.new(0.5, 4, 1, -34)
	cancel.Size = UDim2.new(0.5, -4, 0, 34)
	confirm.Size = cancel.Size
	pop.owner:Give(confirm.Activated:Connect(function()
		commit(string.format("%02d:%02d", hour, minute))
	end))
	pop.owner:Give(cancel.Activated:Connect(function()
		pop.owner:Destroy()
	end))
end

local function new(parent: UI.Scope, o: Options, isDate: boolean, fields: boolean?)
	local valid = if isDate then validDate else validTime
	local current = o.Default or (if isDate then os.date("%Y-%m-%d") :: string else "09:00")
	assert(valid(current), "Invalid picker default")
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local button = UI.button(
		s,
		s.host,
		if fields then "DatePicker" elseif isDate then "CalendarDatePicker" else "TimePicker",
		false,
		if fields then 0 else 10,
		if fields then 0 else 34
	)
	UI.trailing(s, button, function(maxW: number, narrow: boolean)
		return if narrow then maxW elseif fields then 220 elseif isDate then 184 else 140
	end)
	local display: (string) -> ()
	if fields then
		button.Text = ""
		local labels: { TextLabel } = {}
		for i, x in { 0, 0.46, 0.68 } do
			local label =
				center(s, button, "", if i == 1 then "MonthField" elseif i == 2 then "DayField" else "YearField")
			label.Position = UDim2.fromScale(x, 0)
			label.Size = UDim2.fromScale(if i == 1 then 0.46 elseif i == 2 then 0.22 else 0.32, 1)
			label.TextTruncate = Enum.TextTruncate.AtEnd
			labels[i] = label
			if i > 1 then
				hairlineRule(s, button, "FieldDivider", UDim2.new(x, 0, 0, 1), UDim2.new(0, 1, 1, -2))
			end
		end
		display = function(v: string)
			local month = months[tonumber(v:sub(6, 7)) :: number]
			-- "September" needs 84px. Shorten every month together so the field stays steady.
			labels[1].Text = if button.Size.X.Offset * 0.46 >= 84 then month else month:sub(1, 3)
			labels[2].Text = tostring(tonumber(v:sub(9, 10)))
			labels[3].Text = v:sub(1, 4)
		end
		s.owner:Give(button:GetPropertyChangedSignal("Size"):Connect(function()
			display(current)
		end))
	else
		button.TextXAlignment = Enum.TextXAlignment.Left
		local icon = UI.glyph(s, button, if isDate then "calendar" else "clock", 0, 0, nil, 18)
		icon.Position = UDim2.new(1, 7, 0, 8)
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
	s.owner:Give(button.Activated:Connect(function()
		local pop = UI.popup(s, button, if isDate then 296 else 228, if isDate then 314 else 274, { pad = 10 })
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
	end))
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
