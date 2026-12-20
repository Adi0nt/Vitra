--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
export type Alignment = "Left" | "Center" | "Right"
export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	RichText: boolean?,
	Alignment: Alignment?,
}
export type DividerOptions = {
	Title: string?,
	RichText: boolean?,
	Alignment: Alignment?,
}
local function xAlign(mode: Alignment?): Enum.TextXAlignment
	return if mode == "Center"
		then Enum.TextXAlignment.Center
		elseif mode == "Right" then Enum.TextXAlignment.Right
		else Enum.TextXAlignment.Left
end
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local glyph = UI.icon(s, s.host, o.Icon, 16, 14, nil, 18)
	local inner = UI.frame(s, s.host, "Text", UDim2.new(1, -66, 0, 0))
	inner.Position = UDim2.fromOffset(if glyph then 50 else 16, 12)
	inner.AutomaticSize = Enum.AutomaticSize.Y
	local function layout()
		local w = s.host.AbsoluteSize.X / s.ctx.scale()
		local showIcon = glyph ~= nil and (w <= 0 or w >= 235)
		local left = if showIcon then 50 else 16
		if glyph then
			glyph.Visible = showIcon
		end
		inner.Position = UDim2.fromOffset(left, 12)
		inner.Size = UDim2.new(1, -left - 16, 0, 0)
	end
	layout()
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	UI.list(s, inner, 2)
	local align = xAlign(o.Alignment)
	local title = UI.label(s, inner, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.RichText = o.RichText == true
	title.TextXAlignment = align
	UI.wrap(title)
	local desc = UI.label(s, inner, o.Description or "", true)
	desc.LayoutOrder = 1
	desc.RichText = o.RichText == true
	desc.TextXAlignment = align
	UI.wrap(desc)
	local readTitle, writeTitle = Flux.signal(o.Title)
	local readDesc, writeDesc = Flux.signal(o.Description or "")
	Flux.effect(s.owner, function()
		title.Text = readTitle()
		desc.Text = readDesc()
		desc.Visible = readDesc() ~= ""
	end)
	local pad = UI.frame(s, inner, "Gap", UDim2.fromOffset(1, 10))
	pad.LayoutOrder = 2
	return {
		SetTitle = function(_, value: string)
			writeTitle(value)
		end,
		SetDesc = function(_, value: string)
			writeDesc(value)
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
-- Lightweight WinUI 3 section hairline rule or subtle subheader inside a card.
local function divider(parent: UI.Scope, o: DividerOptions?)
	local cfg: DividerOptions = o or {}
	local hasTitle = cfg.Title ~= nil and cfg.Title ~= ""
	local s = UI.row(parent, cfg.Title or "Rule", 0)
	s.host.Size = UDim2.new(1, 0, 0, if hasTitle then 34 else 13)
	if hasTitle then
		local align = cfg.Alignment or "Left"
		local lbl = UI.label(s, s.host, cfg.Title :: string, true, "DividerTitle")
		lbl.FontFace = Theme.Typography.SemiBoldFace
		lbl.TextSize = Theme.Typography.CaptionSize
		lbl.RichText = cfg.RichText == true
		lbl.TextXAlignment = xAlign(align)
		lbl.Position = UDim2.fromOffset(16, 7)
		lbl.Size = UDim2.new(1, -32, 0, 20)
		return {
			SetTitle = function(_, value: string)
				lbl.Text = value
			end,
			Destroy = function(_self: unknown)
				s.owner:Destroy()
			end,
		}
	end
	local rule = UI.frame(s, s.host, "RuleLine", UDim2.new(1, 0, 1, 0))
	rule.BackgroundTransparency = 0
	rule.ZIndex = 0
	UI.paint(s, function(p)
		rule.BackgroundColor3 = p.LayerFillAlt
	end)
	return {
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, divider = divider })
