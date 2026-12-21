# PropertyGrid

```luau
local inspector = section:AddPropertyGrid({
    Height = 280,
    Properties = {
        { Category = "Identity", Name = "Name", Value = "Workspace" },
        { Category = "Memory", Name = "Bytes", Value = 4096, Glyph = "#" },
    },
    Copy = function(text) output:SetText(text) end,
})
inspector:SetExpanded("Memory", false)
```

## Types, trees and links

```luau
inspector:SetProperties({
    { Id = "config", Name = "config", Type = "table", Value = "{ 2 fields }", Category = "Upvalues", Expanded = true },
    { Id = "config.retries", Name = "retries", Value = 5, Category = "Upvalues", Depth = 1 },
    { Id = "owner", Name = "owner", Type = "Instance", Value = "Workspace.Door", Category = "Upvalues", Invoked = openOwner },
    { Id = "risk", Name = "Severity", Value = "High", Category = "Finding", Tone = "Error" },
})
```

Each row shows a symbol for `Type`, or for the type of `Value` when `Type` is absent. Set `Type` when values are already formatted as text. A `Glyph` replaces the symbol and `TypeGlyphs = false` removes them all.

A property with `Expanded` set to true or false shows an expand button. The button, Left, Right and Enter call `Toggled(property, open)`. Update your data there and call `:SetProperties` with children at `Depth + 1`. The grid does not load children itself.

A property with `Invoked` is drawn as a link. Clicking its value or pressing Enter runs the callback. `Tone` colours a value as described for [DataGrid](DataGrid.md). `PropertyMenu(property)` adds entries below Open, Copy value and Copy name.

## Grouping and updates

Properties are grouped in first-seen category order. Click a category to toggle it. Uncategorised values have no header. Supply `Format(value)` for a custom string. The same string appears in the truncation tooltip and goes to `Copy` on double-click, Enter or the Copy value menu action. `:CopyValue(i)` takes an original property index. Roblox clipboard integration belongs to the host. The demo writes into a selectable text block.

Use `:SetProperties(list)` when selection changes and pass `true` as the second argument to return to the top. Give properties an `Id` so selection survives an update. `:SetFilter(text)` matches names and values and also shows matches in collapsed categories. `Height = "Fill"`, `MinHeight`, `EmptyTitle`, `EmptyIcon` and `EmptyText` work as they do in DataGrid. Collapsed categories persist by name. Grouping and formatting traverse the property list, while only visible rows and overscan receive GUI instances. Release the inspector with `:Destroy()`.
