--!strict
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")
local T = Enum.UserInputType
local K = Enum.KeyCode

-- A single pointer owns the gesture. Never let a second finger or focus loss commit it.
local function track(
	s: UI.Scope,
	host: GuiObject,
	begin: () -> boolean,
	move: (number, number) -> (),
	finish: (boolean) -> ()
)
	local pointer: InputObject? = nil
	local x, y = 0, 0
	s.owner:Connect(host.InputBegan, function(e: InputObject)
		if not pointer and (e.UserInputType == T.Touch or e.UserInputType == T.MouseButton1) and begin() then
			pointer = e
			x = e.Position.X
			y = e.Position.Y
		end
	end)
	s.owner:Connect(input.InputChanged, function(e: InputObject)
		local active = pointer
		if
			active and (active == e or (active.UserInputType == T.MouseButton1 and e.UserInputType == T.MouseMovement))
		then
			move((e.Position.X - x) / s.ctx.scale(), (e.Position.Y - y) / s.ctx.scale())
		end
	end)
	s.owner:Connect(input.InputEnded, function(e: InputObject)
		local active = pointer
		if
			active and (e == active or (active.UserInputType == T.MouseButton1 and e.UserInputType == T.MouseButton1))
		then
			pointer = nil
			finish(e.UserInputState == Enum.UserInputState.Cancel)
		end
	end)
	s.owner:Connect(input.WindowFocusReleased, function()
		if pointer then
			pointer = nil
			finish(true)
		end
	end)
end

export type RepeatOptions = { Title: string, Callback: () -> (), Delay: number?, Interval: number?, Accent: boolean? }
local function repeatButton(parent: UI.Scope, o: RepeatOptions): UI.Handle
	local s = UI.row(parent, o.Title, 0)
	s.host.Size = UDim2.new(1, 0, 0, UI.controlHeight() + 20)
	local button = UI.button(s, s.host, o.Title, o.Accent == true)
	button.Position = UDim2.fromOffset(12, 10)
	button.Size = UDim2.new(1, -24, 0, UI.controlHeight())
	local repeatKey = {}
	local held: InputObject? = nil
	local function stop()
		held = nil
		s.owner:RemoveKey(repeatKey)
	end
	local function pulse()
		s.owner:DetachKey(repeatKey)
		if not held or s.owner:IsDestroyed() then
			return
		end
		if s.ctx.popup or not s.ctx.canUseShortcuts() or not UI.visibleIn(button, s.ctx.view) then
			stop()
			return
		end
		s.owner:Set(repeatKey, task.delay(math.max(0.03, o.Interval or 0.08), pulse))
		o.Callback()
	end
	local function start(e: InputObject)
		if held then
			return
		end
		held = e
		s.owner:Set(repeatKey, task.delay(math.max(0, o.Delay or 0.4), pulse))
		o.Callback()
	end
	s.owner:Connect(button.InputBegan, function(e: InputObject)
		if e.UserInputType == T.MouseButton1 or e.UserInputType == T.Touch then
			start(e)
		end
	end)
	s.owner:Connect(input.InputBegan, function(e: InputObject)
		if
			gui.SelectedObject == button
			and not input:GetFocusedTextBox()
			and not s.ctx.popup
			and (e.KeyCode == K.ButtonA or e.KeyCode == K.Space or e.KeyCode == K.Return)
		then
			start(e)
		end
	end)
	s.owner:Connect(input.InputEnded, function(e: InputObject)
		local h = held
		if
			h
			and (
				e == h
				or (e.UserInputType == T.MouseButton1 and h.UserInputType == T.MouseButton1)
				or (
					(h.KeyCode == K.ButtonA or h.KeyCode == K.Space or h.KeyCode == K.Return)
					and h.KeyCode == e.KeyCode
				)
			)
		then
			stop()
		end
	end)
	s.owner:Connect(button.MouseLeave, stop)
	UI.onDisabled(s, stop)
	s.owner:Connect(input.WindowFocusReleased, stop)
	s.owner:Add(stop)
	return {
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end

export type SwipeAction = { Title: string, Callback: () -> () }
export type SwipeOptions = { Title: string, Left: SwipeAction?, Right: SwipeAction?, Height: number? }
export type SwipeHandle = { Open: (unknown, "Left" | "Right") -> (), Close: (unknown) -> (), Destroy: (unknown) -> () }
local function swipe(parent: UI.Scope, o: SwipeOptions): SwipeHandle
	local s = UI.row(parent, o.Title, 0)
	local host = s.host
	host.ClipsDescendants = true
	host.Size = UDim2.new(1, 0, 0, o.Height or 56)
	local panel = UI.frame(s, host, "SwipePanel", UDim2.fromScale(1, 1))
	panel.ZIndex = 2
	UI.surface(s, panel, Theme.Radius.Control)
	Reactive.effect(s.owner, function()
		panel.BackgroundColor3 = UI.palette(s).FlyoutFillDefault
	end)
	local face = UI.ghostButton(s, panel, "SwipeFace", UDim2.fromScale(1, 1))
	local label = UI.label(s, face, o.Title, false)
	label.Size = UDim2.new(1, -32, 1, 0)
	label.Position = UDim2.fromOffset(16, 0)
	local width = 104
	local left, right: TextButton? = nil, nil
	local base, offset = 0, 0
	local slide, stopSlide = UI.tween(s, panel)
	local function show(x: number, animate: boolean)
		offset = math.clamp(x, if right then -width else 0, if left then width else 0)
		if left then
			left.Visible = offset > 0
			left.Selectable = left.Visible
		end
		if right then
			right.Visible = offset < 0
			right.Selectable = right.Visible
		end
		if animate then
			slide({ Position = UDim2.fromOffset(offset, 0) }, Theme.Motion.Control)
		else
			panel.Position = UDim2.fromOffset(offset, 0)
		end
	end
	local function action(v: SwipeAction, isLeft: boolean): TextButton
		local b = UI.button(s, host, v.Title, true)
		b.Size = UDim2.new(0, width - 8, 1, -8)
		b.Position = if isLeft then UDim2.fromOffset(4, 4) else UDim2.new(1, -width + 4, 0, 4)
		s.owner:Connect(b.Activated, function()
			show(0, true)
			v.Callback()
		end)
		return b
	end
	if o.Left then
		left = action(o.Left, true)
	end
	if o.Right then
		right = action(o.Right, false)
	end
	show(0, false)
	track(s, face, function()
		stopSlide()
		base = panel.Position.X.Offset
		return true
	end, function(x, y)
		if math.abs(x) > math.abs(y) then
			show(base + x, false)
		end
	end, function(cancel)
		show(if cancel then base elseif math.abs(offset) < width * 0.4 then 0 else math.sign(offset) * width, true)
	end)
	s.owner:Connect(input.InputBegan, function(e: InputObject)
		if gui.SelectedObject ~= face or s.ctx.popup then
			return
		end
		if e.KeyCode == K.Left or e.KeyCode == K.DPadLeft then
			show(width, true)
		elseif e.KeyCode == K.Right or e.KeyCode == K.DPadRight then
			show(-width, true)
		elseif e.KeyCode == K.Escape then
			show(0, true)
		end
	end)
	return {
		Open = function(_, side)
			show(if side == "Left" then width else -width, true)
		end,
		Close = function(_)
			show(0, true)
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end

export type ZoomOptions = { Height: number?, ZoomedOut: boolean?, Changed: ((boolean) -> ())? }
export type ZoomHandle = {
	Detail: Frame,
	Overview: Frame,
	SetZoomedOut: (unknown, boolean) -> (),
	IsZoomedOut: (unknown) -> boolean,
	Destroy: (unknown) -> (),
}
local function zoom(parent: UI.Scope, o: ZoomOptions): ZoomHandle
	local s = UI.row(parent, "SemanticZoom", 0)
	s.host.Size = UDim2.new(1, 0, 0, o.Height or 240)
	local detail = UI.frame(s, s.host, "Detail", UDim2.new(1, 0, 1, -40))
	local overview = UI.frame(s, s.host, "Overview", detail.Size)
	local toggle = UI.ghostButton(s, s.host, "ZoomToggle", UDim2.new(1, -16, 0, 32))
	toggle.Position = UDim2.fromOffset(8, 4)
	local label = UI.label(s, toggle, "", false)
	label.Size = UDim2.new(1, -24, 1, 0)
	label.Position = UDim2.fromOffset(12, 0)
	local out = o.ZoomedOut == true
	local function set(v: boolean)
		if s.owner:IsDestroyed() then
			return
		end
		local changed = v ~= out
		out = v
		detail.Visible = not out
		overview.Visible = out
		label.Text = if out then "Show details" else "Show overview"
		local target = if out then overview else detail
		target.Position = UDim2.fromOffset(0, 40)
		if changed then
			local move = if out then -8 else 8
			if not s.ctx.motion or s.ctx.motion() == "Full" then
				target.Position = UDim2.fromOffset(0, 40 + move)
			end
			if o.Changed then
				o.Changed(out)
			end
		end
	end
	set(out)
	local a, b = UI.tween(s, detail), UI.tween(s, overview)
	local function change(v: boolean)
		if out == v then
			return
		end
		set(v)
		local animate = if out then b else a
		animate({ Position = UDim2.fromOffset(0, 40) }, Theme.Motion.Control)
	end
	s.owner:Connect(toggle.Activated, function()
		change(not out)
	end)
	s.owner:Connect(s.host.InputChanged, function(e)
		if e.UserInputType == T.MouseWheel and (input:IsKeyDown(K.LeftControl) or input:IsKeyDown(K.RightControl)) then
			change(e.Position.Z < 0)
		end
	end)
	s.owner:Connect(s.host.TouchPinch, function(_, scale)
		if scale < 0.8 then
			change(true)
		elseif scale > 1.2 then
			change(false)
		end
	end)
	return {
		Detail = detail,
		Overview = overview,
		SetZoomedOut = function(_, v)
			change(v)
		end,
		IsZoomedOut = function(_)
			return out
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ repeatButton = repeatButton, swipe = swipe, zoom = zoom, track = track })
