# WinUI Gallery audit

Compared with the [Gallery control catalog](https://github.com/microsoft/WinUI-Gallery/blob/main/WinUIGallery/SampleSupport/Data/ControlInfoData.json) and [NavigationView guidance](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/navigationview). The data controls use [Windows 11 geometry](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/geometry) and [WinUI motion guidance](https://learn.microsoft.com/en-us/windows/apps/design/motion/timing-and-easing) as references. Selection, hover and press are separate states. Recycled rows reset their selection visuals immediately. PropertyGrid uses a trailing chevron for categories and a fixed gutter for type symbols. Menu commands share an icon gutter when any command at that level needs one.

| Gallery area | Vitra coverage and limits |
| --- | --- |
| Collections | DataGrid covers the table use case. Fixed-height virtualization supports indexed data. Auto sizing uses headers. Drag selection, row editing, frozen columns and grouping in the general grid are outside this read-only pass. |
| Layout and scrolling | SplitView, Splitter, ScrollViewer, ItemsRepeater and Expander cover the requested layouts. Expander supports text, icon and description. Custom header templates and arbitrary measured virtual rows need a measurement contract. |
| Navigation | Top mode uses horizontal scrolling and a separate footer region. It omits the profile and desktop overflow flyout. The existing left mode retains its rail and overlay. |
| Menus and tips | Nested menus use an in-place Back action to fit small viewports. Accelerators display hints only. TeachingTip has cardinal and center placement. Diagonal placement, tails and native pointer cursors remain visual differences. |
| Status and input | Existing CalendarView, InfoBadge, grouped RadioButtons, ToggleSplitButton and RatingControl were retained. ProgressBar adds Paused and Error to existing determinate and indeterminate states. Copy delegates to the host. |
| Other Gallery entries | SwipeControl, PullToRefresh, SemanticZoom, AnnotatedScrollBar and RepeatButton need additional gesture, timing or navigation behavior outside the requested inspector controls. XAML layout panels, rich editing, media, composition and OS window, storage and shell samples depend on platform services or separate rendering systems. |

The demo uses generated local records. Lune checks source reads, instance and connection counts, input dispatch and teardown. It cannot establish a frame rate, exact Fluent rendering or Studio text selection behavior.

## Studio verification

The Data page was checked at 850 × 540 in dark and light themes and at 490 × 540 in dark mode. All 46 populated result labels and 14 inspector labels fit their cells in the sample. The narrower layout uses horizontal scrolling for the results. Scrolling to record 100,000 retained 14 slots and 154 descendants in the results viewport. These checks do not measure frame rate. Hardware touch inertia and controller navigation still need device testing.
