--!strict
local input = game:GetService("UserInputService")
local textService = game:GetService("TextService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Layout = require(script.Parent.Parent.Core.WindowLayout)

type Action = { Title: string, Callback: (() -> ())? }
export type Options = {
	Title: string,
	Content: string,
	Icon: string?,
	Anchor: GuiObject?,
	TailVisible: boolean?,
	Placement: (
		"Top"
		| "Bottom"
		| "Left"
		| "Right"
		| "Center"
		| "Auto"
		| "TopLeft"
		| "TopRight"
		| "BottomLeft"
		| "BottomRight"
		| "LeftTop"
		| "LeftBottom"
		| "RightTop"
		| "RightBottom"
	)?,
	Primary: Action?,
	Secondary: Action?,
}

local function new(parent: UI.Scope, o: Options)
	local s = UI.child(parent)
	local width = 320
	local hasIcon = o.Icon ~= nil and o.Icon ~= ""
	local titleW = width - (if hasIcon then 86 else 64)
	local bodyW = width - 32
	local titleH = math.ceil(
		textService:GetTextSize(o.Title, Theme.Typography.BodySize, Theme.Typography.Heading, Vector2.new(titleW, 1000)).Y
	)
	local bodyH = math.ceil(
		textService:GetTextSize(
			o.Content,
			Theme.Typography.BodySize - 1,
			Theme.Typography.Body,
			Vector2.new(bodyW, 2000)
		).Y
	)
	local hasButtons = o.Primary ~= nil or o.Secondary ~= nil
	local height = 16 + math.max(20, titleH) + 6 + bodyH + 14 + (if hasButtons then 44 else 0)

	-- Non-blocking floating WinUI 3 TeachingTip (no scrim backdrop).
	s.surface = "Flyout"
	local overlay = UI.frame(s, s.ctx.view, "TeachingTipOverlay", UDim2.fromScale(1, 1))
	overlay.ZIndex = 92
	local card = UI.frame(s, overlay, "TeachingTip", UDim2.fromOffset(width, height))
	card.Active = true
	card.ZIndex = 2
	local tail = UI.frame(s, card, "TeachingTipTail", UDim2.fromOffset(12, 12))
	tail.AnchorPoint = Vector2.new(0.5, 0.5)
	tail.Rotation = 45
	tail.BackgroundTransparency = 0
	tail.Visible = false
	local stroke = UI.surface(s, card, Theme.Radius.Surface)
	UI.shadow(s, overlay, card, Theme.Radius.Surface, 1)
	UI.paint(s, function(p)
		UI.paintFlyout(p, card, stroke)
		tail.BackgroundColor3 = p.FlyoutFillDefault
	end)

	local headerTop = 14
	if hasIcon then
		UI.icon(s, card, o.Icon, 16, headerTop + 1, function(p)
			return p.AccentText
		end, 18)
	end
	local title = UI.label(s, card, o.Title, false, "TipTitle")
	title.FontFace = Theme.Typography.SemiBoldFace
	title.Position = UDim2.fromOffset(if hasIcon then 42 else 16, headerTop)
	title.Size = UDim2.fromOffset(titleW, math.max(20, titleH))
	UI.wrap(title)
	local body = UI.label(s, card, o.Content, true, "TipBody")
	body.TextSize = Theme.Typography.BodySize - 1
	body.Position = UDim2.fromOffset(16, headerTop + math.max(20, titleH) + 6)
	body.Size = UDim2.fromOffset(bodyW, bodyH)
	UI.wrap(body)

	local close = UI.ghostButton(s, card, "CloseTip", UDim2.fromOffset(28, 28))
	close.Position = UDim2.new(1, -36, 0, 10)
	UI.glyph(s, close, "close", 6, 6, function(p)
		return p.TextSecondary
	end, 16)
	UI.tooltip(s, close, "Close tip")
	s.owner:Give(close.Activated:Connect(function()
		s.owner:Destroy()
	end))

	if hasButtons then
		local primary = o.Primary
		local secondary = o.Secondary
		local both = primary ~= nil and secondary ~= nil
		local function addBtn(cfg: Action, isPrimary: boolean, xScale: number, xOffset: number)
			local btn = UI.button(s, card, cfg.Title, isPrimary, 8, 8)
			btn.Size = if both then UDim2.new(0.5, -20, 0, 32) else UDim2.new(1, -32, 0, 32)
			btn.Position = UDim2.new(xScale, xOffset, 1, -44)
			s.owner:Give(btn.Activated:Connect(function()
				if s.owner:IsDestroyed() then
					return
				end
				s.owner:Destroy()
				if cfg.Callback then
					cfg.Callback()
				end
			end))
		end
		if primary then
			addBtn(primary, true, 0, 16)
		end
		if secondary then
			addBtn(secondary, false, if both then 0.5 else 0, if both then 4 else 16)
		end
	end

	local animate, cancelAnimate = UI.tween(s, card)
	local entering = true
	local function place()
		local f = s.ctx.scale()
		local viewSize = s.ctx.view.AbsoluteSize / f
		local w = math.min(width, math.max(120, viewSize.X - 16))
		local h = math.min(height, math.max(80, viewSize.Y - 16))
		local x, y = (viewSize.X - w) / 2, viewSize.Y - h - 18
		local travel = Vector2.new(0, 12)
		local anchor = o.Anchor
		local placement = o.Placement or "Auto"
		local target = Vector2.zero
		local side = ""
		if placement == "Center" then
			y = (viewSize.Y - h) / 2
		elseif anchor and anchor.AbsoluteSize.X > 0 and anchor.AbsoluteSize.Y > 0 then
			local pos = (anchor.AbsolutePosition - s.ctx.view.AbsolutePosition) / f
			local size = anchor.AbsoluteSize / f
			target = pos + size / 2
			local left, right = pos.X - w - 12, pos.X + size.X + 12
			local above, below = pos.Y - h - 12, pos.Y + size.Y + 12
			local horizontal = placement:match("^Left") or placement:match("^Right")
			if horizontal and (left >= 8 or right + w <= viewSize.X - 8) then
				local before = (horizontal == "Left" and left >= 8) or right + w > viewSize.X - 8
				x = if before then left else right
				y = if placement:match("Top$")
					then target.Y - h + 24
					elseif placement:match("Bottom$") then target.Y - 24
					else target.Y - h / 2
				side = if before then "Left" else "Right"
				travel = Vector2.new(if before then 8 else -8, 0)
			else
				local up = (placement:match("^Top") ~= nil or below + h > viewSize.Y - 8) and above >= 8
				y = if up then above else below
				x = if placement:match("Left$")
					then target.X - w + 24
					elseif placement:match("Right$") then target.X - 24
					else target.X - w / 2
				side = if up then "Top" else "Bottom"
				travel = Vector2.new(0, if up then 8 else -8)
			end
		end
		local goalPos = Vector2.new(
			math.clamp(x, 8, math.max(8, viewSize.X - w - 8)),
			math.clamp(y, 8, math.max(8, viewSize.Y - h - 8))
		)
		tail.Visible = side ~= "" and o.TailVisible ~= false
		local relative = target - goalPos
		if side == "Left" or side == "Right" then
			tail.Position = UDim2.fromOffset(if side == "Left" then w else 0, math.clamp(relative.Y, 18, h - 18))
		else
			tail.Position = UDim2.fromOffset(math.clamp(relative.X, 18, w - 18), if side == "Top" then h else 0)
		end
		card.Size = Layout.pixels(Vector2.new(w, h), s.ctx.view.AbsoluteSize, f)
		local goal = Layout.pixels(goalPos, s.ctx.view.AbsoluteSize, f)
		if entering then
			entering = false
			card.Position = Layout.pixels(goalPos + travel, s.ctx.view.AbsoluteSize, f)
			animate({ Position = goal }, Theme.Motion.Slide)
		else
			cancelAnimate()
			card.Position = goal
		end
	end
	Flux.effect(s.owner, place)
	s.owner:Give(s.ctx.view:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	if o.Anchor then
		s.owner:Give(o.Anchor:GetPropertyChangedSignal("AbsolutePosition"):Connect(place))
		s.owner:Give(o.Anchor:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
		-- A tip about something on a page closes when that page does.
		local anchor = o.Anchor
		local node: Instance? = anchor
		while node and node ~= s.ctx.view do
			if node:IsA("GuiObject") then
				s.owner:Give(node:GetPropertyChangedSignal("Visible"):Connect(function()
					if not UI.visibleIn(anchor, s.ctx.view) then
						s.owner:Destroy()
					end
				end))
			end
			node = node.Parent
		end
	end
	s.owner:Give(input.InputBegan:Connect(function(key)
		if key.KeyCode == Enum.KeyCode.Escape then
			s.owner:Destroy()
		end
	end))
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
