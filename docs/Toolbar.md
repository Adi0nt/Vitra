# Toolbar

A Toolbar puts search boxes, dropdowns and commands in one compact strip above results. Use it on tool pages, where one settings row per option would push the content off screen.

```luau
local toolbar = section:AddToolbar({ Items = {
    { Kind = "Search", Id = "query", Placeholder = "Name or value", Submitted = runScan },
    { Kind = "Dropdown", Id = "type", Title = "Type", Values = { "Any type", "string", "number" } },
    { Kind = "Toggle", Id = "case", Title = "Match case", Icon = "text", IconOnly = true },
    { Kind = "Separator" },
    { Kind = "Button", Id = "scan", Title = "Scan", Icon = "play", Style = "Accent", Callback = runScan },
    { Kind = "Button", Id = "stop", Title = "Stop", Icon = "stop", Style = "Subtle", Disabled = true },
} })
toolbar:SetEnabled("stop", true)
print(toolbar:GetText("query"), toolbar:IsChecked("case"))
```

## Items

| Kind | Options | Notes |
| --- | --- | --- |
| `Search`, `Input` | `Placeholder`, `Text`, `Icon`, `Changed(text)`, `Submitted(text)` | `Submitted` runs on Enter. The box takes spare width unless you set `Width`. |
| `Dropdown` | `Values`, `Text` (initial value), `Changed(value)` | `Title` becomes the tooltip. Width follows the longest value up to 220 px. |
| `Button` | `Icon`, `IconOnly`, `Style` (`"Standard"`, `"Accent"`, `"Subtle"`), `Callback(button)` | The callback receives the button, usable as a flyout `Anchor`. |
| `Toggle` | `Icon`, `IconOnly`, `Checked`, `Toggled(checked)` | Shows an accent plate while checked. |
| `Separator`, `Spacer` | | A separator hides at the start or end of a line. A spacer takes spare width. |

Every item accepts `Id`, `Width`, `Fill` and `Disabled`. Icon-only commands show their `Title` as a tooltip. Set `Tooltip` to replace it. Items that do not fit move to another line, and the strip grows to hold them.

## Handle

`:GetText(id)`, `:SetText(id, text)`, `:SetValues(id, values)`, `:IsChecked(id)`, `:SetChecked(id, checked)`, `:IsEnabled(id)`, `:SetEnabled(id, enabled)`, `:SetItemVisible(id, visible)`, `:Focus(id)` and `:Destroy()`. An unknown `Id` raises an error.
