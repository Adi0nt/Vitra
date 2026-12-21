--!strict

local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
export type Segment = { Text: string?, Icon: string?, Progress: number?, Separator: boolean?, Width: number? }
export type Options = { Segments: { Segment } }
export type Handle = { SetSegments: (unknown, { Segment }) -> (), Destroy: (unknown) -> () }
local function new(parent: UI.Scope, o: Options, closed: () -> ()): Handle
	local s = UI.child(parent)
	s.owner:Give(closed)
	local host = UI.frame(s, parent.host, "StatusBar", UDim2.new(1, 0, 0, 32))
	host.Position = UDim2.new(0, 0, 1, -32)
	host.ClipsDescendants = true
	host.ZIndex = 5
	UI.cardDivider(s, host, "Top")
	local sub = UI.child(s, host)
	local function update(_: unknown, segments: { Segment })
		if s.owner:IsDestroyed() then
			return
		end
		sub.owner:Destroy()
		sub = UI.child(s, host)
		local units, fixed = 0, 0
		for _, v in segments do
			if v.Width or v.Separator then
				fixed += v.Width or 12
			else
				units += 1
			end
		end
		local fraction, offset = 0, 0
		for _, v in segments do
			local w = v.Width or (if v.Separator then 12 else nil)
			local f = if w then 0 else 1 / math.max(1, units)
			local dx = w or -fixed * f
			local cell = UI.frame(sub, host, "Segment", UDim2.new(f, dx, 1, 0))
			cell.Position = UDim2.new(fraction, offset, 0, 0)
			cell.ClipsDescendants = true
			fraction += f
			offset += dx
			if v.Separator then
				local line = UI.frame(sub, cell, "Separator", UDim2.fromOffset(1, 16))
				line.Position = UDim2.new(0.5, 0, 0, 8)
				line.BackgroundTransparency = 0
				UI.paint(sub, function(p)
					line.BackgroundColor3 = p.Divider
				end)
			else
				local x = if UI.icon(sub, cell, v.Icon, 12, 8, nil, 16) then 36 else 12
				local label = UI.label(sub, cell, v.Text or "", true)
				label.TextSize = Theme.Typography.CaptionSize
				label.Position = UDim2.fromOffset(x, 0)
				label.Size = UDim2.new(1, -x - 8, 1, 0)
				if v.Progress then
					local fill = UI.frame(sub, cell, "Progress", UDim2.new(math.clamp(v.Progress, 0, 1), 0, 0, 2))
					fill.Position = UDim2.new(0, 0, 1, -3)
					fill.BackgroundTransparency = 0
					UI.round(sub, fill, "Pill")
					UI.paint(sub, function(p)
						fill.BackgroundColor3 = p.AccentFillDefault
					end)
				end
			end
		end
	end
	update(nil, o.Segments)
	return {
		SetSegments = update,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
