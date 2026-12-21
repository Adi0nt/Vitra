--!strict
local textService = game:GetService("TextService")
local Actions = require(script.Parent.Actions)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Shortcuts = require(script.Parent.Parent.Core.Shortcuts)

export type Command = {
	Title: string,
	Icon: string?,
	Callback: () -> (),
	Id: string?,
	IconOnly: boolean?,
	Disabled: boolean?,
	Toggle: boolean?,
	Checked: boolean?,
	Accelerator: string?,
	Tooltip: string?,
}
export type Handle = {
	SetEnabled: (unknown, string, boolean) -> (),
	IsEnabled: (unknown, string) -> boolean,
	SetChecked: (unknown, string, boolean) -> (),
	IsChecked: (unknown, string) -> boolean,
	Destroy: (unknown) -> (),
}
export type Options = { Title: string?, Primary: { Command }, Secondary: { Command }? }
export type FlyoutOptions = { Anchor: GuiObject?, Primary: { Command }, Secondary: { Command }? }

local function commandWidth(cmd: Command): number
	local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
	local textW = math.ceil(
		textService:GetTextSize(cmd.Title, Theme.Typography.BodySize - 1, Theme.Typography.Body, Vector2.new(400, 34)).X
	)
	return (if hasIcon then 30 else 10) + textW + 12
end

local function new(parent: UI.Scope, o: Options): Handle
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

	-- Overflow entries read this state too, so a command keeps it when it moves.
	local disabled: { [Command]: boolean } = {}
	local checked: { [Command]: boolean } = {}
	local byId: { [string]: Command } = {}
	local parts: { [Command]: UI.CommandButton } = {}
	for _, list in { primary, secondary } do
		for _, cmd in list do
			disabled[cmd] = cmd.Disabled == true
			checked[cmd] = cmd.Checked == true
			if cmd.Id then
				assert(not byId[cmd.Id], "Duplicate command " .. cmd.Id)
				byId[cmd.Id] = cmd
			end
		end
	end
	local function setChecked(cmd: Command, on: boolean)
		checked[cmd] = on
		local part = parts[cmd]
		if part then
			part.setChecked(on)
		end
	end
	local function invoke(cmd: Command)
		if disabled[cmd] then
			return
		end
		if cmd.Toggle then
			setChecked(cmd, not checked[cmd])
		end
		cmd.Callback()
	end
	for _, list in { primary, secondary } do
		for _, cmd in list do
			if cmd.Accelerator then
				Shortcuts.bind(s, cmd.Accelerator, function()
					invoke(cmd)
				end, function()
					return not disabled[cmd] and UI.visibleIn(s.host, s.ctx.view)
				end)
			end
		end
	end
	local overflow: { Command } = {}
	local widths: { number } = {}
	local buttons: { TextButton } = {}
	for i, cmd in primary do
		local part = UI.commandButton(s, bar, "Cmd_" .. cmd.Title, cmd.Title, cmd.Icon, cmd.IconOnly, cmd)
		local btn = part.button
		parts[cmd] = part
		widths[i] = part.width
		s.owner:Give(btn.Activated:Connect(function()
			UI.dismiss(s.ctx)
			invoke(cmd)
		end))
		buttons[i] = btn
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
		moreBtn.Visible = fit < #primary or reserveMore > 0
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
		local x = 0
		for i, btn in buttons do
			local shown = i <= fit
			btn.Visible = shown
			if shown then
				btn.Position = UDim2.fromOffset(x, 0)
				x += widths[i] + 4
			end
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
			local off = disabled[cmd]
			row.Interactable = not off
			row.Selectable = not off
			local iconName = if checked[cmd] then "check" else cmd.Icon
			local hasIcon = iconName ~= nil and iconName ~= ""
			if hasIcon then
				UI.icon(pop, row, iconName, 10, 8, function(p)
					return if off then p.TextDisabled else p.TextPrimary
				end, 18)
			end
			local lbl = UI.label(pop, row, cmd.Title, false)
			lbl.Position = UDim2.fromOffset(if hasIcon then 38 else 12, 0)
			lbl.Size = UDim2.new(1, if hasIcon then -46 else -20, 1, 0)
			if off then
				UI.paint(pop, function(p)
					lbl.TextColor3 = p.TextDisabled
				end)
			end
			pop.owner:Give(row.Activated:Connect(function()
				pop.owner:Destroy()
				invoke(cmd)
			end))
		end
	end))
	s.owner:Give(bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(rebuild))
	rebuild()
	local function find(id: string): Command
		return assert(byId[id], "Unknown command " .. id)
	end
	return {
		SetEnabled = function(_, id, on)
			local cmd = find(id)
			if s.owner:IsDestroyed() or disabled[cmd] == not on then
				return
			end
			disabled[cmd] = not on
			local part = parts[cmd]
			if part then
				part.setEnabled(on)
			end
		end,
		IsEnabled = function(_, id)
			return not disabled[find(id)]
		end,
		SetChecked = function(_, id, on)
			if not s.owner:IsDestroyed() then
				setChecked(find(id), on)
			end
		end,
		IsChecked = function(_, id)
			return checked[find(id)]
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
local function flyout(parent: UI.Scope, o: FlyoutOptions): UI.Handle
	local primary = table.clone(o.Primary)
	local secondary = if o.Secondary then table.clone(o.Secondary) else {}
	assert(#primary > 0 or #secondary > 0, "CommandBarFlyout requires at least one command")
	local items: { Actions.MenuItem } = {}
	for _, commands in { primary, secondary } do
		for _, cmd in commands do
			table.insert(items, {
				Title = cmd.Title,
				Icon = cmd.Icon,
				Disabled = cmd.Disabled,
				Toggle = cmd.Toggle,
				Checked = cmd.Checked,
				Accelerator = cmd.Accelerator,
				Callback = cmd.Callback,
			})
		end
	end
	if #primary == 0 then
		return Actions.menuFlyout(parent, { Anchor = o.Anchor, Items = items })
	end
	local totalW = 12
	local widths: { number } = {}
	for i, cmd in primary do
		local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
		local w = if hasIcon then 36 else math.max(44, commandWidth(cmd))
		widths[i] = w
		totalW += w + 2
	end
	if #secondary > 0 then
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
	local buttons: { TextButton } = {}
	local x = 0
	for i, cmd in primary do
		local hasIcon = cmd.Icon ~= nil and cmd.Icon ~= ""
		local w = widths[i]
		local btn = UI.ghostButton(pop, pop.host, "FlyoutCmd_" .. cmd.Title, UDim2.fromOffset(w, 36))
		buttons[i] = btn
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
	-- Both states share one panel, so expanding never drops the primary commands,
	-- the original anchor or the handle that owns light-dismiss.
	local sep = UI.frame(pop, pop.host, "CommandDivider", UDim2.fromOffset(1, 20))
	sep.Position = UDim2.new(1, -42, 0, 8)
	sep.BackgroundTransparency = 0
	local rule = UI.frame(pop, pop.host, "OverflowDivider", UDim2.new(1, 0, 0, 1))
	rule.Position = UDim2.fromOffset(0, 42)
	rule.BackgroundTransparency = 0
	UI.paint(pop, function(p)
		sep.BackgroundColor3 = p.Divider
		rule.BackgroundColor3 = p.Divider
	end)
	local moreBtn = UI.ghostButton(pop, pop.host, "FlyoutMore", UDim2.fromOffset(36, 36))
	moreBtn.Position = UDim2.new(1, -36, 0, 0)
	UI.glyph(pop, moreBtn, "more", 9, 9, nil, 18)
	UI.tooltip(pop, moreBtn, "More commands")
	local list, rows = Actions.fillMenu(pop, items)
	local expanded = false
	local fit = -1
	local resize = pop.resizePopup :: (number, number) -> ()
	local function layout()
		local available = parent.ctx.view.AbsoluteSize / parent.ctx.scale() - Vector2.new(16, 16)
		local count, width = #primary, totalW
		if totalW > available.X then
			count, width = 0, 12 + 9 + 36
			for i, w in widths do
				if width + w + 2 > available.X then
					break
				end
				count = i
				width += w + 2
			end
		end
		-- Fall back to a scrollable menu when even the first command cannot fit.
		if available.Y < 94 and count < #items then
			count = 0
		end
		if fit ~= count then
			fit = count
			for i, btn in buttons do
				btn.Visible = i <= fit
			end
			for i, row in rows do
				row.Visible = i > fit
			end
			list.CanvasPosition = Vector2.zero
		end
		local hasMore = fit > 0 and fit < #items
		if not hasMore then
			expanded = false
		end
		moreBtn.Visible = hasMore
		sep.Visible = hasMore
		rule.Visible = expanded
		list.Visible = expanded or fit == 0
		local top = if fit == 0 then 0 else 48
		list.Position = UDim2.fromOffset(0, top)
		list.Size = UDim2.new(1, 0, 1, -top)
		if list.Visible then
			resize(if fit == 0 then 208 else math.max(width, 208), top + Actions.menuHeight(items, fit + 1))
		else
			resize(width, 48)
		end
	end
	pop.owner:Give(moreBtn.Activated:Connect(function()
		expanded = not expanded
		layout()
	end))
	pop.owner:Give(parent.ctx.view:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	layout()
	return {
		Destroy = function(_self: unknown)
			pop.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new, flyout = flyout })
