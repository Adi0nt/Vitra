--!strict
local rgb = Color3.fromRGB

-- Matches the seven UIColorType accent values exposed by Windows UISettings.
export type AccentRamp = {
	AccentDark3: Color3,
	AccentDark2: Color3,
	AccentDark1: Color3,
	Accent: Color3,
	AccentLight1: Color3,
	AccentLight2: Color3,
	AccentLight3: Color3,
}
export type Accent = Color3 | AccentRamp

export type Palette = {
	IsDark: boolean,
	IsContrast: boolean,
	FocusStroke: Color3,
	LayerFillDefault: Color3,
	LayerFillAlt: Color3,
	CardFillDefault: Color3,
	CardStroke: Color3,
	FlyoutFillDefault: Color3,
	FlyoutStrokeTransparency: number,
	DialogFill: Color3,
	DialogStroke: Color3,
	DialogStrokeTransparency: number,
	ControlFillDefault: Color3,
	ControlSolid: Color3,
	ControlAlt: Color3,
	ControlAltHover: Color3,
	ControlAltPressed: Color3,
	ControlFillHover: Color3,
	ControlFillFocused: Color3,
	ControlFillPressed: Color3,
	ControlFillDisabled: Color3,
	SubtleFillHover: Color3,
	SubtleFillHoverTransparency: number,
	SubtleFillPressed: Color3,
	SubtleFillPressedTransparency: number,
	StrokeDefault: Color3,
	StrokeStrong: Color3,
	StrokeStrongDisabled: Color3,
	SliderTrack: Color3,
	Divider: Color3,
	TextPrimary: Color3,
	TextSecondary: Color3,
	TextTertiary: Color3,
	TextDisabled: Color3,
	TextOnAccent: Color3,
	TextOnAccentSecondary: Color3,
	TextOnAccentDisabled: Color3,
	AccentBase: Color3,
	AccentFillDefault: Color3,
	AccentText: Color3,
	AccentTextHover: Color3,
	AccentTextPressed: Color3,
	AccentFillHover: Color3,
	AccentFillPressed: Color3,
	AccentFillDisabled: Color3,
	CloseHover: Color3,
	ClosePressed: Color3,
	StatusInfo: Color3,
	StatusInfoFill: Color3,
	StatusSuccess: Color3,
	StatusSuccessFill: Color3,
	StatusWarning: Color3,
	StatusWarningFill: Color3,
	StatusError: Color3,
	StatusErrorFill: Color3,
	Scrim: Color3,
	ScrimTransparency: number,
	Shadow: Color3,
	ShadowTransparency: number,
}

export type Name = "Dark" | "Light" | "Aquatic" | "Desert" | "Dusk" | "Night sky"

-- WinUI Common_themeresources_any.xaml defines translucent brushes. Resolve
-- them over the intended layer once so overlapping Roblox children stay opaque.
local white, black = rgb(255, 255, 255), rgb(0, 0, 0)
local function over(bg: Color3, fg: Color3, alpha: number): Color3
	return bg:Lerp(fg, alpha / 255)
end
-- TextOnAccentFillColorSecondary: the ink fades into the pressed accent fill.
local function pressedInk(fill: Color3, ink: Color3): Color3
	return over(fill, ink, if ink == black then 0x80 else 0xB3)
end
local darkBase, lightBase = rgb(32, 32, 32), rgb(243, 243, 243)
local darkLayer = over(darkBase, rgb(58, 58, 58), 0x4C)
local lightLayer = over(lightBase, white, 0x80)
local darkCard = over(darkLayer, white, 0x0D)
local lightCard = over(lightLayer, white, 0xB3)

-- Neutral Windows 11 Mica / Fluent 2 dark palette (no cool blue tint drift).
local dark: Palette = {
	IsDark = true,
	IsContrast = false,
	FocusStroke = white,
	LayerFillDefault = darkLayer,
	LayerFillAlt = darkBase,
	CardFillDefault = darkCard,
	CardStroke = over(darkCard, black, 0x19),
	FlyoutFillDefault = rgb(44, 44, 44),
	FlyoutStrokeTransparency = 1 - 0x33 / 255,
	DialogFill = over(darkBase, white, 0x0D),
	DialogStroke = rgb(117, 117, 117),
	DialogStrokeTransparency = 1 - 0x66 / 255,
	ControlSolid = rgb(69, 69, 69),
	ControlAlt = over(darkCard, black, 0x19),
	ControlAltHover = over(darkCard, white, 0x0B),
	ControlAltPressed = over(darkCard, white, 0x12),
	AccentTextHover = rgb(153, 235, 255),
	ControlFillDefault = over(darkCard, white, 0x0F),
	ControlFillHover = over(darkCard, white, 0x15),
	ControlFillFocused = rgb(30, 30, 30),
	ControlFillPressed = over(darkCard, white, 0x08),
	ControlFillDisabled = over(darkCard, white, 0x0B),
	SubtleFillHover = rgb(255, 255, 255),
	SubtleFillHoverTransparency = 1 - 0x0F / 255,
	SubtleFillPressed = rgb(255, 255, 255),
	SubtleFillPressedTransparency = 1 - 0x0A / 255,
	StrokeDefault = over(darkCard, white, 0x12),
	StrokeStrong = over(darkCard, white, 0x8B),
	StrokeStrongDisabled = over(darkCard, white, 0x28),
	SliderTrack = over(darkCard, white, 0x8B),
	Divider = over(darkCard, white, 0x15),
	TextPrimary = rgb(255, 255, 255),
	TextSecondary = over(darkCard, white, 0xC5),
	TextTertiary = over(darkCard, white, 0x87),
	TextDisabled = over(darkCard, white, 0x5D),
	AccentBase = rgb(0, 120, 212),
	TextOnAccent = rgb(0, 0, 0),
	TextOnAccentSecondary = pressedInk(rgb(96, 205, 255):Lerp(darkCard, 0.2), black),
	TextOnAccentDisabled = over(darkCard, white, 0x87),
	AccentFillDefault = rgb(96, 205, 255),
	AccentText = rgb(153, 235, 255),
	AccentTextPressed = rgb(96, 205, 255),
	AccentFillHover = rgb(96, 205, 255):Lerp(darkCard, 0.1),
	AccentFillPressed = rgb(96, 205, 255):Lerp(darkCard, 0.2),
	AccentFillDisabled = over(darkCard, white, 0x28),
	CloseHover = rgb(196, 43, 28),
	ClosePressed = rgb(176, 39, 26),
	StatusInfoFill = rgb(46, 46, 46),
	StatusInfo = rgb(96, 205, 255),
	StatusSuccessFill = rgb(57, 61, 27),
	StatusSuccess = rgb(108, 203, 95),
	StatusWarningFill = rgb(67, 53, 25),
	StatusWarning = rgb(252, 225, 0),
	StatusErrorFill = rgb(68, 39, 38),
	StatusError = rgb(255, 153, 164),
	Scrim = rgb(0, 0, 0),
	ScrimTransparency = 1 - 0x4D / 255,
	Shadow = rgb(0, 0, 0),
	ShadowTransparency = 0.80,
}

-- Neutral Windows 11 Mica / Fluent 2 light palette.
local light: Palette = {
	IsDark = false,
	IsContrast = false,
	FocusStroke = rgb(27, 27, 27),
	LayerFillDefault = lightLayer,
	LayerFillAlt = lightBase,
	CardFillDefault = lightCard,
	CardStroke = over(lightCard, black, 0x0F),
	FlyoutFillDefault = rgb(252, 252, 252),
	FlyoutStrokeTransparency = 1 - 0x0F / 255,
	DialogFill = white,
	DialogStroke = rgb(117, 117, 117),
	DialogStrokeTransparency = 1 - 0x66 / 255,
	ControlSolid = white,
	ControlAlt = over(lightCard, black, 0x06),
	ControlAltHover = over(lightCard, black, 0x0F),
	ControlAltPressed = over(lightCard, black, 0x18),
	AccentTextHover = rgb(0, 39, 103),
	ControlFillDefault = over(lightCard, white, 0xB3),
	ControlFillHover = over(lightCard, rgb(249, 249, 249), 0x80),
	ControlFillFocused = rgb(255, 255, 255),
	ControlFillPressed = over(lightCard, rgb(249, 249, 249), 0x4D),
	ControlFillDisabled = over(lightCard, rgb(249, 249, 249), 0x4D),
	SubtleFillHover = rgb(0, 0, 0),
	SubtleFillHoverTransparency = 1 - 0x09 / 255,
	SubtleFillPressed = rgb(0, 0, 0),
	SubtleFillPressedTransparency = 1 - 0x06 / 255,
	StrokeDefault = over(lightCard, black, 0x0F),
	StrokeStrong = over(lightCard, black, 0x72),
	StrokeStrongDisabled = over(lightCard, black, 0x37),
	SliderTrack = over(lightCard, black, 0x72),
	Divider = over(lightCard, black, 0x0F),
	TextPrimary = rgb(27, 27, 27),
	TextSecondary = over(lightCard, black, 0x9E),
	TextTertiary = over(lightCard, black, 0x72),
	TextDisabled = over(lightCard, black, 0x5C),
	AccentBase = rgb(0, 120, 212),
	TextOnAccent = rgb(255, 255, 255),
	TextOnAccentSecondary = pressedInk(rgb(42, 119, 193), white),
	TextOnAccentDisabled = white,
	AccentFillDefault = rgb(0, 95, 184),
	AccentText = rgb(0, 62, 146),
	AccentTextPressed = rgb(0, 95, 184),
	AccentFillHover = rgb(25, 110, 191),
	AccentFillPressed = rgb(42, 119, 193),
	AccentFillDisabled = over(lightCard, black, 0x37),
	CloseHover = rgb(196, 43, 28),
	ClosePressed = rgb(176, 39, 26),
	StatusInfoFill = rgb(247, 247, 247),
	StatusInfo = rgb(0, 95, 184),
	StatusSuccessFill = rgb(223, 246, 221),
	StatusSuccess = rgb(15, 123, 15),
	StatusWarningFill = rgb(255, 244, 206),
	StatusWarning = rgb(157, 93, 0),
	StatusErrorFill = rgb(253, 231, 233),
	StatusError = rgb(196, 43, 28),
	Scrim = rgb(0, 0, 0),
	ScrimTransparency = 1 - 0x4D / 255,
	Shadow = rgb(0, 0, 0),
	ShadowTransparency = 0.91,
}

local fontFamily = "rbxasset://fonts/families/BuilderSans.json"

local function linearize(c: number): number
	return if c <= 0.04045 then c / 12.92 else ((c + 0.055) / 1.055) ^ 2.4
end

local function luminance(c: Color3): number
	return 0.2126 * linearize(c.R) + 0.7152 * linearize(c.G) + 0.0722 * linearize(c.B)
end

-- Match a luminance along the source hue's black-to-color-to-white ramp.
-- Starting at the most saturated point avoids washing out deep custom colors.
local function shade(source: Color3, target: number): Color3
	local lo = math.min(source.R, source.G, source.B)
	local hi = math.max(source.R, source.G, source.B)
	local mid = (lo + hi) * 0.5
	local range = 2 * math.min(mid, 1 - mid)
	local function channel(v: number)
		return if range > 0 then 0.5 + (v - mid) / range else 0.5
	end
	local pivot = Color3.new(channel(source.R), channel(source.G), channel(source.B))
	local low, high = Color3.new(), Color3.new(1, 1, 1)
	if luminance(pivot) < target then
		low = pivot
	else
		high = pivot
	end
	for _ = 1, 12 do
		local candidate = low:Lerp(high, 0.5)
		if luminance(candidate) < target then
			low = candidate
		else
			high = candidate
		end
	end
	return low:Lerp(high, 0.5)
end

local function toHSL(c: Color3): (number, number, number)
	local mx, mn = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
	local l = (mx + mn) * 0.5
	local d = mx - mn
	if d == 0 then
		return 0, 0, l
	end
	local s = if l > 0.5 then d / (2 - mx - mn) else d / (mx + mn)
	local h = if mx == c.R then ((c.G - c.B) / d) % 6 elseif mx == c.G then (c.B - c.R) / d + 2 else (c.R - c.G) / d + 4
	return h / 6, s, l
end

local function fromHSL(h: number, s: number, l: number): Color3
	if s == 0 then
		return Color3.new(l, l, l)
	end
	local q = if l < 0.5 then l * (1 + s) else l + s - l * s
	local p = 2 * l - q
	local function channel(t: number): number
		t %= 1
		if t < 1 / 6 then
			return p + (q - p) * 6 * t
		elseif t < 1 / 2 then
			return q
		elseif t < 2 / 3 then
			return p + (q - p) * (2 / 3 - t) * 6
		end
		return p
	end
	return Color3.new(channel(h + 1 / 3), channel(h), channel(h - 1 / 3))
end

local function contrastRatio(a: Color3, b: Color3): number
	local x, y = luminance(a), luminance(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end

-- WinUI uses 90% and 80% opacity for hover and press. Limit the
-- blend if it would reduce contrast for the chosen text below 4.5:1.
local function accentState(fill: Color3, surface: Color3, amount: number, ink: Color3)
	local result = fill:Lerp(surface, amount)
	local function readable(color: Color3)
		return if ink == black then luminance(color) >= 0.175 else luminance(color) <= 0.183
	end
	if readable(result) then
		return result
	end
	local low, high = 0, amount
	for _ = 1, 10 do
		local mid = (low + high) / 2
		if readable(fill:Lerp(surface, mid)) then
			low = mid
		else
			high = mid
		end
	end
	return fill:Lerp(surface, low)
end

-- Consumers only read palettes. The clone in withAccent is writable until publication.
type FrozenPalette = typeof(table.freeze({} :: Palette))
export type FrozenAccent = Color3 | typeof(table.freeze({} :: AccentRamp))

-- Dialog footers and flyouts have different backplates from settings cards.
local function buttonFill(
	p: FrozenPalette,
	surface: Color3,
	highlighted: boolean,
	hover: boolean,
	down: boolean
): Color3
	if p.IsContrast then
		if highlighted then
			return if down then p.AccentFillPressed elseif hover then p.AccentFillHover else p.AccentFillDefault
		end
		return if down then p.ControlFillPressed elseif hover then p.ControlFillHover else p.ControlFillDefault
	end
	if highlighted then
		if not down and not hover then
			return p.AccentFillDefault
		end
		return accentState(p.AccentFillDefault, surface, if down then 0.2 else 0.1, p.TextOnAccent)
	end
	if p.IsDark then
		return over(surface, white, if down then 0x08 elseif hover then 0x15 else 0x0F)
	end
	if not hover and not down then
		return over(surface, white, 0xB3)
	end
	return over(surface, rgb(249, 249, 249), if down then 0x4D else 0x80)
end

local function snapshotAccent(value: Accent?): FrozenAccent?
	if type(value) ~= "table" then
		return value
	end
	local ramp = table.clone(value)
	for _, key in
		{ "AccentDark3", "AccentDark2", "AccentDark1", "Accent", "AccentLight1", "AccentLight2", "AccentLight3" }
	do
		assert(typeof((ramp :: any)[key]) == "Color3", "Expected Color3 for " .. key)
	end
	return table.freeze(ramp)
end

-- WinUI paints a control that is not enabled with its own set of brushes. Mapping the palette
-- once lets every painter keep asking for the brush it normally uses.
local disabledPalettes: { [FrozenPalette]: FrozenPalette } = setmetatable({}, { __mode = "k" }) :: any
local function disabled(p: FrozenPalette): FrozenPalette
	local existing = disabledPalettes[p]
	if existing then
		return existing
	end
	local copy = table.clone(p) :: any
	local brushes: { [string]: string } = {
		TextPrimary = "TextDisabled",
		TextSecondary = "TextDisabled",
		TextTertiary = "TextDisabled",
		AccentText = "TextDisabled",
		AccentTextHover = "TextDisabled",
		AccentTextPressed = "TextDisabled",
		TextOnAccent = "TextOnAccentDisabled",
		TextOnAccentSecondary = "TextOnAccentDisabled",
		AccentFillDefault = "AccentFillDisabled",
		AccentFillHover = "AccentFillDisabled",
		AccentFillPressed = "AccentFillDisabled",
		ControlFillDefault = "ControlFillDisabled",
		ControlFillHover = "ControlFillDisabled",
		ControlFillFocused = "ControlFillDisabled",
		ControlFillPressed = "ControlFillDisabled",
		ControlAlt = "CardFillDefault",
		ControlAltHover = "CardFillDefault",
		ControlAltPressed = "CardFillDefault",
		StrokeStrong = "StrokeStrongDisabled",
		SliderTrack = "StrokeStrongDisabled",
	}
	for target, source in brushes do
		copy[target] = (p :: any)[source]
	end
	local result = table.freeze(copy) :: FrozenPalette
	disabledPalettes[p] = result
	return result
end

export type Syntax = { read Key: Color3, read String: Color3, read Number: Color3, read Keyword: Color3 }
-- Based on the JSON colors in the Visual Studio Code themes. The dark ones are lifted to 4.5:1 on a
-- text field, with or without a Mica or Acrylic tint. Contrast themes only have a few brushes, so they reuse the ones made for text.
local darkSyntax: Syntax = table.freeze({
	Key = rgb(156, 220, 254),
	String = rgb(246, 196, 173),
	Number = rgb(181, 206, 168),
	Keyword = rgb(150, 208, 255),
})
local lightSyntax: Syntax = table.freeze({
	Key = rgb(4, 81, 165),
	String = rgb(163, 21, 21),
	Number = rgb(8, 110, 72),
	Keyword = rgb(0, 0, 255),
})
local function syntax(p: FrozenPalette): Syntax
	if p.IsContrast then
		return { Key = p.AccentText, String = p.TextPrimary, Number = p.StatusWarning, Keyword = p.StatusSuccess }
	end
	return if p.IsDark then darkSyntax else lightSyntax
end

-- Windows puts white on its default blue, where black scores slightly higher. Prefer white while it
-- keeps 4.5:1, then switch to black, which is always the higher-contrast ink past that point.
local function accentInk(fill: Color3): Color3
	return if contrastRatio(fill, white) >= 4.5 then white else black
end

local function ensureInkContrast(color: Color3): Color3
	local ink = accentInk(color)
	if contrastRatio(color, ink) >= 4.5 then
		return color
	end
	return shade(color, if ink == black then 0.19 else 0.17)
end

local function ensureSurfaceContrast(color: Color3, base: FrozenPalette): Color3
	local minL, maxL = 0, 1
	for _, bg in { base.CardFillDefault, base.LayerFillDefault, base.FlyoutFillDefault, base.LayerFillAlt } do
		local bl = luminance(bg)
		if bl > 0.5 then
			maxL = math.min(maxL, (bl + 0.05) / 4.5 - 0.05)
		else
			minL = math.max(minL, 4.5 * (bl + 0.05) - 0.05)
		end
	end
	local cl = luminance(color)
	if cl < minL then
		return shade(color, minL + 0.002)
	elseif cl > maxL then
		return shade(color, maxL - 0.002)
	end
	return color
end

local function withAccent(base: FrozenPalette, accent: FrozenAccent): FrozenPalette
	if base.IsContrast then
		return base
	end
	local copy = table.clone(base) :: Palette
	local darkMode = base.IsDark
	local fill: Color3
	if type(accent) == "table" then
		-- WinUI's default and light theme dictionaries use different ramp stops.
		fill = if darkMode then accent.AccentLight2 else accent.AccentDark1
		copy.AccentText = if darkMode then accent.AccentLight3 else accent.AccentDark2
		copy.AccentTextHover = if darkMode then accent.AccentLight3 else accent.AccentDark3
		copy.AccentTextPressed = fill
	else
		-- Approximate Windows 11 UISettings stops in HSL (calibrated against 10
		-- captured presets) and clamp minimally so every surface keeps 4.5:1 AA.
		local h, s, l = toHSL(accent)
		fill = ensureInkContrast(fromHSL(h, s, math.clamp(if darkMode then l + (1 - l) * 0.40 else l * 0.88, 0, 1)))
		copy.AccentText = ensureSurfaceContrast(
			fromHSL(h, s, math.clamp(if darkMode then l + (1 - l) * 0.65 else l * 0.64, 0, 1)),
			base
		)
		copy.AccentTextHover = if darkMode
			then copy.AccentText
			else ensureSurfaceContrast(fromHSL(h, s, math.clamp(l * 0.39, 0, 1)), base)
		copy.AccentTextPressed = ensureSurfaceContrast(fill, base)
	end
	copy.AccentBase = if type(accent) == "table" then accent.Accent else accent
	copy.TextOnAccent = accentInk(fill)
	copy.AccentFillDefault = fill
	copy.AccentFillHover = accentState(fill, base.CardFillDefault, 0.1, copy.TextOnAccent)
	copy.AccentFillPressed = accentState(fill, base.CardFillDefault, 0.2, copy.TextOnAccent)
	copy.TextOnAccentSecondary = pressedInk(copy.AccentFillPressed, copy.TextOnAccent)
	copy.StatusInfo = fill
	return table.freeze(copy)
end

-- Every neutral surface takes the Mica or Acrylic tint, so no layer stays gray beside a tinted one.
local surfaces = {
	"LayerFillDefault",
	"LayerFillAlt",
	"CardFillDefault",
	"CardStroke",
	"FlyoutFillDefault",
	"DialogFill",
	"ControlFillDefault",
	"ControlSolid",
	"ControlAlt",
	"ControlAltHover",
	"ControlAltPressed",
	"ControlFillHover",
	"ControlFillFocused",
	"ControlFillPressed",
	"ControlFillDisabled",
	"AccentFillDisabled",
	"StrokeDefault",
	"Divider",
	"StatusInfoFill",
}
local function withMaterial(base: FrozenPalette, accent: FrozenAccent?, amount: number): FrozenPalette
	local plain = if accent then withAccent(base, accent) else base
	if amount <= 0 or base.IsContrast then
		return plain
	end
	-- Very dark accents dim secondary text on light surfaces, so ease the tint until it still reads.
	while contrastRatio(base.TextSecondary, base.LayerFillAlt:Lerp(plain.AccentFillDefault, amount)) < 4.5 do
		amount *= 0.8
	end
	local copy = table.clone(base) :: any
	for _, key in surfaces do
		copy[key] = (base :: any)[key]:Lerp(plain.AccentFillDefault, amount)
	end
	local tinted = table.freeze(copy) :: FrozenPalette
	-- Resolve the accent again so its contrast is checked against the tinted surfaces.
	return if accent then withAccent(tinted, accent) else tinted
end

-- Windows contrast themes use a small set of semantic brushes. Keep every
-- text-bearing surface near the canvas, even on hover and press.
local function contrast(
	bg: Color3,
	ink: Color3,
	muted: Color3,
	selected: Color3,
	link: Color3,
	focus: Color3
): FrozenPalette
	local darkMode = luminance(bg) < 0.5
	local hover, pressed = bg:Lerp(ink, 0.035), bg:Lerp(ink, 0.065)
	local on = if darkMode then black else white
	local p: Palette = {
		IsDark = darkMode,
		IsContrast = true,
		FocusStroke = focus,
		LayerFillDefault = bg,
		LayerFillAlt = bg,
		CardFillDefault = bg,
		CardStroke = muted,
		FlyoutFillDefault = bg,
		FlyoutStrokeTransparency = 0,
		DialogFill = bg,
		DialogStroke = ink,
		DialogStrokeTransparency = 0,
		ControlFillDefault = bg,
		ControlSolid = bg,
		ControlAlt = bg,
		ControlAltHover = hover,
		ControlAltPressed = pressed,
		ControlFillHover = hover,
		ControlFillFocused = bg,
		ControlFillPressed = pressed,
		ControlFillDisabled = bg,
		SubtleFillHover = pressed,
		SubtleFillHoverTransparency = 0.1,
		SubtleFillPressed = hover,
		SubtleFillPressedTransparency = 0.1,
		StrokeDefault = muted,
		StrokeStrong = ink,
		StrokeStrongDisabled = muted,
		SliderTrack = muted,
		Divider = muted,
		TextPrimary = ink,
		TextSecondary = ink:Lerp(muted, 0.35),
		TextTertiary = muted,
		TextDisabled = muted,
		TextOnAccent = on,
		-- Contrast themes never dim text on press.
		TextOnAccentSecondary = on,
		TextOnAccentDisabled = muted,
		AccentBase = selected,
		AccentFillDefault = selected,
		AccentText = link,
		AccentTextHover = focus,
		AccentTextPressed = selected,
		AccentFillHover = selected:Lerp(ink, 0.18),
		AccentFillPressed = selected:Lerp(ink, 0.32),
		AccentFillDisabled = bg,
		CloseHover = rgb(104, 12, 28),
		ClosePressed = rgb(72, 0, 14),
		StatusInfo = link,
		StatusInfoFill = bg,
		StatusSuccess = selected,
		StatusSuccessFill = bg,
		StatusWarning = focus,
		StatusWarningFill = bg,
		StatusError = if darkMode then rgb(255, 186, 193) else rgb(112, 0, 23),
		StatusErrorFill = bg,
		Scrim = black,
		ScrimTransparency = 0.45,
		Shadow = black,
		ShadowTransparency = 1,
	}
	return table.freeze(p)
end
local palettes: { [string]: FrozenPalette } = {
	Dark = table.freeze(dark),
	Light = table.freeze(light),
	Aquatic = contrast(
		rgb(12, 28, 40),
		white,
		rgb(183, 199, 207),
		rgb(126, 237, 212),
		rgb(147, 213, 255),
		rgb(255, 227, 122)
	),
	Desert = contrast(
		rgb(255, 248, 232),
		rgb(28, 23, 18),
		rgb(83, 71, 65),
		rgb(110, 42, 10),
		rgb(0, 65, 114),
		rgb(75, 21, 112)
	),
	Dusk = contrast(
		rgb(29, 25, 47),
		rgb(255, 249, 246),
		rgb(199, 189, 208),
		rgb(255, 196, 134),
		rgb(179, 203, 255),
		rgb(153, 255, 224)
	),
	["Night sky"] = contrast(
		black,
		white,
		rgb(166, 166, 166),
		rgb(255, 237, 0),
		rgb(128, 222, 255),
		rgb(255, 154, 236)
	),
}
return table.freeze({
	Dark = palettes.Dark,
	Light = palettes.Light,
	Palettes = table.freeze(palettes),
	contrastRatio = contrastRatio,
	withAccent = withAccent,
	withMaterial = withMaterial,
	snapshotAccent = snapshotAccent,
	luminance = luminance,
	accentInk = accentInk,
	buttonFill = buttonFill,
	disabled = disabled,
	syntax = syntax,
	Radius = table.freeze({ Control = 4, Surface = 8 }),
	StrokeWidth = 1,
	ControlHeight = 32,
	Space = table.freeze({ Small = 4, Related = 8, Control = 12, Section = 16, Page = 24 }),
	Typography = table.freeze({
		Body = Enum.Font.BuilderSans,
		Heading = Enum.Font.BuilderSansBold,
		BodyFace = Font.new(fontFamily, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
		MediumFace = Font.new(fontFamily, Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		SemiBoldFace = Font.new(fontFamily, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		-- Roblox draws Builder Sans at about 0.835 of its nominal size. These match the
		-- x-height and line length of WinUI's 12, 14, 14, 20 and 28px Segoe UI styles.
		CaptionSize = 14,
		BodySize = 16,
		SectionSize = 16,
		HeadingSize = 23,
		TitleSize = 32,
	}),
	Motion = table.freeze({
		-- WinUI cubic-bezier(0,0,0,1): x = t^3, y = 3t^2 - 2t^3.
		Enter = function(progress: number): number
			local t = math.clamp(progress, 0, 1) ^ (1 / 3)
			return t * t * (3 - 2 * t)
		end,
		Press = 0.083,
		Hover = 0.083,
		Control = 0.167,
		Slide = 0.250,
		Style = Enum.EasingStyle.Cubic,
		Direction = Enum.EasingDirection.Out,
	}),
})
