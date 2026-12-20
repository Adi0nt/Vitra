--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type LayoutMode = "Stack" | "Wrap"
export type Options<T = any> = {
	Title: string?,
	Items: { T },
	Layout: LayoutMode?,
	Gap: number?,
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

	local items = table.clone(o.Items)
	local itemOwner = s.owner:Fork()
	local function rebuild()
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
