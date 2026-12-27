--!strict
-- Refreshes the Struere libraries in src/Core from their pinned releases and checks each one.
--   lune run tools/vendor.luau            download and replace
--   lune run tools/vendor.luau check      only check the files already here
-- To update one, change its ref, run this, and copy the hash it reports.
local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")
local serde = require("@lune/serde")
local task = require("@lune/task")

local PINS = {
	{ name = "Purgare", ref = "d4c9142", sha256 = "738c6677d210f6d82ae5b9999a7e480822ae84422083f1d495d461ea7587f492" },
	{ name = "Nuntiare", ref = "v0.3.0", sha256 = "6df7f14a283b29b7da3e2ec5da9d80df8085a3b3d894787376a085cda9cbbc78" },
	{ name = "Fluere", ref = "v0.1.0", sha256 = "38c44f1097080d5f43ed99a46c6d67cf85aeaa2623bc873f9c42b87f46bc7f35" },
	{ name = "Movere", ref = "v0.1.1", sha256 = "f6162a728a6989efd4f1fbd3f2119f7a50cd8cb743f0572178722e27c2355c6e" },
	{ name = "Premere", ref = "v0.1.0", sha256 = "ccbebca20e065249ead70c5d4a40485c28ac207b3978252900bbf965eb3aa81e" },
	{ name = "Volvere", ref = "v0.1.0", sha256 = "1b01d9e054470d2e7a4ffb146ab1b823be2877bbb8e18ef9f85820cfbbc3631c" },
	{ name = "Tingere", ref = "v0.1.0", sha256 = "3c189e44d0e04a9a74f06da08072355f26f53dc4e3d33905f766c432000e2df3" },
}

local function normalized(source: string): string
	return (source:gsub("\r\n", "\n"))
end

-- GitHub answers with the occasional 503.
local function download(url: string): string
	local problem = ""
	for attempt = 1, 5 do
		local ok, response = pcall(net.request, url)
		if ok and response.ok then
			return response.body
		end
		problem = if ok then `HTTP {response.statusCode}` else tostring(response)
		task.wait(attempt)
	end
	error(`{url}: {problem}`)
end

local failed = false
for _, pin in PINS do
	local path = `src/Core/{pin.name}.luau`
	local source: string
	if process.args[1] == "check" then
		source = fs.readFile(path)
	else
		local url = `https://raw.githubusercontent.com/struere/{pin.name:lower()}/{pin.ref}/src/init.luau`
		source = download(url)
	end
	source = normalized(source)
	local hash = serde.hash("sha256", source)
	if hash ~= pin.sha256 then
		failed = true
		print(`FAIL {pin.name} {pin.ref}: expected {pin.sha256}, got {hash}`)
	else
		if process.args[1] ~= "check" then
			fs.writeFile(path, source)
		end
		print(`ok   {pin.name} {pin.ref}`)
	end
end
if failed then
	process.exit(1)
end
