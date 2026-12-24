--!strict
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Maid = require(script.Parent.Parent.Core.Maid)
local Flux = require(script.Parent.Parent.Core.Flux)
local create = Flux.create
export type Options = {
	Title: string,
	Content: string,
	SubContent: string?,
	Tinted: boolean?,
	Duration: number?,
	Type: ("Info" | "Success" | "Warning" | "Error")?,
}
export type Position = "BottomRight" | "BottomLeft" | "Bottom" | "TopRight" | "TopLeft" | "Top"
export type Stack = {
	frame: Frame,
	place: (Position) -> (),
	-- Where new cards slide in from, and whether newer ones go below (1) or above (-1).
	from: UDim2,
	order: number,
}
local corners: { [string]: Vector2 } = {
	TopLeft = Vector2.new(0, 0),
	Top = Vector2.new(0.5, 0),
	TopRight = Vector2.new(1, 0),
	BottomLeft = Vector2.new(0, 1),
	Bottom = Vector2.new(0.5, 1),
	BottomRight = Vector2.new(1, 1),
}
local function stack(owner: Maid.Maid, view: Frame, position: Position?): Stack
	local holder = create(owner, "Frame", view, function(f: Frame)
		f.Name = "Notifications"
		f.BackgroundTransparency = 1
		f.ClipsDescendants = not UI.hasNativeShadow
		f.Size = UDim2.new(1, -20, 1, -20)
		f.ZIndex = 80
	end)
	create(owner, "UIPadding", holder, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 2)
		p.PaddingRight = UDim.new(0, 2)
		p.PaddingTop = UDim.new(0, 2)
		p.PaddingBottom = UDim.new(0, 2)
	end)
	create(owner, "UISizeConstraint", holder, function(c: UISizeConstraint)
		c.MaxSize = Vector2.new(368, 10000)
	end)
	local list = create(owner, "UIListLayout", holder, function(l: UIListLayout)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Padding = UDim.new(0, 8)
	end)
	local result: Stack = { frame = holder, from = UDim2.new(), order = 1 } :: any
	-- The newest card is always nearest the edge the stack sits on.
	function result.place(value: Position)
		local corner = assert(corners[value], "Invalid notification position")
		local order = if corner.Y == 0 then -1 else 1
		holder.AnchorPoint = corner
		holder.Position = UDim2.new(corner.X, 10 - 20 * corner.X, corner.Y, 10 - 20 * corner.Y)
		list.VerticalAlignment = if corner.Y == 0 then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom
		result.from = if corner.X == 0.5
			then UDim2.fromOffset(0, 24 * order)
			else UDim2.fromOffset(96 * corner.X - 48, 0)
		if order ~= result.order then
			result.order = order
			for _, slot in holder:GetChildren() do
				if slot:IsA("GuiObject") then
					slot.LayoutOrder = -slot.LayoutOrder
				end
			end
		end
	end
	result.place(position or "BottomRight")
	return result
end
local function status(s: UI.Scope, card: GuiObject, stroke: UIStroke, kind: string, floating: boolean?)
	local function statusColor(p: typeof(Theme.Dark)): Color3
		return if kind == "Success"
			then p.StatusSuccess
			elseif kind == "Warning" then p.StatusWarning
			elseif kind == "Error" then p.StatusError
			else p.StatusInfo
	end
	-- WinUI draws every severity as a mark on a 16px disc.
	local badge = UI.frame(s, card, "Status", UDim2.fromOffset(16, 16))
	badge.Position = UDim2.fromOffset(16, 16)
	badge.ZIndex = 2
	badge.BackgroundTransparency = 0
	UI.round(s, badge, "Pill")
	local mark = if kind == "Success"
		then "checkBold"
		elseif kind == "Warning" then "warningMark"
		elseif kind == "Error" then "closeBold"
		else "infoMark"
	local size = if kind == "Success" then 10 elseif kind == "Error" then 8 else 12
	UI.glyph(s, badge, mark, (16 - size) / 2, (16 - size) / 2, function(p)
		return Theme.accentInk(statusColor(p))
	end, size)
	UI.paint(s, function(p)
		if floating then
			UI.paintFlyout(p, card, stroke)
		else
			card.BackgroundColor3 = if kind == "Success"
				then p.StatusSuccessFill
				elseif kind == "Warning" then p.StatusWarningFill
				elseif kind == "Error" then p.StatusErrorFill
				else p.StatusInfoFill
			stroke.Color = p.CardStroke
		end
		badge.BackgroundColor3 = statusColor(p)
	end)
end
local function new(parent: UI.Scope, o: Options)
	local s = UI.child(parent)
	local slot = UI.frame(s, s.ctx.stack.frame, "ToastSlot", UDim2.new(1, 0, 0, 0))
	s.ctx.sequence += 1
	slot.LayoutOrder = s.ctx.sequence * s.ctx.stack.order
	slot.AutomaticSize = Enum.AutomaticSize.Y
	local card = UI.frame(s, slot, "Toast", UDim2.new(1, 0, 0, 0))
	card.LayoutOrder = s.ctx.sequence
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.ZIndex = 2
	-- Native UIShadow follows AutomaticSize.Y and slide-in motion without sibling layout feedback.
	UI.round(s, card, Theme.Radius.Surface)
	card.BackgroundTransparency = 0
	local stroke = UI.hairline(s.owner, card, s.ctx.scale)
	if UI.hasNativeShadow then
		UI.shadow(s, slot, card, Theme.Radius.Surface, 1, 14, 4, 0.54, 0.78)
	else
		local shadow = UI.frame(s, slot, "ElevationOuter", UDim2.fromOffset(0, 0))
		shadow.ZIndex = 1
		UI.round(s, shadow, Theme.Radius.Surface + 1)
		local function syncShadow()
			local f = s.ctx.scale()
			local cp = card.Position or UDim2.new()
			shadow.Position = UDim2.new(cp.X.Scale, cp.X.Offset - 1, cp.Y.Scale, cp.Y.Offset + 2)
			shadow.Size = UDim2.fromOffset(
				math.max(0, math.round(card.AbsoluteSize.X / f)) + 2,
				math.max(0, math.round(card.AbsoluteSize.Y / f))
			)
		end
		syncShadow()
		s.owner:Give(card:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncShadow))
		s.owner:Give(card:GetPropertyChangedSignal("Position"):Connect(syncShadow))
		UI.paint(s, function(p)
			shadow.BackgroundColor3 = p.Shadow
			shadow.BackgroundTransparency = p.ShadowTransparency
		end)
	end
	local kind = o.Type or "Info"
	status(s, card, stroke, kind, not o.Tinted)
	local text = UI.frame(s, card, "Text", UDim2.new(1, -90, 0, 0))
	text.Position = UDim2.fromOffset(46, 14)
	text.AutomaticSize = Enum.AutomaticSize.Y
	text.ZIndex = 2
	UI.list(s, text, 3)
	local title = UI.label(s, text, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.TextSize = Theme.Typography.BodySize
	UI.wrap(title)
	local body = UI.label(s, text, o.Content, false)
	body.TextSize = Theme.Typography.BodySize
	body.LayoutOrder = 1
	UI.wrap(body)
	if o.SubContent then
		local sub = UI.label(s, text, o.SubContent, true)
		sub.TextSize = Theme.Typography.CaptionSize
		sub.LayoutOrder = 2
		UI.wrap(sub)
	end
	local gap = UI.frame(s, text, "Gap", UDim2.fromOffset(1, 11))
	gap.LayoutOrder = 3
	-- Borderless ghost close button with crisp vector X.
	local close = UI.ghostButton(s, card, "CloseToast", UDim2.fromOffset(32, 32))
	close.Position = UDim2.new(1, -40, 0, 8)
	close.ZIndex = 2
	UI.glyph(s, close, "close", 8, 8, function(p)
		return p.TextSecondary
	end, 16)
	UI.tooltip(s, close, "Dismiss notification")
	-- Subtle slide-in from the nearest edge, inside the layout-owned slot wrapper.
	local enter = UI.tween(s, card)
	card.Position = s.ctx.stack.from
	enter({ Position = UDim2.fromOffset(0, 0) }, Theme.Motion.Slide)
	s.owner:Give(close.Activated:Connect(function()
		s.owner:Destroy()
	end))
	local duration = o.Duration or 4
	if duration > 0 then
		local pending = true
		local timer = task.delay(duration, function()
			pending = false
			s.owner:Destroy()
		end)
		s.owner:Give(function()
			if pending then
				task.cancel(timer)
			end
		end)
	end
	return {
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, stack = stack, status = status })
