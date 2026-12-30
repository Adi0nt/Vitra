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
	{ name = "Purgare", ref = "v0.1.2", sha256 = "96fe5c307540dc00ea302d9856b037fd6c9c46bc4793757b088d616fed70e74b" },
	{ name = "Nuntiare", ref = "v0.3.2", sha256 = "2006310405cb5e677ef4ddbc12081ccb9b68e421112fde63e468373a38479f3b" },
	{ name = "Fluere", ref = "v0.1.2", sha256 = "e6e6128a5cc66f5cdc86a43def4349dccbc2da495ebc50dafcfe2261a665fd0d" },
	{ name = "Movere", ref = "v0.1.3", sha256 = "99ce4c14592df0becae140a3d6b7dcf4e5d7c140e92585e02c322b9748d0dbf8" },
	{ name = "Premere", ref = "v0.1.4", sha256 = "10e8098d6c896006b3f950f1eea7cc281554794223770c5a5e0bcdbfd38ae1e8" },
	{ name = "Volvere", ref = "v0.1.2", sha256 = "07ef7d33bea8916596e9378469e30a7ba00bbb61ef0151a3d615dafc9822ed5b" },
	{ name = "Tingere", ref = "v0.1.2", sha256 = "02849b265476ec49783a7e54e8303e8462f639183950e5a05cdaceddbc9ac0ba" },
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
