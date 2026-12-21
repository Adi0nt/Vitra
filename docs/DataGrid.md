# DataGrid

Use one-based indices. A source can generate each visible record on demand. Its methods and column callbacks should finish synchronously.

```luau
local reversed = false
local grid = section:AddDataGrid({
    Height = 352,
    Compact = true,
    SelectionMode = "Extended",
    Columns = {
        { Id = "id", Header = "ID", Width = 88, MinWidth = 64 },
        { Id = "name", Header = "Name", Width = "*", MinWidth = 144, Sortable = false },
    },
    DataSource = {
        Count = function() return 100000 end,
        Get = function(_, index)
            local id = if reversed then 100001 - index else index
            return { id = id, name = "Object " .. id }
        end,
    },
    SortChanged = function(_, direction)
        reversed = direction == "Descending"
    end,
    RowMenu = function(index, row)
        return {{ Title = "Inspect", Callback = function() print(index, row.name) end }}
    end,
})
grid:SetSelected({50000})
grid:ScrollIntoView(50000)
```

## Columns and order

Each column reads the field matching its `Id`. Set `Header`, numeric `Width`, `"Auto"` to measure the header and up to `AutoSizeSample` rows (default 32, zero for headers only), or `"*"` for an equal share of spare width. The default `MinWidth` is 48. Use `Align = Enum.TextXAlignment.Right` for numbers. Set `Sortable` or `Resizable` to false to disable a header interaction. `Format(value)` returns text. `Render(cell, value, row)` receives a recycled TextLabel after formatting. Overwrite all custom state on every bind and avoid adding persistent connections or children per call.

Click a header or call `:Sort(id)` to cycle Ascending, Descending, None. The grid refreshes after `SortChanged(id, direction)`. For an array use `Items` and optionally `ClientSort = true` to sort a separate index without mutating the array. Client sorting runs synchronously. Selection keeps its display position across sorts unless you supply `Key`. `:SetSort(id, direction)` sets an exact order and `:GetSort()` reads it. `:GetRow(i)`, `:GetColumnWidth(id)` and `:SetColumnWidth(id, pixels)` use the current view.

Use `FrozenColumns = 1` to keep the first column visible during horizontal scrolling. The grid suspends pinning when less than 72 px would remain for scrolling. The resize grip follows the pointer without changing the host mouse icon. Double-click it, or call `:FitColumn(id)`, to size a column to its sampled content.

`Icon(value, row)` returns a built-in icon name for the leading edge of a cell. `Tone(value, row)` returns `"Secondary"`, `"Accent"`, `"Info"`, `"Success"`, `"Warning"`, `"Error"` or nil and follows theme changes. Prefer it to setting colours in `Render`.

Drag a heading to move its column. An accent line shows where it will land, and Escape cancels. On touch, press and hold first. The heading menu has Move left and Move right for the same thing. Frozen columns only swap places with other frozen columns. Set `ReorderColumns = false` to lock every column, or `Reorderable = false` on one to stop it being dragged; others can still move past it. `ColumnsReordered(ids)` reports the new order, `:GetColumnOrder()` reads it and `:SetColumnOrder(ids)` sets it, keeping columns you leave out in their current relative order. Copying follows the order on screen. The order is not saved through `Config`.

Right-click a heading to sort, size, move, hide or choose columns. Set `HeaderMenu = false` to remove the menu. Start a column hidden with `Hidden = true`, then use `:SetColumnVisible(id, visible)` and `:IsColumnVisible(id)`.

## Groups and editing

For arrays, `GroupBy = function(row) return tostring(row.Category) end` inserts collapsible headings in first-appearance order after sorting. Indexed sources remain caller-ordered and ungrouped. Display indices include headings. A heading returns `{ Group = name, Expanded = boolean }` from `:GetRow(i)` and cannot be selected. Click a heading, use Left or Right within the group or call `:SetGroupExpanded(name, open)`. Changing expansion clears selection.

A column becomes editable when it defines `CommitEdit(row, text, displayIndex)`. Double-click the cell, press F2 for the first editable column or call `:BeginEdit(index, columnId)`. Enter passes the text to the callback and refreshes the grid. The caller owns conversion, validation and updating the source. Escape, focus loss without Enter and recycling cancel the edit.

```luau
{ Id = "Name", Header = "Name", CommitEdit = function(row, text)
    if text ~= "" then row.Name = text end
end }
```

## Selection and input

Single selection is the default. Extended mode adds Ctrl-toggle, Shift-range, mouse drag selection (disable with `DragSelect = false`) and Ctrl+A. Use arrows, Page Up/Down, Home/End, Space and Enter when the viewport has focus. `Disabled(index, row)` excludes a row. `SelectionChanged(indices)` and `:GetSelected()` return sorted index arrays. Pass `Config` and `Id` together to persist selection.

Return a stable identifier from `Key(row)` to make selection follow its rows when the source is sorted, filtered or extended. A `DataSource` also needs `IndexOf(self, key)`, which returns the current index or nil once the row is gone. Up to 1000 selected rows are tracked. `SelectionChanged` does not fire when a selected row only moves.

Ctrl+C and `:CopySelection()` pass the selected rows to `Copy(text)`, with tabs between visible columns and a new line per row. `CellClicked(index, row, columnId)` reports the clicked cell. `RowExpand(index, row, open)` receives Left and Right for tree-like rows. `RowClicked(index, row)` handles a click, `RowInvoked(index, row)` handles double-click or Enter. Right-click calls `RowContextRequested(index, position)` and can open the items returned by `RowMenu(index, row)`.

## Filling the page

Set `Height = "Fill"` to use the space left on the page or in a splitter pane. `MinHeight` sets the smallest size before the page scrolls. Give the tab `FullWidth = true` so the section spans a wide window. Use one filling control per page or pane.

## Updating

The 32 px header stays pinned. Rows use 40 px or 32 px with `Compact`. Options include `AlternatingRows`, `Dividers`, `CellTooltip`, `Loading`, `EmptyTitle`, `EmptyIcon` and `EmptyText`. Call `:SetLoading(boolean)` during a query and `:SetEmpty(title?, text?)` when the reason for an empty grid changes, for example from "not started" to "no matches". `:Refresh()` reads the count and rebinds the viewport plus five overscan slots. A count-only source change preserves existing bindings. Call `:Refresh(true)` if existing values also changed. Rebinding yields between rows after roughly 3 ms. Individual callbacks, selection enumeration and client sorting can take longer. Call `:Destroy()` to release the pool.
