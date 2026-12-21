# StatusBar

```luau
local footer = window:AddStatusBar({ Segments = {
    { Icon = "check", Text = "Ready" }, { Separator = true }, { Text = "Read only", Width = 120 },
} })
footer:SetSegments({{ Text = "Reading results", Progress = 0.6 }})
```

A window owns one 32 px footer. Adding another replaces it. `:Destroy()` restores the content height. Explicit widths are logical pixels. Other segments share remaining space. The progress fraction runs from zero to one. Separators reserve 12 px by default.

For longer values, use `section:AddSelectableTextBlock({Text = "...", Monospace = true, Height = 64, Copy = callback})`. The callback receives the whole value. Both text block variants support `:SetText(text)`, `:GetText()`, `:Copy()` and `:Destroy()`.
