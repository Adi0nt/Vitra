export type ThemeKind = 'windows' | 'contrast' | 'more';

export interface ThemeColors {
	AccentBase: string;
	AccentFillDefault: string;
	AccentFillDisabled: string;
	AccentFillHover: string;
	AccentFillPressed: string;
	AccentText: string;
	AccentTextHover: string;
	AccentTextPressed: string;
	CardFillDefault: string;
	CardStroke: string;
	CloseHover: string;
	ClosePressed: string;
	ControlAlt: string;
	ControlAltHover: string;
	ControlAltPressed: string;
	ControlFillDefault: string;
	ControlFillDisabled: string;
	ControlFillFocused: string;
	ControlFillHover: string;
	ControlFillPressed: string;
	ControlSolid: string;
	DialogFill: string;
	DialogStroke: string;
	Divider: string;
	FlyoutFillDefault: string;
	FocusStroke: string;
	LayerFillAlt: string;
	LayerFillDefault: string;
	LayerStroke: string;
	Scrim: string;
	Shadow: string;
	SliderTrack: string;
	StatusError: string;
	StatusErrorFill: string;
	StatusInfo: string;
	StatusInfoFill: string;
	StatusSuccess: string;
	StatusSuccessFill: string;
	StatusWarning: string;
	StatusWarningFill: string;
	StrokeDefault: string;
	StrokeStrong: string;
	StrokeStrongDisabled: string;
	SubtleFillHover: string;
	SubtleFillPressed: string;
	TextDisabled: string;
	TextOnAccent: string;
	TextOnAccentDisabled: string;
	TextOnAccentSecondary: string;
	TextPrimary: string;
	TextSecondary: string;
	TextTertiary: string;
	[key: string]: string;
}

export interface ThemeNumbers {
	DialogStrokeTransparency: number;
	FlyoutStrokeTransparency: number;
	ScrimTransparency: number;
	ShadowTransparency: number;
	SubtleFillHoverTransparency: number;
	SubtleFillPressedTransparency: number;
	[key: string]: number;
}

export interface ThemeEntry {
	name: string;
	kind: ThemeKind;
	dark: boolean;
	colors: ThemeColors;
	numbers: ThemeNumbers;
}

export interface ThemesData {
	themes: ThemeEntry[];
}

export interface PreviewShot {
	label: string;
	alt: string;
	file: string;
}

export interface SiteData {
	version: string;
	repoUrl: string;
	quickstart: {
		code: string;
	};
	previews: PreviewShot[];
}
