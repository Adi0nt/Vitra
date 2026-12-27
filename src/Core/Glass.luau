--!strict
-- Optional camera-space approximation for the 3D scene behind Acrylic.
-- A single near-focus band serves all visible Vitra windows on this client.
local Purgare = require(script.Parent.Purgare)
local Nuntiare = require(script.Parent.Nuntiare)
local Reactive = require(script.Parent.Reactive)
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")

local surfaces: { [Frame]: boolean } = {}
local session: Purgare.Purgare? = nil
local owned: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
-- Studs from the near clipping plane to the panes. The near plane sits 0.1 to 0.5 studs
-- out depending on the platform.
local clearance = 0.07
-- World coordinates past `far` round to 0.0005 studs or more, which is over two pixels at
-- the usual depth. Deeper panes shrink that error on screen, so they move out to `deep`.
local far = 4096
local deep = 0.5
-- Measured in Studio with no in-focus radius: blur goes by straight-line distance from
-- the camera, is full up to 0.6 of FocusDistance + falloff, and is gone at 1.
local falloff = 0.5
local saturation = 0.58
-- The blur spills past a pane by a fixed number of pixels, with one step in between.
-- Measured in Studio on views 432 to 1192 px tall; the width made no difference.
local spill = Vector2.new(13, 7)
local shortSpill = Vector2.new(5, 5)
local shortView = 540
local grain = 0.001
-- Smallest change worth writing, in studs. Well under a pixel, but above the rounding
-- error left by undoing the camera's rotation.
local tolerance = 1e-5

-- Fits the mesh to the frame in camera space, on a plane `depth` studs ahead. The pane
-- itself stays at the camera, so turning the camera leaves the mesh alone. Returns the
-- distance to the farthest corner.
local function fit(camera: Camera, basis: CFrame, depth: number, gutter: Vector2, frame: Frame, mesh: BlockMesh): number
	-- ScreenPointToRay and AbsolutePosition both include the Core UI inset.
	local function point(pos: Vector2): Vector3
		local direction = basis:VectorToObjectSpace(camera:ScreenPointToRay(pos.X, pos.Y).Direction)
		return direction * (-depth / direction.Z)
	end
	local size = frame.AbsoluteSize
	-- Stop short of the frame so the soft edge ends at the window.
	local inset = Vector2.new(math.min(gutter.X, size.X * 0.1), math.min(gutter.Y, size.Y * 0.1))
	local a = point(frame.AbsolutePosition + inset)
	local b = point(frame.AbsolutePosition + size - inset)
	-- A part always has some thickness, and off center its far face shows past the near
	-- one. The mesh has no depth, so what is drawn is exactly the projected rectangle.
	local scale = Vector3.new(b.X - a.X, a.Y - b.Y, 0) / grain
	if (mesh.Scale - scale).Magnitude * grain > tolerance then
		mesh.Scale = scale
	end
	local offset = (a + b) / 2
	if (mesh.Offset - offset).Magnitude > tolerance then
		mesh.Offset = offset
	end
	return math.max(
		a.Magnitude,
		b.Magnitude,
		Vector3.new(a.X, b.Y, a.Z).Magnitude,
		Vector3.new(b.X, a.Y, a.Z).Magnitude
	)
end

local function mount(owner: Purgare.Purgare, camera: Camera)
	local effect = Reactive.create(owner, "DepthOfFieldEffect", camera, function(v: DepthOfFieldEffect)
		owned[v] = true
		v.Name = "VitraGlass"
		v.InFocusRadius = 0
		v.NearIntensity = 1
		v.FarIntensity = 0
	end)
	local panels: { [Frame]: { part: Part, mesh: BlockMesh } } = {}
	for frame in surfaces do
		local part = Reactive.create(owner, "Part", effect, function(p: Part)
			p.Name = "AcrylicPane"
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Material = Enum.Material.Glass
			p.Color = Color3.new(1, 1, 1)
			p.Transparency = 0.999
			p.Size = Vector3.one * grain
		end)
		local mesh = Reactive.create(owner, "BlockMesh", part, function(m: BlockMesh)
			m.Name = "AcrylicMesh"
		end)
		panels[frame] = { part = part, mesh = mesh }
	end
	local focused = -1
	local function place()
		if owner:IsDestroyed() then
			return
		end
		local basis = camera.CFrame
		local depth = clearance - camera.NearPlaneZ
		local at = basis.Position
		if math.max(math.abs(at.X), math.abs(at.Y), math.abs(at.Z)) > far then
			depth = math.max(depth, deep)
		end
		local gutter = if camera.ViewportSize.Y < shortView then shortSpill else spill
		local reach = 0
		for frame, pane in panels do
			reach = math.max(reach, fit(camera, basis, depth, gutter, frame, pane.mesh))
			if pane.part.CFrame ~= basis then
				pane.part.CFrame = basis
			end
		end
		-- The nearest focus that keeps every pane fully blurred, so that as little as
		-- possible of the scene close to the camera softens with them.
		local focus = math.max(0, reach / saturation - falloff)
		if math.abs(focus - focused) > 0.001 then
			focused = focus
			effect.FocusDistance = focus
		end
	end
	place()
	-- A game may move its camera in a PreRender listener that runs after this one, and
	-- even a hundredth of a stud shows at this depth. Place the panes after them all.
	owner:Connect(RunService.PreRender, function()
		task.defer(place)
	end)
end

local function watch(owner: Purgare.Purgare)
	local function cameraChanged()
		local camera = Workspace.CurrentCamera
		if not camera then
			owner:RemoveKey("camera")
			return
		end
		local scope = owner:Extend("camera")
		local function refresh()
			if
				UserInput.VREnabled
				or Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
				or camera:FindFirstChildOfClass("DepthOfFieldEffect")
			then
				scope:RemoveKey("layer")
				return
			end
			local render = scope:Extend("layer")
			local ok = pcall(mount, render, camera)
			if not ok then
				render:Destroy()
			end
		end
		local function changed(child: Instance)
			if child:IsA("DepthOfFieldEffect") and not owned[child] then
				refresh()
			end
		end
		scope:Connect(UserInput:GetPropertyChangedSignal("VREnabled"), refresh)
		for _, host in { camera, Lighting } do
			scope:Connect(host.ChildAdded, changed)
			scope:Connect(host.ChildRemoved, changed)
		end
		refresh()
	end
	owner:Connect(Workspace:GetPropertyChangedSignal("CurrentCamera"), cameraChanged)
	cameraChanged()
end

local function rebuild()
	if session then
		session:Destroy()
		session = nil
	end
	if next(surfaces) then
		local owner = Purgare.new()
		session = owner
		-- Keep the shared client-wide camera and render listeners owned by Vitra
		-- so they survive if the script that opened the first Acrylic window is destroyed.
		Nuntiare.runOwned(watch, owner)
	end
end
local function attach(owner: Purgare.Purgare, frame: Frame)
	if not RunService or not RunService:IsClient() then
		return
	end
	surfaces[frame] = true
	owner:Add(function()
		surfaces[frame] = nil
		rebuild()
	end)
	rebuild()
end
return table.freeze({ attach = attach })
