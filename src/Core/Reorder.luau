--!strict
-- Drag to reorder, shared by grid headers, list rows and tiles.
local UI = require(script.Parent.UI)
local Theme = require(script.Parent.Theme)
local Premere = require(script.Parent.Premere)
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
	local last = Vector2.zero
	local make: ((Vector2) -> Drag?)? = nil
	local source: GuiObject? = nil
	local drag: Drag? = nil
	local tickKey, pressKey = {}, {}
	local locked: { { frame: ScrollingFrame, value: boolean } } = {}
	local swallow = false

	local function release(apply: boolean)
		s.owner:RemoveKey(tickKey)
		make, source = nil, nil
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
		s.owner:Set(
			tickKey,
			task.delay(0.03, function()
				s.owner:DetachKey(tickKey)
				local active = drag
				if active then
					autoScroll(active)
					tick()
				end
			end)
		)
	end

	local recognizer: Premere.DragRecognizer<any>
	local function start(state: Premere.DragState<any>)
		local begin = make
		make = nil
		last = state.position
		local result = if begin and not s.owner:IsDestroyed() then begin(state.startPosition) else nil
		if not result then
			recognizer:Cancel()
			return
		end
		if s.owner:IsDestroyed() then
			result.Finish(false)
			return
		end
		drag = result
		swallow = true
		-- The next press anywhere, including on something that cannot be dragged, clicks again.
		s.owner:Set(
			pressKey,
			input.InputBegan:Connect(function(e)
				if e.UserInputType == T.MouseButton1 or e.UserInputType == T.Touch then
					swallow = false
					s.owner:RemoveKey(pressKey)
				end
			end)
		)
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

	-- Escape and a window that loses focus cancel the drag.
	recognizer = Premere.newDrag({
		mouseSlop = MOUSE_SLOP,
		touchSlop = TOUCH_SLOP,
		touchHold = HOLD,
		scale = s.ctx.scale,
		onStart = start,
		onMove = function(state)
			last = state.position
			if drag then
				drag.Move(last)
			end
		end,
		onEnd = function(state)
			-- The system can take a touch away, which is not a drop.
			release(state.input.UserInputState ~= Enum.UserInputState.Cancel)
		end,
		onCancel = function()
			release(false)
		end,
	})
	s.owner:Add(function()
		recognizer:Cancel()
		recognizer:Destroy()
	end)

	return {
		press = function(event: InputObject, target: GuiObject, begin: (Vector2) -> Drag?)
			if drag or s.owner:IsDestroyed() then
				return
			end
			swallow = false
			recognizer:Cancel()
			make, source = begin, target
			recognizer:Press(event)
		end,
		suppressed = function(event: InputObject?)
			local kind = if event then event.UserInputType else nil
			return swallow and (kind == T.MouseButton1 or kind == T.Touch)
		end,
		cancel = function()
			recognizer:Cancel()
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
