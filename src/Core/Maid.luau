--!strict
-- Names from before Vitra used Purgare. Scripts still call them on the owner that a custom control
-- receives, so every owner keeps them.
local Purgare = require(script.Parent.Purgare)

export type Maid = Purgare.Purgare & {
	Give: (self: any, item: any) -> (),
	Fork: (self: any) -> Maid,
}

local methods: any = Purgare
function methods.Give(self: any, item: any)
	self:Add(item)
end
function methods.Fork(self: any): any
	return self:Extend()
end

return table.freeze({ new = (Purgare.new :: any) :: () -> Maid })
