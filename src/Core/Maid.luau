--!strict
export type Task = Instance | RBXScriptConnection | (() -> ())
export type Maid = {
	Fork: (self: Maid) -> Maid,
	Give: (self: Maid, task: Task) -> (),
	Destroy: (self: Maid) -> (),
	IsDestroyed: (self: Maid) -> boolean,
}

local function clean(item: Task)
	if typeof(item) == "RBXScriptConnection" then
		item:Disconnect()
	elseif typeof(item) == "Instance" then
		item:Destroy()
	else
		item()
	end
end

local function dispose(item: Task)
	local ok, err = pcall(clean, item)
	if not ok then
		warn("Vitra cleanup failed", err)
	end
end

local function new(): Maid
	local tasks: { Task } = {}
	local destroyed = false
	local children: { [Maid]: boolean } = {}
	return {
		Fork = function(_self: Maid): Maid
			assert(not destroyed, "Owner destroyed")
			local child = new()
			children[child] = true
			child:Give(function()
				children[child] = nil
			end)
			return child
		end,
		IsDestroyed = function(_self: Maid): boolean
			return destroyed
		end,
		Give = function(_self: Maid, item: Task)
			if destroyed then
				dispose(item)
			else
				table.insert(tasks, item)
			end
		end,
		Destroy = function(_self: Maid)
			if destroyed then
				return
			end
			destroyed = true
			for child in children do
				child:Destroy()
			end
			for i = #tasks, 1, -1 do
				dispose(tasks[i])
			end
			table.clear(tasks)
		end,
	}
end

return table.freeze({ new = new })
