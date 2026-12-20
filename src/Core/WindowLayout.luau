--!strict
local Layout = { Header = 48, Rail = 48, Breakpoint = 560, ShortHeight = 400, ShortBreakpoint = 760 }

-- Leave room for gameplay. Hold the same scale with or without the Roblox
-- top bar at common desktop resolutions, interpolating between them.
local function desktopScale(reference: number): number
	if reference < 0.93 then
		return 0.8 + 0.05 * math.clamp((reference - 0.75) / 0.18, 0, 1)
	elseif reference <= 1.04 then
		return 0.85
	elseif reference < 1.28 then
		return 0.85 + 0.15 * ((reference - 1.04) / 0.24)
	end
	return 1 + 0.25 * math.clamp((reference - 4 / 3) / 0.6, 0, 1)
end

function Layout.scale(view: Vector2, override: number?, touchOnly: boolean?): number
	if override then
		return math.clamp(override, 0.65, 2)
	end
	local reference = math.min(view.X / 1920, view.Y / 1080)
	if not touchOnly and view.X > 560 and view.Y >= Layout.ShortHeight then
		local blend = math.min(1, (view.X - 560) / 320)
		local target = 1 + (desktopScale(reference) - 1) * blend
		local heightBlend = math.min(1, (view.Y - Layout.ShortHeight) / 100)
		return 0.9 + (target - 0.9) * heightBlend
	end
	-- Preserve the larger targets on touch devices and short landscape views.
	if reference >= 0.94 and reference <= 1.04 then
		return 1
	end
	local floor = 1 - 0.1 * math.clamp((view.X - 560) / 320, 0, 1)
	if view.Y > 0 and view.Y < Layout.ShortHeight and view.X >= 560 then
		floor = math.min(floor, 0.9)
	end
	return math.clamp(reference, floor, 1.5)
end

-- UDim offsets are integers. Keep the logical offset and express its
-- fractional correction relative to the parent, rounding only in screen space.
local function axis(value: number, parentPixels: number, factor: number): UDim
	local offset = math.round(value)
	local correction = math.round(value * factor) - offset * factor
	return UDim.new(if parentPixels > 0 then correction / parentPixels else 0, offset)
end
function Layout.pixels(value: Vector2, parentPixels: Vector2, factor: number): UDim2
	return UDim2.new(axis(value.X, parentPixels.X, factor), axis(value.Y, parentPixels.Y, factor))
end

-- Preserve the requested desktop size across orientation changes.
function Layout.fit(view: Vector2, requested: Vector2, origin: Vector2?, open: number)
	local margin = math.min(8, math.floor(math.min(math.max(0, view.X), math.max(0, view.Y)) / 4))
	local width = math.min(math.max(320, requested.X), math.max(0, view.X - 2 * margin))
	local height = math.min(math.max(240, requested.Y), math.max(0, view.Y - 2 * margin))
	local full = Vector2.new(width, height)
	local visible = Vector2.new(width, math.min(height, Layout.Header + (height - Layout.Header) * open))
	local start = origin or (view - full) / 2
	local position = Vector2.new(
		math.clamp(start.X, margin, math.max(margin, view.X - visible.X - margin)),
		math.clamp(start.Y, margin, math.max(margin, view.Y - visible.Y - margin))
	)
	return position, full, visible
end

function Layout.isCompact(full: Vector2): boolean
	return full.X < Layout.Breakpoint or (full.Y < Layout.ShortHeight and full.X < Layout.ShortBreakpoint)
end

function Layout.sidebar(width: number, expanded: number): number
	return math.round(Layout.Rail + (math.clamp(width * 0.28, 176, 232) - Layout.Rail) * expanded)
end

return table.freeze(Layout)
