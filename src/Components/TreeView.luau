--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type Node = {
	Id: string?,
	Title: string,
	Icon: string?,
	Expanded: boolean?,
	Children: { Node }?,
}
export type Options = {
	Title: string?,
	Nodes: { Node },
	Default: string?,
	Callback: ((string, Node) -> ())?,
}

local function new(parent: UI.Scope, o: Options)
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "TreeView", 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local wrap = UI.frame(s, s.host, "TreeView", UDim2.new(1, 0, 0, 0))
	wrap.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, wrap, 2)
	Flux.create(s.owner, "UIPadding", wrap, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 8)
		p.PaddingRight = UDim.new(0, 8)
		p.PaddingTop = UDim.new(0, 8)
		p.PaddingBottom = UDim.new(0, 8)
	end)
	if hasTitle then
		local heading = UI.label(s, wrap, o.Title :: string, false)
		heading.FontFace = Theme.Typography.SemiBoldFace
		heading.LayoutOrder = 0
		Flux.create(s.owner, "UIPadding", heading, function(p: UIPadding)
			p.PaddingLeft = UDim.new(0, 8)
			p.PaddingBottom = UDim.new(0, 2)
		end)
	end
	local treeOwner = s.owner:Fork()
	local nodes = table.clone(o.Nodes)
	local selectedSig, setSelectedSig = Flux.signal(o.Default)
	local byId: { [string]: Node } = {}
	local order = 0

	local function buildNode(node: Node, depth: number, visibleSignal: () -> boolean)
		order += 1
		local id = node.Id or node.Title
		byId[id] = node
		local hasChildren = node.Children ~= nil and #node.Children > 0
		local expandedSig, setExpanded = Flux.signal(node.Expanded == true)
		local row =
			UI.ghostButton({ owner = treeOwner, ctx = s.ctx, host = wrap }, wrap, "Tree_" .. id, UDim2.new(1, 0, 0, 32))
		row.LayoutOrder = order
		local sub: UI.Scope = { owner = treeOwner, ctx = s.ctx, host = row }
		local pill = UI.frame(sub, row, "Indicator", UDim2.fromOffset(3, 16))
		pill.AnchorPoint = Vector2.new(0, 0.5)
		pill.Position = UDim2.new(0, 0, 0.5, 0)
		pill.BackgroundTransparency = 0
		UI.round(sub, pill, "Pill")
		local indent = 8 + depth * 18
		if hasChildren then
			local chevron = UI.ghostButton(sub, row, "Toggle_" .. id, UDim2.fromOffset(22, 22))
			chevron.Position = UDim2.fromOffset(indent, 5)
			chevron.ZIndex = 2
			local arrow = UI.glyph(sub, chevron, "chevronRight", 4, 4, function(p)
				return p.TextSecondary
			end, 14)
			local turn = UI.tween(sub, arrow)
			Flux.effect(treeOwner, function()
				turn({ Rotation = if expandedSig() then 90 else 0 }, Theme.Motion.Control)
			end)
			treeOwner:Give(chevron.Activated:Connect(function()
				setExpanded(not expandedSig())
			end))
		end
		local contentX = indent + 24
		local icon = UI.icon(sub, row, node.Icon, contentX, 7, function(p)
			return if selectedSig() == id then p.TextPrimary else p.TextSecondary
		end, 18)
		local textX = if icon then contentX + 24 else contentX
		local label = UI.label(sub, row, node.Title, false)
		label.Position = UDim2.fromOffset(textX, 0)
		label.Size = UDim2.new(1, -textX - 8, 1, 0)
		local hover, down = false, false
		local function paint()
			local p = s.ctx.palette()
			local isSel = selectedSig() == id
			pill.Visible = isSel
			pill.BackgroundColor3 = p.AccentFillDefault
			label.FontFace = if isSel then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
			label.TextColor3 = if down then p.TextSecondary else p.TextPrimary
			if isSel and not hover and not down then
				row.BackgroundColor3 = p.SubtleFillHover
				row.BackgroundTransparency = p.SubtleFillHoverTransparency
			elseif not hover and not down then
				row.BackgroundTransparency = 1
			end
		end
		Flux.effect(treeOwner, function()
			row.Visible = visibleSignal()
			paint()
		end)
		treeOwner:Give(row.MouseEnter:Connect(function()
			hover = true
			paint()
		end))
		treeOwner:Give(row.MouseLeave:Connect(function()
			hover, down = false, false
			paint()
		end))
		treeOwner:Give(row.MouseButton1Down:Connect(function()
			down = true
			paint()
		end))
		treeOwner:Give(row.MouseButton1Up:Connect(function()
			down = false
			paint()
		end))
		treeOwner:Give(row.Activated:Connect(function()
			if selectedSig() ~= id then
				setSelectedSig(id)
				if o.Callback then
					o.Callback(id, node)
				end
			elseif hasChildren then
				setExpanded(not expandedSig())
			end
		end))
		if hasChildren and node.Children then
			local function childVisible(): boolean
				return visibleSignal() and expandedSig()
			end
			for _, child in node.Children do
				buildNode(child, depth + 1, childVisible)
			end
		end
	end

	local function rebuild()
		treeOwner:Destroy()
		treeOwner = s.owner:Fork()
		table.clear(byId)
		order = 0
		local function rootVisible()
			return true
		end
		for _, node in nodes do
			buildNode(node, 0, rootVisible)
		end
	end
	rebuild()
	return {
		GetSelected = function(_: unknown): string?
			return selectedSig()
		end,
		SetSelected = function(_, id: string?)
			if s.owner:IsDestroyed() then
				return
			end
			if id == nil or byId[id] then
				setSelectedSig(id)
			end
		end,
		SetNodes = function(_, nextNodes: { Node })
			if s.owner:IsDestroyed() then
				return
			end
			nodes = table.clone(nextNodes)
			rebuild()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
