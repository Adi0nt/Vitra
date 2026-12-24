--!nonstrict
--!nolint UnknownGlobal
-- Loads font files through the sUNC file functions (https://docs.sunc.io/). A regular Roblox client
-- has none of them, so every one is looked up when a font is loaded and never when Vitra starts.
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

export type Typeface = {
	-- A font family: rbxassetid://, rbxasset:// or the result of getcustomasset.
	Family: string,
	-- Multiplies every text size, for fonts that Roblox draws smaller or larger than Builder Sans.
	Scale: number?,
}
export type Face = {
	Weight: Enum.FontWeight?,
	Style: Enum.FontStyle?,
	-- A .ttf or .otf file that is already in the workspace folder.
	File: string?,
	-- Or a direct link to one. It is downloaded once and kept in Folder.
	Url: string?,
}
export type Host = {
	isfile: (path: string) -> boolean,
	isfolder: (path: string) -> boolean,
	makefolder: (path: string) -> (),
	readfile: (path: string) -> string,
	writefile: (path: string, data: string) -> (),
	getcustomasset: (path: string) -> string,
	request: ((options: { Url: string, Method: string }) -> { StatusCode: number, Body: string })?,
}
export type Options = {
	Name: string,
	Faces: { Face },
	Folder: string?,
	Scale: number?,
	Host: Host?,
}

local function findHost(): any
	return {
		isfile = isfile,
		isfolder = isfolder,
		makefolder = makefolder,
		readfile = readfile,
		writefile = writefile,
		getcustomasset = getcustomasset,
		request = request,
	}
end

-- Catches a saved error page or a web font before Roblox caches the failed read for the session.
local function isFont(data: string): boolean
	local tag = data:sub(1, 4)
	return tag == "\0\1\0\0" or tag == "OTTO" or tag == "true"
end

-- Roblox divides TextSize by the line height in the font's hhea table, so a font with a tall line
-- box comes out small. Scale it until its x-height matches Builder Sans, which every size assumes.
local BUILDER_X_HEIGHT = 0.524 / 1.26
local function naturalScale(data: string): number
	local function int(format: string, at: number): number
		return (string.unpack(format, data, at + 1))
	end
	local tables = {}
	for i = 0, int(">I2", 4) - 1 do
		local record = 12 + 16 * i
		tables[data:sub(record + 1, record + 4)] = int(">I4", record + 8)
	end
	local hhea, os2 = tables["hhea"], tables["OS/2"]
	-- The x-height arrived in version 2 of the OS/2 table.
	if not hhea or not os2 or int(">I2", os2) < 2 then
		return 1
	end
	local line = int(">i2", hhea + 4) - int(">i2", hhea + 6) + int(">i2", hhea + 8)
	local xHeight = int(">i2", os2 + 86)
	if line <= 0 or xHeight <= 0 then
		return 1
	end
	-- Labels are 18 to 20px tall, so larger text would no longer fit its line.
	return math.clamp(BUILDER_X_HEIGHT * line / xHeight, 0.8, 1.2)
end

local function build(options: Options): Typeface
	local host = options.Host or findHost()
	for _, name in { "isfile", "isfolder", "makefolder", "readfile", "writefile", "getcustomasset" } do
		if type(host[name]) ~= "function" then
			error(`Custom fonts need {name}, which this environment does not have`, 0)
		end
	end
	assert(#options.Faces > 0, "A font needs at least one face")
	local name = options.Name:gsub("[^%w _-]", "")
	assert(name:find("%w"), "A font needs a name")
	local folder = options.Folder or "Vitra/Fonts"
	local path = ""
	for part in folder:gmatch("[^/\\]+") do
		path ..= (if path == "" then "" else "/") .. part
		if not host.isfolder(path) then
			host.makefolder(path)
		end
	end

	local faces = {}
	local scale, nearest = 1, math.huge
	for _, face in options.Faces do
		local weight = (face.Weight or Enum.FontWeight.Regular).Value
		local style = if face.Style == Enum.FontStyle.Italic then "italic" else "normal"
		local file = face.File
		local data: string
		if file then
			if not host.isfile(file) then
				error(`{file} is not in the workspace folder`, 0)
			end
			data = host.readfile(file)
		else
			local url = assert(face.Url, "A font face needs a File or a Url")
			local extension = if url:lower():find("%.otf") then "otf" else "ttf"
			file = `{path}/{name}-{weight}{if style == "italic" then "i" else ""}.{extension}`
			data = if host.isfile(file) then host.readfile(file) else ""
			if not isFont(data) then
				if not host.request then
					error("Downloading a font needs request, which this environment does not have", 0)
				end
				local response = host.request({ Url = url, Method = "GET" })
				if response.StatusCode ~= 200 then
					error(`{url} answered with status {response.StatusCode}`, 0)
				end
				data = response.Body
				if isFont(data) then
					host.writefile(file, data)
				end
			end
		end
		if not isFont(data) then
			error(`{file} is not a TrueType or OpenType font`, 0)
		end
		if math.abs(weight - 400) < nearest then
			nearest = math.abs(weight - 400)
			local ok, value = pcall(naturalScale, data)
			scale = if ok then value else 1
		end
		table.insert(faces, {
			name = `{weight} {style}`,
			weight = weight,
			style = style,
			assetId = host.getcustomasset(file),
		})
	end
	-- Asset ids can change between sessions, so the family is written again every time.
	local family = `{path}/{name}.json`
	host.writefile(family, HttpService:JSONEncode({ name = name, faces = faces }))
	return { Family = host.getcustomasset(family), Scale = options.Scale or scale }
end

-- Text created before its font has loaded keeps the fallback's metrics, and measuring it would yield
-- halfway through a layout. Load every weight Vitra uses before any control asks for one.
local function preload(font: Typeface): (boolean, string?)
	for _, weight in { Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold } do
		local params = Instance.new("GetTextBoundsParams")
		params.Text = "Vitra"
		params.Size = 16
		params.Width = 1000
		local ok, problem = pcall(function()
			params.Font = Font.new(font.Family, weight)
			TextService:GetTextBoundsAsync(params)
		end)
		params:Destroy()
		if not ok then
			return false, `Roblox could not load {font.Family}: {problem}`
		end
	end
	return true, nil
end

local source = "https://raw.githubusercontent.com/Adi0nt/Vitra/main/assets/fonts/"
-- Microsoft's open replacement for Segoe UI, with the same widths. SIL Open Font License 1.1.
local selawik: Options = {
	Name = "Selawik",
	Faces = {
		{ Weight = Enum.FontWeight.Regular, Url = source .. "selawk.ttf" },
		{ Weight = Enum.FontWeight.SemiBold, Url = source .. "selawksb.ttf" },
	},
}

return table.freeze({
	Selawik = selawik,
	preload = preload,
	-- Returns the typeface, or nil and the reason. Yields while it downloads.
	load = function(options: Options): (Typeface?, string?)
		local ok, result = pcall(build, options)
		if ok then
			return result, nil
		end
		return nil, tostring(result)
	end,
})
