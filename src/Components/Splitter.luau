--!strict
local PropertyGrid = require(script.Parent.PropertyGrid)
local DataGrid = require(script.Parent.DataGrid)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Config = require(script.Parent.Parent.Core.Config)
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")
export type Options = {
	Id: string?,
	Config: Config.Config?,
	Horizontal: boolean?,
	Height: (number | "Fill")?,
	MinHeight: number?,
	Size: number?,
	SecondSize: number?,
	Min: number?,
	Max: number?,
	SecondMin: number?,
	Resized: ((number) -> ())?,
}
export type Handle = {
	AddDataGrid: (unknown, Frame, DataGrid.Options) -> DataGrid.Handle,
	AddPropertyGrid: (unknown, Frame, PropertyGrid.Options) -> PropertyGrid.Handle,
	First: Frame,
	Second: Frame,
	SetSize: (unknown, number) -> (),
	GetSize: (unknown) -> number,
	Reset: (unknown) -> (),
	Destroy: (unknown) -> (),
}
local function attach(s: UI.Scope, host: Frame, o: Options, apply: (number) -> (), inside: Frame?)
	local horizontal = o.Horizontal == true
	-- `size` measures the pane that keeps its size when the host resizes.
	local trailing = o.SecondSize ~= nil
	local direction = if trailing then -1 else 1
	local initial = o.SecondSize or o.Size or 176
	local wanted, size = initial, initial
	local hit = UI.ghostButton(
		s,
		inside or host,
		"Splitter",
		if horizontal then UDim2.new(1, 0, 0, 10) else UDim2.new(0, 10, 1, 0)
	)
	hit.ZIndex = 6
	UI.resizeHint(s, hit, horizontal)
	local edge = UI.frame(s, hit, "Grip", if horizontal then UDim2.new(1, 0, 0, 2) else UDim2.new(0, 2, 1, 0))
	edge.AnchorPoint = Vector2.new(0.5, 0.5)
	edge.Position = UDim2.fromScale(0.5, 0.5)
	edge.BackgroundTransparency = 0
	local active: InputObject? = nil
	local hover = false
	local start, base, time = 0, 0, -1
	local animate = UI.tween(s, edge)
	local function paint()
		local p = UI.palette(s)
		local thickness = if active then 3 elseif hover then 2 else Theme.StrokeWidth
		animate({
			Size = if horizontal then UDim2.new(1, 0, 0, thickness) else UDim2.new(0, thickness, 1, 0),
			BackgroundColor3 = if active then p.AccentFillPressed elseif hover then p.AccentFillDefault else p.Divider,
		}, Theme.Motion.Hover)
	end
	local function update()
		if s.owner:IsDestroyed() then
			return
		end
		local span = (if horizontal then host.AbsoluteSize.Y else host.AbsoluteSize.X) / s.ctx.scale()
		local limit =
			math.max(0, math.min(o.Max or math.huge, if span > 0 then span - (o.SecondMin or 48) else math.huge))
		local target = if not trailing then wanted elseif span > 0 then span - wanted else o.Size or 176
		local first = math.clamp(math.round(target), math.min(o.Min or 48, limit), limit)
		local value = if not trailing then first elseif span > 0 then math.round(span) - first else size
		local changed = size ~= value
		size = value
		hit.Position = if inside
			then UDim2.new(1, -10, 0, 0)
			elseif horizontal then UDim2.fromOffset(0, first - 5)
			else UDim2.fromOffset(first - 5, 0)
		apply(first)
		if changed and o.Resized then
			o.Resized(size)
		end
	end
	local function set(v: number)
		wanted = v
		update()
	end
	local function axis(e: InputObject): number
		return if horizontal then e.Position.Y else e.Position.X
	end
	local function finish()
		active = nil
		paint()
	end
	s.owner:Connect(hit.MouseEnter, function()
		hover = true
		paint()
	end)
	s.owner:Connect(hit.MouseLeave, function()
		hover = false
		paint()
	end)
	s.owner:Connect(hit.InputBegan, function(e: InputObject)
		if e.UserInputType ~= Enum.UserInputType.MouseButton1 and e.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local now = os.clock()
		if now - time < 0.4 then
			time = -1
			set(initial)
			return
		end
		time = now
		active = e
		start = axis(e)
		base = size
		paint()
	end)
	s.owner:Connect(input.InputChanged, function(e: InputObject)
		if
			active
			and (
				active == e
				or (
					active.UserInputType == Enum.UserInputType.MouseButton1
					and e.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			set(base + direction * (axis(e) - start) / s.ctx.scale())
		end
	end)
	s.owner:Connect(input.InputEnded, function(e: InputObject)
		if active and (e == active or e.UserInputType == Enum.UserInputType.MouseButton1) then
			finish()
		end
	end)
	s.owner:Connect(input.WindowFocusReleased, finish)
	s.owner:Connect(input.InputBegan, function(e: InputObject)
		if gui.SelectedObject ~= hit or s.ctx.popup or not s.ctx.canUseShortcuts() or input:GetFocusedTextBox() then
			return
		end
		local k = e.KeyCode
		local K = Enum.KeyCode
		if k == (if horizontal then K.Up else K.Left) or k == (if horizontal then K.DPadUp else K.DPadLeft) then
			set(size - 8 * direction)
		elseif
			k == (if horizontal then K.Down else K.Right) or k == (if horizontal then K.DPadDown else K.DPadRight)
		then
			set(size + 8 * direction)
		end
	end)
	s.owner:Connect(host:GetPropertyChangedSignal("AbsoluteSize"), update)
	Reactive.effect(s.owner, paint)
	update()
	return set, function(): number
		return size
	end
end
local function new(parent: UI.Scope, o: Options): (Handle, (Frame) -> UI.Scope)
	local s = UI.row(parent, "Split", 0)
	s.host.Size = UDim2.new(1, 0, 0, if type(o.Height) == "number" then o.Height else 300)
	if o.Height == "Fill" then
		UI.fillHeight(s, o.MinHeight, function(height)
			s.host.Size = UDim2.new(1, 0, 0, height)
		end)
	end
	local a = UI.frame(s, s.host, "First", UDim2.new())
	local b = UI.frame(s, s.host, "Second", UDim2.new())
	a.ClipsDescendants = true
	b.ClipsDescendants = true
	-- Panes stack their controls, and Height = "Fill" resolves against the pane.
	local scopes: { [Frame]: UI.Scope } = {}
	local function paneScope(pane: Frame): UI.Scope
		assert(pane == a or pane == b, "Expected the First or Second pane of this splitter")
		local existing = scopes[pane]
		if existing and not existing.owner:IsDestroyed() then
			return existing
		end
		local scope = UI.child(s, pane)
		scope.dividers = {}
		scope.page = {
			view = pane,
			list = UI.list(scope, pane, 0),
			inset = function()
				return 0
			end,
			minimum = 96,
		}
		scopes[pane] = scope
		return scope
	end
	local set, get = attach(s, s.host :: Frame, o, function(v)
		a.Size = if o.Horizontal then UDim2.new(1, 0, 0, v - 5) else UDim2.new(0, v - 5, 1, 0)
		b.Position = if o.Horizontal then UDim2.fromOffset(0, v + 5) else UDim2.fromOffset(v + 5, 0)
		b.Size = if o.Horizontal then UDim2.new(1, 0, 1, -v - 5) else UDim2.new(1, -v - 5, 1, 0)
	end, nil)
	local config, id = o.Config, o.Id
	if config and id then
		config:Register(id, {
			GetValue = function(_)
				return get()
			end,
			SetValue = function(_, v)
				if type(v) == "number" then
					set(v)
				end
			end,
		})
		s.owner:Add(function()
			config:Unregister(id)
		end)
	end
	return {
		AddDataGrid = function(_, pane, o)
			return DataGrid.new(paneScope(pane), o)
		end,
		AddPropertyGrid = function(_, pane, o)
			return PropertyGrid.new(paneScope(pane), o)
		end,
		First = a,
		Second = b,
		SetSize = function(_, v)
			set(v)
		end,
		GetSize = function(_)
			return get()
		end,
		Reset = function(_)
			set(o.SecondSize or o.Size or 176)
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	},
		paneScope
end
return table.freeze({ new = new, attach = attach })
