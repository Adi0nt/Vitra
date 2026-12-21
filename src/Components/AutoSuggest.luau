--!strict
local input = game:GetService("UserInputService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Layout = require(script.Parent.Parent.Core.WindowLayout)

export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Placeholder: string?,
	Default: string?,
	Suggestions: { string },
	Callback: ((string) -> ())?,
	QuerySubmitted: ((string) -> ())?,
}

export type Source = {
	Items: () -> { string },
	Default: string?,
	Callback: ((string) -> ())?,
	QuerySubmitted: ((string) -> ())?,
	-- Say so when nothing matches instead of closing the list.
	ShowEmpty: boolean?,
	-- Keep the list closed until the text is edited, for fields that open holding a value.
	OpenOnType: boolean?,
}

-- The suggestion list on its own, for any text field.
local function attach(s: UI.Scope, box: TextBox, shell: Frame, o: Source)
	local value = o.Default or ""
	box.Text = value

	-- Group panel and shadow under one overlay container so visibility toggles atomically.
	local overlay = UI.frame(s, s.ctx.view, "SuggestOverlay", UDim2.fromScale(1, 1))
	overlay.Visible = false
	overlay.ZIndex = 94
	local suggestionsPanel = UI.frame(s, overlay, "Suggestions", UDim2.fromOffset(220, 44))
	suggestionsPanel.ZIndex = 2
	local panelStroke = UI.surface(s, suggestionsPanel, Theme.Radius.Surface)
	UI.shadow(s, overlay, suggestionsPanel, Theme.Radius.Surface, 1)
	local scroll = UI.scroll(s, suggestionsPanel)
	scroll.Position = UDim2.fromOffset(6, 6)
	scroll.Size = UDim2.new(1, -12, 1, -12)
	UI.paint(s, function(p)
		UI.paintFlyout(p, suggestionsPanel, panelStroke)
	end)

	local openSig, setOpen = Flux.signal(false)
	local matchesSig, setMatches = Flux.signal({} :: { string })
	local rowOwner = s.owner:Fork()
	local hideToken: thread? = nil
	local suppressChange = false
	local function cancelHide()
		if hideToken then
			task.cancel(hideToken)
			hideToken = nil
		end
	end
	s.owner:Give(cancelHide)
	local function place()
		if not overlay.Visible then
			return
		end
		local f = s.ctx.scale()
		local hostSize = s.ctx.view.AbsoluteSize / f
		local pos = (shell.AbsolutePosition - s.ctx.view.AbsolutePosition) / f
		local w = math.max(160, math.round(shell.AbsoluteSize.X / f))
		local count = math.max(1, #matchesSig())
		local h = math.clamp(count * 38 + 8, 44, 196)
		local y = pos.Y + shell.AbsoluteSize.Y / f + 4
		if y + h > hostSize.Y - 8 and pos.Y - h - 4 >= 8 then
			y = pos.Y - h - 4
		end
		local x = math.clamp(pos.X, 8, math.max(8, hostSize.X - w - 8))
		y = math.clamp(y, 8, math.max(8, hostSize.Y - h - 8))
		suggestionsPanel.Size = Layout.pixels(Vector2.new(w, h), s.ctx.view.AbsoluteSize, f)
		suggestionsPanel.Position = Layout.pixels(Vector2.new(x, y), s.ctx.view.AbsoluteSize, f)
	end
	local function commit(text: string, submit: boolean)
		local changed = text ~= value
		value = text
		if changed and o.Callback then
			o.Callback(text)
		end
		if submit and o.QuerySubmitted then
			o.QuerySubmitted(text)
		end
	end
	local function pick(item: string)
		if not openSig() then
			return
		end
		cancelHide()
		setOpen(false)
		suppressChange = true
		box.Text = item
		suppressChange = false
		commit(item, true)
	end
	local function computeMatches(query: string): { string }
		local needle = string.lower(query)
		local list: { string } = {}
		for _, item in o.Items() do
			if needle == "" or string.find(string.lower(item), needle, 1, true) ~= nil then
				table.insert(list, item)
			end
		end
		return list
	end
	-- Arrow keys move a highlight while the text box keeps the keyboard.
	local plates: { Frame } = {}
	local highlighted = 0
	local function highlight(index: number)
		highlighted = index
		for i, plate in plates do
			plate.Visible = i == index
		end
		if index > 0 then
			local f = s.ctx.scale()
			local top, height = (index - 1) * 38 * f, scroll.AbsoluteSize.Y
			local y = scroll.CanvasPosition.Y
			if top < y or top + 34 * f > y + height then
				scroll.CanvasPosition = Vector2.new(0, math.max(0, if top < y then top else top + 34 * f - height))
			end
		end
	end
	local function rebuildRows(list: { string })
		rowOwner:Destroy()
		rowOwner = s.owner:Fork()
		table.clear(plates)
		highlighted = 0
		scroll.CanvasPosition = Vector2.zero
		local sub: UI.Scope = { owner = rowOwner, ctx = s.ctx, host = scroll }
		if #list == 0 then
			local empty = UI.label(sub, scroll, "No results found", true, "NoResults")
			empty.Size = UDim2.new(1, 0, 0, 34)
			UI.padText(sub, empty, 10, 10)
			return
		end
		for i, item in list do
			local row = UI.ghostButton(sub, scroll, "Suggest_" .. item, UDim2.new(1, 0, 0, 34))
			row.LayoutOrder = i
			local plate = UI.frame(sub, row, "Highlight", UDim2.fromScale(1, 1))
			UI.round(sub, plate, Theme.Radius.Control)
			plate.Visible = false
			UI.paint(sub, function(p)
				plate.BackgroundColor3 = p.SubtleFillHover
				plate.BackgroundTransparency = p.SubtleFillHoverTransparency
			end)
			plates[i] = plate
			local lbl = UI.label(sub, row, item, false)
			lbl.Position = UDim2.fromOffset(10, 0)
			lbl.Size = UDim2.new(1, -20, 1, 0)
			rowOwner:Give(row.MouseButton1Down:Connect(function()
				pick(item)
			end))
			rowOwner:Give(row.Activated:Connect(function()
				pick(item)
			end))
		end
	end
	Flux.effect(s.owner, function()
		local list = matchesSig()
		local vis = openSig() and (#list > 0 or (o.ShowEmpty == true and box.Text ~= ""))
		overlay.Visible = vis
		if vis then
			rebuildRows(list)
			place()
		end
	end)
	s.owner:Give(shell:GetPropertyChangedSignal("AbsolutePosition"):Connect(place))
	s.owner:Give(shell:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	s.owner:Give(s.ctx.view:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	s.owner:Give(box.Focused:Connect(function()
		cancelHide()
		if o.OpenOnType then
			return
		end
		setMatches(computeMatches(box.Text))
		setOpen(true)
	end))
	s.owner:Give(box:GetPropertyChangedSignal("Text"):Connect(function()
		if suppressChange then
			return
		end
		local text = box.Text
		commit(text, false)
		setMatches(computeMatches(text))
		if box:IsFocused() then
			setOpen(true)
		end
	end))
	s.owner:Give(box.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			cancelHide()
			local choice = matchesSig()[highlighted]
			if openSig() and choice then
				pick(choice)
				return
			end
			setOpen(false)
			commit(box.Text, true)
			return
		end
		cancelHide()
		hideToken = task.delay(0.12, function()
			hideToken = nil
			if not s.owner:IsDestroyed() and not box:IsFocused() then
				setOpen(false)
			end
		end)
	end))
	s.owner:Give(input.InputBegan:Connect(function(key)
		if not overlay.Visible then
			return
		end
		if key.KeyCode == Enum.KeyCode.Escape then
			cancelHide()
			setOpen(false)
		elseif key.KeyCode == Enum.KeyCode.Down or key.KeyCode == Enum.KeyCode.Up then
			local count = #matchesSig()
			if count > 0 and box:IsFocused() then
				local step = if key.KeyCode == Enum.KeyCode.Down then 1 else -1
				highlight(
					if highlighted == 0 then (if step > 0 then 1 else count) else (highlighted - 1 + step) % count + 1
				)
			end
		end
	end))
	return {
		GetValue = function(_: unknown)
			return value
		end,
		SetValue = function(_, text: string)
			suppressChange = true
			box.Text = text
			suppressChange = false
			commit(text, false)
		end,
		Refresh = function(_: unknown)
			setMatches(computeMatches(box.Text))
		end,
	}
end

local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local box, shell = UI.field(s, s.host, o.Placeholder or "Search...", 30, true)
	UI.trailing(s, shell)
	local icon = UI.glyph(s, shell, "search", 9, 10, function(p)
		return p.TextSecondary
	end, 14)
	icon.ZIndex = 2
	local items = table.clone(o.Suggestions)
	local list = attach(s, box, shell, {
		Items = function()
			return items
		end,
		Default = o.Default,
		Callback = o.Callback,
		QuerySubmitted = o.QuerySubmitted,
	})
	return {
		GetValue = list.GetValue,
		SetValue = list.SetValue,
		SetSuggestions = function(_, nextItems: { string })
			items = table.clone(nextItems)
			list:Refresh()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, attach = attach })
