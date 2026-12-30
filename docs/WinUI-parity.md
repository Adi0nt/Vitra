# WinUI Gallery audit

Compared with the [Gallery control catalog](https://github.com/microsoft/WinUI-Gallery/blob/main/WinUIGallery/SampleSupport/Data/ControlInfoData.json) and [NavigationView guidance](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/navigationview). The data controls use [Windows 11 geometry](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/geometry) and [WinUI motion guidance](https://learn.microsoft.com/en-us/windows/apps/design/motion/timing-and-easing) as references. Selection, hover and press are separate states. Recycled rows reset their selection visuals immediately. PropertyGrid uses a trailing chevron for categories and a fixed gutter for type symbols. Menu commands share an icon gutter when any command at that level needs one.

| Gallery area | Vitra coverage and limits |
| --- | --- |
| Settings | SettingsCard and SettingsExpander follow the Windows Community Toolkit pattern, including clickable cards. They reuse the responsive row and expander layouts, support trailing controls and indent expanded content. |
| Personalization | Selectable previews of Light, Dark, the four contrast themes and 15 color themes that Windows does not have, checked accent swatches, six recent colors, a custom color preview with hex entry, an accent title bar and border, and reset. Appearance snapshots work with Config. Windows theme and accent discovery are unavailable to experiences. |
| Materials | Solid, Mica and Acrylic use layered fills. Mica and Acrylic tint every neutral surface with the accent. Opt-in `GlassBlur` for Acrylic can soften the 3D scene on supported graphics settings. It cannot blur other UI. A supported Studio beta can preview blur on overlay navigation and flyouts. |
| Disabled controls | Every section control has `Disabled` and `SetEnabled`, using WinUI's disabled brushes. Command bars, toolbars and data grids disable items instead of the whole control. |
| Accessibility | Aquatic, Desert, Dusk and Night sky use the system colors of the Windows 11 contrast themes with WinUI's high contrast brushes. Text keeps at least 7:1, and links, highlights, borders and disabled text at least 4.5:1. Hovered and selected rows keep a soft fill with normal text, where Windows fills them with the highlight color. Custom accents resume in every other theme. Vitra follows [Roblox motion, transparency and text preferences](https://create.roblox.com/docs/production/publishing/accessibility). |
| Collections | DataGrid covers the table use case. Fixed-height virtualization supports indexed data. Rows support keyed selection, icons and status colours. Headings have a menu for sorting, sizing, moving and visibility. Columns, list rows and grid tiles can be dragged into a new order, or moved with the column menu and Alt+Shift+arrows. Items cannot be dragged from one control to another. |
| Commands | CommandBar has disabled and toggle commands, icon-only buttons and an overflow menu that keeps their state. Toolbar combines search, dropdowns and commands in one wrapping strip. It is a Vitra control with no direct WinUI equivalent. |
| Layout and scrolling | SplitView, Splitter, ScrollViewer, ItemsRepeater and Expander cover the common layouts. ScrollViewer has annotations and pull to refresh. ItemsRepeater measures variable heights through `MeasureItem`. |
| Navigation | Left mode has a rail, overlay pane, category headers, separators, footer items and expandable groups, which can nest and can be pages. Top mode has an overflow menu and footer region. The title bar has an optional back button and search box. BreadcrumbBar, SelectorBar, TabView and PipsPager are covered. |
| Menus, dialogs and tips | Nested menus use an in-place Back action on small viewports. Accelerators on commands and menu bar actions work while their control is on screen, and `AddAccelerator` adds window-wide ones. Flyout menu accelerators need the menu open. There are no access keys (Alt letter hints). ContentDialog has primary, secondary and close buttons. Flyout hosts your own instances. TeachingTip has side and aligned placement with an optional tail. Native pointer cursors are not available. |
| Status and input | Date and time pickers, InfoBadge, InfoBar, RadioButtons, RatingControl and ProgressBar states are covered. Dropdown has an editable mode with typed suggestions. Copy delegates to the host. |
| Other Gallery entries | SwipeControl, SemanticZoom and RepeatButton are covered. XAML layout panels, rich editing, media, composition and OS window, storage and shell samples depend on platform services or separate rendering systems. |

The demo uses generated local records. Lune checks source reads, instance and connection counts, input dispatch and teardown. It cannot establish a frame rate, exact Fluent rendering or Studio text selection behavior.

The appearance tests check palette completeness, contrast ratios, repainting of open controls and recycled cells, Config JSON round trips and teardown. The glass tests cover sharing, camera changes, conflicts with existing effects, VR fallback and cleanup.

## Control metrics

Sizes, states and type follow the numbers in the WinUI 3 control templates. Builder Sans and Fluent System Icons stand in for Segoe UI and Segoe Fluent Icons, so letter and icon shapes differ slightly.

| Control | Metric |
| --- | --- |
| Text | Roblox draws Builder Sans at about 0.835 of its nominal size. Captions are 14, body 16, headings 23 and page titles 32, which match WinUI's 12, 14, 20 and 28 px styles. `Vitra:SetFont` scales these for another font, and Selawik needs no scaling. |
| Icons | Sizes are Segoe Fluent Icons sizes: 16 px in navigation, title bars and menus, 20 px on settings rows, 12 px for chevrons and checks. Fluent System masks have a margin that the Segoe font lacks, so each one is drawn larger to match its ink. |
| Buttons, fields, combo boxes, pickers | 32 px tall, or 40 px on touch-only devices |
| Settings cards | 68 px tall with a 4 px corner and 4 px gaps, a 20 px icon and text 58 px from the edge. The outline mixes with the page behind the card, as WinUI's does. Below 350 px the control moves under the text. |
| Settings expander items and joined rows | 52 px, or 56 px with a description. Items in an expander line up with the header's title, and with its control from 420 px wide. Their separators run the full width. |
| Pages | 36 px at the sides from 640 px wide, 24 px below that and 14 px on phones. Content stops at 1000 px and stays centered. |
| Window | A gray outline at 40% opacity (`SurfaceStrokeColorDefault`) and 8 px corners |
| Focus visual | 2 px line around a 1 px line in the opposite color, flush with the control |
| Scroll indicators | Hidden until the pointer enters the view or it scrolls |
| Tooltips | Above the target, or below when there is no room |
| Buttons in rows | Text plus 12 px at each side. Drop-down and split buttons also fit their label. |
| Text fields | 11 px to the text. Search boxes keep a 12 px search icon at the right. The lower edge is one screen pixel at rest and 2 px when focused, at any interface scale. |
| Title bar | 48 px tall with 40 px buttons at the left. The icon is 16 px from the title, and the subtitle follows 8 px after it. An inactive window uses tertiary text. The title hides when a narrow window has room for only a few letters of it. Caption icons are 10 px with lines one screen pixel wide up to 175% scale. |
| Check boxes and radio buttons | 20 px marks. A click draws the check from left to right. Holding an empty radio button shows a dot that grows from 4 to 10 px. |
| Data grids | 32 px headers with a one pixel rule and a line after each column except the last, where it shows on hover |
| Sliders | 4 px track that runs 9 px past the thumb at both ends, a 22 px thumb and a dot of 10 px at rest, 14 px on hover and 8 px when pressed. The thumb has an elevation border and no shadow. The dot and the filled track use the hover and pressed accent. |
| Slider or combo box with a switch | One settings card with both controls at the right, 16 px apart. The On and Off text is left out below 480 px, and below 350 px the other control moves under the name. WinUI has no ready-made control for this. |
| Rating | 16 px stars with 8 px between them. They grow to 25.6 px as the pointer nears them. |
| Pagers and calendars | Solid 8 px carets that shrink to 87.5% while held. The buttons of a pips pager have no fill, and those of a flip view are 16 px wide. |
| Info bars and notifications | 16 px status disc, 14 px gap to the text |
| Navigation items | 36 px with 4 px gaps, 16 px icons and a 16 px selection pill. Selected items use the filled icon. Category headers use secondary text. An overlay pane has 8 px corners on its open side and a shadow, and does not dim the page. Groups point down when closed and up when open. Top navigation items fit their label. The pill stretches to the new item in 200 ms and leaves the old one over the next 400 ms. |
| Menus | 28 px rows, or 36 px on touch-only devices, inset by 4 px, with full-width separators. They open from half their height in 250 ms. |
| List popups | 32 px rows inset by 4 px. A combo box opens over its button with the current item on top of it. Search, multiple choice and editable lists open below. |
| Document tabs | 32 px tabs under 8 px of a strip in the window's base color, 100 to 240 px wide, caption text, dividers between resting tabs |
| Dialogs | 320 to 548 px wide with an 80 px command area. They open by settling from 105% to 100%. |
| Date and time pickers | Looping columns with 40 px rows that move past a fixed accent band, check and close buttons |
| Progress | 3 px indicator on a 1 px track. The ring is 32 px with a 4 px stroke. |

## Studio verification

The [screenshots](screenshots/) come from Studio at 125% interface scale. That pass covered 68 px settings cards, an expander, the overlay pane, document tabs, a maximized window, all 21 themes, focus rings, a combo box, menus, a dialog, windows 380 and 320 px wide, and the same pages in Selawik. An earlier pass covered the disabled slider in Light, Dark, Night sky and Desert, a clickable card, tooltips above their target, and JSON colors with a caret and selection. Focus was set from a script instead of a controller. Sizes not visible in those captures have only been through the Lune simulation and an offline renderer that draws the real layout with Roblox's own Builder Sans files. Selawik was read from Studio's content folder. Downloading a font through the sUNC functions has only been tested against a simulated file system.

The checks below predate the metrics above.

Appearance was checked on desktop and in Studio phone and tablet simulations. The custom color draft survived all six theme changes before confirmation. Arrow keys and Enter selected a theme. The glass pane tracked the window within a pixel at five interface scales and in both phone orientations. Pixel measurements put the blur's soft edge within about 6 px of each window edge on a 2034×1124 viewport, with straight edges at 70° and 110° field of view. With the window in each corner and a camera that moved 0.008 studs in a later `PreRender` listener, every edge stayed 1 to 4 px inside the window. A later Studio run on a checkerboard wall measured the spill at 13 by 7 px on views 544 to 1192 px tall and 5 by 5 px on views 432 to 532 px tall, whatever the width. With the matching insets, edges stayed within about 2 px of the frame in the center, in the corners and at five view heights, within about 4 px at 11,000 studs from the origin and 5 px at 75,000. Blur strength was unchanged for panes 0.12 to 0.57 studs out. Views taller than 1192 px, high pixel densities and devices with a near plane beyond 0.1 studs still need measuring. Two windows shared one effect, including cleanup when hidden or destroyed. Studio sent simulated controller keys as keyboard input. Physical controller navigation, touch, player text-size settings and graphics quality on live clients still need device testing.

The Data page was checked at 850 × 540 in dark and light themes and at 490 × 540 in dark mode. All 46 populated result labels and 14 inspector labels fit their cells in the sample. The narrower layout uses horizontal scrolling for the results. Scrolling to record 100,000 retained 14 slots and 154 descendants in the results viewport. These checks do not measure frame rate.

An inspector page over a 20,000-row source was checked in dark and light themes, and the current Data page in dark. Both were checked windowed and maximised. The checks covered row selection, arrow keys, sorting, copying, heading and row menus, column hiding, property filtering and tree expansion. An idle page with a status bar refreshed ten times a second created no instances. Hardware touch inertia and controller navigation still need device testing.
