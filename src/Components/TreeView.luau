--!strict
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Collection = require(script.Parent.Collection)
export type Node = {
	Id: string?,
	Title: string,
	Icon: string?,
	Expanded: boolean?,
	Children: { Node }?,
	HasChildren: boolean?,
	LoadChildren: ((Node) -> { Node })?,
}
export type Options = {
	Title: string?,
	Nodes: { Node },
	Default: string?,
	Callback: ((string, Node) -> ())?,
	Multi: boolean?,
	SelectionChanged: (({ string }) -> ())?,
	Height: number?,
	LoadChildren: ((Node) -> { Node })?,
}
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title or "TreeView", 0)
	if o.Title then
		local title = UI.label(s, s.host, o.Title, false)
		title.Position = UDim2.fromOffset(16, 6)
		title.FontFace = Theme.Typography.SemiBoldFace
	end
	local roots = table.clone(o.Nodes)
	local open: { [Node]: boolean } = {}
	local cache: { [Node]: { Node } } = {}
	local known: { [string]: Node } = {}
	local flat: { Node } = {}
	local levels: { number } = {}
	local selected, set = Reactive.signal(if o.Default then { o.Default } else {} :: { string })
	local function key(n: Node): string
		return n.Id or n.Title
	end
	local function branch(n: Node): boolean
		return n.HasChildren == true or n.LoadChildren ~= nil or (n.Children ~= nil and #n.Children > 0)
	end
	local function visit(nodes: { Node }, depth: number, visible: boolean)
		for _, n in nodes do
			known[key(n)] = n
			if open[n] == nil then
				open[n] = n.Expanded == true
			end
			if visible then
				table.insert(flat, n)
				table.insert(levels, depth)
			end
			local show = visible and open[n]
			local load = n.LoadChildren or o.LoadChildren
			if show and branch(n) and not n.Children and not cache[n] and load then
				cache[n] = load(n)
			end
			local children = n.Children or cache[n]
			if children then
				visit(children, depth + 1, show)
			end
		end
	end
	local rebuild: () -> ()
	local function expand(i: number, state: boolean?)
		local node = flat[i]
		if not node or not branch(node) then
			return
		end
		open[node] = if state == nil then not open[node] else state
		rebuild()
	end
	local function pick(i: number)
		local node = flat[i]
		local id = key(node)
		local values = table.clone(selected())
		local found = table.find(values, id)
		if o.Multi then
			if found then
				table.remove(values, found)
			else
				table.insert(values, id)
			end
		elseif found then
			expand(i, nil)
			return
		else
			values = { id }
		end
		set(values)
		if o.Callback then
			o.Callback(id, node)
		end
		if o.SelectionChanged then
			o.SelectionChanged(table.clone(values))
		end
	end
	local refresh = Collection.new(s, if o.Title then 34 else 6, math.max(32, o.Height or 340), 32, function(i)
		local n = flat[i]
		return { Title = n.Title, Id = n.Id, Icon = n.Icon }, levels[i], branch(n), open[n]
	end, function(id)
		return table.find(selected(), id) ~= nil
	end, pick, expand)
	rebuild = function()
		table.clear(flat)
		table.clear(levels)
		visit(roots, 0, true)
		refresh(#flat)
	end
	rebuild()
	return {
		GetSelected = function(_: unknown): string?
			return selected()[1]
		end,
		GetSelectedIds = function(_: unknown): { string }
			return table.clone(selected())
		end,
		SetSelected = function(_: unknown, id: string?)
			if not s.owner:IsDestroyed() and (not id or known[id]) then
				set(if id then { id } else {})
			end
		end,
		SetExpanded = function(_: unknown, id: string, state: boolean)
			if not s.owner:IsDestroyed() and known[id] then
				open[known[id]] = state
				rebuild()
			end
		end,
		SetNodes = function(_: unknown, nodes: { Node })
			if s.owner:IsDestroyed() then
				return
			end
			roots = table.clone(nodes)
			table.clear(open)
			table.clear(cache)
			table.clear(known)
			rebuild()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
export type Handle = {
	GetSelected: (unknown) -> string?,
	GetSelectedIds: (unknown) -> { string },
	SetSelected: (unknown, string?) -> (),
	SetExpanded: (unknown, string, boolean) -> (),
	SetNodes: (unknown, { Node }) -> (),
	Destroy: (unknown) -> (),
}
return table.freeze({ new = new })
