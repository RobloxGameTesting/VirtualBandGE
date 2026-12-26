local VBTheme = {}

local function rgb(red, green, blue): Color3 -- 31 equivalent calls inferred from this helper
	return Color3.fromRGB(red, green, blue)
end

VBTheme.C = {
	bg = rgb(12, 16, 22), -- inferred equivalent call
	panel = rgb(22, 16, 15), -- inferred equivalent call
	raised = rgb(45, 32, 27), -- inferred equivalent call
	sunk = rgb(17, 13, 12), -- inferred equivalent call
	edge = rgb(128, 99, 70), -- inferred equivalent call
	text = rgb(242, 238, 230), -- inferred equivalent call
	muted = rgb(204, 191, 172), -- inferred equivalent call
	amber = rgb(255, 195, 95), -- inferred equivalent call
	orange = rgb(240, 122, 36), -- inferred equivalent call
	haze = rgb(155, 130, 234), -- inferred equivalent call
	go = rgb(110, 230, 140), -- inferred equivalent call
	goBg = rgb(31, 58, 41), -- inferred equivalent call
	live = rgb(255, 107, 107), -- inferred equivalent call
	ink = rgb(36, 23, 10), -- inferred equivalent call
	amberBg = rgb(52, 40, 24), -- inferred equivalent call
	hazeBg = rgb(33, 28, 48), -- inferred equivalent call
	scrim = rgb(6, 6, 9), -- inferred equivalent call
}

VBTheme.ACCENTS = {
	{ "AMBER", rgb(255, 195, 95) }, { "RED", rgb(255, 106, 94) }, { "PINK", rgb(255, 142, 198) }, {
		"VIOLET",
		rgb(188, 152, 255),
	},
	{ "BLUE", rgb(114, 184, 255) }, { "TEAL", rgb(86, 222, 206) }, { "LIME", rgb(172, 230, 98) }, {
		"SILVER",
		rgb(226, 230, 238),
	},
}
VBTheme.accent = 1
local v = {
	amber = VBTheme.C.amber,
	orange = VBTheme.C.orange,
	amberBg = VBTheme.C.amberBg,
	gold = rgb(255, 194, 93), -- inferred equivalent call
	rail = rgb(245, 193, 85), -- inferred equivalent call
}
local v2 = {}
local descendantAddedConnection
function VBTheme.follow(p)
	v2[#v2 + 1] = p
end
local v3 = {
	TextLabel = { "TextColor3", "BackgroundColor3" }, TextButton = { "TextColor3", "BackgroundColor3" }, TextBox = {
		"TextColor3",
		"BackgroundColor3",
	},
	Frame = { "BackgroundColor3" }, ImageLabel = { "ImageColor3", "BackgroundColor3" }, ImageButton = {
		"ImageColor3",
		"BackgroundColor3",
	},
	ScrollingFrame = { "ScrollBarImageColor3" }, UIStroke = { "Color" },
}
local function same(data, data2): boolean -- 1 equivalent call inferred from this helper
	return math.abs(data.R - data2.R) + math.abs(data.G - data2.G) + math.abs(data.B - data2.B) < 0.004
end
local function repaint(descendant, list, p)
	local v4 = v3[descendant.ClassName]
	if not v4 or descendant:GetAttribute("VB_KeepColor") or descendant:FindFirstAncestor("VirtualBand") then
		return
	end
	for _, v5 in ipairs(v4) do
		local v6 = descendant[v5]
		for i, item in ipairs(list) do
			if same(v6, item) then -- inferred equivalent call
				descendant[v5] = p[i]
				break
			end
		end
	end
end

function VBTheme.setAccent(accent)
	local accent2 = VBTheme.ACCENTS[accent]
	if not accent2 or accent == VBTheme.accent then return end
	VBTheme.accent = accent
	require(game.ReplicatedStorage.VB_UI).setAccent(accent)
	local c = VBTheme.C
	local amber = accent2[2]
	local v4 = { c.amber, c.orange, c.amberBg, v.gold, v.rail }
	c.amber = amber
	c.orange = accent == 1 and v.orange or amber:Lerp(rgb(0, 0, 0), 0.22) -- inferred equivalent call
	c.amberBg = accent == 1 and v.amberBg or rgb(20, 18, 22):Lerp(amber, 0.16) -- inferred equivalent call
	local primary = VBTheme.KIND.primary
	local primary2 = VBTheme.KIND.primary
	primary[1], primary2[3] = c.amber, c.amber
	for _, callback in ipairs(v2) do
		pcall(callback)
	end
	local playerGui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then return end
	local v5 = { c.amber, c.orange, c.amberBg, c.amber, c.amber }
	for _, descendant in ipairs(playerGui:GetDescendants()) do
		repaint(descendant, v4, v5)
	end

	if descendantAddedConnection then
		descendantAddedConnection:Disconnect()
		descendantAddedConnection = nil
	end
	if accent ~= 1 then
		local v6 = { v.amber, v.orange, v.amberBg, v.gold, v.rail }
		descendantAddedConnection = playerGui.DescendantAdded:Connect(function(descendant)
			if v3[descendant.ClassName] then task.defer(repaint, descendant, v6, v5) end
		end)
	end
end

VBTheme.FONT = "rbxasset://fonts/families/Montserrat.json"
local v4 = {}
local v5 = {
	Regular = Enum.FontWeight.Regular, Medium = Enum.FontWeight.Medium, SemiBold = Enum.FontWeight.SemiBold,
	Bold = Enum.FontWeight.Bold, ExtraBold = Enum.FontWeight.ExtraBold, Black = Enum.FontWeight.Heavy, Heavy = Enum.FontWeight.Heavy,
}
function VBTheme.font(value)
	value = value or "Medium"
	local v6 = v4[value]
	if not v6 then
		local isExtraBold = value == "ExtraBold" or value == "Black" or value == "Heavy"
		v6 = Font.new(
			isExtraBold and "rbxasset://fonts/families/Oswald.json" or VBTheme.FONT,
			v5[value] or Enum.FontWeight.Medium
		)
		v4[value] = v6
	end
	return v6
end
VBTheme.SIZE = { display = 24, title = 18, label = 13, body = 14, caption = 12 }

VBTheme.LEGACY = {
	[Enum.Font.Gotham] = "Medium", [Enum.Font.GothamMedium] = "Medium", [Enum.Font.GothamSemibold] = "SemiBold",
	[Enum.Font.GothamBold] = "Bold", [Enum.Font.GothamBlack] = "Black",
	[Enum.Font.SourceSans] = "Medium", [Enum.Font.SourceSansSemibold] = "SemiBold", [Enum.Font.SourceSansBold] = "Bold",
	[Enum.Font.Arial] = "Medium", [Enum.Font.ArialBold] = "Bold", [Enum.Font.Legacy] = "Medium",
}

function VBTheme:fontify()
	if self:IsA("TextLabel") or self:IsA("TextButton") or self:IsA("TextBox") then
		local v6 = VBTheme.LEGACY[self.Font]
		if v6 then self.FontFace = VBTheme.font(v6) end
	end
end

VBTheme.R = { button = 5, card = 7, window = 9 }
VBTheme.TOUCH = 44

VBTheme.TOPBAR = {
	h = 44,
	bg = Color3.fromRGB(18, 18, 21),
	t = 0.2,
	gap = 8,
}
function VBTheme:topbarPill()
	self.BackgroundColor3 = rgb(22, 19, 25) -- inferred equivalent call
	self.BackgroundTransparency = 0.08
	self.BorderSizePixel = 0
	local uiCorner = self:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", self)
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	if not self:FindFirstChild("TourEdge") then
		local tourEdge = VBTheme.stroke(self, rgb(201, 167, 117), 0.53, 1) -- inferred equivalent call
		tourEdge.Name = "TourEdge"
		tourEdge:SetAttribute("ConcertDecoration", true)
	end
	if self:IsA("GuiButton") then VBTheme.decorateButton(self) end
end

VBTheme.ICON_CELL = 256
VBTheme.ICONS = {}
VBTheme.ICON_IMAGE = "rbxassetid://90673515770180"
local v6 = {}
local function sheet(p, items)
	for k, item in items do
		VBTheme.ICONS[item] = Vector2.new((k - 1) % 4 * 256, (k - 1) // 4 * 256)
		v6[item] = "rbxassetid://" .. p
	end
end
sheet("90673515770180", {
	"menu",
	"shop",
	"shirt",
	"gift",
	"shield",
	"sheets",
	"timer",
	"settings",
	"travel",
	"coin",
	"guitar",
	"bass",
	"drums",
	"piano",
	"mic",
	"sax",
})
sheet("78359416623267", {
	"back",
	"next",
	"close",
	"check",
	"plus",
	"minus",
	"play",
	"pause",
	"stop",
	"record",
	"lock",
	"help",
	"volume",
	"mute",
	"star",
	"heart",
})
sheet("138405216639403", {
	"pedal",
	"note",
	"headphones",
	"quest",
	"calendar",
	"trophy",
	"tag",
	"palette",
	"tutorial",
	"users",
	"search",
	"light",
	"pin",
	"amp",
	"eye",
	"bolt",
})
sheet("135860299251875", {
	"wear_featured",
	"wear_clothing",
	"wear_hair",
	"wear_faces",
	"wear_makeup",
	"wear_accessories",
	"wear_animations",
	"wear_limiteds",
	"wear_character",
	"wear_outfits",
	"wear_discover",
	"wear_cart",
	"wear_home",
	"tuning",
	"gamepad",
	"wrench",
})
function VBTheme.setIcon(instance, icon)
	local icon2 = VBTheme.ICONS[icon]
	if not icon2 then return end
	instance.Image = v6[icon]
	instance.ImageRectOffset = icon2
	instance.ImageRectSize = Vector2.new(VBTheme.ICON_CELL, VBTheme.ICON_CELL)
	instance:SetAttribute("Icon", icon)
end

function VBTheme.icon(parent, p, value, p2, options)
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = "Icon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = UDim2.fromOffset(value or 20, value or 20)
	imageLabel.ImageColor3 = p2 or VBTheme.C.text
	imageLabel.ScaleType = Enum.ScaleType.Fit
	imageLabel.Active = false
	VBTheme.setIcon(imageLabel, p)
	if p == "coin" then
		imageLabel:SetAttribute("VB_KeepColor", true)
		if p2 == VBTheme.C.amber then imageLabel.ImageColor3 = v.amber end
	end
	for k, v7 in pairs(options or {}) do
		imageLabel[k] = v7
	end
	imageLabel.Parent = parent
	return imageLabel
end

function VBTheme.corner(parent, button)
	local uiCorner = parent:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, button or VBTheme.R.button)
	uiCorner.Parent = parent
	return uiCorner
end

function VBTheme.stroke(parent, p, transparency, thickness)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Color = p or VBTheme.C.edge
	uiStroke.Transparency = transparency or 0
	uiStroke.Thickness = thickness or 1
	uiStroke.Parent = parent
	return uiStroke
end

function VBTheme.text(parent, text, label, value, p, options)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text or ""
	textLabel.TextSize = label or VBTheme.SIZE.body
	textLabel.FontFace = label
		and label >= 18
		and (value == "Black" or value == "ExtraBold")
		and Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
		or VBTheme.font(value or "Medium")
	textLabel.TextColor3 = p or VBTheme.C.text
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Active = false
	for k, v7 in pairs(options or {}) do
		textLabel[k] = v7
	end
	textLabel.Parent = parent
	return textLabel
end

VBTheme.KIND = {
	primary = { VBTheme.C.amber, VBTheme.C.ink, VBTheme.C.amber },
	secondary = { VBTheme.C.raised, VBTheme.C.text, VBTheme.C.edge },
	ghost = { VBTheme.C.panel, VBTheme.C.text, VBTheme.C.edge },
	success = { VBTheme.C.goBg, VBTheme.C.go, rgb(47, 90, 61) },
	disabled = { VBTheme.C.raised, VBTheme.C.muted, VBTheme.C.raised },
	danger = { rgb(70, 30, 32), VBTheme.C.live, rgb(110, 46, 48) }, -- inferred equivalent call
}

function VBTheme.button(parent, p, value, options, p2)
	local textButton = Instance.new("TextButton")
	textButton.AutoButtonColor = false
	textButton.BorderSizePixel = 0
	textButton.Size = UDim2.fromOffset(120, VBTheme.TOUCH)
	textButton.Text = ""
	VBTheme.corner(textButton, VBTheme.R.button)
	local edge = VBTheme.stroke(textButton)
	edge.Name = "Edge"
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(1, 1)
	content.Active = false
	content.Parent = textButton
	local uiListLayout = Instance.new("UIListLayout")
	uiListLayout.FillDirection = Enum.FillDirection.Horizontal
	uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uiListLayout.Padding = UDim.new(0, 7)
	uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uiListLayout.Parent = content
	if p2 then VBTheme.icon(content, p2, 18, nil, { LayoutOrder = 1 }) end
	VBTheme.text(content, p, VBTheme.SIZE.label, "ExtraBold", nil, {
		Name = "Label", LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.XY, Size = UDim2.new(),
	})
	for k, v7 in pairs(options or {}) do
		textButton[k] = v7
	end
	VBTheme.setKind(textButton, value or "secondary")
	VBTheme.decorateButton(textButton)
	textButton.Parent = parent
	return textButton
end

function VBTheme.setKind(instance, kind, text)
	local secondary = VBTheme.KIND[kind] or VBTheme.KIND.secondary
	instance.BackgroundColor3 = secondary[1]
	local edge = instance:FindFirstChild("Edge")
	if edge then edge.Color = secondary[3] end
	local content = instance:FindFirstChild("Content")
	if content then
		local label = content:FindFirstChild("Label")
		if label then
			label.TextColor3 = instance:FindFirstChild("TourPlate")
				and (kind == "disabled" and VBTheme.C.muted or VBTheme.C.text)
				or secondary[2]
			if text then label.Text = text end
		end
		local icon = content:FindFirstChild("Icon")
		if icon then
			icon.ImageColor3 = instance:FindFirstChild("TourPlate") and VBTheme.C.text or secondary[2]
		end
	end
	instance:SetAttribute("Kind", kind)
	instance:SetAttribute("Disabled", kind == "disabled")
	instance.AutoButtonColor = false
end

function VBTheme.label(instance)
	local content = instance:FindFirstChild("Content")
	return content and content:FindFirstChild("Label")
end

local VB_ReactiveUI = require(game.ReplicatedStorage.VB_ReactiveUI)
function VBTheme.feel(p)
	VB_ReactiveUI.bind(p)
	return p
end

VBTheme.ART = {
	backdrop = "rbxassetid://77338311301986",
	ink = "rbxassetid://119273198792799",
	buttons = "rbxassetid://117279581158891",
}
VBTheme.SECTION = {
	shop = rgb(175, 133, 219), settings = rgb(103, 193, 183), -- inferred equivalent call
	rewards = rgb(223, 184, 105), daily = rgb(121, 153, 204), -- inferred equivalent call
	community = rgb(213, 121, 121), admin = rgb(164, 179, 192), -- inferred equivalent call
	menu = rgb(218, 182, 117), -- inferred equivalent call
}
function VBTheme.decorateWindow(parent, key)
	if parent:FindFirstChild("ConcertTrim") then return end

	if parent:FindFirstChildOfClass("UIListLayout") or parent:FindFirstChildOfClass("UIGridLayout") then
		return
	end
	local screenGui = parent:FindFirstAncestorOfClass("ScreenGui")
	local v7 = string.lower((screenGui and screenGui.Name or "") .. " " .. parent.Name)
	local v8 = key
	if not v8 then
		if v7:find("shop") then
			v8 = "shop"
		elseif v7:find("setting") then
			v8 = "settings"
		elseif v7:find("daily") then
			v8 = "daily"
		elseif v7:find("reward") then
			v8 = "rewards"
		elseif v7:find("community") then
			v8 = "community"
		elseif v7:find("admin") then
			v8 = "admin"
		else
			v8 = "menu"
		end
	end

	key = v8
	if not VBTheme.SECTION[key] then local _menu = VBTheme.SECTION.menu end
	local concertTrim = Instance.new("Frame")
	concertTrim.Name = "ConcertTrim"
	concertTrim:SetAttribute("ConcertDecoration", true)
	concertTrim.BackgroundTransparency = 1
	concertTrim.BorderSizePixel = 0
	concertTrim.Size = UDim2.fromScale(1, 1)
	concertTrim.ZIndex = 0
	concertTrim.Active = false
	concertTrim.Parent = parent
end

function VBTheme.decorateButton(button)
	if not button:IsA("GuiButton") then return end
	VB_ReactiveUI.bind(button)
	if button:FindFirstChild("ReferenceButtonFace") or button:FindFirstChildWhichIsA("UIGridStyleLayout") then
		return
	end
	local referenceButtonFace = Instance.new("Frame")
	referenceButtonFace.Name = "ReferenceButtonFace"
	referenceButtonFace:SetAttribute("ConcertDecoration", true)
	referenceButtonFace.BackgroundTransparency = 1
	referenceButtonFace.BorderSizePixel = 0
	referenceButtonFace.Active = false
	referenceButtonFace.ZIndex = button.ZIndex
	local function fit()
		local uiPadding = button:FindFirstChildOfClass("UIPadding")
		local offset = uiPadding and uiPadding.PaddingLeft.Offset or 0
		local offset2 = uiPadding and uiPadding.PaddingRight.Offset or 0
		referenceButtonFace.Position = UDim2.fromOffset(-offset, 0)
		referenceButtonFace.Size = UDim2.new(1, offset + offset2, 1, 0)
		local uiCorner = button:FindFirstChildOfClass("UICorner")
		local uiCorner2 = referenceButtonFace:FindFirstChildOfClass("UICorner")
			or Instance.new("UICorner", referenceButtonFace)
		uiCorner2.CornerRadius = uiCorner and uiCorner.CornerRadius or UDim.new(0, 0)
	end
	fit()
	local stroke = VBTheme.stroke(referenceButtonFace, VBTheme.C.amber, 1, 1)
	stroke:SetAttribute("ConcertDecoration", true)
	referenceButtonFace.Parent = button
	task.defer(function()
		if referenceButtonFace.Parent then fit() end
	end)
end
function VBTheme.badge(p, key, p2, p3)
	return VBTheme.icon(p, ({
		outfits = "shirt",
		metronome = "timer",
		music = "note",
		sax = "sax",
		travel = "travel",
	})[key] or key, p2, Color3.fromRGB(236, 241, 246), p3)
end

return VBTheme