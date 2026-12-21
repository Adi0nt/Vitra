# Splitter

```luau
local split = section:AddSplitter({ Height = 320, Size = 400, Min = 120, Max = 720, SecondMin = 140 })
local grid = split:AddDataGrid(split.First, gridOptions)
local inspector = split:AddPropertyGrid(split.Second, inspectorOptions)
```

`AddGridSplitter` is an alias. The default divider is vertical. Set `Horizontal = true` to stack panes. Size is the divider center in logical pixels, with a 10 px hit area. `First` and `Second` are clipped frames. Match child heights to the available pane height. Drag, use arrow keys in 8 px steps or double-click to reset. `:SetSize(n)`, `:GetSize()`, `:Reset()` and `Resized(n)` use clamped sizes. Available space and `SecondMin` take priority over the first minimum. Use `Config` and `Id` to store size. Destroying the splitter also destroys controls created through its pane methods.

For an existing SplitView, use `Resizable = true` with `PaneWidth`, `MinWidth`, `MaxWidth` and `Resized`. It retains its automatic overlay behavior.
