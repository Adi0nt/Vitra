--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Virtual = require(script.Parent.Parent.Core.VirtualWindow)
local Config = require(script.Parent.Parent.Core.Config)
local Reorder = require(script.Parent.Parent.Core.Reorder)
local Actions = require(script.Parent.Actions)
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")
export type Row = { [string]: unknown }
export type Key = string | number
export type Source = {
	Count: (Source) -> number,
	Get: (Source, number) -> Row,
	IndexOf: ((Source, Key) -> number?)?,
}
export type Direction = "Ascending" | "Descending" | "None"
export type Column = {
	Id: string,
	Header: string,
	Width: (number | string)?,
	MinWidth: number?,
	Align: Enum.TextXAlignment?,
	Sortable: boolean?,
	Resizable: boolean?,
	Reorderable: boolean?,
	Hidden: boolean?,
	Icon: ((unknown, Row) -> string?)?,
	Tone: ((unknown, Row) -> UI.Tone?)?,
	Render: ((TextLabel, unknown, Row) -> ())?,
	Format: ((unknown) -> string)?,
	CommitEdit: ((Row, string, number) -> ())?,
}
export type Options = {
	Id: string?,
	Config: Config.Config?,
	Columns: { Column },
	Items: { Row }?,
	DataSource: Source?,
	Height: (number | "Fill")?,
	MinHeight: number?,
	Compact: boolean?,
	AlternatingRows: boolean?,
	Dividers: boolean?,
	Loading: boolean?,
	EmptyText: string?,
	EmptyTitle: string?,
	EmptyIcon: string?,
	Key: ((Row) -> Key?)?,
	Copy: ((string) -> ())?,
	HeaderMenu: boolean?,
	ClientSort: boolean?,
	FrozenColumns: number?,
	ReorderColumns: boolean?,
	ColumnsReordered: (({ string }) -> ())?,
	GroupBy: ((Row) -> string)?,
	AutoSizeSample: number?,
	DragSelect: boolean?,
	SelectionMode: ("Extended" | "Single")?,
	Disabled: ((number, Row) -> boolean)?,
	SortChanged: ((string, Direction) -> ())?,
	SelectionChanged: (({ number }) -> ())?,
	RowClicked: ((number, Row) -> ())?,
	CellClicked: ((number, Row, string) -> ())?,
	RowInvoked: ((number, Row) -> ())?,
	RowExpand: ((number, Row, boolean) -> ())?,
	RowContextRequested: ((number, Vector2) -> ())?,
	RowMenu: ((number, Row) -> { Actions.MenuItem })?,
	CellTooltip: boolean?,
}
export type Handle = {
	Destroy: (unknown) -> (),
	Refresh: (unknown, boolean?) -> (),
	ScrollIntoView: (unknown, number) -> (),
	GetSelected: (unknown) -> { number },
	SetSelected: (unknown, { number }) -> (),
	SetLoading: (unknown, boolean) -> (),
	SetEmpty: (unknown, string?, string?) -> (),
	SetColumnWidth: (unknown, string, number) -> (),
	GetColumnWidth: (unknown, string) -> number?,
	Sort: (unknown, string) -> (),
	SetSort: (unknown, string, Direction) -> (),
	GetSort: (unknown) -> (string?, Direction),
	SetColumnVisible: (unknown, string, boolean) -> (),
	IsColumnVisible: (unknown, string) -> boolean,
	FitColumn: (unknown, string) -> (),
	GetColumnOrder: (unknown) -> { string },
	SetColumnOrder: (unknown, { string }) -> (),
	CopySelection: (unknown) -> string,
	GetRow: (unknown, number) -> Row,
	BeginEdit: (unknown, number, string) -> boolean,
	SetGroupExpanded: (unknown, string, boolean) -> (),
}
local navigationKeys: { [Enum.KeyCode]: boolean } = {}
for _, key in
	{
		Enum.KeyCode.Up,
		Enum.KeyCode.Down,
		Enum.KeyCode.Left,
		Enum.KeyCode.Right,
		Enum.KeyCode.DPadUp,
		Enum.KeyCode.DPadDown,
		Enum.KeyCode.DPadLeft,
		Enum.KeyCode.DPadRight,
		Enum.KeyCode.PageUp,
		Enum.KeyCode.PageDown,
		Enum.KeyCode.Home,
		Enum.KeyCode.End,
		Enum.KeyCode.Tab,
		Enum.KeyCode.Space,
		Enum.KeyCode.Return,
		Enum.KeyCode.ButtonA,
	}
do
	navigationKeys[key] = true
end
-- Remembering keys costs one read per row, so very large selections stay positional.
local MAX_TRACKED = 1000
type Decorator = (UI.Scope, TextButton) -> (Row) -> ()
local function new(parent: UI.Scope, o: Options, decorate: Decorator?): Handle
	local pitch = if o.Compact then 32 else 40
	local height = math.max(pitch, (if type(o.Height) == "number" then o.Height else 320) - 32)
	local s = UI.row(parent, "DataGrid", 0)
	s.host.Size = UDim2.new(1, 0, 0, height + 32)
	local header = UI.frame(s, s.host, "Headers", UDim2.new(1, 0, 0, 32))
	header.ClipsDescendants = true
	local strip = UI.frame(s, header, "Columns", UDim2.new())
	local empty = UI.frame(s, s.host, "EmptyState", UDim2.new(1, 0, 0, height))
	empty.Position = UDim2.fromOffset(0, 32)
	local setEmpty: (string?, string?) -> ()
	do
		local stack = UI.list(s, empty, 4)
		stack.HorizontalAlignment = Enum.HorizontalAlignment.Center
		stack.VerticalAlignment = Enum.VerticalAlignment.Center
		local icon = UI.icon(s, empty, o.EmptyIcon, 0, 0, function(p)
			return p.TextSecondary
		end, 32)
		if icon then
			icon.LayoutOrder = 1
		end
		local title = UI.label(s, empty, "", false, "EmptyTitle")
		title.LayoutOrder = 2
		title.FontFace = Theme.Typography.SemiBoldFace
		title.TextXAlignment = Enum.TextXAlignment.Center
		title.Size = UDim2.new(1, -24, 0, 22)
		local text = UI.label(s, empty, "", true, "EmptyText")
		text.LayoutOrder = 3
		text.TextXAlignment = Enum.TextXAlignment.Center
		text.TextWrapped = true
		text.TextTruncate = Enum.TextTruncate.None
		text.AutomaticSize = Enum.AutomaticSize.Y
		text.Size = UDim2.new(1, -24, 0, 18)
		Flux.create(s.owner, "UISizeConstraint", text, function(c: UISizeConstraint)
			c.MaxSize = Vector2.new(360, 10000)
		end)
		setEmpty = function(heading: string?, message: string?)
			title.Text = heading or ""
			title.Visible = title.Text ~= ""
			text.Text = message or (if title.Visible then "" else "No items")
			text.Visible = text.Text ~= ""
		end
		setEmpty(o.EmptyTitle, o.EmptyText or "No items")
	end
	local bar = UI.frame(s, s.host, "Loading", UDim2.new(1, 0, 0, 3))
	bar.ZIndex = 5
	bar.ClipsDescendants = true
	local fill = UI.frame(s, bar, "Progress", UDim2.fromScale(0.35, 1))
	fill.BackgroundTransparency = 0
	UI.paint(s, function(p)
		fill.BackgroundColor3 = p.AccentFillDefault
	end)
	UI.round(s, fill, "Pill")
	local rule = UI.frame(s, header, "HeaderRule", UDim2.new())
	rule.AnchorPoint = Vector2.new(0, 1)
	rule.Position = UDim2.fromScale(0, 1)
	rule.BackgroundTransparency = 0
	UI.paint(s, function(p)
		rule.BackgroundColor3 = p.Divider
		-- One screen pixel as a share of the header. An offset of 1 can round to two.
		rule.Size = UDim2.fromScale(1, Theme.StrokeWidth / s.ctx.scale() / 32)
	end)
	local loading, setLoading = Flux.signal(o.Loading == true)
	local anim: Tween? = nil
	local function stop()
		if anim then
			anim:Cancel()
			anim:Destroy()
			anim = nil
		end
	end
	s.owner:Give(stop)
	local items: { Row } = o.Items or {}
	local source = o.DataSource
	local count = 0
	local order: { number } = {}
	local groups: { [number]: string } = {}
	local collapsed: { [string]: boolean } = {}
	local refresh: (boolean?) -> ()
	local sortId, direction = "", "None" :: Direction
	local function get(i: number): Row
		local group = groups[i]
		if group then
			return { Group = group, Expanded = not collapsed[group] }
		end
		return if source then source:Get(i) else items[order[i] or i]
	end
	local function enabled(i: number): boolean
		return groups[i] == nil
			and i % 1 == 0
			and i >= 1
			and i <= count
			and (not o.Disabled or not o.Disabled(i, get(i)))
	end
	local widths: { [string]: number } = {}
	local endColumn, setEndColumn = Flux.signal("")
	local manual: { [string]: number } = {}
	local headers: { TextButton } = {}
	local headings: { TextLabel } = {}
	local arrows: { GuiObject } = {}
	local hidden: { [string]: boolean } = {}
	-- Column indices in the order they are drawn.
	local sequence: { number } = {}
	for j, c in o.Columns do
		hidden[c.Id] = c.Hidden == true or nil
		sequence[j] = j
	end
	local selected, set = Flux.signal({} :: { [number]: boolean })
	local anchor, cursor = 1, 1
	local extended = o.SelectionMode == "Extended"
	-- Row identity lets a selection follow its rows through sorting and new results.
	local remembered: { [number]: Key } = {}
	local function remember()
		table.clear(remembered)
		local keyOf = o.Key
		if not keyOf then
			return
		end
		local tracked = 0
		for i in selected() do
			tracked += 1
			if tracked > MAX_TRACKED then
				table.clear(remembered)
				return
			end
			local key = keyOf(get(i))
			if key ~= nil then
				remembered[i] = key
			end
		end
	end
	local function read(): { number }
		local result: { number } = {}
		for i in selected() do
			table.insert(result, i)
		end
		table.sort(result)
		return result
	end
	local function commit(nextSet: { [number]: boolean })
		if s.owner:IsDestroyed() then
			return
		end
		local old = selected()
		local changed = false
		for i in old do
			if not nextSet[i] then
				changed = true
				break
			end
		end
		if not changed then
			for i in nextSet do
				if not old[i] then
					changed = true
					break
				end
			end
		end
		if not changed then
			return
		end
		set(nextSet)
		remember()
		if o.SelectionChanged then
			o.SelectionChanged(read())
		end
	end
	local function selectRow(i: number, ctrl: boolean, shift: boolean)
		if not enabled(i) then
			return
		end
		cursor = i
		local result = if extended and ctrl then table.clone(selected()) else {}
		if extended and shift then
			for j = math.min(i, anchor), math.max(i, anchor) do
				if enabled(j) then
					result[j] = true
				end
			end
		else
			anchor = i
			if result[i] then
				result[i] = nil
			else
				result[i] = true
			end
		end
		commit(result)
	end
	local function control(): boolean
		return input:IsKeyDown(Enum.KeyCode.LeftControl) or input:IsKeyDown(Enum.KeyCode.RightControl)
	end
	local function shift(): boolean
		return input:IsKeyDown(Enum.KeyCode.LeftShift) or input:IsKeyDown(Enum.KeyCode.RightShift)
	end
	local function invoke(i: number)
		if o.RowInvoked and enabled(i) then
			o.RowInvoked(i, get(i))
		end
	end
	local frozen = math.clamp(math.floor(o.FrozenColumns or 0), 0, math.max(0, #o.Columns - 1))
	local frozenWidth = 0
	local offset = 0
	local layers: { [Frame]: Frame } = {}
	-- Both header and row strips scroll naturally. Counter-scroll the frozen region
	-- and move the clip edge with it so text never bleeds through the first columns.
	local function layer(sub: UI.Scope, host: GuiObject): (GuiObject, GuiObject)
		if frozen == 0 then
			return host, host
		end
		local fixed = UI.frame(sub, host, "Frozen", UDim2.new())
		local clip = UI.frame(sub, host, "MovingClip", UDim2.new())
		clip.ClipsDescendants = true
		local moving = UI.frame(sub, clip, "Moving", UDim2.fromScale(1, 1))
		layers[fixed] = moving
		sub.owner:Give(function()
			layers[fixed] = nil
		end)
		return fixed, moving
	end
	local function alignLayers()
		for fixed, moving in layers do
			fixed.Position = UDim2.fromOffset(if frozenWidth > 0 then offset else 0, 0)
			fixed.Size = UDim2.new(0, frozenWidth, 1, 0)
			local clip = moving.Parent :: Frame
			clip.Position = UDim2.fromOffset(offset + frozenWidth, 0)
			clip.Size = UDim2.new(1, -frozenWidth, 1, 0)
			moving.Position = UDim2.fromOffset(-offset - frozenWidth, 0)
		end
	end
	local pinnedHeaders, movingHeaders = layer(s, strip)
	local mounted: { [number]: { TextLabel } } = {}
	local editor: UI.Scope? = nil
	local function cancelEdit()
		if editor then
			local old = editor
			editor = nil
			old.owner:Destroy()
		end
	end
	local beginEdit: (unknown, number, string) -> boolean
	local function expand(_: unknown, name: string, open: boolean)
		if s.owner:IsDestroyed() then
			return
		end
		collapsed[name] = not open
		commit({})
		refresh(true)
	end
	local selecting: number? = nil
	local dragged = false
	local lastColumn = 1
	local last, time = 0, 0
	local viewport: ScrollingFrame
	-- WinUI only draws focus for keyboard and gamepad input, around the current row.
	local rowFocus: Frame? = nil
	local keyboard = false
	-- Roblox moves the selection on arrow keys by itself. Point it back at the grid until the
	-- cursor is on the first or last row, so a gamepad can still leave. Callers defer this, because
	-- Roblox may still be handling the key that moved the cursor.
	local function holdSelection()
		if s.owner:IsDestroyed() then
			return
		end
		local sideways = if o.GroupBy or o.RowExpand then viewport else nil
		viewport.NextSelectionUp = if cursor > 1 and count > 0 then viewport else nil :: any
		viewport.NextSelectionDown = if cursor < count then viewport else nil :: any
		viewport.NextSelectionLeft = sideways :: any
		viewport.NextSelectionRight = sideways :: any
	end
	local function placeFocus()
		local ring = rowFocus
		if not ring then
			return
		end
		ring.Visible = keyboard and gui.SelectedObject == viewport and count > 0
		if ring.Visible then
			ring.Position = UDim2.fromOffset(offset + 1, (cursor - 1) * pitch + 1)
			ring.Size = UDim2.fromOffset(math.floor(viewport.AbsoluteSize.X / s.ctx.scale()) - 2, pitch - 2)
		end
	end
	local function focusPointer()
		keyboard = false
		s.ctx.pointerFocus = viewport
		gui.SelectedObject = viewport
		placeFocus()
		task.defer(holdSelection)
	end
	local window = Virtual.new(s, s.host, height, pitch, function(sub, frame)
		local row, select = UI.ghostButton(sub, frame, "GridRow", UDim2.fromScale(1, 1))
		row.Selectable = false
		local selection = UI.rowSelection(sub, row, select)
		local bindDecoration = if decorate then decorate(sub, row) else nil
		if o.Dividers then
			UI.cardDivider(sub, frame, "RowDivider")
		end
		local fixed, moving = layer(sub, row)
		local groupTitle: TextLabel? = nil
		local groupArrow: Frame? = nil
		if o.GroupBy then
			groupTitle = UI.label(sub, row, "", false, "GroupTitle")
			groupTitle.FontFace = Theme.Typography.SemiBoldFace
			groupTitle.Size = UDim2.new(1, -44, 1, 0)
			groupTitle.Position = UDim2.fromOffset(36, 0)
			groupArrow = UI.glyph(sub, row, "chevronRight", 13, math.round((pitch - 12) / 2), nil, 12)
		end
		local cells: { TextLabel } = {}
		local tones: { [number]: UI.Tone } = {}
		local glyphs: { [number]: { scope: UI.Scope, key: string, icon: GuiObject? } } = {}
		for j, c in o.Columns do
			local cell = UI.label(sub, if j <= frozen then fixed else moving, "", false, c.Id)
			cell.TextXAlignment = c.Align or Enum.TextXAlignment.Left
			cell.TextTruncate = Enum.TextTruncate.AtEnd
			if o.CellTooltip then
				UI.tooltip(sub, cell, function()
					return if cell.TextFits then "" else cell.Text
				end)
			end
			cells[j] = cell
		end
		local index = 0
		local disabled = false
		sub.owner:Give(function()
			if mounted[index] == cells then
				mounted[index] = nil
			end
		end)
		if extended and o.DragSelect ~= false then
			sub.owner:Give(row.MouseButton1Down:Connect(function()
				dragged = false
				if enabled(index) and not control() and not shift() then
					selecting = index
				end
			end))
			sub.owner:Give(row.MouseEnter:Connect(function()
				local start = selecting
				if start and enabled(index) and (index ~= start or dragged) then
					anchor = start
					dragged = true
					focusPointer()
					selectRow(index, false, true)
				end
			end))
		end
		local function paint(snap: boolean)
			local p = UI.palette(s)
			selection(selected()[index] == true, o.AlternatingRows == true and index % 2 == 0, snap)
			for j, cell in cells do
				cell.TextColor3 = if disabled then p.TextDisabled else UI.toneColor(p, tones[j])
			end
		end
		Flux.effect(sub.owner, function()
			paint(false)
		end)
		sub.owner:Give(row.Activated:Connect(function(event)
			if dragged and event and event.UserInputType == Enum.UserInputType.MouseButton1 then
				dragged = false
				return
			end
			local group = groups[index]
			if group then
				cursor = index
				focusPointer()
				expand(nil, group, collapsed[group] == true)
				return
			end
			if disabled then
				return
			end
			focusPointer()
			selectRow(index, control(), shift())
			if o.RowClicked then
				o.RowClicked(index, get(index))
			end
			local now = os.clock()
			local col = 1
			if event and event.Position then
				local x = (event.Position.X - viewport.AbsolutePosition.X) / s.ctx.scale()
				if x >= frozenWidth then
					x += offset
				end
				for _, j in sequence do
					x -= widths[o.Columns[j].Id]
					if x < 0 then
						col = j
						break
					end
				end
			end
			if o.CellClicked and o.Columns[col] then
				o.CellClicked(index, get(index), o.Columns[col].Id)
			end
			if last == index and lastColumn == col and now - time < 0.4 then
				if not o.Columns[col] or not beginEdit(nil, index, o.Columns[col].Id) then
					invoke(index)
				end
				last = 0
			else
				lastColumn = col
				last = index
				time = now
			end
		end))
		sub.owner:Give(row.InputBegan:Connect(function(event)
			if groups[index] or disabled or event.UserInputType ~= Enum.UserInputType.MouseButton2 then
				return
			end
			local pos = Vector2.new(event.Position.X, event.Position.Y)
			if o.RowContextRequested then
				o.RowContextRequested(index, pos)
			end
			if o.RowMenu then
				Actions.menuFlyout(sub, { Position = pos, Items = o.RowMenu(index, get(index)) })
			end
		end))
		return function(i: number)
			if editor and table.find(cells, editor.host :: TextLabel) then
				cancelEdit()
			end
			if mounted[index] == cells then
				mounted[index] = nil
			end
			index = i
			mounted[index] = cells
			local data = get(i)
			local group = groups[i]
			if groupTitle and groupArrow then
				row.Selectable = group ~= nil
				groupTitle.Visible = group ~= nil
				groupArrow.Visible = group ~= nil
				groupTitle.Text = group or ""
				groupArrow.Rotation = if group and not collapsed[group] then 90 else 0
				for j, cell in cells do
					cell.Visible = group == nil
					local glyph = glyphs[j]
					if glyph and glyph.icon then
						glyph.icon.Visible = group == nil
					end
				end
			end
			disabled = group == nil and o.Disabled ~= nil and o.Disabled(i, data)
			row.Interactable = not disabled
			if bindDecoration then
				bindDecoration(data)
			end
			if group then
				paint(true)
				return
			end
			local x = 0
			for _, j in sequence do
				local c = o.Columns[j]
				local cell = cells[j]
				local w = widths[c.Id]
				local value = data[c.Id]
				local shown = not hidden[c.Id]
				local tone = if c.Tone then c.Tone(value, data) else nil
				tones[j] = tone :: UI.Tone
				local inset = 0
				if c.Icon then
					local name = if shown then c.Icon(value, data) else nil
					local key = (name or "") .. "/" .. (tone or "")
					local glyph = glyphs[j]
					if not glyph or glyph.key ~= key then
						if glyph then
							glyph.scope.owner:Destroy()
						end
						local scope = UI.child(sub, cell.Parent :: GuiObject)
						glyph = {
							scope = scope,
							key = key,
							icon = UI.icon(scope, scope.host, name, 0, 0, function(p)
								return UI.toneColor(p, tone or "Secondary")
							end, 16),
						}
						glyphs[j] = glyph
					end
					if glyph.icon then
						glyph.icon.Visible = true
						glyph.icon.Position = UDim2.fromOffset(x + 12, (pitch - 16) / 2)
						inset = 24
					end
				end
				cell.Visible = shown
				cell.Position = UDim2.fromOffset(x + 12 + inset, 0)
				cell.Size = UDim2.fromOffset(math.max(0, w - 24 - inset), pitch)
				cell.Text = if c.Format then c.Format(value) elseif value == nil then "" else tostring(value)
				if c.Render then
					c.Render(cell, value, data)
				end
				x += w
			end
			paint(true)
		end
	end)
	viewport = window.view
	beginEdit = function(_: unknown, i: number, id: string)
		if s.owner:IsDestroyed() or not enabled(i) then
			return false
		end
		for j, c in o.Columns do
			local save = c.CommitEdit
			if c.Id ~= id or not save then
				continue
			end
			cancelEdit()
			window.scroll(i)
			local cell = mounted[i][j]
			if j > frozen or frozenWidth == 0 then
				local x = cell.Position.X.Offset - 12
				local visible = viewport.AbsoluteSize.X / s.ctx.scale()
				local target = math.max(0, math.min(x - frozenWidth, math.max(offset, x + widths[id] - visible)))
				viewport.CanvasPosition = Vector2.new(target, viewport.CanvasPosition.Y)
			end
			local data = get(i)
			local sub = UI.child(s, cell)
			editor = sub
			local box, shell = UI.field(sub, cell, c.Header, 8, false, "CellEditor")
			shell.ZIndex = 8
			shell.Position = UDim2.fromOffset(-10, 1)
			shell.Size = UDim2.new(1, 20, 1, -2)
			box.Text = if data[id] == nil then "" else tostring(data[id])
			sub.owner:Give(input.InputBegan:Connect(function(e)
				if e.KeyCode == Enum.KeyCode.Escape then
					cancelEdit()
				end
			end))
			sub.owner:Give(box.FocusLost:Connect(function(enter)
				if sub.owner:IsDestroyed() then
					return
				end
				local value = box.Text
				cancelEdit()
				if enter then
					save(data, value, i)
					refresh(true)
				end
			end))
			box:CaptureFocus()
			return true
		end
		return false
	end
	viewport.Selectable = true
	viewport.Position = UDim2.fromOffset(0, 32)
	-- An empty selection image hides the default Roblox outline around the whole list.
	viewport.SelectionImageObject = UI.frame(s, viewport, "NoFocusOutline", UDim2.new())
	do
		local ring = UI.frame(s, viewport, "RowFocus", UDim2.new())
		ring.ZIndex = 6
		ring.Visible = false
		UI.round(s, ring, Theme.Radius.Control)
		local stroke = UI.hairline(s.owner, ring, s.ctx.scale)
		UI.paint(s, function(p)
			stroke.Color = p.TextPrimary
			stroke.Thickness = 2 / s.ctx.scale()
		end)
		rowFocus = ring
	end
	s.owner:Give(gui:GetPropertyChangedSignal("SelectedObject"):Connect(function()
		placeFocus()
		if gui.SelectedObject == viewport then
			task.defer(holdSelection)
		end
	end))
	local function pin()
		offset = viewport.CanvasPosition.X / s.ctx.scale()
		strip.Position = UDim2.fromOffset(-offset, 0)
		alignLayers()
		placeFocus()
	end
	s.owner:Give(viewport:GetPropertyChangedSignal("CanvasPosition"):Connect(pin))
	local budget = false
	local extentOnly = false
	local function layout()
		if s.owner:IsDestroyed() then
			return
		end
		cancelEdit()
		local available = math.floor(header.AbsoluteSize.X / s.ctx.scale())
		local viewportWidth = available
		local stars = 0
		local samples: { Row } = {}
		local function measure(c: Column): number
			local w = UI.textWidth(c.Header) + 42
			local extra = if c.Icon then 48 else 24
			for i = 1, math.min(count, o.AutoSizeSample or 32) do
				if groups[i] then
					continue
				end
				local data = samples[i] or get(i)
				samples[i] = data
				local v = data[c.Id]
				w = math.max(
					w,
					UI.textWidth(if c.Format then c.Format(v) elseif v == nil then "" else tostring(v)) + extra
				)
			end
			return w
		end
		for _, c in o.Columns do
			if hidden[c.Id] then
				widths[c.Id] = 0
				continue
			end
			local w = manual[c.Id] or c.Width or "*"
			local min = math.max(28, c.MinWidth or 48)
			if type(w) == "number" then
				widths[c.Id] = math.max(min, w)
			elseif string.lower(w) == "auto" then
				if not extentOnly or not widths[c.Id] then
					widths[c.Id] = math.max(min, measure(c))
				end
			else
				widths[c.Id] = min
				stars += 1
			end
			available -= widths[c.Id]
		end
		local x = 0
		local last = ""
		for position, j in sequence do
			local c = o.Columns[j]
			if not hidden[c.Id] then
				last = c.Id
			end
			if
				not hidden[c.Id]
				and not manual[c.Id]
				and (c.Width == nil or (type(c.Width) == "string" and string.lower(c.Width) ~= "auto"))
			then
				local extra = math.floor(math.max(available, 0) / math.max(1, stars))
				widths[c.Id] += extra
				available -= extra
				stars -= 1
			end
			headers[j].Visible = not hidden[c.Id]
			headers[j].Position = UDim2.fromOffset(x, 0)
			headers[j].Size = UDim2.fromOffset(widths[c.Id], 32)
			arrows[j].Visible = sortId == c.Id and direction ~= "None"
			headings[j].Size = UDim2.new(1, if arrows[j].Visible then -40 else -24, 1, 0)
			arrows[j].Rotation = if direction == "Ascending" then 180 else 0
			headings[j].TextColor3 = if arrows[j].Visible
				then UI.palette(s).TextPrimary
				else UI.palette(s).TextSecondary
			x += widths[c.Id]
			if position == frozen then
				-- Keep at least one usable cell accessible on narrow screens.
				frozenWidth = if x + 72 <= viewportWidth then x else 0
			end
		end
		setEndColumn(last)
		strip.Size = UDim2.fromOffset(x, 32)
		empty.Visible = count == 0 and not loading()
		-- The vertical scroll bar narrows the window, so columns that exactly fill it must not
		-- count as overflow and bring up a second scroll bar.
		window.refresh(count, if x > viewportWidth then x else nil, extentOnly, budget)
		pin()
		budget = false
		extentOnly = false
	end
	refresh = function(force: boolean?)
		if s.owner:IsDestroyed() then
			return
		end
		local previous = count
		count = if source then source:Count() else #items
		if count ~= previous then
			task.defer(holdSelection)
		end
		extentOnly = source ~= nil and not force and previous > 0 and previous ~= count
		table.clear(order)
		if not source and o.ClientSort and direction ~= "None" then
			for i = 1, count do
				order[i] = i
			end
			table.sort(order, function(a, b)
				local x, y = items[a][sortId], items[b][sortId]
				if direction == "Descending" then
					x, y = y, x
				end
				if type(x) == "number" and type(y) == "number" then
					return x < y
				end
				if type(x) ~= type(y) then
					return type(x) < type(y)
				end
				return tostring(x) < tostring(y)
			end)
		end
		local groupBy = o.GroupBy
		if groupBy then
			assert(not source, "GroupBy requires array Items")
			local buckets: { [string]: { number } } = {}
			local keys: { string } = {}
			for i = 1, count do
				local original = order[i] or i
				local key = groupBy(items[original])
				if not buckets[key] then
					buckets[key] = {}
					table.insert(keys, key)
				end
				table.insert(buckets[key], original)
			end
			table.clear(groups)
			table.clear(order)
			count = 0
			for _, key in keys do
				count += 1
				groups[count] = key
				if not collapsed[key] then
					for _, idx in buckets[key] do
						count += 1
						order[count] = idx
					end
				end
			end
		end
		if o.Key and not extentOnly and next(remembered) then
			local moved: { [number]: boolean } = {}
			local cursorKey, anchorKey = remembered[cursor], remembered[anchor]
			local wanted: { [Key]: boolean? } = {}
			local missing = 0
			for _, key in remembered do
				wanted[key] = true
				missing += 1
			end
			local function place(i: number, key: Key)
				wanted[key] = nil
				missing -= 1
				moved[i] = true
				if key == cursorKey then
					cursor = i
				end
				if key == anchorKey then
					anchor = i
				end
			end
			local find = if source then source.IndexOf else nil
			if source and find then
				for _, key in table.clone(remembered) do
					local i = find(source, key)
					if i and i >= 1 and i <= count then
						place(i, key)
					end
				end
			elseif source then
				-- Without IndexOf only an unmoved row can be recognised cheaply.
				for i, key in table.clone(remembered) do
					if i <= count and o.Key(get(i)) == key then
						place(i, key)
					end
				end
			else
				for i = 1, count do
					if missing == 0 then
						break
					end
					if not groups[i] then
						local key = o.Key(get(i))
						if key ~= nil and wanted[key] then
							place(i, key)
						end
					end
				end
			end
			if missing == 0 then
				-- The same rows are selected, only their positions changed.
				set(moved)
				remember()
			else
				commit(moved)
			end
		end
		cursor = math.clamp(cursor, 1, math.max(count, 1))
		anchor = math.min(anchor, math.max(count, 1))
		local trimmed: { [number]: boolean }? = nil
		for i in selected() do
			if i > count or groups[i] or (o.Disabled and not extentOnly and not enabled(i)) then
				trimmed = trimmed or table.clone(selected())
				trimmed[i] = nil
			end
		end
		if trimmed then
			commit(trimmed)
		end
		layout()
	end
	local function setSort(_: unknown, id: string, order: Direction)
		if s.owner:IsDestroyed() or (sortId == id and direction == order) then
			return
		end
		for _, c in o.Columns do
			if c.Id == id and c.Sortable ~= false then
				direction = order
				sortId = id
				local changed = o.SortChanged
				if changed then
					changed(id, direction)
				end
				refresh(true)
				return
			end
		end
	end
	local function sort(_: unknown, id: string)
		setSort(
			nil,
			id,
			if sortId ~= id or direction == "None"
				then "Ascending"
				elseif direction == "Ascending" then "Descending"
				else "None"
		)
	end
	local function resize(_: unknown, id: string, w: number)
		manual[id] = math.round(w)
		layout()
	end
	-- Size to the rows on screen. A full scan would read every record in the source.
	local function fit(_: unknown, id: string)
		for j, c in o.Columns do
			if c.Id ~= id or hidden[id] then
				continue
			end
			local w = UI.textWidth(c.Header) + 42
			for i, cells in mounted do
				if not groups[i] then
					w = math.max(w, UI.textWidth(cells[j].Text) + (if c.Icon then 50 else 26))
				end
			end
			resize(nil, id, math.min(w, 600))
			return
		end
	end
	local function visibleColumns(): number
		local n = 0
		for _, c in o.Columns do
			if not hidden[c.Id] then
				n += 1
			end
		end
		return n
	end
	local function setVisible(_: unknown, id: string, visible: boolean)
		if s.owner:IsDestroyed() or (hidden[id] == nil) == visible or (not visible and visibleColumns() <= 1) then
			return
		end
		hidden[id] = if visible then nil else true
		layout()
	end
	local function copySelection(_: unknown): string
		local lines: { string } = {}
		for _, i in read() do
			local data = get(i)
			local fields: { string } = {}
			for _, j in sequence do
				local c = o.Columns[j]
				if not hidden[c.Id] then
					local v = data[c.Id]
					table.insert(fields, if c.Format then c.Format(v) elseif v == nil then "" else tostring(v))
				end
			end
			table.insert(lines, table.concat(fields, "\t"))
		end
		local text = table.concat(lines, "\n")
		if o.Copy and #lines > 0 then
			o.Copy(text)
		end
		return text
	end
	local function columnOrder(): { string }
		local ids: { string } = {}
		for i, j in sequence do
			ids[i] = o.Columns[j].Id
		end
		return ids
	end
	local function arrange(nextSequence: { number })
		local changed = false
		for i, j in nextSequence do
			changed = changed or sequence[i] ~= j
		end
		if not changed or s.owner:IsDestroyed() then
			return
		end
		sequence = nextSequence
		layout()
		if o.ColumnsReordered then
			o.ColumnsReordered(columnOrder())
		end
	end
	-- Frozen columns and the rest are ordered separately, so a cell never changes layer.
	local function sameRegion(a: number, b: number): boolean
		return (a <= frozen) == (b <= frozen)
	end
	-- Put column j before another, or at the end of its region.
	local function moveColumn(j: number, before: number?)
		if before == j then
			return
		end
		local nextSequence = table.clone(sequence)
		table.remove(nextSequence, table.find(nextSequence, j) :: number)
		local at = if before then table.find(nextSequence, before) else nil
		table.insert(nextSequence, at or (if j <= frozen then frozen else #nextSequence + 1), j)
		arrange(nextSequence)
	end
	local function setColumnOrder(_: unknown, ids: { string })
		local nextSequence: { number } = {}
		local placed: { [number]: boolean } = {}
		local function place(j: number)
			if not placed[j] then
				placed[j] = true
				table.insert(nextSequence, j)
			end
		end
		for _, fixed in { true, false } do
			for _, id in ids do
				for j, c in o.Columns do
					if c.Id == id and (j <= frozen) == fixed then
						place(j)
					end
				end
			end
			-- Columns that were not named keep their relative order.
			for _, j in sequence do
				if (j <= frozen) == fixed then
					place(j)
				end
			end
		end
		arrange(nextSequence)
	end
	-- The next shown column to one side, within the same region.
	local function neighbour(j: number, step: number): number?
		local i = (table.find(sequence, j) :: number) + step
		while sequence[i] and sameRegion(sequence[i], j) do
			if not hidden[o.Columns[sequence[i]].Id] then
				return sequence[i]
			end
			i += step
		end
		return nil
	end
	local function movable(j: number): boolean
		return o.ReorderColumns ~= false and o.Columns[j].Reorderable ~= false
	end
	local reorder = Reorder.new(s)
	local function dragColumn(j: number, start: Vector2): Reorder.Drag?
		local c = o.Columns[j]
		local fixed = j <= frozen
		local grab = start - headers[j].AbsolutePosition
		local ghost = Reorder.preview(s, c.Header, Vector2.new(widths[c.Id], 32))
		local target: number? = nil
		headings[j].TextTransparency = 0.6
		return {
			Scroll = if fixed and frozenWidth > 0 then nil else viewport,
			Horizontal = true,
			Inset = frozenWidth,
			Move = function(at: Vector2)
				local factor = s.ctx.scale()
				ghost.follow(Vector2.new(at.X - grab.X, header.AbsolutePosition.Y))
				-- Walk the columns as drawn to find the first whose middle is past the pointer.
				local x = (at.X - header.AbsolutePosition.X) / factor
				local left, edge = 0, 0
				target = nil
				for _, other in sequence do
					local width = widths[o.Columns[other].Id]
					if sameRegion(other, j) and width > 0 then
						local drawn = if other <= frozen and frozenWidth > 0 then left else left - offset
						if x < drawn + width / 2 then
							target, edge = other, drawn
							break
						end
						edge = drawn + width
					end
					left += width
				end
				local limit = math.max(1, header.AbsoluteSize.X / factor - 1)
				local line = math.clamp(edge, 1, limit) - 1
				ghost.mark(header.AbsolutePosition + Vector2.new(line * factor, 0), Vector2.new(2, 32))
			end,
			Finish = function(apply: boolean)
				ghost.destroy()
				headings[j].TextTransparency = 0
				if apply then
					moveColumn(j, target)
				end
			end,
		}
	end
	local function headerMenu(j: number, position: Vector2)
		local c = o.Columns[j]
		local items: { Actions.MenuItem } = {}
		if c.Sortable ~= false then
			local current: Direction = if sortId == c.Id then direction else "None"
			for _, order in { "Ascending", "Descending" } :: { Direction } do
				table.insert(items, {
					Title = "Sort " .. string.lower(order),
					Checked = current == order,
					Callback = function()
						setSort(nil, c.Id, order)
					end,
				})
			end
			table.insert(items, {
				Title = "Clear sort",
				Disabled = current == "None",
				Callback = function()
					setSort(nil, c.Id, "None")
				end,
			})
			table.insert(items, { Separator = true })
		end
		if c.Resizable ~= false then
			table.insert(items, {
				Title = "Size to fit",
				Callback = function()
					fit(nil, c.Id)
				end,
			})
		end
		if movable(j) then
			local before, after = neighbour(j, -1), neighbour(j, 1)
			table.insert(items, {
				Title = "Move left",
				Disabled = before == nil,
				Callback = function()
					moveColumn(j, before)
				end,
			})
			table.insert(items, {
				Title = "Move right",
				Disabled = after == nil,
				Callback = function()
					local beyond = sequence[(table.find(sequence, after :: number) :: number) + 1]
					moveColumn(j, if beyond and sameRegion(beyond, j) then beyond else nil)
				end,
			})
		end
		table.insert(items, {
			Title = "Hide column",
			Disabled = visibleColumns() <= 1,
			Callback = function()
				setVisible(nil, c.Id, false)
			end,
		})
		local columns: { Actions.MenuItem } = {}
		for _, index in sequence do
			local column = o.Columns[index]
			table.insert(columns, {
				Title = column.Header,
				Toggle = true,
				Checked = not hidden[column.Id],
				CheckedChanged = function(on: boolean)
					setVisible(nil, column.Id, on)
				end,
			})
		end
		table.insert(items, { Title = "Columns", Items = columns })
		Actions.menuFlyout(s, { Position = position, Items = items, AlignLeft = true })
	end
	local gripId, gripTime = "", 0
	local drag: { id: string, x: number, width: number, event: InputObject }? = nil
	for j, c in o.Columns do
		local button =
			UI.ghostButton(s, if j <= frozen then pinnedHeaders else movingHeaders, "Header_" .. c.Id, UDim2.new())
		headers[j] = button
		local label = UI.label(s, button, c.Header, false)
		headings[j] = label
		UI.paint(s, function(p)
			label.TextColor3 = p.TextSecondary
		end)
		label.TextXAlignment = c.Align or Enum.TextXAlignment.Left
		button.Selectable = c.Sortable ~= false
		label.Position = UDim2.fromOffset(12, 0)
		label.Size = UDim2.new(1, -24, 1, 0)
		local arrow = UI.glyph(s, button, "down", 0, 0, function(p)
			return p.TextSecondary
		end, 12)
		arrow.Position = UDim2.new(1, -24, 0, 10)
		arrows[j] = arrow
		s.owner:Give(button.Activated:Connect(function(event)
			if not reorder.suppressed(event) then
				sort(nil, c.Id)
			end
		end))
		if o.HeaderMenu ~= false then
			s.owner:Give(button.InputBegan:Connect(function(e)
				if e.UserInputType == Enum.UserInputType.MouseButton2 then
					headerMenu(j, Vector2.new(e.Position.X, e.Position.Y))
				end
			end))
		end
		if movable(j) then
			s.owner:Give(button.InputBegan:Connect(function(e)
				-- The resize grip owns the last few pixels.
				local edge = button.AbsolutePosition.X + button.AbsoluteSize.X - 9 * s.ctx.scale()
				if c.Resizable == false or e.Position.X < edge then
					reorder.press(e, button, function(start)
						return dragColumn(j, start)
					end)
				end
			end))
		end
		if c.Resizable ~= false then
			local grip = UI.ghostButton(s, button, "Resize_" .. c.Id, UDim2.new(0, 9, 1, 0))
			grip.Selectable = false
			UI.resizeHint(s, grip, false)
			grip.Position = UDim2.new(1, -9, 0, 0)
			grip.ZIndex = 3
			local line = UI.frame(s, grip, "Edge", UDim2.new(1 / 9, 0, 0, 16))
			local highlight = UI.tween(s, line)
			local over = false
			local function paintEdge()
				local p = UI.palette(s)
				local f = s.ctx.scale()
				local thickness = if over then math.max(2, math.round(2 * f)) else 1
				-- Nothing follows the last column, so its line only shows under the pointer.
				line.BackgroundTransparency = if over or endColumn() ~= c.Id then 0 else 1
				highlight({
					BackgroundColor3 = if over then p.AccentFillDefault else p.Divider,
					Size = UDim2.new(thickness / f / 9, 0, 0, if over then 24 else 16),
				}, Theme.Motion.Hover)
			end
			line.AnchorPoint = Vector2.new(0, 0.5)
			line.Position = UDim2.new(0, 4, 0.5, 0)
			Flux.effect(s.owner, paintEdge)
			s.owner:Give(grip.MouseEnter:Connect(function()
				over = true
				paintEdge()
			end))
			s.owner:Give(grip.MouseLeave:Connect(function()
				over = false
				paintEdge()
			end))
			s.owner:Give(grip.InputBegan:Connect(function(e)
				if
					e.UserInputType == Enum.UserInputType.MouseButton1
					or e.UserInputType == Enum.UserInputType.Touch
				then
					local now = os.clock()
					if gripId == c.Id and now - gripTime < 0.4 then
						gripId = ""
						drag = nil
						fit(nil, c.Id)
						return
					end
					gripId, gripTime = c.Id, now
					drag = { id = c.Id, x = e.Position.X, width = widths[c.Id], event = e }
				end
			end))
		end
	end
	s.owner:Give(input.WindowFocusReleased:Connect(function()
		drag = nil
		selecting = nil
		dragged = false
	end))
	s.owner:Give(input.InputChanged:Connect(function(e)
		local d = drag
		if
			d
			and (
				d.event == e
				or (
					d.event.UserInputType == Enum.UserInputType.MouseButton1
					and e.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			resize(nil, d.id, d.width + (e.Position.X - d.x) / s.ctx.scale())
		end
	end))
	s.owner:Give(input.InputEnded:Connect(function(e)
		if e.UserInputType == Enum.UserInputType.MouseButton1 then
			selecting = nil
		end
		if drag and (e == drag.event or e.UserInputType == Enum.UserInputType.MouseButton1) then
			drag = nil
		end
	end))
	-- Header ink follows the theme and the sorted column.
	Flux.effect(s.owner, function()
		local p = UI.palette(s)
		for j, heading in headings do
			heading.TextColor3 = if arrows[j].Visible then p.TextPrimary else p.TextSecondary
		end
	end)
	s.owner:Give(input.InputBegan:Connect(function(e)
		if e.UserInputType == Enum.UserInputType.MouseButton1 or e.UserInputType == Enum.UserInputType.Touch then
			keyboard = false
			placeFocus()
		elseif navigationKeys[e.KeyCode] then
			keyboard = true
			if s.ctx.pointerFocus == viewport then
				s.ctx.pointerFocus = nil
			end
			placeFocus()
		end
		if
			gui.SelectedObject ~= viewport
			or s.ctx.popup
			or input:GetFocusedTextBox()
			or not s.ctx.canUseShortcuts()
		then
			return
		end
		local k = e.KeyCode
		local K = Enum.KeyCode
		local target = cursor
		local page = math.floor(height / pitch)
		if k == K.C and control() then
			copySelection(nil)
			return
		elseif k == K.A and control() and extended then
			local all = {}
			for i = 1, count do
				if enabled(i) then
					all[i] = true
				end
			end
			commit(all)
			return
		elseif o.GroupBy and (k == K.Left or k == K.DPadLeft or k == K.Right or k == K.DPadRight) then
			local i = cursor
			while i > 0 and not groups[i] do
				i -= 1
			end
			if i > 0 then
				local open = k == K.Right or k == K.DPadRight
				local name = groups[i]
				if (collapsed[name] == true) == open then
					cursor = i
					expand(nil, name, open)
					window.scroll(i)
				end
			end
			return
		elseif o.RowExpand and (k == K.Left or k == K.DPadLeft or k == K.Right or k == K.DPadRight) then
			if cursor <= count then
				o.RowExpand(cursor, get(cursor), k == K.Right or k == K.DPadRight)
			end
			return
		elseif k == K.F2 then
			for _, j in sequence do
				local c = o.Columns[j]
				if c.CommitEdit then
					beginEdit(nil, cursor, c.Id)
					break
				end
			end
			return
		elseif k == K.Return or k == K.ButtonA then
			local name = groups[cursor]
			if name then
				expand(nil, name, collapsed[name] == true)
			else
				invoke(cursor)
			end
			return
		elseif k == K.Space then
			selectRow(cursor, extended, shift())
			return
		elseif k == K.Up or k == K.DPadUp then
			target -= 1
		elseif k == K.Down or k == K.DPadDown then
			target += 1
		elseif k == K.PageUp then
			target -= page
		elseif k == K.PageDown then
			target += page
		elseif k == K.Home then
			target = 1
		elseif k == K.End then
			target = count
		else
			return
		end
		local step = if k == K.Home then 1 elseif k == K.End or target < cursor then -1 else 1
		target = math.clamp(target, 1, math.max(1, count))
		while target >= 1 and target <= count and not enabled(target) do
			target += step
		end
		if target >= 1 and target <= count then
			cursor = target
			window.scroll(target)
			if not control() or shift() then
				selectRow(target, control(), shift())
			end
			placeFocus()
			task.defer(holdSelection)
		end
	end))
	s.owner:Give(function()
		if s.ctx.pointerFocus == viewport then
			s.ctx.pointerFocus = nil
		end
		if gui.SelectedObject == viewport then
			gui.SelectedObject = nil
		end
	end)
	s.owner:Give(header:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	Flux.effect(s.owner, function()
		stop()
		bar.Visible = loading()
		empty.Visible = count == 0 and not bar.Visible
		fill.Position = UDim2.fromScale(0.325, 0)
		if loading() and (not s.ctx.continuousMotion or s.ctx.continuousMotion()) then
			fill.Position = UDim2.fromScale(-0.35, 0)
			local t = game:GetService("TweenService"):Create(
				fill,
				TweenInfo.new(1.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
				{ Position = UDim2.fromScale(1, 0) }
			)
			anim = t
			t:Play()
		end
	end)
	refresh()
	if o.Height == "Fill" then
		UI.fillHeight(s, o.MinHeight, function(total)
			height = math.max(pitch, total - 32)
			s.host.Size = UDim2.new(1, 0, 0, height + 32)
			empty.Size = UDim2.new(1, 0, 0, height)
			window.resize(height)
		end)
	end
	local function assign(_: unknown, list: { number })
		if s.owner:IsDestroyed() then
			return
		end
		local result = {}
		for _, i in list do
			if enabled(i) then
				result[i] = true
				cursor = i
				anchor = i
				if not extended then
					break
				end
			end
		end
		commit(result)
	end
	local config, id = o.Config, o.Id
	if config and id then
		config:Register(id, {
			GetValue = function(_)
				return read()
			end,
			SetValue = assign,
		})
		s.owner:Give(function()
			config:Unregister(id)
		end)
	end
	return {
		BeginEdit = beginEdit,
		SetGroupExpanded = expand,
		GetSelected = function(_)
			return read()
		end,
		SetSelected = assign,
		ScrollIntoView = function(_, i)
			window.scroll(i)
		end,
		SetLoading = function(_, v)
			setLoading(v)
		end,
		SetEmpty = function(_, title, message)
			if not s.owner:IsDestroyed() then
				setEmpty(title, message)
			end
		end,
		Refresh = function(_, force)
			budget = true
			refresh(force)
		end,
		Sort = sort,
		SetSort = setSort,
		GetSort = function(_)
			return if direction == "None" then nil else sortId, direction
		end,
		SetColumnVisible = setVisible,
		IsColumnVisible = function(_, key)
			return hidden[key] == nil
		end,
		FitColumn = fit,
		GetColumnOrder = function(_)
			return columnOrder()
		end,
		SetColumnOrder = setColumnOrder,
		CopySelection = copySelection,
		GetRow = function(_, i)
			return get(i)
		end,
		SetColumnWidth = resize,
		GetColumnWidth = function(_, key)
			return widths[key]
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
