--!strict
local UI = require(script.Parent.UI)
local Flux = require(script.Parent.Flux)
export type Bind = (number) -> ()
-- Map each logical index to a stable circular slot. A one-row scroll only binds one slot.
local function new(s: UI.Scope, host: GuiObject, height: number, pitch: number, make: (UI.Scope, Frame) -> Bind)
	local view = Flux.create(s.owner, "ScrollingFrame", host, function(v: ScrollingFrame)
		v.Name = "Viewport"
		v.BackgroundTransparency = 1
		v.BorderSizePixel = 0
		v.Size = UDim2.new(1, 0, 0, height)
		v.AutomaticCanvasSize = Enum.AutomaticSize.None
		v.ScrollingDirection = Enum.ScrollingDirection.XY
	end)
	UI.adaptiveScroll(s, view, 3, true)
	local pool: { { frame: Frame, scope: UI.Scope, index: number, revision: number, bind: Bind } } = {}
	local count, width = 0, 0
	-- Measured rows use cumulative offsets. Fixed-height sources keep O(1) lookup.
	local offsets: { number }? = nil
	local function edge(i: number): number
		local positions = offsets
		return if positions then positions[i] else i * pitch
	end
	local function indexAt(y: number): number
		if not offsets then
			return math.floor(y / pitch) + 1
		end
		local lo, hi = 1, count
		while lo < hi do
			local mid = math.floor((lo + hi) / 2)
			if edge(mid) <= y then
				lo = mid + 1
			else
				hi = mid
			end
		end
		return lo
	end
	local revision = 0
	local pending: thread? = nil
	local function cancel()
		if pending then
			task.cancel(pending)
			pending = nil
		end
	end
	s.owner:Give(cancel)
	-- Coalesce repeated refreshes and resume expensive custom renderers on the next frame.
	local function draw(force: boolean, budget: boolean?)
		cancel()
		if force then
			revision += 1
		end
		local deadline = if budget then os.clock() + 0.003 else math.huge
		if s.owner:IsDestroyed() then
			return
		end
		local scale = s.ctx.scale()
		local y = view.CanvasPosition.Y / scale
		local capacity =
			math.min(count, if offsets then indexAt(y + height) - indexAt(y) + 5 else math.ceil(height / pitch) + 5)
		while #pool > capacity do
			local slot = table.remove(pool)
			if slot then
				slot.scope.owner:Destroy()
			end
		end
		if capacity == 0 then
			return
		end
		local first = math.clamp(indexAt(y) - 2, 1, count - capacity + 1)
		for i = first, first + capacity - 1 do
			local k = (i - 1) % capacity + 1
			local slot = pool[k]
			if not slot then
				local sub = UI.child(s)
				local frame = UI.frame(sub, view, "Slot", UDim2.new())
				sub.host = frame
				slot = { frame = frame, scope = sub, index = 0, revision = -1, bind = make(sub, frame) }
				pool[k] = slot
			end
			if slot.index ~= i or slot.revision ~= revision then
				if i > first and os.clock() >= deadline then
					pending = task.delay(0, function()
						pending = nil
						draw(false, true)
					end)
					return
				end
				slot.revision = revision
				slot.index = i
				local h = edge(i) - edge(i - 1)
				slot.frame.Size = if width > 0 then UDim2.fromOffset(width, h) else UDim2.new(1, 0, 0, h)
				slot.frame.Position = UDim2.fromOffset(0, edge(i - 1))
				slot.bind(i)
			end
		end
	end
	-- Without a width, rows span the view and never scroll sideways.
	local function refresh(n: number, w: number?, extentOnly: boolean?, budget: boolean?, measured: { number }?)
		offsets = measured
		count = n
		width = w or 0
		view.CanvasSize = UDim2.fromOffset(width, edge(count))
		draw(not extentOnly, budget)
	end
	local function scroll(i: number)
		if i < 1 or i > count then
			return
		end
		local p = view.CanvasPosition
		local scale = s.ctx.scale()
		view.CanvasPosition = Vector2.new(
			p.X,
			math.max(0, math.clamp(p.Y, math.min(edge(i - 1), edge(i) - height) * scale, edge(i - 1) * scale))
		)
		draw(false)
	end
	local function resize(h: number)
		if h == height or s.owner:IsDestroyed() then
			return
		end
		height = h
		view.Size = UDim2.new(1, 0, 0, h)
		draw(false)
	end
	s.owner:Give(view:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		draw(false)
	end))
	return { view = view, refresh = refresh, scroll = scroll, resize = resize }
end
return table.freeze({ new = new })
