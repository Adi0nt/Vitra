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
local textService = game:GetService("TextService")
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 0)
	local glyph = UI.icon(s, s.host, o.Icon, 16, 13, nil, 20)
	local inner = UI.frame(s, s.host, "Text", UDim2.new(1, -66, 0, 0))
	inner.Position = UDim2.fromOffset(if glyph then 52 else 16, 12)
	local align = xAlign(o.Alignment)
	local title = UI.label(s, inner, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.RichText = o.RichText == true
	title.TextXAlignment = align
	title.TextWrapped = true
	title.TextTruncate = Enum.TextTruncate.None
	local desc = UI.label(s, inner, o.Description or "", true)
	desc.RichText = o.RichText == true
	desc.TextXAlignment = align
	desc.TextWrapped = true
	desc.TextTruncate = Enum.TextTruncate.None
	local readTitle, writeTitle = Flux.signal(o.Title)
	local readDesc, writeDesc = Flux.signal(o.Description or "")
	-- Heights are measured here instead of using AutomaticSize. After a window
	-- resize Roblox can keep a stale zero-width measurement and wrap every
	-- character onto its own line.
	local function measure(label: TextLabel, width: number): number
		local ok, bounds = pcall(function()
			return textService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(width, 10000))
		end)
		return if ok then math.max(20, math.ceil(bounds.Y) + 2) else 20
	end
	local function layout()
		local w = s.host.AbsoluteSize.X / s.ctx.scale()
		if w <= 0 then
			return
		end
		local showIcon = glyph ~= nil and w >= 235
		local left = if showIcon then 52 else 16
		if glyph then
			glyph.Visible = showIcon
		end
		local width = math.max(1, math.floor(w - left - 16))
		inner.Position = UDim2.fromOffset(left, 12)
		inner.Size = UDim2.fromOffset(width, 0)
		local titleH = measure(title, width)
		title.Size = UDim2.fromOffset(width, titleH)
		title.Position = UDim2.new()
		local y = titleH
		local text = readDesc()
		desc.Visible = text ~= ""
		if text ~= "" then
			local descH = measure(desc, width)
			desc.Size = UDim2.fromOffset(width, descH)
			desc.Position = UDim2.fromOffset(0, y + 2)
			y += 2 + descH
		end
		s.host.Size = UDim2.new(1, 0, 0, 12 + y + 10)
	end
	Flux.effect(s.owner, function()
		title.Text = readTitle()
		desc.Text = readDesc()
		layout()
	end)
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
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
local function divider(parent: UI.Scope, o: DividerOptions?): UI.Handle & { SetTitle: ((unknown, string) -> ())? }
	local cfg: DividerOptions = o or {}
	local hasTitle = cfg.Title ~= nil and cfg.Title ~= ""
	local s = UI.row(parent, cfg.Title or "Rule", 0, nil, nil, nil, nil, true)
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
