--!strict
-- Typed boundary for the embedded Flux runtime. UI writes are synchronous:
-- flush at the event boundary, without installing a second frame scheduler.
type Scope = { Destroy: (Scope) -> () }
type RuntimeApi = {
	createSignal: <T>(T) -> (() -> T, (T) -> T),
	scope: <T>((Scope) -> T) -> (Scope, T),
	createEffect: (() -> ()) -> (),
	flush: () -> (),
	new: (string) -> ({ [string]: any }) -> any,
}
local Runtime: RuntimeApi = require(script.Parent.FluxRuntime) :: any
local Maid = require(script.Parent.Maid)

local function signal<T>(initial: T): (() -> T, (T) -> ())
	local read, write = Runtime.createSignal(initial)
	return read, function(value: T)
		write(value)
		Runtime.flush()
	end
end

local function effect(owner: Maid.Maid, render: () -> ())
	local scope = Runtime.scope(function()
		Runtime.createEffect(render)
		return true
	end)
	owner:Give(function()
		scope:Destroy()
	end)
	Runtime.flush()
end

local function setParent(instance: any, parent: Instance?)
	instance.Parent = parent
end

-- Maid owns the instance directly to avoid allocating a Flux scope and wrapper closure per UI node.
local function create<T>(owner: Maid.Maid, className: string, parent: Instance?, configure: (T) -> ()): T
	assert(not owner:IsDestroyed(), "Cannot mount on a destroyed owner")
	local instance: any = Instance.new(className)
	local ok, err = pcall(configure, instance)
	if not ok then
		instance:Destroy()
		error(err, 2)
	end
	if owner:IsDestroyed() then
		instance:Destroy()
		error("Owner destroyed during configuration", 2)
	end
	if parent ~= nil then
		local parentOk, parentErr = pcall(setParent, instance, parent)
		if not parentOk then
			instance:Destroy()
			error(parentErr, 2)
		end
	end
	owner:Give(instance)
	assert(not owner:IsDestroyed(), "Owner destroyed during parenting")
	return instance
end

return table.freeze({ signal = signal, effect = effect, create = create })
