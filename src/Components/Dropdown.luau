--!strict
local textService = game:GetService("TextService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local AutoSuggest = require(script.Parent.AutoSuggest)
local create = Flux.create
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
	Placeholder: string?,
	Callback: ((string) -> ())?,
}
export type Multi = {
	Title: string,
	Icon: string?,
	Description: string?,
	Values: { string },
	Default: { string }?,
	Multi: true,
	Search: boolean?,
	Callback: (({ string }) -> ())?,
}
export type Options = Multi | Single
-- With a mount the button fills that frame instead of trailing a settings row.
local function new(parent: UI.Scope, o: Options, mount: Frame?)
	local s = if mount then UI.child(parent, mount) else UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local editable = o.Multi ~= true and (o :: any).Editable == true
	local b: TextButton
	-- What the list opens against: the button, or the whole field.
	local anchor: GuiObject
	local box: TextBox? = nil
	local arrow: Frame
	if editable then
		local field, shell = UI.field(s, s.host, (o :: any).Placeholder or "Choose or type", 10)
		box, anchor = field, shell
		if mount then
			shell.Size = UDim2.fromScale(1, 1)
		else
			UI.trailing(s, shell)
		end
		field.Size = UDim2.new(1, -31, 1, 0)
		b = UI.ghostButton(s, shell, "Choose", UDim2.fromOffset(28, 26))
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.new(1, -3, 0.5, 0)
		b.ZIndex = 2
		arrow = UI.glyph(s, b, "down", 6, 5, function(p)
			return p.TextSecondary
		end, 16)
	else
		b = UI.button(s, s.host, "Choose", false, 10, 30)
		anchor = b
		if mount then
			b.Size = UDim2.fromScale(1, 1)
		else
			UI.trailing(s, b)
		end
		b.TextXAlignment = Enum.TextXAlignment.Left
		arrow = UI.glyph(s, b, "down", 0, 0, function(p)
			return p.TextSecondary
		end, 16)
		arrow.AnchorPoint = Vector2.new(0, 0.5)
		arrow.Position = UDim2.new(1, 8, 0.5, 0)
	end
	local turn = UI.tween(s, arrow)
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
			b.Text = "Choose"
			return
		end
		local joined = table.concat(selected, ", ")
		if o.Multi and #selected > 1 then
			local avail = math.max(1, b.Size.X.Offset - 40)
			local measured = textService:GetTextSize(joined, b.TextSize, b.Font, Vector2.new(10000, 34))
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
		local listHeight = math.clamp(#items * 38 + 2, 40, 224)
		local pop = UI.popup(s, anchor, popWidth, 12 + offset + listHeight, { pad = 6 })
		if pop.owner:IsDestroyed() then
			return
		end
		turn({ Rotation = 180 }, Theme.Motion.Control)
		pop.owner:Give(function()
			turn({ Rotation = 0 }, Theme.Motion.Control)
		end)
		local scroll = UI.scroll(pop, pop.host)
		scroll.Position = UDim2.fromOffset(0, offset)
		scroll.Size = UDim2.new(1, 0, 1, -offset)
		type RowState = {
			button: TextButton,
			pill: Frame,
			check: Frame?,
			border: UIStroke?,
			label: TextLabel,
			selected: boolean,
			hover: boolean,
			down: boolean,
		}
		local rows: { RowState } = {}
		local filter, setFilter = Flux.signal("")
		local empty = UI.label(pop, scroll, "No matches", true)
		empty.Size = UDim2.new(1, 0, 0, 32)
		empty.TextXAlignment = Enum.TextXAlignment.Center
		local function paintRow(r: RowState, p: typeof(Theme.Dark))
			local active = r.selected or r.hover or r.down
			r.button.BackgroundColor3 = if r.down then p.SubtleFillPressed else p.SubtleFillHover
			r.button.BackgroundTransparency = if active
				then (if r.down
					then p.SubtleFillPressedTransparency
					elseif r.selected and r.hover then math.max(0.88, p.SubtleFillHoverTransparency - 0.03)
					else p.SubtleFillHoverTransparency)
				else 1
			r.label.TextColor3 = if r.down then p.TextSecondary else p.TextPrimary
			r.label.FontFace = if r.selected then Theme.Typography.MediumFace else Theme.Typography.BodyFace
			r.pill.BackgroundColor3 = if r.down then p.AccentFillPressed else p.AccentFillDefault
			if r.border and r.check then
				r.pill.BackgroundTransparency = if r.selected then 0 else 1
				r.border.Color = if r.selected then r.pill.BackgroundColor3 else p.StrokeStrong
				r.check.Visible = r.selected
			else
				r.pill.Visible = r.selected
			end
		end
		local function update()
			local selected, query = read(), filter()
			local p = s.ctx.palette()
			local found = false
			for i, r in rows do
				local item = items[i]
				r.selected = table.find(selected, item) ~= nil
				r.button.Visible = string.find(string.lower(item), query, 1, true) ~= nil
				paintRow(r, p)
				found = found or r.button.Visible
			end
			empty.Visible = not found
		end
		-- Single selection uses the navigation marker. Multi-select keeps a checkbox on every row.
		for i, item in items do
			local row = create(pop.owner, "TextButton", scroll, function(btn: TextButton)
				btn.Name = item
				btn.AutoButtonColor = false
				btn.Text = ""
				btn.BorderSizePixel = 0
				btn.BackgroundTransparency = 1
				btn.Size = UDim2.new(1, 0, 0, 34)
				btn.LayoutOrder = i
			end)
			UI.round(pop, row, Theme.Radius.Control)
			UI.focusRing(pop, row, Theme.Radius.Control)
			local pill = UI.frame(
				pop,
				row,
				if o.Multi then "CheckBox" else "Indicator",
				if o.Multi then UDim2.fromOffset(18, 18) else UDim2.fromOffset(3, 16)
			)
			pill.AnchorPoint = Vector2.new(0, 0.5)
			pill.Position = UDim2.new(0, if o.Multi then 10 else 0, 0.5, 0)
			pill.BackgroundTransparency = 0
			UI.round(pop, pill, if o.Multi then Theme.Radius.Control else "Pill")
			local label = UI.label(pop, row, item, false)
			local left = if o.Multi then 40 else 12
			label.Position = UDim2.fromOffset(left, 0)
			label.Size = UDim2.new(1, -left - 10, 1, 0)
			label.TextSize = Theme.Typography.BodySize
			local check, border = nil, nil
			if o.Multi then
				border = UI.hairline(pop.owner, pill, s.ctx.scale)
				check = UI.glyph(pop, pill, "checkFilled", 2, 2, function(p)
					return p.TextOnAccent
				end, 14)
			end
			local state: RowState = {
				button = row,
				pill = pill,
				check = check,
				border = border,
				label = label,
				selected = false,
				hover = false,
				down = false,
			}
			rows[i] = state
			if item == read()[1] then
				pop.initialSelection = row
			end
			pop.owner:Give(row.MouseEnter:Connect(function()
				state.hover = true
				paintRow(state, s.ctx.palette())
			end))
			pop.owner:Give(row.MouseLeave:Connect(function()
				state.hover, state.down = false, false
				paintRow(state, s.ctx.palette())
			end))
			pop.owner:Give(row.MouseButton1Down:Connect(function()
				state.down = true
				paintRow(state, s.ctx.palette())
			end))
			pop.owner:Give(row.MouseButton1Up:Connect(function()
				state.down = false
				paintRow(state, s.ctx.palette())
			end))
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
		if o.Search then
			local search, shell = UI.field(pop, pop.host, "Search", 30, true)
			shell.Size = UDim2.new(1, 0, 0, 32)
			local icon = UI.glyph(pop, shell, "search", 9, 9, function(p)
				return p.TextSecondary
			end, 14)
			icon.ZIndex = 2
			pop.owner:Give(search:GetPropertyChangedSignal("Text"):Connect(function()
				setFilter(string.lower(search.Text))
				scroll.CanvasPosition = Vector2.zero
			end))
		end
		Flux.effect(pop.owner, update)
	end))
	return {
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
	},
		b
end
return table.freeze({ new = new })
