--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Reorder = require(script.Parent.Parent.Core.Reorder)
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")

export type Item = { Id: string, Title: string, Icon: string?, Description: string? }
export type Options = {
	Title: string,
	Items: { Item },
	Default: string?,
	Callback: ((string) -> ())?,
	-- GridView only.
	CanReorder: boolean?,
	Reordered: (({ string }, string) -> ())?,
}

local function new(parent: UI.Scope, o: Options, flip: boolean)
	local items = table.clone(o.Items)
	local indices: { [string]: number } = {}
	for i, item in items do
		assert(item.Id:find("%S") and not indices[item.Id], "Gallery requires unique item IDs")
		items[i] = table.clone(item)
		indices[item.Id] = i
	end
	assert(#items > 0 and (not o.Default or indices[o.Default]), "Gallery requires a valid selection")
	local s = UI.row(parent, o.Title, 0)
	local heading = UI.label(s, s.host, o.Title, false)
	heading.Position = UDim2.fromOffset(16, 10)
	heading.Size = UDim2.new(1, -90, 0, 20)
	heading.FontFace = Theme.Typography.SemiBoldFace
	local index, write = Reactive.signal(indices[o.Default or items[1].Id])
	local count = UI.label(s, s.host, "", true, "GalleryCount")
	count.Position = UDim2.new(1, -80, 0, 10)
	count.Size = UDim2.fromOffset(64, 20)
	count.TextXAlignment = Enum.TextXAlignment.Right
	UI.paint(s, function()
		count.Text = if flip
			then string.format("%d / %d", index(), #items)
			else if #items == 1 then "1 item" else string.format("%d items", #items)
	end)
	local function order(): { string }
		local ids: { string } = {}
		for i, item in items do
			ids[i] = item.Id
		end
		return ids
	end
	local function selectIndex(i: number?)
		if not i or not items[i] or s.owner:IsDestroyed() or i == index() then
			return
		end
		write(i)
		if o.Callback then
			o.Callback(items[i].Id)
		end
	end
	local body = UI.frame(s, s.host, if flip then "FlipView" else "GridView", UDim2.new(1, -32, 1, -50))
	body.Position = UDim2.fromOffset(16, 36)
	local function updateHeaderLayout(bodyY: number, compact: boolean)
		if compact then
			heading.Size = UDim2.new(1, -32, 0, 20)
			count.Position = UDim2.fromOffset(16, 30)
			count.Size = UDim2.new(1, -32, 0, 18)
			count.TextXAlignment = Enum.TextXAlignment.Left
		else
			heading.Size = UDim2.new(1, -90, 0, 20)
			count.Position = UDim2.new(1, -80, 0, 10)
			count.Size = UDim2.fromOffset(64, 20)
			count.TextXAlignment = Enum.TextXAlignment.Right
		end
		body.Position = UDim2.fromOffset(16, bodyY)
		body.Size = UDim2.new(1, -32, 1, -(bodyY + 14))
	end
	if flip then
		s.host.Size = UDim2.new(1, 0, 0, 158)
		UI.surface(s, body, Theme.Radius.Control)
		body.BackgroundTransparency = 0
		UI.paint(s, function(p)
			body.BackgroundColor3 = p.CardFillDefault
		end)
		local viewport = UI.frame(s, body, "Viewport", UDim2.new(1, -80, 1, 0))
		viewport.Position = UDim2.fromOffset(40, 0)
		viewport.ClipsDescendants = true
		local pages: { Frame } = {}
		local details: { TextLabel } = {}
		local moves = {}
		for i, item in items do
			local page = UI.frame(s, viewport, "Page_" .. item.Id, UDim2.fromScale(1, 1))
			page.Visible = i == index()
			pages[i] = page
			moves[i] = UI.tween(s, page)
			local symbol = UI.icon(s, page, item.Icon or "folder", 0, 0, function(p)
				return p.AccentText
			end, 30)
			if symbol then
				symbol.Position = UDim2.new(0.5, -15, 0, 14)
			end
			local title = UI.label(s, page, item.Title, false, "ItemTitle")
			title.FontFace = Theme.Typography.SemiBoldFace
			title.TextXAlignment = Enum.TextXAlignment.Center
			title.Position = UDim2.fromOffset(8, 51)
			title.Size = UDim2.new(1, -16, 0, 20)
			local detail = UI.label(s, page, item.Description or "", true, "ItemDescription")
			detail.TextXAlignment = Enum.TextXAlignment.Center
			detail.Position = UDim2.fromOffset(8, 72)
			detail.Size = UDim2.new(1, -16, 0, 34)
			detail.TextWrapped = true
			detail.TextTruncate = Enum.TextTruncate.AtEnd
			detail.TextYAlignment = Enum.TextYAlignment.Top
			details[i] = detail
		end
		local previous = index()
		UI.paint(s, function()
			local current = index()
			if current == previous then
				return
			end
			pages[previous].Visible = false
			local page = pages[current]
			page.Position = UDim2.fromOffset(if current > previous then 28 else -28, 0)
			page.Visible = true
			moves[current]({ Position = UDim2.fromOffset(0, 0) }, Theme.Motion.Slide)
			previous = current
		end)
		local navButtons: { { btn: TextButton, right: boolean } } = {}
		for _, step in { -1, 1 } do
			local right = step == 1
			-- A 16px plate with a caret, inside a wider hit area.
			local b = UI.plainButton(s, body, if right then "FlipNext" else "FlipPrevious", UDim2.fromOffset(32, 40))
			b.Position = UDim2.new(if right then 1 else 0, if right then -36 else 4, 0.5, -20)
			local plate = UI.frame(s, b, "FlipPlate", UDim2.new(0, 16, 1, -2))
			plate.AnchorPoint = Vector2.new(0.5, 0.5)
			plate.Position = UDim2.fromScale(0.5, 0.5)
			UI.surface(s, plate, Theme.Radius.Control)
			UI.paint(s, function(p)
				plate.BackgroundColor3 = p.FlyoutFillDefault
			end)
			local hover = UI.pointer(s, b)
			local caret = UI.caret(s, b, if right then "caretRight" else "caretLeft", function(p)
				return if hover() then p.TextSecondary else p.StrokeStrong
			end)
			caret.ZIndex = 2
			UI.paint(s, function()
				b.Visible = items[index() + step] ~= nil
			end)
			s.owner:Connect(b.Activated, function()
				selectIndex(index() + step)
			end)
			table.insert(navButtons, { btn = b, right = right })
		end
		local function layoutFlip()
			local rawW = s.host.AbsoluteSize.X / s.ctx.scale()
			local compact = rawW > 0 and rawW < 230
			updateHeaderLayout(if compact then 52 else 36, compact)
			if compact then
				s.host.Size = UDim2.new(1, 0, 0, 214)
				viewport.Position = UDim2.fromOffset(4, 0)
				viewport.Size = UDim2.new(1, -8, 1, -34)
				for _, d in details do
					d.Size = UDim2.new(1, -16, 0, 40)
				end
				for _, nav in navButtons do
					nav.btn.Size = UDim2.fromOffset(28, 28)
					nav.btn.Position = UDim2.new(if nav.right then 1 else 0, if nav.right then -32 else 4, 1, -32)
				end
			else
				s.host.Size = UDim2.new(1, 0, 0, 158)
				viewport.Position = UDim2.fromOffset(40, 0)
				viewport.Size = UDim2.new(1, -80, 1, 0)
				for _, d in details do
					d.Size = UDim2.new(1, -16, 0, 34)
				end
				for _, nav in navButtons do
					nav.btn.Size = UDim2.fromOffset(32, 40)
					nav.btn.Position = UDim2.new(if nav.right then 1 else 0, if nav.right then -36 else 4, 0.5, -20)
				end
			end
		end
		layoutFlip()
		s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), layoutFlip)
	else
		local tiles: { TextButton } = {}
		local reorder = if o.CanReorder then Reorder.new(s) else nil
		-- Changes whenever the tiles swap places, so their outlines repaint.
		local arranged, setArranged = Reactive.signal(0)
		local revision, columnCount = 0, 1
		local layoutGrid: () -> ()
		local function move(id: string, to: number)
			local from = indices[id]
			if not from or s.owner:IsDestroyed() then
				return
			end
			to = math.clamp(to, 1, #items)
			if to == from then
				return
			end
			local selected = items[index()].Id
			table.insert(items, to, table.remove(items, from) :: Item)
			table.insert(tiles, to, table.remove(tiles, from) :: TextButton)
			for i, item in items do
				indices[item.Id] = i
			end
			write(indices[selected])
			revision += 1
			setArranged(revision)
			layoutGrid()
			if o.Reordered then
				o.Reordered(order(), id)
			end
		end
		local function dragTile(id: string, tile: TextButton, start: Vector2): Reorder.Drag?
			local from = indices[id]
			local grab = start - tile.AbsolutePosition
			local ghost = Reorder.preview(s, items[from].Title, tile.AbsoluteSize / s.ctx.scale())
			-- The number of tiles that sit before the drop point.
			local gap = from
			return {
				Scroll = Reorder.scroller(s, s.host),
				Move = function(at: Vector2)
					local factor = s.ctx.scale()
					ghost.follow(at - grab)
					gap = 0
					for i, other in tiles do
						local corner, size = other.AbsolutePosition, other.AbsoluteSize
						if at.Y >= corner.Y + size.Y or (at.Y >= corner.Y and at.X > corner.X + size.X / 2) then
							gap = i
						end
					end
					-- Draw the line on the pointer's row, even where the gap wraps to the next one.
					local after = tiles[gap + 1]
					local leading = after ~= nil
						and (
							gap == 0
							or (
								at.Y >= after.AbsolutePosition.Y
								and at.Y < after.AbsolutePosition.Y + after.AbsoluteSize.Y
							)
						)
					local beside = if leading then after else tiles[gap]
					local x = beside.AbsolutePosition.X
						+ (if leading then -5 * factor else beside.AbsoluteSize.X + 3 * factor)
					ghost.mark(
						Vector2.new(x, beside.AbsolutePosition.Y),
						Vector2.new(2, beside.AbsoluteSize.Y / factor)
					)
				end,
				Finish = function(apply: boolean)
					ghost.destroy()
					if apply then
						move(id, if gap >= from then gap else gap + 1)
					end
				end,
			}
		end
		for i, item in items do
			local id = item.Id
			local b = UI.ghostButton(s, body, "Tile_" .. id, UDim2.fromOffset(100, 76))
			tiles[i] = b
			local border = UI.hairline(s.owner, b, function()
				arranged()
				-- Keep the selected outline two physical pixels wide at every window scale.
				return s.ctx.scale() / (if indices[id] == index() then 2 else 1)
			end)
			local glyph = UI.icon(s, b, item.Icon or "folder", 0, 0, function(p)
				return p.TextPrimary
			end, 24)
			if glyph then
				glyph.Position = UDim2.new(0.5, -12, 0, 13)
			end
			local caption = UI.label(s, b, item.Title, false, "TileTitle")
			caption.TextXAlignment = Enum.TextXAlignment.Center
			caption.Size = UDim2.new(1, -12, 0, 20)
			caption.Position = UDim2.fromOffset(6, 45)
			UI.paint(s, function(p)
				arranged()
				border.Color = if indices[id] == index() then p.AccentFillDefault else p.StrokeDefault
			end)
			s.owner:Connect(b.Activated, function(event)
				if not (reorder and reorder.suppressed(event)) then
					selectIndex(indices[id])
				end
			end)
			if reorder then
				s.owner:Connect(b.InputBegan, function(event)
					reorder.press(event, b, function(start)
						return dragTile(id, b, start)
					end)
				end)
			end
		end
		local function layout()
			local rawW = s.host.AbsoluteSize.X / s.ctx.scale()
			local compact = rawW > 0 and rawW < 230
			local bodyY = if compact then 52 else 36
			updateHeaderLayout(bodyY, compact)
			local width = body.AbsoluteSize.X / s.ctx.scale()
			local columns = math.clamp(math.floor((width + 8) / 116), 1, #items)
			columnCount = columns
			for i, b in tiles do
				local col = (i - 1) % columns
				b.Size = UDim2.new(1 / columns, 8 / columns - 8, 0, 76)
				b.Position = UDim2.new(col / columns, 8 * col / columns, 0, math.floor((i - 1) / columns) * 84)
			end
			s.host.Size = UDim2.new(1, 0, 0, bodyY + 6 + math.ceil(#items / columns) * 84)
		end
		layoutGrid = layout
		layout()
		s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), layout)
		s.owner:Connect(body:GetPropertyChangedSignal("AbsoluteSize"), layout)
		-- Alt+Shift+arrows move the focused tile.
		if reorder then
			local function held(a: Enum.KeyCode, b: Enum.KeyCode): boolean
				return input:IsKeyDown(a) or input:IsKeyDown(b)
			end
			-- Roblox can move the focus on the arrow press itself, so note the tile as the modifiers go down.
			local grabbed: TextButton? = nil
			s.owner:Connect(input.InputBegan, function(event)
				local key = event.KeyCode
				local selected = gui.SelectedObject
				local focused = if selected and table.find(tiles, selected :: TextButton)
					then selected :: TextButton
					else nil
				if
					key == Enum.KeyCode.LeftAlt
					or key == Enum.KeyCode.RightAlt
					or key == Enum.KeyCode.LeftShift
					or key == Enum.KeyCode.RightShift
				then
					grabbed = focused
					return
				end
				local step = if key == Enum.KeyCode.Left
					then -1
					elseif key == Enum.KeyCode.Right then 1
					elseif key == Enum.KeyCode.Up then -columnCount
					elseif key == Enum.KeyCode.Down then columnCount
					else 0
				local chosen = grabbed or focused
				local from = if chosen then table.find(tiles, chosen) else nil
				if
					step == 0
					or not from
					or s.ctx.popup
					or not s.ctx.canUseShortcuts()
					or input:GetFocusedTextBox()
					or not held(Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt)
					or not held(Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift)
				then
					return
				end
				local tile = tiles[from]
				move(items[from].Id, from + step)
				gui.SelectedObject = tile
				-- Roblox may also move the selection for the same key press.
				task.defer(function()
					if not s.owner:IsDestroyed() then
						gui.SelectedObject = tile
					end
				end)
			end)
		end
	end
	return {
		GetOrder = function(_: unknown)
			return order()
		end,
		GetValue = function(_: unknown)
			return items[index()].Id
		end,
		SetValue = function(_: unknown, id: string)
			selectIndex(indices[id])
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
