--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Theme = require(script.Parent.Parent.Core.Theme)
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
	local s = UI.row(parent, o.Title, 0)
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
	local text = UI.frame(s, card, "Message", UDim2.new(1, if o.Closable == false then -64 else -92, 0, 0))
	text.Position = UDim2.fromOffset(48, 14)
	text.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(s, text, 2)
	local title = UI.label(s, text, o.Title, false, "InfoTitle")
	title.FontFace = Theme.Typography.SemiBoldFace
	UI.wrap(title)
	local body = UI.label(s, text, o.Content, false, "InfoMessage")
	body.LayoutOrder = 1
	UI.wrap(body)
	local gap = UI.frame(s, text, "Inset", UDim2.fromOffset(1, 12))
	gap.LayoutOrder = 2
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
		local button = UI.ghostButton(s, card, "CloseInfoBar", UDim2.fromOffset(32, 32))
		button.Position = UDim2.new(1, -40, 0, 8)
		UI.glyph(s, button, "close", 7, 7, function(p)
			return p.TextSecondary
		end, 18)
		UI.tooltip(s, button, "Dismiss")
		s.owner:Give(button.Activated:Connect(close))
	end
	return {
		SetTitle = function(_: unknown, v: string)
			if not s.owner:IsDestroyed() then
				title.Text = v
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
