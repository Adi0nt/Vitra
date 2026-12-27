--!strict
local UI = require(script.Parent.UI)
local Reactive = require(script.Parent.Reactive)
local Volvere = require(script.Parent.Volvere)
export type Bind = (number) -> ()
-- Map each logical index to a stable circular slot. A one-row scroll only binds one slot.
local function new(s: UI.Scope, host: GuiObject, height: number, pitch: number, make: (UI.Scope, Frame) -> Bind)
	local view = Reactive.create(s.owner, "ScrollingFrame", host, function(v: ScrollingFrame)
		v.Name = "Viewport"
		v.BackgroundTransparency = 1
		v.BorderSizePixel = 0
		v.Size = UDim2.new(1, 0, 0, height)
		v.AutomaticCanvasSize = Enum.AutomaticSize.None
		v.ScrollingDirection = Enum.ScrollingDirection.XY
	end)
	UI.adaptiveScroll(s, view, 3, true)
	local pool: { { frame: Frame, scope: UI.Scope, index: number, revision: number, bind: Bind } } = {}
	local width = 0
	-- Rows of one height are plain arithmetic. Measured rows get their own list, with a tree of sizes.
	local uniform = Volvere.list({ itemSize = pitch })
	local measured = Volvere.list({ itemSize = pitch })
	local list = uniform
	local revision = 0
	local drawKey = {}
	-- Coalesce repeated refreshes and resume expensive custom renderers on the next frame.
	local function draw(force: boolean, budget: boolean?)
		s.owner:RemoveKey(drawKey)
		if force then
			revision += 1
		end
		local deadline = if budget then os.clock() + 0.003 else math.huge
		if s.owner:IsDestroyed() then
			return
		end
		local scale = s.ctx.scale()
		local y = view.CanvasPosition.Y / scale
		local count = list:GetCount()
		-- Scrolling must not change how many slots rows of one height share, or they would all rebind.
		local rows = if list == uniform
			then math.ceil(height / pitch)
			else list:IndexAtOffset(y + height) - list:IndexAtOffset(y)
		local capacity = math.min(count, rows + 5)
		while #pool > capacity do
			local slot = table.remove(pool)
			if slot then
				slot.scope.owner:Destroy()
			end
		end
		if capacity == 0 then
			return
		end
		local first = math.clamp(list:IndexAtOffset(y) - 2, 1, count - capacity + 1)
		for _, row in list:AssignSlots(first, first + capacity - 1, capacity) do
			local i, k = row.index, row.slot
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
					s.owner:Set(
						drawKey,
						task.delay(0, function()
							s.owner:DetachKey(drawKey)
							draw(false, true)
						end)
					)
					return
				end
				slot.revision = revision
				slot.index = i
				slot.frame.Size = if width > 0 then UDim2.fromOffset(width, row.size) else UDim2.new(1, 0, 0, row.size)
				slot.frame.Position = UDim2.fromOffset(0, row.offset)
				slot.bind(i)
			end
		end
	end
	-- Without a width, rows span the view and never scroll sideways.
	local function refresh(n: number, w: number?, extentOnly: boolean?, budget: boolean?, heights: { number }?)
		if heights then
			list = measured
			list:SetItemSizes(heights)
		else
			list = uniform
			list:SetCount(n)
		end
		width = w or 0
		view.CanvasSize = UDim2.fromOffset(width, list:GetTotalSize())
		draw(not extentOnly, budget)
	end
	local function scroll(i: number)
		if i < 1 or i > list:GetCount() then
			return
		end
		local p = view.CanvasPosition
		local scale = s.ctx.scale()
		-- A row taller than the view shows its start.
		local align: Volvere.Align = if list:GetItemSize(i) > height then "start" else "nearest"
		view.CanvasPosition = Vector2.new(p.X, list:ScrollOffsetFor(i, height, p.Y / scale, align) * scale)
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
	s.owner:Connect(view:GetPropertyChangedSignal("CanvasPosition"), function()
		draw(false)
	end)
	return { view = view, refresh = refresh, scroll = scroll, resize = resize }
end
return table.freeze({ new = new })
