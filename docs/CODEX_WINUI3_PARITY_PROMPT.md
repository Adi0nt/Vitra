# Codex task: bring Vitra closer to WinUI 3 (data-heavy tool UI support)

You are working in the Vitra repository (strict Luau, WinUI 3 UI library for Roblox). Read `README.md`, `src/init.luau`, `src/Core/*` (Creator, UI, Theme, Maid, Flux, WindowLayout) and 2-3 existing components (`ListView.luau`, `TreeView.luau`, `SplitView.luau`, `Dropdown.luau`) first, and match their conventions exactly: strict mode, Maid-owned instances/connections, Theme tokens (no hard-coded colors), Flux effects for reactivity, Section-control registration pattern (`AddXxx`), Config registration via `Id`, exported Luau types, and the existing focus-ring / keyboard / gamepad handling.

## Motivation

Vitra will be the UI layer for **Scrutare**, a read-only runtime inspection tool (`C:\Users\CodyJ\Documents\GitHub\Scrutare`). Its UI needs to show result sets of 50,000+ rows, a category tree, a property inspector, a search/query bar, and a status bar. Today Vitra has no virtualized or tabular controls, so those cannot be built. Goal: add the missing controls, as faithful to WinUI 3 / Windows 11 Fluent behavior, visuals, metrics and motion as possible.

## Deliverables (priority order)

1. **`DataGrid` (CommunityToolkit-style) / table view** - the critical piece.
   - Virtualized rows: only visible rows (+ small overscan) exist as Instances; recycle row frames. Must stay smooth with 100k items supplied through a data-source interface (`Count()`, `Get(index)`), not a pre-built table of Instances. Also accept a plain array.
   - Column definitions: `Id`, `Header`, `Width` (px / star / auto), `MinWidth`, `Align`, `Sortable`, `Resizable`, optional `Render(cell, value, row)` for custom cells, optional `Format(value)`.
   - Header row: WinUI header visuals, sort glyph (Up/Down chevron), click to cycle ascending/descending/none, drag the column edge to resize (hover cursor feedback), pinned header while scrolling. Fire `SortChanged(columnId, direction)`; sorting is delegated to the caller (data-source stays authoritative) with an optional built-in client sort for plain arrays.
   - Selection: single / extended (Ctrl, Shift, click-drag optional), selection brush and accent indicator bar like WinUI ListView/DataGrid, keyboard navigation (Up/Down/PageUp/PageDown/Home/End, Space, Ctrl+A), `SelectionChanged`, `:GetSelected()`, `:SetSelected()`, `:ScrollIntoView(index)`.
   - Row states: rest, hover, pressed, selected, selected+hover, disabled; alternating row tint option; row dividers option; compact / standard row height density.
   - Context menu hook (`RowContextRequested(index, position)`) that opens the existing `MenuFlyout`; double-click / Enter fires `RowInvoked`.
   - Scrollbar: WinUI 3 thin-to-expanded "pan/touch-indicator" scrollbar with auto-hide; horizontal scroll when total column width exceeds the viewport; mouse wheel + touch drag with inertia.
   - Empty-state text and a loading state (indeterminate `ProgressBar` along the top).
   - Frame-budgeted updates: `:Refresh()` must not rebuild everything; changing the data source count only re-lays-out the scroll extent.
2. **Virtualization for existing controls**: make `ListView`, `TreeView`, and `ItemsRepeater` virtualized with the same recycling approach (shared internal `VirtualWindow` helper in `src/Core/`). `TreeView` needs lazy children (`HasChildren`, `LoadChildren(node)`), multi-select, keyboard expand/collapse (Left/Right), and an expand/collapse chevron rotation animation using WinUI timing.
3. **`Splitter` / `GridSplitter`**: draggable divider for `SplitView` and a standalone horizontal/vertical splitter between two panes; min/max sizes, double-click to reset, hover/pressed visuals, keyboard resizing with arrow keys, `Resized` event. Add an `Resizable` option to `SplitView` pane.
4. **`StatusBar` / `InfoBadge` style footer**: segmented read-only status strip (text, progress, icon, separators) docked to the bottom of a `Window`; and a `TextBlock`/`SelectableTextBlock` control (read-only, selectable, copy-to-clipboard via a pluggable callback, monospace option for code/values).
5. **`PropertyGrid` / key-value inspector**: two-column list (name, value) built on the new virtualized list, with grouped, collapsible categories (WinUI `Expander` visuals), value type glyphs, truncation with tooltip, and a copy-value action.
6. **Context menus**: right-click support for any control through `ContextFlyout`-style option; `MenuFlyout` gaps vs WinUI: sub-menus, toggle / radio items, keyboard accelerator text, separators, disabled items.
7. **Tooltip**: WinUI `ToolTip` with correct delay (400 ms show / hide on leave), placement, and acrylic-like fallback surface; opt-in on every control via a `Tooltip` option.
8. **Remaining WinUI 3 parity audit**: compare the component list against the WinUI 3 Gallery and add what is missing and feasible: `CalendarView`, `Expander` header variants, `InfoBadge`, `ProgressBar` variants (determinate/indeterminate/paused/error), `RadioButtons` groups, `ToggleSplitButton`, `RatingControl`, `ScrollViewer` primitive, `NavigationView` top mode + footer items, `TeachingTip` placements. Do this audit last and report anything skipped and why.

## Fidelity requirements

- Use WinUI 3 control metrics (e.g. ListView item height 40, DataGrid header 32 or 40, 4 px corner radius, 1 px control strokes, 8/12/16 px spacing ladder) and Fluent type ramp. Reuse the existing Theme tokens; add new ones to both Dark and Light palettes plus the accent system where needed.
- Use WinUI animation timing/easing already defined in Core (Fast 83 ms, Normal 167 ms, Slow 250 ms; decelerate/accelerate curves) for hover, press, selection, expand and scroll-bar transitions.
- Keyboard, gamepad and touch parity with the existing controls, including focus rings and modal focus trapping where relevant.
- Responsive behaviour with the existing 1920x1080 reference scaling and narrow/phone layouts.

## Constraints

- Strict Luau, no `any` leaks in public types, exported types for every new options/handle table, re-exported from `src/init.luau`.
- No per-row Maid growth: recycled rows reuse their connections. No leaks on `:Destroy()` (add tests that count live Instances/connections before and after).
- Must degrade gracefully when `UIShadow`, `EditableImage` etc. are unavailable, like existing components.
- Do not break existing public API; additive changes only.

## Tests and docs

- Add offline Lune tests in `tests/` for: data-source virtualization (Instance count stays bounded at 100k rows), sort cycle, selection model (single/extended/keyboard), column resize math, splitter clamp logic, tree lazy-load, and teardown/leak checks. Run the whole suite and keep it green.
- Add a demo page ("Data" or similar) to `examples/` and `VitraDemo` showing DataGrid with 100k generated rows, sorting, resizing, selection, context menu, splitter + inspector, tree, and status bar. Provide screenshots if a Studio capture is available.
- Update `README.md` (component count, tables, option docs, exported types) and add `docs/` pages for DataGrid, Splitter, PropertyGrid and StatusBar.
- Rebuild `dist/` with the existing tooling and verify the bundle loads.

## Process

Work in small, reviewable steps in the priority order above. After each deliverable: run tests, summarize what changed, and note any WinUI behaviors you could not replicate. Do not start a later item until the earlier one is green. Ask before changing any existing public API.
