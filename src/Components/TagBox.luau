--!strict
local textService = game:GetService("TextService")
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Placeholder: string?,
	Default: { string }?,
	MaxTags: number?,
	Callback: (({ string }) -> ())?,
}

local function trim(s: string): string
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local body = UI.frame(s, s.host, "TagBox", UDim2.new(1, 0, 0, 0))
	body.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, body, 8)
	Flux.create(s.owner, "UIPadding", body, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 16)
		p.PaddingRight = UDim.new(0, 16)
		p.PaddingTop = UDim.new(0, 12)
		p.PaddingBottom = UDim.new(0, 12)
	end)
	local header = UI.label(s, body, o.Title, false)
	header.FontFace = Theme.Typography.SemiBoldFace
	header.LayoutOrder = 0
	if o.Description and o.Description ~= "" then
		local desc = UI.label(s, body, o.Description, true)
		desc.LayoutOrder = 1
		UI.wrap(desc)
	end
	local chipHost = UI.frame(s, body, "Tags", UDim2.new(1, 0, 0, 0))
	chipHost.AutomaticSize = Enum.AutomaticSize.Y
	chipHost.LayoutOrder = 2
	Flux.create(s.owner, "UIListLayout", chipHost, function(l: UIListLayout)
		l.FillDirection = Enum.FillDirection.Horizontal
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Wraps = true
		l.Padding = UDim.new(0, 6)
	end)
	local inputRow = UI.frame(s, body, "TagInputRow", UDim2.new(1, 0, 0, UI.controlHeight()))
	inputRow.LayoutOrder = 3
	local box, shell = UI.field(s, inputRow, o.Placeholder or "Add a tag...")
	shell.Size = UDim2.new(1, -76, 1, 0)
	local addBtn = UI.button(s, inputRow, "Add", false, 8, 8)
	addBtn.Size = UDim2.new(0, 68, 1, 0)
	addBtn.Position = UDim2.new(1, -68, 0, 0)

	local tags: { string } = {}
	local chipOwner = s.owner:Fork()
	local rebuild: () -> ()
	local function emit()
		if o.Callback then
			o.Callback(table.clone(tags))
		end
	end
	local function addTag(raw: string)
		if s.owner:IsDestroyed() then
			return
		end
		local cleaned = trim(raw)
		if cleaned == "" or table.find(tags, cleaned) then
			return
		end
		if o.MaxTags and #tags >= o.MaxTags then
			return
		end
		table.insert(tags, cleaned)
		rebuild()
		emit()
	end
	local function removeTag(tag: string)
		if s.owner:IsDestroyed() then
			return
		end
		local idx = table.find(tags, tag)
		if not idx then
			return
		end
		table.remove(tags, idx)
		rebuild()
		emit()
	end
	rebuild = function()
		chipOwner:Destroy()
		chipOwner = s.owner:Fork()
		chipHost.Visible = #tags > 0
		local sub: UI.Scope = { owner = chipOwner, ctx = s.ctx, host = chipHost }
		for i, tag in tags do
			local textW = math.ceil(
				textService:GetTextSize(tag, Theme.Typography.CaptionSize, Theme.Typography.Body, Vector2.new(260, 26)).X
			) + 6 -- Allow for glyph rounding at fractional scales.
			local slot = UI.frame(sub, chipHost, "Slot_" .. tag, UDim2.fromOffset(textW + 34, 32))
			slot.LayoutOrder = i
			local chip = UI.frame(sub, slot, "Tag_" .. tag, UDim2.fromOffset(textW + 34, 26))
			chip.Position = UDim2.fromOffset(0, 3)
			chip.BackgroundTransparency = 0
			local stroke = UI.surface(sub, chip, "Pill")
			local lbl = UI.label(sub, chip, tag, false)
			lbl.TextSize = Theme.Typography.CaptionSize
			lbl.Position = UDim2.fromOffset(10, 0)
			lbl.Size = UDim2.fromOffset(textW + 2, 26)
			local removeBtn = UI.ghostButton(sub, chip, "Remove_" .. tag, UDim2.fromOffset(20, 20))
			removeBtn.AnchorPoint = Vector2.new(1, 0.5)
			removeBtn.Position = UDim2.new(1, -3, 0.5, 0)
			UI.round(sub, removeBtn, "Pill")
			UI.glyph(sub, removeBtn, "close", 4, 4, function(p)
				return p.TextSecondary
			end, 12)
			UI.tooltip(sub, removeBtn, "Remove " .. tag)
			UI.paint(sub, function(p)
				chip.BackgroundColor3 = p.ControlFillDefault
				stroke.Color = p.StrokeDefault
			end)
			chipOwner:Give(removeBtn.Activated:Connect(function()
				removeTag(tag)
			end))
		end
	end
	if o.Default then
		for _, item in o.Default do
			local cleaned = trim(item)
			if cleaned ~= "" and not table.find(tags, cleaned) then
				if not o.MaxTags or #tags < o.MaxTags then
					table.insert(tags, cleaned)
				end
			end
		end
	end
	rebuild()
	local function submit()
		local text = box.Text
		if trim(text) ~= "" then
			addTag(text)
			box.Text = ""
		end
	end
	s.owner:Give(addBtn.Activated:Connect(submit))
	s.owner:Give(box.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			submit()
		end
	end))
	return {
		GetValue = function(_: unknown): { string }
			return table.clone(tags)
		end,
		SetValue = function(_, nextTags: { string })
			if s.owner:IsDestroyed() then
				return
			end
			table.clear(tags)
			for _, item in nextTags do
				local cleaned = trim(item)
				if cleaned ~= "" and not table.find(tags, cleaned) then
					local limit = o.MaxTags
					if not limit or #tags < limit then
						table.insert(tags, cleaned)
					end
				end
			end
			rebuild()
			emit()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
