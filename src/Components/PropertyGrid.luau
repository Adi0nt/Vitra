--!strict
local Actions = require(script.Parent.Actions)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Grid = require(script.Parent.DataGrid)
export type Property = {
	Id: string?,
	Name: string,
	Value: unknown,
	Category: string?,
	Glyph: string?,
	Type: string?,
	Tone: UI.Tone?,
	Depth: number?,
	Expanded: boolean?,
	Invoked: (() -> ())?,
	Format: ((unknown) -> string)?,
}
export type Options = {
	Properties: { Property },
	Height: (number | "Fill")?,
	MinHeight: number?,
	TypeGlyphs: boolean?,
	EmptyText: string?,
	EmptyTitle: string?,
	EmptyIcon: string?,
	Copy: ((string) -> ())?,
	Toggled: ((Property, boolean) -> ())?,
	PropertyMenu: ((Property) -> { Actions.MenuItem })?,
}
export type Handle = {
	SetProperties: (unknown, { Property }, boolean?) -> (),
	SetExpanded: (unknown, string, boolean) -> (),
	SetFilter: (unknown, string) -> (),
	CopyValue: (unknown, number) -> (),
	Destroy: (unknown) -> (),
}
local typeIcons: { [string]: string } = {
	string = "text",
	number = "number",
	boolean = "checkbox",
	table = "braces",
	["function"] = "code",
	thread = "code",
	Instance = "cube",
	userdata = "cube",
	EnumItem = "tag",
	["nil"] = "",
}
local INDENT = 12
local function new(s: UI.Scope, o: Options): Handle
	local properties = o.Properties
	local collapsed: { [string]: boolean } = {}
	local rows: { Grid.Row } = {}
	local filter = ""
	-- Categories that hold an expandable row reserve a gutter for its button.
	local nested: { [string]: boolean } = {}
	local grid: Grid.Handle
	local function value(p: Property): string
		return if p.Format then p.Format(p.Value) else tostring(p.Value)
	end
	local function property(row: Grid.Row): Property?
		return if type(row.Index) == "number" then properties[row.Index] else nil
	end
	local function toggleNode(row: Grid.Row, open: boolean?)
		local p = property(row)
		if p and p.Expanded ~= nil and o.Toggled and p.Expanded ~= open then
			o.Toggled(p, not p.Expanded)
		end
	end
	local glyphs = o.TypeGlyphs ~= false
	-- Leading edge of a name: tree depth, then the expand button, then the type symbol.
	local function indent(row: Grid.Row): number
		local depth = if type(row.Depth) == "number" then row.Depth else 0
		return 10 + depth * INDENT + (if row.Nested then 22 else 0)
	end
	-- One set of adornments per recycled slot. Only animate while the same row stays bound.
	local function decorate(sub: UI.Scope, row: TextButton)
		local rule = UI.cardDivider(sub, sub.host :: Frame, "CategoryRule")
		local arrow = UI.glyph(sub, row, "down", 0, 0, function(p)
			return p.TextSecondary
		end, 14)
		arrow.Name = "CategoryChevron"
		arrow.Position = UDim2.new(1, -26, 0.5, -7)
		local turn, cancel = UI.tween(sub, arrow)
		local toggle = UI.ghostButton(sub, row, "ExpandProperty", UDim2.fromOffset(22, 22))
		toggle.ZIndex = 2
		toggle.Selectable = false
		local branch = UI.glyph(sub, toggle, "chevronRight", 5, 5, function(p)
			return p.TextSecondary
		end, 12)
		local spin, stopSpin = UI.tween(sub, branch)
		local letter = UI.label(sub, row, "", true, "PropertyType")
		letter.Size = UDim2.new(0, 16, 1, 0)
		letter.TextXAlignment = Enum.TextXAlignment.Center
		letter.FontFace = Theme.Typography.MediumFace
		local iconScope = UI.child(sub, row)
		local icon: GuiObject? = nil
		local shownIcon = ""
		local current: Grid.Row = {}
		local previous: unknown = nil
		local expanded = false
		sub.owner:Give(toggle.Activated:Connect(function()
			toggleNode(current)
		end))
		return function(data: Grid.Row)
			current = data
			local group = if type(data.Group) == "string" then data.Group else nil
			local open = data.Expanded == true
			local isBranch = group == nil and data.Expanded ~= nil
			arrow.Visible = group ~= nil
			rule.Visible = group ~= nil and data.First ~= true
			toggle.Visible = isBranch
			local x = indent(data)
			toggle.Position = UDim2.fromOffset(x - 22, 5)
			letter.Visible = group == nil
			letter.Text = if type(data.Glyph) == "string" then data.Glyph else ""
			letter.Position = UDim2.fromOffset(x, 0)
			local name = if group == nil and type(data.Icon) == "string" then data.Icon else ""
			if name ~= shownIcon then
				iconScope.owner:Destroy()
				iconScope = UI.child(sub, row)
				shownIcon = name
				icon = UI.icon(iconScope, row, name, 0, 0, function(p)
					return p.TextSecondary
				end, 14)
			end
			if icon then
				icon.Position = UDim2.fromOffset(x + 1, 9)
			end
			local identity: unknown = group or data.Key or data.Index
			if previous ~= identity then
				cancel()
				stopSpin()
				arrow.Rotation = if open then 180 else 0
				branch.Rotation = if open then 90 else 0
			elseif open ~= expanded then
				if group then
					turn({ Rotation = if open then 180 else 0 }, Theme.Motion.Control)
				else
					spin({ Rotation = if open then 90 else 0 }, Theme.Motion.Control)
				end
			end
			previous, expanded = identity, open
		end
	end
	local function copy(_: unknown, i: number)
		if o.Copy and properties[i] then
			o.Copy(value(properties[i]))
		end
	end
	local function matches(p: Property): boolean
		return filter == ""
			or string.find(string.lower(p.Name), filter, 1, true) ~= nil
			or string.find(string.lower(value(p)), filter, 1, true) ~= nil
	end
	local function build()
		table.clear(rows)
		table.clear(nested)
		local groups: { [string]: { number } } = {}
		local order: { string } = {}
		for i, p in properties do
			if not matches(p) then
				continue
			end
			local key = p.Category or ""
			nested[key] = nested[key] or p.Expanded ~= nil
			if not groups[key] then
				groups[key] = {}
				table.insert(order, key)
			end
			table.insert(groups[key], i)
		end
		for _, key in order do
			-- A search shows every match, including those in collapsed categories.
			local open = filter ~= "" or not collapsed[key]
			if key ~= "" then
				rows[#rows + 1] = { Name = key, Group = key, Expanded = open, First = #rows == 0 }
			end
			if open then
				for _, i in groups[key] do
					local p = properties[i]
					rows[#rows + 1] = {
						Name = p.Name,
						Glyph = p.Glyph,
						Icon = if glyphs and not p.Glyph
							then typeIcons[p.Type or typeof(p.Value)] or (if p.Type then "cube" else "braces")
							else nil,
						Value = value(p),
						Index = i,
						Key = if p.Id then key .. "\0" .. p.Id else nil,
						Depth = p.Depth or 0,
						Nested = nested[key],
						Expanded = p.Expanded,
						Tone = p.Tone or (if p.Invoked then "Accent" else nil),
					}
				end
			end
		end
	end
	-- Rows without an Id cannot be recognised after a rebuild, so drop their selection.
	local function release()
		local index = grid:GetSelected()[1]
		if index and grid:GetRow(index).Key == nil then
			grid:SetSelected({})
		end
	end
	local function expand(_: unknown, key: string, open: boolean)
		release()
		collapsed[key] = not open
		build()
		grid:Refresh()
	end
	local function toggleGroup(row: Grid.Row, open: boolean?)
		local key = row.Group
		if type(key) == "string" and filter == "" and (open == nil or collapsed[key] == open) then
			expand(nil, key, collapsed[key] == true)
		end
	end
	local function invoke(row: Grid.Row)
		local p = property(row)
		if not p then
			return
		end
		if p.Invoked then
			p.Invoked()
		elseif p.Expanded ~= nil then
			toggleNode(row)
		else
			copy(nil, row.Index :: number)
		end
	end
	build()
	grid = Grid.new(s, {
		Height = o.Height,
		MinHeight = o.MinHeight,
		Items = rows,
		Compact = true,
		CellTooltip = true,
		HeaderMenu = false,
		ReorderColumns = false,
		EmptyText = o.EmptyText or "No properties",
		EmptyTitle = o.EmptyTitle,
		EmptyIcon = o.EmptyIcon,
		Key = function(row)
			return if type(row.Key) == "string" then row.Key else nil
		end,
		Columns = {
			{
				Id = "Name",
				Header = "Property",
				MinWidth = 128,
				Sortable = false,
				Render = function(cell, _, row)
					-- A group has no value. DataGrid restores cell bounds on every rebind.
					if row.Group then
						cell.Size = UDim2.new(1, -48, 1, 0)
					else
						local x = indent(row) + (if row.Icon or row.Glyph then 22 else 2)
						local right = cell.Position.X.Offset + cell.Size.X.Offset
						cell.Position = UDim2.fromOffset(x, 0)
						cell.Size = UDim2.fromOffset(math.max(0, right - x + 4), 32)
					end
					cell.FontFace = if row.Group then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
				end,
			},
			{
				Id = "Value",
				Header = "Value",
				MinWidth = 100,
				Sortable = false,
				Tone = function(_, row)
					return row.Tone :: UI.Tone?
				end,
			},
		},
		Copy = function()
			local index = grid:GetSelected()[1]
			local row = if index then grid:GetRow(index) else nil
			if row and type(row.Index) == "number" then
				copy(nil, row.Index)
			end
		end,
		RowClicked = function(_, row)
			toggleGroup(row)
		end,
		CellClicked = function(_, row, id)
			local p = property(row)
			if id == "Value" and p and p.Invoked then
				p.Invoked()
			end
		end,
		RowExpand = function(_, row, open)
			if row.Group then
				toggleGroup(row, open)
			else
				toggleNode(row, open)
			end
		end,
		RowInvoked = function(_, row)
			if row.Group then
				toggleGroup(row)
			else
				invoke(row)
			end
		end,
		RowMenu = function(_, row)
			local p = property(row)
			if not p then
				return {
					{
						Title = if row.Expanded then "Collapse category" else "Expand category",
						Callback = function()
							toggleGroup(row)
						end,
					},
				}
			end
			local items: { Actions.MenuItem } = {}
			if p.Invoked then
				table.insert(items, { Title = "Open", Icon = "open", Callback = p.Invoked })
			end
			table.insert(items, {
				Title = "Copy value",
				Icon = "copy",
				Disabled = o.Copy == nil,
				Callback = function()
					copy(nil, row.Index :: number)
				end,
			})
			table.insert(items, {
				Title = "Copy name",
				Disabled = o.Copy == nil,
				Callback = function()
					if o.Copy then
						o.Copy(p.Name)
					end
				end,
			})
			local extra = if o.PropertyMenu then o.PropertyMenu(p) else {}
			if #extra > 0 then
				table.insert(items, { Separator = true })
				for _, item in extra do
					table.insert(items, item)
				end
			end
			return items
		end,
	}, decorate)
	return {
		SetProperties = function(_, v, reset)
			release()
			properties = v
			build()
			grid:Refresh()
			if reset then
				grid:ScrollIntoView(1)
			end
		end,
		SetExpanded = expand,
		SetFilter = function(_, text)
			local nextFilter = string.lower(text)
			if nextFilter ~= filter then
				release()
				filter = nextFilter
				build()
				grid:Refresh()
				grid:ScrollIntoView(1)
			end
		end,
		CopyValue = copy,
		Destroy = function(_)
			grid:Destroy()
		end,
	}
end
return table.freeze({ new = new })
