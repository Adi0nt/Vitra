--!strict
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local luau = require("@lune/luau")

local function loadSource(path: string, environment: { [string]: any })
	return luau.load(fs.readFile(path), { debugName = path, environment = environment, injectGlobals = true })
end

local masks = loadSource("src/Core/IconMasks.luau", {})()
for name, mask in masks do
	assert(#mask % 2 == 0, name)
	local samples, ink = 0, 0
	for i = 1, #mask, 2 do
		local run = assert(tonumber(mask:sub(i, i + 1), 16))
		local length = math.floor(run / 16) + 1
		samples += length
		ink += length * (run % 16)
	end
	assert(samples == 1600 and ink > 0 and ink < samples * 15, name)
end

local theme = loadSource("src/Core/Theme.luau", roblox)()
local function ratio(a, b)
	local x, y = theme.luminance(a), theme.luminance(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end
local function checkContrast(p)
	for _, fill in { p.AccentFillDefault, p.AccentFillHover, p.AccentFillPressed } do
		assert(ratio(fill, p.TextOnAccent) >= 4.5, tostring(ratio(fill,p.TextOnAccent)))
	end
	for _, bg in { p.CardFillDefault, p.LayerFillDefault, p.FlyoutFillDefault, p.LayerFillAlt } do
		assert(ratio(bg, p.AccentText) >= 4.5)
		for _, pressed in {false, true} do
			assert(ratio(theme.buttonFill(p, bg, true, true, pressed), p.TextOnAccent) >= 4.5)
		end
		assert(ratio(bg, p.AccentTextPressed) >= 4.5)
		assert(ratio(bg, p.AccentTextHover) >= 4.5)
	end
end
for _, base in {theme.Light,theme.Dark} do
	checkContrast(base)
	for r = 0, 8 do
		for g = 0, 8 do
			for b = 0, 8 do
				local p = theme.withAccent(base,roblox.Color3.new(r/8,g/8,b/8))
				checkContrast(p)
				assert(ratio(p.AccentBase, theme.accentInk(p.AccentBase)) >= 4.5)
				assert(p.StatusSuccess == base.StatusSuccess and p.StatusError == base.StatusError)
			end
		end
	end
end
assert(theme.accentInk(roblox.Color3.fromRGB(0, 120, 212)) == roblox.Color3.new(1, 1, 1))
assert(theme.accentInk(roblox.Color3.fromRGB(255, 185, 0)) == roblox.Color3.new())
assert(theme.Dark.Divider.R > theme.Dark.CardFillDefault.R)
assert(theme.Light.Divider.R < theme.Light.CardFillDefault.R)
assert(theme.Dark.ControlAlt.R < theme.Dark.CardFillDefault.R)
assert(theme.Light.ControlAltPressed.R < theme.Light.ControlAltHover.R)
local enter = theme.Motion.Enter
assert(theme.Motion.Press == 0.083 and theme.Motion.Hover == 0.083 and theme.Motion.Control == 0.167 and theme.Motion.Slide == 0.250)
assert(enter(0) == 0 and enter(1) == 1)
assert(math.abs(enter(0.125) - 0.5) < 1e-6)
for i = 1, 100 do
	assert(enter(i / 100) >= enter((i - 1) / 100))
end
for _, palette in { theme.Dark, theme.Light } do
	assert(table.isfrozen(palette))
	for key, value in palette do
		assert(typeof(theme.Dark[key]) == typeof(value) and typeof(theme.Light[key]) == typeof(value))
	end
end

local Maid = loadSource("src/Core/Maid.luau", {})()
local Creator = loadSource("src/Core/Creator.luau", {
	script = { Parent = { Maid = "Maid" } },
	require = function(name: string)
		assert(name == "Maid")
		return Maid
	end,
})()
local owner = Maid.new()
local order = {}
owner:Give(function()
	table.insert(order, 1)
end)
owner:Give(function()
	table.insert(order, 2)
end)
local root = roblox.Instance.new("Folder")
local function factory()
	return roblox.Instance.new("Frame")
end
local frame = Creator.new(owner, factory, root, function(child)
	assert(child.Parent == nil)
	child.Name = "Configured"
end)
assert(root:FindFirstChild("Configured") == frame)
local failed = factory()
assert(not pcall(
	Creator.new,
	owner,
	function()
		return failed
	end,
	root,
	function()
		error("expected")
	end
))
assert(not pcall(function()
	failed.Parent = root
end))
owner:Destroy()
owner:Destroy()
owner:Give(function()
	table.insert(order, 3)
end)
assert(table.concat(order) == "213" and #root:GetChildren() == 0)
assert(not pcall(Creator.new, owner, factory, root, function() end))
root:Destroy()
-- JSON colors on valid and unfinished drafts.
do
	local Json = loadSource("src/Core/JsonText.luau", {})()
	local function kinds(text: string): string
		local out = {}
		for _, token in Json.tokens(text) do
			table.insert(out, token.kind .. "=" .. text:sub(token.first, token.last))
		end
		return table.concat(out, " ")
	end
	assert(kinds('{"a" : "b", "d":[-1.5e+3,true,null]}') == 'Key="a" String="b" Key="d" Number=-1.5e+3 Keyword=true Keyword=null')
	assert(kinds([["x\"y"]]) == [[String="x\"y"]])
	assert(kinds('{"open\n  "next": 1') == 'String="open Key="next" Number=1', "An open string ends with its line")
	assert(kinds("truex 01a - 1.") == "" and kinds("") == "" and kinds('"') == 'String="' and kinds('"\\') == 'String="\\')
	local text = '<{"a&b": \'1\'}>\n'
	local function strip(value: string): string
		return (value:gsub("<[^>]+>", ""):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&apos;", "'"):gsub("&amp;", "&"))
	end
	local colors = { Key = "#111111", String = "#222222", Number = "#333333", Keyword = "#444444" }
	for from = 0, #text + 1 do
		for to = from, #text + 1 do
			assert(strip(Json.rich(text, colors, from, to)) == text, "Rich text keeps every character")
			assert(strip(Json.rich(text, nil, from, to)) == text)
		end
	end
end
-- Syntax colors and disabled brushes in every theme.
do
	for name, palette in theme.Palettes do
		for _, amount in { 0, 0.045, 0.12 } do
			local p = theme.withMaterial(palette, nil, amount)
			for kind, color in p.Syntax :: any do
				for _, field in { p.ControlFillDefault, p.ControlFillHover, p.ControlFillFocused } do
					assert(theme.contrastRatio(color, field) >= 4.5, `{name} {kind} is hard to read`)
				end
			end
		end
		local muted = theme.disabled(palette)
		assert(muted == theme.disabled(palette) and table.isfrozen(muted))
		assert(muted.TextPrimary == palette.TextDisabled and muted.AccentFillDefault == palette.AccentFillDisabled)
		assert(muted.CardFillDefault == palette.CardFillDefault)
	end
end
-- Optional Config serialization and pluggable storage checks.
do
	local jsonMock = {
		JSONEncode = function(_, tbl)
			return require("@lune/serde").encode("json", tbl)
		end,
		JSONDecode = function(_, str)
			return require("@lune/serde").decode("json", str)
		end,
	}
	local cfgEnv = table.clone(roblox)
	cfgEnv.game = {
		GetService = function(_, name)
			assert(name == "HttpService")
			return jsonMock
		end,
	}
	local Config = loadSource("src/Core/Config.luau", cfgEnv)()
	local flag, num, text, list = true, 42, "hi", { "a", "b" }
	local col, alpha = roblox.Color3.fromRGB(49, 124, 181), 0.25
	local key = roblox.Enum.KeyCode.M
	local lo, hi = 10, 80
	local function bind(get, set)
		return { GetValue = get, SetValue = set }
	end
	local cfg = Config.new({ Prefix = "Test:" })
	cfg:Register("flag", bind(function() return flag end, function(_, v) flag = v end))
	cfg:Register("num", bind(function() return num end, function(_, v) num = v end))
	cfg:Register("text", bind(function() return text end, function(_, v) text = v end))
	cfg:Register("list", bind(function() return list end, function(_, v) list = v end))
	cfg:Register("color", bind(function() return col, alpha end, function(_, c, t) col, alpha = c, t end))
	cfg:Register("key", bind(function() return key end, function(_, k) key = k end))
	cfg:Register("range", bind(function() return lo, hi end, function(_, a, b) lo, hi = a, b end))
	cfg:Ignore("num", true)
	assert(cfg:IsIgnored("num"))
	local ok, err = cfg:Save("slot1")
	assert(ok and err == nil)
	assert(table.concat(cfg:List(), ",") == "slot1")
	flag, num, text, list, col, alpha, key, lo, hi = false, 99, "bye", {}, roblox.Color3.new(), 0, roblox.Enum.KeyCode.Q, 0, 1
	local loaded, lerr = cfg:Load("slot1")
	assert(loaded and lerr == nil)
	assert(flag == true and num == 99 and text == "hi" and table.concat(list, ",") == "a,b")
	assert(math.round(col.R * 255) == 49 and math.round(col.G * 255) == 124 and math.round(col.B * 255) == 181)
	assert(alpha == 0.25 and key == roblox.Enum.KeyCode.M and lo == 10 and hi == 80)
	local okDel = cfg:Delete("slot1")
	assert(okDel and #cfg:List() == 0)
	local badLoad = cfg:Deserialize("{not json")
	assert(not badLoad)
	cfg:Unregister("num")
	assert(not cfg:IsIgnored("num") and cfg:Snapshot().num == nil)
	flag = false
	cfg:Apply({ flag = true, num = 123 })
	assert(flag == true and num == 99)
	cfg:Unregister("flag")
	assert(cfg:Snapshot().flag == nil)
end
-- Custom fonts, with the sUNC file functions replaced by a table.
do
	local serde = require("@lune/serde")
	local environment: { [string]: any } = table.clone(roblox) :: any
	local measured: { any } = {}
	local broken = false
	environment.Instance = {
		new = function()
			return { Destroy = function() end }
		end,
	}
	environment.game = {
		GetService = function(_, name)
			return if name == "HttpService"
				then {
					JSONEncode = function(_, value)
						return serde.encode("json", value)
					end,
				}
				else {
					GetTextBoundsAsync = function(_, params)
						assert(not broken, "Temp read failed")
						table.insert(measured, params.Font)
					end,
				}
		end,
	}
	local fonts = loadSource("src/Core/Fonts.luau", environment)()
	local files: { [string]: string }, folders: { [string]: boolean } = {}, {}
	local requests, status = 0, 200
	local regular = fs.readFile("assets/fonts/selawk.ttf")
	local host = {
		isfile = function(path)
			return files[path] ~= nil
		end,
		isfolder = function(path)
			return folders[path] == true
		end,
		makefolder = function(path)
			local parent = path:match("^(.*)/")
			assert(not parent or folders[parent], "Parents come first")
			folders[path] = true
		end,
		readfile = function(path)
			return assert(files[path])
		end,
		writefile = function(path, data)
			files[path] = data
		end,
		getcustomasset = function(path)
			assert(files[path], path)
			return "rbxasset://custom/" .. path
		end,
		request = function(options)
			requests += 1
			assert(options.Method == "GET")
			local file = options.Url:match("[^/]+$")
			return { StatusCode = status, Body = if status == 200 then fs.readFile("assets/fonts/" .. file) else "<html>" }
		end,
	}
	local function load(changes: { [string]: any }?)
		local options = table.clone(fonts.Selawik)
		options.Host = host
		for key, value in changes or {} do
			options[key] = value
		end
		return fonts.load(options)
	end

	local missing, reason = fonts.load(fonts.Selawik)
	assert(missing == nil and reason:find("isfile"), reason)

	-- A failed download must not leave its error page behind as a font.
	status = 404
	missing, reason = load()
	assert(missing == nil and reason:find("404") and next(files) == nil, reason)
	status, requests = 200, 0

	local face = assert(load())
	assert(face.Family == "rbxasset://custom/Vitra/Fonts/Selawik.json" and requests == 2)
	assert(math.abs(face.Scale - 1) < 0.01, "Selawik already has the x-height Vitra sizes text for")
	local family = serde.decode("json", files["Vitra/Fonts/Selawik.json"])
	assert(#family.faces == 2 and family.faces[1].weight == 400 and family.faces[1].style == "normal")
	assert(family.faces[2].assetId == "rbxasset://custom/Vitra/Fonts/Selawik-600.ttf")
	assert(load() and requests == 2, "Fonts are downloaded once")
	files["Vitra/Fonts/Selawik-400.ttf"] = "<html>"
	assert(load() and requests == 3, "A damaged file is downloaded again")

	-- Segoe UI has the same letters in a taller line box, so its text has to be set larger.
	local hhea = assert(regular:find("hhea", 1, true))
	local at = string.unpack(">I4", regular, hhea + 8) + 5
	files["mine.ttf"] = regular:sub(1, at - 1) .. string.pack(">i2i2", 2210, -514) .. regular:sub(at + 4)
	local tall = assert(load({ Faces = { { File = "mine.ttf" } } }))
	assert(math.abs(tall.Scale - 1.106) < 0.01, tostring(tall.Scale))
	assert(assert(load({ Scale = 1.05 })).Scale == 1.05)
	files["mine.ttf"] = "wOF2"
	missing, reason = load({ Faces = { { File = "mine.ttf" } } })
	assert(missing == nil and reason:find("TrueType"), reason)
	missing, reason = load({ Faces = { { File = "absent.ttf" } } })
	assert(missing == nil and reason:find("absent.ttf"), reason)

	assert(fonts.preload(face) and #measured == 3 and measured[3].Weight == roblox.Enum.FontWeight.SemiBold)
	broken = true
	local ok, problem = fonts.preload(face)
	assert(not ok and problem:find("Temp read failed"), problem)

	local kind = theme.Typography
	assert(not kind.Custom and kind.BodySize == 16)
	theme.setTypeface(tall.Family, tall.Scale)
	assert(kind.Custom and kind.BodySize == 18 and kind.CaptionSize == 15 and kind.TitleSize == 35)
	assert(kind.SemiBoldFace.Family == tall.Family)
	assert(not pcall(function()
		kind.BodySize = 1
	end))
	theme.setTypeface()
	assert(not kind.Custom and kind.BodySize == 16 and kind.BodyFace.Family:find("BuilderSans"))
end
luau.compile(fs.readFile("examples/Demo.client.luau"))
luau.compile(fs.readFile("src/init.luau"))
print("Vitra foundation checks passed")
