--!strict
-- Optional camera-space approximation for the 3D scene behind Acrylic.
-- A single near-focus band serves all visible Vitra windows on this client.
local Maid = require(script.Parent.Maid)
local Flux = require(script.Parent.Flux)
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")

local surfaces: { [Frame]: boolean } = {}
local session: Maid.Maid? = nil
local owned: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local depth = 0.17
local function project(camera: Camera, frame: Frame, pane: Part)
	local basis = camera.CFrame
	-- ScreenPointToRay and AbsolutePosition both include the Core UI inset.
	local function point(pos: Vector2): Vector3
		local direction = basis:VectorToObjectSpace(camera:ScreenPointToRay(pos.X, pos.Y).Direction)
		return direction * (-depth / direction.Z)
	end
	local size = frame.AbsoluteSize
	-- The blur spills past the pane, about twice as far sideways as vertically.
	-- These gutters were measured in Studio so the soft edge ends at the window.
	local inset = Vector2.new(math.min(13, size.X * 0.1), math.min(7, size.Y * 0.1))
	local a = point(frame.AbsolutePosition + inset)
	local b = point(frame.AbsolutePosition + size - inset)
	-- Project the near face, leaving a gutter for the blur kernel.
	local extent = Vector3.new(b.X - a.X, a.Y - b.Y, 0.01)
	-- Avoid changing physics geometry for camera rotation rounding errors.
	if (pane.Size - extent).Magnitude > 1e-5 then
		pane.Size = extent
	end
	pane.CFrame = basis * CFrame.new((a + b) * 0.5 - Vector3.new(0, 0, 0.005))
end

local function mount(owner: Maid.Maid, camera: Camera)
	local effect = Flux.create(owner, "DepthOfFieldEffect", camera, function(v: DepthOfFieldEffect)
		owned[v] = true
		v.Name = "VitraGlass"
		v.FocusDistance = 0.5
		v.InFocusRadius = 0.12
		v.NearIntensity = 1
		v.FarIntensity = 0
	end)
	local panels: { [Frame]: Part } = {}
	for frame in surfaces do
		panels[frame] = Flux.create(owner, "Part", effect, function(p: Part)
			p.Name = "AcrylicPane"
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Material = Enum.Material.Glass
			p.Color = Color3.new(1, 1, 1)
			p.Transparency = 0.999
			project(camera, frame, p)
		end)
	end
	owner:Give(RunService.PreRender:Connect(function()
		for frame, pane in panels do
			project(camera, frame, pane)
		end
	end))
end

local function watch(owner: Maid.Maid)
	local active: Maid.Maid? = nil
	local function cameraChanged()
		if active then
			active:Destroy()
			active = nil
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local scope = owner:Fork()
		active = scope
		local layer: Maid.Maid? = nil
		local function refresh()
			if layer then
				layer:Destroy()
				layer = nil
			end
			if
				UserInput.VREnabled
				or Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
				or camera:FindFirstChildOfClass("DepthOfFieldEffect")
			then
				return
			end
			local render = scope:Fork()
			layer = render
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
		scope:Give(UserInput:GetPropertyChangedSignal("VREnabled"):Connect(refresh))
		for _, host in { camera, Lighting } do
			scope:Give(host.ChildAdded:Connect(changed))
			scope:Give(host.ChildRemoved:Connect(changed))
		end
		refresh()
	end
	owner:Give(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(cameraChanged))
	cameraChanged()
end

local function rebuild()
	if session then
		session:Destroy()
		session = nil
	end
	if next(surfaces) then
		local owner = Maid.new()
		session = owner
		watch(owner)
	end
end
local function attach(owner: Maid.Maid, frame: Frame)
	if not RunService or not RunService:IsClient() then
		return
	end
	surfaces[frame] = true
	owner:Give(function()
		surfaces[frame] = nil
		rebuild()
	end)
	rebuild()
end
return table.freeze({ attach = attach })
