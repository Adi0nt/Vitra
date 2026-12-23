--!strict
local textService = game:GetService("TextService")
local Core = script.Parent.Parent.Core
local Flux = require(Core.Flux)
local JsonText = require(Core.JsonText)
local Theme = require(Core.Theme)
local UI = require(Core.UI)

export type Options = {
	Title: string,
	Description: string?,
	Default: string?,
	Height: number?,
	Callback: ((string) -> ())?,
}

local function new(parent: UI.Scope, o: Options)
	local saved = o.Default or "{}"
	local valid, message = JsonText.parse(saved)
	assert(valid, message)
	local s = UI.row(parent, o.Title, 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local body = UI.frame(s, s.host, "JsonEditor", UDim2.new(1, -32, 0, 0))
	body.Position = UDim2.fromOffset(16, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, body, 8)
	Flux.create(s.owner, "UIPadding", body, function(p: UIPadding)
		p.PaddingTop = UDim.new(0, 12)
		p.PaddingBottom = UDim.new(0, 12)
	end)
	local title = UI.label(s, body, o.Title, false, "JsonTitle")
	title.FontFace = Theme.Typography.SemiBoldFace
	UI.wrap(title)
	if o.Description and o.Description ~= "" then
		local desc = UI.label(s, body, o.Description, true)
		desc.LayoutOrder = 1
		UI.wrap(desc)
	end
	local box, shell = UI.field(s, body, "Enter JSON")
	shell.LayoutOrder = 2
	local editorH = math.max(96, o.Height or 168)
	shell.Size = UDim2.new(1, 0, 0, editorH)
	local scroll = Flux.create(s.owner, "ScrollingFrame", shell, function(f: ScrollingFrame)
		f.Name = "JsonScroll"
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Position = UDim2.fromOffset(0, 7)
		f.Size = UDim2.new(1, -4, 1, -14)
		f.CanvasSize = UDim2.new()
		f.AutomaticCanvasSize = Enum.AutomaticSize.None
		f.ScrollingDirection = Enum.ScrollingDirection.Y
	end)
	UI.adaptiveScroll(s, scroll, 3)
	box.Parent = scroll
	box.MultiLine = true
	box.Font = Enum.Font.Code
	box.TextSize = 15
	box.TextYAlignment = Enum.TextYAlignment.Top
	box.TextWrapped = true
	box.ClipsDescendants = false
	box.AutomaticSize = Enum.AutomaticSize.None
	box.Size = UDim2.new(1, -4, 0, editorH - 14)
	box.Text = saved
	-- Roblox hides the caret and selection along with a TextBox's text. While editing, the text
	-- stays visible under a copy in the fill color, and the colored copy goes on top of that.
	local function layer(name: string, order: number): TextLabel
		local label = UI.label(s, scroll, "", false, name)
		label.Active = false
		label.ZIndex = order
		label.RichText = true
		label.Font = box.Font
		label.TextSize = box.TextSize
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.TextTruncate = Enum.TextTruncate.None
		label.TextWrapped = true
		label.Size = box.Size
		-- UI.field's text padding.
		UI.padText(s, label, 11, 7)
		return label
	end
	local mask = layer("JsonMask", 2)
	local colored = layer("JsonColors", 3)
	local status = UI.label(s, body, "", true, "JsonStatus")
	status.LayoutOrder = 3
	UI.wrap(status)
	local actions = UI.frame(s, body, "JsonActions", UDim2.new(1, 0, 0, 32))
	actions.LayoutOrder = 4
	local function button(text: string, index: number): TextButton
		local b = UI.button(s, actions, "Json" .. text, index == 2, 2, 2)
		b.Text = text
		b.Size = UDim2.new(1 / 3, -4, 1, 0)
		b.Position = UDim2.new(index / 3, index * 2, 0, 0)
		return b
	end
	local format = button("Format", 0)
	local revert = button("Revert", 1)
	local apply = button("Apply", 2)
	local function layoutActions()
		local rawW = if actions.AbsoluteSize then actions.AbsoluteSize.X / s.ctx.scale() else 0
		local stacked = rawW > 0 and rawW < 220
		if stacked then
			actions.Size = UDim2.new(1, 0, 0, 32 * 3 + 16)
			for i, b in { format, revert, apply } do
				b.Size = UDim2.new(1, 0, 0, 32)
				b.Position = UDim2.fromOffset(0, (i - 1) * 40)
			end
		else
			actions.Size = UDim2.new(1, 0, 0, 32)
			for i, b in { format, revert, apply } do
				b.Size = UDim2.new(1 / 3, -4, 1, 0)
				b.Position = UDim2.new((i - 1) / 3, (i - 1) * 2, 0, 0)
			end
		end
	end
	layoutActions()
	s.owner:Give(actions:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutActions))
	local focused = false
	local lastMeasureText, lastMeasureW, lastFontSize, lastMeasuredH = "", -1, 0, 0
	-- TextBox rasterizes the scaled Code font at an integer pixel size. Measuring
	-- unscaled lines and multiplying the result accumulates drift on long drafts.
	local function fontSize(): number
		return math.max(1, math.floor(box.TextSize * s.ctx.scale()))
	end
	local function viewHeight(): number
		return if scroll.AbsoluteSize.Y > 0 then scroll.AbsoluteSize.Y else (editorH - 14) * s.ctx.scale()
	end
	local function wrapWidth(): number
		local sc = s.ctx.scale()
		-- Box inset (4) and UI.field's 11 and 7px text paddings.
		return if scroll.AbsoluteSize.X > 0 then math.max(1, math.floor(scroll.AbsoluteSize.X - 22 * sc)) else 320 * sc
	end
	local function measureHeight(text: string, width: number): number
		local sample = if text == "" or text:sub(-1) == "\n" then text .. " " else text
		return math.ceil(textService:GetTextSize(sample, fontSize(), box.Font, Vector2.new(width, 100000)).Y)
	end
	local function syncHeight()
		local w = wrapWidth()
		local text = box.Text
		if text ~= lastMeasureText or w ~= lastMeasureW or fontSize() ~= lastFontSize then
			lastMeasureText = text
			lastMeasureW = w
			lastFontSize = fontSize()
			lastMeasuredH = measureHeight(text, w)
		end
		local scale = s.ctx.scale()
		local contentH = math.ceil(math.max(viewHeight(), lastMeasuredH + 8 * scale) / scale)
		box.Size = UDim2.new(1, -4, 0, contentH)
		mask.Size = box.Size
		colored.Size = box.Size
		scroll.CanvasSize = UDim2.fromOffset(0, contentH)
	end
	local function followCaret()
		if not focused then
			return
		end
		local cursor = box.CursorPosition
		if not cursor or cursor < 1 then
			return
		end
		local prefix = box.Text:sub(1, cursor - 1)
		local lh = fontSize()
		local bottom = if prefix == "" then lh else measureHeight(prefix, wrapWidth())
		local top = math.max(0, bottom - lh)
		local vh = viewHeight()
		local scale = s.ctx.scale()
		local curY = scroll.CanvasPosition.Y
		local maxY = math.max(0, scroll.CanvasSize.Y.Offset * scale - vh)
		if bottom + 4 * scale > curY + vh then
			scroll.CanvasPosition = Vector2.new(0, math.clamp(bottom + 4 * scale - vh, 0, maxY))
		elseif top < curY then
			scroll.CanvasPosition = Vector2.new(0, math.clamp(top, 0, maxY))
		end
	end
	-- Drafts this long go without colors. Rich text would outgrow what a label can hold.
	local COLOR_LIMIT = 16000
	local function highlight()
		local p = UI.palette(s)
		local text = box.Text
		local usable = text ~= "" and #text <= COLOR_LIMIT and UI.isEnabled(s)
		mask.Visible = usable and focused
		colored.Visible = usable
		box.TextTransparency = if usable and not focused then 1 else 0
		if not usable then
			return
		end
		local colors = Theme.syntax(p)
		local first, last = box.CursorPosition or -1, box.SelectionStart or -1
		if not focused or first < 1 or last < 1 then
			first, last = 0, 0
		elseif first > last then
			first, last = last, first
		end
		colored.TextColor3 = p.TextPrimary
		colored.Text = JsonText.rich(text, {
			Key = "#" .. colors.Key:ToHex(),
			String = "#" .. colors.String:ToHex(),
			Number = "#" .. colors.Number:ToHex(),
			Keyword = "#" .. colors.Keyword:ToHex(),
		}, first, last)
		if focused then
			mask.TextColor3 = p.ControlFillFocused
			mask.Text = JsonText.rich(text, nil, first, last)
		end
	end
	local function update()
		syncHeight()
		highlight()
		local _, problem = JsonText.parse(box.Text)
		local dirty = box.Text ~= saved
		local p = UI.palette(s)
		status.Text = problem or (if dirty then "Valid JSON · Unapplied changes" else "Valid JSON")
		status.TextColor3 = if problem then p.StatusError else p.TextSecondary
		format.Interactable = problem == nil
		revert.Interactable = dirty
		apply.Interactable = dirty and problem == nil
		followCaret()
	end
	UI.paint(s, update)
	s.owner:Give(scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		syncHeight()
		followCaret()
	end))
	s.owner:Give(box.Focused:Connect(function()
		focused = true
		highlight()
		followCaret()
	end))
	s.owner:Give(box.FocusLost:Connect(function()
		focused = false
		highlight()
	end))
	-- Only a selection changes the colored text, so moving the caret alone does not rebuild it.
	local selecting = false
	local function selectionChanged()
		local now = focused and (box.SelectionStart or -1) > 0 and box.SelectionStart ~= box.CursorPosition
		if now or selecting then
			selecting = now
			highlight()
		end
	end
	s.owner:Give(box:GetPropertyChangedSignal("SelectionStart"):Connect(selectionChanged))
	s.owner:Give(box:GetPropertyChangedSignal("CursorPosition"):Connect(function()
		selectionChanged()
		followCaret()
	end))
	s.owner:Give(box:GetPropertyChangedSignal("Text"):Connect(update))
	local function draft(text: string)
		box.Text = text
		scroll.CanvasPosition = Vector2.zero
		update()
	end
	local function commit(text: string): (boolean, string?)
		local _, problem = JsonText.parse(text)
		if problem then return false, problem end
		local changed = saved ~= text
		saved = text
		draft(text)
		if changed and o.Callback then o.Callback(text) end
		return true, nil
	end
	local function pretty(): (boolean, string?)
		local formatted, problem = JsonText.parse(box.Text, true)
		if not formatted then return false, problem end
		draft(formatted)
		return true, nil
	end
	s.owner:Give(format.Activated:Connect(function() pretty() end))
	s.owner:Give(revert.Activated:Connect(function() draft(saved) end))
	s.owner:Give(apply.Activated:Connect(function() commit(box.Text) end))
	return {
		GetValue = function(_: unknown) return saved end,
		SetValue = function(_: unknown, text: string) return commit(text) end,
		GetDraft = function(_: unknown) return box.Text end,
		SetDraft = function(_: unknown, text: string) draft(text) end,
		Validate = function(_: unknown)
			local result, reason = JsonText.parse(box.Text)
			return result ~= nil, reason
		end,
		Format = function(_: unknown) return pretty() end,
		Apply = function(_: unknown) return commit(box.Text) end,
		Revert = function(_: unknown) draft(saved) end,
		Destroy = function(_: unknown) s.owner:Destroy() end,
	}
end
return table.freeze({ new = new })
