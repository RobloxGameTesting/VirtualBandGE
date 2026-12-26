local UserInputService = game:GetService("UserInputService")
local Config = require(script.Parent.Config)
local Sheet = require(script.Parent.Sheet)
local Core = { C = Config, device = "pc" }
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

function Core.new(className, parent, options)
	local instance = Instance.new(className)
	options = options or {}
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
		if not options.bg and options.BackgroundTransparency == nil then
			instance.BackgroundTransparency = 1
		end
	end
	if instance:IsA("GuiButton") then instance.AutoButtonColor = false end
	if className == "TextButton" and options.Text == nil then instance.Text = "" end
	for k, option in pairs(options) do
		if k == "bg" then
			instance:AddTag("Bg" .. option)
		elseif k == "tx" then
			instance:AddTag("Tx" .. option)
		elseif k == "ic" then
			instance:AddTag("Ic" .. option)
		elseif k == "radius" then
			Core.corner(instance, option)
		elseif k == "line" then
			Core.line(instance, option)
		elseif k == "pad" then
			Core.pad(instance, option)
		else
			instance[k] = option
		end
	end
	instance.Parent = parent
	return instance
end
local new = Core.new
function Core.corner(parent, option)
	local uiCorner = parent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	uiCorner.CornerRadius = option == "full" and UDim.new(0.5, 0) or UDim.new(0, option or Config.RADIUS.card)
	uiCorner.Parent = parent
	return uiCorner
end
function Core.line(parent, value, thickness, transparency)
	local uiStroke = parent:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Thickness = thickness or 1
	uiStroke.Transparency = transparency or 0
	Sheet.tag(uiStroke, "Ln", value or "LineSoft")
	uiStroke.Parent = parent
	return uiStroke
end
function Core.pad(p, value)
	if type(value) == "number" then value = { value, value, value, value } end
	return new("UIPadding", p, {
		PaddingLeft = UDim.new(0, value[1]),
		PaddingTop = UDim.new(0, value[2]),
		PaddingRight = UDim.new(0, value[3] or value[1]),
		PaddingBottom = UDim.new(0, value[4] or value[2]),
	})
end
function Core.shadow(parent, value, value2, transparency)
	local uiShadow = Instance.new("UIShadow")
	local offset = fromOffset(0, value or 6)
	local udim = UDim.new(0, value2 or 18)
	local color = Color3.new()
	uiShadow.Offset = offset
	uiShadow.BlurRadius = udim
	uiShadow.Transparency = transparency or 0.55
	uiShadow.Color = color
	uiShadow.Parent = parent
	return uiShadow
end

function Core.font(key, key2)
	return Font.new("rbxasset://fonts/families/" .. Config.FONT[key] .. ".json", Enum.FontWeight[key2])
end
local v = { phone = 1, tablet = 2, pc = 3 }
local object = setmetatable({}, { __mode = "k" })
function Core.style(textLabel, key)
	local body = Config.TYPE[key] or Config.TYPE.body
	object[textLabel] = key
	textLabel.FontFace, textLabel.TextSize = Core.font(body[4], body[5]), body[v[Core.device]]
	return textLabel
end
function Core.setDevice(device)
	if device == Core.device then return end
	Core.device = device
	for k, v2 in pairs(object) do
		k.TextSize = Config.TYPE[v2][v[device]]
	end
end

function Core.text(parent, text, value, options)
	options = options or {}
	local textLabel = Instance.new("TextLabel")
	textLabel.BorderSizePixel = 0
	textLabel.BackgroundTransparency = 1
	local left = Enum.TextXAlignment.Left
	local center = Enum.TextYAlignment.Center
	textLabel.TextXAlignment = left
	textLabel.TextYAlignment = center
	Core.style(textLabel, value or "body")
	textLabel.Text = text or ""
	if not options.Size then textLabel.AutomaticSize = Enum.AutomaticSize.XY end
	if not options.tx then textLabel:AddTag("TxText") end
	for k, option in pairs(options) do
		if k == "tx" then
			textLabel:AddTag("Tx" .. option)
		elseif k == "bg" then
			textLabel:AddTag("Bg" .. option)
			textLabel.BackgroundTransparency = 0
		elseif k == "radius" then
			Core.corner(textLabel, option)
		elseif k == "pad" then
			Core.pad(textLabel, option)
		else
			textLabel[k] = option
		end
	end
	textLabel.Parent = parent
	return textLabel
end

function Core.para(p, p2, value, options)
	local v2 = { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, tx = "Muted" }
	for k, v3 in pairs(options or {}) do
		v2[k] = v3
	end
	return Core.text(p, p2, value or "body", v2)
end

local v2 = {}
local count = 0
for k in Config.ICONS:gmatch("%S+") do
	v2[k] = Vector2.new(count % 10, count // 10) * Config.ICON_CELL
	count += 1
end
local v3 = { pedal = "sliders", bass = "guitar", sax = "note", tuning = "sliders", wear_outfits = "shirt" }
function Core.hasIcon(key): boolean
	return v2[key] ~= nil or v3[key] ~= nil
end
function Core.setIcon(instance, icon)
	local imageRectOffset = v2[icon] or v2[v3[icon] or ""]
	instance.Visible = imageRectOffset ~= nil
	if imageRectOffset then
		local ICON_IMAGE = Config.ICON_IMAGE
		local vector2 = Vector2.new(Config.ICON_CELL, Config.ICON_CELL)
		instance.Image = ICON_IMAGE
		instance.ImageRectOffset = imageRectOffset
		instance.ImageRectSize = vector2
	end
	instance:SetAttribute("Icon", icon)
end
function Core.icon(p, p2, value, ic, options)
	local imageLabel = new("ImageLabel", p, {
		Name = "Icon",
		Size = fromOffset(value or 22, value or 22),
		ScaleType = Enum.ScaleType.Fit,
		ic = ic or "Text",
	})
	Core.setIcon(imageLabel, p2)
	for k, v4 in pairs(options or {}) do
		imageLabel[k] = v4
	end
	return imageLabel
end

function Core.list(scrollingFrame, p, p2, options)
	local uiListLayout = new("UIListLayout", scrollingFrame, {
		Padding = UDim.new(0, p or Config.SPACE.s), SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = p2 and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
	})
	if p2 then uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center end
	for k, v4 in pairs(options or {}) do
		uiListLayout[k] = v4
	end
	return uiListLayout
end
function Core.box(p, options)
	local v4 = { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }
	for k, v5 in pairs(options or {}) do
		v4[k] = v5
	end
	return new("Frame", p, v4)
end
function Core.scroll(p, options, p2, p3)
	local scrollingFrame = new("ScrollingFrame", p, {
		Size = fromScale(1, 1), CanvasSize = UDim2.new(), ScrollBarThickness = if UserInputService.TouchEnabled
			then 3
			else 6, ClipsDescendants = true, Active = true,
		AutomaticCanvasSize = p3 and Enum.AutomaticSize.X or Enum.AutomaticSize.Y, ScrollingDirection = p3
			and Enum.ScrollingDirection.X
			or Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	})
	scrollingFrame:AddTag("Bars")
	for k, v4 in pairs(options or {}) do
		if k == "pad" then
			Core.pad(scrollingFrame, v4)
		else
			scrollingFrame[k] = v4
		end
	end
	if p2 then Core.list(scrollingFrame, p2, p3) end
	return scrollingFrame
end
function Core.grid(p, list, value)
	return new("UIGridLayout", p, {
		CellSize = fromOffset(list[1], list[2]),
		CellPadding = fromOffset(value or 12, value or 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end
function Core.clear(instance)
	for _, guiObject in ipairs(instance:GetChildren()) do
		if guiObject:IsA("GuiObject") then guiObject:Destroy() end
	end
end
function Core.rowH()
	return Config.HEIGHT[Core.device]
end
return Core