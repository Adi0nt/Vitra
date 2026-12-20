--!strict
local textService = game:GetService("TextService")
local Actions = require(script.Parent.Actions)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type Command = { Title: string, Icon: string?, Callback: () -> () }
export type Options = { Title: string?, Primary: { Command }, Secondary: { Command }? }
export type FlyoutOptions = { Anchor: GuiObject?, Primary: { Command }, Secondary: { Command }? }

local function commandWidth(cmd: Command): number
	local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
	local textW = math.ceil(
		textService:GetTextSize(cmd.Title, Theme.Typography.BodySize - 1, Theme.Typography.Body, Vector2.new(400, 34)).X
	)
	return (if hasIcon then 30 else 10) + textW + 12
end

local function new(parent: UI.Scope, o: Options)
	local primary = table.clone(o.Primary)
	local secondary = if o.Secondary then table.clone(o.Secondary) else {}
	assert(#primary > 0 or #secondary > 0, "CommandBar requires at least one command")
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "CommandBar", 0)
	s.host.Size = UDim2.new(1, 0, 0, if hasTitle then 82 else 52)
	if hasTitle then
		local title = UI.label(s, s.host, o.Title :: string, false)
		title.FontFace = Theme.Typography.SemiBoldFace
		title.Position = UDim2.fromOffset(16, 10)
		title.Size = UDim2.new(1, -32, 0, 20)
	end
	local bar = UI.frame(s, s.host, "CommandBar", UDim2.new(1, -24, 0, 36))
	bar.Position = UDim2.fromOffset(12, if hasTitle then 38 else 8)
	local moreBtn = UI.ghostButton(s, bar, "CommandMore", UDim2.fromOffset(36, 36))
	moreBtn.AnchorPoint = Vector2.new(1, 0)
	moreBtn.Position = UDim2.fromScale(1, 0)
	UI.glyph(s, moreBtn, "more", 9, 9, function(p)
		return p.TextPrimary
	end, 18)
	UI.tooltip(s, moreBtn, "More commands")

	local itemOwner = s.owner:Fork()
	local overflow: { Command } = {}
	local widths: { number } = {}
	for i, cmd in primary do
		widths[i] = commandWidth(cmd)
	end
	local lastFit = -1
	local function rebuild()
		local rawW = bar.AbsoluteSize.X / s.ctx.scale()
		local avail = if rawW > 0 then rawW else 600
		local reserveMore = if #secondary > 0 then 40 else 0
		local fit = 0
		local used = 0
		for i, w in widths do
			local remaining = #primary - i
			local needMore = #secondary > 0 or remaining > 0
			local limit = avail - (if needMore then 40 else 0)
			if used + w <= limit then
				used += w + 4
				fit = i
			else
				break
			end
		end
		if fit == #primary and reserveMore == 0 then
			-- All primary fit without needing an overflow button.
			moreBtn.Visible = false
		else
			moreBtn.Visible = true
		end
		if fit == lastFit then
			return
		end
		lastFit = fit
		if s.ctx.popupAnchor == moreBtn then
			UI.dismiss(s.ctx)
		end
		table.clear(overflow)
		for i = fit + 1, #primary do
			table.insert(overflow, primary[i])
		end
		for _, cmd in secondary do
			table.insert(overflow, cmd)
		end
		itemOwner:Destroy()
		itemOwner = s.owner:Fork()
		local sub: UI.Scope = { owner = itemOwner, ctx = s.ctx, host = bar }
		local x = 0
		for i = 1, fit do
			local cmd = primary[i]
			local w = widths[i]
			local btn = UI.ghostButton(sub, bar, "Cmd_" .. cmd.Title, UDim2.fromOffset(w, 36))
			btn.Position = UDim2.fromOffset(x, 0)
			local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
			if hasIcon then
				UI.icon(sub, btn, cmd.Icon, 8, 9, nil, 18)
			end
			local lbl = UI.label(sub, btn, cmd.Title, false)
			lbl.TextSize = Theme.Typography.BodySize - 1
			lbl.Position = UDim2.fromOffset(if hasIcon then 30 else 10, 0)
			lbl.Size = UDim2.new(1, if hasIcon then -38 else -20, 1, 0)
			itemOwner:Give(btn.Activated:Connect(function()
				UI.dismiss(s.ctx)
				cmd.Callback()
			end))
			x += w + 4
		end
	end
	s.owner:Give(moreBtn.Activated:Connect(function()
		if #overflow == 0 then
			return
		end
		local pop = UI.popup(s, moreBtn, 208, math.min(248, 38 * #overflow + 8), { pad = 6 })
		if pop.owner:IsDestroyed() then
			return
		end
		local scroll = UI.scroll(pop, pop.host)
		for i, cmd in overflow do
			local row = UI.ghostButton(pop, scroll, "Overflow_" .. cmd.Title, UDim2.new(1, 0, 0, 34))
			row.LayoutOrder = i
			local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
			if hasIcon then
				UI.icon(pop, row, cmd.Icon, 10, 8, nil, 18)
			end
			local lbl = UI.label(pop, row, cmd.Title, false)
			lbl.Position = UDim2.fromOffset(if hasIcon then 38 else 12, 0)
			lbl.Size = UDim2.new(1, if hasIcon then -46 else -20, 1, 0)
			pop.owner:Give(row.Activated:Connect(function()
				pop.owner:Destroy()
				cmd.Callback()
			end))
		end
	end))
	s.owner:Give(bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuild))
	rebuild()
	return {
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
local function flyout(parent: UI.Scope, o: FlyoutOptions): UI.Handle
	local primary = table.clone(o.Primary)
	local secondary = if o.Secondary then table.clone(o.Secondary) else {}
	assert(#primary > 0 or #secondary > 0, "CommandBarFlyout requires at least one command")
	local hasSecondary = #secondary > 0
	local totalW = 12
	local widths: { number } = {}
	for i, cmd in primary do
		local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
		local w = if hasIcon then 36 else math.max(44, commandWidth(cmd))
		widths[i] = w
		totalW += w + 2
	end
	if hasSecondary then
		totalW += 9 + 36
	end
	local pop = UI.popup(parent, o.Anchor, totalW, 48, { pad = 6, lightDismiss = true })
	if pop.owner:IsDestroyed() then
		return {
			Destroy = function(_self: unknown)
				pop.owner:Destroy()
			end,
		}
	end
	local x = 0
	for i, cmd in primary do
		local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
		local w = widths[i]
		local btn = UI.ghostButton(pop, pop.host, "FlyoutCmd_" .. cmd.Title, UDim2.fromOffset(w, 36))
		btn.Position = UDim2.fromOffset(x, 0)
		if hasIcon then
			UI.icon(pop, btn, cmd.Icon, 9, 9, nil, 18)
			UI.tooltip(pop, btn, cmd.Title)
		else
			local lbl = UI.label(pop, btn, cmd.Title, false)
			lbl.TextSize = Theme.Typography.BodySize - 1
			lbl.TextXAlignment = Enum.TextXAlignment.Center
			lbl.Size = UDim2.fromScale(1, 1)
		end
		pop.owner:Give(btn.Activated:Connect(function()
			pop.owner:Destroy()
			cmd.Callback()
		end))
		x += w + 2
	end
	if hasSecondary then
		local sep = UI.frame(pop, pop.host, "CommandDivider", UDim2.fromOffset(1, 20))
		sep.Position = UDim2.fromOffset(x + 3, 8)
		sep.BackgroundTransparency = 0
		UI.paint(pop, function(p)
			sep.BackgroundColor3 = p.Divider
		end)
		x += 9
		local moreBtn = UI.ghostButton(pop, pop.host, "FlyoutMore", UDim2.fromOffset(36, 36))
		moreBtn.Position = UDim2.fromOffset(x, 0)
		UI.glyph(pop, moreBtn, "more", 9, 9, function(p)
			return p.TextPrimary
		end, 18)
		UI.tooltip(pop, moreBtn, "More commands")
		pop.owner:Give(moreBtn.Activated:Connect(function()
			local items: { Actions.MenuItem } = {}
			for _, cmd in secondary do
				table.insert(items, { Title = cmd.Title, Icon = cmd.Icon, Callback = cmd.Callback })
			end
			local pos = Vector2.new(
				moreBtn.AbsolutePosition.X + moreBtn.AbsoluteSize.X - 208 * parent.ctx.scale(),
				moreBtn.AbsolutePosition.Y + moreBtn.AbsoluteSize.Y
			)
			Actions.menuFlyout(parent, { Position = pos, Width = 208, AlignLeft = true, Items = items })
		end))
	end
	return {
		Destroy = function(_self: unknown)
			pop.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new, flyout = flyout })
