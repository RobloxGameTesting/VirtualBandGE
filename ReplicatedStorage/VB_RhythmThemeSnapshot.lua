local VB_UI = require(game.ReplicatedStorage:WaitForChild("VB_UI"))
local VBRhythmThemeSnapshot = {}

local v = {
	text = "Text",
	muted = "Muted",
	edge = "LineSoft",
	line = "Line",
	chip = "Raised",
	raised = "Raised",
	surface = "Surface",
	back = "Back",
	sunk = "Sunk",
	cream = "Surface",
	ink = "Text",
	paper = "Text",
	print = "OnAccent",
	amber = "Accent",
	soft = "AccentSoft",
	gold = "Coin",
	tapeFill = "Accent",
	bad = "Bad",
	red = "Bad",
	green = "Good",
	perfect = "Good",
}

VBRhythmThemeSnapshot.M = {}
local function read()
	for k, v2 in pairs(v) do
		VBRhythmThemeSnapshot.M[k] = VB_UI.color(v2) or VB_UI.config.COLOR[v2]
	end
end
read()
local m = VBRhythmThemeSnapshot.M
local m2 = VBRhythmThemeSnapshot.M
local m3 = VBRhythmThemeSnapshot.M
local m4 = VBRhythmThemeSnapshot.M
local color = Color3.fromHex("4FE3FF")
local color2 = Color3.fromHex("8FEFFF")
local color3 = Color3.fromHex("8B5CF6")
local color4 = Color3.fromHex("5B2DB0")
m.bot = color
m2.botText = color2
m3.driveEdge = color3
m4.soloInk = color4

local v2 = {
	Medium = "Medium",
	SemiBold = "Bold",
	Bold = "Bold",
	ExtraBold = "Bold",
	Heavy = "ExtraBold",
	Black = "ExtraBold",
}
local v3 = "rbxasset://fonts/families/" .. VB_UI.config.FONT.body .. ".json"
function VBRhythmThemeSnapshot.mf(value)
	return Font.new(v3, Enum.FontWeight[v2[value or "Bold"] or "Bold"])
end
local mono = VBRhythmThemeSnapshot.mf("Medium")
local monoB = VBRhythmThemeSnapshot.mf("Bold")
VBRhythmThemeSnapshot.mono = mono
VBRhythmThemeSnapshot.monoB = monoB

function VBRhythmThemeSnapshot.icon(parent, p, value, p2, options)
	local imageLabel = Instance.new("ImageLabel")
	local udim = UDim2.fromOffset(value or 20, value or 20)
	local fit = Enum.ScaleType.Fit
	local imageColor = p2 or VBRhythmThemeSnapshot.M.text
	imageLabel.Name = "Icon"
	imageLabel.BackgroundTransparency = 1
	imageLabel.Size = udim
	imageLabel.ScaleType = fit
	imageLabel.ImageColor3 = imageColor
	VB_UI.setIcon(imageLabel, p)
	for k, v4 in pairs(options or {}) do
		imageLabel[k] = v4
	end
	imageLabel.Parent = parent
	return imageLabel
end
function VBRhythmThemeSnapshot.button(p, text, kind, props, icon)
	return VB_UI.button(p, {
		text = text,
		kind = kind,
		icon = icon,
		size = props and props.Size,
		name = props and props.Name,
		props = props,
	})
end
function VBRhythmThemeSnapshot.skin(instance, kind)
	VB_UI.skin(instance, { text = instance.Text, kind = kind })
	instance:GetPropertyChangedSignal("Text")
		:Connect(function() VB_UI.setButton(instance, { text = instance.Text }) end)
	instance:GetAttributeChangedSignal("Ready"):Connect(function()
		VB_UI.setButton(instance, {
			disabled = instance:GetAttribute("Ready") == false,
		})
	end)
end

local v4 = { "BackgroundColor3", "TextColor3", "ImageColor3", "Color" }
function VBRhythmThemeSnapshot.follow(instance)
	VB_UI.sheet.link(instance)
	instance:SetAttribute("VB_OwnStyle", true)
	VB_UI.sheet.sheet:GetAttributeChangedSignal("AccentSoft"):Connect(function()
		local v5 = {
			[VBRhythmThemeSnapshot.M.amber:ToHex()] = "amber",
			[VBRhythmThemeSnapshot.M.soft:ToHex()] = "soft",
		}
		read()
		for _, descendant in ipairs(instance:GetDescendants()) do
			if
				(descendant:IsA("GuiObject") or descendant:IsA("UIStroke"))
				and not descendant:FindFirstAncestor("Gig")
			then
				for _, v6 in ipairs(v4) do
					local v7 = v6
					local success, result = pcall(function() return descendant[v7] end)
					local v8 = success and typeof(result) == "Color3" and v5[result:ToHex()]
					if v8 then descendant[v6] = VBRhythmThemeSnapshot.M[v8] end
				end
			end
		end
	end)
end
return VBRhythmThemeSnapshot