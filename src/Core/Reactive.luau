--!strict
-- Reactive state for the interface. Fluere tracks what an effect reads, and Purgare decides how long
-- the effect lives. A write updates everything that depends on it before it returns.
local Fluere = require(script.Parent.Fluere)
local Purgare = require(script.Parent.Purgare)

local function signal<T>(initial: T): (() -> T, (T) -> ())
	return Fluere.signal(initial)
end

-- An effect made while another one runs is destroyed when that one runs again.
local function effect(owner: Purgare.Purgare, render: () -> ())
	if not owner:IsDestroyed() then
		owner:Add(Fluere.effect(render))
	end
end

local function setParent(instance: any, parent: Instance?)
	instance.Parent = parent
end

-- Purgare owns the instance directly, without a scope or closure per UI node.
local function create<T>(owner: Purgare.Purgare, className: string, parent: Instance?, configure: (T) -> ()): T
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
	owner:Add(instance)
	assert(not owner:IsDestroyed(), "Owner destroyed during parenting")
	return instance
end

return table.freeze({ signal = signal, effect = effect, create = create })
