--!strict
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Grid = require(script.Parent.DataGrid)
export type Property =
	{ Name: string, Value: unknown, Category: string?, Glyph: string?, Format: ((unknown) -> string)? }
export type Options = { Properties: { Property }, Height: number?, Copy: ((string) -> ())? }
export type Handle = {
	SetProperties: (unknown, { Property }) -> (),
	SetExpanded: (unknown, string, boolean) -> (),
	CopyValue: (unknown, number) -> (),
	Destroy: (unknown) -> (),
}
-- One chevron and one type label per recycled slot. Only animate the same group.
local function decorate(sub: UI.Scope, row: TextButton)
	local arrow = UI.glyph(sub, row, "down", 0, 0, function(p)
		return p.TextSecondary
	end, 14)
	arrow.Name = "CategoryChevron"
	arrow.Position = UDim2.new(1, -26, 0.5, -7)
	local turn, cancel = UI.tween(sub, arrow)
	local kind = UI.label(sub, row, "", true, "PropertyType")
	kind.Position = UDim2.fromOffset(8, 0)
	kind.Size = UDim2.new(0, 16, 1, 0)
	kind.TextXAlignment = Enum.TextXAlignment.Center
	kind.FontFace = Theme.Typography.MediumFace
	local previous: string? = nil
	local expanded = false
	return function(data: Grid.Row)
		local group = if type(data.Group) == "string" then data.Group else nil
		local open = data.Expanded == true
		arrow.Visible = group ~= nil
		kind.Visible = group == nil
		kind.Text = if type(data.Glyph) == "string" then data.Glyph else ""
		local angle = if open then 180 else 0
		if previous ~= group then
			cancel()
			arrow.Rotation = angle
		elseif open ~= expanded then
			turn({ Rotation = angle }, Theme.Motion.Control)
		end
		previous, expanded = group, open
	end
end

local function new(s: UI.Scope, o: Options): Handle
	local properties = o.Properties
	local collapsed: { [string]: boolean } = {}
	local rows: { Grid.Row } = {}
	local grid: Grid.Handle
	local function value(p: Property): string
		return if p.Format then p.Format(p.Value) else tostring(p.Value)
	end
	local function copy(_: unknown, i: number)
		if o.Copy and properties[i] then
			o.Copy(value(properties[i]))
		end
	end
	local function build()
		table.clear(rows)
		local groups: { [string]: { number } } = {}
		local order: { string } = {}
		for i, p in properties do
			local key = p.Category or ""
			if not groups[key] then
				groups[key] = {}
				table.insert(order, key)
			end
			table.insert(groups[key], i)
		end
		for _, key in order do
			if key ~= "" then
				rows[#rows + 1] = { Name = key, Group = key, Expanded = not collapsed[key] }
			end
			if not collapsed[key] then
				for _, i in groups[key] do
					local p = properties[i]
					local glyph = p.Glyph
						or (
							if type(p.Value) == "boolean"
								then "☑"
								elseif type(p.Value) == "number" then "#"
								elseif type(p.Value) == "string" then "T"
								else "{}"
						)
					rows[#rows + 1] = { Name = p.Name, Glyph = glyph, Value = value(p), Index = i }
				end
			end
		end
	end
	local function expand(_: unknown, key: string, open: boolean)
		collapsed[key] = not open
		build()
		grid:SetSelected({})
		grid:Refresh()
	end
	local function toggle(_: number, row: Grid.Row)
		local key = row.Group
		if type(key) == "string" then
			expand(nil, key, collapsed[key] == true)
		end
	end
	build()
	grid = Grid.new(s, {
		Height = o.Height,
		Items = rows,
		Compact = true,
		CellTooltip = true,
		Dividers = true,
		Columns = {
			{
				Id = "Name",
				Header = "Property",
				MinWidth = 96,
				Sortable = false,
				Render = function(cell, _, row)
					-- A group has no value. DataGrid restores cell bounds on every rebind.
					if row.Group then
						cell.Size = UDim2.new(1, -48, 1, 0)
					else
						cell.Position = UDim2.fromOffset(32, 0)
						cell.Size = UDim2.fromOffset(math.max(0, cell.Size.X.Offset - 20), 32)
					end
					cell.FontFace = if row.Group then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
				end,
			},
			{ Id = "Value", Header = "Value", MinWidth = 136, Sortable = false },
		},
		RowClicked = toggle,
		RowInvoked = function(i, row)
			if row.Group then
				toggle(i, row)
			else
				copy(nil, row.Index :: number)
			end
		end,
		RowMenu = function(i, row)
			if row.Group then
				return {
					{
						Title = "Toggle category",
						Callback = function()
							toggle(i, row)
						end,
					},
				}
			end
			return {
				{
					Title = "Copy value",
					Disabled = o.Copy == nil,
					Callback = function()
						copy(nil, row.Index :: number)
					end,
				},
			}
		end,
	}, decorate)
	return {
		SetProperties = function(_, v)
			properties = v
			build()
			grid:SetSelected({})
			grid:Refresh()
		end,
		SetExpanded = expand,
		CopyValue = copy,
		Destroy = function(_)
			grid:Destroy()
		end,
	}
end
return table.freeze({ new = new })
