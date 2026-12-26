local PedalLook = {}

PedalLook.ART = "rbxassetid://88773392247098"
PedalLook.LOGOS = "rbxassetid://105860548232088"
PedalLook.ORDER = {
	"dist", "chorus", "flange", "trem", "delay", "reverb", "whammy", "wah", "octave", "fuzz", "comp", "eq", "drive", "stutter",
	"harmony", "shimmer", "phaser", "swell", "gate", "freeze", "looper",
}
PedalLook.PAINTS = {
	Color3.fromRGB(196, 32, 40), Color3.fromRGB(226, 120, 24), Color3.fromRGB(226, 178, 40), Color3.fromRGB(56, 156, 70), Color3.fromRGB(24, 158, 150),
	Color3.fromRGB(40, 104, 214), Color3.fromRGB(122, 66, 196), Color3.fromRGB(232, 104, 168), Color3.fromRGB(214, 214, 220), Color3.fromRGB(38, 38, 44),
}
function PedalLook.color(p, value)
	return PedalLook.PAINTS[value or 0] or p.color
end
function PedalLook.gradient(color): ColorSequence
	local color2 = Color3.new(1, 1, 1)
	local color3 = Color3.new(0, 0, 0)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(color2, 0.22)),
		ColorSequenceKeypoint.new(0.45, color),
		ColorSequenceKeypoint.new(1, color:Lerp(color3, 0.45)),
	})
end

local function image(parent, name, image2, x, y, x2, y2, zIndex) -- 3 equivalent calls inferred from this helper
	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Name = name
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = image2
	imageLabel.ImageRectOffset, imageLabel.ImageRectSize = Vector2.new(x, y), Vector2.new(x2, y2)
	imageLabel.ZIndex = zIndex
	imageLabel.Parent = parent
	return imageLabel
end
function PedalLook.art(parent, p, zIndex)
	local index = table.find(PedalLook.ORDER, p)
	return index
		and image(parent, "Art", PedalLook.ART, (index - 1) % 6 * 170, (index - 1) // 6 * 208, 170, 208, zIndex) -- inferred equivalent call
end
function PedalLook.logo(parent, p, zIndex)
	local index = table.find(PedalLook.ORDER, p)
	local v = index
		and image(parent, "Logo", PedalLook.LOGOS, (index - 1) % 3 * 340, (index - 1) // 3 * 64, 340, 64, zIndex) -- inferred equivalent call
	if v then v.ScaleType = Enum.ScaleType.Fit end
	return v
end
function PedalLook.brand(parent, zIndex)
	local imageLabel = image(parent, "Brand", PedalLook.LOGOS, 0, 460, 340, 128, zIndex) -- inferred equivalent call
	imageLabel.ScaleType = Enum.ScaleType.Fit
	return imageLabel
end

local sin = math.sin
local abs = math.abs
local _ = math.pi
local function clip(_) -- 3 equivalent calls inferred from this helper
	return function(list, p, p2): number
		return math.min(0.85, abs(sin(p * math.pi * 4 - p2 * 5)) * (1 + (list[1] or 0) * 9) * 0.4)
	end
end
local function wobble(list, p, p2)
	return 0.25 + 0.65 * (0.3 + (list[1] or 0)) * abs(sin(p * math.pi * 2 - p2 * (0.8 + (list[3] or 0) * 12)))
end
local function chop(key) -- 1 equivalent call inferred from this helper
	return function(p, p2, p3): number
		return if (p2 * 3 - p3 * (1 + (p[key] or 0) * 6)) % 1 < 0.5 then 0.85 else 0.12
	end
end
local function tail(list, p, p2)
	return math.exp(-p * (5 - 4 * (list[1] or 0))) * 0.9 * (sin(p * 60 + p2 * 9) * 0.25 + 0.75)
end
local v = {
	dist = clip(), fuzz = clip(), drive = clip(), -- inferred equivalent call
	chorus = wobble, flange = wobble, phaser = wobble,
	trem = function(list, p, p2)
		return 0.5 + 0.4 * (list[1] or 0) * sin(p * math.pi * 5 - p2 * (3 + (list[2] or 0) * 25))
	end,
	stutter = chop(1), -- inferred equivalent call

	delay = function(list, p)
		local v = 0.12 + 0.3 * (list[1] or 0)
		local v2 = math.floor(p / v)
		return p % v < 0.08 and 0.9 * (0.35 + 0.6 * (list[2] or 0)) ^ v2 or 0.05
	end,
	reverb = tail, shimmer = tail,
	whammy = function(_, p) return 0.1 + 0.8 * p * p end,
	wah = function(list, p): number
		return math.exp(-((p - 0.15 - 0.7 * (list[1] or 0)) / 0.17) ^ 2) * 0.8 + 0.1
	end,
	octave = function(list, p, p2)
		return abs(sin(p * math.pi * 2 - p2 * 2)) * 0.35 + 0.2 + 0.35 * (list[1] or 0) * abs(sin(p * math.pi - p2))
	end,
	harmony = function(list, p, p2)
		return abs(sin(p * math.pi * 2 - p2 * 2)) * 0.35
			+ 0.2
			+ 0.35 * (list[2] or 0) * abs(sin(p * math.pi * 5 - p2 * 5))
	end,
	comp = function(list, p, p2)
		local v = list[1] or 0
		return (1 - v) * 0.85 * abs(sin(p * math.pi * 3 - p2 * 2)) + v * 0.55
	end,
	eq = function(list, p)
		local v = list[1] or 0
		local v2 = list[2] or 0
		local v3 = list[3] or 0
		return 0.08 + 0.9 * (p < 0.5 and v + (v2 - v) * p * 2 or v2 + (v3 - v2) * (p * 2 - 1))
	end,
	swell = function(list, p, p2): number
		return math.min(1, (p + 1 - p2 * 0.4) % 1 / (0.2 + 0.8 * (list[1] or 0))) * 0.8 + 0.08
	end,
	gate = function(_, p, p2) return p < 0.55 and abs(sin(p * 25 + p2 * 6)) * 0.5 + 0.3 or 0.04 end,
	freeze = function(_, p, p2) return sin(p * math.pi * 6 + p2) * 0.12 + 0.5 end,
}
function PedalLook.scope(key, p, p2, p3)
	local v2 = v[key]
	return v2 and math.clamp(v2(p, p2, p3), 0.04, 1) or 0.04
end

return PedalLook