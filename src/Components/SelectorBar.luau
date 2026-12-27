--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
export type Options = { Title: string, Values: { string }, Default: string?, Callback: ((string) -> ())? }

local function new(parent: UI.Scope, o: Options)
	local items = table.clone(o.Values)
	local indices: { [string]: number } = {}
	for i, text in items do
		assert(text:find("%S") and not indices[text], "SelectorBar requires unique labels")
		indices[text] = i
	end
	local initial = o.Default or items[1]
	assert(indices[initial], "SelectorBar requires a valid selection")
	local s = UI.row(parent, o.Title, 0)
	s.host.Size = UDim2.new(1, 0, 0, 84)
	local title = UI.label(s, s.host, o.Title, false)
	title.FontFace = Theme.Typography.SemiBoldFace
	title.Position = UDim2.fromOffset(16, 10)
	title.Size = UDim2.new(1, -32, 0, 20)
	local rail = Reactive.create(s.owner, "ScrollingFrame", s.host, function(f: ScrollingFrame)
		f.Name = "SelectorBar"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ScrollingDirection = Enum.ScrollingDirection.X
		f.ScrollBarThickness = 2
		f.Size = UDim2.new(1, -8, 0, 44)
		f.Position = UDim2.fromOffset(4, 32)
	end)
	local line = UI.frame(s, rail, "SelectionLine", UDim2.fromOffset(16, 3))
	line.AnchorPoint = Vector2.new(0.5, 0)
	line.BackgroundTransparency = 0
	line.ZIndex = 2
	UI.round(s, line, "Pill")
	UI.paint(s, function(p)
		line.BackgroundColor3 = p.AccentFillDefault
		rail.ScrollBarImageColor3 = p.StrokeStrong
	end)
	local read, write = Reactive.signal(initial)
	local grow, cancel = UI.tween(s, line)
	local offsets: { number } = {}
	local function reveal(snap: boolean)
		local i = indices[read()]
		local l, r = offsets[i], offsets[i + 1]
		-- The pill belongs to the item, so it grows in place instead of sliding across.
		cancel()
		line.Position = UDim2.fromOffset(math.round((l + r) / 2), 36)
		line.Size = UDim2.fromOffset(if snap then 16 else 4, 3)
		if not snap then
			grow({ Size = UDim2.fromOffset(16, 3) }, Theme.Motion.Control)
		end
		local x = rail.CanvasPosition.X
		local width = rail.AbsoluteSize.X
		if width > 0 then
			local scale = s.ctx.scale()
			rail.CanvasPosition = Vector2.new(math.max(0, math.min(l * scale, math.max(x, r * scale - width))), 0)
		end
	end
	local function set(v: string)
		if s.owner:IsDestroyed() or not indices[v] or read() == v then
			return
		end
		write(v)
		reveal(false)
		if o.Callback then
			o.Callback(v)
		end
	end
	local x = 0
	for i, text in items do
		offsets[i] = x
		local width = UI.textWidth(text) + 24
		local b = UI.plainButton(s, rail, "Select_" .. text, UDim2.fromOffset(width, 40))
		b.Position = UDim2.fromOffset(x, 0)
		b.Text = text
		b.TextSize = Theme.Typography.BodySize
		b.FontFace = Theme.Typography.BodyFace
		-- Leave room for the pill under the text.
		Reactive.create(s.owner, "UIPadding", b, function(p: UIPadding)
			p.PaddingBottom = UDim.new(0, 3)
		end)
		local hover, down = UI.pointer(s, b)
		UI.paint(s, function(p)
			b.TextColor3 = if down() then p.TextTertiary elseif hover() then p.TextSecondary else p.TextPrimary
		end)
		s.owner:Connect(b.Activated, function()
			set(text)
		end)
		x += width
	end
	offsets[#items + 1] = x
	rail.CanvasSize = UDim2.fromOffset(x, 0)
	reveal(true)
	s.owner:Connect(rail:GetPropertyChangedSignal("AbsoluteSize"), function()
		reveal(true)
	end)
	s.owner:Connect(rail:GetPropertyChangedSignal("AbsoluteCanvasSize"), function()
		reveal(true)
	end)
	return {
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_, v: string)
			set(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
