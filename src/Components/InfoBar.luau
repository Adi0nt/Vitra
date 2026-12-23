--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
local Flux = require(script.Parent.Parent.Core.Flux)
local Notification = require(script.Parent.Notification)

export type Severity = "Info" | "Success" | "Warning" | "Error"
export type Options = {
	Title: string,
	Content: string,
	Type: Severity?,
	Closable: boolean?,
	Closed: (() -> ())?,
}
export type Handle = {
	SetTitle: (unknown, string) -> (),
	SetContent: (unknown, string) -> (),
	SetType: (unknown, Severity) -> (),
	Close: (unknown) -> (),
	Destroy: (unknown) -> (),
}
local function new(parent: UI.Scope, o: Options): Handle
	local s = UI.row(parent, o.Title, 0, nil, nil, nil, nil, true)
	local card = s.host
	card.AutomaticSize = Enum.AutomaticSize.Y
	UI.round(s, card, Theme.Radius.Surface)
	card.BackgroundTransparency = 0
	local stroke = UI.hairline(s.owner, card, s.ctx.scale)
	-- The severity owns its badge and fill so SetType can swap them in place.
	local severity: Severity = o.Type or "Info"
	local statusOwner = s.owner:Fork()
	local function paintStatus()
		statusOwner:Destroy()
		statusOwner = s.owner:Fork()
		Notification.status({ owner = statusOwner, ctx = s.ctx, host = card }, card, stroke, severity)
	end
	paintStatus()
	local text = UI.frame(s, card, "Message", UDim2.new(1, if o.Closable == false then -62 else -94, 0, 0))
	text.Position = UDim2.fromOffset(46, 0)
	text.AutomaticSize = Enum.AutomaticSize.Y
	local flow = UI.list(s, text, 4)
	Flux.create(s.owner, "UIPadding", text, function(p: UIPadding)
		p.PaddingTop = UDim.new(0, 14)
		p.PaddingBottom = UDim.new(0, 14)
	end)
	local title = UI.label(s, text, o.Title, false, "InfoTitle")
	title.FontFace = Theme.Typography.SemiBoldFace
	UI.wrap(title)
	local body = UI.label(s, text, o.Content, false, "InfoMessage")
	body.LayoutOrder = 1
	UI.wrap(body)
	-- WinUI keeps a short message on the title's line and drops it below once it no longer fits.
	local function arrange()
		local width = text.AbsoluteSize.X / s.ctx.scale()
		local titleW, bodyW = UI.textWidth(title.Text, nil, true) + 4, UI.textWidth(body.Text) + 4
		local inline = body.Text == ""
			or (width > 0 and titleW + 12 + bodyW <= width and not string.find(title.Text .. body.Text, "\n", 1, true))
		flow.FillDirection = if inline then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
		flow.Padding = UDim.new(0, if inline then 12 else 4)
		title.Size = if inline and body.Text ~= "" then UDim2.fromOffset(titleW, 20) else UDim2.new(1, 0, 0, 20)
		body.Size = if inline then UDim2.fromOffset(bodyW, 20) else UDim2.new(1, 0, 0, 20)
		body.Visible = body.Text ~= ""
	end
	Flux.effect(s.owner, arrange)
	s.owner:Give(text:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange))
	local function close()
		if s.owner:IsDestroyed() then
			return
		end
		s.owner:Destroy()
		if o.Closed then
			o.Closed()
		end
	end
	if o.Closable ~= false then
		local button = UI.ghostButton(s, card, "CloseInfoBar", UDim2.fromOffset(38, 38))
		button.Position = UDim2.new(1, -43, 0, 5)
		UI.glyph(s, button, "close", 11, 11, nil, 16)
		UI.tooltip(s, button, "Dismiss")
		s.owner:Give(button.Activated:Connect(close))
	end
	return {
		SetTitle = function(_: unknown, v: string)
			if not s.owner:IsDestroyed() then
				title.Text = v
				arrange()
			end
		end,
		SetType = function(_: unknown, v: Severity)
			if not s.owner:IsDestroyed() and v ~= severity then
				severity = v
				paintStatus()
			end
		end,
		SetContent = function(_: unknown, message: string)
			if not s.owner:IsDestroyed() then
				body.Text = message
				arrange()
			end
		end,
		Close = function(_: unknown)
			close()
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new })
