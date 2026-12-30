--!strict
local Theme = require(script.Core.Theme)
local Config = require(script.Core.Config)
local Fonts = require(script.Core.Fonts)
local Purgare = require(script.Core.Purgare)
local Nuntiare = require(script.Core.Nuntiare)
export type Purgare = Purgare.Purgare
export type Signal<T...> = Nuntiare.Signal<T...>
export type Connection = Nuntiare.Connection
export type DispatchMode = Nuntiare.DispatchMode
export type Palette = Theme.Palette
export type AccentRamp = Theme.AccentRamp
export type ConfigHandle = Config.Config
export type ConfigOptions = Config.Options
export type StorageAdapter = Config.StorageAdapter
export type Typeface = Fonts.Typeface
export type FontFile = Fonts.Face
export type FontOptions = Fonts.Options
export type FontHost = Fonts.Host
local Tab = require(script.Components.Tab)
export type BadgeKind = Tab.BadgeKind
export type BadgeValue = Tab.BadgeValue
export type TabOptions = Tab.Options
export type TabHandle = Tab.Tab
export type NavigationGroupOptions = Tab.GroupOptions
export type NavigationGroupHandle = Tab.Group
export type NavigationHeaderHandle = Tab.Header
export type NavigationSeparatorHandle = Tab.Separator
local Section = require(script.Components.Section)
local ThemePicker = require(script.Components.ThemePicker)
local ColorPicker = require(script.Components.ColorPicker)
export type SettingsCardOptions = Section.SettingsCardOptions
export type SettingsCardHandle = Section.SettingsCardHandle
export type SettingsExpanderOptions = Section.SettingsExpanderOptions
export type SettingsExpanderHandle = Section.SettingsExpanderHandle
export type ThemePickerOptions = ThemePicker.Options
export type ThemePickerHandle = ThemePicker.Handle
export type ColorPickerOptions = ColorPicker.Options
export type ColorPickerHandle = ColorPicker.Handle
export type ColorPaletteHandle = ColorPicker.PaletteHandle
export type ColorPaletteOptions = ColorPicker.PaletteOptions
local Dropdown = require(script.Components.Dropdown)
local Gallery = require(script.Components.Gallery)
local ListView = require(script.Components.ListView)
local LogView = require(script.Components.LogView)
local TreeView = require(script.Components.TreeView)
local TabView = require(script.Components.TabView)
local CommandBar = require(script.Components.CommandBar)
local Actions = require(script.Components.Actions)
local SplitView = require(script.Components.SplitView)
local ItemsRepeater = require(script.Components.ItemsRepeater)
local NavigationExtras = require(script.Components.NavigationExtras)
export type ControlOptions = Section.ControlOptions
export type HintOptions = Section.HintOptions
export type SectionLayout = Section.Layout
export type SectionHandle = Section.Section
export type MultiDropdownOptions = Dropdown.Multi
export type SingleDropdownOptions = Dropdown.Single
export type ListViewItem = ListView.Item
export type GalleryItem = Gallery.Item
export type TreeViewOptions = TreeView.Options & ControlOptions
export type TreeViewHandle = TreeView.Handle
export type ListViewOptions = ListView.Options & ControlOptions
export type LogViewOptions = LogView.Options & ControlOptions
export type LogViewHandle = LogView.Handle
export type LogEntry = LogView.Entry
export type LogLevel = LogView.Level
export type TreeNode = TreeView.Node
export type TabViewItemOptions = TabView.TabItemOptions
export type CommandItem = CommandBar.Command
export type CommandBarHandle = CommandBar.Handle
export type MenuFlyoutItem = Actions.MenuItem
export type MenuFlyoutOptions = Actions.MenuFlyoutOptions
export type CommandBarFlyoutOptions = CommandBar.FlyoutOptions
export type SplitViewOptions = SplitView.Options
export type ItemsRepeaterOptions<T = any> = ItemsRepeater.Options<T>
export type SegmentedItem = NavigationExtras.SegmentedItem
local InfoBar = require(script.Components.InfoBar)
export type InfoBarOptions = InfoBar.Options & ControlOptions
export type InfoBarHandle = InfoBar.Handle
local DataGrid = require(script.Components.DataGrid)
export type DataGridOptions = DataGrid.Options & HintOptions
export type DataGridHandle = DataGrid.Handle
export type DataGridColumn = DataGrid.Column
export type DataGridRow = DataGrid.Row
export type DataSource = DataGrid.Source
export type SortDirection = DataGrid.Direction
local Splitter = require(script.Components.Splitter)
export type SplitterOptions = Splitter.Options & ControlOptions
export type SplitterHandle = Section.SplitterHandle
local TextBlock = require(script.Components.TextBlock)
export type TextBlockOptions = TextBlock.Options & ControlOptions
export type TextBlockHandle = TextBlock.Handle
export type SelectableTextBlockOptions = TextBlockOptions
export type SelectableTextBlockHandle = TextBlockHandle
export type GridSplitterOptions = SplitterOptions
export type GridSplitterHandle = SplitterHandle
local Toolbar = require(script.Components.Toolbar)
export type ToolbarOptions = Toolbar.Options & ControlOptions
export type ToolbarHandle = Toolbar.Handle
export type ToolbarItem = Toolbar.Item
local StatusBar = require(script.Components.StatusBar)
export type StatusSegment = StatusBar.Segment
export type StatusBarOptions = StatusBar.Options
export type StatusBarHandle = StatusBar.Handle
local PropertyGrid = require(script.Components.PropertyGrid)
export type PropertyGridOptions = PropertyGrid.Options & ControlOptions
export type PropertyGridHandle = PropertyGrid.Handle
export type Property = PropertyGrid.Property
local ScrollViewer = require(script.Components.ScrollViewer)
export type ScrollViewerOptions = ScrollViewer.Options & ControlOptions
export type ScrollViewerHandle = ScrollViewer.Handle
local Gestures = require(script.Components.Gestures)
export type SwipeAction = Gestures.SwipeAction
export type SwipeControlOptions = Gestures.SwipeOptions & ControlOptions
export type SwipeControlHandle = Gestures.SwipeHandle
export type SemanticZoomOptions = Gestures.ZoomOptions & ControlOptions
export type SemanticZoomHandle = Gestures.ZoomHandle
export type RepeatButtonOptions = Gestures.RepeatOptions & ControlOptions
export type RepeatButtonHandle = { Destroy: (unknown) -> () }
export type ScrollAnnotation = ScrollViewer.Annotation
local Feedback = require(script.Components.Feedback)
local TeachingTip = require(script.Components.TeachingTip)
export type ProgressBarOptions = Feedback.ProgressOptions
export type ProgressState = Feedback.ProgressState
export type TeachingTipOptions = TeachingTip.Options
export type ExpanderOptions = Section.ExpanderOptions
local Window = require(script.Components.Window)
export type WindowOptions = Window.Options
export type AppearanceSettings = Window.AppearanceSettings
export type Backdrop = Window.Backdrop
export type NotificationPosition = Window.NotificationPosition
export type WindowPlacement = Window.Placement
export type ThemeName = Theme.Name
export type WindowHandle = Window.Window
export type SearchOptions = Window.SearchOptions
export type FlyoutOptions = Window.FlyoutOptions
return table.freeze({
	CreateWindow = function(_self: unknown, options: Window.Options): Window.Window
		return Window.new(options)
	end,
	-- Sets the text font for every window created afterwards, or Builder Sans with nil. Yields while
	-- the font loads. Returns false and the reason if Roblox cannot load it, and keeps the old font.
	SetFont = function(_self: unknown, font: Fonts.Typeface?): (boolean, string?)
		assert(Window.count() == 0, "Set the font before creating a window")
		if font then
			local ok, problem = Fonts.preload(font)
			if not ok then
				return false, problem
			end
		end
		Theme.setTypeface(if font then font.Family else nil, if font then font.Scale else nil)
		return true, nil
	end,
	Version = "0.3.1",
	Theme = Theme,
	Config = Config,
	Fonts = Fonts,
	Purgare = Purgare,
	-- The earlier name, for scripts that still use it.
	Maid = require(script.Core.Maid),
	Nuntiare = Nuntiare,
	Creator = require(script.Core.Creator),
})
