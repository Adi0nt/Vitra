--!strict
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Flux = require(script.Parent.Parent.Core.Flux)
local create = Flux.create
export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: boolean?,
	Callback: ((boolean) -> ())?,
}
export type SwitchOptions = { Default: boolean?, Callback: ((boolean) -> ())? }
-- A switch and its On or Off text at the right of a new button. Rows that hold another control beside
-- the switch share this, so every switch looks and moves the same. inset is the space to its right.
local function switch(s: UI.Scope, name: string, o: SwitchOptions, inset: number)
	local b = create(s.owner, "TextButton", s.host, function(v: TextButton)
		v.Name = name
		v.Text = ""
		v.AutoButtonColor = false
		v.BackgroundTransparency = 1
		v.Size = UDim2.fromScale(1, 1)
	end)
	UI.focusRing(s, b, Theme.Radius.Control)
	local track = UI.frame(s, b, "Switch", UDim2.fromOffset(40, 20))
	track.AnchorPoint = Vector2.new(0, 0.5)
	UI.round(s, track, "Pill")
	local trackStroke = UI.hairline(s.owner, track, s.ctx.scale)
	local thumb = UI.frame(s, track, "Thumb", UDim2.fromOffset(12, 12))
	thumb.BackgroundTransparency = 0
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	UI.round(s, thumb, "Pill")
	local read, setValue = Flux.signal(o.Default == true)
	local move, cancelMove = UI.tween(s, thumb)
	local travel = UI.transition(s.owner, if read() then 1 else 0, function(t)
		thumb.Position = UDim2.new(0, 10 + math.round(20 * t), 0.5, 0)
	end, true, s.ctx.motion)
	local tint, cancelTint = UI.tween(s, track)
	local hover, down = false, false
	UI.onDisabled(s, function()
		hover, down = false, false
	end)
	local state = UI.label(s, b, "", false)
	state.TextXAlignment = Enum.TextXAlignment.Right
	state.Size = UDim2.fromOffset(36, 20)
	state.AnchorPoint = Vector2.new(0, 0.5)
	local function align(scale: number, offset: number)
		track.Position = UDim2.new(1, -inset - 40, scale, offset)
		state.Position = UDim2.new(1, -inset - 88, scale, offset)
	end
	align(0.5, 0)
	local lastPalette: typeof(Theme.Dark)? = nil
	local function paint(snap: boolean?)
		local value = read()
		state.Text = if value then "On" else "Off"
		local p = UI.palette(s)
		local thumbGoal = {
			Size = if down
				then UDim2.fromOffset(17, 14)
				elseif hover then UDim2.fromOffset(14, 14)
				else UDim2.fromOffset(12, 12),
			BackgroundColor3 = if value then p.TextOnAccent else p.TextSecondary,
		}
		local trackColor = if value
			then (if down then p.AccentFillPressed elseif hover then p.AccentFillHover else p.AccentFillDefault)
			else (if down then p.ControlAltPressed elseif hover then p.ControlAltHover else p.ControlAlt)
		local trackTrans = 0
		-- On state uses pure accent fill with no grey outline; Off state shows crisp StrokeStrong border.
		trackStroke.Color = p.StrokeStrong
		-- A disabled switch has no fill in contrast themes, so it keeps an outline.
		local hollow = p.AccentFillDefault == p.CardFillDefault
		trackStroke.Transparency = if value and not hollow then 1 else 0
		local goal = if value then (if down then 0.9 else 1) else (if down then 0.1 else 0)
		travel(goal, if snap then 0 elseif down then Theme.Motion.Press else Theme.Motion.Control)
		if snap then
			cancelMove()
			cancelTint()
			thumb.Size = thumbGoal.Size
			thumb.BackgroundColor3 = thumbGoal.BackgroundColor3
			track.BackgroundColor3 = trackColor
			track.BackgroundTransparency = trackTrans
		else
			local duration = if down then Theme.Motion.Press else Theme.Motion.Control
			move(thumbGoal, duration)
			tint({ BackgroundColor3 = trackColor, BackgroundTransparency = trackTrans }, duration)
		end
	end
	UI.paint(s, function(p)
		local snap = lastPalette ~= p
		lastPalette = p
		paint(snap)
	end)
	local function set(nextValue: boolean)
		if s.owner:IsDestroyed() or nextValue == read() then
			return
		end
		setValue(nextValue)
		if o.Callback then
			o.Callback(nextValue)
		end
	end
	s.owner:Give(b.Activated:Connect(function()
		set(not read())
	end))
	s.owner:Give(b.MouseEnter:Connect(function()
		hover = true
		paint()
	end))
	s.owner:Give(b.MouseLeave:Connect(function()
		hover, down = false, false
		paint()
	end))
	s.owner:Give(b.MouseButton1Down:Connect(function()
		down = true
		paint()
	end))
	s.owner:Give(b.MouseButton1Up:Connect(function()
		down = false
		paint()
	end))
	return { button = b, state = state, align = align, read = read, set = set }
end
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 56, o.Icon, o.Description, true)
	local control = switch(s, "Toggle", o, 16)
	local hasDesc = o.Description ~= nil and o.Description ~= ""
	local function alignInline()
		local w = s.host.AbsoluteSize.X / s.ctx.scale()
		if hasDesc and w > 0 and w < 350 then
			control.align(0, 29)
		else
			control.align(0.5, 0)
		end
	end
	alignInline()
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(alignInline))
	return {
		SetValue = function(_, v: boolean)
			control.set(v)
		end,
		GetValue = function(_self: unknown)
			return control.read()
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, switch = switch })
