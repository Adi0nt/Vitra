--!strict
-- Drag to reorder, shared by grid headers, list rows and tiles.
local UI = require(script.Parent.UI)
local Theme = require(script.Parent.Theme)
local input = game:GetService("UserInputService")
local T = Enum.UserInputType

-- A mouse drag starts after a little travel. A finger has to rest first, so a swipe still scrolls.
local MOUSE_SLOP, TOUCH_SLOP = 5, 10
local HOLD = 0.4
local EDGE, STEP = 32, 10

export type Drag = {
	-- Takes a screen position and updates the drop indicator.
	Move: (Vector2) -> (),
	-- False when the drag was cancelled.
	Finish: (boolean) -> (),
	-- Scrolled while the pointer rests near one of its edges.
	Scroll: ScrollingFrame?,
	Horizontal: boolean?,
	-- Logical width of a pinned region covering the leading edge.
	Inset: number?,
}
export type Handle = {
	press: (InputObject, GuiObject, (Vector2) -> Drag?) -> (),
	-- True for the click that ends a drag.
	suppressed: (InputObject?) -> boolean,
	cancel: () -> (),
}
export type Preview = {
	follow: (Vector2) -> (),
	mark: (Vector2, Vector2) -> (),
	destroy: () -> (),
}

local function new(s: UI.Scope): Handle
	local pointer: InputObject? = nil
	local origin, last = Vector2.zero, Vector2.zero
	local make: ((Vector2) -> Drag?)? = nil
	local source: GuiObject? = nil
	local drag: Drag? = nil
	local hold: thread? = nil
	local ticker: thread? = nil
	local locked: { { frame: ScrollingFrame, value: boolean } } = {}
	local swallow = false

	local function release(apply: boolean)
		if hold then
			task.cancel(hold)
			hold = nil
		end
		if ticker then
			task.cancel(ticker)
			ticker = nil
		end
		pointer, make, source = nil, nil, nil
		for _, entry in locked do
			entry.frame.ScrollingEnabled = entry.value
		end
		table.clear(locked)
		local active = drag
		drag = nil
		if active then
			active.Finish(apply)
		end
	end

	local function autoScroll(active: Drag)
		local frame = active.Scroll
		if not frame then
			return
		end
		local factor = s.ctx.scale()
		local across = active.Horizontal == true
		local origin_, size = frame.AbsolutePosition, frame.AbsoluteSize
		local from = (if across then origin_.X else origin_.Y) + (active.Inset or 0) * factor
		local to = if across then origin_.X + size.X else origin_.Y + size.Y
		local at = if across then last.X else last.Y
		local step = if at < from + EDGE * factor then -STEP elseif at > to - EDGE * factor then STEP else 0
		if step == 0 then
			return
		end
		local position = frame.CanvasPosition
		local value = math.max(0, (if across then position.X else position.Y) + step * factor)
		local canvas = frame.AbsoluteCanvasSize
		local extent = if across then canvas.X else canvas.Y
		if extent > 0 then
			value = math.min(value, math.max(0, extent - (if across then size.X else size.Y)))
		end
		frame.CanvasPosition = if across then Vector2.new(value, position.Y) else Vector2.new(position.X, value)
		active.Move(last)
	end

	local function tick()
		ticker = task.delay(0.03, function()
			ticker = nil
			local active = drag
			if active then
				autoScroll(active)
				tick()
			end
		end)
	end

	local function start()
		local begin = make
		if not begin or s.owner:IsDestroyed() then
			return
		end
		make = nil
		if hold then
			task.cancel(hold)
			hold = nil
		end
		local result = begin(origin)
		if not result then
			release(false)
			return
		end
		drag = result
		swallow = true
		-- The same pointer would otherwise scroll every list around the dragged item.
		local node: Instance? = source
		while node and node ~= s.ctx.view do
			if node:IsA("ScrollingFrame") then
				table.insert(locked, { frame = node, value = node.ScrollingEnabled })
				node.ScrollingEnabled = false
			end
			node = node.Parent
		end
		result.Move(last)
		if result.Scroll then
			tick()
		end
	end

	local function owns(e: InputObject): boolean
		local active = pointer
		return active ~= nil
			and (e == active or (active.UserInputType == T.MouseButton1 and e.UserInputType == T.MouseMovement))
	end

	s.owner:Give(input.InputChanged:Connect(function(e)
		if not owns(e) then
			return
		end
		last = Vector2.new(e.Position.X, e.Position.Y)
		if drag then
			drag.Move(last)
			return
		end
		local touch = (pointer :: InputObject).UserInputType == T.Touch
		if (last - origin).Magnitude > (if touch then TOUCH_SLOP else MOUSE_SLOP) * s.ctx.scale() then
			-- A finger that moves before it rests is scrolling.
			if touch then
				release(false)
			else
				start()
			end
		end
	end))
	s.owner:Give(input.InputEnded:Connect(function(e)
		local active = pointer
		if
			active and (e == active or (active.UserInputType == T.MouseButton1 and e.UserInputType == T.MouseButton1))
		then
			release(e.UserInputState ~= Enum.UserInputState.Cancel)
		end
	end))
	s.owner:Give(input.InputBegan:Connect(function(e)
		if drag then
			if e.KeyCode == Enum.KeyCode.Escape then
				release(false)
			end
		elseif e.UserInputType == T.MouseButton1 or e.UserInputType == T.Touch then
			-- A new press anywhere, including on something that cannot be dragged.
			swallow = false
		end
	end))
	s.owner:Give(input.WindowFocusReleased:Connect(function()
		release(false)
	end))
	s.owner:Give(function()
		release(false)
	end)

	return {
		press = function(event: InputObject, target: GuiObject, begin: (Vector2) -> Drag?)
			local kind = event.UserInputType
			if drag or (kind ~= T.MouseButton1 and kind ~= T.Touch) then
				return
			end
			release(false)
			swallow = false
			pointer, make, source = event, begin, target
			origin = Vector2.new(event.Position.X, event.Position.Y)
			last = origin
			if kind == T.Touch then
				hold = task.delay(HOLD, function()
					hold = nil
					start()
				end)
			end
		end,
		suppressed = function(event: InputObject?)
			local kind = if event then event.UserInputType else nil
			return swallow and (kind == T.MouseButton1 or kind == T.Touch)
		end,
		cancel = function()
			release(false)
		end,
	}
end

-- A floating copy of what is being dragged, and an accent line where it will land.
-- Both take screen positions.
local function preview(s: UI.Scope, text: string, size: Vector2): Preview
	local view = s.ctx.view
	local sub = UI.child(s, view)
	local ghost = UI.frame(sub, view, "DragGhost", UDim2.fromOffset(size.X, size.Y))
	ghost.ZIndex = 96
	local stroke = UI.surface(sub, ghost, Theme.Radius.Control)
	local label = UI.label(sub, ghost, text, false, "DragLabel")
	label.Position = UDim2.fromOffset(12, 0)
	label.Size = UDim2.new(1, -24, 1, 0)
	label.ZIndex = 97
	local line = UI.frame(sub, view, "DropLine", UDim2.new())
	line.ZIndex = 97
	line.BackgroundTransparency = 0
	line.Visible = false
	UI.round(sub, line, "Pill")
	UI.paint(sub, function(p)
		UI.paintFlyout(p, ghost, stroke)
		line.BackgroundColor3 = p.AccentFillDefault
	end)
	local function place(frame: Frame, position: Vector2)
		local factor = s.ctx.scale()
		local corner = view.AbsolutePosition
		frame.Position = UDim2.fromOffset((position.X - corner.X) / factor, (position.Y - corner.Y) / factor)
	end
	return {
		follow = function(position: Vector2)
			place(ghost, position)
		end,
		mark = function(position: Vector2, extent: Vector2)
			line.Size = UDim2.fromOffset(extent.X, extent.Y)
			place(line, position)
			line.Visible = true
		end,
		destroy = function()
			sub.owner:Destroy()
		end,
	}
end

-- The scrolling frame a control sits in, so a drag near its edge can scroll it.
local function scroller(s: UI.Scope, from: GuiObject): ScrollingFrame?
	local node: Instance? = from
	while node and node ~= s.ctx.view do
		if node:IsA("ScrollingFrame") then
			return node
		end
		node = node.Parent
	end
	return nil
end

return table.freeze({ new = new, preview = preview, scroller = scroller })
