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
		f.ScrollBarThickness = 3
		f.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
	end)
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
	local status = UI.label(s, body, "", true, "JsonStatus")
	status.LayoutOrder = 3
	UI.wrap(status)
	local actions = UI.frame(s, body, "JsonActions", UDim2.new(1, 0, 0, 34))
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
			actions.Size = UDim2.new(1, 0, 0, 34 * 3 + 12)
			for i, b in { format, revert, apply } do
				b.Size = UDim2.new(1, 0, 0, 34)
				b.Position = UDim2.fromOffset(0, (i - 1) * 40)
			end
		else
			actions.Size = UDim2.new(1, 0, 0, 34)
			for i, b in { format, revert, apply } do
				b.Size = UDim2.new(1 / 3, -4, 1, 0)
				b.Position = UDim2.new((i - 1) / 3, (i - 1) * 2, 0, 0)
			end
		end
	end
	layoutActions()
	s.owner:Give(actions:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutActions))
	local focused = false
	local lastMeasureText, lastMeasureW, lastMeasuredH = "", -1, 0
	local function viewHeight(): number
		local sc = s.ctx.scale()
		local rawH = if scroll.AbsoluteSize and scroll.AbsoluteSize.Y > 0 then scroll.AbsoluteSize.Y / sc else 0
		return if rawH > 0 then math.max(1, math.floor(rawH)) else math.max(1, editorH - 14)
	end
	local function wrapWidth(): number
		local sc = s.ctx.scale()
		local rawW = if scroll.AbsoluteSize and scroll.AbsoluteSize.X > 0 then scroll.AbsoluteSize.X / sc else 0
		-- Account for scrollbar clearance and UI.field's 10 + 10 horizontal text padding.
		return if rawW > 0 then math.max(40, math.floor(rawW) - 27) else 320
	end
	local function lineHeight(): number
		return math.max(15, math.ceil(textService:GetTextSize("Ag", box.TextSize, box.Font, Vector2.new(1000, 1000)).Y))
	end
	local function measureHeight(text: string, width: number): number
		local sample = if text == "" or text:sub(-1) == "\n" then text .. " " else text
		return math.ceil(textService:GetTextSize(sample, box.TextSize, box.Font, Vector2.new(width, 100000)).Y)
	end
	local function syncHeight()
		local w = wrapWidth()
		local text = box.Text
		if text ~= lastMeasureText or w ~= lastMeasureW then
			lastMeasureText = text
			lastMeasureW = w
			lastMeasuredH = measureHeight(text, w)
		end
		local contentH = math.max(viewHeight(), lastMeasuredH + 8)
		box.Size = UDim2.new(1, -4, 0, contentH)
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
		local lh = lineHeight()
		local bottom = if prefix == "" then lh else measureHeight(prefix, wrapWidth())
		local top = math.max(0, bottom - lh)
		local vh = viewHeight()
		local curY = scroll.CanvasPosition.Y
		local maxY = math.max(0, scroll.CanvasSize.Y.Offset - vh)
		if bottom + 4 > curY + vh then
			scroll.CanvasPosition = Vector2.new(0, math.clamp(bottom + 4 - vh, 0, maxY))
		elseif top < curY then
			scroll.CanvasPosition = Vector2.new(0, math.clamp(top, 0, maxY))
		end
	end
	local function update()
		syncHeight()
		local _, problem = JsonText.parse(box.Text)
		local dirty = box.Text ~= saved
		local p = s.ctx.palette()
		scroll.ScrollBarImageColor3 = p.StrokeStrong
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
		followCaret()
	end))
	s.owner:Give(box.FocusLost:Connect(function()
		focused = false
	end))
	s.owner:Give(box:GetPropertyChangedSignal("CursorPosition"):Connect(followCaret))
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
