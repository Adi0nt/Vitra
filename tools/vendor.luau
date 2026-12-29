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
	{ name = "Purgare", ref = "v0.1.1", sha256 = "eab05e08b025d412ac54e6369e94760f21d76ba21aec478d1135ba0c85c426d7" },
	{ name = "Nuntiare", ref = "v0.3.1", sha256 = "574e4fb66bd307b76dd3caad6889d31b7485cd480d9511ef68eb26b8d0279cc3" },
	{ name = "Fluere", ref = "v0.1.1", sha256 = "86c3b908805c80753684b7820837eb20603c571c03d654f9e208e425e16c1533" },
	{ name = "Movere", ref = "v0.1.2", sha256 = "4ca239f443695454dd36e9f1a6c919223f28d5513b7961d0ebe842fd1a2b5460" },
	{ name = "Premere", ref = "v0.1.1", sha256 = "ec003870bf6cf4c61a85bb5f7cbfe20af1c342365af42f1b72f9ed782f4ae27e" },
	{ name = "Volvere", ref = "v0.1.1", sha256 = "4feda0b84507383de7e9cc38bc3c4d7a8434fab96ceb46d82d7cec10216ca1af" },
	{ name = "Tingere", ref = "v0.1.1", sha256 = "9c002022a3508c407efe4dddeff1c9942ac02f806aed5307f1316fd68b7274a1" },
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
