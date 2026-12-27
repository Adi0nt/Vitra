--!strict
local Splitter = require(script.Parent.Splitter)
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)

export type DisplayMode = "Inline" | "Overlay"
export type Options = {
	Title: string?,
	PaneTitle: string?,
	PaneWidth: number?,
	Resizable: boolean?,
	MinWidth: number?,
	MaxWidth: number?,
	Resized: ((number) -> ())?,
	Height: number?,
	DefaultOpen: boolean?,
	DisplayMode: DisplayMode?,
	Callback: ((boolean) -> ())?,
}

local function new(parent: UI.Scope, o: Options)
	local hasTitle = o.Title ~= nil and o.Title ~= ""
	local s = UI.row(parent, o.Title or "SplitView", 0)
	local bodyH = math.max(96, o.Height or 136)
	local paneW = math.clamp(o.PaneWidth or 176, 120, 320)
	s.host.Size = UDim2.new(1, 0, 0, bodyH + (if hasTitle then 54 else 24))

	local wrap = UI.frame(s, s.host, "SplitView", UDim2.new(1, -32, 0, bodyH))
	wrap.Position = UDim2.fromOffset(16, if hasTitle then 42 else 12)
	wrap.ClipsDescendants = true
	wrap.BackgroundTransparency = 0
	local wrapStroke = UI.surface(s, wrap, Theme.Radius.Control)

	if hasTitle then
		local heading = UI.label(s, s.host, o.Title :: string, false)
		heading.FontFace = Theme.Typography.SemiBoldFace
		heading.Position = UDim2.fromOffset(16, 11)
		heading.Size = UDim2.new(1, -80, 0, 22)
	end

	local toggleBtn = UI.ghostButton(s, s.host, "SplitViewToggle", UDim2.fromOffset(32, 32))
	toggleBtn.Position = if hasTitle then UDim2.new(1, -44, 0, 6) else UDim2.fromOffset(16, 16)
	toggleBtn.ZIndex = 4
	UI.glyph(s, toggleBtn, "menu", 8, 8, function(p)
		return p.TextPrimary
	end, 16)
	local isOpen = o.DefaultOpen ~= false
	UI.tooltip(s, toggleBtn, function()
		return if isOpen then "Close pane" else "Open pane"
	end)

	local contentHost = UI.frame(s, wrap, "SplitContent", UDim2.fromScale(1, 1))
	contentHost.ZIndex = 1
	Reactive.create(s.owner, "UIPadding", contentHost, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, if hasTitle then 12 else 44)
		p.PaddingRight = UDim.new(0, 12)
		p.PaddingTop = UDim.new(0, 10)
		p.PaddingBottom = UDim.new(0, 10)
	end)

	local scrim = Reactive.create(s.owner, "TextButton", wrap, function(b: TextButton)
		b.Name = "SplitScrim"
		b.Text = ""
		b.AutoButtonColor = false
		b.Selectable = false
		b.BorderSizePixel = 0
		b.Size = UDim2.fromScale(1, 1)
		b.ZIndex = 2
		b.Visible = false
	end)

	local pane = UI.frame(s, wrap, "SplitPane", UDim2.fromOffset(paneW, bodyH))
	pane.ZIndex = 3
	pane.BackgroundTransparency = 0
	pane.ClipsDescendants = true
	-- The pane covers the frame's outline and clipping is rectangular, so it repeats both.
	UI.surface(s, pane, Theme.Radius.Control)
	local divider = UI.frame(s, pane, "PaneDivider", UDim2.new(0, 1, 1, 0))
	divider.AnchorPoint = Vector2.new(1, 0)
	divider.Position = UDim2.fromScale(1, 0)
	divider.BackgroundTransparency = 0
	if o.PaneTitle and o.PaneTitle ~= "" then
		local pt = UI.label(s, pane, o.PaneTitle, false, "PaneTitle")
		pt.FontFace = Theme.Typography.SemiBoldFace
		pt.TextSize = Theme.Typography.BodySize
		pt.Position = UDim2.fromOffset(12, 10)
		pt.Size = UDim2.new(1, -24, 0, 18)
	end
	local paneTop = if o.PaneTitle and o.PaneTitle ~= "" then 32 else 10
	local paneContent = UI.frame(s, pane, "PaneContent", UDim2.new(1, -1, 1, -paneTop))
	paneContent.Position = UDim2.fromOffset(0, paneTop)
	Reactive.create(s.owner, "UIPadding", paneContent, function(p: UIPadding)
		p.PaddingLeft = UDim.new(0, 10)
		p.PaddingRight = UDim.new(0, 10)
		p.PaddingBottom = UDim.new(0, 8)
	end)

	UI.paint(s, function(p)
		wrap.BackgroundColor3 = if p.IsDark then p.LayerFillAlt else p.LayerFillDefault
		wrapStroke.Color = p.StrokeDefault
		pane.BackgroundColor3 = if p.IsDark then p.LayerFillDefault else p.ControlFillHover
		divider.BackgroundColor3 = p.Divider
		scrim.BackgroundColor3 = p.Scrim
		scrim.BackgroundTransparency = p.ScrimTransparency
	end)

	local amount = if isOpen then 1 else 0
	local wasOverlay: boolean? = nil
	local autoClosed = false
	local animate: ((number, number, number?) -> ())? = nil
	local function layout()
		local w = wrap.AbsoluteSize.X / s.ctx.scale()
		local overlay = o.DisplayMode == "Overlay" or (w > 0 and w < 380)
		if o.DisplayMode ~= "Overlay" and w > 0 and overlay ~= wasOverlay then
			wasOverlay = overlay
			if overlay and isOpen then
				isOpen = false
				autoClosed = true
				amount = 0
				if animate then
					animate(0, 0)
					return
				end
			elseif not overlay and autoClosed then
				isOpen = true
				autoClosed = false
				amount = 1
				if animate then
					animate(1, 0)
					return
				end
			end
		elseif wasOverlay == nil and w > 0 then
			wasOverlay = overlay
		end
		local actualW = if w > 0 then math.min(paneW, math.max(120, w - 48)) else paneW
		pane.Size = UDim2.new(0, actualW, 1, 0)
		pane.Position = UDim2.fromOffset(-math.round(actualW * (1 - amount)), 0)
		pane.Visible = amount > 0
		scrim.Visible = overlay and amount > 0
		scrim.BackgroundTransparency = 1 - (1 - s.ctx.palette().ScrimTransparency) * amount
		if overlay then
			contentHost.Position = UDim2.fromOffset(0, 0)
			contentHost.Size = UDim2.fromScale(1, 1)
		else
			local offset = math.round(actualW * amount)
			contentHost.Position = UDim2.fromOffset(offset, 0)
			contentHost.Size = UDim2.new(1, -offset, 1, 0)
		end
	end
	animate = UI.transition(s.owner, amount, function(t)
		amount = t
		layout()
	end, false, s.ctx.motion)
	local function setOpen(v: boolean)
		if s.owner:IsDestroyed() or isOpen == v then
			return
		end
		isOpen = v
		autoClosed = false
		if animate then
			animate(if v then 1 else 0, if v then Theme.Motion.Slide else Theme.Motion.Control)
		end
		if o.Callback then
			o.Callback(v)
		end
	end
	s.owner:Connect(toggleBtn.Activated, function()
		setOpen(not isOpen)
	end)
	s.owner:Connect(scrim.Activated, function()
		setOpen(false)
	end)
	s.owner:Connect(wrap:GetPropertyChangedSignal("AbsoluteSize"), layout)
	Reactive.effect(s.owner, layout)
	if o.Resizable then
		divider.Visible = false
		Splitter.attach(
			s,
			wrap,
			{ Size = o.PaneWidth, Min = o.MinWidth or 120, Max = o.MaxWidth or 320, Resized = o.Resized },
			function(w)
				paneW = w
				layout()
			end,
			pane
		)
	end

	return {
		Pane = paneContent,
		Content = contentHost,
		IsOpen = function(_: unknown): boolean
			return isOpen
		end,
		SetOpen = function(_, v: boolean)
			setOpen(v)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ new = new })
