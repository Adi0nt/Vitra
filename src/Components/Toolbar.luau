--!strict
-- A compact row of search boxes, dropdowns and commands for tool pages, where
-- one settings card per option would push the content off screen.
local Flux = require(script.Parent.Parent.Core.Flux)
local UI = require(script.Parent.Parent.Core.UI)
local Dropdown = require(script.Parent.Dropdown)

export type Kind = "Search" | "Input" | "Dropdown" | "Button" | "Toggle" | "Separator" | "Spacer"
export type Item = {
	Kind: Kind,
	Id: string?,
	Title: string?,
	Icon: string?,
	Tooltip: string?,
	Width: number?,
	MinWidth: number?,
	Fill: boolean?,
	Disabled: boolean?,
	Placeholder: string?,
	Text: string?,
	Values: { string }?,
	Checked: boolean?,
	IconOnly: boolean?,
	Style: ("Standard" | "Accent" | "Subtle")?,
	Changed: ((string) -> ())?,
	Submitted: ((string) -> ())?,
	Toggled: ((boolean) -> ())?,
	Callback: ((TextButton) -> ())?,
}
export type Options = { Items: { Item } }
export type Handle = {
	GetText: (unknown, string) -> string,
	SetText: (unknown, string, string) -> (),
	SetValues: (unknown, string, { string }) -> (),
	IsChecked: (unknown, string) -> boolean,
	SetChecked: (unknown, string, boolean) -> (),
	IsEnabled: (unknown, string) -> boolean,
	SetEnabled: (unknown, string, boolean) -> (),
	SetItemVisible: (unknown, string, boolean) -> (),
	Focus: (unknown, string) -> (),
	Destroy: (unknown) -> (),
}
type Entry = {
	item: Item,
	frame: Frame,
	width: number,
	grow: boolean,
	visible: boolean,
	getText: (() -> string)?,
	setText: ((string) -> ())?,
	setValues: (({ string }) -> ())?,
	isChecked: (() -> boolean)?,
	setChecked: ((boolean) -> ())?,
	isEnabled: (() -> boolean)?,
	setEnabled: ((boolean) -> ())?,
	focus: (() -> ())?,
}
local GAP, PAD = 8, 12

local function textBox(s: UI.Scope, entry: Entry, item: Item)
	local search = item.Kind == "Search"
	local iconName = item.Icon or (if search then "search" else "")
	local box, shell =
		UI.field(s, entry.frame, item.Placeholder or item.Title or "", if iconName ~= "" then 34 else 10, true)
	shell.Size = UDim2.fromScale(1, 1)
	box.Name = "ToolbarText"
	box.TextTruncate = Enum.TextTruncate.AtEnd
	local enabled, setEnabled = Flux.signal(item.Disabled ~= true)
	local icon = UI.icon(s, shell, iconName, 10, 9, function(p)
		return if enabled() then p.TextSecondary else p.TextDisabled
	end, 16)
	if icon then
		icon.ZIndex = 2
	end
	Flux.effect(s.owner, function()
		local on = enabled()
		box.TextEditable = on
		box.Interactable = on
		local p = s.ctx.palette()
		box.TextTransparency = if on or p.IsContrast then 0 else 0.5
		box.TextColor3 = if not on and p.IsContrast then p.TextDisabled else p.TextPrimary
	end)
	box.Text = item.Text or ""
	s.owner:Give(box:GetPropertyChangedSignal("Text"):Connect(function()
		if item.Changed then
			item.Changed(box.Text)
		end
	end))
	s.owner:Give(box.FocusLost:Connect(function(enter)
		if enter and item.Submitted then
			item.Submitted(box.Text)
		end
	end))
	if item.Tooltip then
		UI.tooltip(s, shell, item.Tooltip)
	end
	entry.getText = function()
		return box.Text
	end
	entry.setText = function(value)
		box.Text = value
	end
	entry.focus = function()
		box:CaptureFocus()
	end
	entry.isEnabled, entry.setEnabled = enabled, setEnabled
end

local function dropdown(s: UI.Scope, entry: Entry, item: Item)
	local values = item.Values or {}
	local options: Dropdown.Single = {
		Title = item.Title or "Choose",
		Values = values,
		Default = item.Text or values[1],
		Callback = item.Changed,
	}
	local field, button = Dropdown.new(s, options, entry.frame)
	local tip = item.Tooltip or item.Title
	if tip then
		UI.tooltip(s, entry.frame, tip)
	end
	entry.getText = function()
		local value = field:GetValue()
		return if type(value) == "string" then value else ""
	end
	entry.setText = function(value)
		field:SetValue(value)
	end
	entry.setValues = function(list)
		field:SetValues(list)
	end
	local enabled = item.Disabled ~= true
	button.Interactable = enabled
	entry.isEnabled = function()
		return enabled
	end
	entry.setEnabled = function(on)
		enabled = on
		button.Interactable = on
	end
end

local function filledButton(s: UI.Scope, entry: Entry, item: Item)
	local accent = item.Style == "Accent"
	local title = item.Title or ""
	local hasIcon = item.Icon ~= nil and item.Icon ~= ""
	local compact = hasIcon and item.IconOnly == true
	local left = if compact then 9 elseif hasIcon then 34 else 14
	local enabled, writeEnabled = Flux.signal(item.Disabled ~= true)
	local button = UI.button(s, entry.frame, if compact then "" else title, accent, left, if compact then 9 else 14)
	button.Name = title
	button.Size = UDim2.fromScale(1, 1)
	if hasIcon then
		button.TextXAlignment = Enum.TextXAlignment.Left
		-- UIPadding also offsets children, so place the icon back inside the gutter.
		UI.icon(s, button, item.Icon, if compact then 0 else 10 - left, 9, function(p)
			return if not enabled() then p.TextDisabled elseif accent then p.TextOnAccent else p.TextPrimary
		end, 16)
	end
	entry.width = item.Width or (if compact then 34 else UI.textWidth(title) + left + 16)
	button.Interactable = enabled()
	s.owner:Give(button.Activated:Connect(function()
		if item.Callback then
			item.Callback(button)
		end
	end))
	local tip = item.Tooltip or (if compact then title else nil)
	if tip then
		UI.tooltip(s, button, tip)
	end
	entry.isEnabled = enabled
	entry.setEnabled = function(on)
		writeEnabled(on)
		button.Interactable = on
		button.Selectable = on
	end
end

local function command(s: UI.Scope, entry: Entry, item: Item)
	local cmd =
		UI.commandButton(s, entry.frame, item.Title or "Command", item.Title or "", item.Icon, item.IconOnly, item)
	cmd.button.Size = UDim2.fromScale(1, 1)
	entry.width = item.Width or cmd.width
	entry.isEnabled, entry.setEnabled = cmd.isEnabled, cmd.setEnabled
	local function setChecked(on: boolean)
		if cmd.isChecked() ~= on then
			cmd.setChecked(on)
			if item.Toggled then
				item.Toggled(on)
			end
		end
	end
	if item.Kind == "Toggle" then
		entry.isChecked, entry.setChecked = cmd.isChecked, setChecked
	end
	s.owner:Give(cmd.button.Activated:Connect(function()
		if item.Kind == "Toggle" then
			setChecked(not cmd.isChecked())
		end
		if item.Callback then
			item.Callback(cmd.button)
		end
	end))
end

local function new(parent: UI.Scope, o: Options): Handle
	assert(#o.Items > 0, "Toolbar requires at least one item")
	local s = UI.row(parent, "Toolbar", 0)
	local entries: { Entry } = {}
	local byId: { [string]: Entry } = {}
	for _, item in o.Items do
		local frame = UI.frame(s, s.host, "ToolbarItem", UDim2.new())
		local sub: UI.Scope = UI.child(s, frame)
		local kind = item.Kind
		local entry: Entry = {
			item = item,
			frame = frame,
			width = item.Width or 0,
			grow = item.Fill == true or kind == "Spacer" or ((kind == "Search" or kind == "Input") and not item.Width),
			visible = true,
		}
		if kind == "Search" or kind == "Input" then
			entry.width = item.Width or item.MinWidth or 180
			textBox(sub, entry, item)
		elseif kind == "Dropdown" then
			local widest = 60
			for _, value in item.Values or {} do
				widest = math.max(widest, UI.textWidth(value))
			end
			entry.width = item.Width or math.max(item.MinWidth or 0, math.min(widest + 48, 220))
			dropdown(sub, entry, item)
		elseif kind == "Separator" then
			entry.width = 1
			local line = UI.frame(sub, frame, "Separator", UDim2.new(0, 1, 0, 20))
			line.AnchorPoint = Vector2.new(0, 0.5)
			line.Position = UDim2.fromScale(0, 0.5)
			line.BackgroundTransparency = 0
			UI.paint(sub, function(p)
				line.BackgroundColor3 = p.Divider
			end)
		elseif kind == "Button" and item.Style ~= "Subtle" then
			filledButton(sub, entry, item)
		elseif kind == "Button" or kind == "Toggle" then
			command(sub, entry, item)
		end
		table.insert(entries, entry)
		if item.Id then
			assert(not byId[item.Id], "Duplicate toolbar item " .. item.Id)
			byId[item.Id] = entry
		end
	end
	-- Fill each line from the left, then share its spare width between growing items.
	local function layout()
		local raw = s.host.AbsoluteSize.X / s.ctx.scale()
		local available = math.max(1, (if raw > 0 then raw else 600) - PAD * 2)
		local height = 34 + (if UI.isTouchOnly() then 6 else 0)
		local y = 10
		local line: { Entry } = {}
		local used = 0
		local function flush()
			local growing = 0
			for _, entry in line do
				growing += if entry.grow then 1 else 0
			end
			local spare = math.max(0, available - used)
			local x = PAD
			for i, entry in line do
				local width = math.min(entry.width, available)
				if entry.grow then
					local extra = math.floor(spare / growing)
					spare -= extra
					growing -= 1
					width += extra
				end
				entry.frame.Visible = entry.item.Kind ~= "Separator" or (i > 1 and i < #line)
				entry.frame.Position = UDim2.fromOffset(x, y)
				entry.frame.Size = UDim2.fromOffset(width, height)
				x += width + GAP
			end
			table.clear(line)
			used = 0
		end
		for _, entry in entries do
			if not entry.visible then
				entry.frame.Visible = false
				continue
			end
			local width = math.min(entry.width, available)
			if #line > 0 and used + GAP + width > available then
				flush()
				y += height + GAP
			end
			used += width + (if #line > 0 then GAP else 0)
			table.insert(line, entry)
		end
		flush()
		s.host.Size = UDim2.new(1, 0, 0, y + height + 10)
	end
	Flux.effect(s.owner, layout)
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout))
	local function find(id: string): Entry
		return assert(byId[id], "Unknown toolbar item " .. id)
	end
	local function live(): boolean
		return not s.owner:IsDestroyed()
	end
	return {
		GetText = function(_, id)
			local get = find(id).getText
			return if get then get() else ""
		end,
		SetText = function(_, id, value)
			local set = find(id).setText
			if set and live() then
				set(value)
			end
		end,
		SetValues = function(_, id, values)
			local set = find(id).setValues
			if set and live() then
				set(values)
			end
		end,
		IsChecked = function(_, id)
			local get = find(id).isChecked
			return get ~= nil and get()
		end,
		SetChecked = function(_, id, on)
			local set = find(id).setChecked
			if set and live() then
				set(on)
			end
		end,
		IsEnabled = function(_, id)
			local get = find(id).isEnabled
			return get == nil or get()
		end,
		SetEnabled = function(_, id, on)
			local entry = find(id)
			if entry.setEnabled and live() and (entry.isEnabled == nil or entry.isEnabled() ~= on) then
				entry.setEnabled(on)
			end
		end,
		SetItemVisible = function(_, id, visible)
			local entry = find(id)
			if live() and entry.visible ~= visible then
				entry.visible = visible
				layout()
			end
		end,
		Focus = function(_, id)
			local focus = find(id).focus
			if focus and live() then
				focus()
			end
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
