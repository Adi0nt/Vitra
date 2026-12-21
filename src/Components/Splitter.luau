--!strict
local PropertyGrid = require(script.Parent.PropertyGrid)
local DataGrid = require(script.Parent.DataGrid)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Config = require(script.Parent.Parent.Core.Config)
local input = game:GetService("UserInputService")
local gui = game:GetService("GuiService")
export type Options = {
	Id: string?,
	Config: Config.Config?,
	Horizontal: boolean?,
	Height: number?,
	Size: number?,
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
	local initial = o.Size or 176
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
		local p = s.ctx.palette()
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
		local value = math.clamp(math.round(wanted), math.min(o.Min or 48, limit), limit)
		local changed = size ~= value
		size = value
		hit.Position = if inside
			then UDim2.new(1, -10, 0, 0)
			elseif horizontal then UDim2.fromOffset(0, size - 5)
			else UDim2.fromOffset(size - 5, 0)
		apply(size)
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
	s.owner:Give(hit.MouseEnter:Connect(function()
		hover = true
		paint()
	end))
	s.owner:Give(hit.MouseLeave:Connect(function()
		hover = false
		paint()
	end))
	s.owner:Give(hit.InputBegan:Connect(function(e)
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
	end))
	s.owner:Give(input.InputChanged:Connect(function(e)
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
			set(base + (axis(e) - start) / s.ctx.scale())
		end
	end))
	s.owner:Give(input.InputEnded:Connect(function(e)
		if active and (e == active or e.UserInputType == Enum.UserInputType.MouseButton1) then
			finish()
		end
	end))
	s.owner:Give(input.WindowFocusReleased:Connect(finish))
	s.owner:Give(input.InputBegan:Connect(function(e)
		if gui.SelectedObject ~= hit or s.ctx.popup or not s.ctx.canUseShortcuts() or input:GetFocusedTextBox() then
			return
		end
		local k = e.KeyCode
		local K = Enum.KeyCode
		if k == (if horizontal then K.Up else K.Left) or k == (if horizontal then K.DPadUp else K.DPadLeft) then
			set(size - 8)
		elseif
			k == (if horizontal then K.Down else K.Right) or k == (if horizontal then K.DPadDown else K.DPadRight)
		then
			set(size + 8)
		end
	end))
	s.owner:Give(host:GetPropertyChangedSignal("AbsoluteSize"):Connect(update))
	Flux.effect(s.owner, paint)
	update()
	return set, function(): number
		return size
	end
end
local function new(parent: UI.Scope, o: Options): Handle
	local s = UI.row(parent, "Split", 0)
	s.host.Size = UDim2.new(1, 0, 0, o.Height or 300)
	local a = UI.frame(s, s.host, "First", UDim2.new())
	local b = UI.frame(s, s.host, "Second", UDim2.new())
	a.ClipsDescendants = true
	b.ClipsDescendants = true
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
		s.owner:Give(function()
			config:Unregister(id)
		end)
	end
	return {
		AddDataGrid = function(_, pane, o)
			assert(pane == a or pane == b)
			return DataGrid.new(UI.child(s, pane), o)
		end,
		AddPropertyGrid = function(_, pane, o)
			assert(pane == a or pane == b)
			return PropertyGrid.new(UI.child(s, pane), o)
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
			set(o.Size or 176)
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, attach = attach })
