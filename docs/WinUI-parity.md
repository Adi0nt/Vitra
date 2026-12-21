# WinUI Gallery audit

Compared with the [Gallery control catalog](https://github.com/microsoft/WinUI-Gallery/blob/main/WinUIGallery/SampleSupport/Data/ControlInfoData.json) and [NavigationView guidance](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/navigationview). The data controls use [Windows 11 geometry](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/geometry) and [WinUI motion guidance](https://learn.microsoft.com/en-us/windows/apps/design/motion/timing-and-easing) as references. Selection, hover and press are separate states. Recycled rows reset their selection visuals immediately. PropertyGrid uses a trailing chevron for categories and a fixed gutter for type symbols. Menu commands share an icon gutter when any command at that level needs one.

| Gallery area | Vitra coverage and limits |
| --- | --- |
| Collections | DataGrid covers the table use case. Fixed-height virtualization supports indexed data. Rows support keyed selection, icons and status colours. Headings have a menu for sorting, sizing, moving and visibility. Columns, list rows and grid tiles can be dragged into a new order, or moved with the column menu and Alt+Shift+arrows. Items cannot be dragged from one control to another. |
| Commands | CommandBar has disabled and toggle commands, icon-only buttons and an overflow menu that keeps their state. Toolbar combines search, dropdowns and commands in one wrapping strip. It is a Vitra control with no direct WinUI equivalent. |
| Layout and scrolling | SplitView, Splitter, ScrollViewer, ItemsRepeater and Expander cover the common layouts. ScrollViewer has annotations and pull to refresh. ItemsRepeater measures variable heights through `MeasureItem`. |
| Navigation | Left mode has a rail, overlay pane, category headers, separators, footer items and expandable groups, which can nest and can be pages. Top mode has an overflow menu and footer region. The title bar has an optional back button and search box. BreadcrumbBar, SelectorBar, TabView and PipsPager are covered. |
| Menus, dialogs and tips | Nested menus use an in-place Back action on small viewports. Accelerators on commands and menu bar actions work while their control is on screen, and `AddAccelerator` adds window-wide ones. Flyout menu accelerators need the menu open. There are no access keys (Alt letter hints). ContentDialog has primary, secondary and close buttons. Flyout hosts your own instances. TeachingTip has side and aligned placement with an optional tail. Native pointer cursors are not available. |
| Status and input | Date and time pickers, InfoBadge, InfoBar, RadioButtons, RatingControl and ProgressBar states are covered. Dropdown has an editable mode with typed suggestions. Copy delegates to the host. |
| Other Gallery entries | SwipeControl, SemanticZoom and RepeatButton are covered. XAML layout panels, rich editing, media, composition and OS window, storage and shell samples depend on platform services or separate rendering systems. |

The demo uses generated local records. Lune checks source reads, instance and connection counts, input dispatch and teardown. It cannot establish a frame rate, exact Fluent rendering or Studio text selection behavior.

## Studio verification

The Data page was checked at 850 × 540 in dark and light themes and at 490 × 540 in dark mode. All 46 populated result labels and 14 inspector labels fit their cells in the sample. The narrower layout uses horizontal scrolling for the results. Scrolling to record 100,000 retained 14 slots and 154 descendants in the results viewport. These checks do not measure frame rate.

An inspector page over a 20,000-row source was checked in dark and light themes, and the current Data page in dark. Both were checked windowed and maximised. The checks covered row selection, arrow keys, sorting, copying, heading and row menus, column hiding, property filtering and tree expansion. An idle page with a status bar refreshed ten times a second created no instances. Hardware touch inertia and controller navigation still need device testing.
