--!strict
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Gestures = require(script.Parent.Gestures)
export type Annotation = { Offset: number, Label: string }
export type Options = {
	Height: number?,
	Direction: Enum.ScrollingDirection?,
	CanvasSize: UDim2?,
	Annotations: { Annotation }?,
	RefreshRequested: ((() -> ()) -> ())?,
	PullThreshold: number?,
}
export type Handle = {
	View: ScrollingFrame,
	Content: Frame,
	ScrollTo: (unknown, Vector2) -> (),
	Refresh: (unknown) -> (),
	IsRefreshing: (unknown) -> boolean,
	SetAnnotations: (unknown, { Annotation }) -> (),
	Destroy: (unknown) -> (),
}
local function new(parent: UI.Scope, o: Options): Handle
	local s = UI.row(parent, "ScrollViewer", 0)
	s.host.Size = UDim2.new(1, 0, 0, o.Height or 240)
	local view = Reactive.create(s.owner, "ScrollingFrame", s.host, function(v: ScrollingFrame)
		v.Name = "ScrollViewport"
		v.BackgroundTransparency = 1
		v.BorderSizePixel = 0
		v.Size = UDim2.fromScale(1, 1)
		v.CanvasSize = o.CanvasSize or UDim2.new()
		v.ScrollingDirection = o.Direction or Enum.ScrollingDirection.Y
		v.AutomaticCanvasSize = if o.CanvasSize then Enum.AutomaticSize.None else Enum.AutomaticSize.XY
	end)
	local content = UI.frame(s, view, "ScrollContent", o.CanvasSize or UDim2.new(1, 0, 0, 0))
	if not o.CanvasSize then
		content.AutomaticSize = Enum.AutomaticSize.XY
	end
	UI.adaptiveScroll(s, view, 3, true)
	local rail = UI.frame(s, s.host, "AnnotatedScrollBar", UDim2.new(0, 36, 1, 0))
	rail.Position = UDim2.new(1, -36, 0, 0)
	local marks = UI.child(s, rail)
	local function annotate(_: unknown, items: { Annotation })
		if s.owner:IsDestroyed() then
			return
		end
		marks.owner:Destroy()
		marks = UI.child(s, rail)
		rail.Visible = #items > 0
		view.Size = UDim2.new(1, if rail.Visible then -36 else 0, 1, 0)
		if #items == 0 then
			return
		end
		local buttons: { TextButton } = {}
		for i, v in items do
			local b = UI.ghostButton(marks, rail, "ScrollMark", UDim2.fromOffset(32, 24))
			buttons[i] = b
			local text = UI.label(marks, b, v.Label, true)
			text.TextSize = Theme.Typography.CaptionSize
			text.TextXAlignment = Enum.TextXAlignment.Center
			text.Size = UDim2.fromScale(1, 1)
			UI.tooltip(marks, b, v.Label, "Left")
			marks.owner:Connect(b.Activated, function()
				view.CanvasPosition = Vector2.new(view.CanvasPosition.X, v.Offset * s.ctx.scale())
			end)
		end
		local function layout()
			local scale = s.ctx.scale()
			local extent = math.max(1, (view.AbsoluteCanvasSize.Y - view.AbsoluteSize.Y) / scale)
			local track = math.max(0, rail.AbsoluteSize.Y / scale - 24)
			local bottom = -24
			for i, b in buttons do
				local y = math.round(math.clamp(items[i].Offset / extent, 0, 1) * track)
				b.Visible = y >= bottom
				if b.Visible then
					bottom = y + 24
					b.Position = UDim2.fromOffset(2, y)
				end
			end
		end
		marks.owner:Connect(view:GetPropertyChangedSignal("AbsoluteCanvasSize"), layout)
		marks.owner:Connect(rail:GetPropertyChangedSignal("AbsoluteSize"), layout)
		Reactive.effect(marks.owner, layout)
	end
	annotate(nil, o.Annotations or {})
	local busy = false
	local request = o.RefreshRequested
	local hint = UI.frame(s, s.host, "RefreshIndicator", UDim2.fromOffset(160, 32))
	hint.BackgroundTransparency = 0
	hint.Visible = false
	hint.ZIndex = 4
	hint.AnchorPoint = Vector2.new(0.5, 0)
	hint.Position = UDim2.new(0.5, 0, 0, 4)
	local text = UI.label(s, hint, "", false)
	text.Size = UDim2.fromScale(1, 1)
	text.TextXAlignment = Enum.TextXAlignment.Center
	local stroke = UI.surface(s, hint, Theme.Radius.Control)
	UI.paint(s, function(p)
		UI.paintFlyout(p, hint, stroke)
	end)
	local function refresh()
		local callback = request
		if busy or not callback or s.owner:IsDestroyed() then
			return
		end
		busy = true
		hint.Visible = true
		text.Text = "Refreshing…"
		local done = false
		local function finish()
			if done or s.owner:IsDestroyed() then
				return
			end
			done = true
			busy = false
			hint.Visible = false
		end
		local ok, err = pcall(function()
			callback(finish)
			return true
		end)
		if not ok then
			finish()
			error(err)
		end
	end
	if request then
		local ready = false
		Gestures.track(s, view, function()
			ready = false
			return not busy and view.CanvasPosition.Y <= 0
		end, function(x, y)
			ready = y >= math.max(24, o.PullThreshold or 64) and y > math.abs(x)
			hint.Visible = y > 8 and y > math.abs(x)
			text.Text = if ready then "Release to refresh" else "Pull to refresh"
		end, function(cancel)
			if ready and not cancel then
				refresh()
			elseif not busy then
				hint.Visible = false
			end
		end)
	end
	return {
		Content = content,
		View = view,
		SetAnnotations = annotate,
		Refresh = function(_)
			refresh()
		end,
		IsRefreshing = function(_)
			return busy
		end,
		ScrollTo = function(_, v)
			view.CanvasPosition = v
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
