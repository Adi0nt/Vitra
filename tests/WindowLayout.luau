--!strict
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local v = roblox.Vector2.new
local layout = luau.load(fs.readFile("src/Core/WindowLayout.luau"), {
	environment = roblox,
	injectGlobals = true,
})()
local requested = v(760, 540)
local pos, full, visible = layout.fit(v(1280, 720), requested, nil, 1)
assert(pos == v(260, 90) and full == requested and visible == full)
local bottom, _, minimized = layout.fit(v(1280, 720), requested, v(2000, 2000), 0)
assert(bottom == v(512, 664) and minimized.Y == layout.Header)
local restored = layout.fit(v(1280, 720), requested, bottom, 1)
assert(restored == v(512, 172))
assert(layout.sidebar(760, 0) == 48 and layout.sidebar(760, 1) == 213)
for _, view in { v(320, 568), v(568, 320), v(390, 844), v(1440, 900), v(200, 160) } do
	for _, size in { requested, v(1, 1), v(5000, 5000) } do
		for _, start in { v(-100, -300), v(5000, 3000) } do
			for _, amount in { 0, 0.5, 1 } do
				local p, normal, actual = layout.fit(view, size, start, amount)
				assert(p.X >= 8 and p.Y >= 8 and p.X + actual.X <= view.X - 8 and p.Y + actual.Y <= view.Y - 8)
				assert(actual.Y <= normal.Y and actual.X == normal.X)
			end
		end
	end
end

for _, view in { v(252, 500), v(1280, 720), v(1920, 1022) } do
	local top, size, actual = layout.fit(view, requested, v(120, 90), 1, true)
	assert(top == v(0, 0) and size == view and actual == size)
	local collapsed, _, strip = layout.fit(view, requested, v(120, 90), 0, true)
	assert(collapsed == v(0, 0) and strip == v(view.X, layout.Header))
end
for x = -1, 1 do
	for y = -1, 1 do
		for _, delta in { v(-5000, -5000), v(12, -8), v(5000, 5000) } do
			local p, size = layout.resize(v(1280, 720), pos, requested, delta, v(x, y))
			assert(p.X >= 8 and p.Y >= 8 and p.X + size.X <= 1272 and p.Y + size.Y <= 712)
			assert(size.X >= 320 and size.Y >= 240)
			assert(if x < 0 then p.X + size.X == pos.X + requested.X else p.X == pos.X)
			assert(if y < 0 then p.Y + size.Y == pos.Y + requested.Y else p.Y == pos.Y)
			if x == 0 then
				assert(size.X == requested.X)
			end
			if y == 0 then
				assert(size.Y == requested.Y)
			end
		end
	end
end

assert(layout.scale(v(1920, 1080)) == 1)
assert(layout.scale(v(1920, 1022)) == 1)
assert(layout.scale(v(2560, 1080)) == 1)
assert(layout.scale(v(2034, 558)) == 0.9)
-- Same logical window in the docked Studio viewport and the larger Player.
for _, safe in { v(2034, 1066), v(2560, 1311), v(2560, 1369), v(3840, 2160) } do
	local factor = layout.scale(safe)
	local _, size = layout.fit(safe / factor, requested, nil, 1)
	assert(factor == 1 and size * factor == requested)
end
assert(layout.scale(v(2560, 1311), 1.25) == 1.25)
assert(layout.scale(v(3840, 2160), nil, true) == 1.5)
assert(layout.scale(v(1280, 720)) == 0.9)
assert(layout.scale(v(375, 650)) == 1)
assert(layout.scale(v(568, 262)) == 0.9)
assert(layout.scale(v(667, 317)) == 0.9)
assert(layout.scale(v(1920, 1080), 1.25) == 1.25)
assert(layout.isCompact(v(559, 600)))
assert(layout.isCompact(v(667, 317)))
assert(layout.isCompact(v(740, 360)))
assert(not layout.isCompact(v(850, 540)))
assert(not layout.isCompact(v(1280, 720)))

-- Check fractional, half-pixel and high-DPI sizes using the actual UDim storage.
for _, factor in { 0.65, 0.75, 0.9, 1, 1.125, 1.25, 4 / 3, 1.5, 2 } do
	for _, view in { v(375, 667), v(1281, 719), v(2034, 558), v(2560, 1440) } do
		local pos, _, size = layout.fit(view / factor, v(851, 541), nil, 1)
		for _, value in { pos, size } do
			local n = layout.pixels(value, view, factor)
			local physical = v(n.X.Scale * view.X + n.X.Offset * factor, n.Y.Scale * view.Y + n.Y.Offset * factor)
			assert(
				math.abs(physical.X - math.round(physical.X)) < 0.001
					and math.abs(physical.Y - math.round(physical.Y)) < 0.001
			)
			assert(
				math.abs(physical.X - value.X * factor) <= 0.501 and math.abs(physical.Y - value.Y * factor) <= 0.501
			)
		end
	end
end
print("Window layout and pixel snapping checks passed")
