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

export type Kind = "Key" | "String" | "Number" | "Keyword"
type Token = { first: number, last: number, kind: Kind }
-- Find what can be colored in a draft that may not be valid yet. An unclosed string ends with its line.
local function tokens(text: string): { Token }
	local found: { Token } = {}
	local pos = 1
	while true do
		local start = text:find('["%-%d%a]', pos)
		if not start then
			return found
		end
		local last: number = start
		local kind: Kind? = nil
		if text:sub(start, start) == '"' then
			local at = start + 1
			while true do
				local stop = text:find('["\\\r\n]', at)
				if not stop then
					last = #text
					break
				end
				local c = text:sub(stop, stop)
				if c == "\\" and not text:find("^[\r\n]", stop + 1) then
					at = stop + 2
				else
					last = if c == '"' then stop elseif c == "\\" then stop else stop - 1
					break
				end
			end
			last = math.min(last, #text)
			kind = if text:find("^[ \t\r\n]*:", last + 1) then "Key" else "String"
		else
			local _, wordEnd = text:find("^[%w_%.%+%-]+", start)
			last = wordEnd or start
			local word = text:sub(start, last)
			if word == "true" or word == "false" or word == "null" then
				kind = "Keyword"
			elseif
				word:find("^%-?%d+$")
				or word:find("^%-?%d+%.%d+$")
				or word:find("^%-?%d+[eE][%+%-]?%d+$")
				or word:find("^%-?%d+%.%d+[eE][%+%-]?%d+$")
			then
				kind = "Number"
			end
		end
		if kind then
			table.insert(found, { first = start, last = last, kind = kind })
		end
		pos = last + 1
	end
end
local entities = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
-- Rich text with the same characters as the source, so it wraps the same way. The range from
-- `from` up to `to` is left see-through, for a selection drawn underneath. No colors keeps one ink.
local function rich(text: string, colors: { [Kind]: string }?, from: number?, to: number?): string
	local output: { string } = {}
	local a, b = from or 0, to or 0
	local function plain(first: number, last: number, color: string?)
		if first > last then
			return
		end
		local escaped = text:sub(first, last):gsub("[&<>\"']", entities)
		table.insert(output, if color then `<font color="{color}">{escaped}</font>` else escaped)
	end
	local function emit(first: number, last: number, color: string?)
		if a >= b or last < a or first >= b then
			plain(first, last, color)
			return
		end
		plain(first, a - 1, color)
		local escaped = text:sub(math.max(first, a), math.min(last, b - 1)):gsub("[&<>\"']", entities)
		table.insert(output, `<font transparency="1">{escaped}</font>`)
		plain(b, last, color)
	end
	local pos = 1
	if colors then
		for _, token in tokens(text) do
			emit(pos, token.first - 1)
			emit(token.first, token.last, colors[token.kind])
			pos = token.last + 1
		end
	end
	emit(pos, #text)
	return table.concat(output)
end
return table.freeze({ parse = parse, tokens = tokens, rich = rich })
