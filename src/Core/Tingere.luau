--!native
--!optimize 2
--!strict
-- Tingere: fast, strictly typed color science, OKLab/OKLCH perceptual mixing,
-- WCAG 2.1 contrast solving, and accessible palette ramp generation for Roblox
-- and Luau. https://github.com/struere/tingere (MIT)

export type RGB = {
	r: number,
	g: number,
	b: number,
}

export type HSL = {
	h: number,
	s: number,
	l: number,
}

export type OKLab = {
	L: number,
	a: number,
	b: number,
}

export type OKLCH = {
	L: number,
	C: number,
	H: number,
}

export type Ramp = {
	Dark3: Color3,
	Dark2: Color3,
	Dark1: Color3,
	Base: Color3,
	Light1: Color3,
	Light2: Color3,
	Light3: Color3,
}

export type RampOptions = {
	lightnessStep: number?,
	darkStep: number?,
	lightStep: number?,
	chromaScale: number?,
	darkChromaScale: number?,
	lightChromaScale: number?,
	minLightness: number?,
	maxLightness: number?,
}

export type Tingere = {
	VERSION: string,

	-- Hex & channel codecs
	fromHex: (hex: string) -> Color3,
	tryFromHex: (hex: string) -> Color3?,
	toHex: (color: Color3, hash: boolean?) -> string,

	-- Linear sRGB (IEC 61966-2-1)
	toLinear: (channel: number) -> number,
	fromLinear: (channel: number) -> number,
	colorToLinear: (color: Color3) -> (number, number, number),
	colorFromLinear: (r: number, g: number, b: number) -> Color3,

	-- HSL
	toHSL: (color: Color3) -> (number, number, number),
	fromHSL: (h: number, s: number, l: number) -> Color3,

	-- OKLab & OKLCH (Bjorn Ottosson)
	toOKLab: (color: Color3) -> (number, number, number),
	fromOKLab: (L: number, a: number, b: number) -> Color3,
	toOKLCH: (color: Color3) -> (number, number, number),
	fromOKLCH: (L: number, C: number, H: number) -> Color3,

	-- Perceptual operations & compositing
	over: (background: Color3, foreground: Color3, alpha: number) -> Color3,
	mixOKLab: (a: Color3, b: Color3, t: number) -> Color3,
	mixOKLCH: (a: Color3, b: Color3, t: number) -> Color3,
	lighten: (color: Color3, amount: number) -> Color3,
	darken: (color: Color3, amount: number) -> Color3,
	saturate: (color: Color3, amount: number) -> Color3,
	desaturate: (color: Color3, amount: number) -> Color3,
	shiftHue: (color: Color3, degrees: number) -> Color3,

	-- WCAG 2.1 accessibility
	luminance: (color: Color3) -> number,
	contrastRatio: (a: Color3, b: Color3) -> number,
	meetsAA: (fg: Color3, bg: Color3, largeText: boolean?) -> boolean,
	meetsAAA: (fg: Color3, bg: Color3, largeText: boolean?) -> boolean,
	pickInk: (bg: Color3, darkInk: Color3?, lightInk: Color3?) -> Color3,
	ensureContrast: (fg: Color3, bg: Color3, minRatio: number?) -> Color3,

	-- Accessible palette ramps
	ramp: (accent: Color3, options: RampOptions?) -> Ramp,
}

local abs = math.abs
local atan2 = math.atan2
local cos = math.cos
local floor = math.floor
local min = math.min
local sin = math.sin
local sqrt = math.sqrt
local sbyte = string.byte
local sformat = string.format
local color3New = Color3.new

local INV_GAMMA = 1 / 2.4
local THIRD = 1 / 3
local DEG_TO_RAD = math.pi / 180
local RAD_TO_DEG = 180 / math.pi
local ACHROMATIC_EPS = 1e-6
local GAMUT_EPS = 1e-6
local MAX_SRGB_CHROMA = 0.4
local GAMUT_SEARCH_ITERS = 16
local CONTRAST_SEARCH_ITERS = 18

local BLACK = color3New(0, 0, 0)
local WHITE = color3New(1, 1, 1)

local function clamp01(x: number): number
	if x >= 1 then
		return 1
	elseif x > 0 then
		return x
	end
	return 0
end

local HEX_NIBBLES = buffer.create(256)
buffer.fill(HEX_NIBBLES, 0, 255, 256)
for n = 0, 9 do
	buffer.writeu8(HEX_NIBBLES, 48 + n, n)
end
for n = 0, 5 do
	buffer.writeu8(HEX_NIBBLES, 65 + n, 10 + n)
	buffer.writeu8(HEX_NIBBLES, 97 + n, 10 + n)
end

local function hexNibble(b: number): number
	return buffer.readu8(HEX_NIBBLES, b)
end

local function parseHex(hex: string): Color3?
	if type(hex) ~= "string" then
		return nil
	end
	local len = #hex
	local offset = 1
	if len > 0 and sbyte(hex, 1) == 35 then
		offset = 2
		len -= 1
	end
	if len == 6 then
		local r1 = hexNibble(sbyte(hex, offset))
		local r2 = hexNibble(sbyte(hex, offset + 1))
		local g1 = hexNibble(sbyte(hex, offset + 2))
		local g2 = hexNibble(sbyte(hex, offset + 3))
		local b1 = hexNibble(sbyte(hex, offset + 4))
		local b2 = hexNibble(sbyte(hex, offset + 5))
		if r1 == 255 or r2 == 255 or g1 == 255 or g2 == 255 or b1 == 255 or b2 == 255 then
			return nil
		end
		return color3New((r1 * 16 + r2) / 255, (g1 * 16 + g2) / 255, (b1 * 16 + b2) / 255)
	elseif len == 3 then
		local r = hexNibble(sbyte(hex, offset))
		local g = hexNibble(sbyte(hex, offset + 1))
		local b = hexNibble(sbyte(hex, offset + 2))
		if r == 255 or g == 255 or b == 255 then
			return nil
		end
		return color3New((r * 17) / 255, (g * 17) / 255, (b * 17) / 255)
	end
	return nil
end

-- Exact IEC 61966-2-1 sRGB transfer functions.
local function toLinear(channel: number): number
	if channel <= 0 then
		return 0
	elseif channel <= 0.04045 then
		return channel / 12.92
	end
	return ((channel + 0.055) / 1.055) ^ 2.4
end

local function fromLinear(channel: number): number
	if channel <= 0 then
		return 0
	elseif channel <= 0.0031308 then
		return channel * 12.92
	end
	return 1.055 * (channel ^ INV_GAMMA) - 0.055
end

local function fromLinearClamped(channel: number): number
	if channel <= 0 then
		return 0
	elseif channel >= 1 then
		return 1
	elseif channel <= 0.0031308 then
		return channel * 12.92
	end
	return 1.055 * (channel ^ INV_GAMMA) - 0.055
end

local function colorToLinear(color: Color3): (number, number, number)
	return toLinear(color.R), toLinear(color.G), toLinear(color.B)
end

local function colorFromLinear(r: number, g: number, b: number): Color3
	return color3New(fromLinearClamped(r), fromLinearClamped(g), fromLinearClamped(b))
end

-- OKLab (Bjorn Ottosson exact matrices).
local function linearToOKLab(r: number, g: number, b: number): (number, number, number)
	local l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
	local m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
	local s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b

	local l_ = if l > 0 then l ^ THIRD else 0
	local m_ = if m > 0 then m ^ THIRD else 0
	local s_ = if s > 0 then s ^ THIRD else 0

	local L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
	local a = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
	local bv = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
	return L, a, bv
end

local function toOKLab(color: Color3): (number, number, number)
	return linearToOKLab(toLinear(clamp01(color.R)), toLinear(clamp01(color.G)), toLinear(clamp01(color.B)))
end

local function fromOKLab(L: number, a: number, b: number): Color3
	local l_ = L + 0.3963377774 * a + 0.2158037573 * b
	local m_ = L - 0.1055613458 * a - 0.0638541728 * b
	local s_ = L - 0.0894841775 * a - 1.2914855480 * b

	local l = l_ * l_ * l_
	local m = m_ * m_ * m_
	local s = s_ * s_ * s_

	local r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
	local g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
	local bv = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
	return color3New(fromLinearClamped(r), fromLinearClamped(g), fromLinearClamped(bv))
end

local function toOKLCH(color: Color3): (number, number, number)
	local L, a, b = toOKLab(color)
	local C = sqrt(a * a + b * b)
	if C < ACHROMATIC_EPS then
		return L, 0, 0
	end
	local H = atan2(b, a) * RAD_TO_DEG
	if H < 0 then
		H += 360
	end
	if H >= 360 then
		H = 0
	end
	return L, C, H
end

-- Chroma and the hue as a unit LMS' direction, for callers that keep the hue. a / C and
-- b / C are its cosine and sine, so no angle is needed. A gray gets hue 0, as in toOKLCH.
local function chromaRay(a: number, b: number): (number, number, number, number)
	local C = sqrt(a * a + b * b)
	if C < ACHROMATIC_EPS then
		return 0, 0.3963377774, -0.1055613458, -0.0894841775
	end
	local cosH = a / C
	local sinH = b / C
	return C,
		0.3963377774 * cosH + 0.2158037573 * sinH,
		-0.1055613458 * cosH - 0.0638541728 * sinH,
		-0.0894841775 * cosH - 1.2914855480 * sinH
end

-- Maps (L, C) along a precomputed unit-hue LMS' direction (dl, dm, ds) into
-- the linear sRGB cube [0, 1]^3 by smooth chroma reduction at constant L and H.
-- Also returns the chroma it kept.
local function oklchToLinearGamut(
	L: number,
	C: number,
	dl: number,
	dm: number,
	ds: number
): (number, number, number, number)
	if L <= 0 then
		return 0, 0, 0, 0
	elseif L >= 1 then
		return 1, 1, 1, 0
	end
	if C <= 0 then
		local gray = L * L * L
		return gray, gray, gray, 0
	end

	-- Fast path: test requested chroma directly before searching.
	local l_ = L + C * dl
	local m_ = L + C * dm
	local s_ = L + C * ds
	if l_ >= -GAMUT_EPS and m_ >= -GAMUT_EPS and s_ >= -GAMUT_EPS then
		local l = l_ * l_ * l_
		local m = m_ * m_ * m_
		local s = s_ * s_ * s_
		local r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
		local g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
		local b = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
		if
			r >= -GAMUT_EPS
			and r <= 1 + GAMUT_EPS
			and g >= -GAMUT_EPS
			and g <= 1 + GAMUT_EPS
			and b >= -GAMUT_EPS
			and b <= 1 + GAMUT_EPS
		then
			return clamp01(r), clamp01(g), clamp01(b), C
		end
	end

	-- Out of gamut: binary search chroma in [0, min(C, MAX_SRGB_CHROMA)].
	local lo = 0
	local hi = if C > MAX_SRGB_CHROMA then MAX_SRGB_CHROMA else C
	local gray = L * L * L
	local bestR, bestG, bestB = gray, gray, gray

	for _ = 1, GAMUT_SEARCH_ITERS do
		local mid = (lo + hi) * 0.5
		local tl = L + mid * dl
		local tm = L + mid * dm
		local ts = L + mid * ds
		if tl >= 0 and tm >= 0 and ts >= 0 then
			local l = tl * tl * tl
			local m = tm * tm * tm
			local s = ts * ts * ts
			local r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
			local g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
			local b = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
			if r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1 then
				lo = mid
				bestR, bestG, bestB = r, g, b
			else
				hi = mid
			end
		else
			hi = mid
		end
	end

	return bestR, bestG, bestB, lo
end

local function fromRay(L: number, C: number, dl: number, dm: number, ds: number): Color3
	if L <= 0 then
		return BLACK
	elseif L >= 1 then
		return WHITE
	end
	if C <= 0 then
		local v = fromLinearClamped(L * L * L)
		return color3New(v, v, v)
	end
	local r, g, b = oklchToLinearGamut(L, C, dl, dm, ds)
	return color3New(fromLinearClamped(r), fromLinearClamped(g), fromLinearClamped(b))
end

local function fromOKLCH(L: number, C: number, H: number): Color3
	local rad = H * DEG_TO_RAD
	local cosH = cos(rad)
	local sinH = sin(rad)
	local dl = 0.3963377774 * cosH + 0.2158037573 * sinH
	local dm = -0.1055613458 * cosH - 0.0638541728 * sinH
	local ds = -0.0894841775 * cosH - 1.2914855480 * sinH
	return fromRay(L, C, dl, dm, ds)
end

-- Exact WCAG 2.1 relative luminance and contrast ratio.
local function luminance(color: Color3): number
	local r = toLinear(clamp01(color.R))
	local g = toLinear(clamp01(color.G))
	local b = toLinear(clamp01(color.B))
	return 0.2126 * r + 0.7152 * g + 0.0722 * b
end

local function contrastFromLuminance(la: number, lb: number): number
	if la < lb then
		return (lb + 0.05) / (la + 0.05)
	end
	return (la + 0.05) / (lb + 0.05)
end

local function contrastRatio(a: Color3, b: Color3): number
	return contrastFromLuminance(luminance(a), luminance(b))
end

local function pickInk(bg: Color3, darkInk: Color3?, lightInk: Color3?): Color3
	local dark = darkInk or BLACK
	local light = lightInk or WHITE
	local bgLum = luminance(bg)
	local darkContrast = contrastFromLuminance(luminance(dark), bgLum)
	local lightContrast = contrastFromLuminance(luminance(light), bgLum)
	if lightContrast >= darkContrast then
		return light
	end
	return dark
end

local function searchLighter(
	L0: number,
	C0: number,
	dl: number,
	dm: number,
	ds: number,
	minLum: number
): (number, number, number, number)
	local lo = L0
	local hi = 1
	local bestR, bestG, bestB = 1, 1, 1
	for _ = 1, CONTRAST_SEARCH_ITERS do
		local mid = (lo + hi) * 0.5
		local r, g, b = oklchToLinearGamut(mid, C0, dl, dm, ds)
		local lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
		if lum >= minLum then
			hi = mid
			bestR, bestG, bestB = r, g, b
		else
			lo = mid
		end
	end
	return hi, bestR, bestG, bestB
end

local function searchDarker(
	L0: number,
	C0: number,
	dl: number,
	dm: number,
	ds: number,
	maxLum: number
): (number, number, number, number)
	local lo = 0
	local hi = L0
	local bestR, bestG, bestB = 0, 0, 0
	for _ = 1, CONTRAST_SEARCH_ITERS do
		local mid = (lo + hi) * 0.5
		local r, g, b = oklchToLinearGamut(mid, C0, dl, dm, ds)
		local lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
		if lum <= maxLum then
			lo = mid
			bestR, bestG, bestB = r, g, b
		else
			hi = mid
		end
	end
	return lo, bestR, bestG, bestB
end

local function oklchStopColor(L: number, C: number, dl: number, dm: number, ds: number): Color3
	if C < ACHROMATIC_EPS then
		local cl = clamp01(L)
		local v = fromLinearClamped(cl * cl * cl)
		return color3New(v, v, v)
	end
	local r, g, b = oklchToLinearGamut(L, C, dl, dm, ds)
	return color3New(fromLinearClamped(r), fromLinearClamped(g), fromLinearClamped(b))
end

local TingereImpl = {}
TingereImpl.VERSION = "0.1.2"

function TingereImpl.tryFromHex(hex: string): Color3?
	return parseHex(hex)
end

function TingereImpl.fromHex(hex: string): Color3
	local color = parseHex(hex)
	if color == nil then
		error(`Tingere.fromHex: invalid hex color "{tostring(hex)}" (expected #RRGGBB, RRGGBB, #RGB, or RGB)`, 2)
	end
	return color
end

function TingereImpl.toHex(color: Color3, hash: boolean?): string
	local r = floor(clamp01(color.R) * 255 + 0.5)
	local g = floor(clamp01(color.G) * 255 + 0.5)
	local b = floor(clamp01(color.B) * 255 + 0.5)
	if hash == false then
		return sformat("%02X%02X%02X", r, g, b)
	end
	return sformat("#%02X%02X%02X", r, g, b)
end

TingereImpl.toLinear = toLinear
TingereImpl.fromLinear = fromLinear
TingereImpl.colorToLinear = colorToLinear
TingereImpl.colorFromLinear = colorFromLinear

function TingereImpl.toHSL(color: Color3): (number, number, number)
	local r = clamp01(color.R)
	local g = clamp01(color.G)
	local b = clamp01(color.B)

	local maxC = if r > g then (if r > b then r else b) else (if g > b then g else b)
	local minC = if r < g then (if r < b then r else b) else (if g < b then g else b)
	local l = (maxC + minC) * 0.5
	local d = maxC - minC
	if d == 0 then
		return 0, 0, l
	end

	local s = if l > 0.5 then d / (2 - maxC - minC) else d / (maxC + minC)
	if s > 1 then
		s = 1
	end

	local h: number
	if maxC == r then
		h = (g - b) / d + (if g < b then 6 else 0)
	elseif maxC == g then
		h = (b - r) / d + 2
	else
		h = (r - g) / d + 4
	end
	h *= 60
	if h >= 360 then
		h = 0
	end
	return h, s, l
end

function TingereImpl.fromHSL(h: number, s: number, l: number): Color3
	local sc = clamp01(s)
	local lc = clamp01(l)
	if sc == 0 then
		return color3New(lc, lc, lc)
	end
	local hn = h % 360
	if hn ~= hn then
		hn = 0
	end
	local c = (1 - abs(2 * lc - 1)) * sc
	local hp = hn / 60
	local x = c * (1 - abs(hp % 2 - 1))
	local m = lc - c * 0.5
	local r, g, b: number, number, number
	if hp < 1 then
		r, g, b = c, x, 0
	elseif hp < 2 then
		r, g, b = x, c, 0
	elseif hp < 3 then
		r, g, b = 0, c, x
	elseif hp < 4 then
		r, g, b = 0, x, c
	elseif hp < 5 then
		r, g, b = x, 0, c
	else
		r, g, b = c, 0, x
	end
	return color3New(clamp01(r + m), clamp01(g + m), clamp01(b + m))
end

TingereImpl.toOKLab = toOKLab
TingereImpl.fromOKLab = fromOKLab
TingereImpl.toOKLCH = toOKLCH
TingereImpl.fromOKLCH = fromOKLCH

function TingereImpl.over(background: Color3, foreground: Color3, alpha: number): Color3
	if alpha <= 0 then
		return background
	elseif alpha >= 1 then
		return foreground
	end
	local inv = 1 - alpha
	return color3New(
		clamp01(foreground.R * alpha + background.R * inv),
		clamp01(foreground.G * alpha + background.G * inv),
		clamp01(foreground.B * alpha + background.B * inv)
	)
end

function TingereImpl.mixOKLab(a: Color3, b: Color3, t: number): Color3
	if t <= 0 then
		return a
	elseif t >= 1 then
		return b
	end
	local La, aa, ba = toOKLab(a)
	local Lb, ab, bb = toOKLab(b)
	local inv = 1 - t
	return fromOKLab(La * inv + Lb * t, aa * inv + ab * t, ba * inv + bb * t)
end

function TingereImpl.mixOKLCH(a: Color3, b: Color3, t: number): Color3
	if t <= 0 then
		return a
	elseif t >= 1 then
		return b
	end
	local La, Ca, Ha = toOKLCH(a)
	local Lb, Cb, Hb = toOKLCH(b)
	local inv = 1 - t
	local L = La * inv + Lb * t
	local C = Ca * inv + Cb * t

	if Ca < ACHROMATIC_EPS and Cb < ACHROMATIC_EPS then
		return fromOKLCH(L, 0, 0)
	end

	local H: number
	if Ca < ACHROMATIC_EPS then
		H = Hb
	elseif Cb < ACHROMATIC_EPS then
		H = Ha
	else
		local dh = Hb - Ha
		if dh > 180 then
			dh -= 360
		elseif dh < -180 then
			dh += 360
		end
		H = (Ha + dh * t) % 360
	end
	return fromOKLCH(L, C, H)
end

function TingereImpl.lighten(color: Color3, amount: number): Color3
	local L, a, b = toOKLab(color)
	local C, dl, dm, ds = chromaRay(a, b)
	return fromRay(clamp01(L + amount), C, dl, dm, ds)
end

function TingereImpl.darken(color: Color3, amount: number): Color3
	local L, a, b = toOKLab(color)
	local C, dl, dm, ds = chromaRay(a, b)
	return fromRay(clamp01(L - amount), C, dl, dm, ds)
end

function TingereImpl.saturate(color: Color3, amount: number): Color3
	local L, a, b = toOKLab(color)
	local C, dl, dm, ds = chromaRay(a, b)
	local nextC = C + amount
	if nextC <= 0 or L <= 0 or L >= 1 then
		return fromRay(L, 0, dl, dm, ds)
	end
	local r, g, b2, kept = oklchToLinearGamut(L, nextC, dl, dm, ds)
	-- Near blue the gamut has a gap along the chroma axis, and the search can stop below it.
	if amount > 0 and kept < C then
		return color
	end
	return color3New(fromLinearClamped(r), fromLinearClamped(g), fromLinearClamped(b2))
end

function TingereImpl.desaturate(color: Color3, amount: number): Color3
	local L, a, b = toOKLab(color)
	local C, dl, dm, ds = chromaRay(a, b)
	local nextC = C - amount
	if nextC < 0 then
		nextC = 0
	end
	return fromRay(L, nextC, dl, dm, ds)
end

function TingereImpl.shiftHue(color: Color3, degrees: number): Color3
	local L, C, H = toOKLCH(color)
	if C < ACHROMATIC_EPS then
		return color
	end
	return fromOKLCH(L, C, (H + degrees) % 360)
end

TingereImpl.luminance = luminance
TingereImpl.contrastRatio = contrastRatio

function TingereImpl.meetsAA(fg: Color3, bg: Color3, largeText: boolean?): boolean
	return contrastRatio(fg, bg) >= (if largeText then 3.0 else 4.5)
end

function TingereImpl.meetsAAA(fg: Color3, bg: Color3, largeText: boolean?): boolean
	return contrastRatio(fg, bg) >= (if largeText then 4.5 else 7.0)
end

TingereImpl.pickInk = pickInk

function TingereImpl.ensureContrast(fg: Color3, bg: Color3, minRatio: number?): Color3
	local target = if minRatio ~= nil then minRatio else 4.5
	local bgLum = luminance(bg)
	local fgR = toLinear(clamp01(fg.R))
	local fgG = toLinear(clamp01(fg.G))
	local fgB = toLinear(clamp01(fg.B))
	local fgLum = 0.2126 * fgR + 0.7152 * fgG + 0.0722 * fgB
	if contrastFromLuminance(fgLum, bgLum) >= target then
		return fg
	end

	local lightMax = 1.05 / (bgLum + 0.05)
	local darkMax = (bgLum + 0.05) / 0.05
	local canGoLight = lightMax >= target
	local canGoDark = darkMax >= target

	if not canGoLight and not canGoDark then
		return if lightMax >= darkMax then WHITE else BLACK
	end

	local L0, a0, b0 = linearToOKLab(fgR, fgG, fgB)
	local C0, dl, dm, ds = chromaRay(a0, b0)

	-- Small luminance cushion absorbs float32 quantization in Color3.new.
	local minLum = min(1, target * (bgLum + 0.05) - 0.05 + 1e-5)
	local maxLum = (bgLum + 0.05) / target - 0.05 - 1e-5
	if maxLum < 0 then
		maxLum = 0
	end

	local bestR, bestG, bestB: number, number, number
	local fallback: Color3

	if canGoLight and canGoDark then
		local lightL, lr, lg, lb = searchLighter(L0, C0, dl, dm, ds, minLum)
		local darkL, dr, dg, db = searchDarker(L0, C0, dl, dm, ds, maxLum)
		if (lightL - L0) <= (L0 - darkL) then
			bestR, bestG, bestB = lr, lg, lb
			fallback = WHITE
		else
			bestR, bestG, bestB = dr, dg, db
			fallback = BLACK
		end
	elseif canGoLight then
		local _, lr, lg, lb = searchLighter(L0, C0, dl, dm, ds, minLum)
		bestR, bestG, bestB = lr, lg, lb
		fallback = WHITE
	else
		local _, dr, dg, db = searchDarker(L0, C0, dl, dm, ds, maxLum)
		bestR, bestG, bestB = dr, dg, db
		fallback = BLACK
	end

	local result = color3New(fromLinearClamped(bestR), fromLinearClamped(bestG), fromLinearClamped(bestB))
	if contrastFromLuminance(luminance(result), bgLum) < target then
		return fallback
	end
	return result
end

function TingereImpl.ramp(accent: Color3, options: RampOptions?): Ramp
	local baseStep = if options and options.lightnessStep ~= nil then options.lightnessStep else 0.10
	local darkStepReq = if options and options.darkStep ~= nil then options.darkStep else baseStep
	local lightStepReq = if options and options.lightStep ~= nil then options.lightStep else baseStep

	local baseChroma = if options and options.chromaScale ~= nil then options.chromaScale else nil
	local darkChroma = if options and options.darkChromaScale ~= nil
		then options.darkChromaScale
		else (if baseChroma ~= nil then baseChroma else 0.92)
	local lightChroma = if options and options.lightChromaScale ~= nil
		then options.lightChromaScale
		else (if baseChroma ~= nil then baseChroma else 0.88)

	local minL = if options and options.minLightness ~= nil then clamp01(options.minLightness) else 0.06
	local maxL = if options and options.maxLightness ~= nil then clamp01(options.maxLightness) else 0.96

	if darkStepReq < 0 then
		darkStepReq = 0
	end
	if lightStepReq < 0 then
		lightStepReq = 0
	end
	if darkChroma < 0 then
		darkChroma = 0
	end
	if lightChroma < 0 then
		lightChroma = 0
	end

	local L0, a0, b0 = toOKLab(accent)
	local C0, dl, dm, ds = chromaRay(a0, b0)

	local effectiveMinL = if L0 > minL then minL else L0 * 0.15
	local effectiveMaxL = if L0 < maxL then maxL else L0 + (1 - L0) * 0.85

	local dStep = min(darkStepReq * 3, L0 - effectiveMinL) / 3
	local lStep = min(lightStepReq * 3, effectiveMaxL - L0) / 3

	local dc1 = C0 * darkChroma
	local dc2 = dc1 * darkChroma
	local dc3 = dc2 * darkChroma

	local lc1 = C0 * lightChroma
	local lc2 = lc1 * lightChroma
	local lc3 = lc2 * lightChroma

	return table.freeze({
		Dark3 = oklchStopColor(L0 - dStep * 3, dc3, dl, dm, ds),
		Dark2 = oklchStopColor(L0 - dStep * 2, dc2, dl, dm, ds),
		Dark1 = oklchStopColor(L0 - dStep, dc1, dl, dm, ds),
		Base = accent,
		Light1 = oklchStopColor(L0 + lStep, lc1, dl, dm, ds),
		Light2 = oklchStopColor(L0 + lStep * 2, lc2, dl, dm, ds),
		Light3 = oklchStopColor(L0 + lStep * 3, lc3, dl, dm, ds),
	})
end

table.freeze(TingereImpl)

return (TingereImpl :: any) :: Tingere
