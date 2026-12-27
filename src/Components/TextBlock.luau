--!strict
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
export type Options = {
	Text: string,
	Height: number?,
	Monospace: boolean?,
	Selectable: boolean?,
	Copy: ((string) -> ())?,
}
export type Handle = {
	SetText: (unknown, string) -> (),
	GetText: (unknown) -> string,
	Copy: (unknown) -> (),
	Destroy: (unknown) -> (),
}
local function new(parent: UI.Scope, o: Options, selectable: boolean?): Handle
	local s = UI.row(parent, "TextBlock", 0)
	s.host.Size = UDim2.new(1, 0, 0, o.Height or 40)
	local label: TextBox | TextLabel
	if selectable or o.Selectable then
		label = Reactive.create(s.owner, "TextBox", s.host, function(b: TextBox)
			b.Name = "SelectableTextBlock"
			b.TextEditable = false
			b.ClearTextOnFocus = false
			b.MultiLine = true
			b.BackgroundTransparency = 1
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.FontFace = Theme.Typography.BodyFace
			b.TextSize = Theme.Typography.BodySize
		end)
		UI.focusRing(s, label, Theme.Radius.Control)
	else
		label = UI.label(s, s.host, "", false)
	end
	label.Text = o.Text
	label.TextWrapped = true
	label.ClipsDescendants = true
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, if o.Copy then -60 else -24, 1, 0)
	if o.Monospace then
		label.Font = Enum.Font.Code
	end
	UI.paint(s, function(p)
		label.TextColor3 = p.TextPrimary
	end)
	local function copy()
		if o.Copy then
			o.Copy(label.Text)
		end
	end
	if o.Copy then
		local button = UI.ghostButton(s, s.host, "Copy", UDim2.fromOffset(32, 32))
		button.Position = UDim2.new(1, -40, 0.5, -16)
		UI.tooltip(s, button, "Copy")
		UI.glyph(s, button, "copy", 8, 8, nil, 16)
		s.owner:Connect(button.Activated, copy)
	end
	return {
		GetText = function(_)
			return label.Text
		end,
		SetText = function(_, v)
			label.Text = v
		end,
		Copy = function(_)
			copy()
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
