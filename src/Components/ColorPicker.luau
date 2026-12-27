--!strict
local input = game:GetService("UserInputService")
local Reactive = require(script.Parent.Parent.Core.Reactive)
local Theme = require(script.Parent.Parent.Core.Theme)
local UI = require(script.Parent.Parent.Core.UI)
local Slider = require(script.Parent.Slider)
export type Options = {
	Title: string,
	Icon: string?,
	Description: string?,
	Default: Color3?,
	ButtonText: string?,
	Confirm: boolean?,
	Transparency: number?,
	Callback: ((Color3, number) -> ())?,
}
-- Subtle two-tone checker drawn with Frames so transparency stays obvious without image assets.
local function checkerboard(s: UI.Scope, parent: GuiObject, cols: number, rows: number)
	local grid = UI.frame(s, parent, "Checker", UDim2.fromScale(1, 1))
	grid.ClipsDescendants = true
	UI.round(s, grid, Theme.Radius.Control)
	local cells: { { frame: Frame, alt: boolean } } = {}
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			local tile = UI.frame(s, grid, "Tile", UDim2.fromScale(1 / cols, 1 / rows))
			tile.Position = UDim2.fromScale(c / cols, r / rows)
			tile.BackgroundTransparency = 0
			table.insert(cells, { frame = tile, alt = (r + c) % 2 == 1 })
		end
	end
	UI.paint(s, function(p)
		local isDark = p.IsDark
		local a = if isDark then Color3.fromRGB(70, 70, 70) else Color3.fromRGB(224, 224, 224)
		local b = if isDark then Color3.fromRGB(48, 48, 48) else Color3.fromRGB(255, 255, 255)
		for _, cell in cells do
			cell.frame.BackgroundColor3 = if cell.alt then b else a
		end
	end)
	return grid
end
local function hueSequence(): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
		ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
		ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
		ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
	})
end
local function colorState(
	initial: Color3,
	initialAlpha: number,
	allowAlpha: boolean,
	callback: ((Color3, number) -> ())?
)
	local initH, initS, initV = initial:ToHSV()
	local colorSig, setColor = Reactive.signal(initial)
	local alphaSig, setAlpha = Reactive.signal(initialAlpha)
	local hsvSig, setHSV = Reactive.signal({ h = initH, s = initS, v = initV })
	local function update(c: Color3, a: number?, fromHSV: boolean?, silent: boolean?)
		local prevC, prevA = colorSig(), alphaSig()
		local t = if allowAlpha then math.clamp(a or prevA, 0, 1) else 0
		local changed = c ~= prevC or t ~= prevA
		if not fromHSV then
			local nh, ns, nv = c:ToHSV()
			setHSV({ h = nh, s = ns, v = nv })
		end
		setColor(c)
		setAlpha(t)
		if changed and not silent and callback then
			callback(c, t)
		end
	end
	return { color = colorSig, alpha = alphaSig, hsv = hsvSig, setHSV = setHSV, update = update }
end
export type Handle = {
	GetValue: (self: Handle) -> (Color3, number),
	SetValue: (self: Handle, color: Color3, transparency: number?, silent: boolean?) -> (),
	Destroy: (self: Handle) -> (),
}
local function new(parent: UI.Scope, o: Options): Handle
	local s = UI.row(parent, o.Title, 60, o.Icon, o.Description)
	local b = UI.button(s, s.host, o.ButtonText or "Color", false, 36, 10)
	UI.trailing(s, b)
	b.TextXAlignment = Enum.TextXAlignment.Left
	local swatchBase = UI.frame(s, b, "SwatchWrap", UDim2.fromOffset(20, 20))
	swatchBase.AnchorPoint = Vector2.new(0, 0.5)
	swatchBase.Position = UDim2.new(0, -28, 0.5, 0)
	UI.round(s, swatchBase, Theme.Radius.Control)
	if o.Transparency ~= nil then
		checkerboard(s, swatchBase, 4, 4)
	end
	local swatch = UI.frame(s, swatchBase, "Swatch", UDim2.fromScale(1, 1))
	UI.surface(s, swatch, Theme.Radius.Control)
	local value = colorState(
		o.Default or Color3.new(1, 1, 1),
		math.clamp(o.Transparency or 0, 0, 1),
		o.Transparency ~= nil,
		o.Callback
	)
	Reactive.effect(s.owner, function()
		local c = value.color()
		local t = value.alpha()
		swatch.BackgroundColor3 = c
		swatch.BackgroundTransparency = t
		b.Text = o.ButtonText or ("#" .. string.upper(c:ToHex()))
	end)
	s.owner:Connect(b.Activated, function()
		local height = (if o.Transparency ~= nil then 482 else 424) + (if o.Confirm then 40 else 0)
		local pop = UI.popup(s, b, 312, height, { pad = 10 })
		if pop.owner:IsDestroyed() then
			return
		end
		-- With confirmation, edit a private draft. Light dismiss discards it.
		local draft = if o.Confirm then colorState(value.color(), value.alpha(), o.Transparency ~= nil, nil) else value
		local colorSig, alphaSig, hsvSig, setHSV, edit = draft.color, draft.alpha, draft.hsv, draft.setHSV, draft.update
		local scroll = UI.scroll(pop, pop.host)
		if o.Confirm then
			local done = UI.button(pop, scroll, "Done", true)
			done.LayoutOrder = 12
			pop.owner:Connect(done.Activated, function()
				local chosen, t = colorSig(), alphaSig()
				pop.owner:Destroy()
				value.update(chosen, t)
			end)
		end
		local listLayout = scroll:FindFirstChildOfClass("UIListLayout")
		if listLayout then
			listLayout.Padding = UDim.new(0, 6)
		end
		Reactive.create(pop.owner, "UIPadding", scroll, function(p: UIPadding)
			p.PaddingLeft = UDim.new(0, 6)
			p.PaddingRight = UDim.new(0, 6)
			p.PaddingTop = UDim.new(0, 6)
			p.PaddingBottom = UDim.new(0, 6)
		end)
		-- 2D WinUI 3 Saturation / Value spectrum drawn with two layered UIGradients.
		local spectrum = UI.frame(pop, scroll, "ColorSpectrum", UDim2.new(1, 0, 0, 136))
		spectrum.LayoutOrder = 0
		spectrum.BackgroundTransparency = 0
		spectrum.Active = true
		local spectrumStroke = UI.surface(pop, spectrum, Theme.Radius.Control)
		local satLayer = UI.frame(pop, spectrum, "Saturation", UDim2.fromScale(1, 1))
		satLayer.BackgroundColor3 = Color3.new(1, 1, 1)
		satLayer.BackgroundTransparency = 0
		UI.round(pop, satLayer, Theme.Radius.Control)
		Reactive.create(pop.owner, "UIGradient", satLayer, function(g: UIGradient)
			g.Transparency = NumberSequence.new(0, 1)
		end)
		local valLayer = UI.frame(pop, spectrum, "Value", UDim2.fromScale(1, 1))
		valLayer.BackgroundColor3 = Color3.new(0, 0, 0)
		valLayer.BackgroundTransparency = 0
		UI.round(pop, valLayer, Theme.Radius.Control)
		Reactive.create(pop.owner, "UIGradient", valLayer, function(g: UIGradient)
			g.Rotation = 90
			g.Transparency = NumberSequence.new(1, 0)
		end)
		local reticle = UI.frame(pop, spectrum, "SpectrumThumb", UDim2.fromOffset(14, 14))
		reticle.AnchorPoint = Vector2.new(0.5, 0.5)
		reticle.BackgroundTransparency = 0
		reticle.ZIndex = 3
		UI.round(pop, reticle, "Pill")
		local reticleStroke = UI.hairline(pop.owner, reticle, s.ctx.scale)
		reticleStroke.Thickness = 2 / s.ctx.scale()
		-- Preview header with checkerboard + direct Hex input box.
		local topBar = UI.frame(pop, scroll, "TopBar", UDim2.new(1, 0, 0, 32))
		topBar.LayoutOrder = 1
		local previewWrap = UI.frame(pop, topBar, "PreviewWrap", UDim2.new(1, -108, 1, 0))
		UI.round(pop, previewWrap, Theme.Radius.Control)
		if o.Transparency ~= nil then
			checkerboard(pop, previewWrap, 16, 4)
		end
		local preview = UI.frame(pop, previewWrap, "Preview", UDim2.fromScale(1, 1))
		UI.surface(pop, preview, Theme.Radius.Control)
		local hexBox, hexShell = UI.field(pop, topBar, "#RRGGBB")
		hexShell.Size = UDim2.fromOffset(100, 32)
		hexShell.Position = UDim2.new(1, -100, 0, 0)
		hexBox.TextSize = Theme.Typography.BodySize
		local hexFocused = false
		pop.owner:Connect(hexBox.Focused, function()
			hexFocused = true
		end)
		pop.owner:Connect(hexBox.FocusLost, function()
			hexFocused = false
			local cleaned = string.gsub(string.gsub(hexBox.Text, "^%s+", ""), "%s+$", "")
			cleaned = string.gsub(cleaned, "^#", "")
			if #cleaned == 6 and string.match(cleaned, "^%x+$") then
				local ok, parsed = pcall(Color3.fromHex, cleaned)
				if ok then
					edit(parsed, alphaSig())
					return
				end
			end
			hexBox.Text = "#" .. string.upper(colorSig():ToHex())
		end)
		-- Segmented HSV / RGB mode buttons with full hover/press feedback.
		local modeRow = UI.frame(pop, scroll, "ModeRow", UDim2.new(1, 0, 0, 32))
		modeRow.LayoutOrder = 2
		local rgbSig, setRGB = Reactive.signal(false)
		local function isHSV(): boolean
			return not rgbSig()
		end
		local hsvBtn = UI.button(pop, modeRow, "HSV", false, 0, 0, nil, isHSV)
		hsvBtn.Size = UDim2.new(0.5, -3, 1, 0)
		hsvBtn.Position = UDim2.fromOffset(0, 0)
		local rgbBtn = UI.button(pop, modeRow, "RGB", false, 0, 0, nil, rgbSig)
		rgbBtn.Size = UDim2.new(0.5, -3, 1, 0)
		rgbBtn.Position = UDim2.new(0.5, 3, 0, 0)
		pop.owner:Connect(hsvBtn.Activated, function()
			setRGB(false)
		end)
		pop.owner:Connect(rgbBtn.Activated, function()
			setRGB(true)
		end)
		local groups: { Frame } = {}
		local sliders: { [number]: typeof(Slider.track(pop, topBar, { Title = "", Min = 0, Max = 1 })) } = {}
		local function channel(index: number, title: string, max: number, callback: (number) -> (), hasGrad: boolean)
			local host = UI.frame(pop, scroll, title, UDim2.new(1, 0, 0, 52))
			host.LayoutOrder = index + 2
			groups[index] = host
			local slider = Slider.track(
				pop,
				host,
				{ Title = title, Min = 0, Max = max, Callback = callback },
				false,
				if hasGrad then { trackHeight = 6, hideFill = true, gradient = function() end } else nil
			)
			sliders[index] = slider
		end
		local function commitHSV(h: number, sat: number, v: number)
			setHSV({ h = h, s = sat, v = v })
			edit(Color3.fromHSV(h, sat, v), alphaSig(), true)
		end
		local spectrumDrag: InputObject? = nil
		local function moveSpectrum(key: InputObject)
			local sz = spectrum.AbsoluteSize
			if sz.X <= 0 or sz.Y <= 0 then
				return
			end
			local sat = math.clamp((key.Position.X - spectrum.AbsolutePosition.X) / sz.X, 0, 1)
			local val = math.clamp(1 - (key.Position.Y - spectrum.AbsolutePosition.Y) / sz.Y, 0, 1)
			commitHSV(hsvSig().h, sat, val)
		end
		pop.owner:Connect(spectrum.InputBegan, function(key: InputObject)
			if
				not spectrumDrag
				and (
					key.UserInputType == Enum.UserInputType.Touch
					or key.UserInputType == Enum.UserInputType.MouseButton1
				)
			then
				spectrumDrag = key
				moveSpectrum(key)
			end
		end)
		pop.owner:Connect(input.InputChanged, function(key: InputObject)
			local d = spectrumDrag
			if
				d
				and (
					key == d
					or (
						d.UserInputType == Enum.UserInputType.MouseButton1
						and key.UserInputType == Enum.UserInputType.MouseMovement
					)
				)
			then
				moveSpectrum(key)
			end
		end)
		pop.owner:Connect(input.InputEnded, function(key: InputObject)
			local d = spectrumDrag
			if
				d
				and (
					key == d
					or (
						d.UserInputType == Enum.UserInputType.MouseButton1
						and key.UserInputType == Enum.UserInputType.MouseButton1
					)
				)
			then
				spectrumDrag = nil
			end
		end)
		pop.owner:Connect(input.WindowFocusReleased, function()
			spectrumDrag = nil
		end)
		channel(1, "Hue", 360, function(n)
			local cur = hsvSig()
			commitHSV(n / 360, cur.s, cur.v)
		end, true)
		channel(2, "Saturation (%)", 100, function(n)
			local cur = hsvSig()
			commitHSV(cur.h, n / 100, cur.v)
		end, true)
		channel(3, "Value (%)", 100, function(n)
			local cur = hsvSig()
			commitHSV(cur.h, cur.s, n / 100)
		end, true)
		channel(4, "Red", 255, function(n)
			local c = colorSig()
			edit(Color3.new(n / 255, c.G, c.B))
		end, true)
		channel(5, "Green", 255, function(n)
			local c = colorSig()
			edit(Color3.new(c.R, n / 255, c.B))
		end, true)
		channel(6, "Blue", 255, function(n)
			local c = colorSig()
			edit(Color3.new(c.R, c.G, n / 255))
		end, true)
		if o.Transparency ~= nil then
			channel(7, "Transparency (%)", 100, function(n)
				edit(colorSig(), n / 100, true)
			end, true)
			local alphaTrack = sliders[7]:GetTrack()
			local dragHost = alphaTrack.Parent
			if dragHost then
				local bg = checkerboard(pop, dragHost :: GuiObject, 28, 2)
				bg.AnchorPoint = alphaTrack.AnchorPoint
				bg.Position = alphaTrack.Position
				bg.Size = alphaTrack.Size
				bg.ZIndex = 1
				UI.round(pop, bg, "Pill")
				alphaTrack.ZIndex = 2
			end
			sliders[7]:SetTrackTransparency(NumberSequence.new(0, 1))
		end
		sliders[1]:SetGradient(hueSequence())
		-- An effect keeps the fields in step with the color and cleans up automatically on close.
		Reactive.effect(pop.owner, function()
			local c = colorSig()
			local a = alphaSig()
			local hsv = hsvSig()
			local rgb = rgbSig()
			local p = UI.palette(s)
			spectrum.BackgroundColor3 = Color3.fromHSV(hsv.h, 1, 1)
			spectrumStroke.Color = p.StrokeDefault
			reticle.Position = UDim2.fromScale(hsv.s, 1 - hsv.v)
			reticle.BackgroundColor3 = c
			reticleStroke.Thickness = 2 / s.ctx.scale()
			reticleStroke.Color = Theme.accentInk(c)
			preview.BackgroundColor3 = c
			preview.BackgroundTransparency = a
			if not hexFocused then
				hexBox.Text = "#" .. string.upper(c:ToHex())
			end
			for i, frame in groups do
				frame.Visible = i == 7 or (i > 3) == rgb
			end
			local values = { hsv.h * 360, hsv.s * 100, hsv.v * 100, c.R * 255, c.G * 255, c.B * 255, a * 100 }
			for i, slider in sliders do
				slider:SetValue(values[i], true)
			end
			sliders[1]:SetDotColor(Color3.fromHSV(hsv.h, 1, 1))
			sliders[2]:SetGradient(ColorSequence.new(Color3.fromHSV(hsv.h, 0, hsv.v), Color3.fromHSV(hsv.h, 1, hsv.v)))
			sliders[2]:SetDotColor(c)
			sliders[3]:SetGradient(ColorSequence.new(Color3.new(0, 0, 0), Color3.fromHSV(hsv.h, hsv.s, 1)))
			sliders[3]:SetDotColor(c)
			sliders[4]:SetGradient(ColorSequence.new(Color3.new(0, c.G, c.B), Color3.new(1, c.G, c.B)))
			sliders[4]:SetDotColor(c)
			sliders[5]:SetGradient(ColorSequence.new(Color3.new(c.R, 0, c.B), Color3.new(c.R, 1, c.B)))
			sliders[5]:SetDotColor(c)
			sliders[6]:SetGradient(ColorSequence.new(Color3.new(c.R, c.G, 0), Color3.new(c.R, c.G, 1)))
			sliders[6]:SetDotColor(c)
			if sliders[7] then
				sliders[7]:SetGradient(ColorSequence.new(c, c))
				sliders[7]:SetDotColor(c)
			end
		end)
	end)
	return {
		SetValue = function(_, c: Color3, t: number?, silent: boolean?)
			value.update(c, t, false, silent)
		end,
		GetValue = function(_self: unknown)
			return value.color(), value.alpha()
		end,
		Destroy = function(_self: unknown)
			s.owner:Destroy()
		end,
	}
end

export type PaletteOptions = {
	Title: string,
	Colors: { { Name: string, Color: Color3 } },
	ShowAccent: boolean?,
	ShowRecent: boolean?,
	Default: Color3?,
	Callback: ((Color3) -> ())?,
}
export type PaletteHandle = {
	GetValue: (self: PaletteHandle) -> Color3?,
	SetValue: (self: PaletteHandle, value: Color3?, silent: boolean?) -> (),
	SetRecentColors: (self: PaletteHandle, colors: { Color3 }) -> (),
	Destroy: (self: PaletteHandle) -> (),
}
local function palette(parent: UI.Scope, o: PaletteOptions): PaletteHandle
	assert(#o.Colors > 0, "ColorPalette requires colors")
	local s = UI.row(parent, o.Title, 0)
	local title = UI.label(s, s.host, o.Title, false)
	title.Position = UDim2.fromOffset(16, 10)
	title.Size = UDim2.new(1, -32, 0, 20)
	local sample: Frame? = nil
	local hex: TextLabel? = nil
	if o.ShowAccent then
		title.Size = UDim2.new(1, -134, 0, 20)
		local sp = UI.frame(s, s.host, "ResolvedAccent", UDim2.fromOffset(16, 16))
		sp.Position = UDim2.new(1, -109, 0, 12)
		UI.surface(s, sp, Theme.Radius.Control)
		local hx = UI.label(s, s.host, "", true, "ResolvedHex")
		hx.Position = UDim2.new(1, -88, 0, 10)
		hx.Size = UDim2.fromOffset(72, 20)
		hx.TextXAlignment = Enum.TextXAlignment.Right
		UI.paint(s, function(p)
			sp.BackgroundColor3 = p.AccentFillDefault
			hx.Text = "#" .. string.upper(p.AccentFillDefault:ToHex())
		end)
		UI.tooltip(s, sp, "Accent used by this theme")
		sample, hex = sp, hx
	end
	local read, write = Reactive.signal(o.Default)
	local tiles: { TextButton } = {}
	local function set(color: Color3?, silent: boolean?)
		if s.owner:IsDestroyed() or read() == color then
			return
		end
		write(color)
		if not silent and color and o.Callback then
			o.Callback(color)
		end
	end
	local recents, setRecents = Reactive.signal({} :: { Color3 })
	local recentTiles: { TextButton } = {}
	local recentLabel = if o.ShowRecent then UI.label(s, s.host, "Recent colors", false, "RecentLabel") else nil
	local function swatch(name: string, initial: Color3, index: number?): TextButton
		local function current(): Color3
			return if index then recents()[index] or initial else initial
		end
		local tile = Reactive.create(s.owner, "TextButton", s.host, function(b: TextButton)
			b.Name = name
			b.AutoButtonColor = false
			b.BackgroundColor3 = initial
			b.BorderSizePixel = 0
			b.Text = ""
			b.Size = UDim2.fromOffset(36, 36)
		end)

		UI.round(s, tile, Theme.Radius.Control)
		UI.focusRing(s, tile, Theme.Radius.Control)
		local border = UI.hairline(s.owner, tile, s.ctx.scale)

		local outline = UI.frame(s, tile, "SelectionOutline", UDim2.new(1, 6, 1, 6))
		outline.Position = UDim2.fromOffset(-3, -3)
		UI.round(s, outline, Theme.Radius.Control + 2)
		local selection = UI.hairline(s.owner, outline, s.ctx.scale)
		UI.paint(s, function(p)
			selection.Color = p.TextPrimary
		end)
		local check = UI.glyph(s, tile, "check", 10, 10, function()
			return Theme.accentInk(current())
		end, 16)
		local hover, down = false, false
		local animate = UI.tween(s, tile)
		local function paint()
			local color = current()
			local ink = Theme.accentInk(color)
			tile.Visible = not index or index <= #recents()
			check.Visible = read() == color
			outline.Visible = check.Visible
			border.Color = ink
			border.Transparency = if hover then 0.2 else 0.84
			animate({ BackgroundColor3 = color:Lerp(ink, if down then 0.16 elseif hover then 0.08 else 0) })
		end
		Reactive.effect(s.owner, paint)
		s.owner:Connect(tile.MouseEnter, function()
			hover = true
			paint()
		end)
		s.owner:Connect(tile.MouseLeave, function()
			hover = false
			down = false
			paint()
		end)
		s.owner:Connect(tile.MouseButton1Down, function()
			down = true
			paint()
		end)
		s.owner:Connect(tile.MouseButton1Up, function()
			down = false
			paint()
		end)
		s.owner:Connect(tile.Activated, function()
			set(current())
		end)
		return tile
	end
	for i, entry in o.Colors do
		tiles[i] = swatch("Swatch_" .. entry.Name, entry.Color, nil)
		UI.tooltip(s, tiles[i], entry.Name)
	end
	if recentLabel then
		for i = 1, 6 do
			recentTiles[i] = swatch("Recent_" .. i, o.Colors[1].Color, i)
			UI.tooltip(s, recentTiles[i], function()
				local c = recents()[i]
				return if c then "#" .. string.upper(c:ToHex()) else ""
			end)
		end
	end
	local function layout()
		local rawW = s.host.AbsoluteSize.X / s.ctx.scale()
		local width = rawW - 32
		local compactHeader = sample ~= nil and rawW > 0 and rawW < 230
		if sample and hex then
			if compactHeader then
				title.Size = UDim2.new(1, -32, 0, 20)
				sample.Position = UDim2.fromOffset(16, 34)
				hex.Position = UDim2.fromOffset(38, 32)
				hex.TextXAlignment = Enum.TextXAlignment.Left
			else
				title.Size = UDim2.new(1, -134, 0, 20)
				sample.Position = UDim2.new(1, -109, 0, 12)
				hex.Position = UDim2.new(1, -88, 0, 10)
				hex.TextXAlignment = Enum.TextXAlignment.Right
			end
		end
		local topY = if compactHeader then 58 else 36
		local columns = math.clamp(math.floor((width + 6) / 42), 1, math.min(8, #tiles))
		for i, tile in tiles do
			tile.Position = UDim2.fromOffset(16 + (i - 1) % columns * 42, topY + math.floor((i - 1) / columns) * 42)
		end
		local bottom = topY + math.ceil(#tiles / columns) * 42
		if recentLabel then
			local count = #recents()
			recentLabel.Visible = count > 0
			recentLabel.Position = UDim2.fromOffset(16, bottom + 4)
			if count > 0 then
				local cols = math.clamp(math.floor((width + 6) / 42), 1, 6)
				bottom += 30
				for i, tile in recentTiles do
					tile.Position = UDim2.fromOffset(16 + (i - 1) % cols * 42, bottom + math.floor((i - 1) / cols) * 42)
				end
				bottom += math.ceil(count / cols) * 42
			end
		end
		s.host.Size = UDim2.new(1, 0, 0, bottom + 8)
	end
	Reactive.effect(s.owner, layout)
	s.owner:Connect(s.host:GetPropertyChangedSignal("AbsoluteSize"), layout)
	return {
		SetRecentColors = function(_, colors: { Color3 })
			local values: { Color3 } = {}
			for i = 1, math.min(6, #colors) do
				values[i] = colors[i]
			end
			setRecents(values)
		end,
		GetValue = function(_: unknown)
			return read()
		end,
		SetValue = function(_: unknown, color: Color3?, silent: boolean?)
			set(color, silent)
		end,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end
return table.freeze({ new = new, palette = palette })
