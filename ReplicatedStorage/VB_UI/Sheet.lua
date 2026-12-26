local Config = require(script.Parent.Config)
local Sheet = {}
local VB_Backstage = Instance.new("StyleSheet")
VB_Backstage.Name = "VB_Backstage"
for attributeName, v in pairs(Config.COLOR) do
	VB_Backstage:SetAttribute(attributeName, v)
end

local function rule(selector, p, priority) -- 5 equivalent calls inferred from this helper
	local styleRule = Instance.new("StyleRule")
	styleRule.Selector = selector
	styleRule.Priority = priority or 1
	styleRule:SetProperties(p)
	styleRule.Parent = VB_Backstage
	return styleRule
end

for _, v in ipairs({
	"Back",
	"Surface",
	"Raised",
	"RaisedHi",
	"RaisedSide",
	"Sunk",
	"Line",
	"LineSoft",
	"Accent",
	"AccentSide",
	"AccentSoft",
	"Good",
	"GoodBack",
	"Bad",
	"BadBack",
	"BadSide",
	"Info",
	"Scrim",
	"Text",
	"Coin",
}) do
	rule(".Bg" .. v, { -- inferred equivalent call
		BackgroundColor3 = "$" .. v,
	})
	rule("UIStroke.Ln" .. v, { -- inferred equivalent call
		Color = "$" .. v,
	})
end
for _, v in ipairs({ "Text", "Muted", "Accent", "OnAccent", "Good", "Bad", "Info", "Coin", "LineSoft" }) do
	rule(".Tx" .. v, { -- inferred equivalent call
		TextColor3 = "$" .. v,
	})
	rule(".Ic" .. v, { -- inferred equivalent call
		ImageColor3 = "$" .. v,
	})
end
rule("ScrollingFrame.Bars", { ScrollBarImageColor3 = "$Line" }) -- inferred equivalent call

function Sheet.accent(key)
	local v = (Config.ACCENTS[key] or Config.ACCENTS[1])[2]
	Sheet.current = Config.ACCENTS[key] and key or 1
	VB_Backstage:SetAttribute("Accent", v)
	VB_Backstage:SetAttribute("AccentSide", v:Lerp(Color3.new(), 0.45))
	VB_Backstage:SetAttribute("AccentSoft", Config.COLOR.Surface:Lerp(v, 0.2))
end
Sheet.accent(1)
VB_Backstage.Parent = game:GetService("ReplicatedStorage")
Sheet.sheet = VB_Backstage

function Sheet.variant()
	local VB_Backstage_Skin = VB_Backstage:Clone()
	VB_Backstage_Skin.Name = "VB_Backstage_Skin"
	VB_Backstage_Skin.Parent = VB_Backstage.Parent
	return VB_Backstage_Skin, function(accent)
		local v = accent.R * 0.3 + accent.G * 0.59 + accent.B * 0.11 < 0.45
		VB_Backstage_Skin:SetAttribute("Accent", accent)
		VB_Backstage_Skin:SetAttribute("AccentSide", accent:Lerp(Color3.new(), 0.45))
		VB_Backstage_Skin:SetAttribute("AccentSoft", Config.COLOR.Surface:Lerp(accent, 0.2))
		VB_Backstage_Skin:SetAttribute("OnAccent", v and Config.COLOR.Text or Config.COLOR.OnAccent)
	end
end
function Sheet.color(attributeName)
	return VB_Backstage:GetAttribute(attributeName)
end
function Sheet.link(parent)
	if parent:FindFirstChildOfClass("StyleLink") then return end
	local styleLink = Instance.new("StyleLink")
	styleLink.StyleSheet = VB_Backstage
	styleLink.Parent = parent
end

function Sheet.tag(instance, p, p2)
	local v = p .. p2
	for _, tag in ipairs(instance:GetTags()) do
		if
			tag ~= v and tag:sub(1, 2) == p and Config.COLOR[tag:sub(3)] ~= nil
			or tag ~= v and tag:sub(1, 8) == p .. "Accent"
		then
			instance:RemoveTag(tag)
		end
	end
	instance:AddTag(v)
end
return Sheet