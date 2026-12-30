--!strict
-- Offline interaction test. Signals are synchronous and tweens jump to their end state.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rb = require("@lune/roblox")
local function loadModule(path: string, env: any)
	return luau.load(fs.readFile(path), { environment = env, injectGlobals = true, debugName = path })()
end
local liveConnections, liveObjects = 0, 0
local function signal()
	local listeners = {}
	return {
		Connect = function(_, callback)
			liveConnections += 1
			listeners[callback] = true
			local conn = { Connected = true }
			function conn:Disconnect()
				if not self.Connected then
					return
				end
				self.Connected = false
				liveConnections -= 1
				listeners[callback] = nil
			end
			return conn
		end,
		Once = function(self, callback)
			local conn: any
			conn = self:Connect(function(...: any)
				conn:Disconnect()
				callback(...)
			end)
			return conn
		end,
		fire = function(...: any)
			for callback in listeners do
				callback(...)
			end
		end,
		empty = function()
			return next(listeners) == nil
		end,
		count = function()
			local n = 0
			for _ in listeners do
				n += 1
			end
			return n
		end,
	}
end
local heldKeys: { [any]: boolean } = {}
local focusedTextBox: any = nil
local lastInput = "Keyboard"
local input = {
	GetLastInputType = function()
		return { Name = lastInput }
	end,
	IsKeyDown = function(_, key)
		return heldKeys[key] == true
	end,
	InputBegan = signal(),
	GetFocusedTextBox = function()
		return focusedTextBox
	end,
	InputChanged = signal(),
	InputEnded = signal(),
	WindowFocusReleased = signal(),
}
local registry: any = {}
local objects: any = setmetatable({}, {
	__index = function(_, key)
		if not key:match("^Tree_") and not key:match("^Toggle_") and not key:match("^Item_") then
			return nil
		end
		for i = #registry, 1, -1 do
			local obj = registry[i]
			if obj.Name == key and not obj.disposed then
				return obj
			end
		end
		return nil
	end,
})
local tweenCount, tweenStep = 0, 1e9
local function instance(class: string): any
	liveObjects += 1
	local object: any = {
		Enabled = true,
		IsA = function(_, name)
			return class == name or (name == "GuiObject" and class ~= "ScreenGui" and class:sub(1, 2) ~= "UI")
		end,
		Destroy = function(self)
			if not self.disposed then
				liveObjects -= 1
			end
			self.disposed = true
		end,
		IsDescendantOf = function(self, ancestor)
			local node = self.Parent
			while node do
				if node == ancestor then
					return true
				end
				node = node.Parent
			end
			return false
		end,
		GetChildren = function(self)
			local children = {}
			for _, other in registry do
				if other.Parent == self and not other.disposed then
					table.insert(children, other)
				end
			end
			return children
		end,
		FindFirstAncestorWhichIsA = function(self, cls)
			return if cls == "ScrollingFrame" then { AbsolutePosition = rb.Vector2.zero } else nil
		end,
		CaptureFocus = function(self)
			self.Focused.fire()
		end,
		FindFirstChildOfClass = function(self, cls: string)
			return self[cls]
		end,
		Name = class,
		Size = if class == "Part" then rb.Vector3.one else nil,
		Scale = if class == "BlockMesh" then rb.Vector3.one else nil,
		Offset = if class == "BlockMesh" then rb.Vector3.zero else nil,
		TextBounds = rb.Vector2.new(48, 18),
		AbsolutePosition = rb.Vector2.zero,
		CanvasPosition = rb.Vector2.zero,
		AbsoluteCanvasSize = rb.Vector2.zero,
		AbsoluteSize = rb.Vector2.new(1280, 720),
	}
	for _, event in
		{
			"TouchPinch",
			"InputChanged",
			"InputBegan",
			"Activated",
			"Focused",
			"FocusLost",
			"MouseMoved",
			"MouseEnter",
			"MouseLeave",
			"MouseButton1Down",
			"MouseButton1Up",
			"Changed",
			"Destroying",
		}
	do
		object[event] = signal()
	end
	object.GetPropertyChangedSignal = function()
		return object.Changed
	end
	return object
end
local services: any = {
	GuiService = instance("GuiService"),
	TextService = {
		GetTextSize = function(_, text, size, font)
			local _, nl = text:gsub("\n", "")
			if font == rb.Enum.Font.Code then
				return rb.Vector2.new(80, (nl + 1) * size)
			end
			return rb.Vector2.new(80, if text == "Two lines" then 28 elseif nl > 0 then (nl + 1) * 16 else 14)
		end,
	},
	UserInputService = input,
}
local function mockTypeof(value)
	if type(value) == "table" and value.Destroy and value.AbsoluteSize then
		return "Instance"
	end
	return typeof(value)
end
local env = table.clone(rb)
local timers: { [any]: boolean } = {}
local timerEntries: { [thread]: any } = {}
env.task = {
	delay = function(duration, fn, ...)
		local args = table.pack(...)
		local co: thread
		co = coroutine.create(function()
			fn(table.unpack(args, 1, args.n))
		end)
		local token = {
			seconds = duration,
			thread = co,
			run = function()
				timerEntries[co] = nil
				local ok, err = coroutine.resume(co)
				if not ok then
					error(err, 0)
				end
			end,
		}
		timers[token] = true
		timerEntries[co] = token
		return co
	end,
	defer = function() end,
	cancel = function(co)
		local token = timerEntries[co]
		if token then
			timers[token] = nil
			timerEntries[co] = nil
		end
		if type(co) == "thread" and coroutine.status(co) == "suspended" then
			coroutine.close(co)
		end
	end,
}
-- The libraries isolate errors in callbacks. Collect them, so a failed check in one still fails the test.
local problems: { string } = {}
local function report(...: any)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	table.insert(problems, table.concat(parts, " "))
end
local core = {
	Purgare = loadModule("src/Core/Purgare.luau", { typeof = mockTypeof, task = env.task }),
	Nuntiare = loadModule("src/Core/Nuntiare.luau", { typeof = mockTypeof, task = env.task }),
	Creator = {},
	WindowLayout = loadModule("src/Core/WindowLayout.luau", rb),
}
env.game = {
	Destroy = function(obj)
		obj:Destroy()
	end,
	GetService = function(_, name)
		return services[name]
	end,
}
env.script = { Parent = { Parent = { Core = core } } }
env.require = function(value)
	return value
end
local libraryEnv = table.clone(env)
libraryEnv.warn = report
libraryEnv.typeof = mockTypeof
for _, name in { "Fluere", "Movere", "Premere", "Volvere", "Tingere" } do
	(core :: any)[name] = loadModule(`src/Core/{name}.luau`, libraryEnv)
end
-- Animations jump to their end state.
do
	local movere: any = (core :: any).Movere
	local tween = movere.tween
	movere.tween = function(options)
		tweenCount += 1
		local track = tween(options)
		movere.step(tweenStep)
		return track
	end
end
env.Instance = { new = instance }
local components = env.script.Parent
env.script = { Parent = core }
(core :: any).Maid = loadModule("src/Core/Maid.luau", env)
local runtimeEnv = table.clone(env)
runtimeEnv.typeof = mockTypeof
core.Theme = loadModule("src/Core/Theme.luau", env)
core.Motion = loadModule("src/Core/Motion.luau", env)
core.Reactive = table.clone(loadModule("src/Core/Reactive.luau", env))
local originalCreate = core.Reactive.create
local createdLabels: { any } = {}
local createdToggles: { any } = {}
core.Reactive.create = function(...)
	local obj = originalCreate(...)
	table.insert(registry, obj)
	objects[obj.Name] = obj
	if obj.Name == "Label" then
		table.insert(createdLabels, obj)
	elseif obj.Name == "Toggle" then
		table.insert(createdToggles, obj)
	end
	if obj.Parent and (obj.Name == "UICorner" or obj.Name == "UIStroke" or obj.Name == "UIListLayout") then
		obj.Parent[obj.Name] = obj
	end
	return obj
end
core.IconMasks = loadModule("src/Core/IconMasks.luau", env)
local serde = require("@lune/serde")
services.HttpService = {
	JSONEncode = function(_, data)
		return serde.encode("json", data)
	end,
	JSONDecode = function(_, json)
		return serde.decode("json", json)
	end,
}
core.Config = loadModule("src/Core/Config.luau", env)
core.Glass = loadModule("src/Core/Glass.luau", env)
-- Camera effects share a single render listener across opting-in windows.
do
	local before, links = liveObjects, liveConnections
	local scene, lighting = instance("Workspace"), instance("Lighting")
	local render, vr = signal(), signal()
	local function camera()
		local cam = instance("Camera")
		cam.CFrame = rb.CFrame.new()
		cam.NearPlaneZ = -0.1
		cam.ViewportSize = rb.Vector2.new(2034, 1124)
		cam.ChildAdded, cam.ChildRemoved = signal(), signal()
		cam.ScreenPointToRay = function(_, x, y)
			return { Direction = cam.CFrame:VectorToWorldSpace(rb.Vector3.new(x / 1000, -y / 1000, -1).Unit) }
		end
		return cam
	end
	scene.CurrentCamera = camera()
	lighting.ChildAdded, lighting.ChildRemoved = signal(), signal()
	local user = {
		VREnabled = false,
		GetPropertyChangedSignal = function()
			return vr
		end,
	}
	local glassServices = {
		Workspace = scene,
		Lighting = lighting,
		UserInputService = user,
		RunService = {
			IsClient = function()
				return true
			end,
			PreRender = render,
		},
	}
	local probe = table.clone(env)
	local deferred = {}
	probe.task = table.clone(env.task)
	probe.task.defer = function(fn)
		table.insert(deferred, fn)
	end
	local function frameStep()
		render.fire()
		for _, fn in deferred do
			fn()
		end
		table.clear(deferred)
	end
	probe.game = {
		GetService = function(_, name)
			return glassServices[name]
		end,
	}
	local glass = loadModule("src/Core/Glass.luau", probe)
	local a, b = core.Purgare.new(), core.Purgare.new()
	local frame, other = instance("Frame"), instance("Frame")
	glass.attach(a, frame)
	local part, mesh = objects.AcrylicPane, objects.AcrylicMesh
	assert(part and not part.CanQuery and not part.CanCollide and part.Parent.Parent == scene.CurrentCamera)
	local view = frame.AbsoluteSize
	local start = mesh.Offset
	frame.AbsolutePosition = rb.Vector2.new(100, 10)
	render.fire()
	assert(start == mesh.Offset, "placement waits for later PreRender listeners")
	frameStep()
	assert(start ~= mesh.Offset)
	-- No corner of the drawn pane may show past the gutters, on either side of the screen center.
	assert(mesh.Parent == part and mesh.Scale.Z == 0)
	local half = { -0.5, 0.5 }
	-- Checks the drawn edges in pixels, 13 by 7 px inside the frame except on short views.
	local function edges(where: string, inset: any?)
		local cam = scene.CurrentCamera
		assert(part.CFrame == cam.CFrame, `{where}: the pane stays at the camera`)
		local gutter = inset or rb.Vector2.new(13, 7)
		local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
		for _, x in half do
			for _, y in half do
				for _, z in half do
					local corner = mesh.Offset + part.Size * mesh.Scale * rb.Vector3.new(x, y, z)
					assert(corner.Z < cam.NearPlaneZ, `{where}: clipped by the near plane`)
					local reach = objects.VitraGlass.FocusDistance + 0.5
					assert(corner.Magnitude < reach * 0.6, `{where}: past the full blur range`)
					local px, py = corner.X * 1000 / -corner.Z, -corner.Y * 1000 / -corner.Z
					left, top = math.min(left, px), math.min(top, py)
					right, bottom = math.max(right, px), math.max(bottom, py)
				end
			end
		end
		local low, high = frame.AbsolutePosition + gutter, frame.AbsolutePosition + view - gutter
		assert(math.abs(left - low.X) < 0.1 and math.abs(top - low.Y) < 0.1, `{where}: top left`)
		assert(math.abs(right - high.X) < 0.1 and math.abs(bottom - high.Y) < 0.1, `{where}: bottom right`)
	end
	for _, at in { { -1600, -900 }, { 300, 200 }, { -1600, 200 }, { 300, -900 }, { -640, -360 } } do
		frame.AbsolutePosition = rb.Vector2.new(at[1], at[2])
		frameStep()
		edges(`window at {at[1]}, {at[2]}`)
	end
	assert(math.abs(mesh.Offset.Z + 0.17) < 1e-6)
	do
		local cam = scene.CurrentCamera
		for _, near in { -0.25, -0.5, -0.1 } do
			cam.NearPlaneZ = near
			frameStep()
			edges(`near plane {near}`)
		end
		for _, tall in { 390, 539, 540, 1192 } do
			cam.ViewportSize = rb.Vector2.new(2034, tall)
			frameStep()
			edges(`view {tall} px tall`, if tall < 540 then rb.Vector2.new(5, 5) else nil)
		end
		-- Far from the origin and rotated, where single precision world positions are coarse.
		cam.CFrame = rb.CFrame.new(9000.123, 512.4, -7000.77) * rb.CFrame.Angles(0.4, 2.1, 0.2)
		frameStep()
		edges("far from the origin")
		assert(math.abs(mesh.Offset.Z + 0.5) < 1e-6, "distant panes sit deeper to hide rounding")
		local scale, offset = mesh.Scale, mesh.Offset
		cam.CFrame *= rb.CFrame.Angles(0.3, -0.7, 0)
		frameStep()
		edges("turned camera")
		assert(mesh.Scale == scale and mesh.Offset == offset, "turning the camera leaves the mesh alone")
		-- Small windows keep most of their pane.
		local size = frame.AbsoluteSize
		frame.AbsoluteSize = rb.Vector2.new(60, 40)
		frameStep()
		local px = part.Size.X * mesh.Scale.X * 1000 / -mesh.Offset.Z
		assert(math.abs(px - 48) < 0.1, "gutters are capped at a tenth of each side")
		-- Near the origin, a small pane at the center needs no focus distance at all.
		cam.CFrame = rb.CFrame.new()
		frame.AbsolutePosition = rb.Vector2.new(-30, -20)
		frameStep()
		assert(objects.VitraGlass.FocusDistance == 0)
		frame.AbsoluteSize = size
	end
	glass.attach(b, other)
	assert(part.disposed and mesh.disposed and render.count() == 1)
	local function panes()
		local n = 0
		for _, obj in registry do
			if obj.Name == "AcrylicPane" and not obj.disposed then
				assert(obj.Parent == objects.VitraGlass)
				n += 1
			end
		end
		return n
	end
	assert(panes() == 2)
	local external = instance("DepthOfFieldEffect")
	external.Name = "VitraGlass"
	lighting.DepthOfFieldEffect = external
	lighting.ChildAdded.fire(external)
	assert(panes() == 0 and render.empty() and not external.disposed)
	lighting.DepthOfFieldEffect = nil
	lighting.ChildRemoved.fire(external)
	assert(panes() == 2)
	user.VREnabled = true
	vr.fire()
	assert(render.empty() and panes() == 0)
	user.VREnabled = false
	vr.fire()
	a:Destroy()
	assert(panes() == 1)
	local old = scene.CurrentCamera
	scene.CurrentCamera = nil
	scene.Changed.fire()
	assert(old.ChildAdded.empty() and render.empty())
	scene.CurrentCamera = camera()
	scene.Changed.fire()
	assert(panes() == 1 and objects.VitraGlass.Parent == scene.CurrentCamera)
	b:Destroy()
	assert(objects.VitraGlass.disposed and panes() == 0 and render.empty())
	for _, obj in { old, scene.CurrentCamera, scene, lighting, external, frame, other } do
		obj:Destroy()
	end
	assert(liveObjects == before and liveConnections == links)
end
core.Appearance = loadModule("src/Core/Appearance.luau", env)
core.UI = loadModule("src/Core/UI.luau", env)
local virtualEnv = table.clone(env)
local simulatedTime: number? = nil
virtualEnv.os = {
	clock = function()
		return simulatedTime or os.clock()
	end,
}
core.VirtualWindow = loadModule("src/Core/VirtualWindow.luau", virtualEnv)
core.JsonText = loadModule("src/Core/JsonText.luau", env)
core.Reorder = loadModule("src/Core/Reorder.luau", env)
core.Shortcuts = loadModule("src/Core/Shortcuts.luau", env)
-- A partially rolled-out property must only disable its own feature.
do
	local probeEnv = table.clone(runtimeEnv)
	local probes = {}
	probeEnv.Enum = setmetatable({
		GradientType = { Conical = "Conical" },
		GradientTileMode = { Clamp = "Clamp" },
		BorderStrokePosition = { Inner = "Inner" },
	}, {
		__index = function(_, key)
			return env.Enum[key]
		end,
	})
	probeEnv.Instance = {
		new = function(class)
			local probe = instance(class)
			probes[class] = probe
			return setmetatable(probe, {
				__newindex = function(self, key, value)
					if key == "TileMode" then
						error("Property unavailable")
					end
					rawset(self, key, value)
				end,
			})
		end,
	}
	local partial = loadModule("src/Core/UI.luau", probeEnv)
	assert(partial.hasNativeShadow and partial.hasInnerStroke and not partial.hasConicalGradient)
	assert(probes.UIGradient.Type == "Conical")
	assert(probes.UIGradient.disposed and probes.UIShadow.disposed and probes.UIStroke.disposed)
end
env.script = { Parent = components }
for _, name in
	{
		"Identity",
		"Paragraph",
		"Button",
		"Toggle",
		"Slider",
		"Input",
		"JsonEditor",
		"Keybind",
		"AutoSuggest",
		"Dropdown",
		"ColorPicker",
		"ThemePicker",
		"Choice",
		"Feedback",
		"NumberBox",
		"Notification",
		"InfoBar",
		"Actions",
		"Gallery",
		"SelectorBar",
		"Pickers",
		"BreadcrumbBar",
		"CommandBar",
		"NavigationExtras",
		"TeachingTip",
		"RangeSlider",
		"Collection",
		"TreeView",
		"TagBox",
		"ListView",
		"LogView",
		"TabView",
		"DataGrid",
		"PropertyGrid",
		"Splitter",
		"SplitView",
		"ItemsRepeater",
		"Toolbar",
		"StatusBar",
		"TextBlock",
		"Gestures",
		"ScrollViewer",
		"Section",
		"Tab",
		"TitleSearch",
		"Dialog",
	}
do
	components[name] = loadModule("src/Components/" .. name .. ".luau", env)
end
local Window = loadModule("src/Components/Window.luau", env)
local w = Window.new({ Scale = 1, Title = "Test", Parent = {}, Icon = "test", Subtitle = "Subtitle" })
local function pointer(kind, x, y)
	return { UserInputType = kind, Position = rb.Vector3.new(x, y, 0) }
end
local kinds = rb.Enum.UserInputType
assert(objects.Vitra.DisplayOrder == 1)
local shell = objects.Window
assert(w:GetScale() == 1 and w:GetMotion() == "Full")
assert(core.UI.filledGlyph("vitra:folder") == "folderFilled" and core.UI.filledGlyph("close") == nil)
assert(objects.PaneSurface.BackgroundTransparency == 0)
objects["ResizeEdge-1_0"].InputBegan.fire(pointer(kinds.MouseButton1, 260, 300))
input.InputChanged.fire(pointer(kinds.MouseMovement, 280, 330))
assert(shell.Position.X.Offset == 280 and shell.Size.X.Offset == 740 and shell.Size.Y.Offset == 540)
input.InputChanged.fire(pointer(kinds.MouseMovement, 260, 300))
input.InputEnded.fire(pointer(kinds.MouseButton1, 260, 300))
w:SetScale(0.85)
assert(w:GetScale() == 0.85 and objects.UIScale.Scale == 0.85)
w:SetScale(nil)
assert(w:GetScale() == 0.9)
w:SetScale(1)
local border = objects.WindowBorder
-- Windows outlines a window with a translucent gray, not with the stroke its controls use.
assert(not w:GetAccentTitleBar() and border.UIStroke.Color == core.Theme.Dark.DialogStroke)
assert(border.UIStroke.Transparency == core.Theme.Dark.DialogStrokeTransparency)
assert(border.Parent == shell and border.Size == rb.UDim2.fromScale(1, 1) and border.ZIndex > 1)
assert(not shell.UIStroke and not border.Active and border.BackgroundTransparency == 1)
w:SetAccentTitleBar(true)
assert(objects.TitleBar.BackgroundTransparency == 0)
for _, color in { rb.Color3.new(1, 1, 1), rb.Color3.new(0, 0, 0) } do
	w:SetAccent(color)
	assert(objects.TitleBar.BackgroundColor3 == color and border.UIStroke.Color == color)
	assert(border.UIStroke.Transparency == 0)
	assert(objects.Title.TextColor3 == core.Theme.accentInk(color))
	assert(objects.Bar.BackgroundColor3 == objects.Title.TextColor3)
end
w:SetAccent(nil)
w:SetAccentTitleBar(false)
assert(border.UIStroke.Color == core.Theme.Dark.DialogStroke)
w:SetTheme("Light")
assert(border.UIStroke.Color == core.Theme.Light.DialogStroke and border.UIStroke.Transparency > 0)
w:SetTheme("Dark")
assert(objects.TitleBar.BackgroundTransparency == 1 and objects.Title.TextColor3 == core.Theme.Dark.TextPrimary)
assert(shell.Position.X.Offset == 260)
objects.Maximize.Activated.fire()
assert(shell.Size.X.Offset == 1280 and shell.Size.Y.Offset == 720)
assert(shell.Position == rb.UDim2.new() and shell.UICorner.CornerRadius.Offset == 0)
assert(
	not objects.WindowBorder.Visible
		and not objects.Resize.Visible
		and objects.ElevationOuter.BackgroundTransparency == 1
)
objects.Maximize.Activated.fire()
assert(shell.Position.X.Offset == 260 and shell.Size.X.Offset == 760)
objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 300, 100))
input.InputChanged.fire(pointer(kinds.MouseMovement, 320, 120))
assert(shell.Position.X.Offset == 280)
input.InputEnded.fire(pointer(kinds.MouseButton1, 320, 120))
local touch = pointer(kinds.Touch, 0, 0)
objects.Resize.InputBegan.fire(touch)
input.InputChanged.fire(pointer(kinds.Touch, 80, 80))
assert(shell.Size.X.Offset == 760)
touch.Position = rb.Vector3.new(50, 40, 0)
input.InputChanged.fire(touch)
assert(shell.Size.X.Offset == 810 and shell.Size.Y.Offset == 580)
input.WindowFocusReleased.fire()
objects.ToggleNavigation.Activated.fire()
assert(w.Navigation.Size.X.Offset == 48)
objects.Minimize.Activated.fire()
assert(shell.Size.Y.Offset == 48 and not objects.Body.Visible)
objects.Minimize.Activated.fire()
assert(shell.Size.Y.Offset == 580 and objects.Body.Visible)
w:SetTheme("Light")
assert(w.Content.BackgroundColor3 == core.Theme.Light.LayerFillDefault)
objects.SafeArea.AbsoluteSize = rb.Vector2.new(360, 640)
objects.SafeArea.Changed.fire()
assert(shell.Size.X.Offset == 344 and w.Navigation.Size.X.Offset == 0)
assert(w.Content.Size.X.Offset == 0 and not w.Navigation.Visible)
objects.ToggleNavigation.Activated.fire()
assert(w.Navigation.Size.X.Offset == 232 and w.Content.Size.X.Offset == 0 and objects.DismissNavigation.Visible)
do
	-- An overlay pane floats over the page: rounded on its open side, outlined, and with no dimming.
	local pane = objects.PaneSurface
	assert(pane.Visible and pane.Parent == w.Navigation.Parent and pane.Size == w.Navigation.Size)
	assert(pane.ZIndex < w.Navigation.ZIndex and objects.DismissNavigation.BackgroundTransparency == 1)
	assert(pane.UICorner.CornerRadius.Offset == 8 and pane.UICorner.TopLeftRadius.Offset == 0)
	assert(pane.UIStroke.Transparency == core.Theme.Light.FlyoutStrokeTransparency)
end
objects.DismissNavigation.Activated.fire()
assert(not w.Navigation.Visible and not objects.DismissNavigation.Visible)
local a = w:AddTab({ Title = "General", Icon = "rbxassetid://123" })
services.GuiService.SelectedObject = objects.ToggleNavigation
objects.ToggleNavigation.Activated.fire()
assert(services.GuiService.SelectedObject == objects.General and w.Navigation.SelectionGroup)
input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Escape, UserInputType = kinds.Keyboard })
assert(not w.Navigation.Visible and input.InputBegan.empty())
assert(services.GuiService.SelectedObject == objects.ToggleNavigation and not w.Navigation.SelectionGroup)
services.GuiService.SelectedObject = nil
objects.ToggleNavigation.Activated.fire()
objects.General.Activated.fire()
assert(not w.Navigation.Visible and not objects.DismissNavigation.Visible)
a.Content.MouseEnter.fire()
a.Content.MouseMoved.fire(1279, 50)
assert(a.Content.ScrollBarThickness == 7 and a.Content.ScrollBarImageTransparency == 0.05)
a.Content.MouseLeave.fire()
assert(a.Content.ScrollBarThickness == 3 and a.Content.ScrollBarImageTransparency == 1)
local generalRule, generalFade = objects.HeaderDivider, objects.PageFade
assert(not generalRule.Visible and not generalFade.Visible)
local generalHeading = objects.PageTitle
assert(generalHeading.Visible and generalHeading.Parent == w.Content)
local first = objects.General
local pill = objects.Indicator
assert(a:IsSelected() and a.Content.Visible and pill.Size.Y.Offset == 16)
assert(objects.Icon.Image == "rbxassetid://123")
local b = w:AddTab({ Title = "About" })
local aboutHeading = objects.PageTitle
local second = objects.About
second.AbsolutePosition = rb.Vector2.new(0, 42)
local label = objects.Label
assert(not b:IsSelected() and not b.Content.Visible and objects.Initial.Text == "A")
w.Navigation.AbsoluteSize = rb.Vector2.new(48, 500)
w.Navigation.Changed.fire()
assert(not label.Visible)
w.Navigation.AbsoluteSize = rb.Vector2.new(200, 500)
w.Navigation.Changed.fire()
assert(label.Visible)
a.Content.CanvasPosition = rb.Vector2.new(0, 120)
a.Content.Changed.fire()
assert(generalRule.Visible and generalRule.BackgroundTransparency == 0)
w:SetMotion("Reduced")
assert(w:GetMotion() == "Reduced")
second.Activated.fire()
assert(pill.Position.Y.Offset == 60 and objects.Indicator == pill)
assert(aboutHeading.Visible and not generalHeading.Visible and not generalRule.Visible)
assert(b:IsSelected() and not a.Content.Visible and pill.Size.Y.Offset == 16 and pill.Parent == objects.IndicatorLane)
w:SetMotion("Off")
assert(w:GetMotion() == "Off")
local beforeSelection = tweenCount
a:Select()
b:Select()
assert(tweenCount == beforeSelection and not generalFade.Visible and b:IsSelected())
w:SetTheme("Dark")
assert(objects.Indicator.BackgroundColor3 == core.Theme.Dark.AccentFillDefault)
a:Select()
assert(a.Content.CanvasPosition.Y == 120 and not b.Content.Visible and generalRule.Visible and not generalFade.Visible)
objects.TabList.AbsoluteSize = rb.Vector2.new(48, 48)
w:SetMotion("Full")
local c = w:AddTab({ Title = "More" })
c:Select()
-- The last item keeps the list's 8px end margin in view.
assert(objects.TabList.CanvasPosition.Y == 76)
c:Destroy()
assert(b:IsSelected())
b:Destroy()
b:Destroy()
b:Select()
assert(a:IsSelected() and second.disposed and second.Activated.empty())
a:Destroy()
assert(first.disposed and not a:IsSelected())
local last = w:AddTab({ Title = "Last" })
local navBadge, navText = objects.InfoBadge, objects.BadgeText
assert(last:IsSelected())
local section = last:AddSection({ Title = "Test" })
do
	local base, links = liveObjects, liveConnections
	local hits = 0
	local swipe = section:AddSwipeControl({
		Title = "Message",
		Left = {
			Title = "Archive",
			Callback = function()
				hits += 1
			end,
		},
	})
	objects.SwipeFace.InputBegan.fire(pointer(kinds.MouseButton1, 0, 0))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 70, 2))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 70, 2))
	assert(objects.Archive.Visible)
	objects.Archive.Activated.fire()
	assert(hits == 1 and not objects.Archive.Visible)
	swipe:Destroy()
	local zoom = section:AddSemanticZoom({})
	objects.SemanticZoom.TouchPinch.fire({}, 0.5)
	assert(zoom:IsZoomedOut() and zoom.Overview.Visible)
	objects.ZoomToggle.Activated.fire()
	assert(zoom.Detail.Visible)
	zoom:Destroy()
	local done
	local viewer = section:AddScrollViewer({
		Annotations = { { Label = "A", Offset = 50 } },
		RefreshRequested = function(finish)
			hits += 1
			done = finish
		end,
	})
	objects.ScrollMark.Activated.fire()
	assert(viewer.View.CanvasPosition.Y == 50)
	viewer:ScrollTo(rb.Vector2.zero)
	viewer.View.InputBegan.fire(pointer(kinds.MouseButton1, 0, 0))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 0, 90))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 0, 90))
	assert(viewer:IsRefreshing() and hits == 2)
	viewer:Refresh()
	assert(hits == 2)
	done()
	assert(not viewer:IsRefreshing())
	viewer:Destroy()
	local repeatBtn = section:AddRepeatButton({
		Title = "Repeat",
		Delay = 0.51,
		Callback = function()
			hits += 1
		end,
	})
	objects.Repeat.InputBegan.fire(pointer(kinds.MouseButton1, 0, 0))
	assert(hits == 3)
	for token in timers do
		if token.seconds == 0.51 then
			timers[token] = nil
			token.run()
			break
		end
	end
	assert(hits == 4)
	input.InputEnded.fire(pointer(kinds.MouseButton1, 0, 0))
	repeatBtn:Destroy()
	assert(liveObjects == base and liveConnections == links)
end
do
	local measured = section:AddItemsRepeater({
		Height = 100,
		Gap = 4,
		Items = { 20, 50, 80, 110 },
		MeasureItem = function(v)
			return v
		end,
		ItemBuilder = function()
			return nil
		end,
	})
	assert(objects.Viewport.CanvasSize.Y.Offset == 276)
	measured:SetItems({ 90, 30 })
	assert(objects.Viewport.CanvasSize.Y.Offset == 128)
	measured:Destroy()
end
do
	-- A log keeps its place, its filters and its layout without rebuilding a row per message.
	local base, links = liveObjects, liveConnections
	local copied: { any }, cleared = {}, 0
	local log = section:AddLogView({
		Height = 108,
		EmptyText = "Nothing yet",
		Copy = function(entries)
			copied = entries
		end,
		Cleared = function()
			cleared += 1
		end,
	})
	local view = objects.Viewport
	assert(objects.LogEmpty.Visible and objects.LogEmpty.Text == "Nothing yet")
	assert(not objects.LogCopy.Interactable and not objects.LogClear.Interactable)
	view.AbsoluteSize, view.AbsoluteCanvasSize = rb.Vector2.new(400, 100), rb.Vector2.new(400, 100)
	local entries = {
		{ Level = "Info", Text = "Ready", Time = "0.1s" },
		{ Level = "Error", Text = "Two\nlines", Time = "0.4s", Count = 3 },
	}
	log:SetItems(entries)
	assert(not objects.LogEmpty.Visible and view.CanvasSize.Y.Offset == 28 + 42, "Lines follow their text")
	assert(objects.LogText.Text == "Two\nlines" and objects.LogNote.Text == "×3  0.4s")
	local palette = core.Theme[w:GetTheme()]
	assert(objects.Line.BackgroundTransparency == 0 and objects.Line.BackgroundColor3 == palette.StatusErrorFill)
	assert(objects.LogCopy.Interactable and objects.LogClear.Interactable)
	-- Counts cover every message. The narrow bar drops the names.
	local function part(parent, name)
		for _, object in registry do
			if object.Parent == parent and object.Name == name and not object.disposed then
				return object
			end
		end
		error(name)
	end
	local function count(name)
		return part(objects[name], "Label").Text
	end
	assert(count("ShowErrors") == "Errors 1" and count("ShowMessages") == "Messages 1")
	objects.LogCommands.AbsoluteSize = rb.Vector2.new(200, 36)
	objects.LogCommands.Changed.fire()
	assert(count("ShowErrors") == "1")
	-- Hidden levels leave the list and the copy, but not the counts.
	objects.ShowMessages.Activated.fire()
	assert(not log:IsLevelShown("Info") and #log:GetShown() == 1 and count("ShowMessages") == "1")
	objects.LogCopy.Activated.fire()
	assert(#copied == 1 and copied[1].Text == "Two\nlines")
	log:SetLevelShown("Error", false)
	assert(objects.LogEmpty.Visible and objects.LogEmpty.Text == "Every message is hidden")
	assert(not objects.LogCopy.Interactable and objects.LogClear.Interactable)
	log:SetLevelShown("Error", true)
	log:SetLevelShown("Info", true)
	-- The view follows new messages until it is scrolled up.
	-- With the pointer over it, so a scroll does not fade the bar in.
	view.MouseEnter.fire()
	local function fill(count: number)
		local list = {}
		for i = 1, count do
			list[i] = { Level = "Info", Text = `Line {i}` }
		end
		log:SetItems(list)
		view.AbsoluteCanvasSize = rb.Vector2.new(400, view.CanvasSize.Y.Offset)
		view.Changed.fire()
	end
	fill(50)
	assert(view.CanvasPosition.Y == 50 * 28 - 100 and not objects["Go to newest"].Visible)
	view.CanvasPosition = rb.Vector2.new(0, 300)
	view.Changed.fire()
	assert(objects["Go to newest"].Visible)
	fill(60)
	assert(view.CanvasPosition.Y == 300, "New messages moved the reader")
	objects["Go to newest"].Activated.fire()
	assert(view.CanvasPosition.Y == 60 * 28 - 100 and not objects["Go to newest"].Visible)
	-- Pausing holds the list. Clearing still empties it.
	objects.LogPause.Activated.fire()
	assert(log:IsPaused() and part(objects.LogPause, "CheckedPlate").Visible)
	fill(5)
	assert(#log:GetShown() == 60)
	objects.LogPause.Activated.fire()
	assert(not log:IsPaused() and #log:GetShown() == 5)
	log:SetPaused(true)
	fill(6)
	objects.LogClear.Activated.fire()
	assert(cleared == 1 and #log:GetShown() == 0 and objects.LogEmpty.Text == "Nothing yet")
	log:SetPaused(false)
	assert(#log:GetShown() == 0, "Clearing kept messages from the pause")
	assert(not pcall(log.SetLevelShown, log, "Fatal", true))
	log:Destroy()
	log:SetItems(entries)
	log:SetPaused(true)
	assert(liveObjects == base and liveConnections == links)
end
do
	local base, links = liveObjects, liveConnections
	local entries = { { name = "one", kind = "a" }, { name = "two", kind = "b" }, { name = "three", kind = "a" } }
	local grid = section:AddDataGrid({
		Items = entries,
		FrozenColumns = 1,
		GroupBy = function(item)
			return item.kind
		end,
		Columns = {
			{ Id = "kind", Header = "Kind", Width = 70 },
			{
				Id = "name",
				Header = "Name",
				Width = "auto",
				CommitEdit = function(row, value)
					row.name = value
				end,
			},
		},
	})
	assert(grid:GetRow(1).Group == "a" and grid:GetRow(3).name == "three")
	assert(not grid:BeginEdit(1, "name") and grid:BeginEdit(2, "name"))
	objects.CellEditor.Text = "edited"
	objects.CellEditor.FocusLost.fire(true)
	assert(entries[1].name == "edited")
	objects.Viewport.CanvasPosition = rb.Vector2.new(42, 0)
	objects.Viewport.Changed.fire()
	assert(objects.Frozen.Position.X.Offset == 42)
	objects.Headers.AbsoluteSize = rb.Vector2.new(80, 32)
	objects.Headers.Changed.fire()
	assert(objects.Frozen.Position.X.Offset == 0)
	services.GuiService.SelectedObject = objects.Viewport
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Left }, false)
	assert(grid:GetRow(1).Expanded == false)
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Right }, false)
	assert(grid:GetRow(1).Expanded == true)
	grid:SetGroupExpanded("a", false)
	assert(grid:GetRow(3).name == "two")
	grid:Destroy()
	assert(liveObjects == base and liveConnections == links)
	local activated = 0
	w:MenuFlyout({
		Items = {
			{
				Title = "OptionsSub",
				Items = {
					{
						Title = "TestShortcut",
						Accelerator = "Ctrl+K",
						Callback = function()
							activated += 1
						end,
					},
				},
			},
		},
	})
	objects.OptionsSub.Activated.fire()
	heldKeys[rb.Enum.KeyCode.LeftControl] = true
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.K, UserInputType = kinds.Keyboard }, false)
	heldKeys[rb.Enum.KeyCode.LeftControl] = nil
	assert(activated == 1 and objects.Flyout.disposed)
	local tip = w:TeachingTip({ Title = "Help", Content = "Test", Anchor = objects.Last, Placement = "TopRight" })
	assert(objects.TeachingTipTail.Visible)
	tip:Destroy()
end
do
	local before, connections = liveObjects, liveConnections
	local reads, n = 0, 100000
	local cols = { { Id = "x", Header = "X", MinWidth = 65 } }
	local registered = {}
	local config = {
		Register = function(_, id, handle)
			registered[id] = handle
		end,
		Unregister = function(_, id)
			registered[id] = nil
		end,
	}
	local grid = section:AddDataGrid({
		Config = config,
		Id = "picks",
		Height = 232,
		Columns = cols,
		SelectionMode = "Extended",
		DataSource = {
			Count = function()
				return n
			end,
			Get = function(_, i)
				reads += 1
				return { x = i }
			end,
		},
	})
	assert(reads == 10 and objects.DataGrid.Size.Y.Offset == 232)
	local size, links = liveObjects, liveConnections
	for i = 1, 100000, 997 do
		grid:ScrollIntoView(i)
	end
	assert(liveObjects == size and liveConnections == links and reads < 1100)
	local savedTheme = w:GetTheme()
	for _, name in { "Aquatic", "Desert", "Dusk", "Night sky" } do
		w:SetTheme(name)
		grid:ScrollIntoView(1)
		grid:ScrollIntoView(n)
		local found = false
		for _, obj in registry do
			if obj.Name == "x" and not obj.disposed and obj.Text == tostring(n) then
				assert(obj.TextColor3 == core.Theme.Palettes[name].TextPrimary)
				found = true
			end
		end
		assert(found and liveObjects == size and liveConnections == links)
	end
	w:SetTheme(savedTheme)
	grid:SetColumnWidth("x", 12)
	assert(grid:GetColumnWidth("x") == 65)
	-- The last column has no line at rest.
	assert(objects.Edge.BackgroundTransparency == 1)
	objects.Resize_x.MouseEnter.fire()
	assert(objects.Edge.BackgroundTransparency == 0)
	objects.Resize_x.MouseMoved.fire(20, 10)
	assert(objects.ResizeHint and not objects.ResizeHint.disposed)
	objects.Resize_x.MouseLeave.fire()
	assert(objects.ResizeHint.disposed and objects.Edge.BackgroundTransparency == 1)
	objects.Resize_x.InputBegan.fire(pointer(kinds.MouseButton1, 20, 10))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 54, 10))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 54, 10))
	assert(grid:GetColumnWidth("x") == 99)
	registered.picks:SetValue({ 2, 3 })
	assert(registered.picks:GetValue()[1] == 2)
	services.GuiService.SelectedObject = objects.Viewport
	local function key(k)
		input.InputBegan.fire({ KeyCode = k }, false)
	end
	local K = rb.Enum.KeyCode
	heldKeys[K.LeftShift] = true
	key(K.Down)
	heldKeys[K.LeftShift] = nil
	assert(#grid:GetSelected() == 2 and grid:GetSelected()[2] == 4)
	heldKeys[K.LeftControl] = true
	key(K.A)
	heldKeys[K.LeftControl] = nil
	assert(#grid:GetSelected() == n)
	key(K.End)
	assert(grid:GetSelected()[1] == n)
	key(K.Home)
	key(K.PageDown)
	assert(grid:GetSelected()[1] == 6)
	services.GuiService.SelectedObject = nil
	local prior = reads
	n += 1
	grid:Refresh()
	assert(reads == prior)
	grid:SetLoading(true)
	assert(objects.Loading.Visible)
	grid:SetLoading(false)
	n = 1
	grid:Refresh()
	assert(#grid:GetSelected() == 0)
	grid:Destroy()
	assert(registered.picks == nil)
	assert(liveObjects == before and liveConnections == connections)
	local cycle = {}
	local g = section:AddDataGrid({
		Columns = cols,
		Items = { { x = 2 }, { x = 1 } },
		ClientSort = true,
		SortChanged = function(_, d)
			table.insert(cycle, d)
		end,
	})
	g:SetSelected({ 1, 2 })
	assert(#g:GetSelected() == 1)
	g:Sort("x")
	assert(g:GetRow(1).x == 1)
	g:Sort("x")
	assert(g:GetRow(1).x == 2)
	g:Sort("x")
	assert(table.concat(cycle, ",") == "Ascending,Descending,None")
	g:Destroy()
	local big = table.create(100000, { Title = "Test" })
	local list = section:AddListView({ Items = big, Height = 160 })
	assert(liveObjects - before < 500)
	list:Destroy()
	local builds = 0
	local rep = section:AddItemsRepeater({
		Items = big,
		Height = 160,
		ItemBuilder = function()
			builds += 1
			return nil
		end,
	})
	assert(builds < 12)
	rep:Destroy()
	assert(before == liveObjects)
	local calls = 0
	local tree = section:AddTreeView({
		Multi = true,
		Nodes = { { Title = "lazy", HasChildren = true } },
		LoadChildren = function()
			calls += 1
			return { { Title = "leaf" } }
		end,
	})
	assert(calls == 0)
	tree:SetExpanded("lazy", true)
	tree:SetExpanded("lazy", false)
	tree:SetExpanded("lazy", true)
	objects.Tree_lazy.Activated.fire()
	objects.Tree_leaf.Activated.fire()
	objects.Tree_leaf.MouseEnter.fire()
	objects.Tree_leaf.MouseButton1Down.fire()
	assert(objects.Indicator.Size.Y.Offset == 10)
	objects.Tree_leaf.MouseLeave.fire()
	assert(objects.Indicator.Size.Y.Offset == 16)
	assert(objects.Tree_leaf.BackgroundTransparency < 1)
	assert(calls == 1 and #tree:GetSelectedIds() == 2)
	tree:Destroy()
	local split = section:AddSplitter({ Min = 90, Max = 300, Size = 160 })
	assert(objects.Split.Size.Y.Offset == 300)
	assert(objects.Grip.Size.X.Offset == 1)
	objects.Splitter.MouseEnter.fire()
	assert(objects.Grip.Size.X.Offset == 2)
	objects.Splitter.MouseLeave.fire()
	split:SetSize(-1)
	assert(split:GetSize() == 90)
	split:SetSize(999)
	assert(split:GetSize() == 300)
	split:Reset()
	assert(split:GetSize() == 160)
	local copied = ""
	local inspector = split:AddPropertyGrid(split.Second, {
		Properties = { { Name = "Size", Value = 123, Category = "Layout" } },
		Copy = function(v)
			copied = v
		end,
	})
	-- A narrow inspector scrolls instead of squeezing its labels away.
	objects.Headers.AbsoluteSize = rb.Vector2.new(145, 32)
	objects.Headers.Changed.fire()
	assert(objects.Header_Name.Size.X.Offset == 128)
	assert(objects.Header_Value.Size.X.Offset == 100)
	assert(objects.Viewport.CanvasSize.X.Offset == 228)
	objects.Headers.AbsoluteSize = rb.Vector2.new(240, 32)
	objects.Headers.Changed.fire()
	assert(objects.Header_Name.Size.X.Offset == 134 and objects.Header_Value.Size.X.Offset == 106)
	local chevron
	for _, obj in registry do
		if obj.Name == "CategoryChevron" and obj.Visible and not obj.disposed then
			chevron = obj
		end
	end
	assert(chevron and chevron.Rotation == 180)
	inspector:SetExpanded("Layout", false)
	assert(chevron.Rotation == 0)
	inspector:SetExpanded("Layout", true)
	assert(chevron.Rotation == 180)
	inspector:CopyValue(1)
	assert(copied == "123")
	local paneGrid = split:AddDataGrid(
		split.First,
		{ Height = 100, Columns = { { Id = "name", Header = "Name" } }, Items = { { name = "A" } } }
	)
	for i = 1, 100 do
		inspector:SetProperties({ { Name = "Next", Value = i } })
		paneGrid:Refresh()
	end
	split:Destroy()
	assert(liveObjects == before and liveConnections == connections)
	local footer = w:AddStatusBar({ Segments = { { Text = "Ready" }, { Separator = true }, { Progress = 0.6 } } })
	footer:SetSegments({ { Text = "OK" } })
	footer:Destroy()
	local block = section:AddSelectableTextBlock({
		Text = "value",
		Copy = function(v)
			copied = v
		end,
		Tooltip = "Full value",
		TooltipPlacement = "Right",
	})
	block:SetText("changed")
	block:Copy()
	assert(copied == "changed" and not objects.SelectableTextBlock.TextEditable)
	objects.TextBlock.MouseEnter.fire()
	for token in timers do
		if token.seconds == 0.4 then
			timers[token] = nil
			token.run()
		end
	end
	assert(objects.HoverTooltip.Visible and objects.HoverTooltip.Text == "Full value")
	objects.TextBlock.MouseLeave.fire()
	assert(not objects.HoverTooltip.Visible)
	block:Destroy()
	local item = { Title = "NestedToggle", Toggle = true }
	local ctrl = section:AddParagraph({
		Title = "ContextTarget",
		ContextFlyout = { { Title = "MoreActions", Items = {
			item,
		} } },
	})
	objects.ContextTarget.InputBegan.fire({
		UserInputType = rb.Enum.UserInputType.MouseButton2,
		Position = rb.Vector2.new(100, 100),
	})
	objects.MoreActions.Activated.fire()
	objects.NestedToggle.Activated.fire()
	assert(item.Checked)
	ctrl:Destroy()
	local viewer = section:AddScrollViewer({ CanvasSize = rb.UDim2.fromOffset(600, 600) })
	viewer:ScrollTo(rb.Vector2.new(0, 100))
	assert(viewer.View.CanvasPosition.Y == 100)
	viewer:Destroy()
	local progress = section:AddProgressBar({ Title = "Work", State = "Paused" })
	progress:SetState("Error")
	assert(
		objects.ProgressFill.BackgroundColor3 == core.Theme.Dark.StatusError
			or objects.ProgressFill.BackgroundColor3 == core.Theme.Light.StatusError
	)
	progress:Destroy()
	print("100k data controls and teardown passed")
end
do
	-- Inspector pages: toolbar, stateful commands, keyed rows, columns, tree properties and Fill sizing.
	-- Hold the clock still so the 3 ms bind budget cannot split a refresh on a busy machine.
	simulatedTime = 0
	local before, connections = liveObjects, liveConnections
	local log = {}
	local function note(...)
		table.insert(log, table.concat({ ... }, ":"))
	end
	local function live(name, count)
		local found = {}
		for _, obj in registry do
			if obj.Name == name and not obj.disposed then
				table.insert(found, obj)
			end
		end
		assert(count == nil or #found == count, `{name}: expected {count}, found {#found}`)
		return found
	end
	local toolbar = section:AddToolbar({
		Items = {
			{
				Kind = "Search",
				Id = "query",
				Placeholder = "Find",
				Changed = function(v)
					note("changed", v)
				end,
				Submitted = function(v)
					note("submit", v)
				end,
			},
			{ Kind = "Dropdown", Id = "mode", Title = "Mode", Values = { "Contains", "Exact" } },
			{
				Kind = "Toggle",
				Id = "case",
				Title = "ToolCase",
				Toggled = function(on)
					note("case", tostring(on))
				end,
			},
			{ Kind = "Separator" },
			{
				Kind = "Button",
				Id = "go",
				Title = "ToolGo",
				Style = "Accent",
				Callback = function()
					note("go")
				end,
			},
		},
	})
	toolbar:SetText("query", "part")
	live("ToolbarText", 1)[1].Changed.fire()
	live("ToolbarText", 1)[1].FocusLost.fire(false)
	live("ToolbarText", 1)[1].FocusLost.fire(true)
	assert(table.concat(log, ",") == "changed:part,submit:part" and toolbar:GetText("query") == "part")
	assert(toolbar:GetText("mode") == "Contains")
	toolbar:SetText("mode", "Exact")
	assert(toolbar:GetText("mode") == "Exact")
	table.clear(log)
	live("ToolCase", 1)[1].Activated.fire()
	toolbar:SetChecked("case", true)
	assert(toolbar:IsChecked("case") and table.concat(log, ",") == "case:true")
	toolbar:SetEnabled("go", false)
	assert(not toolbar:IsEnabled("go") and not live("ToolGo", 1)[1].Interactable)
	toolbar:SetEnabled("go", true)
	live("ToolGo", 1)[1].Activated.fire()
	assert(log[2] == "go")
	-- One line when it fits, more lines when it does not, without passing either edge.
	local host = objects.Toolbar
	local wide = host.Size.Y.Offset
	host.AbsoluteSize = rb.Vector2.new(320, 54)
	host.Changed.fire()
	assert(host.Size.Y.Offset > wide)
	for _, item in live("ToolbarItem", 5) do
		assert(not item.Visible or item.Position.X.Offset + item.Size.X.Offset <= 320 - 12)
	end
	toolbar:SetItemVisible("mode", false)
	assert(not live("ToolbarItem")[2].Visible)
	assert(not pcall(toolbar.SetText, toolbar, "missing", ""))
	toolbar:Destroy()
	assert(liveObjects == before and liveConnections == connections)

	local hits = 0
	local bar = section:AddCommandBar({
		Primary = {
			{
				Id = "back",
				Title = "CmdBack",
				Disabled = true,
				Callback = function()
					hits += 1
				end,
			},
			{
				Id = "pin",
				Title = "CmdPin",
				Toggle = true,
				Callback = function()
					hits += 10
				end,
			},
		},
	})
	assert(not bar:IsEnabled("back") and not bar:IsChecked("pin"))
	bar:SetEnabled("back", true)
	bar:SetChecked("pin", true)
	assert(bar:IsEnabled("back") and bar:IsChecked("pin") and hits == 0)
	bar:Destroy()

	-- A footer that reports progress every frame must not rebuild its cells.
	local footer = w:AddStatusBar({ Segments = { { Text = "0" }, { Separator = true }, { Progress = 0 } } })
	local size, links = liveObjects, liveConnections
	for i = 1, 50 do
		footer:SetSegments({ { Text = tostring(i) }, { Separator = true }, { Progress = i / 50 } })
	end
	assert(liveObjects == size and liveConnections == links and live("Segment", 3)[1])
	footer:SetSegments({ { Text = "Done", Kind = "Success" } })
	live("Segment", 1)
	footer:Destroy()

	-- Keyed selection follows its row. Unkeyed selection keeps its display position.
	local order = { "a", "b", "c", "d" }
	local changes, clipboard = 0, ""
	local source = {
		Count = function()
			return #order
		end,
		Get = function(_, i)
			return { id = order[i], kind = "k" }
		end,
		IndexOf = function(_, key)
			return table.find(order, key)
		end,
	}
	local grid = section:AddDataGrid({
		Height = 200,
		SelectionMode = "Extended",
		Columns = {
			{ Id = "id", Header = "ID", Width = 100 },
			{
				Id = "kind",
				Header = "Kind",
				Width = 100,
				Tone = function()
					return "Secondary"
				end,
			},
			{ Id = "path", Header = "Path", Width = 80, Hidden = true },
		},
		Key = function(row)
			return row.id
		end,
		DataSource = source,
		SelectionChanged = function()
			changes += 1
		end,
		Copy = function(text)
			clipboard = text
		end,
	})
	grid:SetSelected({ 1 })
	local base = changes
	order = { "d", "c", "b", "a" }
	grid:Refresh()
	assert(grid:GetSelected()[1] == 4 and changes == base)
	grid:CopySelection()
	assert(clipboard == "a\tk")
	order = { "d", "c" }
	grid:Refresh()
	assert(#grid:GetSelected() == 0)
	assert(not grid:IsColumnVisible("path") and not objects.Header_path.Visible)
	grid:SetColumnVisible("path", true)
	assert(grid:IsColumnVisible("path") and objects.Header_path.Size.X.Offset == 80)
	grid:SetColumnVisible("kind", false)
	assert(objects.Header_path.Position.X.Offset == 100)
	grid:SetColumnVisible("kind", true)
	grid:FitColumn("id")
	assert(grid:GetColumnWidth("id") ~= 100)
	grid:SetSort("id", "Descending")
	local sorted, direction = grid:GetSort()
	assert(sorted == "id" and direction == "Descending")
	-- Columns that fit never leave a horizontal scroll bar behind.
	objects.Headers.AbsoluteSize = rb.Vector2.new(600, 32)
	objects.Headers.Changed.fire()
	assert(objects.Viewport.CanvasSize.X.Offset == 0)
	objects.Headers.AbsoluteSize = rb.Vector2.new(120, 32)
	objects.Headers.Changed.fire()
	assert(objects.Viewport.CanvasSize.X.Offset > 120)
	-- Effects have no fixed order, so a toned cell has to survive every theme change.
	local theme = w:GetTheme()
	for _ = 1, 6 do
		w:SetTheme(if w:GetTheme() == "Dark" then "Light" else "Dark")
		local palette = core.Theme[w:GetTheme()]
		for _, cell in live("kind") do
			assert(cell.TextColor3 == palette.TextSecondary)
		end
		for _, cell in live("id") do
			assert(cell.TextColor3 == palette.TextPrimary)
		end
	end
	w:SetTheme(theme)
	grid:Destroy()

	-- The second pane keeps its size as the splitter grows, and any control can go in a pane.
	local resized = {}
	local split = section:AddSplitter({
		SecondSize = 260,
		Min = 200,
		SecondMin = 120,
		Resized = function(n)
			table.insert(resized, n)
		end,
	})
	local frame = objects.Split
	for _, width in { 900, 1400 } do
		frame.AbsoluteSize = rb.Vector2.new(width, 300)
		frame.Changed.fire()
		assert(split:GetSize() == 260 and objects.First.Size.X.Offset == width - 260 - 5)
	end
	assert(#resized == 0)
	split:SetSize(300)
	assert(split:GetSize() == 300 and resized[1] == 300)
	split:SetSize(5)
	assert(split:GetSize() == 120)
	split:Reset()
	assert(split:GetSize() == 260)
	frame.AbsoluteSize = rb.Vector2.new(400, 300)
	frame.Changed.fire()
	assert(split:GetSize() == 200)
	assert(not pcall(split.Controls, split, frame))

	local pane = split:Controls(split.Second)
	pane:AddToolbar({ Items = { { Kind = "Input", Id = "filter" } } })
	local toggled, opened, properties = "", 0, {}
	local inspector = pane:AddPropertyGrid({
		Height = "Fill",
		Properties = {},
		Toggled = function(p, open)
			toggled = p.Name .. tostring(open)
		end,
	})
	properties = {
		{ Id = "config", Name = "config", Value = "{ 1 }", Type = "table", Category = "Nested", Expanded = false },
		{
			Id = "script",
			Name = "script",
			Value = "Main",
			Category = "Links",
			Invoked = function()
				opened += 1
			end,
		},
	}
	inspector:SetProperties(properties)
	local branch
	for _, obj in live("ExpandProperty") do
		if obj.Visible then
			assert(not branch)
			branch = obj
		end
	end
	branch.Activated.fire()
	assert(toggled == "configtrue")
	local function shown()
		local names = {}
		for _, slot in live("Name") do
			if slot.Text ~= "" and slot.Parent then
				names[slot.Text] = true
			end
		end
		return names
	end
	assert(shown().config and shown().script)
	inspector:SetFilter("MAIN")
	assert(shown().script and not shown().config)
	inspector:SetFilter("")
	assert(shown().config)

	-- Fill waits for the layout pass, then settles once.
	local deferred = {}
	local defer = env.task.defer
	env.task.defer = function(fn)
		table.insert(deferred, fn)
	end
	split.Second.AbsoluteSize = rb.Vector2.new(260, 700)
	split.Second.Changed.fire()
	split.Second.Changed.fire()
	assert(#deferred == 1)
	deferred[1]()
	-- Rounding can report one pixel more after every resize. Following it would never settle.
	local filled = objects.DataGrid
	local settled = filled.Size.Y.Offset
	local function paneHeight(height)
		table.clear(deferred)
		split.Second.AbsoluteSize = rb.Vector2.new(260, height)
		split.Second.Changed.fire()
		deferred[1]()
		return filled.Size.Y.Offset
	end
	assert(settled > 0 and paneHeight(701) == settled)
	assert(paneHeight(710) == settled + 10)
	assert(paneHeight(709) == settled + 9)
	env.task.defer = defer
	split:Destroy()
	assert(liveObjects == before and liveConnections == connections)
	simulatedTime = nil
	print("Inspector controls and teardown passed")
end
do
	-- Simulate an expensive renderer without relying on wall-clock timing.
	local binds = 0
	simulatedTime = 0
	local g = section:AddDataGrid({
		Height = 232,
		Items = table.create(100, { id = 1 }),
		Columns = {
			{
				Id = "id",
				Header = "ID",
				Render = function()
					binds += 1
					simulatedTime = (simulatedTime or 0) + 0.004
				end,
			},
		},
	})
	assert(binds == 10)
	assert(not objects.EmptyTitle.Visible and objects.EmptyText.Text == "No items")
	g:SetEmpty("Nothing found", "Try another search")
	assert(objects.EmptyTitle.Visible and objects.EmptyTitle.Text == "Nothing found")
	assert(objects.EmptyText.Text == "Try another search")
	g:SetEmpty("Nothing found")
	assert(objects.EmptyTitle.Visible and not objects.EmptyText.Visible)
	g:SetEmpty()
	assert(not objects.EmptyTitle.Visible and objects.EmptyText.Visible and objects.EmptyText.Text == "No items")
	g:Refresh()
	assert(binds == 11)
	local pending
	for token in timers do
		if token.seconds == 0 then
			pending = token
		end
	end
	assert(pending)
	timers[pending] = nil
	pending.run()
	assert(binds == 12)
	g:Destroy()
	for token in timers do
		assert(token.seconds ~= 0)
	end
	simulatedTime = nil
end
do
	local changes, commands = 0, 0
	local items = { {
		Title = "Preset",
		Callback = function()
			commands += 1
		end,
	} }
	local split = section:AddToggleSplitButton({
		Label = "Accent",
		Title = "Use color",
		Items = items,
		Callback = function()
			changes += 1
		end,
	})
	objects["Use color"].Activated.fire()
	assert(split:GetValue() and changes == 1)
	objects.ToggleSplitMenu.Activated.fire()
	objects.Preset.Activated.fire()
	assert(commands == 1 and changes == 1 and split:GetValue() and objects.Flyout.disposed)
	split:SetValue(true)
	split:SetValue(false)
	assert(changes == 2)
	split:Destroy()
	local bar = section:AddMenuBar({ Menus = { { Title = "Edit", Items = items }, { Title = "View", Items = items } } })
	objects.Menu_Edit.Activated.fire()
	local old = objects.Flyout
	objects.MenuHit_View.MouseEnter.fire()
	assert(old.disposed and not objects.Flyout.disposed)
	objects.Preset.Activated.fire()
	assert(commands == 2 and objects.Flyout.disposed)
	objects.Menu_Edit.Activated.fire()
	bar:Destroy()
	assert(objects.Menu_Edit.disposed and objects.Flyout.disposed)
end
do
	local person = section:AddPersonPicture({ Title = "Ada Byron Lovelace", Badge = "dot", BadgeKind = "Success" })
	assert(objects.Initials.Text == "AL" and objects.Initials.Visible)
	person:SetTitle("李 明")
	assert(objects.Initials.Text == "李明")
	person:SetImage("rbxassetid://123")
	assert(objects.Initials.Visible)
	objects.ProfilePhoto.IsLoaded = true
	local retry = assert(next(timers))
	timers[retry] = nil
	retry.run()
	assert(not objects.Initials.Visible and objects.ProfilePhoto.ImageTransparency == 0)
	person:SetImage(nil)
	assert(objects.Initials.Visible)
	person:SetBadge(101, "Warning")
	assert(objects.BadgeText.Text == "99+")
	person:SetDesc("Ready")
	assert(objects.PersonDetail.Visible and objects.PersonDetail.Text == "Ready")
	person:Destroy()
	assert(objects.ProfilePhoto.disposed)
	local count = section:AddInfoBadge({ Title = "Unread", Value = 0 })
	assert(objects.BadgeText.Text == "0")
	count:SetValue("dot", "Error")
	assert(objects.InfoBadge.Visible and not objects.BadgeText.Visible)
	count:SetValue(nil)
	assert(not objects.InfoBadge.Visible)
	count:Destroy()
end
do
	local changes = 0
	local check = section:AddCheckBox({
		Title = "Notices",
		Callback = function()
			changes += 1
		end,
	})
	objects.Check_Notices.Activated.fire()
	check:SetValue(true)
	assert(check:GetValue() and changes == 1)
	local radios = section:AddRadioButtons({ Title = "Mode", Values = { "One", "Two" } })
	assert(radios:GetValue() == "One" and not objects.RadioDot.Visible)
	-- Holding an empty button shows a small dot, and leaving takes it back.
	objects.Radio_Two.MouseEnter.fire()
	objects.Radio_Two.MouseButton1Down.fire()
	assert(objects.RadioDot.Visible and objects.RadioDot.Size.X.Offset == 10)
	objects.Radio_Two.MouseLeave.fire()
	assert(not objects.RadioDot.Visible and radios:GetValue() == "One")
	objects.Radio_Two.Activated.fire()
	radios:SetValue("Unknown")
	assert(radios:GetValue() == "Two" and objects.RadioDot.Visible)
	assert(not pcall(function()
		section:AddRadioButtons({ Title = "Invalid", Values = { "X", "X" } })
	end))
	local amount = section:AddNumberBox({ Title = "Count", Min = 1, Max = 3, Integer = true })
	local field = objects.Input
	assert(not objects.Decrement.Interactable)
	objects.Increment.Activated.fire()
	assert(amount:GetValue() == 2)
	field.IsFocused = function()
		return true
	end
	field.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Up })
	assert(amount:GetValue() == 3 and not objects.Increment.Interactable)
	field.Text = "invalid"
	field.FocusLost.fire()
	assert(field.Text == "3")
	amount:SetValue(1.4)
	assert(amount:GetValue() == 1)
	local decimal = section:AddNumberBox({ Title = "Decimal", Min = 0, Max = 1, Step = 0.1, Default = 0.2 })
	objects.Increment.Activated.fire()
	assert(decimal:GetValue() == 0.3)
	local progress = section:AddProgressBar({ Title = "Loading" })
	progress:SetValue(72)
	assert(objects.Percent.Text == "72%" and math.abs(objects.ProgressFill.Size.X.Scale - 0.72) < 1e-5)
	progress:SetValue(200)
	assert(progress:GetValue() == 100)
	progress:SetValue(-1)
	assert(not objects.ProgressFill.Visible)
	local rating = section:AddRatingControl({ Title = "Stars" })
	objects.Star5.MouseEnter.fire()
	assert(objects.Glyph.Visible and rating:GetValue() == 0)
	-- The star under the pointer is the largest, and all of them rest at 16px.
	local star = objects.Star5
	star.AbsoluteSize = rb.Vector2.new(24, 32)
	star.MouseMoved.fire(12, 0)
	assert(objects.Glyph.Size.X.Offset == 26, objects.Glyph.Size.X.Offset)
	-- Crossing to another star does not fall back to the rest state in between.
	star.MouseLeave.fire()
	objects.Star4.MouseEnter.fire()
	local function resets(): number
		local count = 0
		for token in table.clone(timers) do
			if token.seconds == 0.05 then
				timers[token] = nil
				token.run()
				count += 1
			end
		end
		return count
	end
	assert(resets() == 0 and objects.Glyph.Size.X.Offset == 26)
	objects.Star4.MouseLeave.fire()
	assert(resets() == 1)
	assert(not objects.Glyph.Visible and objects.Glyph.Size.X.Offset == 16)
	objects.Star4.Activated.fire()
	assert(rating:GetValue() == 4)
	objects.Star4.Activated.fire()
	assert(rating:GetValue() == 0)
	for _, handle in { check, radios, amount, decimal, progress, rating } do
		handle:Destroy()
	end
	assert(objects.Star4.Activated.empty() and objects.Check_Notices.disposed)
end
do
	local actions = 0
	local notice = section:AddInfoBar({
		Title = "WarningBar",
		Type = "Warning",
		Content = "Before",
		Closed = function()
			actions += 1
		end,
	})
	notice:SetContent("After")
	assert(
		objects.InfoMessage.Text == "After" and objects.WarningBar.BackgroundColor3 == core.Theme.Dark.StatusWarningFill
	)
	-- Severity changes in place, without leaving the previous badge or its theme effect behind.
	local warningBadge = objects.Status
	notice:SetTitle("Failed")
	notice:SetType("Error")
	assert(warningBadge.disposed and objects.Status ~= warningBadge and not objects.Status.disposed)
	assert(objects.WarningBar.BackgroundColor3 == core.Theme.Dark.StatusErrorFill)
	assert(objects.InfoTitle.Text == "Failed")
	local errorBadge = objects.Status
	notice:SetType("Error")
	assert(objects.Status == errorBadge)
	objects.CloseInfoBar.Activated.fire()
	notice:Close()
	assert(actions == 1 and objects.WarningBar.disposed)
	local toggle = section:AddToggleButton({
		Label = "Option",
		Title = "Pin",
		Callback = function()
			actions += 1
		end,
	})
	objects.Pin.Activated.fire()
	toggle:SetValue(true)
	assert(toggle:GetValue() and actions == 2 and objects.Pin.BackgroundColor3 == core.Theme.Dark.AccentFillDefault)
	local panel = section:AddExpander({ Title = "Details" })
	local list = objects.UIListLayout
	list.AbsoluteContentSize = rb.Vector2.new(400, 64)
	assert(not objects.ExpanderClip.Visible)
	objects.Expand_Details.Activated.fire()
	assert(panel:GetValue() and objects.ExpanderClip.Size.Y.Offset == 64)
	panel.Content:AddSplitButton({
		Label = "Test split",
		Title = "Primary",
		Callback = function()
			actions += 2
		end,
		Items = { {
			Title = "Alternate",
			Callback = function()
				actions += 4
			end,
		} },
	})
	objects.Primary.Activated.fire()
	assert(actions == 4)
	objects.SplitMenu.Activated.fire()
	objects.Alternate.Activated.fire()
	assert(actions == 8 and objects.Flyout.disposed)
	objects.SplitMenu.Activated.fire()
	panel:SetValue(false)
	assert(objects.Flyout.disposed and not objects.ExpanderClip.Visible)
	panel:Destroy()
	assert(objects.Primary.disposed and objects.SplitMenu.Activated.empty())
	local link = section:AddHyperlinkButton({
		Title = "Navigate",
		Callback = function()
			actions += 1
		end,
	})
	objects.Navigate.Activated.fire()
	assert(actions == 9)
	link:Destroy()
	toggle:Destroy()
end
do
	local selectorChanges = 0
	do
		local items = { { Id = "one", Title = "First" }, { Id = "two", Title = "Second" } }
		local calls = 0
		local grid = section:AddGridView({
			Title = "Grid",
			Items = items,
			Callback = function()
				calls += 1
			end,
		})
		local flip = section:AddFlipView({
			Title = "Preview",
			Items = items,
			Callback = function(id)
				grid:SetValue(id)
			end,
		})
		assert(not objects.FlipPrevious.Visible and objects.FlipNext.Visible)
		objects.FlipNext.Activated.fire()
		assert(grid:GetValue() == "two" and objects.Page_two.Visible and not objects.FlipNext.Visible)
		grid:SetValue("missing")
		objects.Tile_two.Activated.fire()
		assert(calls == 1)
		assert(objects.Tile_two.UIStroke.Thickness == 2 * objects.Tile_one.UIStroke.Thickness)
		objects.FlipPrevious.Activated.fire()
		assert(grid:GetValue() == "one" and not objects.Page_two.Visible and calls == 2)
		objects.GridView.AbsoluteSize = rb.Vector2.new(160, 100)
		objects.GridView.Changed.fire()
		assert(objects.Tile_two.Position.Y.Offset == 84)
		grid:Destroy()
		flip:Destroy()
		assert(objects.Tile_one.disposed and objects.FlipNext.disposed)
	end
	local selector = section:AddSelectorBar({
		Title = "ModeBar",
		Values = { "Solo", "Team", "Review" },
		Default = "Team",
		Callback = function()
			selectorChanges += 1
		end,
	})
	assert(selector:GetValue() == "Team")
	objects.Select_Review.Activated.fire()
	selector:SetValue("Review")
	selector:SetValue("Unknown")
	assert(selector:GetValue() == "Review" and selectorChanges == 1)
	assert(not pcall(function()
		section:AddSelectorBar({ Title = "Bad", Values = { "A", "A" } })
	end))
	do
		local changes = 0
		local view = section:AddCalendarView({ Title = "Month", Default = "2024-02-29" })
		local fields = section:AddDatePicker({
			Title = "Fields",
			Default = "2024-01-31",
			Callback = function(v)
				changes += 1
				view:SetValue(v)
			end,
		})
		-- The field spells the month out when it fits and never pads the day.
		local field = objects.DatePicker
		local function fieldText(size: number)
			field.Size = rb.UDim2.fromOffset(size, 34)
			field.Changed.fire()
			return `{objects.MonthField.Text} {objects.DayField.Text} {objects.YearField.Text}`
		end
		assert(fieldText(157) == "Jan 31 2024" and fieldText(220) == "January 31 2024")
		objects.DatePicker.Activated.fire()
		local inner = objects.Inner
		for _, height in { 104, 188, 222, 321 } do
			inner.AbsoluteSize = rb.Vector2.new(276, height)
			inner.Changed.fire()
			assert(objects.MonthStep1.Visible and objects["MonthStep-1"].Visible)
			assert(objects.MonthStep3.Visible == (height == 321))
			for offset = -3, 3 do
				local row = objects["MonthStep" .. offset]
				if row.Visible then
					assert(row.Position.Y.Offset >= 0 and row.Position.Y.Offset + row.Size.Y.Offset <= height - 41)
				end
			end
		end
		objects.MonthStep1.Activated.fire()
		assert(objects.DayStep0.Text == "29")
		objects.YearStep1.Activated.fire()
		assert(objects.DayStep0.Text == "28")
		objects.Dismiss.Activated.fire()
		assert(fields:GetValue() == "2024-01-31" and changes == 0)
		objects.DatePicker.Activated.fire()
		objects.MonthStep1.Activated.fire()
		objects.Accept.Activated.fire()
		assert(fields:GetValue() == "2024-02-29" and changes == 1)
		objects.NextMonth.Activated.fire()
		assert(objects.MonthTitle.Text == "March 2024" and view:GetValue() == "2024-02-29")
		objects.Cell6.Activated.fire()
		assert(view:GetValue() == "2024-03-01")
		fields:SetValue("1900-02-29")
		assert(changes == 1)
		fields:SetValue("2100-12-31")
		assert(objects.MonthTitle.Text == "December 2100" and not objects.NextMonth.Visible)
		objects.DatePicker.Activated.fire()
		assert(not objects.YearStep1.Visible)
		fields:Destroy()
		view:Destroy()
		assert(objects.CalendarView.disposed and objects.Flyout.disposed)
	end
	local dateChanges: { string } = {}
	local datePicker = section:AddCalendarDatePicker({
		Title = "Day",
		Default = "2024-02-28",
		Callback = function(v)
			table.insert(dateChanges, v)
		end,
	})
	objects.CalendarDatePicker.Activated.fire()
	assert(objects.MonthTitle.Text == "February 2024")
	local viewport = objects.CalendarViewport
	for _, height in { 80, 154, 229 } do
		viewport.AbsoluteSize = rb.Vector2.new(276, height)
		viewport.Changed.fire()
		local gridHeight = objects.CalendarGrid.Size.Y.Offset
		assert(gridHeight == math.max(144, height) and viewport.CanvasSize.Y.Offset == gridHeight)
		assert(viewport.ScrollingEnabled == (height < 144))
		assert(objects.Cell1.Size.Y.Offset <= gridHeight / 6 - 2)
	end
	-- Feb 2024 is a leap year: Feb 1 is Thursday (index 5 in 1-based Su..Sa),
	-- so Feb 29 is Cell33 (4 + 29) and Mar 1 is Cell34.
	assert(objects.Cell33.Name == "Day29" and objects.Cell33.Visible)
	assert(objects.Cell34.Name == "Adj2024-03-01" and objects.Cell34.Visible)
	assert(objects.Cell1.Name == "Adj2024-01-28" and objects.Cell1.Visible)
	-- Clicking a muted adjacent-month day commits that exact date and closes.
	objects.Cell34.Activated.fire()
	assert(datePicker:GetValue() == "2024-03-01" and objects.CalendarDatePicker.Text == "2024-03-01")
	assert(objects.Flyout.disposed and #dateChanges == 1)
	-- Invalid dates are ignored; leap-day switching works cleanly.
	datePicker:SetValue("2023-02-29")
	assert(datePicker:GetValue() == "2024-03-01")
	datePicker:SetValue("2024-02-29")
	assert(datePicker:GetValue() == "2024-02-29")
	-- Previous / next navigation clamps to 1900-01 .. 2100-12 and hides out-of-range cells.
	datePicker:SetValue("1900-01-15")
	objects.CalendarDatePicker.Activated.fire()
	assert(not objects.PreviousMonth.Visible and not objects.Cell1.Visible and objects.Cell2.Name == "Day1")
	objects.NextMonth.Activated.fire()
	assert(objects.MonthTitle.Text == "February 1900" and objects.PreviousMonth.Visible)
	-- 1900 is not a leap year: Feb 1 1900 is Thursday (lead 4), Feb 28 is Cell32, Mar 1 is Cell33.
	assert(objects.Cell32.Name == "Day28" and objects.Cell33.Name == "Adj1900-03-01")
	objects.Backdrop.Activated.fire()
	assert(objects.Flyout.disposed)
	-- Narrow phone row makes picker and number box fill available width instead of right-aligning stubs.
	local narrowNum = section:AddNumberBox({ Title = "WideNum", Min = 1, Max = 10, Integer = true })
	objects.WideNum.AbsoluteSize = rb.Vector2.new(309, 78)
	objects.WideNum.Changed.fire()
	assert(objects.Field.Size.X.Offset == 277)
	objects.WideNum.AbsoluteSize = rb.Vector2.new(600, 60)
	objects.WideNum.Changed.fire()
	assert(objects.Field.Size.X.Offset == 164)
	narrowNum:Destroy()
	objects.Day.AbsoluteSize = rb.Vector2.new(309, 78)
	objects.Day.Changed.fire()
	assert(objects.CalendarDatePicker.Size.X.Offset == 277)
	objects.Day.AbsoluteSize = rb.Vector2.new(600, 60)
	objects.Day.Changed.fire()
	assert(objects.CalendarDatePicker.Size.X.Offset == 184)
	local timeChanges = 0
	local timePicker = section:AddTimePicker({
		Title = "Start",
		Default = "09:15",
		Callback = function()
			timeChanges += 1
		end,
	})
	objects.TimePicker.Activated.fire()
	assert(objects.PickerColumnRule and objects.PickerFooterRule)
	assert(objects.HourStep0.Text == "09" and objects.MinuteStep0.Text == "15")
	objects.HourStep2.Activated.fire()
	-- Dismissing must discard staged edits.
	objects.Dismiss.Activated.fire()
	assert(objects.Flyout.disposed and timePicker:GetValue() == "09:15" and timeChanges == 0)
	objects.TimePicker.Activated.fire()
	objects.Inner.AbsoluteSize = rb.Vector2.new(234, 321)
	objects.Inner.Changed.fire()
	objects.HourStep2.Activated.fire()
	-- Dragging a column moves one value per row, and the release is not a tap.
	objects.MinuteStep0.InputBegan.fire(pointer(kinds.MouseButton1, 0, 700))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 0, 100))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 0, 100))
	objects["MinuteStep-3"].Activated.fire()
	assert(objects.HourStep0.Text == "11" and objects.MinuteStep0.Text == "30")
	assert(objects["HourStep-3"].Text == "08" and objects.HourStep3.Text == "14")
	objects.Accept.Activated.fire()
	assert(objects.Flyout.disposed and timePicker:GetValue() == "11:30" and timeChanges == 1)
	timePicker:SetValue("25:00")
	assert(timePicker:GetValue() == "11:30")
	local menuCalls = 0
	local dropButton = section:AddDropDownButton({
		Label = "Plan actions",
		Title = "Manage",
		Style = "Accent",
		Items = {
			{
				Title = "Save",
				Icon = "save",
				Callback = function()
					menuCalls += 1
				end,
			},
			{
				Title = "Clear",
				Icon = "delete",
				Callback = function()
					menuCalls += 2
				end,
			},
		},
	})
	objects.Manage.Activated.fire()
	assert(not objects.Flyout.disposed)
	objects.Clear.Activated.fire()
	assert(objects.Flyout.disposed and menuCalls == 2)
	for _, handle in { selector, datePicker, timePicker, dropButton } do
		handle:Destroy()
	end
	assert(objects.Select_Review.disposed and objects.CalendarDatePicker.disposed and objects.TimePicker.disposed)
end
do
	local ring = section:AddProgressRing({ Title = "Ring", Default = 25 })
	assert(ring:GetValue() == 25 and objects.RingPercent.Text == "25%")
	ring:SetValue(75)
	assert(ring:GetValue() == 75 and objects.RingPercent.Text == "75%")
	ring:SetIndeterminate(true)
	assert(ring:IsIndeterminate() and not objects.RingPercent.Visible)
	ring:SetValue(40)
	ring:SetIndeterminate(false)
	assert(not ring:IsIndeterminate() and objects.RingPercent.Visible and objects.RingPercent.Text == "40%")
	local secretChanges = 0
	local secret = section:AddPasswordBox({
		Title = "Pass",
		Default = "abc",
		Finished = true,
		Callback = function()
			secretChanges += 1
		end,
	})
	assert(secret:GetValue() == "abc" and not secret:IsRevealed() and objects.MaskLabel.Visible)
	assert(objects.Input.TextTransparency == 1)
	objects.RevealPassword.Activated.fire()
	assert(secret:IsRevealed() and objects.Input.TextTransparency == 0 and not objects.MaskLabel.Visible)
	objects.Input.Text = "xyz"
	objects.Input.Changed.fire()
	assert(secret:GetValue() == "abc")
	objects.Input.FocusLost.fire()
	assert(secret:GetValue() == "xyz" and secretChanges == 1)
	local suggestSubmits = 0
	local suggest = section:AddAutoSuggestBox({
		Title = "Find",
		Suggestions = { "Alpha", "Beta", "Alphabet" },
		QuerySubmitted = function()
			suggestSubmits += 1
		end,
	})
	local sbox = objects.Input
	sbox.IsFocused = function()
		return true
	end
	sbox.Focused.fire()
	assert(objects.SuggestOverlay.Visible and objects.Suggest_Alpha and objects.Suggest_Beta)
	sbox.Text = "alph"
	sbox.Changed.fire()
	assert(objects.Suggest_Alphabet and objects.Suggest_Alpha)
	objects.Suggest_Alphabet.MouseButton1Down.fire()
	objects.Suggest_Alphabet.Activated.fire()
	assert(suggest:GetValue() == "Alphabet" and suggestSubmits == 1 and not objects.SuggestOverlay.Visible)
	suggest:SetSuggestions({ "Gamma" })
	sbox.Text = "gam"
	sbox.Changed.fire()
	assert(objects.Suggest_Gamma)
	local crumbClicked = ""
	local crumbIdx = 0
	local crumbs = section:AddBreadcrumbBar({
		Title = "Path",
		Items = { "Root", "Docs", "Specs" },
		Callback = function(label, idx)
			crumbClicked = label
			crumbIdx = idx
		end,
	})
	objects.Crumb_Docs.Activated.fire()
	assert(crumbClicked == "Docs" and crumbIdx == 2)
	crumbs:SetItems({ "Home", "Settings" })
	assert(#crumbs:GetItems() == 2 and objects.Crumb_Settings and objects.Crumb_Specs.disposed)
	-- Crumbs that no longer fit move into a menu instead of scrolling away.
	crumbs:SetItems({ "Workspace", "Projects", "Vitra", "Components", "Navigation" })
	objects.BreadcrumbBar.AbsoluteSize = rb.Vector2.new(190, 40)
	objects.BreadcrumbBar.Changed.fire()
	assert(objects.CrumbOverflow and objects.Crumb_Navigation and objects.Crumb_Projects.disposed)
	objects.CrumbOverflow.Activated.fire()
	objects.Workspace.Activated.fire()
	assert(crumbClicked == "Workspace" and crumbIdx == 1)
	for _, handle in { ring, secret, suggest, crumbs } do
		handle:Destroy()
	end
	assert(objects.RingSpinner.disposed and objects.SuggestOverlay.disposed and objects.BreadcrumbBar.disposed)
end
do
	last:SetBadge(120, "Warning")
	assert(navBadge.Visible and navText.Text == "99+")
	local bv, bk = last:GetBadge()
	assert(bv == 120 and bk == "Warning")
	last:SetBadge("dot", "Success")
	assert(navBadge.Size.X.Offset == 8 and not navText.Visible)
	last:SetBadge(nil)
	assert(not navBadge.Visible)
	local cmdHits = 0
	local cmdBar = section:AddCommandBar({
		Title = "Bar",
		Primary = {
			{
				Title = "One",
				Icon = "save",
				Callback = function()
					cmdHits += 1
				end,
			},
			{
				Title = "Two",
				Icon = "refresh",
				Callback = function()
					cmdHits += 2
				end,
			},
		},
		Secondary = {
			{
				Title = "Three",
				Icon = "copy",
				Callback = function()
					cmdHits += 4
				end,
			},
		},
	})
	objects.Cmd_One.Activated.fire()
	assert(cmdHits == 1)
	objects.CommandMore.Activated.fire()
	objects.Three.Activated.fire()
	assert(cmdHits == 5 and objects.Flyout.disposed)
	local pagerChanges = 0
	local pager = section:AddPipsPager({
		Title = "Pages",
		Count = 3,
		Callback = function()
			pagerChanges += 1
		end,
	})
	assert(pager:GetValue() == 1 and not objects.PrevPage.Interactable)
	objects.NextPage.Activated.fire()
	objects.Pip_3.Activated.fire()
	assert(pager:GetValue() == 3 and pagerChanges == 2 and not objects.NextPage.Interactable)
	-- The last pip is current: larger in the same neutral ink, and it brightens on hover like the rest.
	assert(objects.Dot.Size.X.Offset == 6 and objects.Dot.BackgroundColor3 == core.Theme.Dark.StrokeStrong)
	pager:SetValue(1)
	assert(objects.Dot.Size.X.Offset == 4 and objects.Dot.BackgroundColor3 == core.Theme.Dark.StrokeStrong)
	objects.Pip_3.MouseEnter.fire()
	assert(objects.Dot.BackgroundColor3 == core.Theme.Dark.TextSecondary)
	objects.Pip_3.MouseLeave.fire()
	assert(objects.Dot.BackgroundColor3 == core.Theme.Dark.StrokeStrong)
	pager:SetValue(3)
	pager:SetCount(2)
	assert(pager:GetValue() == 2)
	local segChanges = 0
	local seg = section:AddSegmented({
		Title = "View",
		Values = { { Title = "List", Icon = "list" }, { Title = "Grid", Icon = "grid" } },
		Default = "List",
		Callback = function()
			segChanges += 1
		end,
	})
	objects.Seg_Grid.Activated.fire()
	seg:SetValue("Grid")
	seg:SetValue("Invalid")
	assert(seg:GetValue() == "Grid" and segChanges == 1)
	local tipHits = 0
	local tip = w:TeachingTip({
		Title = "Tip",
		Content = "Helpful detail",
		Icon = "lightbulb",
		Primary = {
			Title = "Got it",
			Callback = function()
				tipHits += 1
			end,
		},
		Secondary = { Title = "Later" },
	})
	assert(objects.TeachingTip and objects.Backdrop.disposed)
	objects["Got it"].Activated.fire()
	assert(tipHits == 1 and objects.TeachingTipOverlay.disposed)
	tip = w:TeachingTip({ Title = "EscTip", Content = "Close with Escape" })
	input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.Escape })
	assert(objects.TeachingTipOverlay.disposed)
	tip:Destroy()
	for _, handle in { cmdBar, pager, seg } do
		handle:Destroy()
	end
	assert(objects.CommandBar.disposed and objects.PipsPager.disposed and objects.Segmented.disposed)
end
do
	-- Dynamic accent keeps IsDark intact across Light/Dark switches and resets cleanly.
	local bright = rb.Color3.fromRGB(255, 220, 60)
	local deep = rb.Color3.fromRGB(20, 40, 120)
	local brightPal = core.Theme.withAccent(core.Theme.Dark, bright)
	local deepPal = core.Theme.withAccent(core.Theme.Light, deep)
	assert(brightPal.IsDark and brightPal.TextOnAccent == rb.Color3.new(0, 0, 0))
	assert(not deepPal.IsDark and deepPal.TextOnAccent == rb.Color3.new(1, 1, 1))
	local ramp = {
		AccentDark3 = rb.Color3.fromRGB(9, 29, 78),
		AccentDark2 = rb.Color3.fromRGB(25, 66, 118),
		AccentDark1 = rb.Color3.fromRGB(38, 98, 153),
		Accent = rb.Color3.fromRGB(49, 124, 181),
		AccentLight1 = rb.Color3.fromRGB(63, 147, 203),
		AccentLight2 = rb.Color3.fromRGB(136, 200, 224),
		AccentLight3 = rb.Color3.fromRGB(172, 231, 242),
	}
	local night = core.Theme.withAccent(core.Theme.Dark, ramp)
	local day = core.Theme.withAccent(core.Theme.Light, ramp)
	assert(night.AccentText == ramp.AccentLight3 and night.AccentFillDefault == ramp.AccentLight2)
	assert(day.AccentText == ramp.AccentDark2 and day.AccentTextHover == ramp.AccentDark3)
	w:SetAccent(ramp)
	assert(w:GetAccent() == ramp.Accent and w:GetResolvedAccent() == ramp.AccentLight2)
	ramp.AccentDark1 = bright
	w:SetTheme("Light")
	assert(w:GetResolvedAccent() == day.AccentFillDefault)
	assert(not pcall(function()
		w:SetAccent({})
	end))
	assert(w:GetAccent() == ramp.Accent)
	w:SetTheme("Dark")
	w:SetAccent(deep)
	assert(w:GetAccent() == deep and w:GetTheme() == "Dark")
	local darkFill = w:GetResolvedAccent()
	assert(darkFill == core.Theme.withAccent(core.Theme.Dark, deep).AccentFillDefault)
	w:SetTheme("Light")
	assert(w:GetTheme() == "Light" and w:GetAccent() == deep)
	assert(w:GetResolvedAccent() ~= darkFill)
	w:SetAccent(nil)
	assert(w:GetAccent() == core.Theme.Light.AccentFillDefault)
	w:SetTheme("Dark")
	assert(w:GetAccent() == core.Theme.Dark.AccentFillDefault)
	w:SetTitle("Renamed")
	assert(objects.Title.Text == "Renamed")
	local rangeHits = 0
	local range = section:AddRangeSlider({
		Title = "Bounds",
		Min = 0,
		Max = 100,
		DefaultLow = 20,
		DefaultHigh = 80,
		Callback = function()
			rangeHits += 1
		end,
	})
	-- 9px of track sits past the thumb at each end.
	objects.RangeTrack.AbsoluteSize = rb.Vector2.new(118, 4)
	objects.RangeDrag.InputBegan.fire(pointer(kinds.MouseButton1, 39, 0))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 30, 0))
	local rLo, rHi = range:GetValue()
	assert(rLo == 30 and rHi == 80 and rangeHits == 1)
	range:SetValue(90, 50)
	rLo, rHi = range:GetValue()
	assert(rLo == 90 and rHi == 90)
	local treePicked = ""
	local tree = section:AddTreeView({
		Title = "Files",
		Nodes = {
			{
				Id = "Root",
				Title = "Root",
				Expanded = false,
				Children = { { Id = "Child", Title = "Child" } },
			},
		},
		Callback = function(id)
			treePicked = id
		end,
	})
	assert(not objects.Tree_Child or not objects.Tree_Child.Visible)
	objects.Toggle_Root.Activated.fire()
	assert(objects.Tree_Child.Visible)
	objects.Tree_Child.Activated.fire()
	assert(tree:GetSelected() == "Child" and treePicked == "Child")
	local tagChanges = 0
	local tags = section:AddTagBox({
		Title = "Labels",
		Default = { "Alpha" },
		MaxTags = 2,
		Callback = function()
			tagChanges += 1
		end,
	})
	objects.Input.Text = "  Beta  "
	objects.Add.Activated.fire()
	assert(#tags:GetValue() == 2 and tagChanges == 1)
	objects.Input.Text = "Beta"
	objects.Add.Activated.fire()
	objects.Input.Text = "Gamma"
	objects.Add.Activated.fire()
	assert(#tags:GetValue() == 2 and tagChanges == 1)
	objects.Remove_Alpha.Activated.fire()
	assert(table.concat(tags:GetValue()) == "Beta" and tagChanges == 2)
	for _, handle in { range, tree, tags } do
		handle:Destroy()
	end
	assert(objects.RangeSlider.disposed and objects.TreeView.disposed and objects.TagBox.disposed)
end
do
	-- Delayed hover tooltip appears after 0.4s and clears on MouseLeave.
	objects.Close.MouseEnter.fire()
	local tipTimer: any = nil
	for tok in timers do
		if tok.seconds == 0.4 then
			tipTimer = tok
			break
		end
	end
	assert(tipTimer ~= nil)
	timers[tipTimer] = nil
	tipTimer.run()
	assert(objects.HoverTooltip.Visible and objects.HoverTooltip.Text == "Close")
	objects.Close.MouseLeave.fire()
	assert(not objects.HoverTooltip.Visible)
	local listPicked: any = nil
	local lv = section:AddListView({
		Title = "Servers",
		Items = {
			{ Id = "a", Title = "Alpha", Detail = "12 ms" },
			{ Id = "b", Title = "Beta", Detail = "40 ms" },
		},
		Default = "a",
		Callback = function(v)
			listPicked = v
		end,
	})
	assert(lv:GetSelected() == "a")
	objects.Item_b.Activated.fire()
	assert(lv:GetSelected() == "b" and listPicked == "b")
	lv:SetItems({})
	assert(lv:GetSelected() == nil)
	local multiList = section:AddListView({
		Title = "Flags",
		Multi = true,
		Items = { { Id = "x", Title = "X" }, { Id = "y", Title = "Y" } },
	})
	objects.Item_x.Activated.fire()
	objects.Item_y.Activated.fire()
	assert(table.concat(multiList:GetSelected()) == "xy")
	local notesChanged = 0
	local notes = section:AddTextArea({
		Title = "Notes",
		MaxLength = 5,
		Default = "hello world",
		Callback = function()
			notesChanged += 1
		end,
	})
	assert(notes:GetValue() == "hello" and objects.CharCount.Text == "5 / 5")
	notes:SetValue("1234567")
	assert(notes:GetValue() == "12345" and notesChanged == 1 and objects.CharCount.Text == "5 / 5")
	local tv = section:AddTabView({
		Title = "Docs",
		Tabs = {
			{ Id = "t1", Title = "One", Closable = true },
			{ Id = "t2", Title = "Two", Closable = true },
		},
		OnAdd = function(self)
			self:AddTab({ Id = "t3", Title = "Three", Closable = true }):Select()
		end,
	})
	assert(tv:GetSelected() == "t1" and objects.TabBridge.Visible)
	assert(objects.TabStrip.Size.Y.Offset == 40 and objects.NextTabPage.Position.Y.Offset == 12)
	assert(objects.TabBridge.BackgroundColor3 == objects.TabContent.BackgroundColor3)
	assert(not objects.TabIndicator and not objects.NextTabPage.Visible)
	objects.TabStrip.AbsoluteSize = rb.Vector2.new(240, 32)
	objects.TabButtons.AbsoluteSize = rb.Vector2.new(156, 32)
	objects.TabButtons.AbsoluteCanvasSize = rb.Vector2.new(400, 32)
	objects.TabButtons.Changed.fire()
	assert(objects.NextTabPage.Visible and objects.PreviousTabPage.Visible)
	objects.NextTabPage.Activated.fire()
	assert(objects.TabButtons.CanvasPosition.X == 132)
	objects.PreviousTabPage.Activated.fire()
	assert(objects.TabButtons.CanvasPosition.X == 0)
	objects.AddTabButton.Activated.fire()
	assert(tv:GetSelected() == "t3")
	objects.CloseTab_t3.Activated.fire()
	assert(tv:GetSelected() == "t2")
	local stale = tv:AddTab({ Title = "Discard", Closable = true })
	stale:Select()
	stale:Destroy()
	stale:Select()
	assert(tv:GetSelected() == "t2" and objects.Page_t2.Visible)
	local function shortcut(key, processed)
		input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = key }, processed)
	end
	local keys = rb.Enum.KeyCode
	services.GuiService.SelectedObject = objects.Tab_t2
	heldKeys[keys.LeftControl] = true
	services.GuiService.MenuIsOpen = true
	shortcut(keys.Tab, true)
	assert(tv:GetSelected() == "t2")
	services.GuiService.MenuIsOpen = false
	focusedTextBox = objects.Input
	shortcut(keys.Tab, true)
	assert(tv:GetSelected() == "t2")
	focusedTextBox = nil
	local binding = section:AddKeybind({ Title = "Capture" })
	objects.Bind.Activated.fire()
	local captured = { UserInputType = kinds.Keyboard, KeyCode = keys.Tab }
	input.InputBegan.fire(captured, true)
	assert(binding:GetValue() == keys.Tab and tv:GetSelected() == "t2")
	input.InputEnded.fire(captured)
	binding:Destroy()
	shortcut(keys.Tab, true)
	assert(tv:GetSelected() == "t1" and services.GuiService.SelectedObject == objects.Tab_t1)
	heldKeys[keys.RightShift] = true
	shortcut(keys.Tab)
	assert(tv:GetSelected() == "t2" and services.GuiService.SelectedObject == objects.Tab_t2)
	table.clear(heldKeys)
	heldKeys[keys.RightControl] = true
	shortcut(keys.T)
	assert(tv:GetSelected() == "t3")
	shortcut(keys.W)
	assert(tv:GetSelected() == "t2")
	shortcut(keys.T)
	shortcut(keys.F4)
	assert(tv:GetSelected() == "t2" and objects.Tab_t3.disposed)
	local other = section:AddTabView({ Tabs = { { Title = "X" }, { Title = "Y" } } })
	services.GuiService.SelectedObject = objects.Tab_X
	shortcut(keys.Tab)
	assert(other:GetSelected() == "Y" and tv:GetSelected() == "t2")
	services.GuiService.SelectedObject = objects.Tab_X
	shortcut(keys.W)
	shortcut(keys.T)
	assert(other:GetSelected() == "Y" and services.GuiService.SelectedObject == objects.Tab_X)
	services.GuiService.SelectedObject = nil
	other:Destroy()
	table.clear(heldKeys)
	for _, handle in { lv, multiList, notes, tv } do
		handle:Destroy()
	end
	assert(objects.ListView.disposed and objects.TextArea.disposed and objects.TabView.disposed)
end
local paragraph = section:AddParagraph({ Title = "One" })
paragraph:SetTitle("Two")
paragraph:SetDesc("Paragraph")
assert(objects.Label.Text == "Paragraph")
local calls = 0
section:AddButton({
	Title = "Run",
	Style = "Accent",
	Callback = function()
		calls += 1
	end,
})
objects.Run.MouseEnter.fire()
objects.Run.MouseButton1Down.fire()
assert(
	not objects.ButtonEdge.Enabled
		and objects.Run.TextTransparency == 0
		and objects.Run.BackgroundColor3 == core.Theme.Dark.AccentFillPressed
)
objects.Run.MouseButton1Up.fire()
assert(objects.ButtonEdge.Enabled and objects.Run.TextTransparency == 0)
objects.Run.Activated.fire()
assert(calls == 1)
local toggle = section:AddToggle({
	Title = "Power",
	Callback = function(value)
		if value then
			calls += 1
		end
	end,
})
objects.Toggle.MouseEnter.fire()
assert(objects.Thumb.Size.X.Offset == 14)
objects.Toggle.MouseButton1Down.fire()
assert(objects.Thumb.Position.X.Offset == 12 and objects.Thumb.Size.X.Offset == 17)
objects.Toggle.MouseButton1Up.fire()
objects.Toggle.Activated.fire()
assert(objects.Thumb.Position.X.Offset == 30)
toggle:SetValue(true)
assert(toggle:GetValue() and calls == 2)
local slider = section:AddSlider({ Title = "Gain", Min = -1, Max = 1, Rounding = 2 })
slider:SetValue(0.126)
assert(slider:GetValue() == 0.13)
objects.Track.AbsoluteSize = rb.Vector2.new(118, 4)
local slide = pointer(kinds.Touch, 84, 0)
objects.Drag.InputBegan.fire(slide)
assert(slider:GetValue() == 0.5)
assert(objects.SliderValue.Visible and objects.SliderValue.Text == "0.50" and objects.SliderValue.AnchorPoint.Y == 0)
input.InputEnded.fire(slide)
assert(not objects.SliderValue.Visible)
local field = section:AddInput({ Title = "Count", Numeric = true, Finished = true })
local box = objects.Input
box.Focused.fire()
-- The line is a share of the field, so it is a whole number of pixels at any scale.
local function lineHeight()
	return math.round(objects.Focus.Size.Y.Scale * objects.Field.AbsoluteSize.Y * 1000) / 1000
end
assert(lineHeight() == 2 and objects.Field.BackgroundColor3 == core.Theme.Dark.ControlFillFocused)
box.Text = "30"
box.Changed.fire()
assert(field:GetValue() == "" and objects.ClearText.Visible)
box.FocusLost.fire()
box.Text = "30x"
box.Changed.fire()
assert(box.Text == "30" and field:GetValue() == "30")
box.Focused.fire()
objects.ClearText.Activated.fire()
box.Changed.fire()
assert(box.Text == "" and not objects.ClearText.Visible and field:GetValue() == "30")
box.FocusLost.fire()
assert(field:GetValue() == "" and lineHeight() == 1)
local combo = section:AddDropdown({ Title = "Test", Values = { "North", "South" }, Search = true })
local chooseBtn = objects.Choose
chooseBtn.Activated.fire()
assert(not objects.Flyout.disposed)
-- Clicking the same dropdown button toggles it closed.
chooseBtn.Activated.fire()
assert(objects.Flyout.disposed)
chooseBtn.Activated.fire()
local search = objects.Input
search.Text = "ou"
search.Changed.fire()
assert(not objects.North.Visible and objects.South.Visible)
objects.South.Activated.fire()
assert(combo:GetValue() == "South" and objects.Flyout.disposed)
local multi = section:AddDropdown({ Title = "Many", Values = { "X", "Y" }, Multi = true, Default = { "X" } })
objects.Choose.Activated.fire()
assert(not objects.Glyph.Visible)
objects.Y.Activated.fire()
assert(objects.CheckBox.BackgroundColor3 == core.Theme.Dark.AccentFillDefault and objects.Glyph.Visible)
assert(table.concat(multi:GetValue()) == "XY")
objects.X.Activated.fire()
assert(table.concat(multi:GetValue()) == "Y")
objects.Backdrop.Activated.fire()
local held = false
local binding = section:AddKeybind({
	Title = "Hold",
	Mode = "Hold",
	Callback = function(on)
		held = on
	end,
})
-- Clicking away gives up on recording. It must not make that click the hotkey.
for _, away in { kinds.MouseButton1, kinds.MouseButton2 } do
	objects.Bind.Activated.fire()
	assert(objects.Bind.Text == "Press a key...")
	local click = pointer(away, 900, 600)
	input.InputBegan.fire(click, false)
	input.InputEnded.fire(click)
	assert(binding:GetValue() == nil and objects.Bind.Text == "Click to bind")
	input.InputBegan.fire(click, false)
	assert(not held, "A click outside the window must not press the hotkey")
	input.InputEnded.fire(click)
end
objects.Bind.MouseEnter.fire()
objects.Bind.Activated.fire()
input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.None }, false)
assert(binding:GetValue() == nil and objects.Bind.Text == "Press a key...", "A key Roblox does not know is not recorded")
input.InputBegan.fire(pointer(kinds.MouseButton1, 20, 20), true)
assert(binding:GetValue() == nil, "A double click on the button must not record left click")
objects.Bind.Activated.fire()
local mouse = pointer(kinds.MouseButton2, 20, 20)
input.InputBegan.fire(mouse, false)
assert(binding:GetValue() == kinds.MouseButton2 and not held)
assert(objects.Bind.Text == "Right mouse button")
input.InputEnded.fire(mouse)
input.InputBegan.fire(mouse, false)
assert(held)
input.WindowFocusReleased.fire()
assert(not held)
objects.Bind.Activated.fire()
input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.Backspace }, false)
assert(binding:GetValue() == nil)
local picker = section:AddColorPicker({ Title = "Paint", Transparency = 0 })
objects.Color.Activated.fire()
objects.ColorSpectrum.AbsoluteSize = rb.Vector2.new(200, 100)
objects.ColorSpectrum.InputBegan.fire(pointer(kinds.MouseButton1, 200, 0))
input.InputEnded.fire(pointer(kinds.MouseButton1, 200, 0))
local specColor = picker:GetValue()
local _, specS, specV = specColor:ToHSV()
assert(math.abs(specS - 1) < 1e-4 and math.abs(specV - 1) < 1e-4)
objects.RGB.Activated.fire()
assert(objects.Red.Visible and not objects.Hue.Visible)
objects.HSV.Activated.fire()
assert(objects.Hue.Visible and not objects.Red.Visible)
objects.Input.Text = "#112233"
objects.Input.FocusLost.fire()
local hexColor = picker:GetValue()
assert(hexColor == rb.Color3.fromHex("112233"))
picker:SetValue(rb.Color3.fromRGB(10, 20, 30), 0.5)
local color, t = picker:GetValue()
assert(color == objects.Swatch.BackgroundColor3 and t == 0.5)
w:SetTheme("Light")
assert(objects.Flyout.BackgroundColor3 == core.Theme.Light.FlyoutFillDefault)
for _, name in { "Aquatic", "Desert", "Dusk", "Night sky" } do
	w:SetTheme(name)
	local p = core.Theme.Palettes[name]
	assert(objects.Flyout.BackgroundColor3 == p.FlyoutFillDefault and objects.Input.TextColor3 == p.TextPrimary)
end
w:SetTheme("Dark")
local oldPopup = objects.Flyout
w:Dialog({
	Title = "Confirm",
	Content = "Proceed?",
	Primary = {
		Title = "Yes",
		Callback = function()
			calls += 1
		end,
	},
	Secondary = { Title = "No" },
})
assert(oldPopup.disposed)
for _, mode in { "Light", "Aquatic", "Desert", "Dusk", "Night sky", "Dark" } do
	w:SetTheme(mode)
	local p = core.Theme.Palettes[mode]
	assert(objects.Backdrop.BackgroundTransparency == p.ScrimTransparency)
	assert(objects.Flyout.BackgroundColor3 == p.DialogFill and objects.Footer.BackgroundColor3 == p.LayerFillAlt)
	assert(objects.DialogBody.TextColor3 == p.TextPrimary)
	assert(objects.Flyout.UIStroke.Color == p.DialogStroke)
	assert(objects.Yes.BackgroundColor3 == p.AccentFillDefault)
	assert(objects.No.BackgroundColor3 == core.Theme.buttonFill(p, p.LayerFillAlt, false, false, false))
	objects.Yes.MouseEnter.fire()
	assert(objects.Yes.BackgroundColor3 == core.Theme.buttonFill(p, p.LayerFillAlt, true, true, false))
	objects.Yes.MouseLeave.fire()
end
objects.Yes.Activated.fire()
assert(calls == 3 and objects.Backdrop.disposed)
local toast = w:Notify({ Title = "Hi", Content = "Body", Type = "Success", Duration = 0 })
w:SetTheme("Light")
assert(objects.Status.BackgroundColor3 == core.Theme.Light.StatusSuccess)
assert(objects.Toast.BackgroundColor3 == core.Theme.Light.FlyoutFillDefault)
assert(objects.Toast.UIStroke.Transparency == core.Theme.Light.FlyoutStrokeTransparency)
toast:Destroy()
assert(objects.Toast.disposed)
for _, kind in { "Info", "Success", "Warning", "Error" } do
	w:Notify({ Title = kind, Content = "Body", SubContent = "Details", Tinted = true, Type = kind, Duration = 0 })
	local card, badge = objects.Toast, objects.Status
	for _, theme in { "Dark", "Light" } do
		w:SetTheme(theme)
		local palette = core.Theme[theme]
		assert(card.BackgroundColor3 == palette["Status" .. kind .. "Fill"])
		assert(badge.BackgroundColor3 == palette["Status" .. kind])
		assert(badge.BackgroundTransparency == 0)
	end
	objects.CloseToast.Activated.fire()
	assert(card.disposed and badge.disposed)
end
section:Destroy()
assert(objects.Toggle.disposed and objects.Toggle.Activated.empty() and input.InputBegan.empty())
objects.Close.Activated.fire()
assert(last.Content.disposed and not last:IsSelected() and objects.Last.Activated.empty())
assert(not pcall(function()
	w:AddTab({ Title = "Invalid" })
end))
w:Destroy()
assert(shell.disposed and input.InputChanged.empty() and input.InputEnded.empty() and input.WindowFocusReleased.empty())
do
	-- Look at animations partway through instead of at their end.
	local win = Window.new({ Parent = {}, Title = "Motion", Scale = 1 })
	win.Navigation.AbsoluteSize = rb.Vector2.new(200, 560)
	win.Navigation.Changed.fire()
	win:AddTab({ Title = "Upper" })
	local lower = win:AddTab({ Title = "Lower" })
	objects.Lower.AbsolutePosition = rb.Vector2.new(0, 40)
	-- After 200ms the indicator reaches both items. It then lets go of the old one.
	tweenStep = 0.2
	lower:Select()
	assert(objects.Indicator.Size.Y.Offset == 56, objects.Indicator.Size.Y.Offset)
	assert(objects.Indicator.Position.Y.Offset == 38, objects.Indicator.Position.Y.Offset)
	core.Movere.step(1)
	assert(objects.Indicator.Size.Y.Offset == 16 and objects.Indicator.Position.Y.Offset == 58)
	-- A menu opens from half its height and clips its items until it is done.
	tweenStep = 0
	local menu = win:MenuFlyout({ Position = rb.Vector2.new(20, 20), Items = { { Title = "One" }, { Title = "Two" } } })
	local panel, inner = objects.Flyout, objects.Inner
	assert(panel.ClipsDescendants and panel.Size.Y.Offset == 34 and inner.Position.Y.Offset == 4 - 34)
	core.Movere.step(1)
	assert(not panel.ClipsDescendants and panel.Size.Y.Offset == 68 and inner.Position.Y.Offset == 4)
	tweenStep = 1e9
	menu:Destroy()
	win:Destroy()
end
local topWindow = Window.new({ Parent = {}, Title = "Navigation", NavigationMode = "Top" })
topWindow:AddTab({ Title = "Home" })
local settings = topWindow:AddTab({ Title = "Settings", Footer = true })
assert(
	objects.Settings.Parent == objects.FooterItems
		and objects.TabList.ScrollingDirection == rb.Enum.ScrollingDirection.X
)
assert(topWindow:SelectTab(settings))
for i = 1, 12 do
	topWindow:AddTab({ Title = "Overflow" .. i })
end
assert(objects.NavigationOverflow.Visible)
objects.NavigationOverflow.Activated.fire()
objects.Overflow12.Activated.fire()
assert(topWindow:GetSelectedTab().Content.Name == "Overflow12")
topWindow:Destroy()
print("Window interaction simulation passed")
-- Run the shipped example through its real entry point using the same engine doubles.
components.Window = Window
env.script = { Parent = core }
core.Fonts = loadModule("src/Core/Fonts.luau", env)
core.Creator = loadModule("src/Core/Creator.luau", env)
env.script = { Core = core, Components = components }
local library = loadModule("src/init.luau", env)
if fs.isFile("dist/Vitra.luau") then
	local bundleEnv = table.clone(env)
	bundleEnv.typeof = mockTypeof
	local bundle = loadModule("dist/Vitra.luau", bundleEnv)
	assert(bundle.Version == library.Version and type(bundle.CreateWindow) == "function")
	assert(bundle.Purgare and bundle.Purgare.VERSION == library.Purgare.VERSION)
	local bCleaner = bundle.Purgare.new()
	local bDone = false
	bCleaner:Add(function()
		bDone = true
	end)
	bCleaner:Destroy()
	assert(bDone and bCleaner:IsDestroyed())
	local mounted = bundle:CreateWindow({ Title = "Bundle", Parent = {} })
	local testGrid = mounted
		:AddTab({ Title = "Data" })
		:AddSection()
		:AddDataGrid({ Columns = { { Id = "x", Header = "X" } }, Items = { { x = 1 } } })
	assert(testGrid:GetRow(1).x == 1)
	mounted:Destroy()
	print("Standalone bundle loaded")
end
services.ReplicatedStorage = {
	WaitForChild = function()
		return library
	end,
}
services.Players = { LocalPlayer = {
	WaitForChild = function()
		return {}
	end,
} }
env.script = { Destroying = signal() }
table.clear(createdLabels)
table.clear(createdToggles)
-- The frame budget must not depend on how busy the test machine is.
simulatedTime = 0
loadModule("examples/Demo.client.luau", env)
objects.Data.Activated.fire()
objects.Header_Id.Activated.fire()
objects.Header_Id.Activated.fire()
assert(objects.StatusBar and objects.Splitter and objects.Tree_Objects)
objects.Practice.Activated.fire()
objects.Decrement.Activated.fire()
objects["Finish round"].Activated.fire()
assert(objects.Percent.Text == "25%")
objects.Reset.Activated.fire()
assert(objects.Percent.Text == "0%")
objects.General.Activated.fire()
local apply = objects.Apply
apply.Activated.fire()
objects.Cancel.Activated.fire()
assert(objects.Backdrop.disposed and not next(timers))
apply.Activated.fire()
objects.Apply.Activated.fire()
local timer = next(timers)
assert(timer and timer.seconds == 4)
timers[timer] = nil
timer.run()
assert(objects.Toast.disposed)
objects.Appearance.Activated.fire()
local darkPreview
for _, item in registry do
	if item.Name == "PreviewAction" and item:IsDescendantOf(objects.Theme_Dark) then
		darkPreview = item
	end
end
assert(darkPreview and objects.Theme_Dark.Selectable and objects.Theme_Light.Selectable)
assert(objects.ResolvedAccent.BackgroundColor3 == core.Theme.Dark.AccentFillDefault)
objects["Swatch_Steel blue"].Activated.fire()
assert(objects.ResolvedHex.Text == "#88C8E0")
objects.Swatch_Marigold.Activated.fire()
local chosen = objects.ResolvedAccent.BackgroundColor3
assert(objects.ResolvedHex.Text == "#" .. string.upper(chosen:ToHex()))
assert(
	darkPreview.BackgroundColor3
		== core.Theme.withAccent(core.Theme.Dark, rb.Color3.fromRGB(255, 185, 0)).AccentFillDefault
)
objects.Theme_Light.Activated.fire()
assert(objects.ResolvedAccent.BackgroundColor3 ~= chosen)
assert(objects.Content.BackgroundColor3 == core.Theme.Light.LayerFillDefault)
objects.Theme_Dark.Activated.fire()
objects.Swatch_Orchid.Activated.fire()
assert(
	darkPreview.BackgroundColor3
		== core.Theme.withAccent(core.Theme.Dark, rb.Color3.fromRGB(177, 102, 232)).AccentFillDefault
)
objects.Recent_2.Activated.fire()
assert(darkPreview.BackgroundColor3 == chosen)
objects["View colors"].Activated.fire()
objects.Input.Text = "#445566"
objects.Input.FocusLost.fire()
objects.Backdrop.Activated.fire()
assert(objects.Flyout.disposed and darkPreview.BackgroundColor3 == chosen)
objects["View colors"].Activated.fire()
objects.Input.Text = "#112233"
objects.Input.FocusLost.fire()
assert(objects.Preview.BackgroundColor3 == rb.Color3.fromHex("112233") and darkPreview.BackgroundColor3 == chosen)
objects.Done.Activated.fire()
assert(
	darkPreview.BackgroundColor3
		== core.Theme.withAccent(core.Theme.Dark, rb.Color3.fromHex("112233")).AccentFillDefault
)
objects.Theme_Aquatic.Activated.fire()
assert(objects.Content.BackgroundColor3 == core.Theme.Palettes.Aquatic.LayerFillDefault)
objects["Reset to defaults"].Activated.fire()
assert(not objects.Recent_1.Visible and darkPreview.BackgroundColor3 == core.Theme.Dark.AccentFillDefault)
objects.Theme_Light.Activated.fire()
assert(objects.Content.BackgroundColor3 == core.Theme.Light.LayerFillDefault)
objects["Expand_Preview notifications"].Activated.fire()
objects["Pin previews"].Activated.fire()
objects.Info.Activated.fire()
assert(not next(timers))
objects["Pin previews"].Activated.fire()
local firstToast = objects.Toast
objects.Warning.Activated.fire()
assert(firstToast.LayoutOrder < objects.Toast.LayoutOrder and not firstToast.disposed)
objects.Schedule.Activated.fire()
objects.Select_Team.Activated.fire()
objects.CalendarDatePicker.Activated.fire()
objects.Cell22.Activated.fire()
local pickedDate = objects.CalendarDatePicker.Text
objects.TimePicker.Activated.fire()
objects.HourStep1.Activated.fire()
objects.MinuteStep2.Activated.fire()
objects.Accept.Activated.fire()
objects["Manage plan"].Activated.fire()
objects["Save current plan"].Activated.fire()
local foundSaved = false
for _, lbl in createdLabels do
	if lbl.Text == pickedDate .. " at 10:02" then
		foundSaved = true
		break
	end
end
assert(foundSaved)
objects.Select_Solo.Activated.fire()
objects["Manage plan"].Activated.fire()
objects["Restore saved plan"].Activated.fire()
assert(
	objects.CalendarDatePicker.Text == pickedDate
		and objects.HourField.Text .. ":" .. objects.MinuteField.Text == "10:02"
)
objects["Manage plan"].Activated.fire()
objects["Clear saved plan"].Activated.fire()
local foundCleared = false
for _, lbl in createdLabels do
	if lbl.Text == "No saved session" then
		foundCleared = true
		break
	end
end
assert(foundCleared)
objects.Explore.Activated.fire()
objects.Crumb_Settings.Activated.fire()
objects.Seg_Grid.Activated.fire()
objects.NextPage.Activated.fire()
objects["Cmd_Show tip"].Activated.fire()
objects.Later.Activated.fire()
objects.RevealPassword.Activated.fire()
assert(not objects.MaskLabel.Visible)
objects.Toggle_Components.Activated.fire()
assert(objects.Tree_TreeView.Visible)
objects.Tree_TreeView.Activated.fire()
objects.Remove_Ranked.Activated.fire()
assert(objects.Remove_Ranked.disposed)
objects.Library.Activated.fire()
objects.AddTabButton.Activated.fire()
objects.Item_eu.Activated.fire()
objects["Show MenuFlyout"].AbsolutePosition = rb.Vector2.new(400, 320)
objects["Show MenuFlyout"].AbsoluteSize = rb.Vector2.new(120, 34)
objects["Show MenuFlyout"].Activated.fire()
assert(objects.Flyout.Position.Y.Offset == math.round(354 / objects.UIScale.Scale + 4))
objects["Pin workspace"].Activated.fire()
objects["Show CommandBarFlyout"].AbsolutePosition = rb.Vector2.new(400, 660)
objects["Show CommandBarFlyout"].AbsoluteSize = rb.Vector2.new(140, 34)
objects["Show CommandBarFlyout"].Activated.fire()
assert(objects.Flyout.Position.Y.Offset == math.round(660 / objects.UIScale.Scale - 48))
objects.FlyoutCmd_Copy.Activated.fire()
objects.SplitViewToggle.Activated.fire()
env.script.Destroying.fire()
assert(firstToast.disposed and objects.Toast.disposed and not next(timers))
assert(
	input.InputBegan.empty()
		and input.InputEnded.empty()
		and input.InputChanged.empty()
		and input.WindowFocusReleased.empty()
)
print("Full demo simulation passed")

-- Exercise the actual reactive graph and factory against the Studio doubles.
local scope = core.Purgare.new()
local read, write = core.Reactive.signal(1)
local observed = 0
core.Reactive.effect(scope, function()
	observed = read()
end)
assert(observed == 1)
write(2)
scope:Destroy()
write(3)
assert(observed == 2)
-- Reactive.create must clean up if configure throws.
local badScope = core.Purgare.new()
assert(not pcall(core.Reactive.create, badScope, "Frame", nil, function()
	error("boom")
end))
badScope:Destroy()
-- Multiple simultaneous windows remain isolated.
local w1 = Window.new({ Parent = {}, Title = "One", Theme = "Dark", Scale = 1 })
local c1 = objects.Content
local w2 = Window.new({ Parent = {}, Title = "Two", Theme = "Light", Scale = 1 })
local c2 = objects.Content
assert(c1.BackgroundColor3 == core.Theme.Dark.LayerFillDefault)
assert(c2.BackgroundColor3 == core.Theme.Light.LayerFillDefault)
w1:SetTheme("Light")
assert(c1.BackgroundColor3 == core.Theme.Light.LayerFillDefault)
w2:SetTheme("Dark")
assert(c2.BackgroundColor3 == core.Theme.Dark.LayerFillDefault)
w1:Destroy()
w2:Destroy()
do
	-- ToggleKey / SetVisible / IsVisible work cleanly and ignore keys while typing or capturing.
	local toggled = Window.new({ Parent = {}, Title = "Toggle", ToggleKey = rb.Enum.KeyCode.RightShift, Scale = 1 })
	local toggleGui = objects.Vitra
	assert(toggled:IsVisible())
	input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.RightShift }, false)
	assert(not toggled:IsVisible() and toggleGui.Enabled == false)
	input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.RightShift }, true)
	assert(not toggled:IsVisible())
	input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.RightShift }, false)
	assert(toggled:IsVisible() and toggleGui.Enabled == true)
	local origFocused = input.GetFocusedTextBox
	input.GetFocusedTextBox = function()
		return {}
	end
	input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.RightShift }, false)
	assert(toggled:IsVisible())
	input.GetFocusedTextBox = origFocused
	local tip = toggled:Dialog({ Title = "Modal", Content = "Hide dismisses", Primary = { Title = "OK" } })
	toggled:SetVisible(false)
	assert(not toggled:IsVisible() and objects.Backdrop.disposed)
	tip:Destroy()
	toggled:Destroy()
	assert(not toggled:IsVisible())
end
do
	-- The toggle key can be changed from a Keybind, and recording it does not use it.
	local keys, changes = rb.Enum.KeyCode, {}
	local win = Window.new({ Parent = {}, Title = "Keys", Scale = 1 })
	local gui = objects.Vitra
	local binding = win:AddTab({ Title = "Keys" }):AddSection({ Title = "Keys" }):AddKeybind({
		Title = "Show window",
		Default = keys.Insert,
		Changed = function(key)
			table.insert(changes, if key then key.Name else "none")
			win:SetToggleKey(key)
		end,
	})
	local function press(key, first)
		local event = { UserInputType = kinds.Keyboard, KeyCode = key }
		if first then
			objects.Bind.Activated.fire()
		end
		input.InputBegan.fire(event, false)
		input.InputEnded.fire(event)
	end
	assert(win:GetToggleKey() == nil)
	press(keys.Insert)
	assert(win:IsVisible(), "Nothing toggles the window until it has a key")
	win:SetToggleKey(keys.Insert)
	press(keys.P, true)
	assert(win:GetToggleKey() == keys.P and win:IsVisible(), "Recording a key must not press it")
	press(keys.Insert)
	assert(win:IsVisible(), "The old key stops working")
	press(keys.P)
	assert(not win:IsVisible())
	press(keys.P)
	assert(win:IsVisible())
	press(keys.P, true)
	press(keys.Escape, true)
	binding:SetValue(keys.K)
	assert(#changes == 1, "Changed is only for a different key that the player recorded")
	press(keys.Backspace, true)
	assert(table.concat(changes, " ") == "P none" and win:GetToggleKey() == nil)
	press(keys.P)
	assert(win:IsVisible())

	-- Notifications keep showing while the window is hidden, and end with it.
	local layer = objects.VitraNotifications
	win:SetVisible(false)
	win:Notify({ Title = "Hidden", Content = "Still shown", Duration = 0 })
	local card = objects.Toast
	assert(gui.Enabled == false and layer.Enabled ~= false and layer.DisplayOrder > gui.DisplayOrder)
	assert(card:IsDescendantOf(layer) and not card:IsDescendantOf(gui))
	local holder = objects.Notifications
	for name, spot in
		{
			BottomRight = { 1, 1, "Bottom" },
			BottomLeft = { 0, 1, "Bottom" },
			Bottom = { 0.5, 1, "Bottom" },
			TopRight = { 1, 0, "Top" },
			TopLeft = { 0, 0, "Top" },
			Top = { 0.5, 0, "Top" },
		}
	do
		win:SetNotificationPosition(name)
		assert(holder.AnchorPoint == rb.Vector2.new(spot[1], spot[2]), name)
		assert(holder.Position == rb.UDim2.new(spot[1], 10 - 20 * spot[1], spot[2], 10 - 20 * spot[2]), name)
		assert(holder.UIListLayout.VerticalAlignment == rb.Enum.VerticalAlignment[spot[3]], name)
		local older = objects.ToastSlot
		win:Notify({ Title = name, Content = "Next", Duration = 0 })
		local newer = objects.ToastSlot
		assert((newer.LayoutOrder > older.LayoutOrder) == (spot[3] == "Bottom"), "The newest is nearest the edge")
	end
	assert(not pcall(win.SetNotificationPosition, win, "Middle"))
	win:Destroy()
	assert(card.disposed and layer.disposed)
end
do
	-- Moving, resizing and maximizing report where the window is, and that can be restored.
	local reports = {}
	local function open()
		local win = Window.new({
			Parent = {},
			Title = "Placed",
			Size = rb.Vector2.new(600, 400),
			Scale = 1,
			PlacementChanged = function(value)
				table.insert(reports, value)
			end,
		})
		return win, objects.Window
	end
	local win, frame = open()
	local first = win:GetPlacement()
	assert(first.X == nil and first.Width == 600 and first.Height == 400 and first.Maximized == false)
	objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 100, 100))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 100, 100))
	assert(#reports == 0, "A click on the title bar moves nothing")
	objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 300, 100))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 340, 90))
	assert(#reports == 0, "A move is reported once it ends")
	input.InputEnded.fire(pointer(kinds.MouseButton1, 340, 90))
	objects.Resize.InputBegan.fire(pointer(kinds.MouseButton1, 0, 0))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 40, 20))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 40, 20))
	assert(#reports == 2 and reports[2].Width == 640 and reports[2].Height == 420)
	local size, position = frame.Size, frame.Position
	objects.Maximize.Activated.fire()
	assert(#reports == 3 and reports[3].Maximized and reports[3].Width == 640, "The restored size is kept while maximized")
	win:Destroy()

	local again, other = open()
	again:SetPlacement(reports[2])
	assert(other.Size == size and other.Position == position and #reports == 3)
	again:SetPlacement(reports[3])
	assert(other.Size ~= size and again:GetPlacement().Maximized)
	again:SetPlacement(first)
	assert(other.Size.X.Offset == 600 and again:GetPlacement().X == nil and #reports == 3)
	for _, bad in { { Width = 0 / 0, Height = 1 }, { Width = "600", Height = 1 }, { Width = math.huge, Height = 1 }, {} } do
		assert(not pcall(again.SetPlacement, again, bad))
	end
	assert(other.Size.X.Offset == 600)
	again:Destroy()
end
for _, factor in { 0.75, 1, 1.25 } do
	local win = Window.new({ Parent = {}, Title = "Scaled", Size = rb.Vector2.new(600, 400), Scale = factor })
	local frame = objects.Window
	local x = frame.Position.X.Offset
	objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 100, 100))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 100 + factor * 32, 100))
	assert(math.abs(frame.Position.X.Offset - x - 32) < 0.1)
	input.InputEnded.fire(pointer(kinds.MouseButton1, 0, 0))
	objects.Resize.InputBegan.fire(pointer(kinds.MouseButton1, 0, 0))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 40 * factor, 20 * factor))
	assert(frame.Size.X.Offset == 640 and frame.Size.Y.Offset == 420)
	win:Destroy()
	assert(frame.disposed and input.InputChanged.empty())
end
-- Roblox reports CanvasPosition in screen pixels, including fractional UIScale.
for _, factor in { 0.9, 1.25, 2 } do
	local win = Window.new({ Parent = {}, Title = "Scroll", Scale = factor, Motion = "Off" })
	local function pixels(x, y)
		return rb.Vector2.new(x * factor, y * factor)
	end
	local function near(actual, expected)
		assert(math.abs(actual - expected * factor) < 0.01, tostring(actual) .. " at " .. factor)
	end
	local nav = objects.TabList
	nav.AbsoluteSize = pixels(160, 48)
	win:AddTab({ Title = "One" })
	win:AddTab({ Title = "Two" })
	local page = win:AddTab({ Title = "Three" })
	page:Select()
	near(nav.CanvasPosition.Y, 76)
	local group = page:AddSection()
	local docs = group:AddTabView({ Tabs = { { Title = "A" }, { Title = "B" } } })
	local rail = objects.TabButtons
	objects.TabStrip.AbsoluteSize = pixels(248, 32)
	rail.AbsoluteSize, rail.AbsoluteCanvasSize = pixels(200, 32), pixels(500, 32)
	objects.Tab_B.AbsolutePosition, objects.Tab_B.AbsoluteSize = pixels(400, 0), pixels(100, 32)
	docs:Select("B")
	near(rail.CanvasPosition.X, 300)
	rail.CanvasPosition = rb.Vector2.zero
	objects.NextTabPage.Activated.fire()
	near(rail.CanvasPosition.X, 176)
	objects.NextTabPage.Activated.fire()
	near(rail.CanvasPosition.X, 300)
	local labels = { "One", "Two", "Three" }
	local bar = group:AddSelectorBar({ Title = "View", Values = labels })
	objects.SelectorBar.AbsoluteSize = pixels(200, 44)
	bar:SetValue("Three")
	near(objects.SelectorBar.CanvasPosition.X, 112)
	group:AddBreadcrumbBar({ Items = labels })
	objects.BreadcrumbBar.AbsoluteSize = pixels(200, 32)
	objects.BreadcrumbBar.Changed.fire()
	assert(objects.CrumbOverflow and objects.Crumb_Two.disposed and not objects.Crumb_Three.disposed)
	group:AddTimePicker({ Title = "Start", Default = "19:45" })
	objects.TimePicker.Activated.fire()
	objects.Inner.AbsoluteSize = pixels(180, 321)
	objects.Inner.Changed.fire()
	objects.MinuteStep0.InputBegan.fire(pointer(kinds.MouseButton1, 0, 200 * factor))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 0, 80 * factor))
	input.InputEnded.fire(pointer(kinds.MouseButton1, 0, 80 * factor))
	assert(objects.MinuteStep0.Text == "48" and objects.MinuteStep0.Position.Y.Offset == 120)
	objects.Dismiss.Activated.fire()
	local editor = group:AddJsonEditor({ Title = "JSON", Height = 114 })
	objects.JsonScroll.AbsoluteSize = pixels(200, 100)
	local text = "[\n" .. string.rep("0,\n", 8) .. "1]"
	editor:SetDraft(text)
	objects.Input.CursorPosition = #text + 1
	objects.Input.Focused.fire()
	assert(math.abs(objects.JsonScroll.CanvasPosition.Y - (10 * math.floor(15 * factor) - 96 * factor)) < 0.01)
	objects.Input.CursorPosition = 1
	objects.Input.Changed.fire()
	near(objects.JsonScroll.CanvasPosition.Y, 0)
	win:Destroy()
end
do
	local parent = {}
	local one = Window.new({ Parent = parent, Title = "First", Scale = 1, Size = rb.Vector2.new(480, 500) })
	local firstGui = objects.Vitra
	local title, firstShell, shadow = objects.Title, objects.Window, objects.ElevationOuter
	local color, opacity = title.TextColor3, shadow.BackgroundTransparency
	assert(one.Navigation.Size.X.Offset == 48)
	one:SetSidebarCollapsed(false)
	assert(one.Content.Position.X.Offset == 48 and one.Navigation.Size.X.Offset == 232)
	one:SetSidebarCollapsed(true)
	local two = Window.new({ Parent = parent, Title = "Second" })
	local secondGui, secondTitle = objects.Vitra, objects.Title
	assert(secondGui.DisplayOrder > firstGui.DisplayOrder)
	assert(title.TextColor3 ~= color and shadow.BackgroundTransparency > opacity)
	firstShell.InputBegan.fire(pointer(kinds.MouseButton1, 40, 40))
	assert(firstGui.DisplayOrder > secondGui.DisplayOrder)
	assert(title.TextColor3 == color and shadow.BackgroundTransparency == opacity)
	one:SetVisible(false)
	assert(secondGui.DisplayOrder == 1)
	assert(objects.Title.TextColor3 == color)
	one:SetVisible(true)
	assert(firstGui.DisplayOrder > secondGui.DisplayOrder)
	local above = Window.new({ Parent = parent, Title = "Above", DisplayOrder = 2 })
	firstShell.InputBegan.fire(pointer(kinds.MouseButton1, 40, 40))
	assert(objects.Vitra.DisplayOrder > firstGui.DisplayOrder)
	above:Destroy()
	one:Destroy()
	assert(secondGui.DisplayOrder == 1 and secondTitle.TextColor3 == color)
	two:Destroy()
end
local dynamic = Window.new({ Parent = {}, Title = "Responsive", Size = rb.Vector2.new(850, 540) })
local group = dynamic:AddTab({ Title = "Corners" }):AddSection({ Layout = "Group" })
local top = group:AddInput({ Title = "First" })
assert(not objects.Divider.Visible)
group:AddToggle({ Title = "Next" })
local divider = objects.Divider
assert(divider.Visible and objects.Card.UICorner.CornerRadius.Offset == 8 and not objects.Next.UICorner)
assert(divider.Position.X.Offset == 0 and divider.Size.X.Scale == 1 and divider.Size.X.Offset == 0)
local cardBorder = objects.CardBorder
assert(cardBorder.Parent == objects.Card and objects.Next.Parent == objects.CardRows)
assert(cardBorder.Size == rb.UDim2.fromScale(1, 1) and cardBorder.ZIndex > 1)
assert(not cardBorder.Active and cardBorder.BackgroundTransparency == 1)
assert(cardBorder.UICorner.CornerRadius.Offset == 8 and not objects.Card.UIStroke)
dynamic:SetTheme("Light")
assert(objects.CardEdge == nil and cardBorder.UIStroke.Color == core.Theme.Light.CardStroke)
assert(divider.BackgroundColor3 == core.Theme.Light.Divider)
dynamic:SetTheme("Dark")
assert(cardBorder.UIStroke.Color == core.Theme.Dark.CardStroke and divider.BackgroundColor3 == core.Theme.Dark.Divider)
assert(objects.Switch.UICorner.CornerRadius.Scale == 0.5 and objects.Thumb.UICorner.CornerRadius.Scale == 0.5)
assert(dynamic.Content.UICorner.TopRightRadius.Offset == 0 and dynamic.Content.UICorner.BottomLeftRadius.Offset == 0)
for _, size in
	{
		rb.Vector2.new(1920, 1080),
		rb.Vector2.new(2034, 1066),
		rb.Vector2.new(2560, 1311),
		rb.Vector2.new(1280, 720),
		rb.Vector2.new(375, 650),
		rb.Vector2.new(2560, 1440),
		rb.Vector2.new(2034, 558),
	}
do
	objects.SafeArea.AbsoluteSize = size
	objects.SafeArea.Changed.fire()
	local f = objects.UIScale.Scale
	if size.X >= 1920 and size.Y >= 1066 then
		assert(f == 1 and objects.Window.Size.X.Offset == 850 and objects.Window.Size.Y.Offset == 540)
	end
	assert(math.abs(objects.WindowBorder.UIStroke.Thickness * f - 1) < 0.0001)
	assert(math.abs(cardBorder.UIStroke.Thickness * f - 1) < 0.0001)
	assert(math.abs(objects.Field.UIStroke.Thickness * f - 1) < 0.0001)
	objects.Next.AbsoluteSize = rb.Vector2.new(420, 60 * f)
	objects.Next.Changed.fire()
	assert(math.abs(divider.Size.Y.Scale * objects.Next.AbsoluteSize.Y - 1) < 0.0001)
	local frame = objects.Window
	local center = rb.Vector2.new(
		frame.Position.X.Offset + frame.Size.X.Offset / 2,
		frame.Position.Y.Offset + frame.Size.Y.Offset / 2
	)
	assert((center * f - size / 2).Magnitude < 1)
end
local dialog = dynamic:Dialog({ Title = "Resize", Content = "Resize", Primary = { Title = "OK" } })
objects.Canvas.AbsoluteSize = rb.Vector2.new(320, 568)
objects.SafeArea.AbsoluteSize = objects.Canvas.AbsoluteSize
objects.SafeArea.Changed.fire()
-- Modal dialog is scoped to the window shell (304px on a 320px viewport) with 12px margin.
objects.Window.AbsoluteSize = rb.Vector2.new(304, 552)
objects.Window.Changed.fire()
assert(objects.Flyout.Size.X.Offset == 280)
dialog:Destroy()
group:AddToggle({ Title = "Wrapped", Description = "Two lines" })
objects.Wrapped.AbsoluteSize = rb.Vector2.new(204, 60)
objects.Wrapped.Changed.fire()
assert(objects.Wrapped.Size.Y.Offset == 88)
group:AddKeybind({ Title = "FocusBind", Default = rb.Enum.KeyCode.M })
local bindButton = objects.Bind
bindButton.Activated.fire()
assert(bindButton.Text == "Press a key..." and bindButton.UIStroke.Color == core.Theme.Dark.AccentFillDefault)
bindButton.MouseEnter.fire()
bindButton.MouseLeave.fire()
assert(bindButton.UIStroke.Color == core.Theme.Dark.AccentFillDefault)
dynamic:SetTheme("Light")
assert(bindButton.UIStroke.Color == core.Theme.Light.AccentFillDefault)
bindButton.MouseLeave.fire()
assert(bindButton.UIStroke.Color == core.Theme.Light.AccentFillDefault)
input.InputBegan.fire({ UserInputType = kinds.Keyboard, KeyCode = rb.Enum.KeyCode.Escape }, false)
-- Back to the standard button border, which takes its color from the gradient.
assert(bindButton.UIStroke.Color == rb.Color3.new(1, 1, 1))
-- Negative-zero slider normalization and collapsed navigation tooltip.
local negSlider = group:AddSlider({ Title = "Bias", Min = -10, Max = 10, Rounding = 1, Default = -0.04 })
assert(negSlider:GetValue() == 0)
dynamic:SetSidebarCollapsed(true)
objects.Navigation.AbsoluteSize = rb.Vector2.new(48, 400)
objects.Navigation.Changed.fire()
objects.Corners.MouseEnter.fire()
assert(objects.NavTooltip.Visible and objects.NavTooltip.Text == "Corners")
objects.Corners.MouseLeave.fire()
assert(not objects.NavTooltip.Visible)
-- Double-click title bar toggles maximize on resizable windows.
objects.SafeArea.AbsoluteSize = rb.Vector2.new(1280, 720)
objects.SafeArea.Changed.fire()
local baseW = objects.Window.Size.X.Offset
objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 200, 20))
objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 200, 20))
assert(objects.Window.Size.X.Offset > baseW)
objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 200, 20))
objects.DragRegion.InputBegan.fire(pointer(kinds.MouseButton1, 200, 20))
assert(objects.Window.Size.X.Offset == baseW)
-- Unified icon handling: empty strings skip icon, image URLs render ImageLabel, bare names render Glyph.
assert(core.UI.isGlyphName("monitor") and core.UI.isGlyphName("vitra:music") and not core.UI.isGlyphName("unknown"))
assert(core.UI.isImageIcon("rbxassetid://123") and core.UI.isImageIcon("rbxthumb://type=AvatarHeadShot&id=1"))
assert(not core.UI.isImageIcon("monitor"))
objects.Glyph = nil
objects.Icon = nil
group:AddParagraph({ Title = "NoIcon", Icon = "" })
assert(objects.Glyph == nil and objects.Icon == nil)
group:AddParagraph({ Title = "ImgIcon", Icon = "rbxassetid://999" })
assert(objects.Icon ~= nil and objects.Icon.Image == "rbxassetid://999")
objects.Glyph = nil
group:AddParagraph({ Title = "PrefixedIcon", Icon = "vitra:music" })
assert(objects.Glyph ~= nil)
objects.Glyph = nil
objects.Icon = nil
dynamic:AddTab({ Title = "BareTab", Icon = "monitor" })
assert(objects.Glyph ~= nil and objects.Icon == nil)
objects.Glyph = nil
objects.Icon = nil
local expEmpty = group:AddExpander({ Title = "EmptyExp", Icon = "" })
assert(objects.Icon == nil and objects.Label.Position.X.Offset == 12)
expEmpty:Destroy()
local expImg = group:AddExpander({ Title = "ImgExp", Icon = "rbxassetid://888" })
assert(objects.Icon ~= nil and objects.Icon.Image == "rbxassetid://888" and objects.Label.Position.X.Offset == 54)
expImg:Destroy()
-- P2 controls: MenuFlyout, CommandBarFlyout, SplitView, ItemsRepeater, and ProgressBar indeterminate.
do
	local pickedMenu = ""
	local mf = dynamic:MenuFlyout({
		Position = rb.Vector2.new(120, 140),
		Items = {
			{
				Title = "Alpha",
				Checked = true,
				Callback = function()
					pickedMenu = "Alpha"
				end,
			},
			{ Separator = true },
			{
				Title = "Blocked",
				Disabled = true,
				Callback = function()
					pickedMenu = "Blocked"
				end,
			},
		},
	})
	assert(objects.MenuSeparator ~= nil and objects.MenuAnchor ~= nil)
	assert(objects.Backdrop.BackgroundTransparency == 1)
	objects.Blocked.Activated.fire()
	assert(pickedMenu == "")
	objects.Alpha.Activated.fire()
	assert(pickedMenu == "Alpha" and objects.MenuAnchor.disposed)
	mf:Destroy()
	-- Unanchored MenuFlyout light-dismisses on backdrop click.
	local mf2 = dynamic:MenuFlyout({
		Items = { { Title = "DismissMe", Callback = function() end } },
	})
	assert(objects.Backdrop.BackgroundTransparency == 1)
	objects.Backdrop.Activated.fire()
	assert(objects.Backdrop.disposed)
	mf2:Destroy()

	local flyAction = ""
	local cbf = dynamic:CommandBarFlyout({
		Primary = {
			{
				Title = "Copy",
				Icon = "copy",
				Callback = function()
					flyAction = "Copy"
				end,
			},
		},
		Secondary = {
			{
				Title = "Save",
				Icon = "save",
				Callback = function()
					flyAction = "Save"
				end,
			},
		},
	})
	local panel = objects.Flyout
	objects.FlyoutMore.Activated.fire()
	assert(objects.Save.Visible and objects.FlyoutCmd_Copy.Visible and not panel.disposed and objects.Flyout == panel)
	assert(panel.Size.Y.Offset == 81 and objects.OverflowDivider.Visible)
	objects.FlyoutMore.Activated.fire()
	assert(panel.Size.Y.Offset == 44 and not objects.OverflowDivider.Visible)
	objects.FlyoutMore.Activated.fire()
	objects.Save.Activated.fire()
	assert(flyAction == "Save")
	cbf:Destroy()
	local canvas = objects.Canvas
	local originalSize = canvas.AbsoluteSize
	local commands = {}
	for _, name in { "Copy", "Cut", "Paste", "Rename", "Export", "Delete" } do
		table.insert(commands, {
			Title = name,
			Callback = function()
				flyAction = name
			end,
		})
	end
	canvas.AbsoluteSize = rb.Vector2.new(300, 320) * dynamic:GetScale()
	local compact = dynamic:CommandBarFlyout({ Primary = commands })
	local primary = objects.FlyoutCmd_Copy
	local menu = objects.ScrollingFrame
	assert(primary.Visible and objects.FlyoutMore.Visible and not objects.FlyoutCmd_Paste.Visible)
	assert(not menu.Visible and objects.Flyout.Size.X.Offset <= 284)
	objects.FlyoutMore.Activated.fire()
	assert(primary.Visible and menu.Visible and not objects.Copy.Visible and objects.Paste.Visible)
	canvas.AbsoluteSize = rb.Vector2.new(140, 220) * dynamic:GetScale()
	canvas.Changed.fire()
	assert(not primary.Visible and not objects.FlyoutMore.Visible and menu.Visible and objects.Copy.Visible)
	canvas.AbsoluteSize = rb.Vector2.new(900, 480) * dynamic:GetScale()
	canvas.Changed.fire()
	assert(primary.Visible and objects.FlyoutCmd_Delete.Visible and not objects.FlyoutMore.Visible and not menu.Visible)
	canvas.AbsoluteSize = originalSize
	canvas.Changed.fire()
	objects.FlyoutMore.Activated.fire()
	objects.Paste.Activated.fire()
	assert(flyAction == "Paste" and primary.disposed and menu.disposed)
	compact:Destroy()

	local splitOpen = true
	local sv = group:AddSplitView({
		Title = "PaneTest",
		PaneTitle = "Side",
		DefaultOpen = true,
		Callback = function(v)
			splitOpen = v
		end,
	})
	assert(sv:IsOpen() and objects.SplitPane.Visible)
	objects.SplitViewToggle.Activated.fire()
	assert(not sv:IsOpen() and not splitOpen and not objects.SplitPane.Visible)
	sv:SetOpen(true)
	assert(sv:IsOpen() and splitOpen and objects.SplitPane.Visible)
	-- Responsive inline SplitView auto-collapses when entering narrow overlay width and reopens when widened.
	objects.SplitView.AbsoluteSize = rb.Vector2.new(300, 136)
	objects.SplitView.Changed.fire()
	assert(not sv:IsOpen() and not objects.SplitPane.Visible and not objects.SplitScrim.Visible)
	objects.SplitViewToggle.Activated.fire()
	assert(sv:IsOpen() and objects.SplitPane.Visible and objects.SplitScrim.Visible)
	objects.SplitViewToggle.Activated.fire()
	assert(not sv:IsOpen() and not objects.SplitPane.Visible)
	objects.SplitView.AbsoluteSize = rb.Vector2.new(600, 136)
	objects.SplitView.Changed.fire()
	assert(not sv:IsOpen())
	sv:SetOpen(true)
	objects.SplitView.AbsoluteSize = rb.Vector2.new(300, 136)
	objects.SplitView.Changed.fire()
	assert(not sv:IsOpen())
	objects.SplitView.AbsoluteSize = rb.Vector2.new(600, 136)
	objects.SplitView.Changed.fire()
	assert(sv:IsOpen() and objects.SplitPane.Visible and not objects.SplitScrim.Visible)
	sv:Destroy()

	local built = 0
	local cleaned = 0
	local rep = group:AddItemsRepeater({
		Title = "RepeaterTest",
		Layout = "Wrap",
		Items = { "A", "B" },
		ItemBuilder = function(scope, value)
			built += 1
			scope.owner:Add(function()
				cleaned += 1
			end)
			local lbl = env.Instance.new("TextLabel")
			lbl.Name = "Rep_" .. value
			lbl.Text = value
			lbl.Parent = scope.host
			return lbl
		end,
	})
	assert(built == 2 and #rep:GetItems() == 2)
	rep:SetItems({ "C", "D", "E" })
	assert(cleaned == 2 and built == 5 and #rep:GetItems() == 3)
	rep:Destroy()
	assert(cleaned == 5)

	local pBar = group:AddProgressBar({ Title = "IndetBar", Default = 40, Indeterminate = true })
	assert(pBar:IsIndeterminate() and not objects.Percent.Visible)
	pBar:SetIndeterminate(false)
	assert(not pBar:IsIndeterminate() and objects.Percent.Visible and objects.Percent.Text == "40%")
	pBar:Destroy()

	-- P4 focus rings adapt to theme and modal backdrop is not selectable.
	local fBtn = group:AddButton({ Title = "FocusCheck" })
	local focusBtn = objects.FocusCheck
	assert(focusBtn.Selectable == true and focusBtn.SelectionImageObject ~= nil)
	assert(focusBtn.SelectionImageObject.UIStroke.Color == core.Theme.Light.TextPrimary)
	dynamic:SetTheme("Dark")
	assert(focusBtn.SelectionImageObject.UIStroke.Color == core.Theme.Dark.TextPrimary)
	-- Leaving a page drops the selection a click made there, but keeps one made by keyboard.
	local home = dynamic:GetSelectedTab()
	local away = dynamic:AddTab({ Title = "Away" })
	local clicked = dynamic:AddTab({ Title = "Clicked" })
	clicked:AddSection():AddDataGrid({ Columns = { { Id = "c", Header = "C" } }, Items = { { c = 1 } } })
	clicked:Select()
	objects.GridRow.Activated.fire()
	assert(services.GuiService.SelectedObject == objects.Viewport)
	away:Select()
	assert(services.GuiService.SelectedObject == nil)
	clicked:Select()
	services.GuiService.SelectedObject = objects.Viewport
	away:Select()
	assert(services.GuiService.SelectedObject == objects.Viewport)
	-- Arrow keys, then a click on another tab.
	clicked:Select()
	lastInput = "MouseButton1"
	away:Select()
	assert(services.GuiService.SelectedObject == nil)
	lastInput = "Keyboard"
	-- Arrow keys stay in a grid until its first or last row.
	local clickedRows = objects.Viewport
	local runLater = env.task.defer
	env.task.defer = function(fn)
		fn()
	end
	local short = away:AddSection()
		:AddDataGrid({ Columns = { { Id = "c", Header = "C" } }, Items = { { c = 1 }, { c = 2 } } })
	local rows = objects.Viewport
	services.GuiService.SelectedObject = rows
	services.GuiService.Changed.fire()
	assert(rows.NextSelectionUp == nil and rows.NextSelectionDown == rows)
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Down }, false)
	assert(rows.NextSelectionUp == rows and rows.NextSelectionDown == nil)
	env.task.defer = runLater
	short:Destroy()
	services.GuiService.SelectedObject = nil
	-- A tip closes together with the page its anchor is on.
	clicked:Select()
	dynamic:TeachingTip({ Title = "Tip", Content = "About the grid", Anchor = clickedRows })
	local tip = objects.TeachingTip
	clicked.Content.Changed.fire()
	assert(not tip.disposed)
	away:Select()
	clicked.Content.Changed.fire()
	assert(tip.disposed)
	home:Select()
	clicked:Destroy()
	away:Destroy()
	-- A menu grows to fit a command beside its shortcut and keeps the usual width otherwise.
	local narrow = dynamic:MenuFlyout({ Items = { { Title = "Copy" } } })
	assert(objects.Flyout.Size.X.Offset == 212, objects.Flyout.Size.X.Offset)
	narrow:Destroy()
	local roomy =
		dynamic:MenuFlyout({ Items = { { Title = "Copy selected rows", Icon = "copy", Accelerator = "Ctrl+C" } } })
	assert(objects.Flyout.Size.X.Offset == 243, objects.Flyout.Size.X.Offset)
	roomy:Destroy()
	services.GuiService.SelectedObject = focusBtn
	local fDlg = dynamic:Dialog({ Title = "FocusDlg", Content = "Trap check", Primary = { Title = "OK" } })
	assert(objects.Backdrop.Selectable == false and objects.Flyout.Selectable == false)
	assert(services.GuiService.SelectedObject == objects.OK)
	services.GuiService.SelectedObject = focusBtn
	services.GuiService.Changed.fire()
	assert(services.GuiService.SelectedObject == objects.OK)
	fDlg:Destroy()
	assert(services.GuiService.SelectedObject == focusBtn and services.GuiService.Changed.empty())
	services.GuiService.SelectedObject = nil
	fBtn:Destroy()
	dynamic:SetTheme("Light")

	-- P4 touch-only mode bumps targets to 40 px, adds narrow row headroom, and skips hover tooltips.
	local origTouch, origMouse = input.TouchEnabled, input.MouseEnabled
	input.TouchEnabled, input.MouseEnabled = true, false
	assert(core.UI.isTouchOnly())
	local touchWin = Window.new({ Parent = {}, Title = "TouchWin", Scale = 1 })
	assert(objects.Minimize.Size.Y.Offset >= 40 and objects.Close.Size.Y.Offset >= 40)
	local touchSec = touchWin:AddTab({ Title = "TouchTab" }):AddSection()
	local prevTip = objects.HoverTooltip
	objects.HoverTooltip = nil
	touchSec:AddButton({ Title = "TapMe", Label = "TouchAction" })
	assert(objects.TapMe.Size.Y.Offset == 40)
	assert(objects.HoverTooltip == nil)
	objects.TouchAction.AbsoluteSize = rb.Vector2.new(260, 78)
	objects.TouchAction.Changed.fire()
	assert(objects.TouchAction.Size.Y.Offset == 84)
	touchWin:Destroy()
	objects.HoverTooltip = prevTip
	input.TouchEnabled, input.MouseEnabled = origTouch, origMouse

	-- Dropdown:SetValues / GetValues (single and multi).
	local ddPick: any = "keep"
	local ddSingle = group:AddDropdown({
		Title = "DynamicSingle",
		Values = { "One", "Two" },
		Default = "Two",
		Callback = function(v)
			ddPick = v
		end,
	})
	assert(ddSingle:GetValue() == "Two" and #ddSingle:GetValues() == 2)
	ddSingle:SetValues({ "Two", "Three" })
	assert(ddSingle:GetValue() == "Two" and ddPick == "keep")
	ddSingle:SetValues({ "Four", "Five" })
	assert(ddSingle:GetValue() == nil and ddPick == nil)
	ddSingle:SetValues({ "Six" }, false)
	assert(ddSingle:GetValue() == nil and ddSingle:GetValues()[1] == "Six")
	ddSingle:Destroy()

	local ddMulti = group:AddDropdown({
		Title = "DynamicMulti",
		Values = { "A", "B", "C" },
		Multi = true,
		Default = { "A", "C" },
	})
	ddMulti:SetValues({ "B", "C", "D" })
	assert(table.concat(ddMulti:GetValue(), ",") == "C")
	ddMulti:SetValues({ "X", "Y" }, false)
	assert(#ddMulti:GetValue() == 0)
	ddMulti:Destroy()

	-- Row-level SetVisible / IsVisible updates dividers like WinUI SettingsCard collapse.
	local visSec = dynamic:AddTab({ Title = "VisibilityTab" }):AddSection({ Layout = "Group" })
	local r1 = visSec:AddToggle({ Title = "RowOne" })
	local d1 = objects.Divider
	local r2 = visSec:AddToggle({ Title = "RowTwo" })
	local d2 = objects.Divider
	assert(r1:IsVisible() and r2:IsVisible() and not d1.Visible and d2.Visible)
	r1:SetVisible(false)
	assert(not r1:IsVisible() and not d2.Visible)
	r1:SetVisible(true)
	assert(r1:IsVisible() and d2.Visible)

	-- AddDivider & Paragraph RichText / Alignment.
	local divRule = visSec:AddDivider()
	assert(objects.RuleLine ~= nil)
	divRule:Destroy()
	local divSub = visSec:AddDivider({ Title = "Subgroup", RichText = true, Alignment = "Center" })
	assert(
		objects.DividerTitle.RichText == true and objects.DividerTitle.TextXAlignment == rb.Enum.TextXAlignment.Center
	)
	divSub:SetTitle("Updated")
	assert(objects.DividerTitle.Text == "Updated")
	local richPara = visSec:AddParagraph({
		Title = "<b>Bold</b>",
		Description = "<i>Note</i>",
		RichText = true,
		Alignment = "Right",
	})
	assert(richPara:IsVisible())
	richPara:Destroy()

	-- Window:SelectTab(index | title | handle) and GetSelectedTab.
	assert(dynamic:SelectTab(1) and dynamic:GetSelectedTab() ~= nil)
	assert(dynamic:SelectTab("VisibilityTab"))
	local visTab = dynamic:GetSelectedTab()
	assert(visTab ~= nil and visTab.Content.Name == "VisibilityTab")
	assert(not dynamic:SelectTab("MissingTab") and not dynamic:SelectTab(999))
	assert(dynamic:SelectTab(visTab :: any))

	-- Icon aliases and built-in vector glyphs.
	for _, iconName in { "user", "earth", "world", "bug", "sword", "wind" } do
		assert(core.UI.isGlyphName(iconName), "Expected glyph/alias: " .. iconName)
	end

	-- Section Description renders muted wrapped caption above the card.
	local descSec = dynamic:AddTab({ Title = "DescTab" }):AddSection({ Title = "Group", Description = "Muted caption" })
	assert(objects.SectionDescription ~= nil and objects.SectionDescription.Text == "Muted caption")

	-- RangeSlider dynamically widens RangeValue to prevent truncation.
	local charge = descSec:AddRangeSlider({
		Title = "Charge",
		Min = 0,
		Max = 1000,
		DefaultLow = 1000,
		DefaultHigh = 1000,
		Rounding = 1,
	})
	assert(objects.RangeLow.Text == "1000.0" and objects.RangeHigh.Text == "1000.0")
	local dragWidth = objects.RangeDrag.Size.X.Offset
	charge:SetValue(0, 1)
	assert(objects.RangeDrag.Size.X.Offset == dragWidth)
	assert(objects.RangeValue.Size.X.Offset >= 86)
	objects.RangeSlider.Size = rb.UDim2.fromOffset(150, 34)
	objects.RangeSlider.Changed.fire()
	assert(objects.RangeValue.Size.X.Scale == 1 and objects.RangeDrag.Position.Y.Offset == 14)
	objects.RangeHigh.Text = "5.68"
	objects.RangeHigh.FocusLost.fire(true)
	assert(objects.RangeHigh.Text == "5.7")
	objects.RangeLow.Text = "12"
	objects.RangeLow.FocusLost.fire()
	local lo, hi = charge:GetValue()
	assert(lo == 5.7 and hi == 5.7)
	objects.RangeHigh.Text = "-3"
	objects.RangeHigh.FocusLost.fire()
	assert(objects.RangeHigh.Text == "5.7")

	do
		local calls = 0
		local gain = descSec:AddSlider({
			Title = "Typed gain",
			Min = -5,
			Max = 5,
			Rounding = 2,
			Callback = function()
				calls += 1
			end,
		})
		local box = objects.SliderNumber
		box.Focused.fire()
		assert(box.SelectionStart == 1 and box.CursorPosition == #box.Text + 1)
		box.Text = "-2.346"
		box.FocusLost.fire(true)
		assert(gain:GetValue() == -2.35 and box.Text == "-2.35" and calls == 1)
		for _, bad in { "", "-", "foo", "1e999" } do
			box.Text = bad
			box.FocusLost.fire()
			assert(box.Text == "-2.35" and calls == 1)
		end
		box.Text = "3"
		box.FocusLost.fire(false, { KeyCode = rb.Enum.KeyCode.Escape })
		assert(box.Text == "-2.35" and calls == 1)
		box.Text = "999"
		box.FocusLost.fire()
		assert(box.Text == "5.00" and calls == 2)
	end
	do
		local calls = 0
		local editor = descSec:AddJsonEditor({
			Title = "JSON",
			Callback = function()
				calls += 1
			end,
		})
		local raw = [[{"z":[null,{},[],false,9.1e-2],"a":"\"\\\u1234","id":9007199254740993}]]
		objects.JsonApply.Changed.fire()
		assert(objects.JsonApply.BackgroundColor3 == core.Theme.Light.AccentFillDisabled)
		assert(objects.JsonApply.TextColor3 == core.Theme.Light.TextOnAccentDisabled)
		editor:SetDraft(raw)
		objects.JsonApply.Changed.fire()
		assert(editor:Validate() and editor:GetValue() == "{}")
		assert(objects.JsonApply.BackgroundColor3 == core.Theme.Light.AccentFillDefault)
		objects.JsonFormat.Activated.fire()
		local formatted = editor:GetDraft()
		assert(formatted:find("\n") and formatted:gsub("%s", "") == raw)
		objects.JsonApply.Activated.fire()
		assert(editor:GetValue() == formatted and calls == 1)
		for _, bad in { "", "[1,]", "01", "1.", "1e", '{"x":}', '"\\q"', "true false", "{x:1}", "[[", "NaN" } do
			editor:SetDraft(bad)
			assert(not editor:Validate() and not editor:Format() and not editor:Apply())
			assert(not editor:SetValue(bad) and editor:GetValue() == formatted and calls == 1)
		end
		editor:SetDraft("{\n  bad}")
		assert(objects.JsonStatus.Text:find("Line 2, column 3"))
		objects.JsonRevert.Activated.fire()
		assert(editor:GetDraft() == formatted and calls == 1)
		assert(editor:SetValue("null") and calls == 2)
		-- Long multiline JSON expands CanvasSize explicitly and scrolls to keep the caret visible.
		objects.JsonScroll.AbsoluteSize = rb.Vector2.new(400, 154)
		local many = {}
		for i = 1, 30 do
			table.insert(many, string.format('  "k%d": %d', i, i))
		end
		local longJson = "{\n" .. table.concat(many, ",\n") .. "\n}"
		editor:SetDraft(longJson)
		assert(objects.JsonScroll.CanvasSize.Y.Offset > 154 and objects.JsonScroll.CanvasPosition.Y == 0)
		objects.Input.Focused.fire()
		objects.Input.CursorPosition = #longJson + 1
		objects.Input.Changed.fire()
		assert(objects.JsonScroll.CanvasPosition.Y > 0)
		objects.Input.FocusLost.fire()
		editor:Destroy()
	end

	-- Multi-select Dropdown falls back to "<N> selected" when text overflows button width.
	local narrowDd = descSec:AddDropdown({
		Title = "Flags",
		Values = { "Alpha", "Beta", "Gamma" },
		Default = { "Alpha", "Beta" },
		Multi = true,
	})
	objects.Choose.Size = rb.UDim2.fromOffset(100, 34)
	objects.Choose.Changed.fire()
	assert(objects.Choose.Text == "2 selected", "Got: " .. tostring(objects.Choose.Text))
	assert(#narrowDd:GetValue() == 2)
	objects.Choose.Size = rb.UDim2.fromOffset(220, 34)
	objects.Choose.Changed.fire()
	assert(objects.Choose.Text == "Alpha, Beta")
	narrowDd:Destroy()

	-- Long row title wraps and grows row height instead of clipping.
	descSec:AddSlider({ Title = "Two lines", Min = 0, Max = 10, Default = 5 })
	assert(objects["Two lines"].Size.Y.Offset >= 66)

	local wideWin = Window.new({ Parent = {}, Title = "Columns", Scale = 1 })
	local page = wideWin:AddTab({ Title = "Adaptive", Columns = 2 })
	local function resize(width: number)
		wideWin.Content.AbsoluteSize = rb.Vector2.new(width, 500)
		wideWin.Content.Changed.fire()
	end
	resize(864)
	page:AddSection()
	local first = objects.Section
	local secondHandle = page:AddSection()
	local second = objects.Section
	assert(first.Parent == objects.Column1 and second.Parent == objects.Column2)
	resize(863)
	assert(not objects.Column2.Visible and second.Parent == first.Parent and first.LayoutOrder < second.LayoutOrder)
	resize(864)
	assert(objects.Column2.Visible and second.Parent == objects.Column2)
	secondHandle:Destroy()
	resize(600)
	assert(second.Parent == objects.Column2, "Destroyed sections must stop responding to layout changes")
	wideWin:Destroy()
end
-- Grouped navigation and the title bar search.
do
	local queries: { string } = {}
	local nav = Window.new({
		Parent = {},
		Title = "Grouped",
		Scale = 1,
		Search = {
			Suggestions = { "Audio" },
			QuerySubmitted = function(text: string)
				table.insert(queries, text)
			end,
		},
	})
	nav:AddHeader("Workspace")
	local headerRow = objects.NavigationHeader
	local home = nav:AddTab({ Title = "Home", Icon = "home" })
	nav:AddSeparator()
	local group = nav:AddGroup({ Title = "Controls", Icon = "grid" })
	local groupButton, chevron = objects.Controls, objects.Chevron
	local buttons = group:AddTab({ Title = "Buttons", Icon = "add" })
	local buttonsButton = objects.Buttons
	local text = group:AddTab({ Title = "Text fields" })
	local textButton = objects["Text fields"]
	assert(home:IsSelected() and not group:IsExpanded())
	assert(not buttonsButton.Visible and not textButton.Visible and chevron.Visible)
	assert(headerRow.LayoutOrder < groupButton.LayoutOrder and buttonsButton.LayoutOrder < textButton.LayoutOrder)
	groupButton.Activated.fire()
	assert(group:IsExpanded() and buttonsButton.Visible and buttonsButton.Size.Y.Offset == 36)
	assert(home:IsSelected(), "Opening a group must not change pages")
	buttonsButton.Activated.fire()
	assert(buttons:IsSelected())
	-- Closing the group hands the selection highlight to its header.
	groupButton.Activated.fire()
	assert(not buttonsButton.Visible and groupButton.BackgroundTransparency < 1)
	home:Select()
	assert(groupButton.BackgroundTransparency == 1)
	assert(nav:SelectTab("Text fields") and group:IsExpanded() and textButton.Visible)
	-- An icon rail drops headers and offers the group's pages in a menu.
	nav.Navigation.AbsoluteSize = rb.Vector2.new(48, 500)
	nav.Navigation.Changed.fire()
	assert(not headerRow.Visible and not textButton.Visible and not chevron.Visible)
	groupButton.Activated.fire()
	assert(group:IsExpanded() and objects.Flyout and not objects.Flyout.disposed)
	objects.Buttons.Activated.fire()
	assert(buttons:IsSelected())
	nav.Navigation.AbsoluteSize = rb.Vector2.new(232, 500)
	nav.Navigation.Changed.fire()
	assert(headerRow.Visible and buttonsButton.Visible)

	local box = objects.Input
	local focused = false
	box.IsFocused = function()
		return focused
	end
	local function typeQuery(value: string)
		focused = true
		box.Focused.fire()
		box.Text = value
		box.Changed.fire()
	end
	local function submit()
		focused = false
		box.FocusLost.fire(true)
	end
	typeQuery("text")
	submit()
	assert(text:IsSelected() and queries[1] == "text")
	typeQuery("zzz")
	assert(objects.NoResults and not objects.NoResults.disposed)
	submit()
	assert(text:IsSelected() and queries[2] == "zzz")
	typeQuery("o")
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Down })
	submit()
	assert(home:IsSelected() and queries[3] == "Home", "Enter picks the highlighted suggestion")
	typeQuery("audio")
	submit()
	assert(home:IsSelected() and queries[4] == "audio", "An exact custom suggestion keeps the page")
	assert(objects.Field.Visible and not objects.TitleSearchButton.Visible)

	heldKeys[rb.Enum.KeyCode.LeftControl] = true
	local captured = false
	box.CaptureFocus = function()
		captured = true
	end
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.F }, false)
	heldKeys[rb.Enum.KeyCode.LeftControl] = nil
	assert(captured)

	group:Destroy()
	assert(groupButton.disposed and textButton.disposed and home:IsSelected())
	assert(not nav:SelectTab("Buttons"))
	-- Removing a group, header and separator releases everything they made.
	local base, links = liveObjects, liveConnections
	local extraHeader, extraRule = nav:AddHeader("Extra"), nav:AddSeparator()
	local extra = nav:AddGroup({ Title = "Temporary", Expanded = true })
	extra:AddTab({ Title = "Scratch" }):Select()
	extra:Destroy()
	extra:Destroy()
	extraHeader:Destroy()
	extraRule:Destroy()
	assert(home:IsSelected())
	assert(liveObjects == base and liveConnections == links, `Leaked {liveObjects - base}, {liveConnections - links}`)
	nav:Destroy()

	-- A phone-width title bar swaps the box for a button.
	local narrow =
		Window.new({ Parent = {}, Title = "Narrow", Scale = 1, Size = rb.Vector2.new(340, 480), Search = true })
	assert(objects.TitleSearchButton.Visible and not objects.Field.Visible)
	objects.TitleSearchButton.Activated.fire()
	assert(objects.Field.Visible and not objects.DragRegion.Visible)
	narrow:Destroy()

	local across = Window.new({ Parent = {}, Title = "Across", NavigationMode = "Top" })
	across:AddHeader("Hidden")
	assert(not objects.NavigationHeader.Visible)
	across:AddTab({ Title = "Start" })
	local folder = across:AddGroup({ Title = "Folder" })
	local inside = folder:AddTab({ Title = "Inside" })
	local insideButton = objects.Inside
	assert(not insideButton.Visible)
	objects.Folder.Activated.fire()
	objects.Inside.Activated.fire()
	assert(inside:IsSelected() and not insideButton.Visible)
	across:Destroy()
end
-- Back history, the close button on dialogs and custom flyouts.
do
	local win = Window.new({ Parent = {}, Title = "History", Scale = 1, BackButton = true, Search = true })
	local back = objects.NavigateBack
	local one = win:AddTab({ Title = "First" })
	local two = win:AddTab({ Title = "Second" })
	local three = win:AddTab({ Title = "Third" })
	assert(not win:CanGoBack() and back.Interactable == false and not win:GoBack())
	assert(objects.DragRegion.Position.X.Offset == 88 and objects.ToggleNavigation.Position.X.Offset == 44)
	two:Select()
	three:Select()
	assert(win:CanGoBack() and back.Interactable)
	back.Activated.fire()
	assert(two:IsSelected())
	heldKeys[rb.Enum.KeyCode.LeftAlt] = true
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Left }, false)
	heldKeys[rb.Enum.KeyCode.LeftAlt] = nil
	assert(one:IsSelected() and not win:CanGoBack())
	-- Destroyed pages drop out, including ones that would repeat the current page.
	two:Select()
	one:Select()
	two:Destroy()
	assert(one:IsSelected() and not win:CanGoBack())
	three:Select()
	one:Destroy()
	assert(three:IsSelected() and not win:CanGoBack())

	local ran: { string } = {}
	local function action(title: string)
		return {
			Title = title,
			Callback = function()
				table.insert(ran, title)
			end,
		}
	end
	local config = {
		Title = "Save?",
		Content = "Three buttons",
		Primary = action("Keep"),
		Secondary = action("Discard"),
		Close = action("Later"),
		Default = "Close",
	}
	win:Dialog(config)
	assert(objects.Later.Position.X.Scale > objects.Discard.Position.X.Scale)
	objects.Later.Activated.fire()
	win:Dialog(config)
	services.GuiService.SelectedObject = nil
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Return }, false)
	win:Dialog(config)
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Escape }, false)
	assert(table.concat(ran, ",") == "Later,Later,Later", table.concat(ran, ","))

	local built: any, close: any = nil, nil
	win:Flyout({
		Anchor = objects.NavigateBack,
		Build = function(content, dismiss)
			built, close = content, dismiss
		end,
	})
	local flyout = objects.Flyout
	assert(built and not flyout.disposed)
	close()
	assert(flyout.disposed)
	assert(not pcall(function()
		win:Flyout({
			Anchor = objects.NavigateBack,
			Build = function()
				error("broken")
			end,
		})
	end) and objects.Flyout.disposed)
	win:Destroy()
end
-- Dragging columns, rows and tiles into a new order.
do
	local win = Window.new({ Parent = {}, Title = "Order", Scale = 1 })
	local section = win:AddTab({ Title = "Data" }):AddSection()
	local function mouse(x: number, y: number)
		return pointer(kinds.MouseButton1, x, y)
	end
	local function drag(target: any, fromX: number, fromY: number, toX: number, toY: number)
		target.InputBegan.fire(mouse(fromX, fromY))
		input.InputChanged.fire(pointer(kinds.MouseMovement, toX, toY))
		input.InputEnded.fire(mouse(toX, toY))
	end

	local changes: { string } = {}
	local grid = section:AddDataGrid({
		Columns = {
			{ Id = "a", Header = "A", Width = 100 },
			{ Id = "b", Header = "B", Width = 100 },
			{ Id = "c", Header = "C", Width = 100 },
		},
		Items = { { a = 1, b = 2, c = 3 } },
		ColumnsReordered = function(ids)
			table.insert(changes, table.concat(ids, ","))
		end,
	})
	local function order()
		return table.concat(grid:GetColumnOrder(), ",")
	end
	local first, second = objects.Header_a, objects.Header_b
	grid:SetSelected({ 1 })
	-- A short wobble is still a click, and a click still sorts.
	drag(second, 150, 10, 153, 10)
	assert(order() == "a,b,c" and not objects.DragGhost)
	second.Activated.fire(mouse(153, 10))
	assert(grid:GetSort() == "b")
	grid:SetSort("b", "None")
	second.InputBegan.fire(mouse(150, 10))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 10, 10))
	local ghost = objects.DragGhost
	assert(ghost and not ghost.disposed and objects.DropLine.Visible)
	input.InputEnded.fire(mouse(10, 10))
	assert(ghost.disposed and order() == "b,a,c" and changes[1] == "b,a,c")
	assert(second.Position.X.Offset == 0 and first.Position.X.Offset == 100)
	assert(grid:CopySelection() == "2\t1\t3", "Copy follows the columns as shown")
	second.Activated.fire(mouse(10, 10))
	assert(grid:GetSort() == nil, "The click that ends a drag does not sort")
	second.Activated.fire()
	assert(grid:GetSort() == "b")
	-- Past every middle goes to the end, and Escape leaves things alone.
	drag(second, 10, 10, 900, 10)
	assert(order() == "a,c,b")
	second.InputBegan.fire(mouse(250, 10))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 10, 10))
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Escape, UserInputType = kinds.Keyboard })
	input.InputEnded.fire(mouse(10, 10))
	assert(order() == "a,c,b" and #changes == 2)
	grid:SetColumnOrder({ "c", "unknown", "a" })
	assert(order() == "c,a,b")

	local pinned = section:AddDataGrid({
		FrozenColumns = 1,
		Columns = {
			{ Id = "key", Header = "Key", Width = 100 },
			{ Id = "left", Header = "Left", Width = 100 },
			{ Id = "right", Header = "Right", Width = 100 },
			{ Id = "fixed", Header = "Fixed", Width = 100, Reorderable = false },
		},
		Items = {},
	})
	drag(objects.Header_right, 250, 10, 0, 10)
	assert(table.concat(pinned:GetColumnOrder(), ",") == "key,right,left,fixed", "Frozen columns stay first")
	drag(objects.Header_key, 50, 10, 900, 10)
	drag(objects.Header_fixed, 350, 10, 0, 10)
	assert(table.concat(pinned:GetColumnOrder(), ",") == "key,right,left,fixed")
	-- After a drag, a click on a column that cannot move still sorts.
	drag(objects.Header_left, 250, 10, 120, 10)
	input.InputBegan.fire(mouse(350, 10))
	objects.Header_fixed.Activated.fire(mouse(350, 10))
	assert(pinned:GetSort() == "fixed")
	pinned:SetColumnOrder({ "left", "key" })
	assert(table.concat(pinned:GetColumnOrder(), ",") == "key,left,right,fixed")
	-- The header menu offers the same moves without dragging.
	objects.Header_left.InputBegan.fire(pointer(kinds.MouseButton2, 120, 10))
	assert(objects["Move left"].Interactable == false)
	objects["Move right"].Activated.fire()
	assert(table.concat(pinned:GetColumnOrder(), ",") == "key,right,left,fixed")

	-- A short list reorders its rows in place.
	local moved: { string } = {}
	local list = section:AddListView({
		Items = { { Title = "Ant" }, { Title = "Bee" }, { Title = "Cat" } },
		CanReorder = true,
		Reordered = function(ids, id)
			table.insert(moved, id .. ":" .. table.concat(ids, ","))
		end,
	})
	local rows = { objects.Item_Ant, objects.Item_Bee, objects.Item_Cat }
	for i, row in rows do
		row.AbsoluteSize = rb.Vector2.new(300, 40)
		row.AbsolutePosition = rb.Vector2.new(0, (i - 1) * 40)
	end
	drag(rows[1], 10, 10, 10, 110)
	assert(table.concat(list:GetOrder(), ",") == "Bee,Cat,Ant" and moved[1] == "Ant:Bee,Cat,Ant")
	assert(rows[1].LayoutOrder == 3 and rows[2].LayoutOrder == 1)
	rows[1].Activated.fire(mouse(10, 110))
	assert(list:GetSelected() == nil, "The click that ends a drag does not select")
	rows[2].InputBegan.fire(mouse(10, 50))
	input.InputEnded.fire(mouse(10, 50))
	rows[2].Activated.fire(mouse(10, 50))
	assert(list:GetSelected() == "Bee")

	-- A finger that moves at once is scrolling; one that rests first drags.
	local function touch(x: number, y: number)
		return pointer(kinds.Touch, x, y)
	end
	local finger = touch(10, 10)
	rows[1].InputBegan.fire(finger)
	finger.Position = rb.Vector3.new(10, 110, 0)
	input.InputChanged.fire(finger)
	input.InputEnded.fire(finger)
	assert(#moved == 1)
	finger = touch(10, 90)
	rows[1].InputBegan.fire(finger)
	for timer in table.clone(timers) do
		if timer.seconds == 0.4 then
			timers[timer] = nil
			timer.run()
		end
	end
	finger.Position = rb.Vector3.new(10, 5, 0)
	input.InputChanged.fire(finger)
	input.InputEnded.fire(finger)
	assert(table.concat(list:GetOrder(), ",") == "Ant,Bee,Cat", table.concat(list:GetOrder(), ","))

	-- Alt+Shift+arrows do the same from the keyboard.
	heldKeys[rb.Enum.KeyCode.LeftAlt], heldKeys[rb.Enum.KeyCode.LeftShift] = true, true
	services.GuiService.SelectedObject = rows[3]
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Up })
	assert(table.concat(list:GetOrder(), ",") == "Ant,Cat,Bee" and services.GuiService.SelectedObject == rows[3])
	heldKeys[rb.Enum.KeyCode.LeftAlt], heldKeys[rb.Enum.KeyCode.LeftShift] = nil, nil
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Up })
	assert(#moved == 3)
	-- The row is noted as the modifiers go down, in case Roblox moves the focus first.
	services.GuiService.SelectedObject = rows[2]
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.LeftAlt })
	heldKeys[rb.Enum.KeyCode.LeftAlt], heldKeys[rb.Enum.KeyCode.LeftShift] = true, true
	services.GuiService.SelectedObject = rows[1]
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Down })
	assert(table.concat(list:GetOrder(), ",") == "Ant,Cat,Bee" and moved[4] == nil, "Bee is already last")
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Up })
	assert(table.concat(list:GetOrder(), ",") == "Ant,Bee,Cat" and services.GuiService.SelectedObject == rows[2])
	heldKeys[rb.Enum.KeyCode.LeftAlt], heldKeys[rb.Enum.KeyCode.LeftShift] = nil, nil
	services.GuiService.SelectedObject = nil
	list:SetItems({ { Title = "Dog" } })
	assert(table.concat(list:GetOrder(), ",") == "Dog")

	-- Virtual rows are recycled, so the position comes from the scroll offset.
	local many = {}
	for i = 1, 100 do
		many[i] = { Title = "Row" .. i }
	end
	local long = section:AddListView({ Items = many, Height = 200, CanReorder = true })
	local view = objects.Viewport
	view.AbsoluteSize = rb.Vector2.new(300, 200)
	drag(objects.Item_Row1, 10, 10, 10, 130)
	local ids = long:GetOrder()
	assert(ids[1] == "Row2" and ids[3] == "Row1", ids[1] .. "," .. ids[3])
	-- Resting near the bottom edge scrolls the list.
	objects.Item_Row2.InputBegan.fire(mouse(10, 10))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 10, 195))
	assert(view.ScrollingEnabled == false)
	for timer in table.clone(timers) do
		if timer.seconds == 0.03 then
			timers[timer] = nil
			timer.run()
		end
	end
	assert(view.CanvasPosition.Y == 10, tostring(view.CanvasPosition.Y))
	input.InputEnded.fire(mouse(10, 195))
	assert(view.ScrollingEnabled ~= false and long:GetOrder()[5] == "Row2")
	for timer in timers do
		assert(timer.seconds ~= 0.03, "The scroll timer stops with the drag")
	end

	local picked: { string } = {}
	local tiles = section:AddGridView({
		Title = "Tiles",
		CanReorder = true,
		Items = { { Id = "one", Title = "One" }, { Id = "two", Title = "Two" }, { Id = "three", Title = "Three" } },
		Reordered = function(order_)
			table.insert(picked, table.concat(order_, ","))
		end,
	})
	local boxes = { objects.Tile_one, objects.Tile_two, objects.Tile_three }
	for i, box in boxes do
		box.AbsoluteSize = rb.Vector2.new(100, 76)
		box.AbsolutePosition = rb.Vector2.new((i - 1) * 110, 0)
	end
	drag(boxes[1], 10, 10, 300, 10)
	assert(table.concat(tiles:GetOrder(), ",") == "two,three,one" and picked[1] == "two,three,one")
	assert(tiles:GetValue() == "one", "The selection follows its tile")
	boxes[1].Activated.fire(mouse(300, 10))
	heldKeys[rb.Enum.KeyCode.LeftAlt], heldKeys[rb.Enum.KeyCode.LeftShift] = true, true
	services.GuiService.SelectedObject = boxes[1]
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Left })
	assert(table.concat(tiles:GetOrder(), ",") == "two,one,three")
	heldKeys[rb.Enum.KeyCode.LeftAlt], heldKeys[rb.Enum.KeyCode.LeftShift] = nil, nil
	services.GuiService.SelectedObject = nil
	-- Destroying mid-drag leaves nothing behind.
	boxes[2].InputBegan.fire(mouse(10, 10))
	input.InputChanged.fire(pointer(kinds.MouseMovement, 200, 10))
	local floating = objects.DragGhost
	win:Destroy()
	assert(floating.disposed)
end
-- A dropdown that can be typed into.
do
	local win = Window.new({ Parent = {}, Title = "Edit", Scale = 1 })
	local values: { string } = {}
	local drop = win:AddTab({ Title = "Form" }):AddSection():AddDropdown({
		Title = "Font",
		Values = { "Arial", "Gotham", "Roboto" },
		Default = "Arial",
		Editable = true,
		Callback = function(value)
			table.insert(values, value)
		end,
	})
	local box = objects.Input
	local focused = false
	box.IsFocused = function()
		return focused
	end
	assert(box.Text == "Arial" and drop:GetValue() == "Arial")
	local function typeText(value: string)
		focused = true
		box.Focused.fire()
		box.Text = value
		box.Changed.fire()
	end
	local function blur(enter: boolean)
		focused = false
		box.FocusLost.fire(enter)
		for timer in table.clone(timers) do
			if timer.seconds == 0.15 then
				timers[timer] = nil
				timer.run()
			end
		end
	end
	focused = true
	box.Focused.fire()
	assert(not objects.SuggestOverlay.Visible, "Opening the field does not list anything yet")
	typeText("gotham")
	assert(objects.SuggestOverlay.Visible and objects.Suggest_Gotham)
	blur(true)
	assert(drop:GetValue() == "Gotham" and box.Text == "Gotham" and values[1] == "Gotham")
	typeText("Comic")
	blur(false)
	assert(drop:GetValue() == "Comic" and values[2] == "Comic", "Text that matches nothing is kept")
	typeText("   ")
	blur(true)
	assert(drop:GetValue() == "Comic" and box.Text == "Comic" and #values == 2)
	drop:SetValue("Roboto")
	assert(box.Text == "Roboto")
	typeText("o")
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Down })
	blur(true)
	assert(drop:GetValue() == "Gotham", drop:GetValue())
	-- The chevron still opens the whole list.
	objects.Choose.Activated.fire()
	objects.Arial.Activated.fire()
	assert(drop:GetValue() == "Arial" and box.Text == "Arial")
	win:Destroy()
end
-- Shortcuts that work anywhere in the window.
do
	local keyBaseline = input.InputBegan.count()
	local win = Window.new({ Parent = {}, Title = "Keys", Scale = 1 })
	local ran: { string } = {}
	local function record(name: string)
		return function()
			table.insert(ran, name)
		end
	end
	local function press(key: string, processed: boolean?)
		input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode[key], UserInputType = kinds.Keyboard }, processed == true)
	end
	local first = win:AddTab({ Title = "Editor" })
	local other = win:AddTab({ Title = "Other" })
	local commands = first:AddSection():AddCommandBar({
		Primary = { { Id = "save", Title = "Save", Accelerator = "Ctrl+S", Callback = record("save") } },
	})
	first:AddSection():AddMenuBar({
		Menus = { { Title = "File", Items = { { Title = "New", Accelerator = "Ctrl+N", Callback = record("new") } } } },
	})
	local global = win:AddAccelerator("Ctrl+1", record("one"))
	-- Shorthand names work, and text that is not a chord never runs.
	win:AddAccelerator("Shift + PgDn", record("page")):Destroy()
	win:AddAccelerator("Swipe left", record("never")):Destroy()
	assert(core.Shortcuts.matches("Del", rb.Enum.KeyCode.Delete) and not core.Shortcuts.matches("Swipe left", rb.Enum.KeyCode.Left))
	heldKeys[rb.Enum.KeyCode.LeftControl] = true
	press("S")
	press("N")
	press("One")
	assert(table.concat(ran, ",") == "save,new,one", table.concat(ran, ","))
	commands:SetEnabled("save", false)
	press("S")
	press("N", true)
	focusedTextBox = {}
	press("N")
	focusedTextBox = nil
	assert(#ran == 3)
	commands:SetEnabled("save", true)
	-- A control on a hidden page keeps its shortcut to itself.
	other:Select()
	press("S")
	press("N")
	press("One")
	assert(#ran == 4 and ran[4] == "one")
	first:Select()
	-- An open menu runs its own key once.
	objects.Menu_File.Activated.fire()
	press("N")
	assert(#ran == 5 and ran[5] == "new", table.concat(ran, ","))
	global:Destroy()
	press("One")
	assert(#ran == 5)
	heldKeys[rb.Enum.KeyCode.LeftControl] = nil
	win:Destroy()
	assert(input.InputBegan.count() == keyBaseline, "Window shortcuts leak a listener")
end
-- Groups inside groups, and groups that are pages.
do
	local nav = Window.new({ Parent = {}, Title = "Nested", Scale = 1 })
	local home = nav:AddTab({ Title = "Home", Icon = "home" })
	local outer = nav:AddGroup({ Title = "Outer", Icon = "grid" })
	local outerButton = objects.Outer
	local alpha = outer:AddTab({ Title = "Alpha" })
	local alphaButton = objects.Alpha
	local hub = outer:AddGroup({ Title = "Hub", Icon = "folder", Page = true })
	local hubButton, hubToggle, hubButtonFound = nil :: any, objects.ChevronToggle, hub.Page
	for _, made in registry do
		if made.Name == "Hub" and made.Activated and made.Parent == objects.TabList then
			hubButton = made
		end
	end
	assert(hubButton and hubButtonFound and not hubToggle.Visible, "An empty page group has nothing to open")
	local leaf = hub:AddTab({ Title = "Leaf" })
	local leafButton = objects.Leaf
	local tail = nav:AddTab({ Title = "Tail" })
	assert(home:IsSelected())
	assert(outerButton.LayoutOrder < alphaButton.LayoutOrder and alphaButton.LayoutOrder < hubButton.LayoutOrder)
	assert(hubButton.LayoutOrder < leafButton.LayoutOrder and leafButton.LayoutOrder < objects.Tail.LayoutOrder)
	assert(not alphaButton.Visible and not hubButton.Visible and not leafButton.Visible)
	outerButton.Activated.fire()
	assert(hubButton.Visible and not leafButton.Visible and hubToggle.Visible)
	-- The first click on a page group shows its page and opens it.
	hubButton.Activated.fire()
	assert(hub.Page and hub.Page:IsSelected() and hub:IsExpanded() and leafButton.Visible)
	hubButton.Activated.fire()
	assert(not hub:IsExpanded() and not leafButton.Visible and hub.Page:IsSelected())
	hubToggle.Activated.fire()
	assert(hub:IsExpanded() and leafButton.Visible)
	-- Closing an outer group hides everything under it and takes the highlight.
	leaf:Select()
	outerButton.Activated.fire()
	assert(not hubButton.Visible and not leafButton.Visible and outerButton.BackgroundTransparency < 1)
	home:Select()
	outer:SetExpanded(false)
	hub:SetExpanded(false)
	assert(nav:SelectTab("Leaf") and outer:IsExpanded() and hub:IsExpanded() and leafButton.Visible)
	assert(nav:SelectTab("Hub") and hub.Page:IsSelected())
	-- The icon rail offers the whole tree as a menu.
	nav.Navigation.AbsoluteSize = rb.Vector2.new(48, 500)
	nav.Navigation.Changed.fire()
	outerButton.Activated.fire()
	assert(objects.Flyout and not objects.Flyout.disposed)
	objects.Alpha.Activated.fire()
	assert(alpha:IsSelected())
	nav.Navigation.AbsoluteSize = rb.Vector2.new(232, 500)
	nav.Navigation.Changed.fire()
	leaf:Select()
	outer:Destroy()
	assert(outerButton.disposed and hubButton.disposed and leafButton.disposed)
	assert(home:IsSelected() or tail:IsSelected())
	assert(not nav:SelectTab("Leaf") and not nav:SelectTab("Hub"))
	local base, links = liveObjects, liveConnections
	local extra = nav:AddGroup({ Title = "Temp", Page = true, Expanded = true })
	extra:AddGroup({ Title = "Inner", Page = true }):AddTab({ Title = "Deep" }):Select()
	extra:Destroy()
	assert(liveObjects == base and liveConnections == links, `Leaked {liveObjects - base}, {liveConnections - links}`)
	nav:Destroy()

	local across = Window.new({ Parent = {}, Title = "Across", NavigationMode = "Top" })
	across:AddTab({ Title = "Start" })
	local folder = across:AddGroup({ Title = "Folder", Page = true })
	assert(folder.Page)
	local nested = folder:AddGroup({ Title = "Sub" })
	local deep = nested:AddTab({ Title = "Bottom" })
	deep:Select()
	assert(deep:IsSelected())
	across:Destroy()
end
print("Reordering, typed dropdown, shortcuts and nested navigation passed")
top:Destroy()
assert(not divider.Visible)
dynamic:Destroy()
print("Reactive lifetime and scaling tests passed")

do
	local function ratio(a, b)
		local x, y = core.Theme.luminance(a), core.Theme.luminance(b)
		return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
	end
	local fixed = { "Aquatic", "Desert", "Dusk", "Night sky" }
	assert(table.concat(core.Theme.Names, ","):find("Light,Dark,Aquatic,Desert,Dusk,Night sky,Dracula,", 1, true) == 1)
	local total = 0
	for _ in core.Theme.Palettes do
		total += 1
	end
	assert(#core.Theme.Names == total and total == 21)
	for _, name in core.Theme.Names do
		local p = core.Theme.Palettes[name]
		assert(table.isfrozen(p) and p.IsContrast == (table.find(fixed, name) ~= nil), name)
		for key, value in core.Theme.Dark do
			assert(typeof(p[key]) == typeof(value), name .. " missing " .. key)
		end
		for _, fill in { p.AccentFillDefault, p.AccentFillHover, p.AccentFillPressed } do
			assert(ratio(fill, p.TextOnAccent) >= 4.5)
		end
		for _, bg in
			{
				p.CardFillDefault,
				p.LayerFillDefault,
				p.LayerFillAlt,
				p.DialogFill,
				p.FlyoutFillDefault,
				p.ControlAlt,
				p.ControlAltHover,
				p.ControlAltPressed,
				p.ControlFillDefault,
				p.ControlFillDisabled,
				p.ControlFillHover,
				p.ControlFillPressed,
				p.ControlFillFocused,
				p.ControlSolid,
			}
		do
			local least = if p.IsContrast or name == "Light" or name == "Dark" then 7 else 6
			assert(ratio(bg, p.TextPrimary) >= least, `{name} text: {ratio(bg, p.TextPrimary)}`)
			if p.IsContrast then
				assert(ratio(bg, p.TextSecondary) >= 7)
				-- The system colors of the four themes in Windows.
				for _, key in
					{
						"StrokeDefault",
						"AccentText",
						"AccentTextHover",
						"AccentTextPressed",
						"FocusStroke",
						"AccentFillDefault",
						"StatusWarning",
						"StatusError",
						"StatusSuccess",
						"StatusInfo",
					}
				do
					assert(ratio(bg, p[key]) >= 4.5, `{name} {key}: {ratio(bg, p[key])}`)
				end
			end
		end
		if p.IsContrast then
			assert(p.FocusStroke ~= p.AccentFillDefault and p.TextDisabled ~= p.TextPrimary)
			assert(ratio(p.CardFillDefault, p.TextDisabled) >= 4.5)
			assert(ratio(p.CloseHover, p.TextOnAccent) >= 4.5 and ratio(p.ClosePressed, p.TextOnAccent) >= 4.5)
			assert(core.Theme.withAccent(p, rb.Color3.new()) == p)
			assert(ratio(p.AccentBase, core.Theme.accentInk(p.AccentBase)) >= 7)
		elseif name ~= "Light" and name ~= "Dark" then
			-- The borrowed colors read on every surface, also under Mica, Acrylic and a chosen accent.
			for _, accent in { false, rb.Color3.fromHex("E81123"), rb.Color3.fromHex("001F5C") } do
				for _, amount in { 0, 0.045, 0.12 } do
					local q = core.Theme.withMaterial(p, accent or nil, amount)
					for _, fill in { q.AccentFillDefault, q.AccentFillHover, q.AccentFillPressed } do
						assert(ratio(fill, q.TextOnAccent) >= 4.5, name)
					end
					for _, surface in
						{ "LayerFillAlt", "LayerFillDefault", "CardFillDefault", "FlyoutFillDefault", "DialogFill" }
					do
						for _, ink in
							{ "TextPrimary", "TextSecondary", "AccentText", "StatusSuccess", "StatusWarning", "StatusError" }
						do
							local value = ratio(q[surface], q[ink])
							assert(value >= 4.5, `{name} {ink} on {surface} at {amount}: {value}`)
						end
					end
				end
			end
		end
	end
end
do
	local before, links = liveObjects, liveConnections
	local gui = services.GuiService
	gui.ReducedMotionEnabled = true
	gui.PreferredTransparency = 0.5
	gui.PreferredTextSize = { Name = "Large" }
	local savedSize = services.TextService.GetTextSize
	local measurements = 0
	services.TextService.GetTextSize = function(...)
		measurements += 1
		return savedSize(...)
	end
	local changes = 0
	local win = Window.new({
		Parent = {},
		Title = "Preferences",
		Acrylic = true,
		AppearanceChanged = function(settings)
			changes += 1
			settings.Theme = "Light"
			table.clear(settings.RecentColors)
		end,
	})
	local shell = objects.Window
	local initial = win:GetAppearance()
	assert(
		initial.Theme == "Dark"
			and initial.Motion == nil
			and initial.Scale == nil
			and initial.TransparencyEffects == nil
	)
	assert(win:GetMotion() == "Reduced" and initial.Backdrop == "Acrylic" and shell.BackgroundTransparency == 0.06)
	-- The material tints every neutral surface, not only the frame behind the blur.
	local dark, tinted = core.Theme.Palettes.Dark, win:GetPalette()
	for _, key in { "LayerFillAlt", "LayerFillDefault", "CardFillDefault", "FlyoutFillDefault", "ControlFillDefault" } do
		assert(tinted[key] == dark[key]:Lerp(dark.AccentFillDefault, shell.BackgroundTransparency), key)
		for _, base in { dark, core.Theme.Palettes.Light } do
			for _, hex in { "0078D4", "C42B1C", "FFF100", "001F5C", "FFFFFF", "000000" } do
				local q = core.Theme.withMaterial(base, rb.Color3.fromHex(hex), 0.12)
				for _, ink in { "TextPrimary", "TextSecondary", "AccentText" } do
					if ink ~= "AccentText" or key ~= "ControlFillDefault" then
						assert(core.Theme.contrastRatio(q[ink], q[key]) >= 4.5, `{ink} on {key} with {hex}`)
					end
				end
			end
		end
	end
	assert(shell.BackgroundColor3 == tinted.LayerFillAlt and objects.TitleBar.BackgroundTransparency == 1)
	local sec = win:AddTab({ Title = "Options" }):AddSection()
	local painted
	local card = sec:AddSettingsCard({
		Title = "Sample card",
		Description = "Two lines",
		Icon = "color",
		Trailing = function(frame, owner, paint)
			paint(function(p)
				painted = p.TextSecondary
			end)
			owner:Add(function()
				painted = nil
			end)
		end,
	})
	local exp = sec:AddSettingsExpander({ Title = "Nested", Description = "Expand this group", Default = true })
	exp.Content:AddToggle({ Title = "Nested setting", Default = true })
	local track = objects.Switch
	assert(objects.ExpandedContent.Position.X.Offset > 0 and exp:GetValue())
	do
		-- SettingsCard is 68px tall with its text at 58. Items inside an expander are 52px and line up with it.
		local cardRow, nested = objects["Sample card"], objects["Nested setting"]
		assert(objects.ExpanderClip.Position.Y.Offset == 68 and nested.Size.Y.Offset == 52)
		-- A description that wraps makes the card taller by the extra line.
		assert(cardRow.Size.Y.Offset == 80)
		local function textLeft(row, text)
			for _, object in registry do
				if object.Parent == row and object.Text == text then
					return object.Position.X.Offset
				end
			end
			return nil
		end
		assert(textLeft(cardRow, "Sample card") == 58)
		assert(objects.ExpandedContent.Position.X.Offset + textLeft(nested, "Nested setting") == 58)
		exp.Content:AddSettingsCard({ Title = "Open more", Clickable = true })
		-- Rules and hover fills still reach both edges of the card.
		for _, name in { "Divider", "SettingsCardButton" } do
			local part = objects[name]
			assert(part.Parent == objects["Open more"] and part.Position.X.Offset == -42, name)
			assert(part.Size.X.Scale == 1 and part.Size.X.Offset == -objects.ExpandedContent.Size.X.Offset, name)
		end
		-- A narrow card gives the indent back to its controls.
		local whole = objects.ExpanderClip.Parent
		whole.AbsoluteSize = rb.Vector2.new(300, 200)
		whole.Changed.fire()
		assert(objects.ExpandedContent.Position.X.Offset == 0 and objects.Divider.Size.X.Offset == 0)
		-- Between the two layouts the items stay under the header's title and use the space on the right.
		whole.AbsoluteSize = rb.Vector2.new(400 * win:GetScale(), 200)
		whole.Changed.fire()
		assert(objects.ExpandedContent.Position.X.Offset == 42 and objects.ExpandedContent.Size.X.Offset == -42)
		assert(objects.Divider.Position.X.Offset == -42 and objects.Divider.Size.X.Offset == 42)
		whole.AbsoluteSize = rb.Vector2.new(800, 200)
		whole.Changed.fire()
		local group = win:AddTab({ Title = "Joined" }):AddSection({ Layout = "Group" })
		group:AddToggle({ Title = "Joined row", Icon = "color" })
		assert(objects["Joined row"].Size.Y.Offset == 52)
		group:AddToggle({ Title = "Joined detail", Description = "More" })
		assert(objects["Joined detail"].Size.Y.Offset == 56)
		local inner = objects.FocusInner.UIStroke
		assert(inner.Color == rb.Color3.new() and math.abs(inner.Transparency - 0.3) < 0.001)
		assert(objects.FocusVisual.Position.X.Offset == -1 and objects.FocusVisual.Size.X.Offset == 2)
	end
	objects.Expand_Nested.Activated.fire()
	assert(not exp:GetValue() and not objects.ExpanderClip.Visible)
	exp:SetValue(true)
	local picker = sec:AddThemePicker({
		Title = "Preview",
		Default = "Dark",
		Callback = function(name)
			win:SetTheme(name)
		end,
	})
	objects.Preview.AbsoluteSize = rb.Vector2.new(280, 400)
	objects.Preview.Changed.fire()
	assert(
		objects.Theme_Light.NextSelectionRight == objects.Theme_Dark
			and objects.Theme_Light.NextSelectionDown == objects.Theme_Aquatic
	)
	gui.SelectedObject = objects.Theme_Aquatic
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.Return, UserInputType = kinds.Keyboard }, false)
	assert(picker:GetValue() == "Aquatic" and win:GetTheme() == "Aquatic")
	gui.SelectedObject = objects.Theme_Dark
	input.InputBegan.fire({ KeyCode = rb.Enum.KeyCode.ButtonA, UserInputType = kinds.Gamepad1 }, false)
	assert(picker:GetValue() == "Dark" and win:GetTheme() == "Dark")
	gui.SelectedObject = nil
	-- A theme without a tile here is still a valid value, and no tile keeps its check.
	win:SetTheme("Dracula")
	picker:SetValue("Dracula", true)
	assert(picker:GetValue() == "Dracula" and win:GetPalette().IsDark and not objects.ThemeCheck.Visible)
	assert(not pcall(picker.SetValue, picker, "Nope"))
	win:SetTheme("Dark")
	picker:SetValue("Dark", true)
	local oldCount = measurements
	gui.PreferredTextSize = { Name = "Largest" }
	gui.PreferredTransparency = 0
	gui.ReducedMotionEnabled = false
	gui.Changed.fire()
	assert(measurements > oldCount and win:GetMotion() == "Full" and shell.BackgroundTransparency == 0)
	local custom = rb.Color3.new(0.133, 0.234, 0.825)
	win:SetAccent(custom)
	win:SetAccentTitleBar(true)
	local cfg = core.Config.new()
	cfg:Register("appearance", {
		GetValue = function()
			return win:GetAppearance()
		end,
		SetValue = function(_, s)
			win:ApplyAppearance(s)
		end,
	})
	local customData = cfg:Serialize()
	local ramp = {}
	for i, k in
		{ "AccentDark3", "AccentDark2", "AccentDark1", "Accent", "AccentLight1", "AccentLight2", "AccentLight3" }
	do
		ramp[k] = rb.Color3.fromRGB(12 * i, 28 * i, 32 * i)
	end
	win:SetAccent(ramp)
	win:SetMotion("Off")
	win:SetScale(1.25)
	local nextState = win:GetAppearance()
	nextState.GlassBlur = true
	nextState.Backdrop = "Mica"
	nextState.TransparencyEffects = true
	win:ApplyAppearance(nextState)
	gui.ReducedMotionEnabled = true
	gui.Changed.fire()
	assert(win:GetMotion() == "Off" and shell.BackgroundTransparency == 0.045)
	local saved = cfg:Serialize()
	local notified = changes
	win:ApplyAppearance(win:GetAppearance())
	assert(changes == notified)
	local paintColor
	local flyout = win:Flyout({
		Anchor = objects.Theme_Dark,
		Build = function() end,
		Paint = function(_, p)
			paintColor = p.AccentFillDefault
		end,
	})
	local panel = objects.Flyout
	assert(panel.BackgroundTransparency == 0 and paintColor == ramp.AccentLight2)
	nextState.Backdrop = "Acrylic"
	win:ApplyAppearance(nextState)
	assert(panel.BackgroundTransparency > 0 and not panel.disposed)
	win:SetTheme("Desert")
	assert(panel.BackgroundTransparency == 0 and paintColor == core.Theme.Palettes.Desert.AccentFillDefault)
	assert(panel.UIStroke.Color == core.Theme.Palettes.Desert.TextPrimary)
	flyout:Destroy()
	for _, name in { "Aquatic", "Desert", "Dusk", "Night sky" } do
		objects["Theme_" .. name].Activated.fire()
		local p = core.Theme.Palettes[name]
		assert(win:GetPalette() == p and picker:GetValue() == name and win:GetTheme() == name)
		assert(painted == p.TextSecondary and track.BackgroundColor3 == p.AccentFillDefault)
		assert(objects.Theme_Dark.SelectionImageObject.UIStroke.Color == p.FocusStroke)
		assert(shell.BackgroundTransparency == 0 and objects.TitleBar.BackgroundColor3 == p.AccentBase)
		win:SetAccent(p.LayerFillAlt)
		assert(win:GetResolvedAccent() == p.AccentFillDefault and objects.TitleBar.BackgroundColor3 == p.AccentBase)
	end
	local count = changes
	assert(cfg:Deserialize(saved))
	assert(changes == count + 1 and win:GetTheme() == "Dark" and win:GetResolvedAccent() == ramp.AccentLight2)
	assert(win:GetScale() == 1.25 and win:GetMotion() == "Off" and win:GetAccentTitleBar())
	assert(win:GetAppearance().GlassBlur == true)
	assert(win:GetAppearance().RecentColors[1] == ramp.Accent:ToHex() and shell.BackgroundTransparency == 0.045)
	win:SetTheme("Light")
	assert(win:GetResolvedAccent() == ramp.AccentDark1)
	assert(cfg:Deserialize(customData) and win:GetAccent() == custom and win:GetMotion() == "Reduced")
	local invalid = win:GetAppearance()
	invalid.Theme = "Desert"
	invalid.Accent = { 1, 2, 3 }
	assert(not pcall(win.ApplyAppearance, win, invalid) and win:GetTheme() == "Dark" and win:GetAccent() == custom)
	win:ApplyAppearance(initial)
	assert(win:GetAppearance().Accent == nil and #win:GetAppearance().RecentColors == 0 and not win:GetAccentTitleBar())
	card:Destroy()
	assert(painted == nil)
	win:Destroy()
	gui.ReducedMotionEnabled = nil
	gui.PreferredTransparency = nil
	gui.PreferredTextSize = nil
	services.TextService.GetTextSize = savedSize
	assert(
		not next(timers) and liveObjects == before and liveConnections == links,
		`Appearance leaked {liveObjects - before} objects and {liveConnections - links} connections`
	)
	print("Appearance, contrast, preferences, persistence and teardown passed")
end
do
	-- A tinted glass window with a divided title, grouped cards and centered text.
	local win = Window.new({
		Parent = {},
		Title = "Monsoon",
		Subtitle = "dev",
		Accent = rb.Color3.fromRGB(136, 100, 220),
		Backdrop = "Acrylic",
		GlassBlur = true,
		Scale = 1,
		Motion = "Off",
		Size = rb.Vector2.new(900, 640),
	})
	local shell = objects.Window
	assert(shell.BackgroundTransparency > 0 and win:GetAppearance().GlassBlur == true)
	assert(objects.Title.Text == "Monsoon" and objects.Subtitle.Text == "dev")
	-- Only 8px separates the subtitle from the title, as in WinUI's TitleBar.
	assert(objects.Subtitle.Position.X.Offset == objects.Title.Position.X.Offset + 48 + 2 + 8)
	-- A title that cannot fit hides instead of shrinking to an ellipsis. A long one still truncates.
	do
		local region, title = objects.DragRegion, objects.Title
		local saved, savedMeasure = region.AbsoluteSize, services.TextService.GetTextSize
		services.TextService.GetTextSize = function(_, text)
			return rb.Vector2.new(#text * 7, 14)
		end
		local function visibleAt(width: number, text: string): boolean
			title.Text = text
			region.AbsoluteSize = rb.Vector2.new(width, 48)
			region.Changed.fire()
			return title.Visible
		end
		assert(visibleAt(400, "Monsoon"))
		assert(visibleAt(60, "A title much longer than its window"))
		assert(not visibleAt(20, "Monsoon"))
		assert(not visibleAt(20, "A title much longer than its window"))
		assert(visibleAt(20, "V"), "A short title that fits stays visible")
		services.TextService.GetTextSize = savedMeasure
		title.Text = "Monsoon"
		region.AbsoluteSize = saved
		region.Changed.fire()
	end
	win.Navigation.AbsoluteSize = rb.Vector2.new(200, 560)
	win.Navigation.Changed.fire()
	win:AddTab({ Title = "Home", Icon = "home" })
	local tab = win:AddTab({ Title = "Combat", Icon = "settings" })
	local normal, filled
	for _, obj in registry do
		if not obj.disposed and obj.Name == "Glyph" and obj.Parent == objects.Combat then
			normal, filled = normal or obj, if normal then obj else nil
		end
	end
	tab:Select()
	assert(normal and filled and not normal.Visible and filled.Visible, "The selected page uses its filled icon")
	assert(objects.Combat.BackgroundTransparency < 1 and objects.Indicator.Size.Y.Offset == 16)

	local group = tab:AddSection({ Title = "Attack" })
	group:AddParagraph({ Title = "Search", Description = "Find players near you" })
	assert(objects.Label.TextXAlignment == rb.Enum.TextXAlignment.Left)
	group:AddParagraph({
		Title = "Attack Type",
		Description = "Spoofs what method you will attack with",
		Alignment = "Center",
	})
	assert(objects.Label.TextXAlignment == rb.Enum.TextXAlignment.Center)
	local input = group:AddInput({ Title = "Range", Default = "20" })
	local choice = group:AddDropdown({ Title = "Method", Values = { "Sword", "Bow" }, Default = "Sword" })
	local parts =
		group:AddDropdown({ Title = "Parts", Values = { "Head", "Torso" }, Multi = true, Default = { "Head" } })
	local toggle = group:AddToggle({ Title = "Enabled" })
	local switch, state = objects.Switch, nil
	for _, obj in registry do
		if not obj.disposed and obj.Name == "Label" and obj.Text == "Off" then
			state = obj
		end
	end
	assert(state and state.Position.X.Offset + state.Size.X.Offset < switch.Position.X.Offset)
	toggle:SetValue(true)
	assert(state.Text == "On" and input:GetValue() == "20" and choice:GetValue() == "Sword" and #parts:GetValue() == 1)
	win:Destroy()

	-- Dialogs fit their text, and a single button sits on the right.
	local host = Window.new({ Parent = {}, Title = "Dialogs", Scale = 1, Motion = "Off" })
	host:Dialog({ Title = "Saved", Content = "Done", Primary = { Title = "OK" } })
	assert(objects.OK.Position.X.Scale >= 0.5 or objects.OK.AnchorPoint.X == 1)
	host:Destroy()
	print("Glass window layout and dialog sizing passed")
end
do
	local win = Window.new({ Parent = {}, Title = "Cards", Scale = 1, Motion = "Off", Size = rb.Vector2.new(850, 540) })
	local dark = core.Theme.Dark
	local section = win:AddTab({ Title = "Cards" }):AddSection({ Title = "Rows" })
	local calls = 0
	local toggle = section:AddToggle({
		Title = "First",
		Default = true,
		Callback = function()
			calls += 1
		end,
	})
	local switch, thumb, first = objects.Switch, objects.Thumb, objects.First
	-- Every row is its own 4px card, spaced by the list instead of divided.
	assert(first.Parent == objects.CardRows and objects.CardRows.UIListLayout.Padding.Offset == 4)
	assert(first.UICorner.CornerRadius.Offset == 4 and first.BackgroundColor3 == dark.CardFillDefault)
	assert(objects.CardBorder.Parent == first and (not objects.Divider or objects.Divider.Parent ~= first))
	local firstBorder = objects.CardBorder
	section:AddInfoBar({ Title = "Note", Content = "Draws its own surface" })
	assert(objects.CardBorder == firstBorder)
	assert(not pcall(function()
		section.AddToggle(win:AddTab({ Title = "Bad" }):AddSection({ Layout = "Grid" :: any }), { Title = "No" })
	end))
	local wide = win:AddTab({ Title = "Tool", FullWidth = true }):AddSection()
	wide:AddToggle({ Title = "Joined" })
	assert(objects.CardBorder.Parent == objects.Card and objects.Divider.Parent == objects.Joined)

	-- Disabling reaches the row, its colors and anything the control was doing.
	assert(toggle:IsEnabled() and switch.BackgroundColor3 == dark.AccentFillDefault)
	toggle:SetEnabled(false)
	assert(not toggle:IsEnabled() and first.Interactable == false)
	assert(switch.BackgroundColor3 == dark.AccentFillDisabled and thumb.BackgroundColor3 == dark.TextOnAccentDisabled)
	toggle:SetValue(false)
	assert(calls == 1 and thumb.BackgroundColor3 == dark.TextDisabled, "Code can still change a disabled control")
	win:SetTheme("Light")
	assert(thumb.BackgroundColor3 == core.Theme.Light.TextDisabled)
	win:SetTheme("Dark")
	toggle:SetEnabled(true)
	assert(first.Interactable and thumb.BackgroundColor3 == dark.TextSecondary)

	local presses = {}
	local bind = section:AddKeybind({
		Title = "Hold",
		Mode = "Hold",
		Default = rb.Enum.KeyCode.G,
		Callback = function(on)
			table.insert(presses, on)
		end,
	})
	local key = { UserInputType = rb.Enum.UserInputType.Keyboard, KeyCode = rb.Enum.KeyCode.G }
	input.InputBegan.fire(key, false)
	bind:SetEnabled(false)
	assert(#presses == 2 and presses[1] == true and presses[2] == false, "Disabling releases a held key")
	input.InputEnded.fire(key, false)
	input.InputBegan.fire(key, false)
	assert(#presses == 2)

	local off = section:AddButton({ Title = "Off", Disabled = true })
	assert(not off:IsEnabled() and objects.Off.BackgroundColor3 == dark.ControlFillDisabled)
	-- An expander passes its state to the controls inside it, which keep their own.
	local expander = section:AddExpander({ Title = "More", Default = true })
	local inside = expander.Content:AddToggle({ Title = "Inside" })
	local insideThumb = objects.Thumb
	expander:SetEnabled(false)
	assert(not inside:IsEnabled() and insideThumb.BackgroundColor3 == dark.TextDisabled)
	expander:SetEnabled(true)
	assert(inside:IsEnabled() and insideThumb.BackgroundColor3 == dark.TextSecondary)
	-- Item-level SetEnabled on a command bar is untouched.
	local bar = section:AddCommandBar({ Primary = { { Id = "go", Title = "Go" } } })
	bar:SetEnabled("go", false)
	assert(not bar:IsEnabled("go"))

	-- A clickable card is one button with a chevron.
	local opened = 0
	section:AddSettingsCard({
		Title = "Open",
		Clickable = true,
		Callback = function()
			opened += 1
		end,
	})
	local chevron = nil
	for _, obj in registry do
		if not obj.disposed and obj.Name == "ActionIcon" then
			chevron = obj
		end
	end
	assert(objects.SettingsCardButton.ZIndex == 0 and chevron and chevron.Parent == objects.Open)
	objects.SettingsCardButton.Activated.fire()
	assert(opened == 1)
	assert(not pcall(function()
		section:AddSettingsCard({ Title = "Both", Clickable = true, Action = "Go" })
	end))

	-- A combo box opens over its button. Search and multiple choice open below it.
	local combo = section:AddDropdown({ Title = "Pick", Values = { "One", "Two", "Three" }, Default = "Two" })
	local button = objects.Choose
	button.AbsolutePosition, button.AbsoluteSize = rb.Vector2.new(500, 300), rb.Vector2.new(220, 32)
	button.Activated.fire()
	-- 5px of padding, one 36px row, then half of the 32px row.
	assert(objects.Flyout.Position.Y.Offset == 300 + 16 - (5 + 36 + 16))
	assert(not objects.Flyout.ClipsDescendants and objects.Inner.Size.Y.Scale == 1)
	objects.Three.Activated.fire()
	assert(combo:GetValue() == "Three")
	section:AddDropdown({ Title = "Find", Values = { "One", "Two" }, Default = "Two", Search = true })
	button = objects.Choose
	button.AbsolutePosition, button.AbsoluteSize = rb.Vector2.new(500, 200), rb.Vector2.new(220, 32)
	button.Activated.fire()
	assert(objects.Flyout.Position.Y.Offset == 236)
	objects.Backdrop.Activated.fire()

	-- The JSON editor colors its text and leaves a selection to Roblox.
	local editor = section:AddJsonEditor({ Title = "Code", Default = '{"a": 1}' })
	local box, colored, mask = objects.Input, objects.JsonColors, objects.JsonMask
	assert(colored.Visible and not mask.Visible and box.TextTransparency == 1)
	assert(string.find(colored.Text, '<font color="#' .. dark.Syntax.Key:ToHex(), 1, true))
	box.Focused.fire()
	assert(mask.Visible and box.TextTransparency == 0, "Roblox hides the caret with the text")
	box.SelectionStart, box.CursorPosition = 2, 5
	box.Changed.fire()
	assert(string.find(colored.Text, '<font transparency="1">&quot;a&quot;</font>', 1, true))
	assert(string.find(mask.Text, '<font transparency="1">&quot;a&quot;</font>', 1, true))
	box.SelectionStart = -1
	box.FocusLost.fire()
	assert(not mask.Visible and not string.find(colored.Text, "transparency", 1, true))
	editor:SetDraft('"' .. string.rep("x", 20000) .. '"')
	assert(not colored.Visible and box.TextTransparency == 0, "Long drafts stay plain")
	editor:SetEnabled(false)
	assert(not colored.Visible and box.TextColor3 == dark.TextDisabled)
	-- A slider can carry its feature's switch.
	do
		local log = {}
		local boost = section:AddSlider({
			Title = "Boost",
			Min = 0,
			Max = 10,
			Default = 4,
			Callback = function(value)
				table.insert(log, value)
			end,
			Switch = {
				Callback = function(on)
					table.insert(log, on)
				end,
			},
		})
		local row, slide, button = objects.Boost, objects.Slider, objects.RowSwitch
		local fill, dot, track, drag = objects.Fill, objects.Dot, objects.Track, objects.Drag
		local pill, state = objects.Switch, nil
		for _, obj in registry do
			if obj.Parent == button and obj.Text == "Off" then
				state = obj
			end
		end
		assert(button.Parent == row and pill.Parent == button and state)
		assert(boost:GetValue() == 4 and not boost:IsOn())
		assert(fill.BackgroundColor3 == dark.AccentFillDisabled and dot.BackgroundColor3 == dark.AccentFillDisabled)
		assert(track.BackgroundColor3 == dark.StrokeStrongDisabled)
		-- The amount can be chosen before the feature is switched on.
		track.AbsoluteSize = rb.Vector2.new(118, 4)
		local touch = pointer(kinds.Touch, 109, 0)
		drag.InputBegan.fire(touch)
		input.InputEnded.fire(touch)
		assert(boost:GetValue() == 10 and not boost:IsOn())
		button.Activated.fire()
		assert(boost:IsOn() and state.Text == "On" and fill.BackgroundColor3 == dark.AccentFillDefault)
		assert(track.BackgroundColor3 == dark.SliderTrack and dot.BackgroundColor3 == dark.AccentFillDefault)
		drag.MouseEnter.fire()
		assert(fill.BackgroundColor3 == dark.AccentFillHover and dot.BackgroundColor3 == dark.AccentFillHover)
		drag.MouseLeave.fire()
		assert(fill.BackgroundColor3 == dark.AccentFillDefault and dot.Size.X.Offset == 10)
		boost:SetOn(true)
		boost:SetOn(false)
		assert(#log == 3 and log[1] == 10 and log[2] == true and log[3] == false)
		win:SetTheme("Light")
		assert(fill.BackgroundColor3 == core.Theme.Light.AccentFillDisabled)
		win:SetTheme("Dark")
		-- The slider stops before the switch, and moves under the name when the row is narrow.
		for _, width in { 815, 480, 479, 400, 350, 349, 300, 815 } do
			row.AbsoluteSize = rb.Vector2.new(width, 56)
			row.Changed.fire()
			-- A narrow row then grows taller, which Roblox reports as a second change.
			row.Changed.fire()
			local narrow = width < 350
			local right = width + slide.Position.X.Offset + slide.Size.X.Offset
			local left = width + button.Position.X.Offset - button.Size.X.Offset
			assert(state.Visible == (width >= 480))
			assert(right == if narrow then width - 16 else left - 8)
			assert(width + button.Position.X.Offset + pill.Position.X.Offset + 40 == width - 16)
			assert(button.Position.Y.Scale == if narrow then 0 else 0.5)
			if narrow then
				assert(slide.Position.Y.Offset >= button.Position.Y.Offset + 12)
			end
			local label = nil
			for _, obj in registry do
				if obj.Parent == row and obj.Text == "Boost" then
					label = obj
				end
			end
			assert(16 + width + label.Size.X.Offset <= if narrow then left else width + slide.Position.X.Offset)
		end
		boost:SetEnabled(false)
		assert(row.Interactable == false and pill.BackgroundColor3 == dark.CardFillDefault)
		-- A plain slider has no switch and keeps its place.
		local plain = section:AddSlider({ Title = "Plain", Min = 0, Max = 1 })
		assert(plain:IsOn() and objects.RowSwitch == button and objects.Slider.Position.X.Offset == -236)
	end
	-- So can a dropdown, with one choice or several.
	do
		local log = {}
		local switch = {
			Default = true,
			Callback = function(on)
				table.insert(log, on)
			end,
		}
		local mode = section:AddDropdown({
			Title = "Mode",
			Values = { "Low", "High" },
			Default = "Low",
			Callback = function(value)
				table.insert(log, value)
			end,
			Switch = switch,
		})
		local row, list, button = objects.Mode, objects.Choose, objects.RowSwitch
		assert(button.Parent == row and mode:IsOn() and list.TextColor3 == dark.TextPrimary)
		button.Activated.fire()
		assert(not mode:IsOn() and list.TextColor3 == dark.TextSecondary and log[1] == false)
		-- The choice can be made before the feature is switched on.
		list.AbsolutePosition, list.AbsoluteSize = rb.Vector2.new(500, 300), rb.Vector2.new(220, 32)
		list.Activated.fire()
		assert(objects.High.Parent and not objects.Flyout.disposed)
		objects.High.Activated.fire()
		assert(mode:GetValue() == "High" and list.Text == "High" and not mode:IsOn() and log[2] == "High")
		mode:SetValues({ "High", "Max" })
		mode:SetOn(true)
		assert(#log == 3 and log[3] == true and mode:GetValue() == "High" and list.TextColor3 == dark.TextPrimary)
		for _, width in { 815, 400, 300 } do
			row.AbsoluteSize = rb.Vector2.new(width, 56)
			row.Changed.fire()
			row.Changed.fire()
			local right = width + list.Position.X.Offset + list.Size.X.Offset
			assert(
				right == if width < 350 then width - 16 else width + button.Position.X.Offset - button.Size.X.Offset - 8
			)
		end
		local many =
			section:AddDropdown({ Title = "Many", Values = { "A", "B" }, Multi = true, Default = { "A" }, Switch = {} })
		assert(not many:IsOn() and many:GetValue()[1] == "A" and objects.RowSwitch.Parent == objects.Many)
		local typed =
			section:AddDropdown({ Title = "Typed", Values = { "A" }, Editable = true, Default = "Z", Switch = {} })
		typed:SetOn(true)
		assert(typed:IsOn() and typed:GetValue() == "Z" and objects.RowSwitch.Parent == objects.Typed)
		button = objects.RowSwitch
		assert(section:AddDropdown({ Title = "Alone", Values = { "A" } }):IsOn() and objects.RowSwitch == button)
		-- A filter can say what an empty choice means.
		assert(objects.Choose.Text == "Choose")
		local filter = section:AddDropdown({ Title = "Filter", Values = { "A" }, Multi = true, Placeholder = "All" })
		assert(objects.Choose.Text == "All")
		filter:SetValue({ "A" })
		assert(objects.Choose.Text == "A")
		filter:SetValue({})
		assert(objects.Choose.Text == "All")
	end
	win:Destroy()
	-- Window Nuntiare Snapshot signals: AppearanceChanged, PlacementChanged, TabChanged, Destroying.
	do
		local beforeLinks = liveConnections
		local log: { string } = {}
		local optAppearances = 0
		local sigWin = Window.new({
			Parent = {},
			Title = "Signals",
			Theme = "Dark",
			Scale = 1,
			Motion = "Off",
			AppearanceChanged = function(settings)
				optAppearances += 1
				table.insert(log, "opt:" .. settings.Theme)
			end,
		})
		sigWin.AppearanceChanged:Connect(function(settings)
			table.insert(log, "sub:" .. settings.Theme)
			if settings.Theme == "Light" then
				sigWin:SetTheme("Nord")
			end
		end)
		sigWin.TabChanged:Connect(function(tab)
			table.insert(log, "tab:" .. if tab then tab.Content.Name else "nil")
		end)
		local destroyed = 0
		sigWin.Destroying:Connect(function()
			destroyed += 1
			table.insert(log, "destroying")
		end)
		local t1 = sigWin:AddTab({ Title = "First" })
		local t2 = sigWin:AddTab({ Title = "Second" })
		sigWin:SelectTab(t2)
		t2:Destroy()
		t1:Destroy()
		sigWin:SetTheme("Light")
		assert(optAppearances == 2, `optAppearances={optAppearances}`)
		sigWin:Destroy()
		sigWin:Destroy()
		assert(destroyed == 1, `destroyed={destroyed}`)
		assert(
			table.concat(log, ",") == "tab:First,tab:Second,tab:First,tab:nil,opt:Light,sub:Light,opt:Nord,sub:Nord,destroying",
			`window signals: {table.concat(log, ",")}`
		)
		assert(liveConnections == beforeLinks, `signal window leaked connections: {liveConnections} vs {beforeLinks}`)
	end
	print("Settings cards, disabled controls, combo box and JSON colors passed")
end
-- Scripts written before Purgare, and builders that fail.
do
	local before, links = liveObjects, liveConnections
	local win = library:CreateWindow({ Parent = {}, Title = "Earlier", Scale = 1 })
	local section = win:AddTab({ Title = "Loot" }):AddSection()
	local cleaned: { string } = {}
	local function trailing(name: string)
		return function(frame: any, owner: any, paint: any)
			local box = instance("Frame")
			box.Parent = frame
			owner:Give(box)
			owner:Give(box.MouseEnter:Connect(function() end))
			local child = owner:Fork()
			child:Give(function()
				table.insert(cleaned, name)
			end)
			paint(function(p)
				box.BackgroundColor3 = p.ControlFillDefault
			end)
		end
	end
	local options = { Title = "Item aura", Description = "Near you.", Trailing = trailing("card") }
	local card = section:AddSettingsCard(options)
	for _, add in { "AddExpander", "AddSettingsExpander" } do
		local handle = (section :: any)[add](section, { Title = add, Description = "Near you.", Trailing = trailing(add) })
		assert(objects[add].Size.Y.Offset >= 48, `{add} has no height`)
		handle:Destroy()
	end
	section:AddItemsRepeater({
		Items = { "a" },
		ItemBuilder = function(scope: any)
			local box = instance("TextLabel")
			scope.owner:Give(box)
			return box
		end,
	})
	card:Destroy()
	assert(table.concat(cleaned, ",") == "AddExpander,AddSettingsExpander,card", table.concat(cleaned, ","))
	local maid = library.Maid.new()
	local ran = false
	maid:Give(function()
		ran = true
	end)
	maid:Destroy()
	assert(ran and maid:IsDestroyed())

	-- A failed builder reports its error and leaves nothing behind.
	for _, add in { "AddSettingsCard", "AddExpander", "AddSettingsExpander" } do
		local objectsBefore, linksBefore = liveObjects, liveConnections
		local ok, problem = pcall((section :: any)[add], section, {
			Title = "Broken",
			Trailing = function(_, owner)
				owner:NoSuchMethod()
			end,
		})
		assert(not ok and tostring(problem):find("NoSuchMethod"), tostring(problem))
		assert(objects.Broken.disposed, `{add} left a broken row`)
		assert(liveObjects == objectsBefore and liveConnections == linksBefore, `{add} leaked`)
	end
	section:AddToggle({ Title = "Still works" })
	win:Destroy()
	assert(liveObjects == before and liveConnections == links)
	print("Earlier names and failed builders passed")
end
-- Every public name in tests/PublicApi.txt has to stay. Scripts in the wild call them.
do
	local win = library:CreateWindow({ Parent = {}, Title = "Api", Scale = 1 })
	local tab = win:AddTab({ Title = "T" })
	local section = tab:AddSection({ Title = "S" })
	local owner: any, scope: any
	section:AddSettingsCard({
		Title = "C",
		Trailing = function(_, given)
			owner = given
		end,
	})
	section:AddItemsRepeater({
		Items = { 1 },
		ItemBuilder = function(given)
			scope = given
			return nil
		end,
	})
	local roots: { [string]: any } = {
		Vitra = library,
		Theme = library.Theme,
		Creator = library.Creator,
		Config = library.Config.new(),
		Window = win,
		Tab = tab,
		Group = win:AddGroup({ Title = "G" }),
		Section = section,
		Toggle = section:AddToggle({ Title = "Toggle" }),
		Slider = section:AddSlider({ Title = "Slider", Min = 0, Max = 10, Default = 1 }),
		Dropdown = section:AddDropdown({ Title = "Dropdown", Values = { "a" }, Default = "a" }),
		Expander = section:AddExpander({ Title = "Expander" }),
		Owner = owner,
		Scope = scope,
	}
	local missing = {}
	local checked = 0
	for name in fs.readFile("tests/PublicApi.txt"):gmatch("[^\r\n]+") do
		local root, key = name:match("^(%w+)%.(%w+)$")
		local ok, value = pcall(function()
			return roots[root][key]
		end)
		checked += 1
		if not ok or value == nil then
			table.insert(missing, name)
		end
	end
	assert(checked > 150 and #missing == 0, "No longer public: " .. table.concat(missing, ", "))
	win:Destroy()
	print("Public names passed")
end
assert(#problems == 0, table.concat(problems, "\n"))
