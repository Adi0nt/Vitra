--!strict
local UI = require(script.Parent.Parent.Core.UI)
export type Options = {
	Title: string,
	Label: string?,
	Icon: string?,
	Description: string?,
	Style: ("Standard" | "Accent")?,
	Callback: ((anchor: TextButton) -> ())?,
}
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Label or o.Title, if o.Label then 60 else 0, o.Icon, o.Description)
	if not o.Label then
		s.host.Size = UDim2.new(1, 0, 0, 54)
	end
	local b = UI.button(s, s.host, o.Title, o.Style == "Accent")
	b.Position = UDim2.fromOffset(12, 10)
	b.Size = UDim2.new(1, -24, 0, 34)
	if o.Label then
		local bounds = game:GetService("TextService"):GetTextSize(o.Title, b.TextSize, b.Font, Vector2.new(1000, 34))
		UI.trailing(s, b, function()
			return math.max(96, math.ceil(bounds.X) + 32)
		end)
	end
	s.owner:Give(b.Activated:Connect(function()
		if o.Callback then
			o.Callback(b)
		end
	end))
	return {
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
