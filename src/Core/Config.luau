--!strict
local HttpService = game:GetService("HttpService")

export type StorageAdapter = {
	Read: (key: string) -> string?,
	Write: (key: string, data: string) -> (),
	Delete: ((key: string) -> ())?,
	List: (() -> { string })?,
}

export type ControlBinding = {
	GetValue: (self: any) -> any,
	SetValue: (self: any, value: any, extra: any?) -> (),
}

export type Options = {
	Prefix: string?,
	Storage: StorageAdapter?,
}

export type Config = {
	Register: (self: Config, id: string, control: ControlBinding) -> (),
	Unregister: (self: Config, id: string) -> (),
	Ignore: (self: Config, id: string, ignored: boolean?) -> (),
	IsIgnored: (self: Config, id: string) -> boolean,
	Snapshot: (self: Config) -> { [string]: any },
	Apply: (self: Config, data: { [string]: any }) -> (),
	Serialize: (self: Config) -> string,
	Deserialize: (self: Config, json: string) -> (boolean, string?),
	Save: (self: Config, name: string?) -> (boolean, string?),
	Load: (self: Config, name: string?) -> (boolean, string?),
	Delete: (self: Config, name: string?) -> (boolean, string?),
	List: (self: Config) -> { string },
}

local function encodeValue(primary: any, secondary: any): any
	local kind = typeof(primary)
	if kind == "Color3" then
		return {
			__type = "Color3",
			hex = primary:ToHex(),
			transparency = if type(secondary) == "number" then secondary else nil,
		}
	elseif kind == "EnumItem" then
		local item: EnumItem = primary
		return {
			__type = "Enum",
			enum = (tostring(item.EnumType):gsub("^Enum%.", "")),
			name = item.Name,
		}
	elseif type(primary) == "number" and type(secondary) == "number" then
		return { __type = "Range", low = primary, high = secondary }
	elseif type(primary) == "table" then
		return table.clone(primary)
	end
	return primary
end

local function decodeValue(raw: any): (boolean, any, any)
	if type(raw) == "table" then
		local tag = raw.__type
		if tag == "Color3" and type(raw.hex) == "string" then
			local ok, color = pcall(Color3.fromHex, raw.hex)
			if ok then
				return true, color, raw.transparency
			end
			return false, nil, nil
		elseif tag == "Enum" and type(raw.enum) == "string" and type(raw.name) == "string" then
			local enumOk, enumType = pcall(function()
				return (Enum :: any)[raw.enum]
			end)
			if enumOk and enumType then
				local itemOk, item = pcall(function()
					return enumType[raw.name]
				end)
				if itemOk and item ~= nil then
					return true, item, nil
				end
			end
			return false, nil, nil
		elseif tag == "Range" and type(raw.low) == "number" and type(raw.high) == "number" then
			return true, raw.low, raw.high
		end
		return true, table.clone(raw), nil
	end
	return true, raw, nil
end

local function new(options: Options?): Config
	local cfg: Options = options or {}
	local prefix = cfg.Prefix or "VitraConfig:"
	local prefixLen = #prefix
	local storage = cfg.Storage
	local registry: { [string]: ControlBinding } = {}
	local ignored: { [string]: boolean } = {}
	local memory: { [string]: string } = {}

	local function keyFor(name: string?): string
		return prefix .. (name or "default")
	end

	local self: Config
	self = {
		Register = function(_self: Config, id: string, control: ControlBinding)
			assert(id:find("%S"), "Config id must be nonempty")
			registry[id] = control
		end,
		Unregister = function(_self: Config, id: string)
			registry[id] = nil
			ignored[id] = nil
		end,
		Ignore = function(_self: Config, id: string, state: boolean?)
			ignored[id] = state ~= false
		end,
		IsIgnored = function(_self: Config, id: string): boolean
			return ignored[id] == true
		end,
		Snapshot = function(_self: Config): { [string]: any }
			local out: { [string]: any } = {}
			for id, control in registry do
				if not ignored[id] then
					-- Forward the complete return pack for ranges and color transparency.
					out[id] = encodeValue(control:GetValue())
				end
			end
			return out
		end,
		Apply = function(_self: Config, data: { [string]: any })
			if type(data) ~= "table" then
				return
			end
			for id, control in registry do
				local raw = data[id]
				if not ignored[id] and raw ~= nil then
					local ok, first, second = decodeValue(raw)
					if ok then
						if second ~= nil then
							pcall(control.SetValue, control, first, second)
						else
							pcall(control.SetValue, control, first)
						end
					end
				end
			end
		end,
		Serialize = function(_self: Config): string
			return HttpService:JSONEncode(self:Snapshot())
		end,
		Deserialize = function(_self: Config, json: string): (boolean, string?)
			local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
			if not ok or type(decoded) ~= "table" then
				return false, if ok then "Expected JSON object" else tostring(decoded)
			end
			_self:Apply(decoded)
			return true, nil
		end,
		Save = function(_self: Config, name: string?): (boolean, string?)
			local key = keyFor(name)
			local json = self:Serialize()
			if storage then
				local ok, err = pcall(storage.Write, key, json)
				return ok, if ok then nil else tostring(err)
			end
			memory[key] = json
			return true, nil
		end,
		Load = function(_self: Config, name: string?): (boolean, string?)
			local key = keyFor(name)
			local raw: string? = nil
			if storage then
				local ok, value = pcall(storage.Read, key)
				if not ok then
					return false, tostring(value)
				end
				raw = value
			else
				raw = memory[key]
			end
			if type(raw) ~= "string" then
				return false, "Config not found"
			end
			return _self:Deserialize(raw)
		end,
		Delete = function(_self: Config, name: string?): (boolean, string?)
			local key = keyFor(name)
			if storage and storage.Delete then
				local ok, err = pcall(storage.Delete, key)
				return ok, if ok then nil else tostring(err)
			end
			memory[key] = nil
			return true, nil
		end,
		List = function(_self: Config): { string }
			if storage and storage.List then
				local ok, list = pcall(storage.List)
				if ok and type(list) == "table" then
					return list
				end
				return {}
			end
			local names: { string } = {}
			for key in memory do
				if key:sub(1, prefixLen) == prefix then
					table.insert(names, key:sub(prefixLen + 1))
				end
			end
			table.sort(names)
			return names
		end,
	}
	return self
end

return table.freeze({ new = new })
