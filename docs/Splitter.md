# Splitter

```luau
local split = section:AddSplitter({ Height = "Fill", SecondSize = 300, Min = 200, SecondMin = 240 })
local grid = split:AddDataGrid(split.First, gridOptions)
local side = split:Controls(split.Second)
side:AddCommandBar(commandOptions)
local inspector = side:AddPropertyGrid({ Height = "Fill", Properties = {} })
```

`AddGridSplitter` is an alias. The default divider is vertical. Set `Horizontal = true` to stack panes. Size is the divider center in logical pixels, with a 10 px hit area. `First` and `Second` are clipped frames. `:Controls(pane)` returns the section methods for that pane, so any control except another splitter or an expander can go in it. Controls stack from the top. Give one of them `Height = "Fill"` to use the rest of the pane.

`Height = "Fill"` on the splitter uses the space left on the page, down to `MinHeight`. By default the first pane keeps its size and the second takes the rest. Set `SecondSize` instead of `Size` to keep the second pane fixed, which suits an inspector beside a list. `:SetSize`, `:GetSize` and `Resized` then measure the second pane.

 Drag, use arrow keys in 8 px steps or double-click to reset. `:SetSize(n)`, `:GetSize()`, `:Reset()` and `Resized(n)` use clamped sizes. Available space and `SecondMin` take priority over the first minimum. Use `Config` and `Id` to store size. Destroying the splitter also destroys controls created through its pane methods.

For an existing SplitView, use `Resizable = true` with `PaneWidth`, `MinWidth`, `MaxWidth` and `Resized`. It retains its automatic overlay behavior.
