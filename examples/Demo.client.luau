--!strict
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Vitra = require(Storage:WaitForChild("Vitra"))
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local accountName = "John Doe"
local accountImage: string? = nil
local demoPaint: { () -> () } = {}
local window = Vitra:CreateWindow({
	AppearanceChanged = function()
		for _, paint in demoPaint do
			paint()
		end
	end,
	Parent = playerGui,
	Title = "Vitra",
	Icon = "vitra:settings",
	Profile = {
		Name = accountName,
		Detail = "Local account",
		Image = accountImage,
	},
	Subtitle = "Workspace settings",
	Theme = "Dark",
	GlassBlur = true,
	Size = Vector2.new(850, 540),
	Resizable = true,
	Search = { Placeholder = "Search pages" },
	BackButton = true,
})
script.Destroying:Connect(function()
	window:Destroy()
end)

local tab = window:AddTab({ Title = "General", Icon = "vitra:monitor" })
local profile = tab:AddSection({ Title = "Profile" })
local summary = profile:AddPersonPicture({
	Title = accountName,
	Image = accountImage,
	Description = "Ready to play",
	Badge = "dot",
	BadgeKind = "Success",
})
profile:AddInput({
	Title = "Display name",
	Icon = "edit",
	Placeholder = "Guest",
	Finished = true,
	Callback = function(name: string)
		summary:SetTitle(if name == "" then accountName else name)
		summary:SetImage(if name == "" then accountImage else nil)
	end,
})
profile:AddInput({
	Title = "Player limit",
	Description = "Maximum players per session",
	Icon = "people",
	Default = "12",
	Numeric = true,
	Finished = false,
	Callback = function(text: string)
		summary:SetDesc("Player limit: " .. text)
	end,
})
local personalize = window:AddGroup({ Title = "Personalize", Icon = "color", Expanded = true })
local controls = personalize:AddTab({ Title = "Shortcuts", Icon = "vitra:keyboard" })
local keys = controls:AddSection({ Title = "Keyboard and mouse" })
local options = tab:AddSection({ Title = "Preferences" })
local setVolumeEnabled: (boolean) -> ()
local music = options:AddToggle({
	Title = "Music",
	Description = "Play background music",
	Icon = "music",
	Default = true,
	Callback = function(on: boolean)
		summary:SetDesc(if on then "Music on" else "Music off")
		setVolumeEnabled(on)
	end,
})
local volume = options:AddSlider({
	Title = "Volume",
	Icon = "volume",
	Min = 0,
	Max = 100,
	Default = 65,
	Rounding = 1,
	Callback = function(value: number)
		summary:SetDesc(string.format("Volume: %.1f%%", value))
	end,
})
function setVolumeEnabled(on: boolean)
	volume:SetEnabled(on)
end
options:AddSlider({
	Title = "Bass boost",
	Icon = "volume",
	Min = 0,
	Max = 12,
	Default = 6,
	Callback = function(value: number)
		summary:SetDesc(string.format("Bass boost: %d dB", value))
	end,
	Switch = {
		Callback = function(on: boolean)
			summary:SetDesc(if on then "Bass boost on" else "Bass boost off")
		end,
	},
})
local regionOptions: Vitra.SingleDropdownOptions & Vitra.ControlOptions = {
	Title = "Region",
	Icon = "globe",
	Values = { "Automatic", "Americas", "Europe", "Asia" },
	Default = "Automatic",
	Search = true,
	Multi = false,
	Callback = function(value: string)
		summary:SetDesc("Region: " .. value)
	end,
}
options:AddDropdown(regionOptions)
local alertCount = profile:AddInfoBadge({ Title = "Active alert categories", Icon = "bell", Value = 1 })
local alerts: Vitra.MultiDropdownOptions & Vitra.ControlOptions = {
	Title = "Alerts",
	Icon = "bell",
	Values = { "Friends", "Party", "Events" },
	Multi = true,
	Default = { "Party" },
	Callback = function(values: { string })
		alertCount:SetValue(#values)
		summary:SetDesc(if #values == 0 then "Alerts off" else "Alerts: " .. table.concat(values, ", "))
	end,
}
options:AddDropdown(alerts)
local statusOptions: Vitra.SingleDropdownOptions & Vitra.ControlOptions = {
	Title = "Status",
	Description = "Pick one or type your own",
	Icon = "edit",
	Values = { "Online", "Away", "In a match" },
	Default = "Online",
	Editable = true,
	Callback = function(value: string)
		summary:SetDesc("Status: " .. value)
	end,
}
options:AddDropdown(statusOptions)
-- These work from any page.
window:AddAccelerator("Ctrl+1", function()
	tab:Select()
end)
window:AddAccelerator("Ctrl+2", function()
	controls:Select()
end)
keys:AddKeybind({
	Title = "Mute music",
	Description = "Press to toggle",
	Icon = "music",
	Default = Enum.KeyCode.M,
	Mode = "Toggle",
	Callback = function(muted: boolean)
		music:SetValue(not muted)
	end,
})
keys:AddKeybind({
	Title = "Push to talk",
	Description = "Hold to speak",
	Icon = "volume",
	Default = Enum.UserInputType.MouseButton2,
	Mode = "Hold",
	Callback = function(active: boolean)
		summary:SetDesc(if active then "Talking" else "Ready to play")
	end,
})
options:AddColorPicker({
	Title = "Marker",
	Icon = "brush",
	Default = Color3.fromRGB(111, 210, 255),
	Transparency = 0,
	Callback = function(color: Color3, transparency: number)
		summary:SetDesc(string.format("#%s / %.0f%% opacity", color:ToHex(), (1 - transparency) * 100))
	end,
})
local actions = tab:AddSection({})
actions:AddSettingsCard({
	Title = "Personalization",
	Description = "Theme, colors and visual effects",
	Icon = "brush",
	Clickable = true,
	Callback = function()
		window:SelectTab("Appearance")
	end,
})
actions:AddButton({
	Title = "Disable music",
	Label = "Audio",
	Icon = "music",
	Style = "Standard",
	Callback = function()
		music:SetValue(false)
	end,
})
actions:AddButton({
	Title = "Apply",
	Label = "Session preferences",
	Icon = "monitor",
	Style = "Accent",
	Callback = function()
		window:Dialog({
			Title = "Apply preferences?",
			Content = "Use these settings for this session?",
			Primary = {
				Title = "Apply",
				Callback = function()
					window:Notify({
						Title = "Preferences applied",
						Content = "Your preview is ready.",
						SubContent = "This session only",
						Duration = 4,
						Type = "Success",
					})
				end,
			},
			Secondary = {
				Title = "Cancel",
				Callback = function()
					summary:SetDesc("Cancelled")
				end,
			},
		})
	end,
})

local appearance = personalize:AddTab({ Title = "Appearance", Icon = "vitra:brush" })
local defaults = window:GetAppearance()
local display = appearance:AddSection({
	Title = "Select a theme",
	Description = "The four contrast themes use fixed colors. Your accent returns with Light or Dark.",
})
local themes = display:AddThemePicker({
	Title = "Theme previews",
	Default = window:GetTheme(),
	Callback = function(name)
		window:SetTheme(name)
	end,
})
local extra: { Vitra.ThemeName } = {}
for i, name in Vitra.Theme.Names do
	-- The first six are in the picker above.
	if i > 6 then
		table.insert(extra, name)
	end
end
local moreThemes = display:AddSettingsExpander({
	Title = "More themes",
	Icon = "color",
	Description = "Editor palettes, seasons and older versions of Windows.",
})
local morePicker = moreThemes.Content:AddThemePicker({
	Title = "More theme previews",
	Themes = extra,
	Default = window:GetTheme(),
	Callback = function(name)
		window:SetAccent(nil)
		window:SetTheme(name)
	end,
})
local colorsSection = appearance:AddSection({ Title = "Colors" })
local accent = colorsSection:AddSettingsExpander({
	Title = "Accent color",
	Icon = "color",
	Description = "Choose a preset or create a custom color.",
	Default = true,
})
-- Snapshot from Windows UISettings.GetColorValue. No client OS access needed.
local steelBlue: Vitra.AccentRamp = {
	AccentDark3 = Color3.fromRGB(9, 29, 78),
	AccentDark2 = Color3.fromRGB(25, 66, 118),
	AccentDark1 = Color3.fromRGB(38, 98, 153),
	Accent = Color3.fromRGB(49, 124, 181),
	AccentLight1 = Color3.fromRGB(63, 147, 203),
	AccentLight2 = Color3.fromRGB(136, 200, 224),
	AccentLight3 = Color3.fromRGB(172, 231, 242),
}
local colors = {
	{ Name = "Marigold", Color = Color3.fromRGB(255, 185, 0) },
	{ Name = "Gold", Color = Color3.fromRGB(255, 140, 0) },
	{ Name = "Orange", Color = Color3.fromRGB(247, 99, 12) },
	{ Name = "Red", Color = Color3.fromRGB(232, 17, 35) },
	{ Name = "Brick", Color = Color3.fromRGB(196, 43, 28) },
	{ Name = "Coral", Color = Color3.fromRGB(255, 67, 67) },
	{ Name = "Pink", Color = Color3.fromRGB(234, 0, 94) },
	{ Name = "Rose", Color = Color3.fromRGB(227, 0, 140) },
	{ Name = "Plum", Color = Color3.fromRGB(154, 0, 137) },
	{ Name = "Orchid", Color = Color3.fromRGB(177, 102, 232) },
	{ Name = "Violet", Color = Color3.fromRGB(107, 105, 214) },
	{ Name = "Indigo", Color = Color3.fromRGB(78, 54, 162) },
	{ Name = "Navy", Color = Color3.fromRGB(0, 78, 140) },
	{ Name = "Ocean blue", Color = Color3.fromRGB(0, 120, 212) },
	{ Name = "Sky", Color = Color3.fromRGB(0, 183, 195) },
	{ Name = "Teal", Color = Color3.fromRGB(0, 131, 143) },
	{ Name = "Sea green", Color = Color3.fromRGB(0, 168, 128) },
	{ Name = "Forest", Color = Color3.fromRGB(16, 124, 16) },
	{ Name = "Grass", Color = Color3.fromRGB(19, 161, 14) },
	{ Name = "Olive", Color = Color3.fromRGB(73, 130, 5) },
	{ Name = "Sage", Color = Color3.fromRGB(86, 124, 115) },
	{ Name = "Steel blue", Color = steelBlue.Accent },
	{ Name = "Slate", Color = Color3.fromRGB(74, 84, 89) },
	{ Name = "Graphite", Color = Color3.fromRGB(105, 121, 126) },
}
local syncing = false
local function applyAccent(c: Color3)
	window:SetAccent(if c == steelBlue.Accent then steelBlue else c)
end
local swatches = accent.Content:AddColorPalette({
	Title = "Windows colors",
	Colors = colors,
	ShowAccent = true,
	ShowRecent = true,
	Default = Vitra.Theme.Dark.AccentBase,
	Callback = applyAccent,
})
local custom = accent.Content:AddColorPicker({
	Title = "Custom colors",
	ButtonText = "View colors",
	Confirm = true,
	Default = Vitra.Theme.Dark.AccentBase,
	Callback = applyAccent,
})
local titleBar = colorsSection:AddToggle({
	Title = "Show accent color on title bars and window borders",
	Icon = "monitor",
	Callback = function(value)
		if not syncing then
			window:SetAccentTitleBar(value)
		end
	end,
})
local effects = appearance:AddSection({ Title = "Visual effects" })
local backdrop = effects:AddDropdown({
	Title = "Backdrop",
	Icon = "monitor",
	Default = defaults.Backdrop,
	Description = "Acrylic can soften the 3D scene on supported graphics settings. It cannot blur other UI.",
	Values = { "Solid", "Mica", "Acrylic" },
	Callback = function(value: string)
		if not syncing and (value == "Solid" or value == "Mica" or value == "Acrylic") then
			local settings = window:GetAppearance()
			settings.Backdrop = value
			window:ApplyAppearance(settings)
		end
	end,
} :: Vitra.SingleDropdownOptions & Vitra.ControlOptions)
local transparency = effects:AddToggle({
	Title = "Transparency effects",
	Icon = "eye",
	Default = window:GetTransparencyEffects(),
	Description = "Applies to Mica and Acrylic. Contrast themes stay opaque.",
	Callback = function(value)
		if syncing then
			return
		end
		local settings = window:GetAppearance()
		settings.TransparencyEffects = value
		window:ApplyAppearance(settings)
	end,
})
local scale = effects:AddDropdown({
	Title = "Interface scale",
	Icon = "search",
	Values = { "Automatic", "75%", "85%", "90%", "100%", "110%", "125%" },
	Default = "Automatic",
	Callback = function(choice: string)
		if syncing then
			return
		end
		local percent = tonumber(string.match(choice, "%d+") or "")
		window:SetScale(if percent then percent / 100 else nil)
	end,
} :: Vitra.SingleDropdownOptions & Vitra.ControlOptions)
local motion = effects:AddDropdown({
	Title = "Motion",
	Icon = "play",
	Description = "Reduced keeps color fades and skips movement.",
	Values = { "Roblox preference", "Full", "Reduced", "Off" },
	Default = "Roblox preference",
	Callback = function(choice: string)
		if syncing then
			return
		end
		if choice == "Full" or choice == "Reduced" or choice == "Off" then
			window:SetMotion(choice)
		else
			local settings = window:GetAppearance()
			settings.Motion = nil
			window:ApplyAppearance(settings)
		end
	end,
} :: Vitra.SingleDropdownOptions & Vitra.ControlOptions)
effects:AddSettingsCard({
	Title = "Reset appearance",
	Icon = "brush",
	Description = "Restore defaults and clear recent colors.",
	Action = "Reset to defaults",
	Callback = function()
		window:ApplyAppearance(defaults)
	end,
})
table.insert(demoPaint, function()
	syncing = true
	local settings = window:GetAppearance()
	themes:SetValue(settings.Theme, true)
	morePicker:SetValue(settings.Theme, true)
	local base = Vitra.Theme.Palettes[settings.Theme]
	local selected = if settings.Accent
		then window:GetAccent()
		else (if base.IsContrast then Vitra.Theme.Dark else base).AccentBase
	swatches:SetValue(selected, true)
	local recent: { Color3 } = {}
	for _, hex in settings.RecentColors or {} do
		table.insert(recent, Color3.fromHex(hex))
	end
	swatches:SetRecentColors(recent)
	custom:SetValue(selected, nil, true)
	titleBar:SetValue(settings.AccentTitleBar)
	backdrop:SetValue(settings.Backdrop)
	transparency:SetValue(window:GetTransparencyEffects())
	scale:SetValue(if settings.Scale then tostring(math.round(settings.Scale * 100)) .. "%" else "Automatic")
	motion:SetValue(settings.Motion or "Roblox preference")
	syncing = false
end)
local notices = appearance:AddSection({ Title = "Notifications" })
local notificationStatus = notices:AddInfoBar({
	Title = "Notification previews",
	Content = "New previews close after five seconds.",
	Closable = false,
})
local pin = notices:AddToggleButton({
	Label = "Keep previews open",
	Icon = "bell",
	Title = "Pin previews",
	Callback = function(on: boolean)
		notificationStatus:SetContent(
			if on then "New previews stay open until dismissed." else "New previews close after five seconds."
		)
	end,
})
local tint = notices:AddToggle({
	Title = "Tint notification backgrounds",
	Icon = "color",
	Description = "Use the status color behind each message",
	Default = false,
})
notices:AddDropdown({
	Title = "Notification position",
	Icon = "open",
	Values = { "BottomRight", "BottomLeft", "Bottom", "TopRight", "TopLeft", "Top" },
	Default = "BottomRight",
	Callback = function(position)
		window:SetNotificationPosition(position)
	end,
})
local previews = notices:AddExpander({ Title = "Preview notifications", Icon = "info" })
local palette = previews.Content
local function previewNotification(kind: "Info" | "Success" | "Warning" | "Error", message: string)
	palette:AddButton({
		Title = kind,
		Label = kind .. " notification",
		Icon = "bell",
		Callback = function()
			window:Notify({
				Title = kind,
				Content = message,
				SubContent = "Vitra preview",
				Tinted = tint:GetValue(),
				Duration = if pin:GetValue() then 0 else 5,
				Type = kind,
			})
		end,
	})
end
previewNotification("Info", "Your settings are stored for this session.")
previewNotification("Success", "The theme has been applied.")
previewNotification("Warning", "You have unsaved changes.")
previewNotification("Error", "The example could not connect.")
notices:AddHyperlinkButton({
	Title = "Back to General",
	Callback = function()
		tab:Select()
	end,
})

window:AddHeader("Activities")
local practice = window:AddTab({ Title = "Practice", Icon = "vitra:star", Badge = 5 })
local session = practice:AddSection({ Title = "Practice session" })
local completed = 0
local target = 5
local meter = session:AddProgressBar({ Title = "Round progress", Icon = "history" })
local ring =
	session:AddProgressRing({ Title = "Completion ring", Icon = "checkCircle", Description = "Mirrors finished rounds", Default = 0 })
local function refresh()
	local pct = 100 * completed / target
	meter:SetValue(pct)
	ring:SetValue(pct)
	local remaining = target - completed
	practice:SetBadge(if remaining > 0 then remaining else nil)
end
session:AddNumberBox({
	Title = "Rounds",
	Icon = "number",
	Integer = true,
	Min = 1,
	Max = 20,
	Default = target,
	Callback = function(value: number)
		target = value
		completed = math.min(completed, target)
		refresh()
	end,
})
local celebrate = session:AddCheckBox({ Title = "Notify me when the session ends", Default = true })
session:AddButton({
	Label = "Practice",
	Icon = "star",
	Title = "Finish round",
	Style = "Accent",
	Callback = function()
		if completed >= target then
			return
		end
		completed = math.min(target, completed + 1)
		refresh()
		if completed == target and celebrate:GetValue() then
			window:Notify({ Title = "Session complete", Content = "You finished all your rounds.", Type = "Success" })
		end
	end,
})
session:AddButton({
	Label = "Start over",
	Icon = "refresh",
	Title = "Reset",
	Callback = function()
		completed = 0
		refresh()
	end,
})
local review = practice:AddSection({ Title = "Session feedback" })
local difficulty =
	review:AddRadioButtons({ Title = "Difficulty", Values = { "Easy", "Normal", "Hard" }, Default = "Normal" })
local stars = review:AddRatingControl({ Title = "Session rating", Icon = "star" })
review:AddButton({
	Label = "Feedback",
	Icon = "edit",
	Title = "Preview",
	Callback = function()
		local score = stars:GetValue()
		window:Notify({
			Title = difficulty:GetValue() .. " practice",
			Content = if score == 0 then "No rating yet" else tostring(score) .. " out of 5 stars",
		})
	end,
})

local schedule = window:AddTab({ Title = "Schedule", Icon = "vitra:calendar" })
local plan = schedule:AddSection({ Title = "Practice plan" })
local kind = plan:AddSelectorBar({ Title = "Session type", Values = { "Solo", "Team", "Review" } })
local dateViews: { { SetValue: (any, string) -> () } } = {}
local function syncDate(value: string)
	for _, view in dateViews do
		view:SetValue(value)
	end
end
local day = plan:AddDatePicker({ Title = "Session date", Icon = "calendar", Callback = syncDate })
local start = plan:AddTimePicker({ Title = "Start time", Icon = "clock", Default = "09:00" })
local dates = schedule:AddSection({ Title = "Calendar" })
local monthView = dates:AddCalendarView({ Title = "Choose a day", Default = day:GetValue(), Callback = syncDate })
local quickDate =
	dates:AddCalendarDatePicker({ Title = "Quick selection", Icon = "calendar", Default = day:GetValue(), Callback = syncDate })
dateViews = { day, monthView, quickDate }
local saved = schedule:AddSection({ Title = "Saved session" })
local description = saved:AddParagraph({
	Title = "No saved session",
	Icon = "calendar",
	Description = "Save a plan to keep it until this window closes.",
})
local snapshot: { kind: string, day: string, time: string }? = nil
local function savePlan()
	local record = { kind = kind:GetValue(), day = day:GetValue(), time = start:GetValue() }
	snapshot = record
	description:SetTitle(record.kind .. " practice")
	description:SetDesc(record.day .. " at " .. record.time)
end
saved:AddDropDownButton({
	Label = "Session actions",
	Icon = "save",
	Title = "Manage plan",
	Style = "Accent",
	Items = {
		{ Title = "Save current plan", Icon = "save", Callback = savePlan },
		{
			Title = "Restore saved plan",
			Icon = "refresh",
			Callback = function()
				local record = snapshot
				if not record then
					window:Notify({
						Title = "No saved session",
						Content = "Choose Save current plan first.",
						Type = "Info",
					})
					return
				end
				kind:SetValue(record.kind)
				day:SetValue(record.day)
				start:SetValue(record.time)
			end,
		},
		{
			Title = "Clear saved plan",
			Icon = "delete",
			Callback = function()
				snapshot = nil
				description:SetTitle("No saved session")
				description:SetDesc("Save a plan to keep it until this window closes.")
			end,
		},
	},
})

window:AddHeader("Components")
local explore = window:AddTab({ Title = "Explore", Icon = "vitra:search", Badge = "dot", BadgeKind = "Success" })
local navSection = explore:AddSection({ Title = "Workspace path" })
local path = { "Vitra", "Settings", "General" }
local crumbs: typeof(navSection:AddBreadcrumbBar({ Items = {} }))
crumbs = navSection:AddBreadcrumbBar({
	Items = path,
	Callback = function(_item: string, index: number)
		local nextPath = {}
		for i = 1, index do
			table.insert(nextPath, path[i])
		end
		path = nextPath
		crumbs:SetItems(path)
	end,
})
local layoutMode = navSection:AddSegmented({
	Title = "View mode",
	Icon = "grid",
	Values = {
		{ Title = "List", Icon = "list" },
		{ Title = "Grid", Icon = "grid" },
	},
	Default = "List",
})
local pager = navSection:AddPipsPager({ Title = "Preview page", Icon = "document", Count = 4, Default = 1 })
local tipAnchor: typeof(window:TeachingTip({ Title = "", Content = "" }))? = nil
navSection:AddCommandBar({
	Title = "Quick commands",
	Primary = {
		{
			Title = "Reset path",
			Icon = "refresh",
			Accelerator = "Ctrl+Shift+R",
			Callback = function()
				path = { "Vitra", "Settings", "General" }
				crumbs:SetItems(path)
			end,
		},
		{
			Title = "Show tip",
			Icon = "lightbulb",
			Callback = function()
				if tipAnchor then
					tipAnchor:Destroy()
				end
				tipAnchor = window:TeachingTip({
					Title = "Quick navigation",
					Content = "View: " .. layoutMode:GetValue() .. " · Page " .. pager:GetValue() .. " of 4",
					Icon = "lightbulb",
					Primary = {
						Title = "Next page",
						Callback = function()
							pager:SetValue(pager:GetValue() % 4 + 1)
						end,
					},
					Secondary = { Title = "Dismiss" },
				})
			end,
		},
	},
	Secondary = {
		{
			Title = "Clear badge",
			Icon = "check",
			Callback = function()
				explore:SetBadge(nil)
			end,
		},
		{
			Title = "Copy summary",
			Icon = "copy",
			Callback = function()
				window:Notify({
					Title = "Summary ready",
					Content = table.concat(path, " / "),
					Type = "Info",
				})
			end,
		},
	},
})
navSection:AddAutoSuggestBox({
	Title = "Jump to area",
	Icon = "search",
	Description = "Filter settings sections",
	Placeholder = "Search sections...",
	Suggestions = { "General", "Shortcuts", "Appearance", "Practice", "Schedule", "Notifications", "Audio" },
	QuerySubmitted = function(query: string)
		if query ~= "" then
			path = { "Vitra", "Settings", query }
			crumbs:SetItems(path)
		end
	end,
})
local security = explore:AddSection({ Title = "Session status" })
security:AddPasswordBox({
	Title = "Session code",
	Description = "Masked display only",
	Icon = "lock",
	Default = "vitra-demo",
})
local activity = security:AddProgressRing({
	Title = "Sync status",
	Icon = "refresh",
	Description = "Indeterminate loading indicator",
	Indeterminate = true,
})
security:AddToggle({
	Title = "Syncing",
	Icon = "plug",
	Default = true,
	Callback = function(on: boolean)
		activity:SetIndeterminate(on)
		if not on then
			activity:SetValue(100)
		end
	end,
})
local advanced = explore:AddSection({ Title = "Filters and structure" })
advanced:AddRangeSlider({
	Title = "Level range",
	Description = "Filter sessions by level",
	Icon = "settings",
	Min = 1,
	Max = 100,
	DefaultLow = 20,
	DefaultHigh = 80,
})
advanced:AddTagBox({
	Title = "Session tags",
	Description = "Up to 6 custom labels",
	Placeholder = "Add a tag...",
	Default = { "Ranked", "Voice", "Casual" },
	MaxTags = 6,
})
advanced:AddTreeView({
	Title = "Workspace tree",
	Default = "Theme",
	Nodes = {
		{
			Id = "Core",
			Title = "Core",
			Icon = "folder",
			Expanded = true,
			Children = {
				{ Id = "Theme", Title = "Theme.luau", Icon = "color" },
				{ Id = "UI", Title = "UI.luau", Icon = "settings" },
			},
		},
		{
			Id = "Components",
			Title = "Components",
			Icon = "folder",
			Expanded = false,
			Children = {
				{ Id = "Window", Title = "Window.luau", Icon = "monitor" },
				{ Id = "TreeView", Title = "TreeView.luau", Icon = "list" },
			},
		},
	},
	Callback = function(id: string)
		path = { "Vitra", "src", id }
		crumbs:SetItems(path)
	end,
})

local collections = window:AddGroup({ Title = "Collections", Icon = "grid" })
-- A group inside a group, which is also a page of its own.
local favorites = collections:AddGroup({ Title = "Favorites", Icon = "star", Page = true })
if favorites.Page then
	favorites.Page:AddSection({ Title = "Favorites" }):AddParagraph({
		Title = "A page group",
		Description = "Click Favorites to read this page. Its arrow shows the pages inside it.",
	})
end
favorites
	:AddTab({ Title = "Pinned", Icon = "vitra:pin" })
	:AddSection({ Title = "Pinned" })
	:AddParagraph({ Title = "Nothing pinned yet", Description = "This page sits two groups deep." })
local libTab = collections:AddTab({ Title = "Library", Icon = "vitra:folder" })
local gallery = libTab:AddSection({ Title = "Workspace gallery" })
local presets: { Vitra.GalleryItem } = {
	{ Id = "focus", Title = "Focus", Icon = "monitor", Description = "A quiet workspace for individual sessions." },
	{ Id = "practice", Title = "Practice", Icon = "star", Description = "Track rounds and rate your progress." },
	{ Id = "plan", Title = "Planning", Icon = "calendar", Description = "Organize sessions by date and time." },
	{ Id = "design", Title = "Design", Icon = "color", Description = "Explore themes and accent colors." },
}
local preview: typeof(gallery:AddFlipView({ Title = "", Items = presets }))
local templateGrid = gallery:AddGridView({
	Title = "Session templates",
	Items = presets,
	CanReorder = true,
	Callback = function(id)
		preview:SetValue(id)
	end,
})
preview = gallery:AddFlipView({
	Title = "Preview",
	Items = presets,
	Callback = function(id)
		templateGrid:SetValue(id)
	end,
})
local docs = libTab:AddSection({ Title = "Document tabs" })
local noteCount = 0
local tabView: typeof(docs:AddTabView({ Tabs = {} }))
tabView = docs:AddTabView({
	Tabs = {
		{
			Id = "Overview",
			Title = "Overview",
			Icon = "home",
			Body = "Use TabView for multi-document settings, inspectors, or logs inside a card.",
		},
		{
			Id = "Details",
			Title = "Details",
			Icon = "info",
			Closable = true,
			Body = "Closable tabs select the neighboring tab automatically when dismissed.",
		},
	},
	OnAdd = function()
		noteCount += 1
		local added = tabView:AddTab({
			Id = "Note" .. noteCount,
			Title = "Note " .. noteCount,
			Icon = "edit",
			Closable = true,
			Body = "Temporary workspace note #" .. noteCount .. ".",
		})
		added:Select()
	end,
})
local listSec = libTab:AddSection({ Title = "Regions and notes" })
listSec:AddListView({
	Title = "Available regions",
	CanReorder = true,
	Default = "auto",
	Items = {
		{ Id = "auto", Title = "Automatic", Description = "Choose lowest latency", Detail = "Best", Icon = "globe" },
		{ Id = "na", Title = "Americas", Description = "US East & West", Detail = "28 ms", Icon = "monitor" },
		{ Id = "eu", Title = "Europe", Description = "Frankfurt & London", Detail = "92 ms", Icon = "monitor" },
	},
})
listSec:AddTextArea({
	Title = "Session notes",
	Description = "Saved in memory while this window stays open",
	Placeholder = "Write notes for this session...",
	Default = "Testing WinUI 3 controls in Vitra.",
	MaxLength = 160,
})
local editor = libTab:AddSection({ Title = "JSON editor" })
editor:AddJsonEditor({
	Title = "Session settings",
	Description = "Edit the sample and apply it to this session.",
	Default = [[{
  "notifications": true,
  "volume": 75,
  "tags": ["Practice", "Solo"]
}]],
	Callback = function(text)
		window:Notify({ Title = "JSON applied", Content = tostring(#text) .. " bytes saved in memory." })
	end,
})
do
	local activity = {
		{ Level = "Info", Text = "Opened the workspace.", Time = "0.2s" },
		{ Level = "Info", Text = "Loaded 24 regions and 3 saved sessions.", Time = "0.4s" },
		{ Level = "Warning", Text = "The network is slow. Previews load when it recovers.", Time = "3.1s", Count = 4 },
		{ Level = "Error", Text = "Could not save session 3: the name is already in use.", Time = "8.6s" },
		{ Level = "Info", Text = "Saved session 4.", Time = "9.0s" },
	}
	libTab:AddSection({ Title = "Activity log", Description = "What happened in this session." }):AddLogView({
		Items = activity,
		Height = 180,
		EmptyText = "Nothing has happened yet",
		Copy = function(entries)
			window:Notify({ Title = "Activity log", Content = `{#entries} messages are ready to paste.` })
		end,
		Cleared = function()
			window:Notify({ Title = "Activity log", Content = "The log is empty." })
		end,
	})
end
local layoutSec = libTab:AddSection({ Title = "Inspector, repeater, and flyouts" })
local inspectorLayout = layoutSec:AddSplitView({
	Title = "Inline SplitView",
	PaneTitle = "Inspector",
	PaneWidth = 176,
	Height = 112,
	DefaultOpen = true,
})
local inspectorInfo = Instance.new("TextLabel")
inspectorInfo.Name = "InspectorSummary"
inspectorInfo.BackgroundTransparency = 1
inspectorInfo.Size = UDim2.fromScale(1, 1)
inspectorInfo.TextWrapped = true
inspectorInfo.TextXAlignment = Enum.TextXAlignment.Left
inspectorInfo.TextYAlignment = Enum.TextYAlignment.Top
inspectorInfo.TextSize = Vitra.Theme.Typography.CaptionSize + 1
inspectorInfo.Font = Vitra.Theme.Typography.Body
inspectorInfo.Text = "Pane stays inline on wide cards and overlays below 380 px."
inspectorInfo.TextColor3 = Vitra.Theme.Dark.TextSecondary
inspectorInfo.Parent = inspectorLayout.Pane
local contentInfo = Instance.new("TextLabel")
contentInfo.Name = "SplitMainText"
contentInfo.BackgroundTransparency = 1
contentInfo.Size = UDim2.fromScale(1, 1)
contentInfo.TextWrapped = true
contentInfo.TextXAlignment = Enum.TextXAlignment.Left
contentInfo.TextYAlignment = Enum.TextYAlignment.Top
contentInfo.TextSize = Vitra.Theme.Typography.BodySize - 1
contentInfo.Font = Vitra.Theme.Typography.Body
contentInfo.Text = "Toggle the navigation icon to collapse or expand the inspector pane."
contentInfo.Parent = inspectorLayout.Content
local function activePalette()
	return window:GetPalette()
end
local function paintInspector()
	local p = activePalette()
	inspectorInfo.TextColor3 = p.TextSecondary
	contentInfo.TextColor3 = p.TextPrimary
end
table.insert(demoPaint, paintInspector)
paintInspector()
layoutSec:AddItemsRepeater({
	Title = "Quick status chips",
	Layout = "Wrap",
	Gap = 6,
	Items = { "Strict Luau", "WinUI 3", "Offline tests", "Light & Dark" },
	ItemBuilder = function(scope, label: string)
		local chip = Instance.new("TextLabel")
		chip.Name = "Chip_" .. label
		chip.BackgroundTransparency = 0
		chip.BorderSizePixel = 0
		chip.Text = label
		chip.TextSize = Vitra.Theme.Typography.CaptionSize
		chip.Font = Vitra.Theme.Typography.Body
		chip.Size = UDim2.fromOffset(math.max(76, #label * 7 + 20), 28)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = chip
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Thickness = 1
		stroke.Parent = chip
		local function paintChip()
			local p = activePalette()
			chip.BackgroundColor3 = p.ControlFillDefault
			chip.TextColor3 = p.TextPrimary
			stroke.Color = p.StrokeDefault
		end
		table.insert(demoPaint, paintChip)
		scope.owner:Give(function()
			local idx = table.find(demoPaint, paintChip)
			if idx then
				table.remove(demoPaint, idx)
			end
			chip:Destroy()
		end)
		paintChip()
		chip.Parent = scope.host
		return chip
	end,
})
layoutSec:AddDivider({ Title = "Flyout triggers" })
layoutSec:AddButton({
	Label = "Unsaved changes",
	Title = "Show dialog",
	Callback = function()
		window:Dialog({
			Title = "Save your changes?",
			Content = "Changes to this session are lost if you do not save them.",
			Primary = { Title = "Save" },
			Secondary = { Title = "Don't save" },
			Close = { Title = "Keep editing" },
			Default = "Primary",
		})
	end,
})
layoutSec:AddButton({
	Label = "Custom content",
	Title = "Show flyout",
	Callback = function(anchor)
		local note: TextLabel
		window:Flyout({
			Anchor = anchor,
			Width = 260,
			Height = 72,
			Build = function(content)
				note = Instance.new("TextLabel")

				note.Name = "FlyoutNote"
				note.BackgroundTransparency = 1
				note.Size = UDim2.fromScale(1, 1)
				note.TextWrapped = true
				note.TextSize = Vitra.Theme.Typography.BodySize - 1
				note.Font = Vitra.Theme.Typography.Body
				note.Text = "A flyout holds any instances you add to it."
				note.Parent = content
			end,
			Paint = function(_, p)
				note.TextColor3 = p.TextPrimary
			end,
		})
	end,
})
layoutSec:AddButton({
	Label = "Context menu",
	Title = "Show MenuFlyout",
	Callback = function(anchor)
		window:MenuFlyout({
			Anchor = anchor,
			Items = {
				{
					Title = "Pin workspace",
					Icon = "star",
					Checked = true,
					Callback = function()
						window:Notify({ Title = "MenuFlyout", Content = "Selected Pin workspace.", Type = "Info" })
					end,
				},
				{
					Title = "Duplicate",
					Icon = "copy",
					Callback = function()
						window:Notify({ Title = "MenuFlyout", Content = "Duplicated item.", Type = "Info" })
					end,
				},
				{ Separator = true },
				{ Title = "Archive (unavailable)", Icon = "delete", Disabled = true },
			},
		})
	end,
})
layoutSec:AddButton({
	Label = "Selection toolbar",
	Title = "Show CommandBarFlyout",
	Callback = function(anchor)
		window:CommandBarFlyout({
			Anchor = anchor,
			Primary = {
				{
					Title = "Copy",
					Icon = "copy",
					Callback = function()
						window:Notify({ Title = "CommandBarFlyout", Content = "Copied selection.", Type = "Info" })
					end,
				},
				{
					Title = "Edit",
					Icon = "edit",
					Callback = function()
						window:Notify({ Title = "CommandBarFlyout", Content = "Editing selection.", Type = "Info" })
					end,
				},
				{
					Title = "Refresh",
					Icon = "refresh",
					Callback = function()
						window:Notify({ Title = "CommandBarFlyout", Content = "Refreshed selection.", Type = "Info" })
					end,
				},
			},
			Secondary = {
				{
					Title = "Save snapshot",
					Icon = "save",
					Callback = function()
						window:Notify({ Title = "CommandBarFlyout", Content = "Saved snapshot.", Type = "Success" })
					end,
				},
			},
		})
	end,
})

-- Data inspection uses an indexed source. Neither the rows nor their instances are prebuilt.
do
	local TOTAL = 100000
	local page = collections:AddTab({ Title = "Data", Icon = "database", FullWidth = true })
	local group = page:AddSection()
	local status = window:AddStatusBar({ Segments = { { Text = "Ready", Kind = "Success" } } })
	local category, message = "Objects", "Ready"
	local function report(text: string)
		message = text
		status:SetSegments({
			{ Text = message, Kind = "Success", Tooltip = "Last action" },
			{ Separator = true },
			{ Text = "100,000 records", Width = "Auto" },
			{ Separator = true },
			{ Text = "Local data", Icon = "database", Width = "Auto" },
		})
	end
	local descending = false
	local function position(id: number): number
		return if descending then TOTAL + 1 - id else id
	end
	local function record(i: number): Vitra.DataGridRow
		local id = position(i)
		return {
			Id = id,
			Name = string.format("%s %06d", category, id),
			Bytes = id * 16,
			State = if id % 9 == 0 then "Stale" else "Live",
			Path = string.format("Workspace.%s.Group%d", category, id % 12),
		}
	end

	local split: Vitra.SplitterHandle
	local grid: Vitra.DataGridHandle
	local commands: Vitra.CommandBarHandle
	local inspector: Vitra.PropertyGridHandle
	local toolbar: Vitra.ToolbarHandle
	-- Visited records, so links in the inspector can be followed back.
	local history: { number }, at = {}, 0
	local current = 0
	local expanded = true
	local bookmarks: { [number]: boolean } = {}
	local function describe(id: number)
		current = id
		local row = record(position(id))
		commands:SetEnabled("back", at > 1)
		commands:SetEnabled("forward", at < #history)
		commands:SetChecked("pin", bookmarks[id] == true)
		local properties: { Vitra.Property } = {
			{ Id = "name", Name = "Name", Value = row.Name, Category = "Identity" },
			{ Id = "id", Name = "ID", Value = row.Id, Category = "Identity" },
			{
				Id = "state",
				Name = "State",
				Value = row.State,
				Category = "Identity",
				Tone = if row.State == "Stale" then "Warning" else "Success",
			},
			{ Id = "bytes", Name = "Bytes", Value = row.Bytes, Category = "Memory" },
			{
				Id = "bounds",
				Name = "Bounds",
				Value = "{ 2 fields }",
				Type = "table",
				Category = "Memory",
				Expanded = expanded,
			},
		}
		if expanded then
			table.insert(properties, { Name = "Width", Value = id % 40 + 1, Category = "Memory", Depth = 1 })
			table.insert(properties, { Name = "Height", Value = id % 25 + 1, Category = "Memory", Depth = 1 })
		end
		if id < TOTAL then
			table.insert(properties, {
				Id = "next",
				Name = "Next",
				Value = string.format("%s %06d", category, id + 1),
				Type = "Instance",
				Category = "Links",
				Invoked = function()
					local target = position(id + 1)
					grid:ScrollIntoView(target)
					grid:SetSelected({ target })
				end,
			})
		end
		inspector:SetProperties(properties)
	end
	local function visit(id: number)
		if id == current then
			return
		end
		for i = #history, at + 1, -1 do
			history[i] = nil
		end
		table.insert(history, id)
		at = #history
		describe(id)
	end
	local function step(by: number)
		at += by
		describe(history[at])
	end
	local function goTo(text: string)
		local id = tonumber(string.match(text, "%d+"))
		if id and id >= 1 and id <= TOTAL then
			local target = position(id)
			grid:ScrollIntoView(target)
			grid:SetSelected({ target })
		else
			report("Enter a record number from 1 to 100,000")
		end
	end

	toolbar = group:AddToolbar({
		Items = {
			{ Kind = "Search", Id = "record", Placeholder = "Go to record number", Submitted = goTo },
			{
				Kind = "Dropdown",
				Id = "category",
				Title = "Category",
				Values = { "Objects", "Parts", "Scripts" },
				Changed = function(value)
					category = value
					grid:Refresh(true)
					describe(math.max(1, current))
				end,
			},
			{
				Kind = "Toggle",
				Id = "path",
				Title = "Show path column",
				Icon = "folder",
				IconOnly = true,
				Toggled = function(on)
					grid:SetColumnVisible("Path", on)
				end,
			},
			{ Kind = "Separator" },
			{
				Kind = "Button",
				Title = "Go",
				Icon = "arrowRight",
				Style = "Accent",
				Callback = function()
					goTo(toolbar:GetText("record"))
				end,
			},
		},
	})
	split = group:AddSplitter({ Height = "Fill", MinHeight = 240, SecondSize = 290, Min = 200, SecondMin = 245 })
	grid = split:AddDataGrid(split.First, {
		Height = "Fill",
		Compact = true,
		SelectionMode = "Extended",
		Columns = {
			{
				Id = "Id",
				Header = "ID",
				Width = 90,
				Icon = function()
					return "cube"
				end,
			},
			{ Id = "Name", Header = "Name", Width = "*", MinWidth = 132 },
			{
				Id = "State",
				Header = "State",
				Width = 72,
				Tone = function(value)
					return if value == "Stale" then "Warning" else "Secondary"
				end,
			},
			{ Id = "Bytes", Header = "Bytes", Width = 90, Align = Enum.TextXAlignment.Right },
			{ Id = "Path", Header = "Path", Width = 190, Hidden = true },
		},
		Key = function(row)
			return row.Id :: number
		end,
		DataSource = {
			Count = function()
				return TOTAL
			end,
			Get = function(_, i)
				return record(i)
			end,
			IndexOf = function(_, key)
				return position(key :: number)
			end,
		},
		Copy = function(text)
			toolbar:SetText("record", string.match(text, "^%d+") or "")
			report("Record number placed in the search box")
		end,
		SortChanged = function(id, direction)
			descending = direction == "Descending"
			report(id .. " · " .. direction)
		end,
		SelectionChanged = function(ids)
			report(string.format("%d selected", #ids))
			if ids[1] then
				visit(position(ids[1]))
			end
		end,
		RowMenu = function(i)
			return {
				{
					Title = "Inspect",
					Icon = "open",
					Accelerator = "Enter",
					Callback = function()
						grid:SetSelected({ i })
					end,
				},
				{ Separator = true },
				{
					Title = "Use as search",
					Icon = "search",
					Callback = function()
						toolbar:SetText("record", tostring(position(i)))
					end,
				},
			}
		end,
	})
	local side = split:Controls(split.Second)
	commands = side:AddCommandBar({
		Primary = {
			{
				Id = "back",
				Title = "Back",
				Icon = "arrowLeft",
				IconOnly = true,
				Disabled = true,
				Callback = function()
					step(-1)
				end,
			},
			{
				Id = "forward",
				Title = "Forward",
				Icon = "arrowRight",
				IconOnly = true,
				Disabled = true,
				Callback = function()
					step(1)
				end,
			},
			{
				Id = "pin",
				Title = "Bookmark",
				Icon = "bookmark",
				Toggle = true,
				Callback = function()
					bookmarks[current] = commands:IsChecked("pin")
					report(if bookmarks[current] then "Bookmark added" else "Bookmark removed")
				end,
			},
		},
	})
	side:AddToolbar({
		Items = {
			{
				Kind = "Input",
				Icon = "filter",
				Placeholder = "Filter properties",
				Changed = function(text)
					inspector:SetFilter(text)
				end,
			},
		},
	})
	inspector = side:AddPropertyGrid({
		Height = "Fill",
		Properties = {},
		EmptyIcon = "document",
		EmptyTitle = "Nothing selected",
		EmptyText = "Select a record to inspect it.",
		Copy = function(value)
			report("Value: " .. value)
		end,
		Toggled = function(_, open)
			expanded = open
			describe(current)
		end,
	})
	grid:SetSelected({ 1 })
	visit(1)
	report("Ready")
end

do
	local page = collections:AddTab({ Title = "Editing", Icon = "edit" })
	local group = page:AddSection({ Title = "Grouping and lazy data" })
	local output = group:AddSelectableTextBlock({
		Text = "Edit a label or choose a category.",
		Monospace = true,
		Tooltip = "Select this text to copy it.",
	})
	group:AddDataGrid({
		Height = 232,
		Items = {
			{ Kind = "Audio", Label = "Background music" },
			{ Kind = "Audio", Label = "Sound effects" },
			{ Kind = "Video", Label = "Display resolution" },
		},
		GroupBy = function(item)
			return tostring(item.Kind)
		end,
		Columns = {
			{ Id = "Kind", Header = "Category", Width = "Auto", Sortable = false },
			{
				Id = "Label",
				Header = "Label",
				Sortable = false,
				CommitEdit = function(row, value)
					row.Label = value
					output:SetText("Label updated to " .. value)
				end,
			},
		},
		Tooltip = "Double-click a label or press F2 to edit. Press Enter to save.",
	})
	group:AddTreeView({
		Title = "Categories",
		Nodes = { { Title = "Objects", HasChildren = true } },
		LoadChildren = function()
			return { { Title = "Parts" }, { Title = "Scripts" } }
		end,
		Callback = function(id)
			output:SetText("Category: " .. id)
		end,
	})

	local gestures = page:AddSection({ Title = "Gestures" })
	local step = 1
	local function show(i: number)
		step = i
		output:SetText("Step " .. i .. " of 20")
	end
	gestures:AddRepeatButton({
		Title = "Next step",
		Callback = function()
			show(step % 20 + 1)
		end,
	})
	gestures:AddSwipeControl({
		Title = "Swipe to move through steps",
		Left = {
			Title = "First",
			Callback = function()
				show(1)
			end,
		},
		Right = {
			Title = "Last",
			Callback = function()
				show(20)
			end,
		},
	})
end
