--!strict
local Purgare = require(script.Parent.Purgare)

-- A factory preserves the concrete instance type and lets Luau check property assignments.
local function create<T>(owner: Purgare.Purgare, factory: () -> T, parent: Instance?, configure: (T) -> ()): T
	assert(not owner:IsDestroyed(), "Cannot build on a destroyed Purgare")
	local object = factory()
	assert(typeof(object) == "Instance", "Factory must return a new instance")
	local instance = object :: Instance
	local ok, err = pcall(function()
		configure(object)
		assert(not owner:IsDestroyed(), "Owner destroyed during configuration")
		instance.Parent = parent
	end)
	if not ok then
		instance:Destroy()
		error(err, 2)
	end
	owner:Add(instance)
	assert(not owner:IsDestroyed(), "Owner destroyed during parenting")
	return object
end

return table.freeze({ new = create })
