--!strict
-- Writes every built-in palette to src/data/themes.json for the theme gallery.
-- lune run tools/site/scripts/themes.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local Theme = luau.load(fs.readFile("src/Core/Theme.luau"), {
	debugName = "src/Core/Theme.luau",
	environment = roblox :: any,
	injectGlobals = true,
})()

local names: { string } = Theme.Names
	or { "Light", "Dark", "Aquatic", "Desert", "Dusk", "Night sky" }
local themes = {}
for _, name in names do
	local palette = Theme.Palettes[name]
	local colors: { [string]: string }, numbers: { [string]: number } = {}, {}
	for key, value in palette do
		if typeof(value) == "Color3" then
			colors[key] = "#" .. string.lower(value:ToHex())
		elseif type(value) == "number" then
			numbers[key] = math.round(value * 1000) / 1000
		end
	end
	table.insert(themes, {
		name = name,
		kind = if palette.IsContrast then "contrast" elseif name == "Dark" or name == "Light" then "windows" else "more",
		dark = palette.IsDark,
		colors = colors,
		numbers = numbers,
	})
end
fs.writeFile("tools/site/src/data/themes.json", serde.encode("json", { themes = themes }, true) .. "\n")
print(`Exported {#themes} themes`)
