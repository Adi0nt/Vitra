--!strict
local UI = require(script.Parent.Parent.Core.UI)
local Flux = require(script.Parent.Parent.Core.Flux)
local Theme = require(script.Parent.Parent.Core.Theme)

export type BadgeKind = "Accent" | "Info" | "Success" | "Warning" | "Error"
export type BadgeValue = number | "dot" | nil
export type BadgeOptions = { Title: string, Icon: string?, Value: BadgeValue, Kind: BadgeKind? }
export type PersonOptions = {
	Title: string,
	Description: string?,
	Image: string?,
	Badge: BadgeValue,
	BadgeKind: BadgeKind?,
}

-- Shared by navigation items, profile pictures and standalone status rows.
local function badge(s: UI.Scope, host: GuiObject)
	local pill = UI.frame(s, host, "InfoBadge", UDim2.fromOffset(8, 8))
	pill.BackgroundTransparency = 0
	pill.ZIndex = 3
	UI.round(s, pill, "Pill")
	local stroke = UI.hairline(s.owner, pill, s.ctx.scale)
	local label = Flux.create(s.owner, "TextLabel", pill, function(l: TextLabel)
		l.Name = "BadgeText"
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.FontFace = Theme.Typography.SemiBoldFace
		l.Text = ""
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.ZIndex = 4
	end)
	local function draw(value: BadgeValue, kind: BadgeKind, compact: boolean)
		local p = UI.palette(s)
		pill.Visible = value ~= nil
		if value == nil then
			return 0
		end
		local dot = value == "dot"
		local text = if type(value) == "number"
			then (if value > 99 then "99+" else tostring(math.max(0, math.floor(value))))
			else ""
		local height = if dot then 8 elseif compact then 14 else 16
		local width = if dot then 8 else math.max(height, (#text + 1) * (if compact then 6 else 7) + 1)
		pill.Size = UDim2.fromOffset(width, height)
		label.Visible = not dot
		label.Text = text
		label.TextSize = if compact then 10 else 11
		pill.BackgroundColor3 = if kind == "Success"
			then p.StatusSuccess
			elseif kind == "Warning" then p.StatusWarning
			elseif kind == "Error" then p.StatusError
			elseif kind == "Info" then p.StatusInfo
			else p.AccentFillDefault
		label.TextColor3 = if kind == "Accent" or kind == "Info"
			then p.TextOnAccent
			elseif p.IsDark then Color3.fromRGB(24, 24, 24)
			else Color3.new(1, 1, 1)
		stroke.Color = p.LayerFillAlt
		stroke.Transparency = if compact then 0 else 1
		return width
	end
	return pill, draw
end

local function initials(name: string)
	local first, last = "", ""
	for word in name:gmatch("%S+") do
		local letter = word:match(utf8.charpattern) or ""
		if first == "" then
			first = letter
		else
			last = letter
		end
	end
	return string.upper(first .. last)
end

local function portrait(s: UI.Scope, host: GuiObject, size: number, name: string, image: string?)
	local avatar = UI.frame(s, host, "Account", UDim2.fromOffset(size, size))
	UI.round(s, avatar, "Pill")
	avatar.BackgroundTransparency = 0
	local letters = UI.label(s, avatar, "", false, "Initials")
	letters.Size = UDim2.fromScale(1, 1)
	letters.TextXAlignment = Enum.TextXAlignment.Center
	letters.FontFace = Theme.Typography.SemiBoldFace
	letters.TextSize = math.floor(size * 0.38)
	local fallback = UI.glyph(s, avatar, "person", size / 4, size / 4, nil, size / 2)
	local photo = Flux.create(s.owner, "ImageLabel", avatar, function(i: ImageLabel)
		i.Name = "ProfilePhoto"
		i.Size = UDim2.fromScale(1, 1)
		i.BackgroundTransparency = 1
		i.ScaleType = Enum.ScaleType.Crop
	end)
	UI.round(s, photo, "Pill")
	local outline = UI.hairline(s.owner, avatar, s.ctx.scale)
	UI.paint(s, function(p)
		avatar.BackgroundColor3 = p.ControlAltPressed
		outline.Color = p.CardStroke
	end)
	local fade, cancel = UI.tween(s, photo)
	local shown: string? = nil
	local function refresh()
		local loaded = photo.Image ~= "" and photo.IsLoaded == true
		letters.Visible = not loaded and letters.Text ~= ""
		fallback.Visible = not loaded and letters.Text == ""
		local nextImage = if loaded then photo.Image else ""
		if shown == nextImage then
			return
		end
		shown = nextImage
		if loaded then
			fade({ ImageTransparency = 0 })
		else
			cancel()
			-- Fully transparent images can be culled before the thumbnail loads.
			photo.ImageTransparency = 0.99
		end
	end
	local function setName(v: string)
		letters.Text = initials(v)
		refresh()
	end
	-- IsLoaded can change without a property signal for cached thumbnails.
	local pending: thread? = nil
	local function stopChecking()
		if pending then
			task.cancel(pending)
			pending = nil
		end
	end
	s.owner:Give(stopChecking)
	local function setImage(v: string?)
		stopChecking()
		photo.Image = v or ""
		local function check(delaySeconds: number)
			pending = nil
			refresh()
			if photo.Image ~= "" and not photo.IsLoaded and delaySeconds <= 6.4 then
				pending = task.delay(delaySeconds, function()
					check(delaySeconds * 2)
				end)
			end
		end
		check(0.05)
	end
	s.owner:Give(photo:GetPropertyChangedSignal("IsLoaded"):Connect(refresh))
	setName(name)
	setImage(image)
	return avatar, setName, setImage
end

local function status(s: UI.Scope, host: GuiObject, value: BadgeValue, kind: BadgeKind?, overlay: boolean)
	local pill, draw = badge(s, host)
	local style: BadgeKind = kind or "Accent"
	pill.AnchorPoint = if overlay then Vector2.new(1, 1) else Vector2.new(1, 0.5)
	pill.Position = if overlay then UDim2.new(1, 1, 1, 0) else UDim2.new(1, -16, 0.5, 0)
	local function render()
		draw(value, style, overlay)
	end
	UI.paint(s, render)
	local function set(_: unknown, v: BadgeValue, k: BadgeKind?)
		if s.owner:IsDestroyed() then
			return
		end
		value = v
		if k then
			style = k
		end
		render()
	end
	return set, function(_: unknown)
		return value, style
	end
end

local function person(parent: UI.Scope, o: PersonOptions)
	local s = UI.row(parent, o.Title, 0)
	s.host.Size = UDim2.new(1, 0, 0, 80)
	local avatar, setName, setImage = portrait(s, s.host, 48, o.Title, o.Image)
	avatar.Position = UDim2.fromOffset(16, 16)
	local setBadge, getBadge = status(s, avatar, o.Badge, o.BadgeKind, true)
	local title = UI.label(s, s.host, o.Title, false, "PersonName")
	title.FontFace = Theme.Typography.SemiBoldFace
	title.TextSize = 16
	title.Size = UDim2.new(1, -94, 0, 24)
	local detail = UI.label(s, s.host, "", true, "PersonDetail")
	detail.Size = UDim2.new(1, -94, 0, 20)
	detail.Position = UDim2.fromOffset(78, 41)
	local function describe(_: unknown, v: string)
		detail.Text = v
		detail.Visible = v ~= ""
		title.Position = UDim2.fromOffset(78, if v == "" then 28 else 18)
	end
	describe(nil, o.Description or "")
	return {
		SetTitle = function(_: unknown, v: string)
			title.Text = v
			setName(v)
		end,
		SetDesc = describe,
		SetImage = function(_: unknown, v: string?)
			setImage(v)
		end,
		SetBadge = setBadge,
		GetBadge = getBadge,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

local function info(parent: UI.Scope, o: BadgeOptions)
	local s = UI.row(parent, o.Title, 0)
	local height = s.height or Theme.Row.Item
	local pad = (height - 20) / 2
	s.host.Size = UDim2.new(1, 0, 0, height)
	local icon = UI.icon(s, s.host, o.Icon, 18, pad, nil, 20)
	local title = UI.label(s, s.host, o.Title, false, "BadgeTitle")
	local function place()
		local iconX, left = UI.columns(s.host.AbsoluteSize.X / s.ctx.scale(), icon ~= nil)
		if icon then
			icon.Position = UDim2.fromOffset(iconX, pad)
		end
		title.Position = UDim2.fromOffset(left, pad)
		-- Padding on the row would pull the centered badge upward, so the label carries it.
		title.Size = UDim2.new(1, -left - 56, 0, 20 + pad)
	end
	Flux.effect(s.owner, place)
	s.owner:Give(s.host:GetPropertyChangedSignal("AbsoluteSize"):Connect(place))
	UI.wrap(title)
	Flux.create(s.owner, "UIPadding", title, function(p: UIPadding)
		p.PaddingBottom = UDim.new(0, pad)
	end)
	s.host.AutomaticSize = Enum.AutomaticSize.Y
	local set, get = status(s, s.host, o.Value, o.Kind, false)
	return {
		SetValue = set,
		GetValue = get,
		Destroy = function(_: unknown)
			s.owner:Destroy()
		end,
	}
end

return table.freeze({ badge = badge, portrait = portrait, person = person, info = info })
