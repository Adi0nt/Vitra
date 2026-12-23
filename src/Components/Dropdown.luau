--!strict
local textService = game:GetService("TextService")
local Flux = require(script.Parent.Parent.Core.Flux)
local UI = require(script.Parent.Parent.Core.UI)
local AutoSuggest = require(script.Parent.AutoSuggest)
local Toggle = require(script.Parent.Toggle)
export type Single = {
	Title: string,
	Icon: string?,
	Description: string?,
	Values: { string },
	Default: string?,
	Multi: false?,
	Search: boolean?,
	-- The value can be typed. Text that matches no entry is kept as written.
	Editable: boolean?,
	-- Shown while nothing is chosen.
	Placeholder: string?,
	Callback: ((string) -> ())?,
	-- Puts a switch beside the list, for a feature with one choice to make.
	Switch: Toggle.SwitchOptions?,
}
export type Multi = {
	Title: string,
	Icon: string?,
	Description: string?,
	Values: { string },
	Default: { string }?,
	Multi: true,
	Search: boolean?,
	Placeholder: string?,
	Callback: (({ string }) -> ())?,
	Switch: Toggle.SwitchOptions?,
}
export type Options = Multi | Single
-- With a mount the button fills that frame instead of trailing a settings row.
local function new(parent: UI.Scope, o: Options, mount: Frame?)
	local options: Toggle.SwitchOptions? = if mount then nil else o.Switch
	local beside = if options then Toggle.room else nil
	local s = if mount
		then UI.child(parent, mount)
		else UI.row(parent, o.Title, 60, o.Icon, o.Description, nil, nil, nil, beside)
	local control = if options then Toggle.beside(s, options) else nil
	local editable = o.Multi ~= true and (o :: any).Editable == true
	local b: TextButton
	-- What the list opens against: the button, or the whole field.
	local anchor: GuiObject
	local box: TextBox? = nil
	local arrow: Frame
	if editable then
		local field, shell = UI.field(s, s.host, (o :: any).Placeholder or "Choose or type")
		box, anchor = field, shell
		if mount then
			shell.Size = UDim2.fromScale(1, 1)
		else
			UI.trailing(s, shell, nil, nil, beside)
		end
		field.Size = UDim2.new(1, -36, 1, 0)
		b = UI.ghostButton(s, shell, "Choose", UDim2.fromOffset(30, 24))
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.new(1, -4, 0.5, 0)
		b.ZIndex = 2
		arrow = UI.glyph(s, b, "down", 9, 6, function(p)
			return p.TextSecondary
		end, 12)
	else
		b = UI.button(s, s.host, "Choose", false, 12, 38, nil, nil, if control then control.read else nil)
		anchor = b
		if mount then
			b.Size = UDim2.fromScale(1, 1)
		else
			UI.trailing(s, b, nil, nil, beside)
		end
		b.TextXAlignment = Enum.TextXAlignment.Left
		arrow = UI.glyph(s, b, "down", 0, 0, function(p)
			return p.TextSecondary
		end, 12)
		arrow.AnchorPoint = Vector2.new(0, 0.5)
		arrow.Position = UDim2.new(1, 12, 0.5, 0)
	end
	UI.pressChevron(s, b, arrow)
	local items = table.clone(o.Values)
	local suggestions: any = nil
	local read, write = Flux.signal({} :: { string })
	local function updateButtonText()
		local selected = read()
		if editable then
			if suggestions then
				suggestions:SetValue(selected[1] or "")
			end
			return
		end
		if #selected == 0 then
			b.Text = o.Placeholder or "Choose"
			return
		end
		local joined = table.concat(selected, ", ")
		if o.Multi and #selected > 1 then
			local avail = math.max(1, b.Size.X.Offset - 50)
			local measured = textService:GetTextSize(joined, b.TextSize, b.Font, Vector2.new(10000, 32))
			if measured.X > avail then
				b.Text = string.format("%d selected", #selected)
				return
			end
		end
		b.Text = joined
	end
	Flux.effect(s.owner, updateButtonText)
	if o.Multi then
		s.owner:Give(b:GetPropertyChangedSignal("Size"):Connect(updateButtonText))
	end
	local function apply(v: string | { string }, silent: boolean?)
		local nextValues: { string } = {}
		local values = if type(v) == "string" then { v } else v
		for _, item in values do
			if (table.find(items, item) or (editable and item ~= "")) and not table.find(nextValues, item) then
				table.insert(nextValues, item)
				if not o.Multi then
					break
				end
			end
		end
		if not o.Multi and #nextValues == 0 and not silent then
			return
		end
		local selected = read()
		local same = #nextValues == #selected
		for i, item in nextValues do
			if selected[i] ~= item then
				same = false
			end
		end
		if not same then
			write(nextValues)
		end
		if not silent and not same then
			if o.Multi == true then
				if o.Callback then
					o.Callback(table.clone(nextValues))
				end
			else
				if o.Callback then
					o.Callback(nextValues[1])
				end
			end
		end
	end
	apply(o.Default or {}, true)
	if box then
		local field = box
		local pending: thread? = nil
		local function cancel()
			if pending then
				task.cancel(pending)
				pending = nil
			end
		end
		s.owner:Give(cancel)
		local function submit(text: string)
			cancel()
			local typed = string.match(text, "^%s*(.-)%s*$") or ""
			for _, item in items do
				if string.lower(item) == string.lower(typed) then
					typed = item
					break
				end
			end
			if typed ~= "" then
				apply(typed)
			end
			-- Put back the current value after blank input or different capitals.
			suggestions:SetValue(read()[1] or "")
		end
		suggestions = AutoSuggest.attach(s, field, anchor :: Frame, {
			Items = function()
				return items
			end,
			Default = read()[1],
			OpenOnType = true,
			QuerySubmitted = submit,
		})
		s.owner:Give(field.Focused:Connect(cancel))
		s.owner:Give(field.FocusLost:Connect(function(enter)
			if enter then
				return
			end
			cancel()
			-- A click on a suggestion takes focus first, so give it a moment to land.
			pending = task.delay(0.15, function()
				pending = nil
				if not s.owner:IsDestroyed() and not field:IsFocused() then
					submit(field.Text)
				end
			end)
		end))
	end
	s.owner:Give(b.Activated:Connect(function()
		local offset = if o.Search then 40 else 0
		local popWidth = math.max(180, math.round(anchor.AbsoluteSize.X / s.ctx.scale()))
		-- Rows are 32px with a 4px gap, up to WinUI's 504px list.
		local listHeight = math.clamp(#items * 36 - 4, 32, 494)
		-- WinUI opens the list over the box with the current item on top of it. Lists with several
		-- choices or their own field open below, so the box stays readable.
		local current = table.find(items, read()[1] or "")
		local content = #items * 36 - 4
		local middle = ((current or 1) - 1) * 36 + 16
		local scrolled = math.clamp(middle - listHeight / 2, 0, math.max(0, content - listHeight))
		local pop = UI.popup(s, anchor, popWidth, 10 + offset + listHeight, {
			pad = 5,
			cover = if o.Multi or o.Search or editable then nil else 5 + middle - scrolled,
		})
		if pop.owner:IsDestroyed() then
			return
		end
		local scroll = UI.scroll(pop, pop.host)
		scroll.Position = UDim2.fromOffset(0, offset)
		scroll.Size = UDim2.new(1, 0, 1, -offset)
		local rows: { TextButton } = {}
		local filter, setFilter = Flux.signal("")
		local empty = UI.label(pop, scroll, "No matches", true)
		empty.Size = UDim2.new(1, 0, 0, 32)
		empty.TextXAlignment = Enum.TextXAlignment.Center
		local function update()
			local query = filter()
			local found = false
			for i, row in rows do
				row.Visible = string.find(string.lower(items[i]), query, 1, true) ~= nil
				found = found or row.Visible
			end
			empty.Visible = not found
		end
		-- Single selection uses the navigation marker. Multi-select keeps a checkbox on every row.
		for i, item in items do
			local row, select = UI.ghostButton(pop, scroll, item, UDim2.new(1, 0, 0, 32))
			row.LayoutOrder = i
			rows[i] = row
			local hover, down = UI.pointer(pop, row)
			local function chosen(): boolean
				return table.find(read(), item) ~= nil
			end
			local mark: ((boolean, boolean, boolean) -> ())? = nil
			if o.Multi then
				local check = UI.checkBox(pop, row, "CheckBox", 3, chosen, hover, down)
				check.AnchorPoint = Vector2.new(0, 0.5)
				check.Position = UDim2.new(0, 9, 0.5, 0)
			else
				mark = UI.rowSelection(pop, row, select)
			end
			local label = UI.label(pop, row, item, false)
			local left = if o.Multi then 40 else 12
			label.Position = UDim2.fromOffset(left, 0)
			label.Size = UDim2.new(1, -left - 10, 1, 0)
			UI.paint(pop, function(p)
				label.TextColor3 = if down() then p.TextSecondary else p.TextPrimary
				if mark then
					mark(chosen(), false, true)
				else
					select(chosen(), true)
				end
			end)
			if item == read()[1] then
				pop.initialSelection = row
			end
			pop.owner:Give(row.Activated:Connect(function()
				if o.Multi then
					local values = table.clone(read())
					local index = table.find(values, item)
					if index then
						table.remove(values, index)
					else
						table.insert(values, item)
					end
					apply(values)
				else
					pop.owner:Destroy()
					apply(item)
				end
			end))
		end
		-- Open a long list at its current value.
		if current and content > listHeight then
			local revealed = false
			pop.owner:Give(scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
				if not revealed and scroll.AbsoluteCanvasSize.Y > scroll.AbsoluteSize.Y then
					revealed = true
					scroll.CanvasPosition = Vector2.new(0, scrolled * s.ctx.scale())
				end
			end))
		end
		if o.Search then
			local search = UI.field(pop, pop.host, "Search", nil, true, nil, "search")
			pop.owner:Give(search:GetPropertyChangedSignal("Text"):Connect(function()
				setFilter(string.lower(search.Text))
				scroll.CanvasPosition = Vector2.zero
			end))
		end
		Flux.effect(pop.owner, update)
	end))
	return Toggle.withSwitch({
		SetValue = function(_, v: string | { string })
			apply(v)
		end,
		GetValue = function(_self: unknown)
			return if o.Multi then table.clone(read()) else read()[1]
		end,
		SetValues = function(_, nextValues: { string }, preserveSelection: boolean?)
			if s.owner:IsDestroyed() then
				return
			end
			if s.ctx.popupAnchor == anchor then
				UI.dismiss(s.ctx)
			end
			items = table.clone(nextValues)
			local prev = read()
			local filtered: { string } = {}
			if preserveSelection ~= false then
				for _, item in prev do
					if (editable or table.find(items, item)) and not table.find(filtered, item) then
						table.insert(filtered, item)
					end
				end
			end
			local same = #filtered == #prev
			if same then
				for i, item in filtered do
					if prev[i] ~= item then
						same = false
						break
					end
				end
			end
			if not same then
				write(filtered)
				if o.Multi == true then
					if o.Callback then
						o.Callback(table.clone(filtered))
					end
				elseif o.Callback then
					o.Callback(filtered[1])
				end
			end
		end,
		GetValues = function(_self: unknown): { string }
			return table.clone(items)
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}, control),
		b
end
return table.freeze({ new = new })
