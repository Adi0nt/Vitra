--!strict
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Actions = require(script.Parent.Actions)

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
	local rail = UI.frame(s, s.host, "BreadcrumbBar", UDim2.new(1, -28, 0, 32))
	rail.Position = UDim2.fromOffset(14, if hasTitle then 34 else 8)
	rail.ClipsDescendants = true
	local itemOwner = s.owner:Fork()
	-- Crumbs carry 2px of padding and a 12px chevron with 2px on each side.
	local CHEVRON, ELLIPSIS = 16, 20
	local first = 0
	local function pick(i: number)
		if o.Callback then
			o.Callback(items[i], i)
		end
	end
	local function rebuild(force: boolean)
		local widths: { number } = {}
		for i, text in items do
			widths[i] = UI.textWidth(text) + 6
		end
		-- Leading crumbs give way to an ellipsis, so the current page always stays in view.
		local available = rail.AbsoluteSize.X / s.ctx.scale()
		local start = 1
		if available > 0 then
			local used = 0
			for i, width in widths do
				used += width + (if i > 1 then CHEVRON else 0)
			end
			while start < #items and used + (if start > 1 then ELLIPSIS + CHEVRON else 0) > available do
				used -= widths[start] + CHEVRON
				start += 1
			end
		end
		if start == first and not force then
			return
		end
		first = start
		itemOwner:Destroy()
		itemOwner = s.owner:Fork()
		local sub: UI.Scope = { owner = itemOwner, ctx = s.ctx, host = rail }
		local x = 0
		local function crumb(name: string, width: number): (TextButton, () -> boolean, () -> boolean)
			local button = UI.plainButton(sub, rail, name, UDim2.fromOffset(width, 28))
			button.Position = UDim2.fromOffset(x, 2)
			x += width
			return button, UI.pointer(sub, button)
		end
		local function chevron()
			UI.glyph(sub, rail, "chevronRight", x + 2, 10, function(p)
				return p.TextSecondary
			end, 12)
			x += CHEVRON
		end
		if start > 1 then
			local button, hover, down = crumb("CrumbOverflow", ELLIPSIS)
			UI.glyph(sub, button, "more", 2, 6, function(p)
				return if down() then p.TextTertiary elseif hover() then p.TextSecondary else p.TextPrimary
			end, 16)
			UI.tooltip(sub, button, "Show path")
			itemOwner:Give(button.Activated:Connect(function()
				local hidden: { Actions.MenuItem } = {}
				-- Nearest parent first, as in WinUI.
				for i = start - 1, 1, -1 do
					table.insert(hidden, {
						Title = items[i],
						Callback = function()
							pick(i)
						end,
					})
				end
				Actions.menuFlyout(s, { Anchor = button, AlignLeft = true, Items = hidden })
			end))
			chevron()
		end
		for i = start, #items do
			local text = items[i]
			local last = i == #items
			local room = if last and available > 0 then math.min(widths[i], math.max(1, available - x)) else widths[i]
			local button, hover, down = crumb("Crumb_" .. text, room)
			local label = UI.label(sub, button, text, false)
			label.Position = UDim2.fromOffset(2, 0)
			label.Size = UDim2.new(1, -4, 1, 0)
			UI.paint(sub, function(p)
				label.TextColor3 = if down() then p.TextTertiary elseif hover() then p.TextSecondary else p.TextPrimary
			end)
			itemOwner:Give(button.Activated:Connect(function()
				pick(i)
			end))
			if not last then
				chevron()
			end
		end
	end
	s.owner:Give(rail:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		rebuild(false)
	end))
	rebuild(true)
	return {
		GetItems = function(_: unknown)
			return table.clone(items)
		end,
		SetItems = function(_, nextItems: { string })
			if s.owner:IsDestroyed() then
				return
			end
			items = table.clone(nextItems)
			rebuild(true)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
