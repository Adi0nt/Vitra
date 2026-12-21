--!strict
-- The WinUI title bar search box: page titles plus any extra suggestions.
local input = game:GetService("UserInputService")
local textService = game:GetService("TextService")
local AutoSuggest = require(script.Parent.AutoSuggest)
local Tab = require(script.Parent.Tab)
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Layout = require(script.Parent.Parent.Core.WindowLayout)

export type Options = {
	Placeholder: string?,
	Suggestions: { string }?,
	Callback: ((string) -> ())?,
	QuerySubmitted: ((string) -> ())?,
}
export type Config = {
	header: Frame,
	drag: Frame,
	options: Options,
	pages: () -> { Tab.Page },
	onNavigate: () -> (),
	title: TextLabel,
	-- Caption color, which follows an accent title bar.
	ink: (typeof(Theme.Dark)) -> Color3,
	inset: number,
	-- Where the title starts, after the back and pane buttons.
	leading: number,
	-- Width taken by the caption buttons on the right.
	captions: number,
	-- Lets another region drag and maximize the window.
	capture: (Frame) -> (),
}
export type Handle = { layout: (number) -> () }

local MAX_WIDTH = 360
local MIN_WIDTH = 160
local HEIGHT = 32

local function new(parent: UI.Scope, config: Config): Handle
	local s = UI.child(parent, config.header)
	local options = config.options
	local box, shell = UI.field(s, config.header, options.Placeholder or "Search", 32, true)
	shell.Name = "TitleSearch"
	box.Name = "TitleSearchInput"
	local icon = UI.glyph(s, shell, "search", 10, 9, function(p)
		return p.TextSecondary
	end, 14)
	icon.ZIndex = 2
	local toggle = UI.ghostButton(s, config.header, "TitleSearchButton", UDim2.fromOffset(40, 36))
	UI.glyph(s, toggle, "search", 12, 10, config.ink, 16)
	UI.tooltip(s, toggle, "Search")
	local rest = UI.frame(s, config.header, "DragRegionEnd", UDim2.new())
	rest.Active = true
	config.capture(rest)

	-- Pages that share a title are told apart by their group.
	local function entries(): ({ string }, { [string]: Tab.Tab })
		local labels: { string } = {}
		local targets: { [string]: Tab.Tab } = {}
		for _, page in config.pages() do
			local label = page.Title
			if targets[label] and page.Group then
				label = page.Group .. " › " .. label
			end
			if not targets[label] then
				targets[label] = page.Tab
				table.insert(labels, label)
			end
		end
		for _, extra in options.Suggestions or {} do
			if not table.find(labels, extra) then
				table.insert(labels, extra)
			end
		end
		return labels, targets
	end
	-- Open the page named by the query, or the first page containing it.
	local function navigate(text: string)
		local needle = string.lower(string.match(text, "^%s*(.-)%s*$") or "")
		if needle == "" then
			return
		end
		local labels, targets = entries()
		local found: string? = nil
		for _, label in labels do
			local lower = string.lower(label)
			if lower == needle then
				found = label
				break
			elseif not found and targets[label] and string.find(lower, needle, 1, true) then
				found = label
			end
		end
		local target = if found then targets[found] else nil
		if target then
			target:Select()
			config.onNavigate()
		end
	end
	AutoSuggest.attach(s, box, shell, {
		Items = function()
			return (entries())
		end,
		ShowEmpty = true,
		Callback = options.Callback,
		QuerySubmitted = function(text: string)
			navigate(text)
			if options.QuerySubmitted then
				options.QuerySubmitted(text)
			end
		end,
	})

	-- Narrow windows show a button that opens the box over the title.
	local compact, opened = false, false
	local lastWidth = 0
	local measured, titleWidth = "", 0
	local function layout(width: number)
		lastWidth = width
		local title = config.title
		if title.Text ~= measured then
			measured = title.Text
			titleWidth =
				textService:GetTextSize(measured, title.TextSize, Theme.Typography.Body, Vector2.new(10000, 20)).X
		end
		local right = width - config.captions - 8
		-- A long title gives up room before the search box does.
		local left = config.leading + config.inset + math.min(titleWidth, width * 0.25) + 16
		local wanted = math.clamp(width * 0.4, 200, MAX_WIDTH)
		local x = math.round(math.clamp((width - wanted) / 2, left, math.max(left, right - wanted)))
		local w = math.floor(math.min(wanted, right - x))
		compact = w < MIN_WIDTH
		if not compact then
			opened = false
		elseif opened then
			x = config.leading
			w = math.max(0, math.floor(math.min(MAX_WIDTH, right - x)))
		end
		shell.Visible = not compact or opened
		shell.Position = UDim2.fromOffset(x, (Layout.Header - HEIGHT) / 2)
		shell.Size = UDim2.fromOffset(w, HEIGHT)
		toggle.Visible = compact and not opened
		toggle.Position = UDim2.fromOffset(right - 36, (Layout.Header - 36) / 2)
		config.drag.Visible = not opened
		local edge = if compact then right - 40 else x - 8
		config.drag.Size = UDim2.fromOffset(math.max(0, edge - config.leading), Layout.Header)
		rest.Visible = not compact
		rest.Position = UDim2.fromOffset(x + w, 0)
		rest.Size = UDim2.fromOffset(math.max(0, right + 8 - x - w), Layout.Header)
	end
	local function focus()
		if compact and not opened then
			opened = true
			layout(lastWidth)
		end
		box:CaptureFocus()
	end
	s.owner:Give(toggle.Activated:Connect(focus))
	local closing: thread? = nil
	local function cancelClose()
		if closing then
			task.cancel(closing)
			closing = nil
		end
	end
	s.owner:Give(cancelClose)
	s.owner:Give(box.Focused:Connect(cancelClose))
	s.owner:Give(box.FocusLost:Connect(function()
		if not opened then
			return
		end
		cancelClose()
		-- Wait so a click on a suggestion or the clear button lands first.
		closing = task.delay(0.15, function()
			closing = nil
			if not s.owner:IsDestroyed() and not box:IsFocused() then
				opened = false
				layout(lastWidth)
			end
		end)
	end))
	-- Ctrl+F reaches the search box from anywhere in the active window.
	s.owner:Give(input.InputBegan:Connect(function(key, processed)
		if processed or key.KeyCode ~= Enum.KeyCode.F or input:GetFocusedTextBox() then
			return
		end
		if
			(input:IsKeyDown(Enum.KeyCode.LeftControl) or input:IsKeyDown(Enum.KeyCode.RightControl))
			and s.ctx.canUseShortcuts()
			and not s.ctx.popup
		then
			focus()
		end
	end))
	return { layout = layout }
end
return table.freeze({ new = new })
