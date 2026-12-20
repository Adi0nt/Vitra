--!strict
local Theme = require(script.Core.Theme)
local Config = require(script.Core.Config)
export type Palette = Theme.Palette
export type AccentRamp = Theme.AccentRamp
export type ConfigHandle = Config.Config
export type ConfigOptions = Config.Options
export type StorageAdapter = Config.StorageAdapter
local Tab = require(script.Components.Tab)
export type BadgeKind = Tab.BadgeKind
export type BadgeValue = Tab.BadgeValue
export type TabOptions = Tab.Options
export type TabHandle = Tab.Tab
local Section = require(script.Components.Section)
local Dropdown = require(script.Components.Dropdown)
local ListView = require(script.Components.ListView)
local TreeView = require(script.Components.TreeView)
local TabView = require(script.Components.TabView)
local CommandBar = require(script.Components.CommandBar)
local Actions = require(script.Components.Actions)
local SplitView = require(script.Components.SplitView)
local ItemsRepeater = require(script.Components.ItemsRepeater)
local NavigationExtras = require(script.Components.NavigationExtras)
export type SectionHandle = Section.Section
export type MultiDropdownOptions = Dropdown.Multi
export type SingleDropdownOptions = Dropdown.Single
export type ListViewItem = ListView.Item
export type TreeNode = TreeView.Node
export type TabViewItemOptions = TabView.TabItemOptions
export type CommandItem = CommandBar.Command
export type MenuFlyoutItem = Actions.MenuItem
export type MenuFlyoutOptions = Actions.MenuFlyoutOptions
export type CommandBarFlyoutOptions = CommandBar.FlyoutOptions
export type SplitViewOptions = SplitView.Options
export type ItemsRepeaterOptions<T = any> = ItemsRepeater.Options<T>
export type SegmentedItem = NavigationExtras.SegmentedItem
local Window = require(script.Components.Window)
export type WindowOptions = Window.Options
export type WindowHandle = Window.Window
return table.freeze({
	CreateWindow = function(_self: unknown, options: Window.Options): Window.Window
		return Window.new(options)
	end,
	Version = "0.1.0",
	Theme = Theme,
	Config = Config,
	Maid = require(script.Core.Maid),
	Creator = require(script.Core.Creator),
})
