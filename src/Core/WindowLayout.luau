--!strict
local Layout =
	{ Header = 48, Rail = 48, MinimalWidth = 420, Breakpoint = 560, ShortHeight = 400, ShortBreakpoint = 760 }

-- Use a uniform 1920x1080 reference, snapping near-1080p safe areas (including
-- Play-mode 1920x1022 with a 58px top bar) to exact 1.0x crisp native pixels.
-- A larger desktop viewport gives the game more space, not larger controls.
-- Touch-only screens retain their original automatic scaling up to 1.5x.
function Layout.scale(view: Vector2, override: number?, touchOnly: boolean?): number
	if override then
		return math.clamp(override, 0.65, 2)
	end
	local reference = math.min(view.X / 1920, view.Y / 1080)
	if reference >= 0.94 and reference <= 1.04 then
		return 1
	end
	local floor = 1 - 0.1 * math.clamp((view.X - 560) / 320, 0, 1)
	if view.Y > 0 and view.Y < Layout.ShortHeight and view.X >= 560 then
		floor = math.min(floor, 0.9)
	end
	return math.clamp(reference, floor, if touchOnly then 1.5 else 1)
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
function Layout.fit(view: Vector2, requested: Vector2, origin: Vector2?, open: number, maximized: boolean?)
	local margin = if maximized
		then 0
		else math.min(8, math.floor(math.min(math.max(0, view.X), math.max(0, view.Y)) / 4))
	local width = if maximized then view.X else math.min(math.max(320, requested.X), math.max(0, view.X - 2 * margin))
	local height = if maximized then view.Y else math.min(math.max(240, requested.Y), math.max(0, view.Y - 2 * margin))
	local full = Vector2.new(width, height)
	local visible = Vector2.new(width, math.min(height, Layout.Header + (height - Layout.Header) * open))
	local start = if maximized then Vector2.zero else origin or (view - full) / 2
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

-- Keep the opposite edge fixed even if the pointer leaves the safe area.
function Layout.resize(view: Vector2, pos: Vector2, size: Vector2, delta: Vector2, edge: Vector2)
	local function resizeAxis(
		limit: number,
		start: number,
		length: number,
		movement: number,
		side: number,
		minimum: number
	)
		if side == 0 or limit <= minimum + 16 then
			return start, length
		elseif side < 0 then
			local nextStart = math.clamp(start + movement, 8, math.max(8, start + length - minimum))
			return nextStart, start + length - nextStart
		end
		return start, math.clamp(length + movement, minimum, math.max(minimum, limit - start - 8))
	end
	local x, w = resizeAxis(view.X, pos.X, size.X, delta.X, edge.X, 320)
	local y, h = resizeAxis(view.Y, pos.Y, size.Y, delta.Y, edge.Y, 240)
	return Vector2.new(x, y), Vector2.new(w, h)
end

return table.freeze(Layout)
