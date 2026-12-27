--!strict
local Theme = require(script.Parent.Theme)
local Purgare = require(script.Parent.Purgare)
local GuiService = game:GetService("GuiService")

export type Backdrop = "Solid" | "Mica" | "Acrylic"
export type Motion = "Full" | "Reduced" | "Off"
-- Store channels without rounding to 8-bit hex. Config passes nested tables to JSON.
type Channels = { number }
export type Settings = {
	Theme: Theme.Name,
	Accent: (Channels | { [string]: Channels })?,
	AccentTitleBar: boolean,
	Backdrop: Backdrop,
	GlassBlur: boolean?,
	TransparencyEffects: boolean?,
	Motion: Motion?,
	Scale: number?,
	RecentColors: { string }?,
}
local stops = { "AccentDark3", "AccentDark2", "AccentDark1", "Accent", "AccentLight1", "AccentLight2", "AccentLight3" }

local function sameAccent(a: Theme.FrozenAccent?, b: Theme.FrozenAccent?): boolean
	if a == b then
		return true
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for _, key in stops do
		if (a :: any)[key] ~= (b :: any)[key] then
			return false
		end
	end
	return true
end
local function channels(c: Color3): Channels
	return { c.R, c.G, c.B }
end
local function encode(c: Theme.FrozenAccent?): (Channels | { [string]: Channels })?
	if type(c) ~= "table" then
		return if c then channels(c) else nil
	end
	local result: { [string]: Channels } = {}
	for _, key in stops do
		result[key] = channels((c :: any)[key])
	end
	return result
end
local function color(values: Channels): Color3
	assert(type(values) == "table" and #values == 3, "Expected RGB channels")
	for i = 1, 3 do
		local v = values[i]
		assert(type(v) == "number" and v >= 0 and v <= 1, "Invalid color channel")
	end
	return Color3.new(values[1], values[2], values[3])
end
local function validate(s: Settings): (Theme.FrozenAccent?, { string })
	assert(Theme.Palettes[s.Theme] and type(s.AccentTitleBar) == "boolean", "Invalid theme or title bar")
	assert(s.Backdrop == "Mica" or s.Backdrop == "Acrylic" or s.Backdrop == "Solid", "Invalid backdrop")
	assert(s.GlassBlur == nil or type(s.GlassBlur) == "boolean", "Invalid glass option")
	assert(s.TransparencyEffects == nil or type(s.TransparencyEffects) == "boolean", "Invalid transparency")
	assert(s.Motion == nil or s.Motion == "Full" or s.Motion == "Reduced" or s.Motion == "Off", "Invalid motion mode")
	assert(s.Scale == nil or (type(s.Scale) == "number" and math.abs(s.Scale) < math.huge), "Invalid scale")
	local recent: { string } = {}
	if s.RecentColors then
		assert(type(s.RecentColors) == "table" and #s.RecentColors <= 6, "Invalid recent colors")
		for _, hex in ipairs(s.RecentColors) do
			assert(type(hex) == "string" and #hex == 6 and hex:match("^%x+$"), "Invalid recent color")
			table.insert(recent, hex)
		end
	end
	local value = s.Accent
	if value == nil then
		return nil, recent
	end
	assert(type(value) == "table", "Invalid accent")
	if (value :: any).Accent then
		local ramp: { [string]: Color3 } = {}
		for _, key in stops do
			ramp[key] = color((value :: any)[key])
		end
		return Theme.snapshotAccent(ramp :: any), recent
	end
	return color(value :: Channels), recent
end

-- Some clients lack one or more preferences. Probe each independently.
local function observe(owner: Purgare.Purgare, key: string, update: (any) -> ())
	local function refresh()
		local ok, value = pcall(function()
			return (GuiService :: any)[key]
		end)
		if ok and value ~= nil and not owner:IsDestroyed() then
			update(value)
			return true
		end
		return false
	end
	if refresh() then
		pcall(function()
			owner:Connect(GuiService:GetPropertyChangedSignal(key), function()
				refresh()
			end)
		end)
	end
end
return table.freeze({ sameAccent = sameAccent, encode = encode, validate = validate, observe = observe })
