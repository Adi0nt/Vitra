--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)

export type Options = {
	Title: string,
	Themes: { Theme.Name }?,
	Default: Theme.Name?,
	Callback: ((Theme.Name) -> ())?,
}
export type Handle = {
	GetValue: (self: Handle) -> Theme.Name,
	SetValue: (self: Handle, name: Theme.Name, silent: boolean?) -> (),
	Destroy: (self: Handle) -> (),
}
local defaults: { Theme.Name } = { "Light", "Dark", "Aquatic", "Desert", "Dusk", "Night sky" }

local function miniature(s: UI.Scope, button: TextButton, name: Theme.Name, selected: () -> Theme.Name)
	local function block(host: GuiObject, id: string, x: number, y: number, w: number, h: number, r: number): Frame
		local f = UI.frame(s, host, id, UDim2.fromScale(w, h))
		f.Position = UDim2.fromScale(x, y)
		f.BackgroundTransparency = 0
		UI.round(s, f, r)
		return f
	end
	local panel = UI.frame(s, button, "PreviewWindow", UDim2.new(1, -12, 1, -36))
	panel.Position = UDim2.fromOffset(6, 6)
	panel.BackgroundTransparency = 0
	UI.round(s, panel, 6)
	-- Inner strokes on the panel itself are covered by the caption and page.
	local outline = UI.frame(s, panel, "PreviewBorder", UDim2.fromScale(1, 1))
	outline.ZIndex = 2
	UI.round(s, outline, 6)
	local rim = UI.hairline(s.owner, outline, s.ctx.scale)
	local title = block(panel, "PreviewCaption", 0, 0, 1, 0.21, 6)
	local dot = block(panel, "PreviewIcon", 0.06, 0.08, 0.08, 0.06, 2)
	local page = block(panel, "PreviewPage", 0.29, 0.23, 0.71, 0.77, 6)
	local item = block(panel, "PreviewSelection", 0.04, 0.34, 0.2, 0.1, 2)
	local line = block(panel, "PreviewNavigation", 0.05, 0.53, 0.14, 0.05, 2)
	local heading = block(page, "PreviewHeading", 0.1, 0.14, 0.46, 0.09, 2)
	local card = block(page, "PreviewCard", 0.09, 0.35, 0.81, 0.46, 3)
	local border = UI.hairline(s.owner, card, s.ctx.scale)
	local text = block(card, "PreviewText", 0.09, 0.4, 0.38, 0.16, 2)
	local action = block(card, "PreviewAction", 0.6, 0.26, 0.32, 0.48, 3)
	local label = UI.label(s, button, name, false, "ThemeName")
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.Position = UDim2.new(0, 0, 1, -27)
	label.Size = UDim2.new(1, 0, 0, 24)
	local badge = UI.frame(s, button, "ThemeCheck", UDim2.fromOffset(20, 20))
	badge.Position = UDim2.new(1, -25, 0, 5)
	badge.ZIndex = 3
	badge.BackgroundTransparency = 0
	UI.round(s, badge, "Pill")
	UI.glyph(s, badge, "check", 4, 4, function(p)
		return p.TextOnAccent
	end, 12)
	local stroke = Reactive.create(s.owner, "UIStroke", button, function(line: UIStroke)
		line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end)
	UI.paint(s, function(p)
		local preview = s.ctx.preview
		local q, accented, alpha = Theme.Palettes[name], false, 0
		if preview then
			q, accented, alpha = preview(name)
		end
		panel.BackgroundColor3 = q.LayerFillAlt
		title.BackgroundColor3 = if accented then q.AccentBase else panel.BackgroundColor3
		dot.BackgroundColor3 = if accented then Theme.accentInk(q.AccentBase) else q.TextPrimary
		rim.Color = if accented then q.AccentBase elseif q.IsContrast then q.DialogStroke else q.StrokeStrong
		page.BackgroundColor3 = q.LayerFillDefault
		page.BackgroundTransparency = alpha * 0.6
		card.BackgroundColor3 = q.CardFillDefault
		border.Color = q.CardStroke
		heading.BackgroundColor3 = q.TextPrimary
		text.BackgroundColor3 = q.TextSecondary
		item.BackgroundColor3 = q.AccentFillDefault
		line.BackgroundColor3 = q.TextSecondary
		action.BackgroundColor3 = q.AccentFillDefault
		badge.Visible = selected() == name
		badge.BackgroundColor3 = p.AccentFillDefault
		stroke.Color = if badge.Visible then p.AccentFillDefault else p.StrokeDefault
		stroke.Thickness = (if badge.Visible then 2 else 1) / s.ctx.scale()
	end)
end

local function new(parent: UI.Scope, o: Options): Handle
	local names = table.clone(o.Themes or defaults)
	-- A theme from another picker is a valid value. It only leaves every tile here unselected.
	local initial: Theme.Name = o.Default or names[1]
	assert(#names > 0 and Theme.Palettes[initial], "Expected a theme")
	for i, name in names do
		assert(Theme.Palettes[name] and table.find(names, name) == i, "Invalid or duplicate theme")
	end
	local s = UI.row(parent, o.Title, 0)
	local read, write = Reactive.signal(initial)
	local function set(name: Theme.Name, silent: boolean?)
		if s.owner:IsDestroyed() or read() == name then
			return
		end
		assert(Theme.Palettes[name], "Unknown theme")
		write(name)
		if not silent and o.Callback then
			o.Callback(name)
		end
	end
	local tiles: { TextButton } = {}
	local input = game:GetService("UserInputService")
	local gui = game:GetService("GuiService")
	s.owner:Connect(input.InputBegan, function(key: InputObject, processed: boolean)
		if processed or input:GetFocusedTextBox() or s.ctx.popup or not s.ctx.canUseShortcuts() then
			return
		end
		if
			key.KeyCode ~= Enum.KeyCode.Return
			and key.KeyCode ~= Enum.KeyCode.Space
			and key.KeyCode ~= Enum.KeyCode.ButtonA
		then
			return
		end
		for i, tile in tiles do
			if gui.SelectedObject == tile and UI.visibleIn(tile, s.ctx.view) then
				set(names[i])
				return
			end
		end
	end)
	for i, name in names do
		local tile = UI.ghostButton(s, s.host, "Theme_" .. name, UDim2.new())
		tiles[i] = tile
		miniature(s, tile, name, read)
		s.owner:Connect(tile.Activated, function()
			set(name)
		end)
	end
	local function layout()
		local width = math.max(1, s.host.AbsoluteSize.X / s.ctx.scale() - 32)
		local cols = math.clamp(math.floor((width + 12) / 124), 1, math.min(3, #tiles))
		local step = math.floor((width + 12) / cols)
		for i, tile in tiles do
			tile.Size = UDim2.fromOffset(math.max(1, step - 12), 112)
			tile.Position = UDim2.fromOffset(16 + ((i - 1) % cols) * step, 16 + math.floor((i - 1) / cols) * 124)
			tile.NextSelectionLeft = if (i - 1) % cols > 0 then tiles[i - 1] else nil :: any
			tile.NextSelectionRight = if i % cols > 0 then tiles[i + 1] else nil :: any
			tile.NextSelectionUp = tiles[i - cols]
			tile.NextSelectionDown = tiles[i + cols]
		end
		s.host.Size = UDim2.new(1, 0, 0, 20 + math.ceil(#tiles / cols) * 124)
	end
	Reactive.effect(s.owner, layout)
	s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), layout)
	return {
		GetValue = function(_)
			return read()
		end,
		SetValue = function(_, name, silent)
			set(name, silent)
		end,
		Destroy = function()
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
