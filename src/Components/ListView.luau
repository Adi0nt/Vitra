--!strict
local Collection = require(script.Parent.Collection)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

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
		UI.list(s, frame, 2)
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
	local function mount()
		itemOwner:Destroy()
		if container ~= s.host then
			container.Visible = false
		end
		s.host.AutomaticSize = Enum.AutomaticSize.None
		local empty = UI.label(s, s.host, o.EmptyText or "No items", true)
		empty.Position = UDim2.fromOffset(12, topPad)
		local pitch = 40
		for _, item in items do
			if item.Description then
				pitch = 54
				break
			end
		end
		local update = Collection.new(s, topPad, math.max(pitch, o.Height or 320), pitch, function(i)
			return items[i], 0, false, false
		end, function(id)
			return table.find(selectedSig(), id) ~= nil
		end, function(i)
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
		end, nil)
		refresh = function(n)
			empty.Visible = n == 0
			update(n)
		end
	end
	rebuild = function()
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
			local rowH = if hasDesc then 52 else 38
			local row = UI.ghostButton(sub, container, "Item_" .. id, UDim2.new(1, 0, 0, rowH))
			row.LayoutOrder = i
			local pill = UI.frame(
				sub,
				row,
				if o.Multi then "CheckMark" else "Indicator",
				if o.Multi then UDim2.fromOffset(18, 18) else UDim2.fromOffset(3, 16)
			)
			pill.AnchorPoint = Vector2.new(0, 0.5)
			pill.Position = UDim2.new(0, if o.Multi then 10 else 0, 0.5, 0)
			pill.BackgroundTransparency = 0
			UI.round(sub, pill, if o.Multi then Theme.Radius.Control else "Pill")
			local border: UIStroke? = nil
			local check: GuiObject? = nil
			if o.Multi then
				border = UI.hairline(itemOwner, pill, s.ctx.scale)
				check = UI.glyph(sub, pill, "check", 1, 1, function(p)
					return p.TextOnAccent
				end, 16)
			end
			local x = if o.Multi then 38 else 12
			local icon = UI.icon(sub, row, item.Icon, x, math.round((rowH - 18) / 2), nil, 18)
			if icon then
				x += 26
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
			local hover, down = false, false
			local function paint()
				local p = s.ctx.palette()
				local isSel = table.find(selectedSig(), id) ~= nil
				titleLbl.FontFace = if isSel then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
				titleLbl.TextColor3 = if down then p.TextSecondary else p.TextPrimary
				pill.BackgroundColor3 = if down then p.AccentFillPressed else p.AccentFillDefault
				if border and check then
					pill.BackgroundTransparency = if isSel then 0 else 1
					border.Color = if isSel then pill.BackgroundColor3 else p.StrokeStrong
					check.Visible = isSel
				else
					pill.Visible = isSel
				end
				if isSel and not hover and not down then
					row.BackgroundColor3 = p.SubtleFillHover
					row.BackgroundTransparency = p.SubtleFillHoverTransparency
				elseif not hover and not down then
					row.BackgroundTransparency = 1
				end
			end
			Flux.effect(itemOwner, paint)
			itemOwner:Give(row.MouseEnter:Connect(function()
				hover = true
				paint()
			end))
			itemOwner:Give(row.MouseLeave:Connect(function()
				hover, down = false, false
				paint()
			end))
			itemOwner:Give(row.MouseButton1Down:Connect(function()
				down = true
				paint()
			end))
			itemOwner:Give(row.MouseButton1Up:Connect(function()
				down = false
				paint()
			end))
			itemOwner:Give(row.Activated:Connect(function()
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
	return {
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
