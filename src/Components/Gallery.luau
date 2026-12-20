--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Flux = require(script.Parent.Parent.Core.Flux)

export type Item = { Id: string, Title: string, Icon: string?, Description: string? }
export type Options = { Title: string, Items: { Item }, Default: string?, Callback: ((string) -> ())? }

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
	local index, write = Flux.signal(indices[o.Default or items[1].Id])
	local count = UI.label(s, s.host, "", true, "GalleryCount")
	count.Position = UDim2.new(1, -80, 0, 10)
	count.Size = UDim2.fromOffset(64, 20)
	count.TextXAlignment = Enum.TextXAlignment.Right
	UI.paint(s, function()
		count.Text = if flip
			then string.format("%d / %d", index(), #items)
			else if #items == 1 then "1 item" else string.format("%d items", #items)
	end)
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
		local navButtons: { { btn: TextButton, right: boolean, glyph: GuiObject } } = {}
		for _, step in { -1, 1 } do
			local right = step == 1
			local b = UI.ghostButton(s, body, if right then "FlipNext" else "FlipPrevious", UDim2.fromOffset(32, 40))
			b.Position = UDim2.new(if right then 1 else 0, if right then -36 else 4, 0.5, -20)
			local glyph = UI.glyph(s, b, if right then "chevronRight" else "chevronLeft", 8, 12, nil, 16)
			UI.paint(s, function()
				b.Visible = items[index() + step] ~= nil
			end)
			s.owner:Give(b.Activated:Connect(function()
				selectIndex(index() + step)
			end))
			table.insert(navButtons, { btn = b, right = right, glyph = glyph })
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
					nav.glyph.Position = UDim2.fromOffset(6, 6)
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
					nav.glyph.Position = UDim2.fromOffset(8, 12)
				end
			end
		end
		layoutFlip()
		s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutFlip))
	else
		local tiles: { TextButton } = {}
		for i, item in items do
			local b = UI.ghostButton(s, body, "Tile_" .. item.Id, UDim2.fromOffset(100, 76))
			tiles[i] = b
			local border = UI.hairline(s.owner, b, function()
				-- Keep the selected outline two physical pixels wide at every window scale.
				return s.ctx.scale() / (if i == index() then 2 else 1)
			end)
			local glyph = UI.icon(s, b, item.Icon or "folder", 0, 0, function(p)
				return if i == index() then p.AccentText else p.TextPrimary
			end, 24)
			if glyph then
				glyph.Position = UDim2.new(0.5, -12, 0, 13)
			end
			local caption = UI.label(s, b, item.Title, false, "TileTitle")
			caption.TextXAlignment = Enum.TextXAlignment.Center
			caption.Size = UDim2.new(1, -12, 0, 20)
			caption.Position = UDim2.fromOffset(6, 45)
			local badge = UI.frame(s, b, "SelectedBadge", UDim2.fromOffset(16, 16))
			badge.Position = UDim2.new(1, -22, 0, 6)
			UI.round(s, badge, "Pill")
			badge.BackgroundTransparency = 0
			UI.glyph(s, badge, "check", 2, 2, function(p)
				return p.TextOnAccent
			end, 12)
			UI.paint(s, function(p)
				badge.Visible = i == index()
				badge.BackgroundColor3 = p.AccentFillDefault
				border.Color = if badge.Visible then p.AccentFillDefault else p.StrokeDefault
			end)
			s.owner:Give(b.Activated:Connect(function()
				selectIndex(i)
			end))
		end
		local function layout()
			local rawW = s.host.AbsoluteSize.X / s.ctx.scale()
			local compact = rawW > 0 and rawW < 230
			local bodyY = if compact then 52 else 36
			updateHeaderLayout(bodyY, compact)
			local width = body.AbsoluteSize.X / s.ctx.scale()
			local columns = math.clamp(math.floor((width + 8) / 116), 1, #items)
			for i, b in tiles do
				local col = (i - 1) % columns
				b.Size = UDim2.new(1 / columns, 8 / columns - 8, 0, 76)
				b.Position = UDim2.new(col / columns, 8 * col / columns, 0, math.floor((i - 1) / columns) * 84)
			end
			s.host.Size = UDim2.new(1, 0, 0, bodyY + 6 + math.ceil(#items / columns) * 84)
		end
		layout()
		s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
		s.owner:Give(body:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	end
	return {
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
