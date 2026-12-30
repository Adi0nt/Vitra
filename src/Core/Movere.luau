--!native
--!optimize 2
-- Movere: fast, strictly typed cubic-bezier tweens and critically-damped
-- springs for Roblox and Luau with zero Instance allocations.
-- https://github.com/struere/movere (MIT)
--
-- Guarantees:
--   * Zero Roblox Instance allocations (no Tween, no NumberValue, no Bindable).
--   * Exact cubic-bezier solver (Newton-Raphson with guaranteed bisection
--     fallback) and unconditionally stable analytical damped harmonic springs.
--   * Supports number, Vector2, Vector3, UDim, UDim2, Color3, and CFrame
--     (CFrame tweens use CFrame:Lerp for SLERP rotation; CFrame springs solve
--     position + shortest-arc quaternion rotation in tangent space).
--   * Single shared RunService.PreRender (falling back to Heartbeat) connection
--     that disconnects automatically when idle (zero per-frame cost at rest).
--   * O(1) swap-remove active-track array, mutation-safe stepping against
--     mid-callback Cancel/Destroy/SetTarget/spawn, xpcall error isolation with
--     full tracebacks, dt <= 0 / NaN / spike guards, and zero retained
--     references after :Destroy().

local Movere = {}
Movere.VERSION = "0.1.3"

local TWO_PI = 2 * math.pi
local BEZIER_SAMPLES = 11
local BEZIER_STEP = 1 / (BEZIER_SAMPLES - 1)
local BEZIER_EPS = 1e-7
local NEWTON_MIN_SLOPE = 1e-6
local NEWTON_MAX_ITERS = 8
local BISECT_MAX_ITERS = 24

local DEFAULT_SPRING_FREQUENCY = 4
local DEFAULT_SPRING_DAMPING = 1
local DEFAULT_SPRING_PRECISION = 1e-4
local DEFAULT_REDUCED_SCALE = 0.5
local CRITICAL_EPS = 1e-4
local MAX_DAMPING_RATIO = 1e100 -- its square is still finite
local DECAY_SNAP_EXP = 50 -- exp(-50) < 2e-22 -> exact settle, zero sin(inf)/NaN
local MAX_UNDAMPED_DT = 0.1
local MAX_OMEGA = 1e150 -- its square still fits in a double

local TYPE_NUMBER = 1
local TYPE_VECTOR2 = 2
local TYPE_VECTOR3 = 3
local TYPE_UDIM = 4
local TYPE_UDIM2 = 5
local TYPE_COLOR3 = 6
local TYPE_CFRAME = 7

local KIND_TWEEN = 1
local KIND_SPRING = 2

local SPRING_CRITICAL = 1
local SPRING_UNDER = 2
local SPRING_OVER = 3

local hasDebugTraceback = type(debug) == "table" and type(debug.traceback) == "function"
local warnFn: (...any) -> () = if type(warn) == "function" then warn else print

local function errorHandler(err: any): string
	if hasDebugTraceback then
		return debug.traceback(tostring(err), 2)
	end
	return tostring(err)
end

local function callUpdate(fn: any, value: any)
	local ok, err = xpcall(fn, errorHandler, value)
	if not ok then
		warnFn("Movere onUpdate error:\n" .. tostring(err))
	end
end

local function callComplete(fn: any)
	local ok, err = xpcall(fn, errorHandler)
	if not ok then
		warnFn("Movere onComplete error:\n" .. tostring(err))
	end
end

local function isFinite(n: any): boolean
	return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end

local function clamp01(x: number): number
	if x <= 0 then
		return 0
	elseif x >= 1 then
		return 1
	end
	return x
end

local function policyError(policy: any, context: string): string?
	if policy ~= "Full" and policy ~= "Reduced" and policy ~= "Off" then
		return `Movere: {context} policy must be "Full", "Reduced", or "Off", got {tostring(policy)}`
	end
	return nil
end

--------------------------------------------------------------------------------
-- Quaternion / CFrame math (for shortest-arc CFrame springs)
--------------------------------------------------------------------------------

local function matToQuat(
	r00: number,
	r01: number,
	r02: number,
	r10: number,
	r11: number,
	r12: number,
	r20: number,
	r21: number,
	r22: number
): (number, number, number, number)
	local trace = r00 + r11 + r22
	local qx, qy, qz, qw
	if trace > 0 then
		local s = math.sqrt(trace + 1) * 2
		qw = 0.25 * s
		qx = (r21 - r12) / s
		qy = (r02 - r20) / s
		qz = (r10 - r01) / s
	elseif r00 > r11 and r00 > r22 then
		local s = math.sqrt(1 + r00 - r11 - r22) * 2
		qw = (r21 - r12) / s
		qx = 0.25 * s
		qy = (r01 + r10) / s
		qz = (r02 + r20) / s
	elseif r11 > r22 then
		local s = math.sqrt(1 + r11 - r00 - r22) * 2
		qw = (r02 - r20) / s
		qx = (r01 + r10) / s
		qy = 0.25 * s
		qz = (r12 + r21) / s
	else
		local s = math.sqrt(1 + r22 - r00 - r11) * 2
		qw = (r10 - r01) / s
		qx = (r02 + r20) / s
		qy = (r12 + r21) / s
		qz = 0.25 * s
	end
	local mag = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
	if mag < 1e-12 then
		return 0, 0, 0, 1
	end
	local inv = 1 / mag
	return qx * inv, qy * inv, qz * inv, qw * inv
end

local function quatToCFrame(
	px: number,
	py: number,
	pz: number,
	qx: number,
	qy: number,
	qz: number,
	qw: number
): CFrame
	local xx = qx * qx
	local yy = qy * qy
	local zz = qz * qz
	local xy = qx * qy
	local xz = qx * qz
	local yz = qy * qz
	local wx = qw * qx
	local wy = qw * qy
	local wz = qw * qz
	return CFrame.new(
		px,
		py,
		pz,
		1 - 2 * (yy + zz),
		2 * (xy - wz),
		2 * (xz + wy),
		2 * (xy + wz),
		1 - 2 * (xx + zz),
		2 * (yz - wx),
		2 * (xz - wy),
		2 * (yz + wx),
		1 - 2 * (xx + yy)
	)
end

local function quatMul(
	ax: number,
	ay: number,
	az: number,
	aw: number,
	bx: number,
	by: number,
	bz: number,
	bw: number
): (number, number, number, number)
	return aw * bx + ax * bw + ay * bz - az * by,
		aw * by - ax * bz + ay * bw + az * bx,
		aw * bz + ax * by - ay * bx + az * bw,
		aw * bw - ax * bx - ay * by - az * bz
end

-- Computes shortest-arc rotation vector (log map) from target quaternion t to q.
local function quatErrorLog(
	qx: number,
	qy: number,
	qz: number,
	qw: number,
	tx: number,
	ty: number,
	tz: number,
	tw: number
): (number, number, number)
	local ex, ey, ez, ew = quatMul(qx, qy, qz, qw, -tx, -ty, -tz, tw)
	if ew < 0 then
		ex = -ex
		ey = -ey
		ez = -ez
		ew = -ew
	end
	local sinHalf = math.sqrt(ex * ex + ey * ey + ez * ez)
	if sinHalf < 1e-8 then
		return 2 * ex, 2 * ey, 2 * ez
	end
	local angle = 2 * math.atan2(sinHalf, ew)
	local scale = angle / sinHalf
	return ex * scale, ey * scale, ez * scale
end

-- Applies exp(r) * targetQ and normalizes.
local function quatExpMul(
	rx: number,
	ry: number,
	rz: number,
	tx: number,
	ty: number,
	tz: number,
	tw: number
): (number, number, number, number)
	local angle = math.sqrt(rx * rx + ry * ry + rz * rz)
	local ex, ey, ez, ew
	if angle < 1e-8 then
		ex = 0.5 * rx
		ey = 0.5 * ry
		ez = 0.5 * rz
		ew = 1
	else
		local half = 0.5 * angle
		local s = math.sin(half) / angle
		ex = rx * s
		ey = ry * s
		ez = rz * s
		ew = math.cos(half)
	end
	local qx, qy, qz, qw = quatMul(ex, ey, ez, ew, tx, ty, tz, tw)
	local inv = 1 / math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
	return qx * inv, qy * inv, qz * inv, qw * inv
end

--------------------------------------------------------------------------------
-- Animatable type detection, validation, and unpacking
--------------------------------------------------------------------------------

local function detectType(value: any): number
	local t = type(value)
	if t == "number" then
		return TYPE_NUMBER
	end
	local r = typeof(value)
	if r == "Vector2" then
		return TYPE_VECTOR2
	elseif r == "Vector3" then
		return TYPE_VECTOR3
	elseif r == "UDim" then
		return TYPE_UDIM
	elseif r == "UDim2" then
		return TYPE_UDIM2
	elseif r == "Color3" then
		return TYPE_COLOR3
	elseif r == "CFrame" then
		return TYPE_CFRAME
	end
	return 0
end

local function finiteValueError(typeTag: number, value: any, label: string): string?
	if typeTag == TYPE_NUMBER then
		if not isFinite(value) then
			return `Movere: {label} must be a finite number`
		end
	elseif typeTag == TYPE_VECTOR2 then
		if not (isFinite(value.X) and isFinite(value.Y)) then
			return `Movere: {label} Vector2 components must be finite`
		end
	elseif typeTag == TYPE_VECTOR3 then
		if not (isFinite(value.X) and isFinite(value.Y) and isFinite(value.Z)) then
			return `Movere: {label} Vector3 components must be finite`
		end
	elseif typeTag == TYPE_UDIM then
		if not (isFinite(value.Scale) and isFinite(value.Offset)) then
			return `Movere: {label} UDim components must be finite`
		end
	elseif typeTag == TYPE_UDIM2 then
		local x, y = value.X, value.Y
		if not (isFinite(x.Scale) and isFinite(x.Offset) and isFinite(y.Scale) and isFinite(y.Offset)) then
			return `Movere: {label} UDim2 components must be finite`
		end
	elseif typeTag == TYPE_COLOR3 then
		if not (isFinite(value.R) and isFinite(value.G) and isFinite(value.B)) then
			return `Movere: {label} Color3 components must be finite`
		end
	elseif typeTag == TYPE_CFRAME then
		local c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12 = value:GetComponents()
		if
			not (
				isFinite(c1)
				and isFinite(c2)
				and isFinite(c3)
				and isFinite(c4)
				and isFinite(c5)
				and isFinite(c6)
				and isFinite(c7)
				and isFinite(c8)
				and isFinite(c9)
				and isFinite(c10)
				and isFinite(c11)
				and isFinite(c12)
			)
		then
			return `Movere: {label} CFrame components must be finite`
		end
	end
	return nil
end

local function unpack4(typeTag: number, value: any): (number, number, number, number)
	if typeTag == TYPE_NUMBER then
		return value, 0, 0, 0
	elseif typeTag == TYPE_VECTOR2 then
		return value.X, value.Y, 0, 0
	elseif typeTag == TYPE_VECTOR3 then
		return value.X, value.Y, value.Z, 0
	elseif typeTag == TYPE_UDIM then
		return value.Scale, value.Offset, 0, 0
	elseif typeTag == TYPE_UDIM2 then
		local x, y = value.X, value.Y
		return x.Scale, x.Offset, y.Scale, y.Offset
	elseif typeTag == TYPE_COLOR3 then
		return value.R, value.G, value.B, 0
	end
	return 0, 0, 0, 0
end

--------------------------------------------------------------------------------
-- Cubic-Bezier Curves
--------------------------------------------------------------------------------

local function linearCurve(x: number): number
	if x ~= x or x <= 0 then
		return 0
	elseif x >= 1 then
		return 1
	end
	return x
end

-- Curves built here never throw, so stepping calls them without a pcall.
local trustedCurves: { [any]: boolean } = setmetatable({ [linearCurve] = true }, { __mode = "k" }) :: any

function Movere.bezier(x1: number, y1: number, x2: number, y2: number): (number) -> number
	if not (isFinite(x1) and isFinite(y1) and isFinite(x2) and isFinite(y2)) then
		error("Movere.bezier: control points must be finite numbers", 2)
	end
	if x1 < 0 or x1 > 1 or x2 < 0 or x2 > 1 then
		error("Movere.bezier: x1 and x2 must lie in [0, 1]", 2)
	end
	if x1 == y1 and x2 == y2 then
		return linearCurve
	end

	local cx = 3 * x1
	local bx = 3 * (x2 - x1) - cx
	local ax = 1 - cx - bx

	local cy = 3 * y1
	local by = 3 * (y2 - y1) - cy
	local ay = 1 - cy - by

	local samples = table.create(BEZIER_SAMPLES)
	samples[1] = 0
	for i = 2, BEZIER_SAMPLES - 1 do
		local u = (i - 1) * BEZIER_STEP
		samples[i] = ((ax * u + bx) * u + cx) * u
	end
	samples[BEZIER_SAMPLES] = 1

	local function curve(x: number): number
		if x ~= x or x <= 0 then
			return 0
		elseif x >= 1 then
			return 1
		end

		-- Locate bracketing sample interval [lo, hi].
		-- Fixed decision tree over the ten brackets in the eleven-point grid.
		local idx: number
		if x < samples[6] then
			if x < samples[3] then
				idx = if x < samples[2] then 1 else 2
			elseif x < samples[4] then
				idx = 3
			else
				idx = if x < samples[5] then 4 else 5
			end
		elseif x < samples[8] then
			idx = if x < samples[7] then 6 else 7
		elseif x < samples[9] then
			idx = 8
		else
			idx = if x < samples[10] then 9 else 10
		end
		local x0 = samples[idx]
		local x1s = samples[idx + 1]
		local lo = (idx - 1) * BEZIER_STEP
		local hi = idx * BEZIER_STEP
		local span = x1s - x0
		local u = if span > 1e-12 then lo + ((x - x0) / span) * BEZIER_STEP else lo

		-- Try Newton-Raphson first for quadratic convergence.
		local solved = false
		for _ = 1, NEWTON_MAX_ITERS do
			local err = ((ax * u + bx) * u + cx) * u - x
			if err >= -BEZIER_EPS and err <= BEZIER_EPS then
				solved = true
				break
			end
			local slope = (3 * ax * u + 2 * bx) * u + cx
			if slope < NEWTON_MIN_SLOPE then
				break
			end
			local nextU = u - err / slope
			if nextU < 0 or nextU > 1 then
				break
			end
			u = nextU
		end

		-- Guaranteed bisection fallback on monotonic Bx(u).
		if not solved then
			local bLo = lo
			local bHi = hi
			for _ = 1, BISECT_MAX_ITERS do
				local mid = 0.5 * (bLo + bHi)
				local err = ((ax * mid + bx) * mid + cx) * mid - x
				if err >= -BEZIER_EPS and err <= BEZIER_EPS or (bHi - bLo) <= BEZIER_EPS then
					u = mid
					break
				end
				if err < 0 then
					bLo = mid
				else
					bHi = mid
				end
				u = 0.5 * (bLo + bHi)
			end
		end

		return ((ay * u + by) * u + cy) * u
	end
	trustedCurves[curve] = true
	return curve
end

Movere.Curves = table.freeze({
	Linear = linearCurve,
	EaseIn = Movere.bezier(0.42, 0, 1, 1),
	EaseOut = Movere.bezier(0, 0, 0.58, 1),
	EaseInOut = Movere.bezier(0.42, 0, 0.58, 1),
	Decelerate = Movere.bezier(0, 0, 0.2, 1),
	Accelerate = Movere.bezier(0.4, 0, 1, 1),
	Standard = Movere.bezier(0.2, 0, 0, 1),
})

--------------------------------------------------------------------------------
-- Global Scheduler & Policy State
--------------------------------------------------------------------------------

local globalPolicy: string = "Full"
local globalReducedScale: number = DEFAULT_REDUCED_SCALE

local activeTracks: { any } = {}
local activeCount = 0
local stepBuf: { any } = {}
local stepDepth = 0
local stepId = 0

local runConnection: any = nil
local cachedStepSignal: any = nil -- nil = unresolved, false = unavailable, else signal

local stepTrack: (track: any, dt: number) -> ()

local function disconnectRunService()
	local conn = runConnection
	if conn ~= nil then
		runConnection = nil
		pcall(function()
			conn:Disconnect()
		end)
	end
end

local function onFrame(dt: number)
	(Movere :: any).step(dt)
end

local function connectRunService()
	if runConnection ~= nil and runConnection.Connected ~= false then
		return
	end
	runConnection = nil
	if cachedStepSignal == false then
		return
	end
	if cachedStepSignal == nil then
		if game == nil then
			cachedStepSignal = false
			return
		end
		local okRs, rs = pcall(function()
			return (game :: any):GetService("RunService")
		end)
		if not okRs or rs == nil then
			cachedStepSignal = false
			return
		end
		local isClient = true
		if type(rs.IsClient) == "function" then
			local okClient, res = pcall(rs.IsClient, rs)
			if okClient then
				isClient = res == true
			end
		end
		if isClient and rs.PreRender ~= nil then
			local okPre, conn = pcall(function()
				return rs.PreRender:Connect(onFrame)
			end)
			if okPre and conn ~= nil then
				cachedStepSignal = rs.PreRender
				runConnection = conn
				return
			end
		end
		if rs.Heartbeat ~= nil then
			local okHb, conn = pcall(function()
				return rs.Heartbeat:Connect(onFrame)
			end)
			if okHb and conn ~= nil then
				cachedStepSignal = rs.Heartbeat
				runConnection = conn
				return
			end
		end
		cachedStepSignal = false
		return
	end

	local ok, conn = pcall(function()
		return cachedStepSignal:Connect(onFrame)
	end)
	if ok and conn ~= nil then
		runConnection = conn
	else
		cachedStepSignal = false
	end
end

-- Roblox drops the connections a script made when that script is destroyed. The
-- frame connection serves every script, so it is made on this thread, which
-- belongs to the module and not to whichever script starts the first track.
local connector = coroutine.create(function()
	while true do
		connectRunService()
		coroutine.yield()
	end
end)

local function ensureConnected()
	if not coroutine.resume(connector) then
		connectRunService()
	end
end

local function schedAdd(track: any)
	track._bornStep = stepId
	if track._schedIdx ~= 0 then
		return
	end
	if track._group ~= false and not track._group._autoStep then
		return
	end
	activeCount += 1
	activeTracks[activeCount] = track
	track._schedIdx = activeCount
	if activeCount == 1 or (runConnection ~= nil and runConnection.Connected == false) then
		ensureConnected()
	end
end

local function schedRemove(track: any)
	local idx = track._schedIdx
	if idx == 0 then
		return
	end
	local last = activeTracks[activeCount]
	activeTracks[idx] = last
	activeTracks[activeCount] = nil
	if last ~= track then
		last._schedIdx = idx
	end
	activeCount -= 1
	track._schedIdx = 0
	if activeCount == 0 then
		disconnectRunService()
	end
end

local function groupAddTrack(group: any, track: any)
	track._bornStep = stepId
	if track._groupIdx ~= 0 then
		return
	end
	local n = group._count + 1
	group._count = n
	group._tracks[n] = track
	track._groupIdx = n
end

local function groupRemoveTrack(group: any, track: any)
	local idx = track._groupIdx
	if idx == 0 then
		return
	end
	local tracks = group._tracks
	local n = group._count
	local last = tracks[n]
	tracks[idx] = last
	tracks[n] = nil
	if last ~= track then
		last._groupIdx = idx
	end
	group._count = n - 1
	track._groupIdx = 0
end

local function resolvePolicyAndScale(track: any): (string, number)
	local group = track._group
	local policy = track._policy
	if policy == false then
		if group ~= false and group._policy ~= false then
			policy = group._policy
		else
			policy = globalPolicy
		end
	end
	local scale = if group ~= false and group._reducedScale ~= false then group._reducedScale else globalReducedScale
	return policy, scale
end

--------------------------------------------------------------------------------
-- Spring Coefficient Precomputation & Analytical Step
--------------------------------------------------------------------------------

local function configureSpringCoeffs(track: any, policy: string, reducedScale: number)
	local omega = track._baseOmega
	local zeta = track._baseZeta
	if policy == "Reduced" and reducedScale > 0 then
		omega = omega / reducedScale
		if zeta < 1 then
			zeta = 1
		end
	end
	if omega > MAX_OMEGA then
		omega = MAX_OMEGA
	end
	track._omega = omega
	track._zeta = zeta
	track._omegaSq = omega * omega
	track._velEps = track._precision * omega

	if math.abs(zeta - 1) < CRITICAL_EPS then
		track._sMode = SPRING_CRITICAL
		track._sA = 0
		track._sB = 0
		track._sC = 0
		track._sD = 0
	elseif zeta < 1 then
		track._sMode = SPRING_UNDER
		local zetaOmega = zeta * omega
		local wd = omega * math.sqrt(1 - zeta * zeta)
		track._sA = zetaOmega
		track._sB = wd
		track._sC = zetaOmega / wd
		track._sD = 1 / wd
	else
		track._sMode = SPRING_OVER
		local root = math.sqrt(zeta * zeta - 1)
		local gamma = omega * root
		-- Equal to -zeta * omega + gamma, which cancels to zero under heavy damping.
		local r1 = -omega / (zeta + root)
		local r2 = -zeta * omega - gamma
		track._sA = r1
		track._sB = r2
		track._sC = 1 / (2 * gamma)
		track._sD = (omega * omega) / (2 * gamma)
	end
end

-- Returns (settledByDecay, c11, c12, c21, c22)
local function springTransition(track: any, dt: number): (boolean, number, number, number, number)
	local mode = track._sMode
	local omega = track._omega
	local zeta = track._zeta

	if mode == SPRING_CRITICAL then
		local wt = omega * dt
		if wt > DECAY_SNAP_EXP or dt == math.huge then
			return true, 0, 0, 0, 0
		end
		local e = math.exp(-wt)
		return false, e * (1 + wt), e * dt, -e * track._omegaSq * dt, e * (1 - wt)
	elseif mode == SPRING_UNDER then
		local zetaOmega = track._sA
		if zeta > 0 then
			local dampExp = zetaOmega * dt
			if dampExp > DECAY_SNAP_EXP or dt == math.huge then
				return true, 0, 0, 0, 0
			end
			local e = math.exp(-dampExp)
			local angle = track._sB * dt
			local c = math.cos(angle)
			local s = math.sin(angle)
			local alpha = track._sC
			local invWd = track._sD
			return false, e * (c + alpha * s), e * (s * invWd), -e * (track._omegaSq * invWd) * s, e * (c - alpha * s)
		else
			-- Undamped (zeta == 0): guard infinite/huge dt so sin/cos never NaN.
			local clampedDt = if dt > MAX_UNDAMPED_DT then MAX_UNDAMPED_DT else dt
			local angle = omega * clampedDt
			local c = math.cos(angle)
			local s = math.sin(angle)
			return false, c, s / omega, -omega * s, c
		end
	else
		local r1 = track._sA
		local r2 = track._sB
		if -r1 * dt > DECAY_SNAP_EXP or dt == math.huge then
			return true, 0, 0, 0, 0
		end
		local e1 = math.exp(r1 * dt)
		local e2 = math.exp(r2 * dt)
		local inv2g = track._sC
		local diff = e1 - e2
		return false, (r1 * e2 - r2 * e1) * inv2g, diff * inv2g, -track._sD * diff, (r1 * e1 - r2 * e2) * inv2g
	end
end

--------------------------------------------------------------------------------
-- Track Completion & Stepping
--------------------------------------------------------------------------------

local function deactivateTrack(track: any)
	track._active = false
	schedRemove(track)
	local group = track._group
	if group ~= false and not track._paused then
		groupRemoveTrack(group, track)
	end
end

local function finishTrackAtTarget(track: any)
	local targetVal = track._to
	track._current = targetVal
	track._paused = false
	if track._kind == KIND_TWEEN then
		track._elapsed = track._duration
		track._delay = 0
		track._fx, track._fy, track._fz, track._fw = track._tx, track._ty, track._tz, track._tw
		track._from = targetVal
	else
		track._px, track._py, track._pz, track._pw = track._tx, track._ty, track._tz, track._tw
		track._vx, track._vy, track._vz, track._vw = 0, 0, 0, 0
		local cf = track._cf
		if cf ~= false then
			cf[1], cf[2], cf[3] = cf[8], cf[9], cf[10]
			cf[4], cf[5], cf[6], cf[7] = cf[11], cf[12], cf[13], cf[14]
			cf[15], cf[16], cf[17], cf[18], cf[19], cf[20] = 0, 0, 0, 0, 0, 0
		end
	end

	deactivateTrack(track)

	local ver = track._version
	local onUpdate = track._onUpdate
	if onUpdate ~= false then
		callUpdate(onUpdate, targetVal)
	end
	if track._version == ver and not track._destroyed then
		local onComplete = track._onComplete
		if onComplete ~= false then
			callComplete(onComplete)
		end
	end
end

-- Samples a user-supplied curve. One that throws or returns a non-number would
-- otherwise stop the shared step for every track, so it warns once and the track
-- carries on linearly.
local function sampleCustomCurve(track: any, u: number): number
	local curve = track._curve
	local ok, alpha = xpcall(curve, errorHandler, u)
	if ok and type(alpha) == "number" then
		return alpha
	end
	if track._curve == curve then
		track._curve = linearCurve
	end
	warnFn("Movere curve error:\n" .. (if ok then `expected a number, got {typeof(alpha)}` else tostring(alpha)))
	return u
end

local function stepTween(track: any, dt: number)
	local delay = track._delay
	if delay > 0 then
		if delay > dt then
			track._delay = delay - dt
			return
		end
		dt -= delay
		track._delay = 0
		if track._duration <= 0 then
			finishTrackAtTarget(track)
			return
		end
	end

	local elapsed = track._elapsed + dt
	local duration = track._duration
	if elapsed >= duration then
		finishTrackAtTarget(track)
		return
	end

	track._elapsed = elapsed
	local u = elapsed / duration
	local curve = track._curve
	local alpha: number
	if trustedCurves[curve] then
		alpha = curve(u)
	else
		local ver = track._version
		alpha = sampleCustomCurve(track, u)
		if track._version ~= ver then
			-- The curve itself cancelled, retargeted or destroyed this track.
			return
		end
	end
	if alpha ~= alpha or alpha == math.huge or alpha == -math.huge then
		alpha = u
	end

	local typeTag = track._typeTag
	local val: any
	if typeTag == TYPE_NUMBER then
		val = track._fx + (track._tx - track._fx) * alpha
	elseif typeTag == TYPE_CFRAME then
		val = track._from:Lerp(track._to, alpha)
	elseif typeTag == TYPE_VECTOR2 then
		val = Vector2.new(track._fx + (track._tx - track._fx) * alpha, track._fy + (track._ty - track._fy) * alpha)
	elseif typeTag == TYPE_VECTOR3 then
		val = Vector3.new(
			track._fx + (track._tx - track._fx) * alpha,
			track._fy + (track._ty - track._fy) * alpha,
			track._fz + (track._tz - track._fz) * alpha
		)
	elseif typeTag == TYPE_UDIM then
		val = UDim.new(track._fx + (track._tx - track._fx) * alpha, track._fy + (track._ty - track._fy) * alpha)
	elseif typeTag == TYPE_UDIM2 then
		val = UDim2.new(
			track._fx + (track._tx - track._fx) * alpha,
			track._fy + (track._ty - track._fy) * alpha,
			track._fz + (track._tz - track._fz) * alpha,
			track._fw + (track._tw - track._fw) * alpha
		)
	else
		val = Color3.new(
			clamp01(track._fx + (track._tx - track._fx) * alpha),
			clamp01(track._fy + (track._ty - track._fy) * alpha),
			clamp01(track._fz + (track._tz - track._fz) * alpha)
		)
	end

	track._current = val
	local onUpdate = track._onUpdate
	if onUpdate ~= false then
		callUpdate(onUpdate, val)
	end
end

local function stepSpring(track: any, dt: number)
	local decaySettled, c11, c12, c21, c22 = springTransition(track, dt)
	if decaySettled then
		finishTrackAtTarget(track)
		return
	end

	local typeTag = track._typeTag
	local eps = track._precision
	-- An undamped spring never settles, even when it passes slowly close to the target.
	local velEps = if track._zeta == 0 then -1 else track._velEps

	if typeTag == TYPE_NUMBER then
		local tx = track._tx
		local d1 = track._px - tx
		local v1 = track._vx
		local nd1 = c11 * d1 + c12 * v1
		local nv1 = c21 * d1 + c22 * v1
		if math.abs(nd1) <= eps and math.abs(nv1) <= velEps then
			finishTrackAtTarget(track)
			return
		end
		local val = tx + nd1
		track._px = val
		track._vx = nv1
		track._current = val
		if track._onUpdate ~= false then
			callUpdate(track._onUpdate, val)
		end
		return
	elseif typeTag == TYPE_VECTOR2 or typeTag == TYPE_UDIM then
		local tx, ty = track._tx, track._ty
		local d1, d2 = track._px - tx, track._py - ty
		local v1, v2 = track._vx, track._vy
		local nd1 = c11 * d1 + c12 * v1
		local nv1 = c21 * d1 + c22 * v1
		local nd2 = c11 * d2 + c12 * v2
		local nv2 = c21 * d2 + c22 * v2
		if math.abs(nd1) <= eps and math.abs(nd2) <= eps and math.abs(nv1) <= velEps and math.abs(nv2) <= velEps then
			finishTrackAtTarget(track)
			return
		end
		local px, py = tx + nd1, ty + nd2
		track._px, track._py = px, py
		track._vx, track._vy = nv1, nv2
		local val: any = if typeTag == TYPE_VECTOR2 then Vector2.new(px, py) else UDim.new(px, py)
		track._current = val
		if track._onUpdate ~= false then
			callUpdate(track._onUpdate, val)
		end
		return
	elseif typeTag == TYPE_VECTOR3 or typeTag == TYPE_COLOR3 then
		local tx, ty, tz = track._tx, track._ty, track._tz
		local d1, d2, d3 = track._px - tx, track._py - ty, track._pz - tz
		local v1, v2, v3 = track._vx, track._vy, track._vz
		local nd1 = c11 * d1 + c12 * v1
		local nv1 = c21 * d1 + c22 * v1
		local nd2 = c11 * d2 + c12 * v2
		local nv2 = c21 * d2 + c22 * v2
		local nd3 = c11 * d3 + c12 * v3
		local nv3 = c21 * d3 + c22 * v3
		if
			math.abs(nd1) <= eps
			and math.abs(nd2) <= eps
			and math.abs(nd3) <= eps
			and math.abs(nv1) <= velEps
			and math.abs(nv2) <= velEps
			and math.abs(nv3) <= velEps
		then
			finishTrackAtTarget(track)
			return
		end
		local px, py, pz = tx + nd1, ty + nd2, tz + nd3
		track._px, track._py, track._pz = px, py, pz
		track._vx, track._vy, track._vz = nv1, nv2, nv3
		local val: any = if typeTag == TYPE_VECTOR3
			then Vector3.new(px, py, pz)
			else Color3.new(clamp01(px), clamp01(py), clamp01(pz))
		track._current = val
		if track._onUpdate ~= false then
			callUpdate(track._onUpdate, val)
		end
		return
	elseif typeTag == TYPE_UDIM2 then
		local tx, ty, tz, tw = track._tx, track._ty, track._tz, track._tw
		local d1, d2, d3, d4 = track._px - tx, track._py - ty, track._pz - tz, track._pw - tw
		local v1, v2, v3, v4 = track._vx, track._vy, track._vz, track._vw
		local nd1, nv1 = c11 * d1 + c12 * v1, c21 * d1 + c22 * v1
		local nd2, nv2 = c11 * d2 + c12 * v2, c21 * d2 + c22 * v2
		local nd3, nv3 = c11 * d3 + c12 * v3, c21 * d3 + c22 * v3
		local nd4, nv4 = c11 * d4 + c12 * v4, c21 * d4 + c22 * v4
		if
			math.abs(nd1) <= eps
			and math.abs(nd2) <= eps
			and math.abs(nd3) <= eps
			and math.abs(nd4) <= eps
			and math.abs(nv1) <= velEps
			and math.abs(nv2) <= velEps
			and math.abs(nv3) <= velEps
			and math.abs(nv4) <= velEps
		then
			finishTrackAtTarget(track)
			return
		end
		local px, py, pz, pw = tx + nd1, ty + nd2, tz + nd3, tw + nd4
		track._px, track._py, track._pz, track._pw = px, py, pz, pw
		track._vx, track._vy, track._vz, track._vw = nv1, nv2, nv3, nv4
		local val = UDim2.new(px, py, pz, pw)
		track._current = val
		if track._onUpdate ~= false then
			callUpdate(track._onUpdate, val)
		end
		return
	else
		-- TYPE_CFRAME: cf layout:
		--  [1..3]   current pos (px, py, pz)
		--  [4..7]   current quat (qx, qy, qz, qw)
		--  [8..10]  target pos (tx, ty, tz)
		--  [11..14] target quat (tqx, tqy, tqz, tqw)
		--  [15..17] linear velocity (vx, vy, vz)
		--  [18..20] angular velocity (wx, wy, wz)
		local cf = track._cf
		local tx, ty, tz = cf[8], cf[9], cf[10]
		local tqx, tqy, tqz, tqw = cf[11], cf[12], cf[13], cf[14]

		local dp1, dp2, dp3 = cf[1] - tx, cf[2] - ty, cf[3] - tz
		local vp1, vp2, vp3 = cf[15], cf[16], cf[17]
		local ndp1, nvp1 = c11 * dp1 + c12 * vp1, c21 * dp1 + c22 * vp1
		local ndp2, nvp2 = c11 * dp2 + c12 * vp2, c21 * dp2 + c22 * vp2
		local ndp3, nvp3 = c11 * dp3 + c12 * vp3, c21 * dp3 + c22 * vp3

		local rx, ry, rz = quatErrorLog(cf[4], cf[5], cf[6], cf[7], tqx, tqy, tqz, tqw)
		local wx, wy, wz = cf[18], cf[19], cf[20]
		local nrx, nwx = c11 * rx + c12 * wx, c21 * rx + c22 * wx
		local nry, nwy = c11 * ry + c12 * wy, c21 * ry + c22 * wy
		local nrz, nwz = c11 * rz + c12 * wz, c21 * rz + c22 * wz

		if
			math.abs(ndp1) <= eps
			and math.abs(ndp2) <= eps
			and math.abs(ndp3) <= eps
			and math.abs(nrx) <= eps
			and math.abs(nry) <= eps
			and math.abs(nrz) <= eps
			and math.abs(nvp1) <= velEps
			and math.abs(nvp2) <= velEps
			and math.abs(nvp3) <= velEps
			and math.abs(nwx) <= velEps
			and math.abs(nwy) <= velEps
			and math.abs(nwz) <= velEps
		then
			finishTrackAtTarget(track)
			return
		end

		local px, py, pz = tx + ndp1, ty + ndp2, tz + ndp3
		local qx, qy, qz, qw = quatExpMul(nrx, nry, nrz, tqx, tqy, tqz, tqw)
		cf[1], cf[2], cf[3] = px, py, pz
		cf[4], cf[5], cf[6], cf[7] = qx, qy, qz, qw
		cf[15], cf[16], cf[17] = nvp1, nvp2, nvp3
		cf[18], cf[19], cf[20] = nwx, nwy, nwz

		local val = quatToCFrame(px, py, pz, qx, qy, qz, qw)
		track._current = val
		if track._onUpdate ~= false then
			callUpdate(track._onUpdate, val)
		end
	end
end

stepTrack = function(track: any, dt: number)
	if track._kind == KIND_TWEEN then
		stepTween(track, dt)
	else
		stepSpring(track, dt)
	end
end

local function isSpringAtRest(track: any): boolean
	local eps = track._precision
	local velEps = track._velEps
	local typeTag = track._typeTag
	if typeTag == TYPE_NUMBER then
		return math.abs(track._px - track._tx) <= eps and math.abs(track._vx) <= velEps
	elseif typeTag == TYPE_VECTOR2 or typeTag == TYPE_UDIM then
		return math.abs(track._px - track._tx) <= eps
			and math.abs(track._py - track._ty) <= eps
			and math.abs(track._vx) <= velEps
			and math.abs(track._vy) <= velEps
	elseif typeTag == TYPE_VECTOR3 or typeTag == TYPE_COLOR3 then
		return math.abs(track._px - track._tx) <= eps
			and math.abs(track._py - track._ty) <= eps
			and math.abs(track._pz - track._tz) <= eps
			and math.abs(track._vx) <= velEps
			and math.abs(track._vy) <= velEps
			and math.abs(track._vz) <= velEps
	elseif typeTag == TYPE_UDIM2 then
		return math.abs(track._px - track._tx) <= eps
			and math.abs(track._py - track._ty) <= eps
			and math.abs(track._pz - track._tz) <= eps
			and math.abs(track._pw - track._tw) <= eps
			and math.abs(track._vx) <= velEps
			and math.abs(track._vy) <= velEps
			and math.abs(track._vz) <= velEps
			and math.abs(track._vw) <= velEps
	else
		local cf = track._cf
		local rx, ry, rz = quatErrorLog(cf[4], cf[5], cf[6], cf[7], cf[11], cf[12], cf[13], cf[14])
		return math.abs(cf[1] - cf[8]) <= eps
			and math.abs(cf[2] - cf[9]) <= eps
			and math.abs(cf[3] - cf[10]) <= eps
			and math.abs(rx) <= eps
			and math.abs(ry) <= eps
			and math.abs(rz) <= eps
			and math.abs(cf[15]) <= velEps
			and math.abs(cf[16]) <= velEps
			and math.abs(cf[17]) <= velEps
			and math.abs(cf[18]) <= velEps
			and math.abs(cf[19]) <= velEps
			and math.abs(cf[20]) <= velEps
	end
end

--------------------------------------------------------------------------------
-- Tween Track Class
--------------------------------------------------------------------------------

local TweenTrack = {}
TweenTrack.__index = TweenTrack

function TweenTrack:Get(): any
	return self._current
end

function TweenTrack:IsActive(): boolean
	return self._active
end

function TweenTrack:SetTarget(to: any, duration: number?, curve: ((number) -> number)?)
	if self._destroyed then
		return
	end
	local group = self._group
	if group ~= false and group._destroyed then
		self:Destroy()
		return
	end
	if detectType(to) ~= self._typeTag then
		error("Movere: SetTarget value type does not match track type", 2)
	end
	local problem = finiteValueError(self._typeTag, to, "SetTarget")
	if problem then
		error(problem, 2)
	end

	if duration ~= nil then
		if not isFinite(duration) or duration < 0 then
			error("Movere: duration must be a finite number >= 0", 2)
		end
	end
	-- Everything is checked before anything is stored, so a rejected call changes nothing.
	if curve ~= nil then
		if type(curve) ~= "function" then
			error("Movere: curve must be a function", 2)
		end
		self._curve = curve
	end
	if duration ~= nil then
		self._baseDuration = duration
	end

	self._version += 1
	self._paused = false
	self._delay = 0
	self._elapsed = 0

	local current = self._current
	self._from = current
	self._to = to
	if self._typeTag ~= TYPE_CFRAME then
		self._fx, self._fy, self._fz, self._fw = unpack4(self._typeTag, current)
		self._tx, self._ty, self._tz, self._tw = unpack4(self._typeTag, to)
	end

	local policy, reducedScale = resolvePolicyAndScale(self)
	if policy == "Off" or (policy == "Reduced" and reducedScale == 0) or self._baseDuration == 0 then
		self._duration = 0
		finishTrackAtTarget(self)
		return
	end

	self._duration = if policy == "Reduced" then self._baseDuration * reducedScale else self._baseDuration
	self._active = true
	if group ~= false then
		groupAddTrack(group, self)
	end
	schedAdd(self)
end

function TweenTrack:Pause()
	if self._destroyed or not self._active then
		return
	end
	self._version += 1
	self._active = false
	self._paused = true
	schedRemove(self)
end

function TweenTrack:Resume()
	if self._destroyed or not self._paused then
		return
	end
	local group = self._group
	if group ~= false and group._destroyed then
		self:Destroy()
		return
	end
	self._paused = false
	local policy, reducedScale = resolvePolicyAndScale(self)
	if policy == "Off" or (policy == "Reduced" and reducedScale == 0) then
		finishTrackAtTarget(self)
		return
	end
	-- The policy may have changed while paused. Keep the fraction already played.
	local duration = if policy == "Reduced" then self._baseDuration * reducedScale else self._baseDuration
	local previous = self._duration
	if duration ~= previous and previous > 0 then
		local ratio = duration / previous
		self._duration = duration
		self._elapsed *= ratio
		self._delay *= ratio
	end
	self._active = true
	schedAdd(self)
end

function TweenTrack:Snap(value: any)
	if self._destroyed then
		return
	end
	if detectType(value) ~= self._typeTag then
		error("Movere: Snap value type does not match track type", 2)
	end
	local problem = finiteValueError(self._typeTag, value, "Snap")
	if problem then
		error(problem, 2)
	end

	self._version += 1
	self._paused = false
	self._delay = 0
	self._elapsed = self._duration
	self._current = value
	self._from = value
	self._to = value
	if self._typeTag ~= TYPE_CFRAME then
		local a, b, c, d = unpack4(self._typeTag, value)
		self._fx, self._fy, self._fz, self._fw = a, b, c, d
		self._tx, self._ty, self._tz, self._tw = a, b, c, d
	end
	deactivateTrack(self)

	local onUpdate = self._onUpdate
	if onUpdate ~= false then
		callUpdate(onUpdate, value)
	end
end

function TweenTrack:Cancel()
	if self._destroyed then
		return
	end
	self._version += 1
	self._paused = false
	deactivateTrack(self)
end

function TweenTrack:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._version += 1
	self._paused = false
	self._active = false
	schedRemove(self)
	local group = self._group
	if group ~= false then
		groupRemoveTrack(group, self)
		self._group = false
	end
	self._onUpdate = false
	self._onComplete = false
	self._curve = false
	self._from = nil
	self._to = nil
	self._current = nil
end

--------------------------------------------------------------------------------
-- Spring Track Class
--------------------------------------------------------------------------------

local SpringTrack = {}
SpringTrack.__index = SpringTrack

function SpringTrack:Get(): any
	return self._current
end

function SpringTrack:IsActive(): boolean
	return self._active
end

function SpringTrack:SetTarget(to: any)
	if self._destroyed then
		return
	end
	local group = self._group
	if group ~= false and group._destroyed then
		self:Destroy()
		return
	end
	if detectType(to) ~= self._typeTag then
		error("Movere: SetTarget value type does not match spring type", 2)
	end
	local problem = finiteValueError(self._typeTag, to, "SetTarget")
	if problem then
		error(problem, 2)
	end

	self._version += 1
	self._to = to
	if self._typeTag ~= TYPE_CFRAME then
		self._tx, self._ty, self._tz, self._tw = unpack4(self._typeTag, to)
	else
		local cf = self._cf
		local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = to:GetComponents()
		cf[8], cf[9], cf[10] = px, py, pz
		cf[11], cf[12], cf[13], cf[14] = matToQuat(r00, r01, r02, r10, r11, r12, r20, r21, r22)
	end

	local policy, reducedScale = resolvePolicyAndScale(self)
	if policy == "Off" or (policy == "Reduced" and reducedScale == 0) then
		finishTrackAtTarget(self)
		return
	end
	configureSpringCoeffs(self, policy, reducedScale)

	if isSpringAtRest(self) then
		finishTrackAtTarget(self)
		return
	end

	self._active = true
	if group ~= false then
		groupAddTrack(group, self)
	end
	schedAdd(self)
end

function SpringTrack:Impulse(velocity: any)
	if self._destroyed then
		return
	end
	local group = self._group
	if group ~= false and group._destroyed then
		self:Destroy()
		return
	end
	if detectType(velocity) ~= self._typeTag then
		error("Movere: Impulse velocity type does not match spring type", 2)
	end
	local problem = finiteValueError(self._typeTag, velocity, "Impulse")
	if problem then
		error(problem, 2)
	end

	local policy, reducedScale = resolvePolicyAndScale(self)
	if policy == "Off" or (policy == "Reduced" and reducedScale == 0) then
		finishTrackAtTarget(self)
		return
	end
	configureSpringCoeffs(self, policy, reducedScale)

	if self._typeTag ~= TYPE_CFRAME then
		local vx, vy, vz, vw = unpack4(self._typeTag, velocity)
		self._vx += vx
		self._vy += vy
		self._vz += vz
		self._vw += vw
	else
		local cf = self._cf
		local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = velocity:GetComponents()
		local qx, qy, qz, qw = matToQuat(r00, r01, r02, r10, r11, r12, r20, r21, r22)
		local rx, ry, rz = quatErrorLog(qx, qy, qz, qw, 0, 0, 0, 1)
		cf[15] += px
		cf[16] += py
		cf[17] += pz
		cf[18] += rx
		cf[19] += ry
		cf[20] += rz
	end

	if not isSpringAtRest(self) then
		self._version += 1
		self._active = true
		if group ~= false then
			groupAddTrack(group, self)
		end
		schedAdd(self)
	end
end

function SpringTrack:Snap(value: any)
	if self._destroyed then
		return
	end
	if detectType(value) ~= self._typeTag then
		error("Movere: Snap value type does not match spring type", 2)
	end
	local problem = finiteValueError(self._typeTag, value, "Snap")
	if problem then
		error(problem, 2)
	end

	self._version += 1
	self._current = value
	self._to = value
	if self._typeTag ~= TYPE_CFRAME then
		local a, b, c, d = unpack4(self._typeTag, value)
		self._px, self._py, self._pz, self._pw = a, b, c, d
		self._tx, self._ty, self._tz, self._tw = a, b, c, d
		self._vx, self._vy, self._vz, self._vw = 0, 0, 0, 0
	else
		local cf = self._cf
		local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = value:GetComponents()
		local qx, qy, qz, qw = matToQuat(r00, r01, r02, r10, r11, r12, r20, r21, r22)
		cf[1], cf[2], cf[3] = px, py, pz
		cf[4], cf[5], cf[6], cf[7] = qx, qy, qz, qw
		cf[8], cf[9], cf[10] = px, py, pz
		cf[11], cf[12], cf[13], cf[14] = qx, qy, qz, qw
		cf[15], cf[16], cf[17], cf[18], cf[19], cf[20] = 0, 0, 0, 0, 0, 0
	end
	deactivateTrack(self)

	local onUpdate = self._onUpdate
	if onUpdate ~= false then
		callUpdate(onUpdate, value)
	end
end

function SpringTrack:Cancel()
	if self._destroyed then
		return
	end
	self._version += 1
	self._vx, self._vy, self._vz, self._vw = 0, 0, 0, 0
	local cf = self._cf
	if cf ~= false then
		cf[15], cf[16], cf[17], cf[18], cf[19], cf[20] = 0, 0, 0, 0, 0, 0
	end
	deactivateTrack(self)
end

function SpringTrack:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._version += 1
	self._active = false
	schedRemove(self)
	local group = self._group
	if group ~= false then
		groupRemoveTrack(group, self)
		self._group = false
	end
	self._onUpdate = false
	self._onComplete = false
	self._cf = false
	self._to = nil
	self._current = nil
end

--------------------------------------------------------------------------------
-- Constructors (Tween & Spring)
--------------------------------------------------------------------------------

local function createTween(options: any, group: any): (any, string?)
	if type(options) ~= "table" then
		return nil, "Movere.tween: options must be a table"
	end
	local fromVal = options.from
	local toVal = options.to
	local typeTag = detectType(fromVal)
	if typeTag == 0 then
		return nil, `Movere.tween: unsupported Animatable type ({typeof(fromVal)})`
	end
	if detectType(toVal) ~= typeTag then
		return nil, `Movere.tween: from ({typeof(fromVal)}) and to ({typeof(toVal)}) must have the same type`
	end
	local problem = finiteValueError(typeTag, fromVal, "from") or finiteValueError(typeTag, toVal, "to")
	if problem then
		return nil, problem
	end

	local duration = options.duration
	if not isFinite(duration) or duration < 0 then
		return nil, "Movere.tween: duration must be a finite number >= 0"
	end

	local delay = options.delay
	if delay == nil then
		delay = 0
	elseif not isFinite(delay) or delay < 0 then
		return nil, "Movere.tween: delay must be a finite number >= 0"
	end

	local curve = options.curve
	if curve == nil then
		curve = linearCurve
	elseif type(curve) ~= "function" then
		return nil, "Movere.tween: curve must be a function"
	end

	local onUpdate = options.onUpdate
	if type(onUpdate) ~= "function" then
		return nil, "Movere.tween: onUpdate must be a function"
	end

	local onComplete = options.onComplete
	if onComplete ~= nil and type(onComplete) ~= "function" then
		return nil, "Movere.tween: onComplete must be a function or nil"
	end

	local explicitPolicy = options.policy
	if explicitPolicy ~= nil then
		local problem = policyError(explicitPolicy, "tween")
		if problem then
			return nil, problem
		end
	end

	local fx, fy, fz, fw = 0, 0, 0, 0
	local tx, ty, tz, tw = 0, 0, 0, 0
	if typeTag ~= TYPE_CFRAME then
		fx, fy, fz, fw = unpack4(typeTag, fromVal)
		tx, ty, tz, tw = unpack4(typeTag, toVal)
	end

	if group ~= false and group._destroyed then
		return setmetatable({
			_kind = KIND_TWEEN,
			_typeTag = typeTag,
			_active = false,
			_paused = false,
			_destroyed = true,
			_version = 1,
			_schedIdx = 0,
			_groupIdx = 0,
			_bornStep = 0,
			_group = false,
			_policy = false,
			_from = nil,
			_to = nil,
			_current = nil,
			_fx = 0,
			_fy = 0,
			_fz = 0,
			_fw = 0,
			_tx = 0,
			_ty = 0,
			_tz = 0,
			_tw = 0,
			_baseDuration = 0,
			_duration = 0,
			_elapsed = 0,
			_delay = 0,
			_curve = false,
			_onUpdate = false,
			_onComplete = false,
		}, TweenTrack), nil
	end

	local track = setmetatable({
		_kind = KIND_TWEEN,
		_typeTag = typeTag,
		_active = false,
		_paused = false,
		_destroyed = false,
		_version = 0,
		_schedIdx = 0,
		_groupIdx = 0,
		_bornStep = 0,
		_group = group,
		_policy = if explicitPolicy ~= nil then explicitPolicy else false,
		_from = fromVal,
		_to = toVal,
		_current = fromVal,
		_fx = fx,
		_fy = fy,
		_fz = fz,
		_fw = fw,
		_tx = tx,
		_ty = ty,
		_tz = tz,
		_tw = tw,
		_baseDuration = duration,
		_duration = duration,
		_elapsed = 0,
		_delay = delay,
		_curve = curve,
		_onUpdate = onUpdate,
		_onComplete = if onComplete ~= nil then onComplete else false,
	}, TweenTrack)

	local policy, reducedScale = resolvePolicyAndScale(track)
	if policy == "Off" or (policy == "Reduced" and reducedScale == 0) then
		track._duration = 0
		track._delay = 0
		finishTrackAtTarget(track)
		return track, nil
	end

	local effDuration = if policy == "Reduced" then duration * reducedScale else duration
	local effDelay = if policy == "Reduced" then delay * reducedScale else delay
	track._duration = effDuration
	track._delay = effDelay

	if effDuration == 0 and effDelay == 0 then
		finishTrackAtTarget(track)
		return track, nil
	end

	track._active = true
	if group ~= false then
		groupAddTrack(group, track)
	end
	schedAdd(track)
	return track, nil
end

local function createSpring(options: any, group: any): (any, string?)
	if type(options) ~= "table" then
		return nil, "Movere.spring: options must be a table"
	end
	local fromVal = options.from
	local toVal = options.to
	local typeTag = detectType(fromVal)
	if typeTag == 0 then
		return nil, `Movere.spring: unsupported Animatable type ({typeof(fromVal)})`
	end
	if detectType(toVal) ~= typeTag then
		return nil, `Movere.spring: from ({typeof(fromVal)}) and to ({typeof(toVal)}) must have the same type`
	end
	local problem = finiteValueError(typeTag, fromVal, "from") or finiteValueError(typeTag, toVal, "to")
	if problem then
		return nil, problem
	end

	local baseOmega: number
	if options.frequency ~= nil then
		if not isFinite(options.frequency) or options.frequency <= 0 then
			return nil, "Movere.spring: frequency must be a finite number > 0"
		end
		baseOmega = TWO_PI * options.frequency
	elseif options.stiffness ~= nil then
		if not isFinite(options.stiffness) or options.stiffness <= 0 then
			return nil, "Movere.spring: stiffness must be a finite number > 0"
		end
		baseOmega = math.sqrt(options.stiffness)
	else
		baseOmega = TWO_PI * DEFAULT_SPRING_FREQUENCY
	end

	local dampingRatio = options.dampingRatio
	if dampingRatio == nil then
		dampingRatio = DEFAULT_SPRING_DAMPING
	elseif not isFinite(dampingRatio) or dampingRatio < 0 then
		return nil, "Movere.spring: dampingRatio must be a finite number >= 0"
	elseif dampingRatio > MAX_DAMPING_RATIO then
		dampingRatio = MAX_DAMPING_RATIO
	end

	local precision = options.precision
	if precision == nil then
		precision = DEFAULT_SPRING_PRECISION
	elseif not isFinite(precision) or precision <= 0 then
		return nil, "Movere.spring: precision must be a finite number > 0"
	end

	local onUpdate = options.onUpdate
	if type(onUpdate) ~= "function" then
		return nil, "Movere.spring: onUpdate must be a function"
	end

	local onComplete = options.onComplete
	if onComplete ~= nil and type(onComplete) ~= "function" then
		return nil, "Movere.spring: onComplete must be a function or nil"
	end

	local explicitPolicy = options.policy
	if explicitPolicy ~= nil then
		local problem = policyError(explicitPolicy, "spring")
		if problem then
			return nil, problem
		end
	end

	if group ~= false and group._destroyed then
		return setmetatable({
			_kind = KIND_SPRING,
			_typeTag = typeTag,
			_active = false,
			_paused = false,
			_destroyed = true,
			_version = 1,
			_schedIdx = 0,
			_groupIdx = 0,
			_bornStep = 0,
			_group = false,
			_policy = false,
			_to = nil,
			_current = nil,
			_px = 0,
			_py = 0,
			_pz = 0,
			_pw = 0,
			_tx = 0,
			_ty = 0,
			_tz = 0,
			_tw = 0,
			_vx = 0,
			_vy = 0,
			_vz = 0,
			_vw = 0,
			_cf = false,
			_baseOmega = baseOmega,
			_baseZeta = dampingRatio,
			_precision = precision,
			_omega = baseOmega,
			_zeta = dampingRatio,
			_omegaSq = baseOmega * baseOmega,
			_velEps = precision * baseOmega,
			_sMode = SPRING_CRITICAL,
			_sA = 0,
			_sB = 0,
			_sC = 0,
			_sD = 0,
			_onUpdate = false,
			_onComplete = false,
		}, SpringTrack), nil
	end

	local px, py, pz, pw = 0, 0, 0, 0
	local tx, ty, tz, tw = 0, 0, 0, 0
	local cfState: any = false
	if typeTag ~= TYPE_CFRAME then
		px, py, pz, pw = unpack4(typeTag, fromVal)
		tx, ty, tz, tw = unpack4(typeTag, toVal)
	else
		local fpx, fpy, fpz, fr00, fr01, fr02, fr10, fr11, fr12, fr20, fr21, fr22 = fromVal:GetComponents()
		local fqx, fqy, fqz, fqw = matToQuat(fr00, fr01, fr02, fr10, fr11, fr12, fr20, fr21, fr22)
		local tpx, tpy, tpz, tr00, tr01, tr02, tr10, tr11, tr12, tr20, tr21, tr22 = toVal:GetComponents()
		local tqx, tqy, tqz, tqw = matToQuat(tr00, tr01, tr02, tr10, tr11, tr12, tr20, tr21, tr22)
		cfState = {
			fpx,
			fpy,
			fpz,
			fqx,
			fqy,
			fqz,
			fqw,
			tpx,
			tpy,
			tpz,
			tqx,
			tqy,
			tqz,
			tqw,
			0,
			0,
			0,
			0,
			0,
			0,
		}
	end

	local track = setmetatable({
		_kind = KIND_SPRING,
		_typeTag = typeTag,
		_active = false,
		_paused = false,
		_destroyed = false,
		_version = 0,
		_schedIdx = 0,
		_groupIdx = 0,
		_bornStep = 0,
		_group = group,
		_policy = if explicitPolicy ~= nil then explicitPolicy else false,
		_to = toVal,
		_current = fromVal,
		_px = px,
		_py = py,
		_pz = pz,
		_pw = pw,
		_tx = tx,
		_ty = ty,
		_tz = tz,
		_tw = tw,
		_vx = 0,
		_vy = 0,
		_vz = 0,
		_vw = 0,
		_cf = cfState,
		_baseOmega = baseOmega,
		_baseZeta = dampingRatio,
		_precision = precision,
		_omega = baseOmega,
		_zeta = dampingRatio,
		_omegaSq = baseOmega * baseOmega,
		_velEps = precision * baseOmega,
		_sMode = SPRING_CRITICAL,
		_sA = 0,
		_sB = 0,
		_sC = 0,
		_sD = 0,
		_onUpdate = onUpdate,
		_onComplete = if onComplete ~= nil then onComplete else false,
	}, SpringTrack)

	local policy, reducedScale = resolvePolicyAndScale(track)
	if policy == "Off" or (policy == "Reduced" and reducedScale == 0) then
		finishTrackAtTarget(track)
		return track, nil
	end

	configureSpringCoeffs(track, policy, reducedScale)
	if isSpringAtRest(track) then
		finishTrackAtTarget(track)
		return track, nil
	end

	track._active = true
	if group ~= false then
		groupAddTrack(group, track)
	end
	schedAdd(track)
	return track, nil
end

--------------------------------------------------------------------------------
-- Group Class
--------------------------------------------------------------------------------

local Group = {}
Group.__index = Group

function Group:Tween(options: any): any
	local track, problem = createTween(options, self)
	if problem then
		error(problem, 2)
	end
	return track
end

function Group:Spring(options: any): any
	local track, problem = createSpring(options, self)
	if problem then
		error(problem, 2)
	end
	return track
end

function Group:GetPolicy(): string
	if self._policy ~= false then
		return self._policy
	end
	return globalPolicy
end

function Group:SetPolicy(policy: string)
	local problem = policyError(policy, "Group:SetPolicy")
	if problem then
		error(problem, 2)
	end
	if self._destroyed then
		return
	end
	self._policy = policy
	if policy == "Off" and self._count > 0 then
		local n = self._count
		local snap = table.create(n)
		local tracks = self._tracks
		for i = 1, n do
			snap[i] = tracks[i]
		end
		for i = 1, n do
			local tr = snap[i]
			if tr._groupIdx ~= 0 and tr._policy == false and not tr._destroyed then
				finishTrackAtTarget(tr)
			end
		end
	end
end

function Group:Step(dt: number)
	if self._destroyed then
		return
	end
	if type(dt) ~= "number" or dt ~= dt or dt <= 0 then
		return
	end
	local n = self._count
	if n == 0 then
		return
	end

	stepId += 1
	local myStep = stepId
	local buf: { any }
	local useShared = stepDepth == 0
	if useShared then
		buf = stepBuf
	else
		buf = table.create(n)
	end
	local tracks = self._tracks
	for i = 1, n do
		buf[i] = tracks[i]
	end
	stepDepth += 1
	for i = 1, n do
		local tr = buf[i]
		buf[i] = nil
		if tr._groupIdx ~= 0 and tr._active and tr._bornStep < myStep then
			stepTrack(tr, dt)
		end
	end
	stepDepth -= 1
end

function Group:CancelAll()
	if self._destroyed then
		return
	end
	local tracks = self._tracks
	while self._count > 0 do
		local tr = tracks[self._count]
		tr:Cancel()
	end
end

function Group:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	local tracks = self._tracks
	while self._count > 0 do
		local tr = tracks[self._count]
		tr:Destroy()
	end
	table.clear(tracks)
end

--------------------------------------------------------------------------------
-- Public Module Functions
--------------------------------------------------------------------------------

function Movere.tween(options: any): any
	local track, problem = createTween(options, false)
	if problem then
		error(problem, 2)
	end
	return track
end

function Movere.spring(options: any): any
	local track, problem = createSpring(options, false)
	if problem then
		error(problem, 2)
	end
	return track
end

function Movere.group(options: any?): any
	local explicitPolicy: any = false
	local reducedScale: any = false
	local autoStep = true
	if options ~= nil then
		if type(options) ~= "table" then
			error("Movere.group: options must be a table or nil", 2)
		end
		if options.policy ~= nil then
			local problem = policyError(options.policy, "group")
			if problem then
				error(problem, 2)
			end
			explicitPolicy = options.policy
		end
		if options.reducedScale ~= nil then
			if not isFinite(options.reducedScale) or options.reducedScale < 0 or options.reducedScale > 1 then
				error("Movere.group: reducedScale must be a finite number in [0, 1]", 2)
			end
			reducedScale = options.reducedScale
		end
		if options.autoStep ~= nil then
			if type(options.autoStep) ~= "boolean" then
				error("Movere.group: autoStep must be a boolean", 2)
			end
			autoStep = options.autoStep
		end
	end

	return setmetatable({
		_policy = explicitPolicy,
		_reducedScale = reducedScale,
		_autoStep = autoStep,
		_tracks = {},
		_count = 0,
		_destroyed = false,
	}, Group)
end

function Movere.step(dt: number)
	if type(dt) ~= "number" or dt ~= dt or dt <= 0 then
		return
	end
	local n = activeCount
	if n == 0 then
		return
	end

	stepId += 1
	local myStep = stepId
	local buf: { any }
	local useShared = stepDepth == 0
	if useShared then
		buf = stepBuf
	else
		buf = table.create(n)
	end
	for i = 1, n do
		buf[i] = activeTracks[i]
	end
	stepDepth += 1
	for i = 1, n do
		local tr = buf[i]
		buf[i] = nil
		if tr._schedIdx ~= 0 and tr._bornStep < myStep then
			stepTrack(tr, dt)
		end
	end
	stepDepth -= 1
end

function Movere.setPolicy(policy: string)
	local problem = policyError(policy, "setPolicy")
	if problem then
		error(problem, 2)
	end
	globalPolicy = policy
	if policy == "Off" and activeCount > 0 then
		local n = activeCount
		local snap = table.create(n)
		for i = 1, n do
			snap[i] = activeTracks[i]
		end
		for i = 1, n do
			local tr = snap[i]
			if tr._schedIdx ~= 0 and tr._policy == false and not tr._destroyed then
				local grp = tr._group
				if grp == false or grp._policy == false then
					finishTrackAtTarget(tr)
				end
			end
		end
	end
end

function Movere.getPolicy(): string
	return globalPolicy
end

function Movere.setReducedScale(scale: number)
	if not isFinite(scale) or scale < 0 or scale > 1 then
		error("Movere.setReducedScale: scale must be a finite number in [0, 1]", 2)
	end
	globalReducedScale = scale
end

function Movere.getReducedScale(): number
	return globalReducedScale
end

function Movere.activeCount(): number
	return activeCount
end

--------------------------------------------------------------------------------
-- Public Type Exports
--------------------------------------------------------------------------------

export type MotionPolicy = "Full" | "Reduced" | "Off"

export type Curve = (t: number) -> number

export type Animatable = number | Vector2 | Vector3 | UDim | UDim2 | Color3 | CFrame

export type TweenOptions<T = Animatable> = {
	from: T,
	to: T,
	duration: number,
	curve: Curve?,
	delay: number?,
	policy: MotionPolicy?,
	onUpdate: (value: T) -> (),
	onComplete: (() -> ())?,
}

export type SpringOptions<T = Animatable> = {
	from: T,
	to: T,
	frequency: number?,
	stiffness: number?,
	dampingRatio: number?,
	precision: number?,
	policy: MotionPolicy?,
	onUpdate: (value: T) -> (),
	onComplete: (() -> ())?,
}

export type Track<T = Animatable> = {
	Get: (self: Track<T>) -> T,
	SetTarget: (self: Track<T>, to: T, duration: number?, curve: Curve?) -> (),
	Pause: (self: Track<T>) -> (),
	Resume: (self: Track<T>) -> (),
	Snap: (self: Track<T>, value: T) -> (),
	IsActive: (self: Track<T>) -> boolean,
	Cancel: (self: Track<T>) -> (),
	Destroy: (self: Track<T>) -> (),
}

export type SpringTrack<T = Animatable> = {
	Get: (self: SpringTrack<T>) -> T,
	SetTarget: (self: SpringTrack<T>, to: T) -> (),
	Impulse: (self: SpringTrack<T>, velocity: T) -> (),
	Snap: (self: SpringTrack<T>, value: T) -> (),
	IsActive: (self: SpringTrack<T>) -> boolean,
	Cancel: (self: SpringTrack<T>) -> (),
	Destroy: (self: SpringTrack<T>) -> (),
}

export type GroupOptions = {
	policy: MotionPolicy?,
	reducedScale: number?,
	autoStep: boolean?,
}

-- One overload per animatable type, so `from` alone fixes the track's type.
export type TweenFn =
	((options: TweenOptions<number>) -> Track<number>)
	& ((options: TweenOptions<Vector2>) -> Track<Vector2>)
	& ((options: TweenOptions<Vector3>) -> Track<Vector3>)
	& ((options: TweenOptions<UDim>) -> Track<UDim>)
	& ((options: TweenOptions<UDim2>) -> Track<UDim2>)
	& ((options: TweenOptions<Color3>) -> Track<Color3>)
	& ((options: TweenOptions<CFrame>) -> Track<CFrame>)

-- One overload per animatable type, so `from` alone fixes the track's type.
export type SpringFn =
	((options: SpringOptions<number>) -> SpringTrack<number>)
	& ((options: SpringOptions<Vector2>) -> SpringTrack<Vector2>)
	& ((options: SpringOptions<Vector3>) -> SpringTrack<Vector3>)
	& ((options: SpringOptions<UDim>) -> SpringTrack<UDim>)
	& ((options: SpringOptions<UDim2>) -> SpringTrack<UDim2>)
	& ((options: SpringOptions<Color3>) -> SpringTrack<Color3>)
	& ((options: SpringOptions<CFrame>) -> SpringTrack<CFrame>)

-- One overload per animatable type, so `from` alone fixes the track's type.
export type GroupTweenFn =
	((self: any, options: TweenOptions<number>) -> Track<number>)
	& ((self: any, options: TweenOptions<Vector2>) -> Track<Vector2>)
	& ((self: any, options: TweenOptions<Vector3>) -> Track<Vector3>)
	& ((self: any, options: TweenOptions<UDim>) -> Track<UDim>)
	& ((self: any, options: TweenOptions<UDim2>) -> Track<UDim2>)
	& ((self: any, options: TweenOptions<Color3>) -> Track<Color3>)
	& ((self: any, options: TweenOptions<CFrame>) -> Track<CFrame>)

-- One overload per animatable type, so `from` alone fixes the track's type.
export type GroupSpringFn =
	((self: any, options: SpringOptions<number>) -> SpringTrack<number>)
	& ((self: any, options: SpringOptions<Vector2>) -> SpringTrack<Vector2>)
	& ((self: any, options: SpringOptions<Vector3>) -> SpringTrack<Vector3>)
	& ((self: any, options: SpringOptions<UDim>) -> SpringTrack<UDim>)
	& ((self: any, options: SpringOptions<UDim2>) -> SpringTrack<UDim2>)
	& ((self: any, options: SpringOptions<Color3>) -> SpringTrack<Color3>)
	& ((self: any, options: SpringOptions<CFrame>) -> SpringTrack<CFrame>)

export type Group = {
	Tween: GroupTweenFn,
	Spring: GroupSpringFn,
	SetPolicy: (self: Group, policy: MotionPolicy) -> (),
	GetPolicy: (self: Group) -> MotionPolicy,
	Step: (self: Group, dt: number) -> (),
	CancelAll: (self: Group) -> (),
	Destroy: (self: Group) -> (),
}

export type Curves = {
	Linear: Curve,
	EaseIn: Curve,
	EaseOut: Curve,
	EaseInOut: Curve,
	Decelerate: Curve,
	Accelerate: Curve,
	Standard: Curve,
}

export type Movere = {
	VERSION: string,
	Curves: Curves,
	bezier: (x1: number, y1: number, x2: number, y2: number) -> Curve,
	tween: TweenFn,
	spring: SpringFn,
	group: (options: GroupOptions?) -> Group,
	step: (dt: number) -> (),
	setPolicy: (policy: MotionPolicy) -> (),
	getPolicy: () -> MotionPolicy,
	setReducedScale: (scale: number) -> (),
	getReducedScale: () -> number,
	activeCount: () -> number,
}

return (Movere :: any) :: Movere
