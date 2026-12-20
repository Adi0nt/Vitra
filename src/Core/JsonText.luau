--!strict
-- Validate the source tokens directly. Decoding to Luau and re-encoding
-- would lose nulls, empty objects, key order and numeric precision.
local function parse(text: string, pretty: boolean?): (string?, string?)
	local pos = 1
	local output: {string} = {}
	local function emit(token: string)
		if pretty then table.insert(output, token) end
	end
	local function newline(depth: number)
		if pretty then emit("\n" .. string.rep("  ", depth)) end
	end
	local function skip()
		pos = text:find("[^ \t\r\n]", pos) or #text + 1
	end
	local function take(token: string): boolean
		if text:sub(pos, pos + #token - 1) ~= token then return false end
		pos += #token
		emit(token)
		return true
	end
	local function quoted()
		local start = pos
		if text:sub(pos, pos) ~= '"' then error("Expected a quoted key", 0) end
		pos += 1
		while true do
			pos = text:find('[%z\1-\31"\\]', pos) or #text + 1
			local c = text:sub(pos, pos)
			if c == '"' then
				emit(text:sub(start, pos))
				pos += 1
				return
			end
			if c ~= "\\" then error("Unclosed string or unescaped control character", 0) end
			pos += 1
			if text:sub(pos, pos) == "u" then
				if not text:match("^%x%x%x%x", pos + 1) then error("Invalid Unicode escape", 0) end
				pos += 5
			elseif text:match('^["\\/bfnrt]', pos) then
				pos += 1
			else
				error("Invalid escape", 0)
			end
		end
	end
	local function digits()
		local _, last = text:find("^%d+", pos)
		if not last then error("Expected digits", 0) end
		emit(text:sub(pos, last))
		pos = last + 1
	end
	local function value(depth: number)
		skip()
		local c = text:sub(pos, pos)
		if c == "{" or c == "[" then
			if depth >= 64 then error("Nesting exceeds 64 levels", 0) end
			local close = if c == "{" then "}" else "]"
			take(c)
			skip()
			if take(close) then return end
			repeat
				skip()
				newline(depth + 1)
				if c == "{" then
					quoted()
					skip()
					if not take(":") then error("Expected ':'", 0) end
					emit(" ")
				end
				value(depth + 1)
				skip()
			until not take(",")
			newline(depth)
			if not take(close) then error("Expected ',' or '" .. close .. "'", 0) end
		elseif c == '"' then
			quoted()
		elseif c == "-" or c:match("%d") then
			take("-")
			if not take("0") then digits() end
			if take(".") then digits() end
			if take("e") or take("E") then
				if not take("+") then take("-") end
				digits()
			end
		elseif not (take("true") or take("false") or take("null")) then
			error("Expected a JSON value", 0)
		end
	end
	local ok, problem = pcall(function()
		local _, bad = utf8.len(text)
		if bad then pos = bad; error("Invalid UTF-8", 0) end
		value(0)
		skip()
		if pos <= #text then error("Unexpected trailing text", 0) end
	end)
	if not ok then
		local prefix = text:sub(1, pos - 1):gsub("\r\n", "\n"):gsub("\r", "\n")
		local _, count = prefix:gsub("\n", "")
		local tail = prefix:match("[^\n]*$") or ""
		return nil, string.format("Line %d, column %d · %s", count + 1, (utf8.len(tail) or #tail) + 1, tostring(problem))
	end
	return if pretty then table.concat(output) else text, nil
end
return table.freeze({ parse = parse })
