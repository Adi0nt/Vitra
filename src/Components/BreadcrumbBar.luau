--!strict
local textService = game:GetService("TextService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type Options = {
	Title: string?,
	Items: { string },
	Callback: ((string, number) -> ())?,
}

local function new(parent: UI.Scope, o: Options)
	local items = table.clone(o.Items)
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "Breadcrumb", 0)
	s.host.Size = UDim2.new(1, 0, 0, if hasTitle then 74 else 48)
	if hasTitle then
		local title = UI.label(s, s.host, o.Title :: string, false)
		title.FontFace = Theme.Typography.SemiBoldFace
		title.Position = UDim2.fromOffset(16, 10)
		title.Size = UDim2.new(1, -32, 0, 20)
	end
	local rail = Flux.create(s.owner, "ScrollingFrame", s.host, function(f: ScrollingFrame)
		f.Name = "BreadcrumbBar"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.ScrollingDirection = Enum.ScrollingDirection.X
		f.ScrollBarThickness = 2
		f.Position = UDim2.fromOffset(12, if hasTitle then 34 else 8)
		f.Size = UDim2.new(1, -24, 0, 32)
	end)
	UI.paint(s, function(p)
		rail.ScrollBarImageColor3 = p.StrokeStrong
	end)
	local itemOwner = s.owner:Fork()
	local function revealEnd(totalW: number)
		local width = rail.AbsoluteSize.X
		if width > 0 then
			rail.CanvasPosition = Vector2.new(math.max(0, totalW * s.ctx.scale() - width), 0)
		else
			rail.CanvasPosition = Vector2.zero
		end
	end
	local totalWidth = 0
	local function rebuild()
		itemOwner:Destroy()
		itemOwner = s.owner:Fork()
		local sub: UI.Scope = { owner = itemOwner, ctx = s.ctx, host = rail }
		local x = 0
		for i, text in items do
			local last = i == #items
			local w = math.max(
				28,
				math.ceil(
					textService:GetTextSize(
						text,
						Theme.Typography.BodySize,
						if last then Theme.Typography.Heading else Theme.Typography.Body,
						Vector2.new(1000, 28)
					).X
				) + 18 -- 12px padding plus room for fractional UIScale glyph rounding
			)
			local btn = UI.ghostButton(sub, rail, "Crumb_" .. text, UDim2.fromOffset(w, 28))
			btn.Position = UDim2.fromOffset(x, 2)
			local lbl = UI.label(sub, btn, text, false)
			UI.paint(sub, function(p)
				lbl.TextColor3 = if last then p.TextPrimary else p.TextSecondary
			end)
			lbl.Position = UDim2.fromOffset(6, 0)
			lbl.Size = UDim2.new(1, -12, 1, 0)
			lbl.TextXAlignment = Enum.TextXAlignment.Center
			lbl.FontFace = if last then Theme.Typography.SemiBoldFace else Theme.Typography.BodyFace
			itemOwner:Give(btn.Activated:Connect(function()
				if o.Callback then
					o.Callback(text, i)
				end
			end))
			x += w
			if not last then
				UI.glyph(sub, rail, "chevronRight", x + 2, 9, function(p)
					return p.TextSecondary
				end, 14)
				x += 18
			end
		end
		totalWidth = x
		rail.CanvasSize = UDim2.fromOffset(totalWidth, 0)
		revealEnd(totalWidth)
	end
	s.owner:Give(rail:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		revealEnd(totalWidth)
	end))
	s.owner:Give(rail:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		revealEnd(totalWidth)
	end))
	rebuild()
	return {
		GetItems = function(_: unknown)
			return table.clone(items)
		end,
		SetItems = function(_, nextItems: { string })
			if s.owner:IsDestroyed() then
				return
			end
			items = table.clone(nextItems)
			rebuild()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
