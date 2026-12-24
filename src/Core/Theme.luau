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
	LayerStroke: Color3,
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
	Syntax: Syntax,
}
-- JSON colors.
export type Syntax = { read Key: Color3, read String: Color3, read Number: Color3, read Keyword: Color3 }

export type Name =
	"Dark"
	| "Light"
	| "Aquatic"
	| "Desert"
	| "Dusk"
	| "Night sky"
	| "Dracula"
	| "Nord"
	| "Gruvbox Dark"
	| "Catppuccin Mocha"
	| "Tokyo Night"
	| "One Dark"
	| "Monokai"
	| "GitHub Dark"
	| "Rosé Pine"
	| "Solarized Dark"
	| "Solarized Light"
	| "Halloween"
	| "Winter"
	| "Windows XP"
	| "Windows Vista"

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
-- CardStrokeColorDefault. A SettingsCard ends its fill at the inner edge of the border, so the
-- stroke mixes with the page behind the card.
local darkEdge, lightEdge = 0x19, 0x0F

-- Based on the JSON colors in the Visual Studio Code themes. The dark ones are lifted to 4.5:1 on a
-- text field, with or without a Mica or Acrylic tint.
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

-- Neutral Windows 11 Mica / Fluent 2 dark palette (no cool blue tint drift).
local dark: Palette = {
	IsDark = true,
	IsContrast = false,
	FocusStroke = white,
	LayerFillDefault = darkLayer,
	LayerFillAlt = darkBase,
	CardFillDefault = darkCard,
	CardStroke = over(darkLayer, black, darkEdge),
	-- The same brush over the window base, where the page layer begins.
	LayerStroke = over(darkBase, black, darkEdge),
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
	Syntax = darkSyntax,
}

-- Neutral Windows 11 Mica / Fluent 2 light palette.
local light: Palette = {
	IsDark = false,
	IsContrast = false,
	FocusStroke = rgb(27, 27, 27),
	LayerFillDefault = lightLayer,
	LayerFillAlt = lightBase,
	CardFillDefault = lightCard,
	CardStroke = over(lightLayer, black, lightEdge),
	LayerStroke = over(lightBase, black, lightEdge),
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
	Syntax = lightSyntax,
}

local builderSans = "rbxasset://fonts/families/BuilderSans.json"
local function face(family: string, weight: Enum.FontWeight): Font
	return Font.new(family, weight, Enum.FontStyle.Normal)
end
-- Roblox draws Builder Sans at about 0.835 of its nominal size. These match the
-- x-height and line length of WinUI's 12, 14, 14, 20 and 28px Segoe UI styles.
local function typography(family: string, scale: number)
	return {
		-- Families outside Enum.Font keep these two for measuring in UI.measure.
		Body = Enum.Font.BuilderSans,
		Heading = Enum.Font.BuilderSansBold,
		BodyFace = face(family, Enum.FontWeight.Regular),
		MediumFace = face(family, Enum.FontWeight.Medium),
		SemiBoldFace = face(family, Enum.FontWeight.SemiBold),
		CaptionSize = math.round(14 * scale),
		BodySize = math.round(16 * scale),
		SectionSize = math.round(16 * scale),
		HeadingSize = math.round(23 * scale),
		TitleSize = math.round(32 * scale),
		-- True while the text is not in Builder Sans.
		Custom = family ~= builderSans,
	}
end
-- Callers read through a frozen proxy, so a new typeface reaches every later read.
local current = { __index = typography(builderSans, 1) }
local typeRamp: typeof(typography("", 1)) = table.freeze(setmetatable({}, current)) :: any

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

-- Moves a color along its own shades until it reads at 4.5:1 on every surface.
local function legible(color: Color3, over: { Color3 }): Color3
	local minL, maxL = 0, 1
	for _, bg in over do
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

local function ensureSurfaceContrast(color: Color3, base: FrozenPalette | Palette): Color3
	return legible(color, { base.CardFillDefault, base.LayerFillDefault, base.FlyoutFillDefault, base.LayerFillAlt })
end

-- Everything that text can lie on, with an optional tint.
local function backgrounds(p: any, tint: number): { Color3 }
	local list = {}
	for _, key in
		{
			"LayerFillAlt",
			"LayerFillDefault",
			"CardFillDefault",
			"FlyoutFillDefault",
			"DialogFill",
			"ControlFillDefault",
			"ControlFillHover",
			"ControlFillFocused",
		}
	do
		local surface: Color3 = p[key]
		table.insert(list, surface:Lerp(p.AccentFillDefault, tint))
	end
	return list
end

-- The palettes below bring colors that were picked for one background, such as that of a code editor.
local function readable(p: any)
	local over = backgrounds(p, 0)
	for _, key in
		{ "AccentText", "AccentTextHover", "AccentTextPressed", "StatusSuccess", "StatusWarning", "StatusError" }
	do
		p[key] = legible(p[key], over)
	end
	local syntax = {}
	for key, color in p.Syntax do
		syntax[key] = legible(color, over)
	end
	p.Syntax = table.freeze(syntax)
end

local function fillAccent(p: Palette, fill: Color3)
	p.TextOnAccent = accentInk(fill)
	p.AccentFillDefault = fill
	p.AccentFillHover = accentState(fill, p.CardFillDefault, 0.1, p.TextOnAccent)
	p.AccentFillPressed = accentState(fill, p.CardFillDefault, 0.2, p.TextOnAccent)
	p.TextOnAccentSecondary = pressedInk(p.AccentFillPressed, p.TextOnAccent)
	p.StatusInfo = fill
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
	fillAccent(copy, fill)
	return table.freeze(copy)
end

-- Every neutral surface takes the Mica or Acrylic tint, so no layer stays gray beside a tinted one.
local surfaces = {
	"LayerFillDefault",
	"LayerFillAlt",
	"CardFillDefault",
	"CardStroke",
	"LayerStroke",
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
	-- The tint moves the surfaces toward the inks. Dark and Light keep the exact WinUI values.
	if base ~= dark and base ~= light then
		readable(copy)
	end
	local tinted = table.freeze(copy) :: FrozenPalette
	-- Resolve the accent again so its contrast is checked against the tinted surfaces.
	return if accent then withAccent(tinted, accent) else tinted
end

-- The brushes in the HighContrast dictionaries of WinUI, filled from the system colors of a Windows
-- contrast theme. Hover and press keep a soft fill near the canvas, so text never has to swap its ink.
type SystemColors = {
	Window: Color3,
	WindowText: Color3,
	Hotlight: Color3,
	GrayText: Color3,
	Highlight: Color3,
	HighlightText: Color3,
	ButtonText: Color3,
}
local function contrast(c: SystemColors): FrozenPalette
	local bg, ink, muted, selected = c.Window, c.WindowText, c.GrayText, c.Highlight
	local hover, pressed = bg:Lerp(ink, 0.035), bg:Lerp(ink, 0.065)
	local p: Palette = {
		IsDark = luminance(bg) < 0.5,
		IsContrast = true,
		FocusStroke = ink,
		LayerFillDefault = bg,
		LayerFillAlt = bg,
		CardFillDefault = bg,
		CardStroke = ink,
		LayerStroke = muted,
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
		StrokeDefault = c.ButtonText,
		StrokeStrong = c.ButtonText,
		StrokeStrongDisabled = muted,
		SliderTrack = muted,
		Divider = ink,
		TextPrimary = ink,
		TextSecondary = ink,
		TextTertiary = ink,
		TextDisabled = muted,
		TextOnAccent = c.HighlightText,
		-- Contrast themes never dim text on press.
		TextOnAccentSecondary = c.HighlightText,
		TextOnAccentDisabled = muted,
		AccentBase = selected,
		AccentFillDefault = selected,
		AccentText = c.Hotlight,
		AccentTextHover = selected,
		AccentTextPressed = selected,
		AccentFillHover = selected:Lerp(ink, 0.18),
		AccentFillPressed = selected:Lerp(ink, 0.32),
		AccentFillDisabled = bg,
		CloseHover = selected,
		ClosePressed = selected:Lerp(ink, 0.32),
		-- Severity comes from the mark on the badge, not from its color.
		StatusInfo = ink,
		StatusInfoFill = bg,
		StatusSuccess = ink,
		StatusSuccessFill = bg,
		StatusWarning = ink,
		StatusWarningFill = bg,
		StatusError = ink,
		StatusErrorFill = bg,
		Scrim = black,
		ScrimTransparency = 0.45,
		Shadow = black,
		ShadowTransparency = 1,
		-- The few brushes made for text.
		Syntax = table.freeze({ Key = c.Hotlight, String = ink, Number = selected, Keyword = selected }),
	}
	return table.freeze(p)
end

-- The colors that make a theme recognizable. Everything else follows from Dark or Light.
type Seed = {
	Name: Name,
	Light: boolean?,
	-- Window, page and card, from the outside in.
	Base: Color3,
	Layer: Color3,
	Card: Color3,
	Text: Color3,
	Accent: Color3,
	Success: Color3,
	Warning: Color3,
	Error: Color3,
	Key: Color3,
	String: Color3,
	Number: Color3,
	Keyword: Color3,
}
local function colored(seed: Seed): FrozenPalette
	local source = if seed.Light then light else dark
	-- Each neutral brush keeps its place between the window, page, card and text of the source.
	local ramp: { { at: number, color: Color3 } } = if seed.Light
		then {
			{ at = 0, color = seed.Text:Lerp(black, 0.4) },
			{ at = light.TextPrimary.R, color = seed.Text },
			{ at = lightBase.R, color = seed.Base },
			{ at = lightLayer.R, color = seed.Layer },
			{ at = lightCard.R, color = seed.Card },
			{ at = 1, color = seed.Card:Lerp(white, 0.5) },
		}
		else {
			{ at = 0, color = black },
			{ at = darkBase.R, color = seed.Base },
			{ at = darkLayer.R, color = seed.Layer },
			{ at = darkCard.R, color = seed.Card },
			{ at = 1, color = seed.Text },
		}
	local function neutral(level: number): Color3
		for i = 2, #ramp do
			local low, high = ramp[i - 1], ramp[i]
			if level <= high.at then
				return low.color:Lerp(high.color, (level - low.at) / (high.at - low.at))
			end
		end
		return ramp[#ramp].color
	end
	local p = table.clone(source) :: any
	for key, value in source :: any do
		if typeof(value) == "Color3" and value.R == value.G and value.G == value.B then
			p[key] = neutral(value.R)
		end
	end
	p.AccentBase = seed.Accent
	fillAccent(p, ensureInkContrast(seed.Accent))
	p.AccentText = seed.Accent
	p.AccentTextHover = seed.Accent:Lerp(seed.Text, 0.35)
	p.AccentTextPressed = p.AccentFillDefault
	for _, key in { "Success", "Warning", "Error" } do
		local color = (seed :: any)[key]
		p["Status" .. key] = color
		p["Status" .. key .. "Fill"] = seed.Layer:Lerp(color, if seed.Light then 0.14 else 0.18)
	end
	p.Syntax = { Key = seed.Key, String = seed.String, Number = seed.Number, Keyword = seed.Keyword }
	readable(p)
	-- Leaves room for the strongest tint, which would otherwise be eased away.
	p.TextSecondary = legible(legible(p.TextSecondary, backgrounds(p, 0)), backgrounds(p, 0.12))
	return table.freeze(p :: Palette)
end
local hex = Color3.fromHex
local seeds: { Seed } = {
	{
		Name = "Dracula",
		Base = hex("21222C"),
		Layer = hex("282A36"),
		Card = hex("343746"),
		Text = hex("F8F8F2"),
		Accent = hex("BD93F9"),
		Success = hex("50FA7B"),
		Warning = hex("FFB86C"),
		Error = hex("FF5555"),
		Key = hex("8BE9FD"),
		String = hex("F1FA8C"),
		Number = hex("BD93F9"),
		Keyword = hex("BD93F9"),
	},
	{
		Name = "Nord",
		Base = hex("2E3440"),
		Layer = hex("353C4A"),
		Card = hex("3B4252"),
		Text = hex("ECEFF4"),
		Accent = hex("88C0D0"),
		Success = hex("A3BE8C"),
		Warning = hex("EBCB8B"),
		Error = hex("BF616A"),
		Key = hex("8FBCBB"),
		String = hex("A3BE8C"),
		Number = hex("B48EAD"),
		Keyword = hex("81A1C1"),
	},
	{
		Name = "Gruvbox Dark",
		Base = hex("1D2021"),
		Layer = hex("282828"),
		Card = hex("32302F"),
		Text = hex("EBDBB2"),
		Accent = hex("FE8019"),
		Success = hex("B8BB26"),
		Warning = hex("FABD2F"),
		Error = hex("FB4934"),
		Key = hex("B8BB26"),
		String = hex("EBDBB2"),
		Number = hex("D3869B"),
		Keyword = hex("D3869B"),
	},
	{
		Name = "Catppuccin Mocha",
		Base = hex("181825"),
		Layer = hex("1E1E2E"),
		Card = hex("2A2B3C"),
		Text = hex("CDD6F4"),
		Accent = hex("CBA6F7"),
		Success = hex("A6E3A1"),
		Warning = hex("F9E2AF"),
		Error = hex("F38BA8"),
		Key = hex("89B4FA"),
		String = hex("A6E3A1"),
		Number = hex("FAB387"),
		Keyword = hex("FAB387"),
	},
	{
		Name = "Tokyo Night",
		Base = hex("16161E"),
		Layer = hex("1A1B26"),
		Card = hex("24283B"),
		Text = hex("C0CAF5"),
		Accent = hex("7AA2F7"),
		Success = hex("9ECE6A"),
		Warning = hex("E0AF68"),
		Error = hex("F7768E"),
		Key = hex("7AA2F7"),
		String = hex("9ECE6A"),
		Number = hex("FF9E64"),
		Keyword = hex("FF9E64"),
	},
	{
		Name = "One Dark",
		Base = hex("21252B"),
		Layer = hex("282C34"),
		Card = hex("2F343E"),
		Text = hex("D7DAE0"),
		Accent = hex("61AFEF"),
		Success = hex("98C379"),
		Warning = hex("E5C07B"),
		Error = hex("E06C75"),
		Key = hex("E06C75"),
		String = hex("98C379"),
		Number = hex("D19A66"),
		Keyword = hex("56B6C2"),
	},
	{
		Name = "Monokai",
		Base = hex("1E1F1C"),
		Layer = hex("272822"),
		Card = hex("34352D"),
		Text = hex("F8F8F2"),
		Accent = hex("A6E22E"),
		Success = hex("A6E22E"),
		Warning = hex("E6DB74"),
		Error = hex("F92672"),
		Key = hex("CFCFC2"),
		String = hex("E6DB74"),
		Number = hex("AE81FF"),
		Keyword = hex("AE81FF"),
	},
	{
		Name = "GitHub Dark",
		Base = hex("010409"),
		Layer = hex("0D1117"),
		Card = hex("151B23"),
		Text = hex("F0F6FC"),
		Accent = hex("1F6FEB"),
		Success = hex("3FB950"),
		Warning = hex("D29922"),
		Error = hex("F85149"),
		Key = hex("7EE787"),
		String = hex("A5D6FF"),
		Number = hex("79C0FF"),
		Keyword = hex("79C0FF"),
	},
	{
		Name = "Rosé Pine",
		Base = hex("191724"),
		Layer = hex("1F1D2E"),
		Card = hex("26233A"),
		Text = hex("E0DEF4"),
		Accent = hex("EBBCBA"),
		Success = hex("9CCFD8"),
		Warning = hex("F6C177"),
		Error = hex("EB6F92"),
		Key = hex("9CCFD8"),
		String = hex("F6C177"),
		Number = hex("EBBCBA"),
		Keyword = hex("EBBCBA"),
	},
	{
		Name = "Solarized Dark",
		Base = hex("00212B"),
		Layer = hex("002B36"),
		Card = hex("073642"),
		Text = hex("EEE8D5"),
		Accent = hex("2AA198"),
		Success = hex("859900"),
		Warning = hex("B58900"),
		Error = hex("DC322F"),
		Key = hex("268BD2"),
		String = hex("2AA198"),
		Number = hex("D33682"),
		Keyword = hex("B58900"),
	},
	{
		Name = "Solarized Light",
		Light = true,
		Base = hex("EEE8D5"),
		Layer = hex("F8F1DD"),
		Card = hex("FDF6E3"),
		Text = hex("073642"),
		Accent = hex("268BD2"),
		Success = hex("859900"),
		Warning = hex("B58900"),
		Error = hex("DC322F"),
		Key = hex("268BD2"),
		String = hex("2AA198"),
		Number = hex("D33682"),
		Keyword = hex("B58900"),
	},
	{
		Name = "Halloween",
		Base = hex("120D18"),
		Layer = hex("1A1322"),
		Card = hex("261B31"),
		Text = hex("F7EBDD"),
		Accent = hex("FF7518"),
		Success = hex("8BC34A"),
		Warning = hex("FFC107"),
		Error = hex("FF4D4D"),
		Key = hex("FFA94D"),
		String = hex("B5E48C"),
		Number = hex("C77DFF"),
		Keyword = hex("FF7518"),
	},
	{
		Name = "Winter",
		Light = true,
		Base = hex("DCE8F2"),
		Layer = hex("EDF4FA"),
		Card = hex("FAFDFF"),
		Text = hex("16324A"),
		Accent = hex("2B7BBB"),
		Success = hex("2E7D5B"),
		Warning = hex("9A6700"),
		Error = hex("B3344A"),
		Key = hex("1F5F99"),
		String = hex("2E7D5B"),
		Number = hex("7A4FB5"),
		Keyword = hex("B3344A"),
	},
	{
		Name = "Windows XP",
		Light = true,
		Base = hex("ECE9D8"),
		Layer = hex("F5F3E9"),
		Card = hex("FFFFFF"),
		Text = hex("000000"),
		Accent = hex("0054E3"),
		Success = hex("3C8A2E"),
		Warning = hex("B36B00"),
		Error = hex("C42B1C"),
		Key = hex("0054E3"),
		String = hex("A31515"),
		Number = hex("098658"),
		Keyword = hex("0000FF"),
	},
	{
		Name = "Windows Vista",
		Base = hex("0B151C"),
		Layer = hex("10212B"),
		Card = hex("1A2F3B"),
		Text = hex("EAF6FB"),
		Accent = hex("4FC3E8"),
		Success = hex("9AD945"),
		Warning = hex("FFD166"),
		Error = hex("FF7B72"),
		Key = hex("8FDCF5"),
		String = hex("B9E67A"),
		Number = hex("F6C177"),
		Keyword = hex("4FC3E8"),
	},
}
local palettes: { [string]: FrozenPalette } = {
	Dark = table.freeze(dark),
	Light = table.freeze(light),
	-- [Control Panel\Colors] of the four themes that ship with Windows 11.
	Aquatic = contrast({
		Window = rgb(32, 32, 32),
		WindowText = white,
		Hotlight = rgb(117, 233, 252),
		GrayText = rgb(166, 166, 166),
		Highlight = rgb(142, 227, 240),
		HighlightText = rgb(38, 59, 80),
		ButtonText = white,
	}),
	Desert = contrast({
		Window = rgb(255, 250, 239),
		WindowText = rgb(61, 61, 61),
		Hotlight = rgb(28, 94, 117),
		GrayText = rgb(103, 103, 103),
		Highlight = rgb(144, 57, 9),
		HighlightText = rgb(255, 245, 227),
		ButtonText = rgb(32, 32, 32),
	}),
	Dusk = contrast({
		Window = rgb(45, 50, 54),
		WindowText = white,
		Hotlight = rgb(112, 235, 222),
		GrayText = rgb(166, 166, 166),
		Highlight = rgb(161, 191, 222),
		HighlightText = rgb(33, 45, 59),
		ButtonText = rgb(182, 246, 240),
	}),
	["Night sky"] = contrast({
		Window = black,
		WindowText = white,
		Hotlight = rgb(128, 128, 255),
		GrayText = rgb(166, 166, 166),
		Highlight = rgb(214, 180, 253),
		HighlightText = rgb(43, 43, 43),
		ButtonText = rgb(255, 238, 50),
	}),
}
local names: { Name } = { "Light", "Dark", "Aquatic", "Desert", "Dusk", "Night sky" }
for _, seed in seeds do
	palettes[seed.Name] = colored(seed)
	table.insert(names, seed.Name)
end
return table.freeze({
	Dark = palettes.Dark,
	Light = palettes.Light,
	-- Every theme, in the order a list should show them.
	Names = table.freeze(names),
	Palettes = table.freeze(palettes),
	contrastRatio = contrastRatio,
	withAccent = withAccent,
	withMaterial = withMaterial,
	snapshotAccent = snapshotAccent,
	luminance = luminance,
	accentInk = accentInk,
	buttonFill = buttonFill,
	disabled = disabled,
	Radius = table.freeze({ Control = 4, Surface = 8 }),
	StrokeWidth = 1,
	ControlHeight = 32,
	Space = table.freeze({ Small = 4, Related = 8, Control = 12, Section = 16, Page = 24 }),
	-- SettingsCard and the smaller items inside a SettingsExpander.
	Row = table.freeze({ Card = 68, Item = 52 }),
	Typography = typeRamp,
	-- Used by Vitra:SetFont before any window exists. Controls read sizes and faces once.
	setTypeface = function(family: string?, scale: number?)
		current.__index = typography(family or builderSans, scale or 1)
	end,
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
