--!strict
-- Every animation in a window runs on one Movere scheduler, which is idle while nothing moves.
local Movere = require(script.Parent.Movere)
local Nuntiare = require(script.Parent.Nuntiare)

export type Stop = () -> ()

-- Cubic ease out, the same curve as Theme.Motion.Style and Direction.
local EASE_OUT = Movere.bezier(1 / 3, 1, 2 / 3, 1)
-- Long enough that a loop never ends on its own: twelve days at one cycle a second.
local CYCLES = 2 ^ 20

-- Windows share Movere's frame connection. Starting it on a module-owned thread keeps it alive when
-- the script that opened one of them is destroyed.
local function start(options: Movere.TweenOptions<number>): Stop
	local track = Nuntiare.runOwned(Movere.tween, options)
	return function()
		track:Destroy()
	end
end

-- Calls `update` with 0 to 1 over `seconds`, linear unless a curve is given.
local function run(seconds: number, update: (number) -> (), curve: ((number) -> number)?): Stop
	return start({ from = 0, to = 1, duration = seconds, curve = curve, onUpdate = update })
end

-- Repeats a linear 0 to 1 until stopped.
local function loop(seconds: number, update: (number) -> ()): Stop
	return start({
		from = 0,
		to = CYCLES,
		duration = seconds * CYCLES,
		onUpdate = function(cycle)
			update(cycle % 1)
		end,
	})
end

-- Eases properties of an instance from their current values to `goals`.
local function to(target: Instance, goals: { [string]: any }, seconds: number): Stop
	local object: any = target
	local from: { [string]: any } = {}
	for key in goals do
		from[key] = object[key]
	end
	return run(seconds, function(t)
		for key, goal in goals do
			local first = from[key]
			object[key] = if t >= 1
				then goal
				elseif type(goal) == "number" then first + (goal - first) * t
				else first:Lerp(goal, t)
		end
	end, EASE_OUT)
end

return table.freeze({ run = run, loop = loop, to = to })
