--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Virtual = require(script.Parent.Parent.Core.VirtualWindow)
local gui = game:GetService("GuiService")
local input = game:GetService("UserInputService")
export type Entry = { Title: string, Icon: string?, Id: string?, Detail: string?, Description: string? }
-- Lets the owner follow recycled rows, for drag to reorder.
export type Hooks = {
	press: (InputObject, TextButton, string) -> (),
	suppressed: (InputObject?) -> boolean,
	bound: (TextButton, string?) -> (),
}
local function new(
	s: UI.Scope,
	top: number,
	height: number,
	pitch: number,
	entry: (number) -> (Entry, number, boolean, boolean),
	selected: (string) -> boolean,
	activate: (number) -> (),
	expand: ((number, boolean?) -> ())?,
	hooks: Hooks?
)
	local tree = expand ~= nil
	local window = Virtual.new(s, s.host, height, pitch, function(sub, frame)
		local row, select = UI.ghostButton(sub, frame, "Entry", UDim2.new(1, 0, 1, -4))
		local selection = UI.rowSelection(sub, row, select)
		local label = UI.label(sub, row, "", false)
		local desc = UI.label(sub, row, "", true)
		local detail = UI.label(sub, row, "", true)
		detail.TextXAlignment = Enum.TextXAlignment.Right
		detail.Position = UDim2.new(1, -90, 0, 0)
		detail.Size = UDim2.new(0, 78, 1, 0)
		local toggle = UI.ghostButton(sub, row, "Expand", UDim2.fromOffset(24, 24))
		toggle.ZIndex = 2
		local arrow = UI.glyph(sub, toggle, "chevronRight", 6, 6, function(p)
			return p.TextSecondary
		end, 12)
		local turn = UI.tween(sub, arrow)
		local id, index = "", 0
		local iconOwner = UI.child(sub)
		local previous: string? = nil
		local icon: GuiObject? = nil
		local function paint(snap: boolean)
			local active = selected(id)
			selection(active, false, snap)
		end
		Flux.effect(sub.owner, function()
			paint(false)
		end)
		sub.owner:Give(row.Activated:Connect(function(event)
			if hooks and hooks.suppressed(event) then
				return
			end
			activate(index)
		end))
		local drag = hooks
		if drag then
			sub.owner:Give(row.InputBegan:Connect(function(event)
				drag.press(event, row, id)
			end))
			sub.owner:Give(function()
				drag.bound(row, nil)
			end)
		end
		sub.owner:Give(toggle.Activated:Connect(function()
			if expand then
				expand(index, nil)
			end
		end))
		local change = expand
		if change then
			sub.owner:Give(input.InputBegan:Connect(function(e)
				if
					(gui.SelectedObject ~= row and gui.SelectedObject ~= toggle)
					or s.ctx.popup
					or not s.ctx.canUseShortcuts()
					or input:GetFocusedTextBox()
				then
					return
				end
				local key = e.KeyCode
				if key == Enum.KeyCode.Right or key == Enum.KeyCode.DPadRight then
					change(index, true)
				elseif key == Enum.KeyCode.Left or key == Enum.KeyCode.DPadLeft then
					change(index, false)
				end
			end))
		end
		return function(i: number)
			local item, depth, branch, open = entry(i)
			local key = item.Id or item.Title
			local same = id == key
			id, index = key, i
			row.Name = (if tree then "Tree_" else "Item_") .. id
			if hooks then
				hooks.bound(row, id)
			end
			row.Visible = true
			toggle.Name = "Toggle_" .. id
			toggle.Visible = branch
			-- The row leaves a 4px gap to the next one, so its content centers in what remains.
			local rowH = pitch - 4
			local x = 8 + depth * 16
			toggle.Position = UDim2.fromOffset(x, (rowH - 24) / 2)
			turn({ Rotation = if open then 90 else 0 }, if same then Theme.Motion.Control else 0)
			if tree then
				x += 24
			end
			if previous ~= item.Icon then
				iconOwner.owner:Destroy()
				iconOwner = UI.child(sub)
				previous = item.Icon
				icon = UI.icon(iconOwner, row, previous, x, (rowH - 16) / 2, nil, 16)
			end
			if icon then
				icon.Position = UDim2.fromOffset(x, (rowH - 16) / 2)
				x += 28
			end
			label.Text = item.Title
			desc.Text = item.Description or ""
			detail.Text = item.Detail or ""
			local reserve = if detail.Text == "" then 12 else 96
			label.Position = UDim2.fromOffset(x, if desc.Text == "" then (rowH - 20) / 2 else 6)
			label.Size = UDim2.new(1, -x - reserve, 0, 20)
			desc.Position = UDim2.fromOffset(x, 26)
			desc.Size = UDim2.new(1, -x - reserve, 0, 18)
			paint(true)
		end
	end)
	window.view.Position = UDim2.fromOffset(8, top)
	return function(n: number)
		local h = math.min(height, math.max(pitch, n * pitch))
		s.host.Size = UDim2.new(1, 0, 0, h + top + 6)
		window.view.Size = UDim2.new(1, -16, 0, h)
		window.refresh(n)
	end,
		window
end
return table.freeze({ new = new })
