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

Properties are grouped in first-seen category order. Click a category to toggle it. Uncategorised values have no header. Supply `Format(value)` for a custom string. The same string appears in the truncation tooltip and goes to `Copy` on double-click, Enter or the Copy value menu action. `:CopyValue(i)` takes an original property index. Roblox clipboard integration belongs to the host. The demo writes into a selectable text block.

Use `:SetProperties(list)` when selection changes. Collapsed categories persist by name. Grouping and formatting traverse the property list, while only visible rows and overscan receive GUI instances. Release the inspector with `:Destroy()`.
