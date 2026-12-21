# StatusBar

```luau
local footer = window:AddStatusBar({ Segments = {
    { Icon = "check", Text = "Ready" }, { Separator = true }, { Text = "Read only", Width = 120 },
} })
footer:SetSegments({{ Text = "Reading results", Progress = 0.6 }})
```

A window owns one 32 px footer. Adding another replaces it. `:Destroy()` restores the content height. Explicit widths are logical pixels. Other segments share remaining space. `Width = "Auto"` fits the text. The progress fraction runs from zero to one, and `Busy = true` shows an indeterminate bar instead. `Kind` (`"Info"`, `"Success"`, `"Warning"`, `"Error"`) adds the matching icon and colour. `Tooltip` holds text that may not fit.

`:SetSegments` updates matching segments in place, so you can call it often while work is running. Separators reserve 12 px by default.

For longer values, use `section:AddSelectableTextBlock({Text = "...", Monospace = true, Height = 64, Copy = callback})`. The callback receives the whole value. Both text block variants support `:SetText(text)`, `:GetText()`, `:Copy()` and `:Destroy()`.
