--!strict
local Virtual = require(script.Parent.Parent.Core.VirtualWindow)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local textService = game:GetService("TextService")

export type Level = "Info" | "Warning" | "Error"
export type Entry = { Level: Level, Text: string, Time: string?, Count: number? }
export type Options = {
	Title: string?,
	Items: { Entry }?,
	Height: number?,
	EmptyText: string?,
	-- Copy receives the entries on show. Without it the command is left out, as with Cleared.
	Copy: (({ Entry }) -> ())?,
	Cleared: (() -> ())?,
}
export type Handle = {
	SetItems: (unknown, { Entry }) -> (),
	GetShown: (unknown) -> { Entry },
	SetLevelShown: (unknown, Level, boolean) -> (),
	IsLevelShown: (unknown, Level) -> boolean,
	SetPaused: (unknown, boolean) -> (),
	IsPaused: (unknown) -> boolean,
	Destroy: (unknown) -> (),
}

local LEVELS: { Level } = { "Error", "Warning", "Info" }
local NAMES: { [Level]: string } = { Error = "Errors", Warning = "Warnings", Info = "Messages" }
local ICONS: { [Level]: string } = { Error = "errorCircle", Warning = "warning", Info = "info" }
local BAR = 44
local INSET = 4
local LINE = 28
-- The code font at the size of WinUI's 12px caption.
local TEXT_SIZE = 14
local TEXT_LEFT = 34

local function levelColor(level: Level): (typeof(Theme.Dark)) -> Color3
	return function(p)
		return UI.toneColor(p, level)
	end
end

-- The time, after how often the message came in a row.
local function note(entry: Entry): string
	local count, time = entry.Count or 1, entry.Time or ""
	return if count > 1 then `×{count}  {time}` else time
end

local function new(parent: UI.Scope, o: Options): Handle
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "LogView", 0)
	local top = if hasTitle then 34 else 4
	local height = math.max(80, o.Height or 280)
	s.host.Size = UDim2.new(1, 0, 0, top + BAR + height + 12)
	if hasTitle then
		local title = UI.label(s, s.host, o.Title :: string, false)
		title.FontFace = Theme.Typography.SemiBoldFace
		title.Position = UDim2.fromOffset(16, 10)
		title.Size = UDim2.new(1, -32, 0, 20)
	end

	local items: { Entry } = if o.Items then table.clone(o.Items) else {}
	local shown: { Entry } = {}
	local waiting: { Entry }? = nil
	local visible: { [Level]: boolean } = { Error = true, Warning = true, Info = true }
	local paused = false
	local render: (newest: boolean?) -> ()

	-- Commands ---------------------------------------------------------------------------------

	local bar = UI.frame(s, s.host, "LogCommands", UDim2.new(1, -32, 0, 36))
	bar.Position = UDim2.fromOffset(16, top + 4)
	local right = 0
	local function command(title: string, icon: string, run: () -> ()): UI.CommandButton
		local part = UI.commandButton(s, bar, "Log" .. title, title, icon, true, {})
		part.button.AnchorPoint = Vector2.new(1, 0)
		part.button.Position = UDim2.new(1, -right, 0, 0)
		right += part.width + 4
		s.owner:Give(part.button.Activated:Connect(function()
			run()
		end))
		return part
	end
	local clear: UI.CommandButton? = nil
	local copy: UI.CommandButton? = nil
	if o.Cleared then
		local cleared = o.Cleared
		clear = command("Clear", "delete", function()
			items, waiting = {}, nil
			render(true)
			cleared()
		end)
	end
	if o.Copy then
		local copied = o.Copy
		copy = command("Copy", "copy", function()
			copied(table.clone(shown))
		end)
	end
	local pause: UI.CommandButton
	local function setPaused(on: boolean)
		if paused == on then
			return
		end
		paused = on
		pause.setChecked(on)
		if not on and waiting then
			items, waiting = waiting, nil
			render()
		end
	end
	pause = command("Pause", "pause", function()
		setPaused(not paused)
	end)

	-- Levels -------------------------------------------------------------------------------------

	type Filter = { button: TextButton, label: TextLabel, select: (boolean, boolean?) -> (), dim: (boolean) -> () }
	local filters: { [Level]: Filter } = {}
	for _, level in LEVELS do
		local on, setOn = Flux.signal(true)
		local button, select = UI.ghostButton(s, bar, "Show" .. NAMES[level], UDim2.fromOffset(60, 36))
		local color = levelColor(level)
		UI.icon(s, button, ICONS[level], 8, 10, function(p)
			return if on() then color(p) else p.TextTertiary
		end, 16)
		local label = UI.label(s, button, "", false)
		label.TextSize = Theme.Typography.CaptionSize
		label.Position = UDim2.fromOffset(30, 0)
		label.Size = UDim2.new(1, -30, 1, 0)
		UI.paint(s, function(p)
			label.TextColor3 = if on() then p.TextPrimary else p.TextSecondary
		end)
		UI.tooltip(s, button, function(): string
			return `{if visible[level] then "Hide" else "Show"} {string.lower(NAMES[level])}`
		end)
		filters[level] = { button = button, label = label, select = select, dim = setOn }
		select(true, true)
	end
	local counts: { [Level]: number } = { Error = 0, Warning = 0, Info = 0 }
	local function layoutFilters()
		local room = bar.AbsoluteSize.X / s.ctx.scale() - right
		local widths, total = {}, 0
		for _, level in LEVELS do
			widths[level] = 42 + UI.textWidth(`{NAMES[level]} {counts[level]}`, Theme.Typography.CaptionSize)
			total += widths[level] + 4
		end
		-- A narrow row keeps the icon and the number.
		local named = total <= room
		local x = 0
		for _, level in LEVELS do
			local filter = filters[level]
			local text = if named then `{NAMES[level]} {counts[level]}` else tostring(counts[level])
			local width = if named then widths[level] else 42 + UI.textWidth(text, Theme.Typography.CaptionSize)
			filter.label.Text = text
			filter.button.Size = UDim2.fromOffset(width, 36)
			filter.button.Position = UDim2.fromOffset(x, 0)
			x += width + 4
		end
	end
	local function setLevel(level: Level, on: boolean)
		if visible[level] == on then
			return
		end
		visible[level] = on
		filters[level].select(on)
		filters[level].dim(on)
		render(true)
	end
	for _, level in LEVELS do
		s.owner:Give(filters[level].button.Activated:Connect(function()
			setLevel(level, not visible[level])
		end))
	end

	-- Messages -----------------------------------------------------------------------------------

	local panel = UI.frame(s, s.host, "LogPanel", UDim2.new(1, -32, 0, height))
	panel.Position = UDim2.fromOffset(16, top + BAR)
	panel.BackgroundTransparency = 0
	UI.round(s, panel, Theme.Radius.Control)
	local stroke = UI.hairline(s.owner, panel, s.ctx.scale)
	UI.paint(s, function(p)
		panel.BackgroundColor3 = p.LayerFillAlt
		stroke.Color = p.CardStroke
	end)
	local clip = UI.frame(s, panel, "LogLines", UDim2.new(1, -2 * INSET, 1, -2 * INSET))
	clip.Position = UDim2.fromOffset(INSET, INSET)
	local empty = UI.label(s, panel, "", true, "LogEmpty")
	empty.TextXAlignment = Enum.TextXAlignment.Center
	empty.Size = UDim2.fromScale(1, 1)

	local function makeLine(sub: UI.Scope, frame: Frame): Virtual.Bind
		local level, setShownLevel = Flux.signal("Info" :: Level)
		local plate = UI.frame(sub, frame, "Line", UDim2.new(1, 0, 1, -2))
		UI.round(sub, plate, Theme.Radius.Control)
		local icons: { [Level]: GuiObject } = {}
		for _, name in LEVELS do
			icons[name] = UI.icon(sub, plate, ICONS[name], 10, 5, levelColor(name), 16) :: GuiObject
		end
		local text = UI.label(sub, plate, "", false, "LogText")
		text.Font = Enum.Font.Code
		text.TextSize = TEXT_SIZE
		text.TextWrapped = true
		text.TextTruncate = Enum.TextTruncate.None
		text.TextYAlignment = Enum.TextYAlignment.Top
		text.Position = UDim2.fromOffset(TEXT_LEFT, 6)
		local meta = UI.label(sub, plate, "", true, "LogNote")
		meta.AnchorPoint = Vector2.new(1, 0)
		meta.Position = UDim2.new(1, -8, 0, 3)
		meta.TextXAlignment = Enum.TextXAlignment.Right
		UI.paint(sub, function(p)
			local now = level()
			-- Only a problem gets a tint, so it stands out between the messages.
			plate.BackgroundTransparency = if now == "Info" then 1 else 0
			plate.BackgroundColor3 = if now == "Error" then p.StatusErrorFill else p.StatusWarningFill
			for name, icon in icons do
				icon.Visible = name == now
			end
		end)
		return function(index)
			local entry = shown[index]
			if not entry then
				return
			end
			setShownLevel(entry.Level)
			text.Text = entry.Text
			meta.Text = note(entry)
			local width = if meta.Text == "" then 0 else UI.textWidth(meta.Text, Theme.Typography.CaptionSize) + 8
			meta.Size = UDim2.fromOffset(width, 20)
			text.Size = UDim2.new(1, -TEXT_LEFT - 8 - width, 1, -8)
		end
	end
	local window = Virtual.new(s, clip, height - 2 * INSET, LINE, makeLine)
	local view = window.view

	-- Measuring is the slow part, so a message keeps its height until it or the width changes.
	local heights: { [string]: number } = {}
	local measuredWidth, revision = -1, -1
	local function viewWidth(): number
		return math.floor(view.AbsoluteSize.X / s.ctx.scale())
	end
	local function measure(): { number }
		local width = viewWidth()
		local now = if s.ctx.textRevision then s.ctx.textRevision() else 0
		if width ~= measuredWidth or now ~= revision then
			measuredWidth, revision = width, now
			table.clear(heights)
		end
		local kept: { [string]: number } = {}
		local offsets = { [0] = 0 }
		for i, entry in shown do
			local meta = note(entry)
			local reserve = if meta == "" then 0 else UI.textWidth(meta, Theme.Typography.CaptionSize) + 8
			local key = `{reserve}:{entry.Text}`
			local line = heights[key]
			if not line then
				local room = Vector2.new(math.max(1, width - TEXT_LEFT - 8 - reserve - 2), 100000)
				line = math.max(LINE, textService:GetTextSize(entry.Text, TEXT_SIZE, Enum.Font.Code, room).Y + 14)
			end
			kept[key] = line
			offsets[i] = offsets[i - 1] + math.ceil(line)
		end
		heights = kept
		return offsets
	end

	-- The view follows new messages until the player scrolls up, and again once they are back at the
	-- end or press the button.
	local following, lastY, lastExtent = true, 0, 0
	local newest = UI.button(s, panel, "Go to newest", false)
	newest.AnchorPoint = Vector2.new(0.5, 1)
	newest.Position = UDim2.new(0.5, 0, 1, -8)
	newest.Size = UDim2.fromOffset(UI.textWidth("Go to newest") + 24, UI.controlHeight())
	newest.ZIndex = 3
	newest.Visible = false
	local function follow(on: boolean)
		following = on
		newest.Visible = not on
	end
	local function toNewest()
		follow(true)
		window.scroll(#shown)
	end
	s.owner:Give(newest.Activated:Connect(toNewest))
	s.owner:Give(view:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		local y = view.CanvasPosition.Y
		if y + view.AbsoluteSize.Y >= view.AbsoluteCanvasSize.Y - 8 * s.ctx.scale() then
			follow(true)
		elseif y < lastY then
			follow(false)
		end
		lastY = y
	end))
	-- Roblox applies a taller canvas after the change, so the end can only be reached then.
	s.owner:Give(view:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		local extent = view.AbsoluteCanvasSize.Y
		if following and extent ~= lastExtent then
			window.scroll(#shown)
		end
		lastExtent = extent
	end))

	local function place()
		window.refresh(#shown, nil, false, false, measure())
		if following then
			window.scroll(#shown)
		end
	end
	function render(newestFirst: boolean?)
		if s.owner:IsDestroyed() then
			return
		end
		shown = {}
		table.clear(counts)
		for _, level in LEVELS do
			counts[level] = 0
		end
		for _, entry in items do
			counts[entry.Level] += 1
			if visible[entry.Level] then
				table.insert(shown, entry)
			end
		end
		layoutFilters()
		if newestFirst or #shown == 0 then
			follow(true)
		end
		empty.Visible = #shown == 0
		empty.Text = if #items > 0 then "Every message is hidden" else o.EmptyText or "No messages"
		for _, part in { clear, copy } do
			part.setEnabled(#(if part == clear then items else shown) > 0)
		end
		place()
	end
	render()
	s.owner:Give(bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutFilters))
	s.owner:Give(view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if viewWidth() ~= measuredWidth then
			place()
		end
	end))

	return {
		SetItems = function(_, nextItems)
			if s.owner:IsDestroyed() then
				return
			elseif paused then
				waiting = table.clone(nextItems)
				return
			end
			items = table.clone(nextItems)
			render()
		end,
		GetShown = function(_)
			return table.clone(shown)
		end,
		SetLevelShown = function(_, level, on)
			assert(NAMES[level], "Unknown level")
			if not s.owner:IsDestroyed() then
				setLevel(level, on)
			end
		end,
		IsLevelShown = function(_, level)
			return visible[level]
		end,
		SetPaused = function(_, on)
			if not s.owner:IsDestroyed() then
				setPaused(on)
			end
		end,
		IsPaused = function(_)
			return paused
		end,
		Destroy = function(_)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
