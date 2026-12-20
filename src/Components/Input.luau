--!strict
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: string?,
	Placeholder: string?,
	Numeric: boolean?,
	Finished: boolean?,
	Callback: ((string) -> ())?,
}
export type PasswordOptions = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: string?,
	Placeholder: string?,
	Finished: boolean?,
	Callback: ((string) -> ())?,
}
export type TextAreaOptions = {
	Title: string,
	Description: string?,
	Default: string?,
	Placeholder: string?,
	MaxLength: number?,
	Height: number?,
	Finished: boolean?,
	Callback: ((string) -> ())?,
}
local function new(parent: UI.Scope, o: Options)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local box, shell = UI.field(s, s.host, o.Placeholder or "", nil, true)
	UI.trailing(s, shell)
	local function valid(text: string)
		return not o.Numeric or text == "" or (string.match(text, "^%-?%d*%.?%d*$") ~= nil and tonumber(text) ~= nil)
	end
	local value = if valid(o.Default or "") then o.Default or "" else ""
	local draft = value
	box.Text = value
	local function commit(text: string)
		if text == value then
			return
		end
		value = text
		if o.Callback then
			o.Callback(text)
		end
	end
	s.owner:Give(box:GetPropertyChangedSignal("Text"):Connect(function()
		local text = box.Text
		if o.Numeric and not string.match(text, "^%-?%d*%.?%d*$") then
			box.Text = draft
			return
		end
		draft = text
		if not o.Finished and valid(text) then
			commit(text)
		end
	end))
	s.owner:Give(box.FocusLost:Connect(function()
		if valid(box.Text) then
			commit(box.Text)
		else
			draft = value
			box.Text = value
		end
	end))
	return {
		SetValue = function(_, text: string)
			if valid(text) then
				draft = text
				box.Text = text
				commit(text)
			end
		end,
		GetValue = function(_self: unknown)
			return value
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end

-- Visual password masking overlay with reveal toggle button (UI convenience, not secret storage).
local function password(parent: UI.Scope, o: PasswordOptions)
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local box, shell = UI.field(s, s.host, o.Placeholder or "Enter password")
	UI.trailing(s, shell)
	box.Size = UDim2.new(1, -34, 1, 0)
	local maskLabel = UI.label(s, shell, "", false, "MaskLabel")
	maskLabel.Position = UDim2.fromOffset(10, 0)
	maskLabel.Size = UDim2.new(1, -44, 1, 0)
	maskLabel.TextSize = Theme.Typography.BodySize
	maskLabel.ClipsDescendants = true
	local revealBtn = UI.ghostButton(s, shell, "RevealPassword", UDim2.fromOffset(28, 26))
	revealBtn.AnchorPoint = Vector2.new(1, 0.5)
	revealBtn.Position = UDim2.new(1, -3, 0.5, 0)
	revealBtn.ZIndex = 2
	local eyeShow = UI.glyph(s, revealBtn, "eye", 6, 5, function(p)
		return p.TextSecondary
	end, 16)
	local eyeHide = UI.glyph(s, revealBtn, "eyeOff", 6, 5, function(p)
		return p.TextSecondary
	end, 16)
	local value = o.Default or ""
	local revealed, setRevealed = Flux.signal(false)
	UI.tooltip(s, revealBtn, function()
		return if revealed() then "Hide password" else "Show password"
	end)
	local textSig, setTextSig = Flux.signal(value)
	box.Text = value
	local bullet = utf8.char(0x2022)
	Flux.effect(s.owner, function()
		local show = revealed()
		local current = textSig()
		local count = utf8.len(current) or #current
		box.TextTransparency = if show or current == "" then 0 else 1
		maskLabel.Visible = not show and current ~= ""
		maskLabel.Text = string.rep(bullet, count)
		eyeShow.Visible = not show
		eyeHide.Visible = show
	end)
	local function commit(text: string)
		if text == value then
			return
		end
		value = text
		if o.Callback then
			o.Callback(text)
		end
	end
	s.owner:Give(box:GetPropertyChangedSignal("Text"):Connect(function()
		setTextSig(box.Text)
		if not o.Finished then
			commit(box.Text)
		end
	end))
	s.owner:Give(box.FocusLost:Connect(function()
		commit(box.Text)
	end))
	s.owner:Give(revealBtn.Activated:Connect(function()
		setRevealed(not revealed())
	end))
	return {
		SetValue = function(_, text: string)
			box.Text = text
			setTextSig(text)
			commit(text)
		end,
		GetValue = function(_self: unknown)
			return value
		end,
		SetRevealed = function(_, show: boolean)
			if not s.owner:IsDestroyed() then
				setRevealed(show)
			end
		end,
		IsRevealed = function(_: unknown)
			return revealed()
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end
local function textArea(parent: UI.Scope, o: TextAreaOptions)
	local s = UI.row(parent, o.Title, 0)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local body = UI.frame(s, s.host, "TextArea", UDim2.new(1, 0, 0, 0))
	body.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, body, 6)
	Flux.create(s.owner, "UIPadding", body, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 16)
		p.PaddingRight = UDim.new(0, 16)
		p.PaddingTop = UDim.new(0, 12)
		p.PaddingBottom = UDim.new(0, 12)
	end)
	local header = UI.frame(s, body, "TextAreaHeader", UDim2.new(1, 0, 0, 20))
	header.LayoutOrder = 0
	local titleLbl = UI.label(s, header, o.Title, false)
	titleLbl.FontFace = Theme.Typography.SemiBoldFace
	titleLbl.Size = UDim2.new(1, if o.MaxLength then -76 else 0, 1, 0)
	local counter: TextLabel? = nil
	if o.MaxLength then
		local c = UI.label(s, header, "", true, "CharCount")
		c.TextXAlignment = Enum.TextXAlignment.Right
		c.AnchorPoint = Vector2.new(1, 0)
		c.Position = UDim2.fromScale(1, 0)
		c.Size = UDim2.fromOffset(72, 20)
		counter = c
		local function layoutHeader()
			local rawW = if header.AbsoluteSize then header.AbsoluteSize.X / s.ctx.scale() else 0
			if rawW > 0 and rawW < 210 then
				header.Size = UDim2.new(1, 0, 0, 38)
				titleLbl.Size = UDim2.new(1, 0, 0, 20)
				c.AnchorPoint = Vector2.new(0, 0)
				c.Position = UDim2.fromOffset(0, 20)
				c.Size = UDim2.new(1, 0, 0, 18)
				c.TextXAlignment = Enum.TextXAlignment.Left
			else
				header.Size = UDim2.new(1, 0, 0, 20)
				titleLbl.Size = UDim2.new(1, -76, 1, 0)
				c.AnchorPoint = Vector2.new(1, 0)
				c.Position = UDim2.fromScale(1, 0)
				c.Size = UDim2.fromOffset(72, 20)
				c.TextXAlignment = Enum.TextXAlignment.Right
			end
		end
		layoutHeader()
		s.owner:Give(header:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutHeader))
	end
	if o.Description and o.Description ~= "" then
		local desc = UI.label(s, body, o.Description, true)
		desc.LayoutOrder = 1
		UI.wrap(desc)
	end
	local h = math.max(56, o.Height or 92)
	local shell = UI.frame(s, body, "TextAreaShell", UDim2.new(1, 0, 0, h))
	shell.LayoutOrder = 2
	UI.surface(s, shell, Theme.Radius.Control)
	local box = Flux.create(s.owner, "TextBox", shell, function(b: TextBox)
		b.Name = "Input"
		b.BackgroundTransparency = 1
		b.Text = ""
		b.PlaceholderText = o.Placeholder or ""
		b.ClearTextOnFocus = false
		b.MultiLine = true
		b.TextWrapped = true
		b.Font = Theme.Typography.Body
		b.FontFace = Theme.Typography.BodyFace
		b.TextSize = Theme.Typography.BodySize
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextYAlignment = Enum.TextYAlignment.Top
		b.Size = UDim2.fromScale(1, 1)
		b.BorderSizePixel = 0
		b.ClipsDescendants = true
	end)
	Flux.create(s.owner, "UIPadding", box, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 10)
		p.PaddingRight = UDim.new(0, 10)
		p.PaddingTop = UDim.new(0, 8)
		p.PaddingBottom = UDim.new(0, 8)
	end)
	local line = UI.frame(s, shell, "Focus", UDim2.new(1, -6, 0, 1))
	line.BackgroundTransparency = 0
	line.AnchorPoint = Vector2.new(0.5, 1)
	line.Position = UDim2.fromScale(0.5, 1)
	UI.round(s, line, "Pill")
	local animate, cancelAnimate = UI.tween(s, line)
	local tint, cancelTint = UI.tween(s, shell)
	local focused, hover = false, false
	local function clampLen(text: string): string
		local limit = o.MaxLength
		if not limit then
			return text
		end
		local len = utf8.len(text)
		if len and len > limit then
			local bytePos = utf8.offset(text, limit + 1)
			return if bytePos then text:sub(1, bytePos - 1) else text
		end
		return text
	end
	local value = clampLen(o.Default or "")
	box.Text = value
	local function updateCounter(text: string)
		if counter and o.MaxLength then
			local count = utf8.len(text) or #text
			counter.Text = tostring(count) .. " / " .. tostring(o.MaxLength)
		end
	end
	updateCounter(value)
	local function paintFocus(p: typeof(Theme.Dark), snap: boolean?)
		local fill = if focused then p.ControlFillFocused elseif hover then p.ControlFillHover else p.ControlFillDefault
		local goalColor = if focused then p.AccentFillDefault else p.StrokeStrong
		local goalSize = UDim2.new(1, -6, 0, if focused then 2 else 1)
		if snap then
			cancelTint()
			cancelAnimate()
			shell.BackgroundColor3 = fill
			line.BackgroundColor3 = goalColor
			line.Size = goalSize
		else
			tint({ BackgroundColor3 = fill }, Theme.Motion.Hover)
			animate({ BackgroundColor3 = goalColor, Size = goalSize }, Theme.Motion.Control)
		end
	end
	local function commit(text: string)
		if text == value then
			return
		end
		value = text
		if o.Callback then
			o.Callback(text)
		end
	end
	s.owner:Give(shell.MouseEnter:Connect(function()
		hover = true
		paintFocus(s.ctx.palette())
	end))
	s.owner:Give(shell.MouseLeave:Connect(function()
		hover = false
		paintFocus(s.ctx.palette())
	end))
	s.owner:Give(box.Focused:Connect(function()
		focused = true
		paintFocus(s.ctx.palette())
	end))
	s.owner:Give(box.FocusLost:Connect(function()
		focused = false
		paintFocus(s.ctx.palette())
		local nextText = clampLen(box.Text)
		if nextText ~= box.Text then
			box.Text = nextText
		end
		updateCounter(nextText)
		commit(nextText)
	end))
	s.owner:Give(box:GetPropertyChangedSignal("Text"):Connect(function()
		local nextText = clampLen(box.Text)
		if nextText ~= box.Text then
			box.Text = nextText
			return
		end
		updateCounter(nextText)
		if not o.Finished then
			commit(nextText)
		end
	end))
	UI.paint(s, function(p)
		box.TextColor3 = p.TextPrimary
		box.PlaceholderColor3 = p.TextSecondary
		paintFocus(p, true)
	end)
	return {
		GetValue = function(_: unknown): string
			return value
		end,
		SetValue = function(_, text: string)
			if s.owner:IsDestroyed() then
				return
			end
			local nextText = clampLen(text)
			box.Text = nextText
			updateCounter(nextText)
			commit(nextText)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new, password = password, textArea = textArea })
