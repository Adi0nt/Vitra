--!strict
local Collection = require(script.Parent.Collection)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Reorder = require(script.Parent.Parent.Core.Reorder)
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")

export type Item = {
	Id: string?,
	Title: string,
	Description: string?,
	Detail: string?,
	Icon: string?,
}
export type Options = {
	Title: string?,
	Items: { Item },
	Multi: boolean?,
	Default: (string | { string })?,
	Height: number?,
	EmptyText: string?,
	Callback: ((any) -> ())?,
	CanReorder: boolean?,
	Reordered: (({ string }, string) -> ())?,
}

local function new(parent: UI.Scope, o: Options)
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "ListView", 0)
	local virtual = o.Height ~= nil or #o.Items > 64
	local bounded = o.Height ~= nil and o.Height > 0
	s.host.AutomaticSize = if bounded then Enum.AutomaticSize.None else Enum.AutomaticSize.Y
	if bounded then
		s.host.Size = UDim2.new(1, 0, 0, (o.Height :: number) + (if hasTitle then 34 else 12))
	end
	if hasTitle then
		local heading = UI.label(s, s.host, o.Title :: string, false)
		heading.FontFace = Theme.Typography.SemiBoldFace
		heading.Position = UDim2.fromOffset(16, 10)
		heading.Size = UDim2.new(1, -32, 0, 20)
	end
	local topPad = if hasTitle then 34 else 6
	local container: GuiObject
	if virtual then
		container = s.host
		s.host.AutomaticSize = Enum.AutomaticSize.None
	else
		local frame = UI.frame(s, s.host, "ListView", UDim2.new(1, -16, 0, 0))
		frame.Position = UDim2.fromOffset(8, topPad)
		frame.AutomaticSize = Enum.AutomaticSize.Y
		UI.list(s, frame, 4)
		Flux.create(s.owner, "UIPadding", frame, function(p: UIPadding)
			p.PaddingBottom = UDim.new(0, 6)
		end)
		container = frame
	end

	local items = table.clone(o.Items)
	local validIds: { [string]: boolean } = {}
	local selectedSig, setSelected = Flux.signal({} :: { string })
	local itemOwner = s.owner:Fork()
	local rebuild: () -> ()

	local function applySelection(raw: string | { string } | nil, silent: boolean?)
		local nextList: { string } = {}
		if raw ~= nil then
			local list = if type(raw) == "string" then { raw } else raw
			for _, id in list do
				if validIds[id] and not table.find(nextList, id) then
					table.insert(nextList, id)
					if not o.Multi then
						break
					end
				end
			end
		end
		local cur = selectedSig()
		local same = #cur == #nextList
		if same then
			for i, v in nextList do
				if cur[i] ~= v then
					same = false
					break
				end
			end
		end
		if same then
			return
		end
		setSelected(nextList)
		if not silent and o.Callback then
			if o.Multi then
				o.Callback(table.clone(nextList))
			else
				o.Callback(nextList[1])
			end
		end
	end

	local refresh: ((number) -> ())? = nil

	local reorder = if o.CanReorder then Reorder.new(s) else nil
	local window: any = nil
	local pitch = 44
	-- Virtual rows are recycled, so what a row shows is tracked here.
	local idOfRow: { [GuiObject]: string } = {}
	local rowById: { [string]: TextButton } = {}
	local function idOf(item: Item): string
		return item.Id or item.Title
	end
	local function indexOf(id: string): number?
		for i, item in items do
			if idOf(item) == id then
				return i
			end
		end
		return nil
	end
	local function order(): { string }
		local ids: { string } = {}
		for i, item in items do
			ids[i] = idOf(item)
		end
		return ids
	end
	local function move(id: string, to: number)
		local from = indexOf(id)
		if not from or s.owner:IsDestroyed() then
			return
		end
		to = math.clamp(to, 1, #items)
		if to == from then
			return
		end
		table.insert(items, to, table.remove(items, from) :: Item)
		if refresh then
			refresh(#items)
		else
			for i, item in items do
				local row = rowById[idOf(item)]
				if row then
					row.LayoutOrder = i
				end
			end
		end
		if o.Reordered then
			o.Reordered(order(), id)
		end
	end
	local function dragRow(id: string, row: TextButton, start: Vector2): Reorder.Drag?
		local from = indexOf(id)
		if not from then
			return nil
		end
		local grab = start - row.AbsolutePosition
		local ghost = Reorder.preview(s, items[from].Title, row.AbsoluteSize / s.ctx.scale())
		local view: ScrollingFrame? = if window then window.view else nil
		-- The number of rows that sit above the drop point.
		local gap = from
		return {
			Scroll = view or Reorder.scroller(s, s.host),
			Move = function(at: Vector2)
				local factor = s.ctx.scale()
				ghost.follow(at - grab)
				if view then
					local top, height = view.AbsolutePosition.Y, view.AbsoluteSize.Y
					local offset = view.CanvasPosition.Y
					gap = math.clamp(math.floor((at.Y - top + offset) / (pitch * factor) + 0.5), 0, #items)
					local y = math.clamp(top + gap * pitch * factor - offset, top, top + height)
					ghost.mark(
						Vector2.new(view.AbsolutePosition.X, y - factor),
						Vector2.new(view.AbsoluteSize.X / factor, 2)
					)
					return
				end
				gap = 0
				for i, item in items do
					local other = rowById[idOf(item)]
					if other and at.Y > other.AbsolutePosition.Y + other.AbsoluteSize.Y / 2 then
						gap = i
					end
				end
				local beside = rowById[idOf(items[math.max(gap, 1)])]
				if beside then
					local y = beside.AbsolutePosition.Y + (if gap == 0 then 0 else beside.AbsoluteSize.Y)
					ghost.mark(
						Vector2.new(beside.AbsolutePosition.X, y),
						Vector2.new(beside.AbsoluteSize.X / factor, 2)
					)
				end
			end,
			Finish = function(apply: boolean)
				ghost.destroy()
				if apply then
					move(id, if gap >= from then gap else gap + 1)
				end
			end,
		}
	end
	local function press(event: InputObject, row: TextButton, id: string)
		if reorder then
			reorder.press(event, row, function(start)
				return dragRow(id, row, start)
			end)
		end
	end
	local function suppressed(event: InputObject?): boolean
		return reorder ~= nil and reorder.suppressed(event)
	end

	local function mount()
		itemOwner:Destroy()
		if container ~= s.host then
			container.Visible = false
		end
		s.host.AutomaticSize = Enum.AutomaticSize.None
		local empty = UI.label(s, s.host, o.EmptyText or "No items", true)
		empty.Position = UDim2.fromOffset(12, topPad)
		pitch = 44
		for _, item in items do
			if item.Description then
				pitch = 56
				break
			end
		end
		local update, list = Collection.new(
			s,
			topPad,
			math.max(pitch, o.Height or 320),
			pitch,
			function(i)
				return items[i], 0, false, false
			end,
			function(id)
				return table.find(selectedSig(), id) ~= nil
			end,
			function(i)
				local id = items[i].Id or items[i].Title
				if not o.Multi then
					applySelection(id)
					return
				end
				local values = table.clone(selectedSig())
				local index = table.find(values, id)
				if index then
					table.remove(values, index)
				else
					table.insert(values, id)
				end
				applySelection(values)
			end,
			nil,
			if reorder
				then {
					press = press,
					suppressed = suppressed,
					bound = function(row: TextButton, id: string?)
						idOfRow[row] = id :: any
					end,
				}
				else nil
		)
		window = list
		refresh = function(n)
			empty.Visible = n == 0
			update(n)
		end
	end
	rebuild = function()
		if reorder then
			reorder.cancel()
		end
		if not refresh and (virtual or #items > 64) then
			mount()
		end
		if refresh then
			table.clear(validIds)
			for _, item in items do
				validIds[item.Id or item.Title] = true
			end
			refresh(#items)
			return
		end
		itemOwner:Destroy()
		itemOwner = s.owner:Fork()
		table.clear(validIds)
		table.clear(rowById)
		table.clear(idOfRow)
		local sub: UI.Scope = { owner = itemOwner, ctx = s.ctx, host = container }
		if #items == 0 then
			local empty = UI.label(sub, container, o.EmptyText or "No items", true)
			empty.TextXAlignment = Enum.TextXAlignment.Center
			empty.Size = UDim2.new(1, 0, 0, 40)
			return
		end
		for i, item in items do
			local id = item.Id or item.Title
			validIds[id] = true
			local hasDesc = item.Description ~= nil and item.Description ~= ""
			local rowH = if hasDesc then 52 else 40
			local row, select = UI.ghostButton(sub, container, "Item_" .. id, UDim2.new(1, 0, 0, rowH))
			row.LayoutOrder = i
			rowById[id] = row
			idOfRow[row] = id
			if reorder then
				itemOwner:Give(row.InputBegan:Connect(function(event)
					press(event, row, id)
				end))
			end
			local hover, down = UI.pointer(sub, row)
			local function chosen(): boolean
				return table.find(selectedSig(), id) ~= nil
			end
			local mark: ((boolean, boolean, boolean) -> ())? = nil
			if o.Multi then
				local check = UI.checkBox(sub, row, "CheckMark", 3, chosen, hover, down)
				check.AnchorPoint = Vector2.new(0, 0.5)
				check.Position = UDim2.new(0, 10, 0.5, 0)
			else
				mark = UI.rowSelection(sub, row, select)
			end
			local x = if o.Multi then 42 else 12
			local icon = UI.icon(sub, row, item.Icon, x, math.round((rowH - 16) / 2), nil, 16)
			if icon then
				x += 28
			end
			local hasDetail = item.Detail ~= nil and item.Detail ~= ""
			local rightReserve = if hasDetail then 92 else 12
			local titleLbl = UI.label(sub, row, item.Title, false)
			titleLbl.Position = UDim2.fromOffset(x, if hasDesc then 7 else math.round((rowH - 20) / 2))
			titleLbl.Size = UDim2.new(1, -x - rightReserve, 0, 20)
			local descLbl: TextLabel? = nil
			if hasDesc then
				local dl = UI.label(sub, row, item.Description :: string, true)
				dl.Position = UDim2.fromOffset(x, 26)
				dl.Size = UDim2.new(1, -x - rightReserve, 0, 18)
				descLbl = dl
			end
			local detailLbl: TextLabel? = nil
			if hasDetail then
				local dt = UI.label(sub, row, item.Detail :: string, true)
				dt.TextXAlignment = Enum.TextXAlignment.Right
				dt.AnchorPoint = Vector2.new(1, 0.5)
				dt.Position = UDim2.new(1, -12, 0.5, 0)
				dt.Size = UDim2.fromOffset(76, 20)
				detailLbl = dt
			end
			local function layoutRow()
				local rawW = if row.AbsoluteSize then row.AbsoluteSize.X / s.ctx.scale() else 0
				local showDetail = hasDetail and (rawW <= 0 or rawW >= 220)
				local reserve = if showDetail then 92 else 12
				titleLbl.Size = UDim2.new(1, -x - reserve, 0, 20)
				if descLbl then
					descLbl.Size = UDim2.new(1, -x - reserve, 0, 18)
				end
				if detailLbl then
					detailLbl.Visible = showDetail
				end
			end
			layoutRow()
			itemOwner:Give(row:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutRow))
			local first = true
			UI.paint(sub, function(p)
				titleLbl.TextColor3 = if down() then p.TextSecondary else p.TextPrimary
				if mark then
					mark(chosen(), false, first)
				else
					select(chosen(), first)
				end
				first = false
			end)
			itemOwner:Give(row.Activated:Connect(function(event)
				if suppressed(event) then
					return
				end
				if o.Multi then
					local nextList = table.clone(selectedSig())
					local idx = table.find(nextList, id)
					if idx then
						table.remove(nextList, idx)
					else
						table.insert(nextList, id)
					end
					applySelection(nextList)
				else
					applySelection(id)
				end
			end))
		end
	end

	rebuild()
	if o.Default ~= nil then
		applySelection(o.Default, true)
	end
	-- Alt+Shift+Up and Down move the focused row, as in WinUI.
	if reorder then
		local function held(a: Enum.KeyCode, b: Enum.KeyCode): boolean
			return input:IsKeyDown(a) or input:IsKeyDown(b)
		end
		-- Roblox can move the focus on the arrow press itself, so note the row as the modifiers go down.
		local grabbed: string? = nil
		s.owner:Give(input.InputBegan:Connect(function(event)
			local key = event.KeyCode
			local selected = gui.SelectedObject
			local focused = if selected then idOfRow[selected] else nil
			if
				key == Enum.KeyCode.LeftAlt
				or key == Enum.KeyCode.RightAlt
				or key == Enum.KeyCode.LeftShift
				or key == Enum.KeyCode.RightShift
			then
				grabbed = focused
				return
			end
			local step = if key == Enum.KeyCode.Up then -1 elseif key == Enum.KeyCode.Down then 1 else 0
			local id = grabbed or focused
			if
				step == 0
				or not id
				or s.ctx.popup
				or not s.ctx.canUseShortcuts()
				or input:GetFocusedTextBox()
				or not held(Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt)
				or not held(Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift)
			then
				return
			end
			local from = indexOf(id)
			if not from then
				return
			end
			move(id, from + step)
			if window then
				window.scroll(indexOf(id))
			end
			local function keep()
				for row, shown in idOfRow do
					if shown == id and not s.owner:IsDestroyed() then
						gui.SelectedObject = row
						return
					end
				end
			end
			keep()
			-- Roblox may also move the selection for the same key press.
			task.defer(keep)
		end))
	end
	return {
		GetOrder = function(_: unknown)
			return order()
		end,
		GetSelected = function(_: unknown): any
			return if o.Multi then table.clone(selectedSig()) else selectedSig()[1]
		end,
		SetSelected = function(_, v: string | { string } | nil)
			if not s.owner:IsDestroyed() then
				applySelection(v)
			end
		end,
		SetItems = function(_, nextItems: { Item })
			if s.owner:IsDestroyed() then
				return
			end
			items = table.clone(nextItems)
			rebuild()
			applySelection(selectedSig(), true)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
