--!strict
local textService = game:GetService("TextService")
local input = game:GetService("UserInputService")
local guiService = game:GetService("GuiService")
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
type Action = { Title: string, Callback: (() -> ())? }
export type Options = {
	Title: string,
	Content: string,
	Primary: Action,
	Secondary: Action?,
	-- A third button, also run by Escape.
	Close: Action?,
	-- Takes the accent color and initial focus, and answers Enter. Primary is accented when omitted.
	Default: ("Primary" | "Secondary" | "Close")?,
}
local function new(parent: UI.Scope, o: Options)
	-- Authentic WinUI 3 ContentDialog: scoped to the window shell, hugs content height,
	-- with a subtle divider and darker footer button tray.
	local actions: { { name: string, config: Action } } = { { name = "Primary", config = o.Primary } }
	if o.Secondary then
		table.insert(actions, { name = "Secondary", config = o.Secondary })
	end
	if o.Close then
		table.insert(actions, { name = "Close", config = o.Close })
	end
	-- A lone button keeps to the right half instead of stretching across the tray.
	local count = #actions
	local slots = math.max(2, count)
	-- WinUI sizes the dialog to its content, between 320 and 548px.
	local function measure(text: string, size: number, font: Enum.Font, width: number): Vector2
		return textService:GetTextSize(text, size, font, Vector2.new(width, 10000))
	end
	local button = 0
	for _, entry in actions do
		button = math.max(button, UI.textWidth(entry.config.Title) + 24)
	end
	local natural = math.max(
		measure(o.Title, Theme.Typography.HeadingSize, Theme.Typography.Heading, 500).X,
		measure(o.Content, Theme.Typography.BodySize, Theme.Typography.Body, 500).X,
		button * slots + 8 * (slots - 1)
	)
	local dialogWidth = math.clamp(math.ceil(natural) + 52, 320, 548)
	local innerW = dialogWidth - 48
	local titleBounds = measure(o.Title, Theme.Typography.HeadingSize, Theme.Typography.Heading, innerW)
	local bodyBounds = measure(o.Content, Theme.Typography.BodySize, Theme.Typography.Body, innerW)
	local footerH = 80
	local totalH = math.clamp(math.ceil(titleBounds.Y) + 12 + math.ceil(bodyBounds.Y) + 52 + footerH, 184, 756)
	local s = UI.popup(parent, nil, dialogWidth, totalH, {
		pad = 0,
		modal = true,
		escaped = function()
			local close = o.Close
			if close and close.Callback then
				close.Callback()
			end
		end,
	})
	local scroll = UI.scroll(s, s.host)
	scroll.Position = UDim2.fromOffset(24, 24)
	scroll.Size = UDim2.new(1, -48, 1, -(footerH + 48))
	local layout = scroll:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.Padding = UDim.new(0, 12)
	end
	local title = UI.label(s, scroll, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.TextSize = Theme.Typography.HeadingSize
	UI.wrap(title)
	local body = UI.label(s, scroll, o.Content, false, "DialogBody")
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
	local function run(config: Action)
		if s.owner:IsDestroyed() then
			return
		end
		s.owner:Destroy()
		if config.Callback then
			config.Callback()
		end
	end
	-- Equal columns inside 24 px margins with 8 px gaps.
	local trim = (48 + 8 * (slots - 1)) / slots
	local preferred: TextButton? = nil
	local preferredAction = o.Primary
	for i, entry in actions do
		local isDefault = entry.name == (o.Default or "Primary")
		local b = UI.button(s, footer, entry.config.Title, isDefault)
		b.AnchorPoint = Vector2.new(0, 0.5)
		local column = if count == 1 then 1 else i - 1
		b.Size = UDim2.new(1 / slots, -math.round(trim), 0, UI.controlHeight())
		b.Position = UDim2.new(column / slots, math.round(24 - column * (trim - 8)), 0.5, 0)
		s.owner:Give(b.Activated:Connect(function()
			run(entry.config)
		end))
		if isDefault or not preferred then
			preferred, preferredAction = b, entry.config
		end
	end
	if o.Default then
		-- A selected button already handles Enter itself.
		s.owner:Give(input.InputBegan:Connect(function(key, processed)
			if not processed and key.KeyCode == Enum.KeyCode.Return and not guiService.SelectedObject then
				run(preferredAction)
			end
		end))
	end
	UI.trapFocus(s.owner, s.ctx, s.overlay :: Frame, function()
		return preferred
	end, nil)
	return {
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
