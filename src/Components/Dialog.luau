--!strict
local textService = game:GetService("TextService")
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
type Action = { Title: string, Callback: (() -> ())? }
export type Options = { Title: string, Content: string, Primary: Action, Secondary: Action? }
local function new(parent: UI.Scope, o: Options)
	-- Authentic WinUI 3 ContentDialog: scoped to the window shell, hugs content height,
	-- with a subtle divider and darker footer button tray.
	local dialogWidth = 420
	local innerW = dialogWidth - 48
	local titleBounds = textService:GetTextSize(
		o.Title,
		Theme.Typography.HeadingSize,
		Theme.Typography.Heading,
		Vector2.new(innerW, 1000)
	)
	local bodyBounds = textService:GetTextSize(
		o.Content,
		Theme.Typography.BodySize - 1,
		Theme.Typography.Body,
		Vector2.new(innerW, 2000)
	)
	local bodyH = math.clamp(math.ceil(titleBounds.Y) + 12 + math.ceil(bodyBounds.Y) + 52, 104, 340)
	local footerH = 82
	local totalH = bodyH + footerH
	local s = UI.popup(parent, nil, dialogWidth, totalH, { pad = 0, modal = true })
	local scroll = UI.scroll(s, s.host)
	scroll.Position = UDim2.fromOffset(24, 24)
	scroll.Size = UDim2.new(1, -48, 1, -(footerH + 40))
	local layout = scroll:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, 8)
	end
	local title = UI.label(s, scroll, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.TextSize = Theme.Typography.HeadingSize
	UI.wrap(title)
	local body = UI.label(s, scroll, o.Content, false, "DialogBody")
	body.TextSize = Theme.Typography.BodySize - 1
	body.LayoutOrder = 1
	UI.wrap(body)
	local divider = UI.frame(s, s.host, "Divider", UDim2.new(1, 0, 0, 1))
	divider.AnchorPoint = Vector2.new(0, 1)
	divider.Position = UDim2.new(0, 0, 1, -footerH)
	divider.BackgroundTransparency = 0
	local footer = UI.frame(s, s.host, "Footer", UDim2.new(1, 0, 0, footerH))
	footer.AnchorPoint = Vector2.new(0, 1)
	-- Keep the body and command tray inside the dialog's one-pixel rim.
	footer.Position = UDim2.fromScale(0, 1)
	footer.BackgroundTransparency = 0
	local footerCorner = UI.corner(s.owner, footer, Theme.Radius.Surface)
	footerCorner.TopLeftRadius = UDim.new(0, 0)
	footerCorner.TopRightRadius = UDim.new(0, 0)
	local function sizeDivider()
		local h = math.max(1, if s.host.AbsoluteSize.Y > 0 then s.host.AbsoluteSize.Y / s.ctx.scale() else totalH)
		local inset = if UI.hasInnerStroke then Theme.StrokeWidth / s.ctx.scale() else 0
		footer.Position = UDim2.new(0, inset, 1, -inset)
		footer.Size = UDim2.new(1, -2 * inset, 0, footerH - inset)
		divider.Position = UDim2.new(0, inset, 1, -footerH)
		divider.Size = UDim2.new(1, -2 * inset, (Theme.StrokeWidth / s.ctx.scale()) / h, 0)
	end
	UI.paint(s, function(p)
		divider.BackgroundColor3 = p.CardStroke
		sizeDivider()
		footer.BackgroundColor3 = p.LayerFillAlt
	end)
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeDivider))
	local function action(config: Action, primary: boolean)
		local b = UI.button(s, footer, config.Title, primary)
		b.AnchorPoint = Vector2.new(0, 0.5)
		b.Size = if o.Secondary then UDim2.new(0.5, -28, 0, 34) else UDim2.new(1, -48, 0, 34)
		b.Position = if primary then UDim2.new(0, 24, 0.5, 0) else UDim2.new(0.5, 4, 0.5, 0)
		s.owner:Give(b.Activated:Connect(function()
			if s.owner:IsDestroyed() then
				return
			end
			s.owner:Destroy()
			if config.Callback then
				config.Callback()
			end
		end))
		return b
	end
	local primary = action(o.Primary, true)
	if o.Secondary then
		action(o.Secondary, false)
	end
	UI.trapFocus(s.owner, s.ctx, s.overlay :: Frame, function()
		return primary
	end, nil)
	return {
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
