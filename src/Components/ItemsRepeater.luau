--!strict
local Virtual = require(script.Parent.Parent.Core.VirtualWindow)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type LayoutMode = "Stack" | "Wrap"
export type Options<T = any> = {
	Title: string?,
	Items: { T },
	Layout: LayoutMode?,
	Gap: number?,
	Height: number?,
	ItemHeight: number?,
	ItemWidth: number?,
	MeasureItem: ((T, number, number) -> number)?,
	EmptyText: string?,
	ItemBuilder: (scope: UI.Scope, item: T, index: number) -> GuiObject?,
}

local function new<T>(parent: UI.Scope, o: Options<T>)
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "ItemsRepeater", 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local wrap = UI.frame(s, s.host, "ItemsRepeater", UDim2.new(1, 0, 0, 0))
	wrap.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, wrap, 8)
	Flux.create(s.owner, "UIPadding", wrap, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 16)
		p.PaddingRight = UDim.new(0, 16)
		p.PaddingTop = UDim.new(0, 12)
		p.PaddingBottom = UDim.new(0, 12)
	end)
	if hasTitle then
		local heading = UI.label(s, wrap, o.Title :: string, false)
		heading.FontFace = Theme.Typography.SemiBoldFace
		heading.LayoutOrder = 0
	end
	local items = table.clone(o.Items)
	local function mount()
		local pitch = math.max(1, (o.ItemHeight or 40) + (o.Gap or 6))
		local height = math.max(pitch, o.Height or 320)
		local columns = 1
		local measured: { number } = {}
		local gap = o.Gap or 6
		local empty = UI.label(s, wrap, o.EmptyText or "No items", true)
		local window = Virtual.new(s, wrap, height, pitch, function(sub, frame)
			local batch = UI.child(sub, frame)
			return function(row: number)
				batch.owner:Destroy()
				batch = UI.child(sub, frame)
				for col = 1, columns do
					local index = (row - 1) * columns + col
					if index > #items then
						break
					end
					local slot = UI.frame(
						batch,
						frame,
						"Item",
						UDim2.new(1 / columns, -gap, 0, measured[index] or o.ItemHeight or 40)
					)
					slot.Position = UDim2.fromScale((col - 1) / columns, 0)
					o.ItemBuilder(UI.child(batch, slot), items[index], index)
				end
			end
		end)
		window.view.LayoutOrder = 1
		local function layout()
			columns = if o.Layout == "Wrap"
				then math.max(
					1,
					math.floor(window.view.AbsoluteSize.X / s.ctx.scale() / math.max(1, o.ItemWidth or 160))
				)
				else 1
			empty.Visible = #items == 0
			window.view.Visible = #items > 0
			local rows = math.ceil(#items / columns)
			local measure = o.MeasureItem
			if not measure then
				window.refresh(rows)
				return
			end
			local width = math.max(1, window.view.AbsoluteSize.X / s.ctx.scale() / columns - gap)
			local offsets: { number } = { [0] = 0 }
			table.clear(measured)
			for row = 1, rows do
				local maxHeight = 1
				for i = (row - 1) * columns + 1, math.min(row * columns, #items) do
					local h = math.max(1, math.ceil(measure(items[i], i, width)))
					measured[i] = h
					maxHeight = math.max(maxHeight, h)
				end
				offsets[row] = offsets[row - 1] + maxHeight + gap
			end
			window.refresh(rows, nil, false, false, offsets)
		end
		s.owner:Give(window.view:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
		layout()
		return function()
			layout()
		end
	end
	local container = UI.frame(s, wrap, "RepeaterItems", UDim2.new(1, 0, 0, 0))
	container.AutomaticSize = Enum.AutomaticSize.Y
	container.LayoutOrder = 1
	local gap = o.Gap or 6
	local isWrap = o.Layout == "Wrap"
	Flux.create(s.owner, "UIListLayout", container, function(l: UIListLayout)
		l.FillDirection = if isWrap then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Wraps = isWrap
		l.Padding = UDim.new(0, gap)
	end)

	local refresh: (() -> ())? = nil
	local itemOwner = s.owner:Fork()
	local function rebuild()
		if refresh then
			refresh()
			return
		end
		if o.Height or o.MeasureItem or #items > 64 then
			itemOwner:Destroy()
			container.Visible = false
			refresh = mount()
			return
		end
		itemOwner:Destroy()
		itemOwner = s.owner:Fork()
		if #items == 0 then
			local sub: UI.Scope = { owner = itemOwner, ctx = s.ctx, host = container }
			local empty = UI.label(sub, container, o.EmptyText or "No items", true)
			empty.TextXAlignment = Enum.TextXAlignment.Center
			empty.Size = UDim2.new(1, 0, 0, 28)
			return
		end
		for i, item in items do
			local entryOwner = itemOwner:Fork()
			local sub: UI.Scope = { owner = entryOwner, ctx = s.ctx, host = container }
			local built = o.ItemBuilder(sub, item, i)
			if built then
				built.LayoutOrder = i
			end
		end
	end
	rebuild()

	return {
		GetItems = function(_: unknown): { T }
			return table.clone(items)
		end,
		SetItems = function(_, nextItems: { T })
			if s.owner:IsDestroyed() then
				return
			end
			items = table.clone(nextItems)
			rebuild()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
