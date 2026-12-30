# Vitra

A **WinUI 3** UI library for **Roblox** written in strict Luau — featuring Dark, Light, four contrast themes and 15 color themes, calibrated Windows 11 accent ramps, embedded Fluent System Icons, WinUI timing and motion, responsive desktop-to-phone layouts, and 72 components.

**Version:** [`0.3.1`](https://github.com/Adi0nt/Vitra/releases/tag/v0.3.1) · **License:** [MIT](LICENSE) · **[Documentation](https://adi0nt.github.io/Vitra/)**

---

## Preview

| Dark Theme | Light Theme |
| :---: | :---: |
| ![Vitra dark theme on General page](docs/screenshots/01-general.jpg) | ![Vitra light theme on Library page](docs/screenshots/08-library-p2-light.jpg) |
| **Accent Title Bar & Swatches** | **MenuFlyout Overlay** |
| ![Vitra appearance page with accent title bar](docs/screenshots/02-appearance-accentbar-dark.jpg) | ![Vitra MenuFlyout overlay in dark mode](docs/screenshots/09-menuflyout-dark.jpg) |
| **Overlay navigation** | **Document tabs** |
| ![Minimal navigation opened over the page](docs/screenshots/18-navigation-overlay-light.jpg) | ![Document tabs with scroll buttons on a narrow window](docs/screenshots/19-document-tabs-light.jpg) |
| **JSON editor** | **Disabled controls** |
| ![JSON editor with colored keys, strings, numbers and literals](docs/screenshots/20-json-editor-dark.jpg) | ![Volume slider disabled while music is off](docs/screenshots/22-disabled-light.jpg) |

More captures (Shortcuts, Practice, Schedule, Explore, combo box, CommandBarFlyout, focus rings, accent presets, and responsive phone/narrow layouts) are available in [`docs/screenshots/`](docs/screenshots/).

## Highlights

- **72 components** — 62 section controls (63 entry points including the GridSplitter alias) plus `StatusBar`, `Window`, `Tab`, `Section`, `Dialog`, `Notification`, `TeachingTip`, `MenuFlyout`, `CommandBarFlyout`, and `Flyout`.
- **WinUI 3 theming & accents** — Dark, Light, the four Windows contrast themes and 15 color themes such as Dracula, Nord and Catppuccin Mocha. Optional accent title bar and borders, HSL accent ramp calibrated against 10 captured Windows 11 palettes, and exact `Vitra.AccentRamp` passthrough.
- **Zero-upload Fluent icons** — 93 embedded Microsoft Fluent System Icons masks (68 distinct symbols and 25 filled variants) rendered via shared 40×40 `EditableImage` instances, with vector-drawing fallbacks.
- **Native engine features with fallbacks** — Automatic load-time detection for `UIShadow`, inner `UIStroke` borders, and conical `UIGradient` progress rings with layered backdrops and optional Studio acrylic previews.
- **Responsive & accessible** — 1920×1080 reference scaling, narrow-window reflow (`< 350 px`), compact and minimal navigation modes, touch-only target sizing, shared theme-aware keyboard/gamepad focus rings, and modal focus trapping.
- **Built on [Struere](https://github.com/struere)** — Seven small libraries, all embedded in the one file, cover state (`Fluere`), cleanup (`Purgare`), signals (`Nuntiare`), animation (`Movere`), shortcuts and dragging (`Premere`), long lists (`Volvere`) and color (`Tingere`).
- **Custom fonts** — Load Selawik, Segoe UI or any other `.ttf` or `.otf` file at runtime through the [sUNC](https://docs.sunc.io/) file functions, with text sizes matched automatically.
- **Optional persistence** — Explicit `Vitra.Config` JSON save/load API with pluggable storage; Vitra never persists settings automatically.
- **Strict Luau & offline tests** — Tested with Lune 0.11.2 (`Foundation`, `WindowLayout`, and full simulated `Window` + demo runs).

## Contents

- [Installation & Quick Start](#installation--quick-start)
- [Window](#window)
- [Tabs](#tabs)
- [Sections & Controls](#sections--controls)
- [Overlays](#overlays)
- [Theming & Accent Colors](#theming--accent-colors)
- [Settings Persistence (`Vitra.Config`)](#settings-persistence-vitraconfig)
- [Icons, Motion & Engine Features](#icons-motion--engine-features)
- [State, Sizing & Core Conventions](#state-sizing--core-conventions)
- [Development, Building & Testing](#development-building--testing)
- [Demo Place](#demo-place)
- [Project Layout](#project-layout)
- [Third-Party Notices](#third-party-notices)
- [Credits](#credits)
- [License](#license)

## Installation & Quick Start

Download **one** standalone file from the [latest release](https://github.com/Adi0nt/Vitra/releases/latest), or take it from `dist/`, and place it in `ReplicatedStorage` as a single `ModuleScript` named `Vitra`:

- **`dist/Vitra.rbxm`** — Insert directly into `ReplicatedStorage`.
- **`dist/Vitra.luau`** — Paste into a single `ModuleScript` named `Vitra` in `ReplicatedStorage`.

Both contain the complete library with no child scripts. Keep your `LocalScript` separate in `StarterPlayerScripts`.

```luau
local Vitra = require(game:GetService("ReplicatedStorage"):WaitForChild("Vitra"))

local window = Vitra:CreateWindow({
    Title = "Vitra",
    Subtitle = "Workspace settings",
    Theme = "Dark",
    Size = Vector2.new(760, 540),
    Resizable = true,
})

local tab = window:AddTab({ Title = "General", Icon = "settings" })
local section = tab:AddSection({ Title = "Audio" })
local status = section:AddParagraph({ Title = "Music", Description = "Enabled" })

local music = section:AddToggle({
    Title = "Play music",
    Default = true,
    Callback = function(on: boolean)
        status:SetDesc(if on then "Enabled" else "Muted")
    end,
})

section:AddButton({
    Title = "Mute",
    Style = "Standard",
    Callback = function()
        music:SetValue(false)
    end,
})
```

For Rojo-managed projects, `default.project.json` builds the modular library from `src/`.

## Window

```luau
local window = Vitra:CreateWindow({
    Title = "Vitra",
    Subtitle = "Workspace settings",
    Theme = "Dark",
    Size = Vector2.new(760, 540),
    Resizable = true,
})
```

Only `Title` is required. Key options:

- `Subtitle`, `Icon` (image URL or built-in icon such as `vitra:settings`), `Theme` (`"Dark"` by default, or any of the [built-in themes](#built-in-themes)), `Accent` (`Color3 | Vitra.AccentRamp`), `AccentTitleBar` (`boolean`, default `false`).
- `Backdrop` (`"Solid"` by default, `"Mica"` or `"Acrylic"`), `GlassBlur`, `TransparencyEffects`, `Motion` and `AppearanceChanged(settings)`. See [appearance settings](#appearance-settings).
- `Size` (`Vector2`, logical pixels), `Scale` (`0.65`–`2`, or automatic from safe area), `Resizable`, `SidebarCollapsed`.
- `Profile` (`{ Name, Detail, Image }` for the expanded navigation pane).
- `BackButton` (`boolean`) adds a title bar back button that returns through visited pages, also on Alt+Left.
- `Search` (`true` or `{ Placeholder, Suggestions, Callback, QuerySubmitted }`) adds a [title bar search box](#title-bar-search).
- `Parent` (defaults to local `PlayerGui`), `DisplayOrder` (defaults to `1` so mobile movement controls stay behind the window; set `0` to share the default layer).
- `ToggleKey` (`Enum.KeyCode` or a mouse `Enum.UserInputType` — ignores key presses while typing in a `TextBox`, capturing a keybind, or when the event is already game-processed).
- `NotificationPosition` (`"BottomRight"` by default, `"BottomLeft"`, `"Bottom"`, `"TopRight"`, `"TopLeft"` or `"Top"`).
- `PlacementChanged(placement)` runs after the player moves, resizes, maximizes or restores the window. See [window placement](#window-placement).

### Window behavior & methods

- Drag the title bar to move, double-click the title bar to toggle maximize (when resizable), drag any edge or corner to resize, and use caption controls to toggle navigation, minimize, restore, or close.
- Below `560 px` the pane becomes a `48 px` icon rail. Below `420 px` the menu button replaces the rail. Short windows under `400 px` tall enter compact mode below `760 px` wide. Opening either collapsed mode overlays the page without changing its width. Choose a tab, click outside the pane, or press Escape to close it.
- Maximized windows fill the safe area with square outer corners and no shadow. Restoring brings back the previous bounds.
- Clicking or tapping a window brings it to the front among Vitra windows with the same parent and requested `DisplayOrder`. Higher requested layers stay above lower ones. Vitra assigns consecutive display orders where layers would otherwise overlap. Inactive windows dim their captions and shadows.
- Selected navigation items use filled icons where available. Vertical page scrollbars fade at rest and widen on pointer approach. Document tabs share their selected surface with the page and show scroll arrows when space runs out.
- The window fits inside the safe area with a preferred minimum of `320 × 240 px`.
- **PlayerList caveat:** When a window is maximized full-width in Roblox experiences with `Enum.CoreGuiType.PlayerList` enabled, Roblox's top-right PlayerList can overlap and intercept clicks on the caption controls. Hide `PlayerList` if full-width maximized windows are desired.
- **Methods:** `AddStatusBar`, `AddTab`, `AddGroup`, `AddHeader`, `AddSeparator`, `SelectTab(index | title | tab)`, `GetSelectedTab`, `GetAppearance`, `ApplyAppearance`, `GetPalette`, `GetTransparencyEffects`, `SetTheme`, `GetTheme`, `SetAccent(color | ramp | nil)`, `GetAccent`, `GetResolvedAccent`, `SetAccentTitleBar`, `GetAccentTitleBar`, `SetTitle`, `SetVisible`, `IsVisible`, `SetMinimized`, `SetSidebarCollapsed`, `SetToggleKey(key | nil)`, `GetToggleKey`, `SetNotificationPosition`, `GetPlacement`, `SetPlacement`, `Notify`, `Dialog`, `TeachingTip`, `MenuFlyout`, `CommandBarFlyout`, `Flyout`, `AddAccelerator`, `GoBack`, `CanGoBack`, `Destroy`.
- **Signals (`Nuntiare` `"Snapshot"` mode):** `window.AppearanceChanged`, `window.PlacementChanged`, `window.TabChanged`, and `window.Destroying` (also exported as `Vitra.Nuntiare` and `Vitra.Signal<T...>`). Passing `AppearanceChanged` or `PlacementChanged` in `CreateWindow` options connects to the corresponding signal automatically.
- **Mount frames:** `window.Content` and `window.Navigation`. Closing fires `window.Destroying` and destroys the window and its descendants.
- **Exported Luau types:** `Purgare`, `Signal`, `Connection`, `DispatchMode`, `Palette`, `AccentRamp`, `BadgeKind`, `BadgeValue`, `TabOptions`, `TabHandle`, `NavigationGroupOptions`, `NavigationGroupHandle`, `NavigationHeaderHandle`, `NavigationSeparatorHandle`, `SearchOptions`, `FlyoutOptions`, `SectionHandle`, `WindowOptions`, `WindowHandle`, `WindowPlacement`, `NotificationPosition`, `SingleDropdownOptions`, `MultiDropdownOptions`, `ListViewItem`, `TreeNode`, `TabViewItemOptions`, `CommandItem`, `CommandBarHandle`, `MenuFlyoutItem`, `MenuFlyoutOptions`, `CommandBarFlyoutOptions`, `SplitViewOptions`, `InfoBarOptions`, `InfoBarHandle`, `ItemsRepeaterOptions`, `LogViewOptions`, `LogViewHandle`, `LogEntry`, `LogLevel`, `ConfigHandle`, `ConfigOptions`, `StorageAdapter`, and `SegmentedItem`.

### Window placement

`window:GetPlacement()` returns the restored bounds in logical pixels as a JSON-ready table: `X`, `Y`, `Width`, `Height` and `Maximized`. `X` and `Y` are missing while the window is still centered. Pass it back to `SetPlacement` to reopen the window where the player left it. Bounds that no longer fit are moved inside the safe area.

```luau
local window = Vitra:CreateWindow({
    Title = "Vitra",
    PlacementChanged = function(placement) saved = placement end,
})
if saved then window:SetPlacement(saved) end
```

## Tabs

```luau
local appearance = window:AddTab({ Title = "Appearance", Icon = "brush" })
local palette = window:AddTab({ Title = "Palette", Badge = 3, BadgeKind = "Accent" })
palette:Select()
print(palette:IsSelected())
palette:Destroy()
```

- The first tab opens automatically.
- Use `window:AddTab({ Title = "Settings", Columns = 2 })` for dense pages. Sections alternate between two independent stacks when the page has at least 816 logical pixels available after margins. Narrower pages return to one column in creation order. The default is one column.
- Set `FullWidth = true` for tool pages. Sections then span the page instead of stopping at `1000 px`, and a control with `Height = "Fill"` takes the remaining height.
- `Icon` accepts a built-in name, `vitra:<name>`, or a Roblox image string; omitting it shows the title's initial.
- Supports WinUI-style InfoBadges via `Badge` (`number | "dot"`) and `BadgeKind` (`"Accent" | "Info" | "Success" | "Warning" | "Error"`), or `tab:SetBadge(value, kind)` / `tab:GetBadge()`. Badges sit on the right when expanded and overlay the icon when collapsed.
- `tab.Content` is a vertical `ScrollingFrame` sorted by `LayoutOrder` that preserves scroll position across selections.
- Removing the selected tab automatically selects the next entry (or the previous one at the end).

### Categories and groups

```luau
window:AddHeader("Workspace")
window:AddTab({ Title = "Home", Icon = "home" })
window:AddSeparator()

local settings = window:AddGroup({ Title = "Settings", Icon = "settings", Expanded = true })
settings:AddTab({ Title = "Audio", Icon = "volume" })
settings:AddTab({ Title = "Video" })
```

- Items appear in the order they are added. A group's pages stay under it, even if added later.
- Clicking a group opens or closes it. `Expanded` defaults to `false`.
- `group:AddGroup(options)` puts a group inside a group. Each level is indented a step further.
- `Page = true` makes the group a page too, with its content on `group.Page`. The first click shows the page and opens the group, later clicks fold it, and its arrow folds it without leaving the current page. `Columns` and `FullWidth` apply to that page.
- Group handles have `Page`, `AddTab`, `AddGroup`, `SetExpanded`, `IsExpanded` and `Destroy` (which also destroys everything inside). Header handles have `SetTitle` and `Destroy`; separator handles have `Destroy`.
- Selecting a page in a closed group from code or search opens the groups around it. While a group is closed, it shows the selection indicator for its page.
- On the icon rail and in `NavigationMode = "Top"`, clicking a group opens its pages in a menu, with groups inside it as submenus. Headers and separators are hidden there.

### Title bar search

```luau
local window = Vitra:CreateWindow({
    Title = "Vitra",
    Search = {
        Placeholder = "Search pages",
        Suggestions = { "Reset volume" },
        QuerySubmitted = function(query: string)
            print(query)
        end,
    },
})
```

- Every page title is suggested automatically. Choosing one, or pressing Enter on part of a title, opens that page.
- `Suggestions` adds your own entries; handle them in `QuerySubmitted`. `Callback` receives the text as it changes.
- Up and Down move through the list, Enter chooses, Escape closes, and Ctrl+F focuses the box.
- When the title bar is too narrow for the box, a search button opens it over the title.

## Sections & Controls

Use `tab:AddSection({ Title = "Audio", Description = "Choose your output device and volume." })` for a heading with a muted, wrapping caption. Both fields are optional. Use `tab:AddSection()` for cards without a header. Page titles stay visible while scrolling. Section headers and cards are centered and capped at `1000 px` logical width on maximized/ultrawide windows while keeping the scrollbar at the window edge.

- Each row is its own card with a 4 px gap, as in Windows Settings. `Layout = "Group"` joins a section's rows into one card with dividers, which is also the default on `FullWidth` pages. Pass `Layout = "Cards"` to separate them there.
- Long setting titles wrap above their descriptions. Range sliders reserve space for both formatted endpoints and move the readout above the track when space is tight.
- Multi-select dropdowns show a count such as `5 selected` when the selected names do not fit. `GetValue()` still returns the full selection.
- `Editable = true` turns a single-select dropdown into a text field. Typing lists matching entries, the arrow opens all of them, and Enter or leaving the field commits. Text that matches an entry in any capitals takes that entry; other text is kept as typed, so check it in `Callback`. Blank text restores the last value.
- Settings rows accept optional `Description` and `Icon`. Use `Label` on button rows to show a separate setting name with a trailing action.
- Controls reflow below their labels when a card is narrower than `350 px`.
- Every component handle exposes `:Destroy()`, `:SetVisible(visible)`, and `:IsVisible()` (hiding a row closes its gap, or moves the dividers in a group).
- `Disabled = true` creates a control disabled, and `:SetEnabled(enabled)` and `:IsEnabled()` change or read it later. A disabled row uses WinUI's disabled colors, ignores the pointer, keyboard shortcuts and controllers, and ends a drag or held key. Your code can still call `SetValue`. Disabling an expander disables everything inside it. `AddCommandBar` and `AddToolbar` enable items by ID instead, and the `Disabled` option of `AddDataGrid` is a function that picks rows.
- Value controls expose `:GetValue()` and `:SetValue()`.
- Give a slider or dropdown a `Switch` when it is the only setting of a feature that can be turned off, so both fit on one card. The control is dimmed while the switch is off and can still be set. Use `AddSettingsExpander` when the feature has more settings.
- Paragraphs support `:SetTitle()`, `:SetDesc()`, `RichText`, and `Alignment`.

### Built-in icons

Tabs, window titles, rows, paragraphs, and menu items accept bare built-in names, `vitra:<name>`, or Roblox image strings (`rbxassetid://`, `rbxthumb://`, `rbxasset://`, `http://`, `https://`). Empty strings render no icon.

- **Fluent masks:** `settings`, `person`, `edit`, `people`, `music`, `volume`, `globe`, `keyboard`, `brush`, `bell`, `monitor`, `menu`, `search`, `check`, `close`, `minimize`, `info`, `warning`, `down`, `chevronRight`, `chevronLeft`, `more`, `lightbulb`, `grid`, `list`, `eye`, `eyeOff`, `home`, `folder`, `save`, `delete`, `lock`, `shield`, `color`, `add`, `refresh`, `copy`, `link`, `star`, `calendar`, `clock`, `arrowLeft`, `arrowRight`, `play`, `pause`, `stop`, `filter`, `history`, `bookmark`, `code`, `database`, `document`, `bug`, `cube`, `tag`, `braces`, `text`, `number`, `checkbox`, `table`, `pin`, `plug`, `open`, `checkCircle`, `errorCircle`, `caretDown`, `caretLeft`, `caretRight` (plus filled variants for `history`, `bookmark`, `code`, `database`, `document`, `bug`, `cube`, `plug`, `pin`, `star`, `monitor`, `keyboard`, `brush`, `calendar`, `search`, `folder`, `settings`, `home`, `person`, `bell`, `globe`, `grid`, `music`, `shield`, and `check`). Append `Filled` to request one explicitly.
- **Flipped masks:** `up`, `caretUp`.
- **Vector glyphs:** `sword`, `wind`.
- **Aliases:** `user` → `person`, `earth` / `world` → `globe`.

### Section control reference

#### Selection & Input

| Method | Options (in addition to `Title`) | Callback / Notes |
| --- | --- | --- |
| `AddToggle` | `Default` | `boolean` |
| `AddCheckBox` | `Default` | `boolean` |
| `AddRadioButtons` | `Values` (unique strings), `Default` (first item if omitted) | Selected string |
| `AddToggleButton` | `Label`, `Default`, `Icon`, `Description` | `boolean` |
| `AddSlider` | `Min`, `Max`, `Default`, `Rounding` (0–6 decimal places), `Switch` (`{ Default, Callback(on) }`) | `number`. `Switch` puts a toggle switch beside the slider (`:SetOn(on)`, `:IsOn()`). |
| `AddRangeSlider` | `Min`, `Max`, `DefaultLow`, `DefaultHigh`, `Rounding`, `Icon`, `Description` | `low, high` numbers |
| `AddNumberBox` | `Min`, `Max`, `Step` (default `1`), `Default`, `Integer` | `number` |
| `AddRatingControl` | `Default` (0–5) | Whole number (`0` clears) |
| `AddDropdown` | `Values`, `Default`, `Multi`, `Search`, `Editable`, `Placeholder`, `Switch` (`{ Default, Callback(on) }`) | String or list of strings. Supports `:SetValues(values, preserveSelection?)` and `:GetValues()`. `Placeholder` is shown while nothing is chosen. `Switch` works as it does on a slider. |
| `AddInput` | `Default`, `Placeholder`, `Numeric`, `Finished` | String (including numeric input) |
| `AddPasswordBox` | `Default`, `Placeholder`, `Finished` | String (visual masking only; `:SetRevealed()` / `:IsRevealed()`) |
| `AddTextArea` | `Default`, `Placeholder`, `MaxLength`, `Height`, `Finished`, `Description` | String |
| `AddJsonEditor` | `Description`, `Default` (JSON string, default `"{}"`), `Height` | Validated JSON string with Format / Revert / Apply, line & column errors, syntax colors for keys, strings, numbers and literals (drafts up to 16,000 characters), and explicit multiline scrolling (`:GetDraft()`, `:SetDraft()`, `:Validate()`, `:Format()`, `:Apply()`, `:Revert()`) |
| `AddAutoSuggestBox` | `Placeholder`, `Default`, `Suggestions` | Live text (`Callback`) and selection/Enter (`QuerySubmitted`) |
| `AddTagBox` | `Default` (`{ string }`), `Placeholder`, `MaxTags`, `Description` | Updated list of tag strings |
| `AddKeybind` | `Default` (`KeyCode` or `MouseButton1–3`), `Mode` (`"Toggle" \| "Hold"`) | Active `boolean` |
| `AddThemePicker` | `Title`, optional `Themes`, `Default`, `Callback(name)` | Selectable miniature windows. `SetValue(name, true)` updates silently. |
| `AddColorPalette` | `Colors` (`{ { Name, Color } }`), optional `Default`, `ShowAccent`, `ShowRecent` and `SetRecentColors({color, ...})` | `Color3` (`SetValue(color, true)` updates silently; `nil` clears check mark) |
| `AddColorPicker` | `Default` (`Color3`), optional `Transparency` (`0`–`1`), `ButtonText`, `Confirm` | `Color3, transparency`. With confirmation, Done commits the preview and dismissal discards it. `SetValue(color, transparency, true)` updates silently. |

#### Date & Time

| Method | Options (in addition to `Title`) | Callback / Notes |
| --- | --- | --- |
| `AddCalendarView` | `Default` (`YYYY-MM-DD`, 1900–2100) | ISO date string. Browsing months preserves selection; Today selects local date. |
| `AddDatePicker` | `Default` (`YYYY-MM-DD`, 1900–2100), `Icon`, `Description` | ISO date string. Month/year changes clamp the day; the check button commits. |
| `AddCalendarDatePicker` | `Default` (`YYYY-MM-DD`, 1900–2100), `Icon`, `Description` | ISO date string |
| `AddTimePicker` | `Default` (`HH:MM`, 24-hour), `Icon`, `Description` | 24-hour time string |

#### Actions, Menus & Layout

| Method | Options (in addition to `Title`) | Callback / Notes |
| --- | --- | --- |
| `AddButton` | `Style` (`"Standard" \| "Accent"`) | Activating `TextButton`, usable as a flyout `Anchor` |
| `AddHyperlinkButton` | `Callback` for an in-app action | No arguments |
| `AddDropDownButton` | `Label`, `Items`, `Icon`, `Description`, `Style` | Each item has its own `Callback` |
| `AddSplitButton` | `Label`, `Items`, `Icon`, `Description`, `Style` | Primary action + per-item `Callback` |
| `AddToggleSplitButton` | `Label`, `Title`, `Items`, `Icon`, `Description`, `Default` | `boolean` via `GetValue`, `SetValue`, and `Callback`. Menu actions run independently. |
| `AddMenuBar` | `Menus` (each has `Title` and nonempty `Items` with `Title`, optional `Icon`, `Accelerator`, `Callback`) | Each action runs after its menu closes |
| `AddCommandBar` | Optional `Title`, `Primary`, `Secondary` (`{ Id, Title, Icon, IconOnly, Disabled, Toggle, Checked, Accelerator, Tooltip, Callback }`) | Each command has its own `Callback`. `:SetEnabled(id, enabled)`, `:IsEnabled(id)`, `:SetChecked(id, checked)`, `:IsChecked(id)`. |
| `AddSettingsCard` | `Title`, `Icon`, `Description`, `Action` and `Callback`, or `Trailing(frame, owner, paint)`. `Clickable = true` makes the whole card run `Callback` and shows `ActionIcon` (a chevron by default) | `Content` holds the trailing control. The control moves below the label on narrow pages. |
| `AddSettingsExpander` | `Title`, `Icon`, `Description`, optional `Trailing`, `Default`, `Callback` | Boolean. Add indented rows to `Content`. |
| `AddExpander` | `HeaderBuilder(frame)`, `Description`, `Icon`, `Default` (expanded when `true`) | `boolean`. Exposes `Content` for nested section controls (excluding nested expanders). |
| `AddSplitView` | Optional `Title`, `PaneTitle`, `PaneWidth`, `Resizable`, `MinWidth`, `MaxWidth`, `Resized`, `Height`, `DefaultOpen`, `DisplayMode` (`"Inline" \| "Overlay"`) | Pane open `boolean`. Auto-overlays and collapses below `380 px`. Exposes `Pane`, `Content`, `:IsOpen()`, `:SetOpen()`. |
| `AddParagraph` | `Icon`, `Description`, `RichText`, `Alignment` (`"Left" \| "Center" \| "Right"`) | Display only (`:SetTitle()`, `:SetDesc()`) |
| `AddDivider` | Optional `Title`, `RichText`, `Alignment` | A line between cards, or a thin band between joined rows, when untitled; compact muted subheader when titled (`:SetTitle()`). |

#### Navigation, Collections & Status

| Method | Options (in addition to `Title`) | Callback / Notes |
| --- | --- | --- |
| `AddSelectorBar` | `Values` (unique strings), `Default` (first item if omitted) | Selected string |
| `AddSegmented` | `Values` (strings or `{ Title, Icon }`), `Default`, `Icon`, `Description` | Selected label string |
| `AddBreadcrumbBar` | Optional `Title`, `Items` | Clicked item string and 1-based index |
| `AddPipsPager` | `Count`, `Default`, `Wrap`, `Icon`, `Description` | 1-based page index |
| `AddTabView` | Optional `Title`, `Tabs` (`{ Id, Title, Icon, Body, Closable }`), `Default`, `Height`, `OnAdd` | Selected tab id string |
| `AddListView` | Optional `Title`, `Items` (`{ Id, Title, Description, Detail, Icon }`), `Multi`, `Default`, `Height`, `EmptyText`, `CanReorder`, `Reordered` | Selected id string or list of ids (`:GetSelected()`, `:SetSelected()`, `:SetItems()`, `:GetOrder()`) |
| `AddTreeView` | Optional `Title`, `Nodes` (`{ Id, Title, Icon, Expanded, Children, HasChildren, LoadChildren }`), `Default` | Selected node id/title and node table (`:GetSelected()`, `:SetSelected()`, `:SetNodes()`) |
| `AddGridView` / `AddFlipView` | `Title`, nonempty `Items` (`{ Id, Title, Icon?, Description? }`), `Default` (first ID if omitted; IDs unique). GridView also takes `CanReorder` and `Reordered` | Selected ID via `GetValue`, `SetValue`, and `Callback`. `:GetOrder()` returns the IDs. |
| `AddItemsRepeater` | Optional `Title`, `Items`, `Layout` (`"Stack" \| "Wrap"`), `Gap`, `Height`, `ItemHeight`, `ItemWidth`, `MeasureItem`, `EmptyText`, `ItemBuilder` (`(scope, item, index) -> GuiObject?`) | Managed per item via child `Purgare` (`:GetItems()`, `:SetItems()`) |
| `AddPersonPicture` | `Title`, `Description`, `Image`, `Badge`, `BadgeKind` | Shows initials while loading or a person icon when blank. `:SetTitle`, `:SetDesc`, `:SetImage`, `:SetBadge`, `:GetBadge`. |
| `AddInfoBadge` | `Title`, `Icon`, `Value` (`number \| "dot" \| nil`), `Kind` | Counts above 99 display as `99+`. `:SetValue(value, kind?)`, `:GetValue()`. |
| `AddInfoBar` | `Content`, `Type`, `Closable`, `Closed` | `Closed` fires once on dismissal. `:SetTitle(title)`, `:SetContent(message)`, `:SetType(type)`, `:Close()`, `:Destroy()`. |
| `AddProgressBar` | `Default` (0–100), `Indeterminate`, `State` (Normal, Paused, Error) | Display only (`:SetIndeterminate()` / `:IsIndeterminate()`) |
| `AddProgressRing` | `Default` (0–100), `Indeterminate` | Display only (`:SetIndeterminate()`) |

#### Data and inspection

| Method | Options | Handle |
| --- | --- | --- |
| [AddToolbar](docs/Toolbar.md) | `Items` with search, input, dropdown, button, toggle, separator or spacer | Read and set text, checked and enabled state |
| [AddDataGrid](docs/DataGrid.md) | `Columns`, `Items` or `DataSource`, `Height`, `Key`, `SelectionMode`, `SortChanged`, `RowMenu`, `Copy`, `FrozenColumns`, `GroupBy`, `DragSelect` | Sort, select, resize, hide columns, copy, scroll, refresh |
| [AddSplitter / AddGridSplitter](docs/Splitter.md) | `Horizontal`, `Height`, `Size` or `SecondSize`, `Min`, `Max`, `SecondMin`, `Resized` | Controls in either pane, reset and resize |
| [AddPropertyGrid](docs/PropertyGrid.md) | `Properties`, `Height`, `Copy`, `Toggled`, `PropertyMenu` | Set and filter properties, expand categories, copy values |
| [Window:AddStatusBar](docs/StatusBar.md) | `Segments` with text, icon, kind, progress, busy state or separator | Replace segments or remove footer |
| AddTextBlock / AddSelectableTextBlock | `Text`, `Height`, `Copy`, `Monospace`, `Selectable` | Get, set and copy text |
| AddLogView | Optional `Title`, `Items` (`{ Level, Text, Time, Count }`, where `Level` is `"Info"`, `"Warning"` or `"Error"`), `Height`, `EmptyText`, `Copy(entries)`, `Cleared()` | `:SetItems(entries)`, `:GetShown()`, `:SetLevelShown(level, shown)`, `:IsLevelShown(level)`, `:SetPaused(paused)`, `:IsPaused()` |
| AddScrollViewer | `Height`, `Direction`, `CanvasSize`, `Annotations`, `RefreshRequested`, `PullThreshold` | `View`, `Content`, `:ScrollTo(Vector2)`, `:SetAnnotations(marks)`, `:Refresh()`, `:IsRefreshing()` |
| AddRepeatButton | `Title`, `Callback`, `Accent`, `Delay`, `Interval` | Fires on press, then every 0.08 seconds after a 0.4 second delay by default |
| AddSwipeControl | `Title`, `Left`, `Right`, `Height` | Reveal an action with a drag, arrow key or `:Open("Left")`. Each action has a `Title` and `Callback`. Use `:Close()` to dismiss. |
| AddSemanticZoom | `Height`, `ZoomedOut`, `Changed` | Populate `Detail` and `Overview` frames. Pinch, Ctrl+wheel, the toggle or `:SetZoomedOut(boolean)` switches views. Read `:IsZoomedOut()`. |

A log view wraps its messages in the code font, tints warnings and errors, and draws only the lines in view. Its bar shows how many messages each level has, and pressing a level hides or shows it. The view follows new messages until the player scrolls up. Pausing holds the list until it is resumed. `Copy` receives the entries on show, so the app decides how they read, and both commands are left out without their callback. Pass the whole history to `:SetItems()` each time. Vitra keeps no older messages, so limit how many you store.

Scroll annotations take `{ Offset = 300, Label = "B" }` entries in vertical canvas units. Pull down from the top or call `:Refresh()` to run `RefreshRequested(done)`. Call `done()` when work finishes to allow another request.

All section controls accept `Tooltip` (string or function), `TooltipPlacement` (Top, Bottom, Left, Right; above the control when omitted) and `ContextFlyout` (menu item array). Hover delay is 400 ms. Menu entries support `Items` for nested menus, `Toggle`, `Checked`, `CheckedChanged`, `RadioGroup`, `Accelerator` chords such as `Ctrl+K` while that menu level is open, `Disabled` and `Separator`.

### Keyboard accelerators

```luau
local save = window:AddAccelerator("Ctrl+S", function() end)
save:Destroy()
```

- A chord is a key name with optional `Ctrl`, `Shift` and `Alt`, such as `F5`, `Delete`, `Ctrl+Shift+N` or `Ctrl+1`. Short names such as `Esc`, `Del`, `PgUp` and `Enter` work too.
- `Accelerator` on a command bar command, or on an action in a menu bar, drop-down button or split button, also works while the menu is closed, as long as the control is on screen. A disabled command ignores its chord.
- `ContextFlyout` and `MenuFlyout` accelerators only work while their menu is open.
- Chords are ignored while typing, while a dialog, menu or other popup is open, while a keybind is being recorded and while the window is hidden, minimized or unfocused. One key press runs one command, and the newest one on screen wins.
- Roblox and Studio keep some keys for themselves, so test chords where the game will run.

### Drag to reorder

Drag a DataGrid heading to move its column, or set `CanReorder = true` on a ListView or GridView to drag its items. A mouse drag starts after a few pixels. On touch, press and hold first, so a swipe still scrolls. Escape cancels, and resting near the edge of a scrolling area scrolls it.

`Reordered(ids, movedId)` reports the new order and `:GetOrder()` reads it. Calling `:SetItems()` replaces the order with the one you pass. Alt+Shift+arrows move the focused item from the keyboard. Vitra reorders its own copy of `Items`, so save the order yourself if it should last.

ListView and ItemsRepeater use a recycled viewport with explicit height or more than 64 items. Set `ItemHeight` and wrap `ItemWidth` for fixed-size repeater slots. Builders receive a fresh owned scope on rebind. Supply `MeasureItem(item, index, width)` for variable heights. Measurement visits all items on layout and uses the tallest item per wrap row. TreeView supports `Height`, `Multi`, `SelectionChanged`, `:GetSelectedIds()`, `:SetExpanded(id, open)` and a synchronous `LoadChildren(node)` on a node or the tree. Loaded children are cached until `:SetNodes()`.

Window accepts `NavigationMode = "Top"` for horizontal tabs with an overflow menu. Set `Footer = true` on a tab to pin it in a separate navigation area. Top mode reserves space for the profile avatar. TeachingTip accepts `Placement` (Auto, Center, a side or a side and alignment such as TopLeft or LeftTop). Set `TailVisible = false` to hide the pointer. ProgressBar supports `:SetState("Normal" | "Paused" | "Error")`.

The [Gallery audit](docs/WinUI-parity.md) records remaining limitations. New exports include `ControlOptions`, `DataSource`, `DataGridRow`, `DataGridColumn`, `SortDirection`, `Property`, `StatusSegment`, `ToolbarItem`, `ListViewOptions`, `ExpanderOptions`, `ProgressBarOptions`, `ProgressState`, `TeachingTipOptions` and the Options and Handle types for Toolbar, DataGrid, TreeView, Splitter, GridSplitter, PropertyGrid, StatusBar, TextBlock, SelectableTextBlock, ScrollViewer, RepeatButton, SwipeControl and SemanticZoom. Gesture and scrolling helpers include `SwipeAction` and `ScrollAnnotation`.

### Actions & expander example

```luau
local settings = tab:AddSection({ Title = "Window" })
local bar = settings:AddInfoBar({ Title = "Layout", Content = "Navigation is expanded", Type = "Info" })

local function collapse(value: boolean)
    window:SetSidebarCollapsed(value)
    bar:SetContent(if value then "Navigation is collapsed" else "Navigation is expanded")
end

settings:AddSplitButton({
    Label = "Navigation",
    Title = "Collapse",
    Callback = function() collapse(true) end,
    Items = {
        { Title = "Expand", Icon = "menu", Callback = function() collapse(false) end },
    },
})

local more = settings:AddExpander({ Title = "More options", Icon = "settings" })
more.Content:AddToggleButton({ Label = "Preview", Title = "Pinned", Default = false })
settings:AddHyperlinkButton({ Title = "Show options", Callback = function() more:SetValue(true) end })
```

Collapsing an expander preserves child values; destroying it disposes its children. `InfoBar` supports `Info`, `Success`, `Warning`, and `Error`; `:Close()` removes the bar and invokes `Closed`, while `:Destroy()` disposes silently.

### Input behavior notes

- **NumberBox:** Commits typed values on focus loss, clamps to limits, and restores the previous value on invalid input. Use inline arrows or Up/Down keys to step. With `Integer = true`, limits and step must be whole numbers and typed input rounds to the nearest integer.
- **RatingControl:** Clicking the current star again clears the rating. Hover previews without changing the value.
- **Pickers** fill the row below `350 px`. Calendar pickers use a 6×7 Gregorian grid with muted adjacent-month days, a filled accent circle for today and an accent outline for the selected day. Short screens show fewer date rows or a scrollable calendar grid. The date and time pickers loop their columns. Click a value, scroll or drag to move it onto the band. They stage edits until you press the check button. The close button, Escape, or clicking outside discards them.
- **Document tabs** support Ctrl+Tab and Ctrl+Shift+Tab to cycle, Ctrl+T to invoke `OnAdd`, and Ctrl+W or Ctrl+F4 to close a closable tab. Shortcuts use the focused or most recently clicked visible TabView in the active window and pause while typing, recording a keybind, or using an overlay. Calling `Select()` on a closed tab has no effect.
- **SelectorBar:** Scrolls horizontally when items overflow and grows the indicator under the selected item.
- **BreadcrumbBar:** Moves the leading items into a `…` menu when the path does not fit, so the current page stays in view.
- **ColorPicker:** Provides a live 2D saturation/value spectrum alongside HSV/RGB sliders, hex input, and optional transparency.
- **Dialogs** size to their text between `320` and `548 px` wide. Buttons share the footer equally, and a single button sits on the right.
- **PasswordBox:** Visual bullet masking with a reveal toggle for UI convenience (not cryptographic secret storage).
- **Inputs & Dropdowns:** Text fields and dropdown search include a clear button that returns focus. Set `Finished = true` to commit on focus loss. Numeric fields allow signed decimals and empty text. Single-select dropdowns use an accent indicator; multi-select dropdowns use checkboxes and stay open while toggling items. Use the exported `Vitra.MultiDropdownOptions` type to preserve literal `true` when type checking.
- **Keybind:** Click to record a keyboard key, or the right or middle mouse button while over the button. Escape or clicking away cancels, and Backspace clears. Left click is never recorded, but `Default` and `SetValue` accept it. Hold bindings end on release or focus loss. `Changed(key)` runs when the player records a different key or clears it.
- **Slider & RangeSlider:** Show the current value while dragging, and allow clicking/focusing the readout numbers to type exact values with the same clamping, rounding, and Escape-to-cancel behavior.

## Overlays

```luau
window:Dialog({
    Title = "Confirm",
    Content = "Continue?",
    Primary = { Title = "OK", Callback = fn },
    Secondary = { Title = "Cancel" },
    Close = { Title = "Later" }, -- optional third button, also run by Escape
    Default = "Primary",         -- accent, initial focus and Enter
})

window:Notify({
    Title = "Ready",
    Content = "Loaded",
    Type = "Success", -- Info | Success | Warning | Error
    Duration = 4,     -- <= 0 stays open until dismissed
    Tinted = false,   -- true uses severity-colored InfoBar backgrounds
})

window:TeachingTip({
    Title = "Tip",
    Content = "Details",
    Icon = "lightbulb",
    Anchor = guiObject,
    Primary = { Title = "OK" },
    Secondary = { Title = "Dismiss" },
})

window:MenuFlyout({
    Anchor = guiObject,
    Position = screenPos, -- InputObject.Position
    Width = 212,
    Items = {
        { Title = "Action", Icon = "copy", Checked = true, Disabled = false, Callback = fn },
        { Separator = true },
    },
})

window:CommandBarFlyout({
    Anchor = guiObject,
    Primary = { { Title = "Copy", Icon = "copy", Callback = fn } },
    Secondary = { { Title = "Save", Icon = "save", Callback = fn } },
})
```

- Notifications have their own layer above the window. They still show while the window is hidden, and close when it is destroyed. The newest is nearest the screen edge.
- `Dialog` and `Notify` return destroyable handles. `Secondary`, `Close`, `Default` and `SubContent` are optional.
- `Flyout` shows your own content beside a control: `window:Flyout({ Anchor = button, Width = 280, Height = 160, Build = function(content, close) end })`. Vitra themes the surface, not the instances you add.
- `TeachingTip` is non-blocking (no modal scrim); Escape or the close button dismisses without invoking either action.
- `MenuFlyout` and `CommandBarFlyout` support light-dismiss on outside click and Escape. A menu widens to fit its commands and shortcuts unless `Width` is set.
- `CommandBarFlyout` moves excess primary commands into **More** ahead of secondary commands. Expanding keeps the toolbar visible. When the toolbar cannot fit, all commands appear in one scrollable menu.
- Dialogs and overlay navigation move existing keyboard or gamepad selection inside the overlay. Closing returns selection to the previous control when it is still available.

## Theming & Accent Colors

Vitra follows [Windows color guidance](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/color) with an HSL approximation of the WinUI accent ramp calibrated against 10 captured Windows 11 palettes. Neutral surfaces use alpha values from [WinUI theme resources](https://github.com/microsoft/microsoft-ui-xaml/blob/main/controls/dev/CommonStyles/Common_themeresources_any.xaml) composited over their intended backgrounds.

- Text on an accent fill is white while that keeps 4.5:1 contrast, as on the default Windows blue, and black otherwise.
- Controls use lighter shades in dark mode and darker shades in light mode, with separate foreground shades for links/accent labels.
- Custom accent hover and press states use 90% and 80% fill opacity with light-mode contrast adjustment.
- Semantic status colors (success, warning, error) stay independent of the accent.
- Pass `nil` to `window:SetAccent(nil)` to restore the accent of the theme, which is the default blue in Dark and Light. Custom colors persist across theme changes.

### Built-in themes

`window:SetTheme(name)` switches at any time. `Vitra.Theme.Names` lists every name in the order below, so a dropdown or a theme picker can offer all of them.

| Group | Names |
| --- | --- |
| Windows 11 | `Light`, `Dark` |
| Contrast | `Aquatic`, `Desert`, `Dusk`, `Night sky` |
| Editor palettes | `Dracula`, `Nord`, `Gruvbox Dark`, `Catppuccin Mocha`, `Tokyo Night`, `One Dark`, `Monokai`, `GitHub Dark`, `Rosé Pine`, `Solarized Dark`, `Solarized Light` |
| Seasons | `Halloween`, `Winter` |
| Older Windows | `Windows XP`, `Windows Vista` |

![Dracula, Nord, Catppuccin Mocha, Tokyo Night, Solarized Light and Windows XP](docs/screenshots/23-color-themes.jpg)

```luau
local section = window:AddTab({ Title = "Appearance" }):AddSection()
section:AddDropdown({
    Title = "Theme",
    Values = Vitra.Theme.Names,
    Default = window:GetTheme(),
    Callback = function(name)
        window:SetAccent(nil) -- Lets the theme use its own accent.
        window:SetTheme(name)
    end,
})
```

- Each color theme starts from the backgrounds, text and accent of the original palette. Every other shade takes its place from Dark or Light, so hover, press, borders and disabled states behave the same way.
- Links, status colors and the colors of the JSON editor are lightened or darkened where the original would fall below 4.5:1 on a Vitra surface.
- For the blue title bar of Windows XP, turn on `AccentTitleBar`.

### Appearance settings

`window:GetAppearance()` returns a detached, JSON-ready `Vitra.AppearanceSettings` table. Edit it and pass the complete snapshot to `ApplyAppearance`. The window validates it before applying changes. `AppearanceChanged(settings)` receives a fresh snapshot after a change, including changes from the individual setters. Keep a snapshot from creation to reset a window.

```luau
local defaults = window:GetAppearance()
local settings = window:GetAppearance()
settings.Theme = "Aquatic"
settings.Backdrop = "Mica"
settings.AccentTitleBar = true
window:ApplyAppearance(settings)

local config = Vitra.Config.new()
config:Register("appearance", {
    GetValue = function() return window:GetAppearance() end,
    SetValue = function(_, saved) window:ApplyAppearance(saved) end,
})
assert(config:Save("profile"))
window:ApplyAppearance(defaults)
assert(config:Load("profile"))
```

The snapshot also carries `Scale`, `Motion`, `TransparencyEffects`, `GlassBlur`, `RecentColors` (up to six hex strings, newest first) and `Accent`. The accent is an RGB array of three numbers from 0 to 1 or a dictionary of seven such arrays keyed by ramp stop. Use `SetAccent` for a Color3 or ramp. Omit `Accent` for the accent of the theme, `Scale` for automatic sizing, and `Motion` or `TransparencyEffects` to follow Roblox preferences.

`Vitra.Theme.Palettes[name]` holds each base palette. `window:GetPalette()` returns the current resolved palette. Aquatic, Desert, Dusk and Night sky use the system colors of the four Windows 11 contrast themes on opaque surfaces. Text keeps at least 7:1 contrast, and links, highlights and disabled text at least 4.5:1. Status colors become the text color there, so name the status in your own labels too. They preserve your custom accent for the other themes while using fixed colors for controls, window borders and the title bar. Roblox experiences cannot read a Windows theme or accent.

```luau
local section = appearance:AddSection({ Title = "Personalization" })
local picker = section:AddThemePicker({
    Title = "Themes",
    Default = window:GetTheme(),
    Callback = function(name) window:SetTheme(name) end,
})
local more = section:AddSettingsExpander({ Title = "Colors", Icon = "color" })
more.Content:AddSettingsCard({
    Title = "Restore defaults",
    Action = "Reset",
    Callback = function()
        window:ApplyAppearance(defaults)
        picker:SetValue(defaults.Theme, true)
    end,
})
```

Use `Trailing(frame, owner, paint)` to build a custom trailing control. Register instances, connections, and callbacks with `owner:Add` / `owner:Connect` and call `paint(function(palette) ... end)` to keep colors current. A custom `window:Flyout` can supply `Paint(content, palette)` alongside `Build`. The picker, settings rows and color controls export Options and Handle types.

### Custom fonts

Roblox cannot use Segoe UI, so Vitra draws its text in Builder Sans. Where the [sUNC](https://docs.sunc.io/) file functions exist, it can load a font file instead. Set the font before creating the first window:

```luau
-- Selawik is Microsoft's open replacement for Segoe UI, with the same letter widths.
local font, problem = Vitra.Fonts.load(Vitra.Fonts.Selawik)
if font then
    Vitra:SetFont(font)
else
    warn(problem) -- Builder Sans stays in use.
end

local window = Vitra:CreateWindow({ Title = "Vitra" })
```

For another font, list its files. `File` is a path in the workspace folder and `Url` is a direct download link, which is fetched once and kept:

```luau
local font = Vitra.Fonts.load({
    Name = "Segoe UI",
    Faces = {
        { File = "fonts/segoeui.ttf" },
        { File = "fonts/seguisb.ttf", Weight = Enum.FontWeight.SemiBold },
    },
})
```

| Option | Use |
| --- | --- |
| `Name` | Names the family and its files |
| `Faces` | One entry per file, with `File` or `Url`, an optional `Weight` (Regular) and `Style` (Normal) |
| `Folder` | Where downloads and the family file go. Defaults to `Vitra/Fonts` |
| `Scale` | Multiplies every text size. By default it comes from the font's own metrics |
| `Host` | Your own table of file functions, for an environment that names them differently |

- Vitra uses the Regular, Medium and SemiBold weights. Roblox picks the nearest one it has, so Regular and SemiBold are enough.
- `load` needs `isfile`, `isfolder`, `makefolder`, `readfile`, `writefile` and `getcustomasset`, and `request` for a `Url`. It yields while downloading. A regular Roblox client has none of these, and `load` then returns `nil` and the reason.
- `SetFont` yields until the font is ready. It returns `false` and the reason if Roblox cannot read the font. It also takes a `Vitra.Typeface` for a font already on Roblox, such as `{ Family = "rbxassetid://12187365364" }`, and `nil` for Builder Sans.
- The font applies to every window created afterwards. `SetFont` errors while a window is open. JSON and log text stays in the code font.
- Segoe UI's license does not allow sharing the file. Use a copy from your own Windows installation.

### Backdrops and player preferences

Solid is opaque and untinted. Mica applies a light accent tint and Acrylic a stronger one plus translucent flyouts. The tint covers every neutral surface, including the title bar, navigation, page, cards, controls and popups, so `GetPalette()` returns the tinted colors. It eases off where a very dark accent would make secondary text hard to read. Both approximate the materials with layered fills. `Acrylic = true` still selects Acrylic when `Backdrop` is omitted. Studio may preview the beta blur on supported surfaces.

Set `Backdrop = "Acrylic"` and `GlassBlur = true` to soften the **3D scene** under the window. The demo opts in. Other windows default to layered fills alone. Vitra projects one glass part per visible window and shares a camera [depth-of-field effect](https://create.roblox.com/docs/environment/post-processing-effects) across them. The pane is inset further at the sides than at the top and bottom, so the blur's soft edge ends near the window edge. Views under 540 px tall use a smaller inset to match their smaller blur. The pane follows the near clipping plane, which differs between platforms, and sits deeper past 4,096 studs from the world origin to hide coordinate rounding. It has no thickness, so nothing shows past the edge when the window is off center, and Vitra places the panes after other `PreRender` listeners so a late camera update does not leave them behind. This cannot blur other UI. Graphics quality can reduce or disable the effect, and objects very close to the camera can also soften outside the window. The reach was measured at half a stud with a centered window, and grows to about 1.5 studs with a deeper pane in a screen corner.

Vitra skips the camera effect in VR and whenever Lighting or the current camera already has a depth-of-field effect. Contrast themes and zero transparency disable it too. Hiding, minimizing or destroying the last participating window releases the parts, camera effect and render connection.

Vitra follows the [Roblox accessibility preferences](https://create.roblox.com/docs/production/publishing/accessibility) as they change. `ReducedMotionEnabled` selects Reduced motion and `PreferredTransparency` scales the material transparency from opaque to full effect. Explicit motion and transparency settings take precedence. `GetTransparencyEffects()` reports the preference even when a solid or contrast surface suppresses the effect. Missing preferences fall back to Full motion and normal transparency. Roblox already scales text and text measurements for `PreferredTextSize`. Vitra remeasures wrapping rows when it changes. Interface scale remains independent.

### Accent title bar and window borders

Pass `AccentTitleBar = true` to `CreateWindow`, toggle it in the demo's **Appearance** tab, or call `window:SetAccentTitleBar(true)` / `window:GetAccentTitleBar()` (default `false`). Outside the contrast themes, the title bar uses the original accent color while controls use the active theme shade; caption text and glyphs automatically switch between black and white for contrast.

### Exact Windows accent palette

Pass a full `Vitra.AccentRamp` to use exact Windows colors without approximation. On Windows, capture your current palette with:

```powershell
powershell.exe -NoProfile -File tools/Export-WindowsAccent.ps1
```

Paste the output into a `ModuleScript` (e.g. `WindowsAccent`) next to your `LocalScript`:

```luau
local ramp = require(script.Parent.WindowsAccent)
window:SetAccent(ramp)
```

The seven keys match [Windows UIColorType](https://learn.microsoft.com/en-us/uwp/api/windows.ui.viewmanagement.uicolortype). Dark mode uses `AccentLight2` for controls and `AccentLight3` for links; light mode uses `AccentDark1` for controls, `AccentDark2` for links, and `AccentDark3` for hovered links. Vitra copies supplied colors when applied. Roblox cannot read OS accent settings at runtime, so verify contrast for manually authored ramps.

## Settings Persistence (`Vitra.Config`)

Vitra does not persist settings automatically, and the demo stays strictly in memory. For explicit save/load profiles, construct a `Vitra.Config` instance, register controls, and optionally pass a pluggable `StorageAdapter` (`Read`, `Write`, optional `Delete`/`List`) backed by `DataStoreService` or custom storage:

```luau
local config = Vitra.Config.new({ Prefix = "MyApp:" })
config:Register("music", musicToggle)
config:Register("marker", markerPicker) -- Color3 + transparency
config:Register("muteKey", muteKeybind)   -- EnumItem
config:Register("range", levelRange)      -- low, high pair
config:Save("profile1")
config:Load("profile1")
```

`Vitra.Config` uses `HttpService` JSON encoding and keeps profiles in memory when no `StorageAdapter` is supplied. Additional methods: `:Unregister(id)`, `:Serialize()` / `:Deserialize(json)`, `:Snapshot()` / `:Apply(table)`, `:Ignore(id, true)` / `:IsIgnored(id)`, `:Delete(name)`, and `:List()`.

## Icons, Motion & Engine Features

### Fluent icons

Each live symbol shares a single 40×40 `EditableImage` across controls; the last control releases it. No asset uploads or runtime HTTP requests are needed. If image creation is denied or hits memory limits, controls fall back to built-in frame drawings (and additional symbols show a generic info glyph).

To regenerate `src/Core/IconMasks.luau`, install `@fluentui/svg-icons@1.1.348` and `@resvg/resvg-js@2.6.2` via Node, then run:

```bash
node tools/icons.cjs
```

### Motion

Set `Motion` when creating a window or call `window:SetMotion("Reduced")` at runtime. Each window has its own setting. Use `window:GetMotion()` to read it.

- **Full** (default unless reduced motion is enabled) moves the navigation indicator from the previous selection, eases the heading and page into place, and fades in the dialog backdrop.
- **Reduced** skips movement, keeps short color and opacity fades, and shows static indeterminate progress indicators.
- **Off** also skips color and opacity transitions. Changes apply to new transitions and immediately update looping progress indicators.

Change the interface size with `window:SetScale(0.85)`, or use `window:SetScale(nil)` to resume automatic sizing. `window:GetScale()` returns the effective factor. The demo includes both controls under **Appearance → Visual effects**.

Transitions follow [WinUI timing](https://learn.microsoft.com/en-us/windows/apps/design/motion/timing-and-easing) using the WinUI entrance curve for page, menu, pane, and window transitions (and the reverse curve when closing the pane or minimizing). The navigation indicator uses NavigationView's own two curves. Other control tweens use Roblox cubic easing:

- **Press / hover feedback:** `83 ms`
- **Control state changes:** `167 ms`
- **Page, menu & toast entrances:** `250 ms`
- **Navigation indicator:** `600 ms`, of which `200 ms` stretch it to the new item

### Engine feature detection

At load time, Vitra probes [native shadows](https://devforum.roblox.com/t/4636263), [inner strokes](https://devforum.roblox.com/t/3958036), and [conical gradients](https://devforum.roblox.com/t/4846594) by writing properties on a temporary instance and destroying it. Each check degrades independently. Set `Acrylic = true` on a window to preview [UIBlur](https://devforum.roblox.com/t/5025072) on flyouts and overlay navigation in Studio with the beta enabled. Studio may expose the class without rendering blur, leaving a slight tint. The optional [glass effect](#backdrops-and-player-preferences) works independently of this beta.

- **`UIShadow`** — Native window, flyout, dialog, toast, tooltip/teaching-tip, slider thumb, and active-segment elevation shadows (with frame/`EditableImage` fallback for older engines and offline tests).
- **`UIStroke.BorderStrokePosition = Inner`** — Flush inner borders on cards, buttons, inputs, tabs, and progress rings.
- **`UIGradient.Type = Conical`** — Single-stroke `ProgressRing` updated via `Scale` (with dual-half clip fallback).
- **`UIListLayout.Wraps`** and per-corner **`UICorner`** radii — Wrapping pills in `TagBox`/`ItemsRepeater` and attached window/`TabView` geometry.

## State, Sizing & Core Conventions

- **Struere libraries:** Vitra embeds these in `src/Core`, unchanged:
  - [Fluere](https://struere.github.io/fluere/) runs the reactive effects that paint the interface, through `Core/Reactive.luau`.
  - [Purgare](https://struere.github.io/purgare/) owns instances, connections, child scopes and timers.
  - [Nuntiare](https://struere.github.io/nuntiare/) provides the window signals.
  - [Movere](https://struere.github.io/movere/) runs every animation, through `Core/Motion.luau`. All windows share one frame connection, which rests while nothing moves.
  - [Premere](https://struere.github.io/premere/) parses and routes shortcuts, and recognizes drags in lists, tiles and column headings.
  - [Volvere](https://struere.github.io/volvere/) works out which rows of a long list are on screen.
  - [Tingere](https://struere.github.io/tingere/) provides the contrast and HSL math behind the themes.
- `Vitra.Creator` remains available for callers.
- **Logical scaling:** Desktop windows use the smaller safe-area ratio relative to 1920×1080, with a floor of `0.9×` and a cap of `1×`. Near-1080p safe areas (ratio ≥ 0.94) use native pixels. A larger Player window therefore keeps the same control sizes as a near-1080p Studio viewport. Touch-only screens retain automatic scaling up to `1.5×`. Set `Scale = 1` for fixed native pixels on any viewport, or choose a fixed scale from `0.65` to `2`.
- **Strict Luau:** All modules under `src/` use `--!strict`, except `src/Core/Fonts.luau` (which calls sUNC functions not defined by Roblox) and some of the embedded libraries, which export strict public types over `--!native` internals. The compact standalone `dist/Vitra.luau` disables type checking.

```luau
local owner = Vitra.Purgare.new()
local surface = Vitra.Creator.new(owner, function()
    return Instance.new("Frame")
end, screenGui, function(frame: Frame)
    frame.BackgroundColor3 = Vitra.Theme.Dark.LayerFillDefault
    frame.BorderSizePixel = 0
end)

owner:Connect(surface.InputBegan, function(input: InputObject)
    print(input.UserInputType)
end)

owner:Destroy()
```

Read the frozen palette with `window:GetPalette()`. `owner:Extend(key?)` creates an independently disposable (or keyed) child cleaner, and `owner:Clean()` resets a cleaner for reuse without reallocating it. The names from before 0.2, `Vitra.Maid`, `owner:Give` and `owner:Fork`, still work. `Destroy` runs tasks in reverse order with error isolation and immediately cleans tasks added after destruction. Cleanup callbacks should be synchronous, and `Creator` factories must return a fresh unparented instance.

## Development, Building & Testing

Tool versions are pinned in [`rokit.toml`](rokit.toml) (`lune 0.11.2`, `darklua 0.19.0`, `stylua 2.7.0`).

```bash
rokit install                               # Install pinned tools (once)
lune run tests/Foundation.luau              # Themes, contrast (729 colors/theme), icons, Config, Purgare
lune run tests/WindowLayout.luau            # Window sizing, scaling, and pixel snapping
lune run tests/Window.luau                  # Simulated input, controls, theme switch, cleanup, full demo
lune run tools/bundle.luau                  # Rebuild dist/Vitra.luau and dist/Vitra.rbxm
rojo build default.project.json -o Vitra.rbxm
rojo build demo.project.json -o VitraDemo.rbxl
```

- Always edit `src/`, never `dist/`. `tools/bundle.luau` uses the pinned Darklua config to preserve Luau type exports, compiles the generated output, and verifies `dist/Vitra.rbxm` contains a single childless `ModuleScript` with identical source.
- The Struere libraries are pinned in `tools/vendor.luau` with a checksum each. Do not edit them here. `lune run tools/vendor.luau` downloads them again, and `lune run tools/vendor.luau check` verifies the copies in `src/Core`.
- Offline tests simulate synchronous signals and instant tweens; verify rendering, animation timing, and real device input in Roblox Studio.

### Documentation site

The [documentation site](https://adi0nt.github.io/Vitra/) is an [Astro Starlight](https://starlight.astro.build) project in `tools/site`. Its pages are generated from the README and `docs/` on every build, so edit those files rather than the site. The colors of the theme gallery come from `src/Core/Theme.luau`. It needs Lune and Node 22.23.4 or later.

```bash
cd tools/site
npm ci
npm run dev                                 # Local preview
npm run build                               # Build into public/ and check every link
npm run check                               # Type check
```

`.github/workflows/docs.yml` publishes the site to GitHub Pages from `main`.

## Demo Place

Open `dist/VitraDemo.rbxl` (or build `VitraDemo.rbxl`) in Roblox Studio and press **Play**. It demonstrates the controls without persisting settings or changing game audio. Its pane groups pages under categories and expandable groups, and the title bar searches them:

- **General:** `PersonPicture` (switches to initials for custom display names), `InfoBadge` alert counter, preferences, and Apply dialog.
- **Shortcuts:** Keyboard and mouse keybinds.
- **Appearance:** Live previews of all 21 themes, checked swatches, recent colors, a custom picker with hex entry, title bar and border accents, backdrops, transparency, motion, scale, reset and notification previews.
- **Practice:** Progress bar, progress ring, navigation badge, difficulty selection, and star ratings.
- **Schedule:** Synchronized `DatePicker`, inline `CalendarView`, and `CalendarDatePicker` flyout with `SelectorBar`, `TimePicker`, and dropdown button for in-memory session planning.
- **Explore:** `BreadcrumbBar`, `Segmented`, `PipsPager`, `CommandBar` with overflow menu and `TeachingTip`, live `AutoSuggestBox`, masked `PasswordBox`, indeterminate `ProgressRing`, `RangeSlider`, `TagBox`, and `TreeView`.
- **Data:** A full-width tool page over a generated 100,000-row source, with a `Toolbar`, a `DataGrid` and inspector that fill the window, back and forward links, property filtering and a status bar.
- **Editing:** Grouped row editing, lazily loaded categories, press-and-hold and swipe actions.
- **Library:** Responsive `GridView` linked to `FlipView`, closable/addable `TabView`, selectable `ListView` with detail text, `LogView` with level filters, multiline `TextArea` with counter, `JsonEditor` with Format/Revert/Apply, inline `SplitView` inspector, wrapping `ItemsRepeater` chip strip, and `MenuFlyout` / `CommandBarFlyout` triggers. The grid tiles and region list can be dragged into a new order, as can the Data page's column headings.

## Project Layout

```text
Vitra/
  LICENSE                       MIT license
  README.md
  rokit.toml                    Pinned Lune, Darklua, and StyLua versions
  default.project.json          Rojo library model
  demo.project.json             Rojo demo place
  dist/
    Vitra.luau                  Standalone single-file ModuleScript
    Vitra.rbxm                  Standalone Roblox model
    VitraDemo.rbxl              Built demo place
  docs/
    screenshots/
  assets/
    fonts/                      Selawik, downloaded by Vitra.Fonts.Selawik (OFL 1.1)
  examples/
    Demo.client.luau
  tests/
    Foundation.luau
    WindowLayout.luau
    Window.luau
  tools/
    bundle.luau
    bundle.json
    compact.json
    Export-WindowsAccent.ps1
    FluentIcons.LICENSE
    icons.cjs
    vendor.luau                 Pinned Struere libraries
    site/                       Documentation site (Astro Starlight)
  src/
    init.luau                   ModuleScript entry point & exported types
    Core/
      Reorder.luau
      Shortcuts.luau
      VirtualWindow.luau
      Config.luau
      Creator.luau
      Fonts.luau                Font files through the sUNC functions
      Fluere.luau               Struere: reactive state (MIT)
      IconMasks.luau            Generated Fluent icon masks (MIT)
      JsonText.luau
      Maid.luau                 Earlier names for Purgare
      Motion.luau               Animations on Movere
      Movere.luau               Struere: tweens and springs (MIT)
      Nuntiare.luau             Struere: signals (MIT)
      Premere.luau              Struere: shortcuts and drags (MIT)
      Purgare.luau              Struere: cleanup (MIT)
      Reactive.luau             Signals and effects on Fluere
      Theme.luau
      Tingere.luau              Struere: color (MIT)
      UI.luau
      Volvere.luau              Struere: virtual lists (MIT)
      WindowLayout.luau
    Components/
      Actions.luau              AutoSuggest.luau          BreadcrumbBar.luau
      Button.luau               Choice.luau               ColorPicker.luau
      CommandBar.luau           Dialog.luau               Dropdown.luau
      Feedback.luau             Gallery.luau              Identity.luau
      InfoBar.luau              Input.luau                ItemsRepeater.luau
      JsonEditor.luau           Keybind.luau              ListView.luau
      LogView.luau
      NavigationExtras.luau     Notification.luau         NumberBox.luau
      Paragraph.luau            Pickers.luau              RangeSlider.luau
      Section.luau              SelectorBar.luau          Slider.luau
      SplitView.luau            Tab.luau                  TabView.luau
      TagBox.luau               TeachingTip.luau          Toggle.luau
      Collection.luau           DataGrid.luau             PropertyGrid.luau
      Gestures.luau
      ScrollViewer.luau         Splitter.luau             StatusBar.luau
      TextBlock.luau            TitleSearch.luau          Toolbar.luau
      TreeView.luau             Window.luau
```

## Third-Party Notices

- **[Microsoft Fluent System Icons](https://github.com/microsoft/fluentui-system-icons)** — MIT License ([`tools/FluentIcons.LICENSE`](tools/FluentIcons.LICENSE)).
- **[Struere](https://github.com/struere)** — Purgare 0.1.2, Nuntiare 0.3.2, Fluere 0.1.2, Movere 0.1.3, Premere 0.1.4, Volvere 0.1.2 and Tingere 0.1.2, all MIT License.
- **[Selawik 1.01](https://github.com/microsoft/Selawik)** — SIL Open Font License 1.1 ([`assets/fonts/LICENSE.txt`](assets/fonts/LICENSE.txt)). It is not part of the library file.
- The editor themes use the published colors of [Dracula](https://draculatheme.com), [Nord](https://www.nordtheme.com), [Gruvbox](https://github.com/morhetz/gruvbox), [Catppuccin](https://github.com/catppuccin/palette), [Tokyo Night](https://github.com/tokyo-night/tokyo-night-vscode-theme), [One Dark](https://github.com/atom/one-dark-syntax), [Monokai](https://github.com/textmate/monokai.tmbundle), [GitHub](https://github.com/primer/github-vscode-theme), [Rosé Pine](https://rosepinetheme.com) and [Solarized](https://ethanschoonover.com/solarized/). Windows XP and Windows Vista are approximations and contain no Microsoft assets. None of these projects or companies made or endorsed Vitra.
- Window reference scaling is inspired by [Fluent Renewed](https://github.com/ActualMasterOogway/Fluent-Renewed/blob/main/src/init.luau).
- Color, neutral alpha, and motion values follow Microsoft's WinUI 3 guidance ([color](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/color), [theme resources](https://github.com/microsoft/microsoft-ui-xaml/blob/main/controls/dev/CommonStyles/Common_themeresources_any.xaml), [timing & easing](https://learn.microsoft.com/en-us/windows/apps/design/motion/timing-and-easing)).

## Credits

Built by [Adiont](https://github.com/Adi0nt) with help from Claude (Anthropic), Codex (OpenAI) and Gemini (Google).

## License

Vitra is released under the [MIT License](LICENSE).
