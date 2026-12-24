--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local stage = "dist/.stage"
if not fs.isDir("dist") then
	fs.writeDir("dist")
end
assert(not fs.isDir(stage), "Staging directory already exists")
fs.writeDir(stage)
local function build()
	for _, folder in { "Core", "Components", "" } do
		local prefix = if folder == "" then "" else folder .. "/"
		if folder ~= "" then
			fs.writeDir(stage .. "/" .. folder)
		end
		for _, name in fs.readDir("src/" .. prefix) do
			if not name:match("%.luau$") then
				continue
			end
			local path = prefix .. name
			local source = fs.readFile("src/" .. path):gsub("\r\n", "\n")
			if name == "FluxRuntime.luau" then
				-- Keep the third-party runtime opaque to Darklua's Luau type hoisting.
				source = "return __VITRA_FLUX_RUNTIME"
			end
			source = source:gsub("local Core = script%.Parent%.Parent%.Core\n", "")
			source = source:gsub("require%(([%w_.]+)%)", function(ref)
				local relative = ref:gsub("^script%.Parent%.Parent%.Core%.", "../Core/")
					:gsub("^Core%.", "../Core/")
					:gsub("^script%.Parent%.", "./")
					:gsub("^script%.Components%.", "./Components/")
					:gsub("^script%.Core%.", "./Core/")
				assert(relative ~= ref, "Unknown dependency " .. ref)
				return 'require("' .. relative .. '")'
			end)
			fs.writeFile(stage .. "/" .. path, source)
		end
	end
	local result = process.exec(
		process.args[1] or "darklua",
		{ "process", "-c", "tools/bundle.json", stage .. "/init.luau", stage .. "/Vitra.luau" }
	)
	assert(result.ok, result.stderr)
	local source = "--!strict\n-- Generated from src by tools/bundle.luau\n" .. fs.readFile(stage .. "/Vitra.luau")
	assert(not source:find("%f[%w]require%s*%(") and not source:find("%f[%w]script%."), "Unresolved dependency")
	-- Darklua hoists aliases above their module locals. Resolve the frozen palette
	-- structurally, then place section-dependent types after the Section factory.
	local palette = assert(source:match("type (Palette__%w+_TYPE_%w+) = {"))
	source = source:gsub(" = typeof%(Theme%.Dark%)\n", " = typeof(table.freeze((nil::any)::" .. palette .. "))\n")
	local start = assert(source:find("type Section__"))
	local stop = assert(source:find("local __DARKLUA_BUNDLE_MODULES ="))
	local section = assert(source:match("local Section = (__DARKLUA_BUNDLE_MODULES%.[%w_]+%(%))"))
	local aliases = source:sub(start, stop - 1):gsub("typeof%(new%(", "typeof(" .. section .. ".new(")
	source = source:sub(1, start - 1) .. source:sub(stop)
	local factory = assert(source:find("function " .. section, 1, true))
	local boundary = assert(source:find("\n    do\n", factory, true))
	source = source:sub(1, boundary) .. "end\n" .. aliases .. "do\n" .. source:sub(boundary + 1)
	-- Mark imports used only by the original type aliases as intentionally unused.
	source = source
		:gsub("\nlocal (Tab) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (Section) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (Dropdown) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (ListView) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (TreeView) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (TabView) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (SplitView) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (ItemsRepeater) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (Actions) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (CommandBar) = ", "\nlocal _%1 = ")
		:gsub("\nlocal (NavigationExtras) = ", "\nlocal _%1 = ")
	source = source:gsub("local function __modImpl%(%)\n(.-)\n        end\n", function(body)
		if not body:find("Maid%.") then
			body = body:gsub("local Maid = ", "local _Maid = ")
		end
		return "local function __modImpl()\n" .. body .. "\n        end\n"
	end)
	fs.writeFile(stage .. "/Vitra.luau", source)
	local format = process.exec(process.args[2] or "stylua", { "--syntax", "Luau", stage .. "/Vitra.luau" })
	assert(format.ok, format.stderr)
	source = fs.readFile(stage .. "/Vitra.luau")
	-- Preserve the public type aliases but pack the generated release for Studio.
	local runtime = fs.readFile("src/Core/FluxRuntime.luau"):gsub("\r\n", "\n")
	local dense = process.exec(
		process.args[1] or "darklua",
		{ "process", "-c", "tools/compact.json", stage .. "/Vitra.luau", stage .. "/compact.luau" }
	)
	assert(dense.ok, dense.stderr)
	local packed = fs.readFile(stage .. "/compact.luau")
	assert(packed:find("__VITRA_FLUX_RUNTIME", 1, true))
	source = "--!nocheck\n--!nolint\n-- Generated Vitra with Flux 0.6.0. Edit the strict modules in src.\nlocal __VITRA_FLUX_RUNTIME=(function()\n"
		.. runtime
		.. "\nend)()\n"
		.. packed
	source = "--[[\n" .. fs.readFile("tools/FluentIcons.LICENSE") .. "\n]]\n" .. source
	-- Darklua sometimes wraps immediately after a space. Verify trimming
	-- these line endings cannot change a literal in the release.
	local trimmed = source:gsub("[ \t]+\n", "\n")
	assert(luau.compile(source) == luau.compile(trimmed), "Whitespace changed bundle bytecode")
	source = trimmed
	-- Executors choose their own compiler settings. Debug level 2 keeps a register for every
	-- constant, so a module can fit under the limit of 200 locals at one level and not another.
	for optimizationLevel = 0, 2 do
		for debugLevel = 0, 2 do
			local compiled, message = pcall(luau.compile, source, {
				optimizationLevel = optimizationLevel,
				debugLevel = debugLevel,
			})
			assert(compiled, `Bundle fails at optimization {optimizationLevel}, debug {debugLevel}: {message}`)
		end
	end
	local module = roblox.Instance.new("ModuleScript")
	module.Name = "Vitra"
	module.Source = source
	local model = roblox.serializeModel({ module })
	local roots = roblox.deserializeModel(model)
	assert(#roots == 1 and roots[1]:IsA("ModuleScript") and roots[1].Name == "Vitra")
	assert(#roots[1]:GetChildren() == 0 and roots[1].Source == source, "Model round-trip failed")
	fs.writeFile("dist/Vitra.luau", source)
	fs.writeFile("dist/Vitra.rbxm", model)
	print("Generated standalone Vitra", #source, "bytes")
end
local ok, err = pcall(build)
fs.removeDir(stage)
if not ok then
	error(err)
end
