local VB_NametagCatalog = require(script.Parent:WaitForChild("VB_NametagCatalog"))
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VBNametagStyles = {}

local function hexList(colors)
	local result = {}
	for i, item in ipairs(colors) do
		result[i] = VB_NametagCatalog.color(item)
	end
	return result
end

local function palette(list, p) -- 1 equivalent call inferred from this helper
	local count = #list
	if count == 1 then return list[1] end
	local v = p % 1 * count
	local v2 = math.floor(v)
	return list[v2 % count + 1]:Lerp(list[(v2 + 1) % count + 1], v - v2)
end

local function band(p, p2, p3, p4, p5) -- 4 equivalent calls inferred from this helper
	return p:Lerp(p2, math.max(0, 1 - math.abs(p3 - p4) / p5))
end

local v = {}

function v.static(list)
	return {
		kind = "solid",
		f = function() return list[1] end,
		still = true,
	}
end

function v.pulse(list)
	local v2 = list[2] or list[1]
	return {
		kind = "solid",
		f = function(p) return list[1]:Lerp(v2, (math.sin(p * 1.4) + 1) * 0.3) end,
	}
end

function v.shimmer(list)
	local v2 = list[2] or Color3.new(1, 1, 1)
	return {
		kind = "grad",
		f = function(p, p2)
			local v3 = p % 3.6 / 3.6
			local v4 = math.min(v3 / 0.5, 1)
			return band(list[1], v2, p2, v4 * 1.6 + -0.3, 0.28)
		end,
	}
end

function v.celestial(list)
	return {
		kind = "grad",
		f = function(p, p2)
			local v2 = p % 3 / 3
			return band(list[2], list[1], p2, math.min(v2 / 0.7, 1) * 1.8 + -0.4, 0.4):Lerp(list[3] or list[2], 0.15) -- inferred equivalent call
		end,
	}
end

function v.flow(list)
	return {
		kind = "grad",
		f = function(p, p2) return palette(list, p2 * 0.9 - p / 4) end,
	}
end
function v.cosmic(list)
	return {
		kind = "grad",
		f = function(p, p2) return palette(list, p2 * 0.8 - p / 7) end,
	}
end
function v.void(list)
	return {
		kind = "grad",
		f = function(p, p2)
			return palette({ list[1], list[2], list[3] or list[1], list[2] }, p2 * 0.7 - p / 6)
		end,
	}
end
function v.rainbow(list)
	return {
		kind = "grad",
		f = function(p, p2) return palette(list, p2 * 0.85 - p / 3.2) end,
	}
end
function v.flame(list)
	return {
		kind = "grad",
		f = function(p, p2) return palette({ list[1], list[2], list[1] }, p2 * 0.8 - p / 2.4) end,
	}
end

function v.thunder(list)
	return {
		kind = "grad",
		f = function(p, p2)
			local lerped = list[1]:Lerp(list[2], math.sin(p2 * 3 - p * 0.8) * 0.35 + 0.35)
			local v2 = p % 4.5
			if v2 < 0.5 then
				lerped = band(lerped, list[3] or Color3.new(1, 1, 1), p2, -0.2 + v2 / 0.5 * 1.4, 0.18) -- inferred equivalent call
			end
			return lerped
		end,
	}
end

function v.lightning(list)
	return {
		kind = "grad",
		bolts = true,
		f = function(p, p2)
			local v2 = palette({ list[1], list[2], list[1] }, p2 * 0.9 - p / 3.2) -- inferred equivalent call
			local v3 = p % 3.2
			if v3 < 0.45 then
				v2 = band(v2, list[3] or Color3.new(1, 1, 1), p2, -0.2 + v3 / 0.45 * 1.4, 0.16) -- inferred equivalent call
			end
			return v2
		end,
	}
end

function v.glitch(list)
	return {
		kind = "grad",
		f = function(p, p2)
			local v2 = math.floor(p * 2.5)
			return palette(list, p2 * 0.7 + v2 * 0.37 % 1)
		end,
	}
end

function v.sparkle(list)
	return {
		kind = "grad",
		f = function(p, p2)
			local item = list[1]
			local v2 = p % 2.6 / 2.6
			local v3 = (p + 1.3) % 2.6 / 2.6
			item = band(item, list[2], p2, -0.2 + v2 * 1.4, 0.2) -- inferred equivalent call
			return band(item, list[3] or list[2], p2, -0.2 + v3 * 1.4, 0.12)
		end,
	}
end

v.rainbow_crown = v.rainbow
function v.danger(list)
	return {
		kind = "solid",
		f = function(p) return list[1]:Lerp(list[2], (math.sin(p * 2) + 1) * 0.35) end,
	}
end
function v.hacker(list)
	return {
		kind = "grad",
		digits = true,
		f = function(p, p2)
			return palette({ list[2], list[1], list[3] or list[1], list[1] }, p2 * 1.2 - p / 1.8)
		end,
	}
end
local function fire(p) -- 3 equivalent calls inferred from this helper
	return function(list)
		return {
			kind = "grad",
			rot = 90,
			f = function(p2, p3)
				return palette({ list[3], list[1], list[2], list[1] }, p3 * 0.9 + p2 / p)
			end,
		}
	end
end
v.fire = fire(1.4) -- inferred equivalent call
function v.fire_gold(p)
	local v2 = fire(1.15)(p) -- inferred equivalent call
	v2.glow = 0.25
	return v2
end

local function F(value, scale, dy, weight, p)
	return {
		face = Font.new(
			(type)(value) == "number" and "rbxassetid://" .. string.format("%d", value)
				or "rbxasset://fonts/families/" .. value .. ".json",
			weight or Enum.FontWeight.Regular,
			p and Enum.FontStyle.Italic or Enum.FontStyle.Normal
		),
		scale = scale or 1,
		dy = dy or 0,
	}
end
local Heavy = Enum.FontWeight.Heavy
local v2 = {
	round = {
		face = Font.new(
			"rbxasset://fonts/families/FredokaOne.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 1.06,
		dy = 0,
	},
	chunky = {
		face = Font.new(
			"rbxasset://fonts/families/LuckiestGuy.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 0.98,
		dy = 0.17,
	},
	comic = {
		face = Font.new(
			"rbxasset://fonts/families/Bangers.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 1.2,
		dy = 0,
	},
	marker = {
		face = Font.new(
			"rbxasset://fonts/families/PermanentMarker.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 0.95,
		dy = 0,
	},
	poster = {
		face = Font.new(
			"rbxasset://fonts/families/DenkOne.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 1.12,
		dy = 0,
	},
	old = {
		face = Font.new(
			"rbxasset://fonts/families/Fondamento.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 1.15,
		dy = 0,
	},

	horror = {
		face = Font.new(
			"rbxasset://fonts/families/Creepster.json",
			Enum.FontWeight.Regular,
			Enum.FontStyle.Normal
		),
		scale = 1.18,
		dy = 0,
	},

	arcade = F(12187371840, 0.92, 0, Enum.FontWeight.Bold), neon = F(12187367362, 1.25), space = F(12187360881, 1), west = F(12187372175, 1),
	jazz = F(8836875837, 1.12),
	drip = F(12187369046, 0.98), blood = F(12187377325, 1), speed = F(12187370928, 1), thai = F(12187373592, 1.38, 0, Heavy), thaiFast = F(12187373592, 1.38, 0, Heavy, true),
	thaiSoft = F(12187607287, 1.28, 0, Heavy), thaiSwing = F(12187607287, 1.28, 0, Heavy, true),
}
local v3 = {
	music_guitarist = "comic", music_bassist = "poster", music_vocalist = "jazz", music_drummer = "chunky", music_pianist = "old", music_dj = "space",
	music_composer = "old", music_shredder = "comic", music_mic_master = "marker",
	music_headliner = "chunky", music_violinist = "old", music_saxophonist = "jazz", music_trumpeter = "jazz", music_banjo = "west", music_keytarist = "space",
	music_jazz_cat = "jazz", music_metalhead = "horror", music_riff_machine = "comic", music_double_kick = "speed",
	pers_solo_demon = "horror", pers_no_emotion = "poster", pers_afk_legend = "arcade", pers_certified_clown = "comic", pers_big_brain = "space",
	pers_bro_is_cooked = "horror", pers_silent_type = "neon", pers_npc = "arcade", pers_built_different = "comic", pers_gamer = "arcade",
	pers_nerd = "marker", pers_coffee = "jazz", pers_night_owl = "old", pers_main_character = "chunky",
	stat_pro = "comic", stat_rich = "west", stat_royal = "old", stat_diamond = "poster", stat_champion = "chunky", stat_elite = "speed", stat_untouchable = "space",
	stat_prestige = "space", stat_legendary = "chunky", stat_immortal = "old", stat_disco = "chunky", stat_heartthrob = "jazz",
	rare_rainbow_soul = "round", rare_thunder_god = "comic", rare_void_walker = "horror", rare_celestial = "old", rare_glitch_master = "arcade",
	rare_ice_cold = "chunky", rare_toxic = "drip", rare_blood_moon = "blood", rare_superstar = "chunky",
	rare_neon_sign = "neon", rare_maestro = "old", rare_stardust = "space", rare_inferno = "comic", rare_aurora = "space", rare_supernova = "speed",
	xmas_silent_night = "old", xmas_let_it_snow = "round", xmas_candy_cane = "chunky", xmas_lights = "chunky", xmas_north_star = "west", xmas_santas_band = "chunky",
	xmas_reindeer = "west",
	special_staff = "poster", special_mayta = "comic",
	th_guitar_king = "thai", th_guitar_god = "thaiFast", th_bass_tough = "thaiSoft", th_drum_demon = "thaiFast", th_golden_voice = "thaiSwing",
	th_walking_legend = "thai", th_dont_try = "thaiFast", th_playful_brutal = "thaiSwing", th_senior = "thai",
	rare_guitar_deity = "thaiFast", special_mobile_guitar_king = "thai", special_senior_run = "thaiFast", special_nene_royal = "thai", special_nene_disciple = "thaiFast",
}
local function fontOf(p)
	local v4 = v3[p.Id]
	if not v4 then
		v4 = "round"
		for _, code in utf8.codes(p.Text) do
			if code >= 3584 and code <= 3711 then
				v4 = "thaiSoft"
				break
			end
		end
	end

	return v2[v4]
end

local v4 = {
	soft = Vector2.new(0, 0),
	star = Vector2.new(1, 0),
	flake = Vector2.new(2, 0),
	note = Vector2.new(3, 0),
	heart = Vector2.new(0, 1),
	flame = Vector2.new(1, 1),
	bulb = Vector2.new(2, 1),
	dot = Vector2.new(3, 1),
}
for k, v5 in pairs(v4) do
	v4[k] = v5 * 128
end
local function hash(x, y): number -- 15 equivalent calls inferred from this helper
	return math.sin(x * 12.9898 + y * 78.233) * 43758.5453 % 1
end
local function fade(p): number -- 4 equivalent calls inferred from this helper
	return math.sin(math.pi * p)
end
local color = Color3.new(1, 1, 1)
local color2 = Color3.new()
local function falling(p) -- 4 equivalent calls inferred from this helper
	return {
		n = p,
		f = function(p2, p3, p4, p5)
			local v5 = (p2 / (3.4 + hash(p3, 1) * 2) + hash(p3, 2)) % 1 -- inferred equivalent call
			return
				hash(p3, 3) * p4 + math.sin(p2 * 0.9 + p3 * 2) * 6, -- inferred equivalent call
				-8 + v5 * (p5 + 16),
				9 + hash(p3, 4) * 8, -- inferred equivalent call
				fade(v5) ^ 0.5, -- inferred equivalent call
				color,
				p3 % 3 == 0 and "soft" or "flake",
				p2 * 40 + p3 * 50
		end,
	}
end

local function rising(p, p2, p3, list, value) -- 8 equivalent calls inferred from this helper
	return {
		n = p,
		f = function(p4, p5, p6, p7)
			local v5 = (p4 / (2.3 + hash(p5, 1) * 1.6) + hash(p5, 2)) % 1 -- inferred equivalent call
			return
				hash(p5, 3) * p6 + math.sin(p4 * 1.3 + p5 * 2) * 4, -- inferred equivalent call
				p7 - v5 * (p7 + 14),
				p3 * (0.7 + hash(p5, 4) * 0.6) * (p2 == "flame" and 1.15 - v5 * 0.6 or 1), -- inferred equivalent call
				fade(v5) * 0.95, -- inferred equivalent call
				list[p5 % #list + 1],
				p2,
				math.sin(p4 * 2 + p5) * (value or 0)
		end,
	}
end

local function stars(p, list) -- 13 equivalent calls inferred from this helper
	return {
		n = p,
		f = function(p2, p3, p4, p5)
			local v5 = p2 / (1.9 + hash(p3, 1)) + hash(p3, 2) -- inferred equivalent call
			local v6 = math.floor(v5)
			local v7 = fade(v5 - v6) -- inferred equivalent call
			return
				(hash(p3 + v6 * 7, 3) * 1.06 - 0.03) * p4, -- inferred equivalent call
				(hash(p3 + v6 * 7, 4) * 1.3 - 0.15) * p5, -- inferred equivalent call
				(14 + 14 * hash(p3, 5)) * (0.4 + 0.6 * v7), -- inferred equivalent call
				v7,
				list[p3 % #list + 1],
				"star",
				(v5 - v6) * 50
		end,
	}
end

local function orbit(p, list) -- 2 equivalent calls inferred from this helper
	return {
		n = p,
		f = function(p2, p3, p4, p5)
			local v5 = p2 * 1.1 + p3 / p * math.pi * 2
			local midpoint = (math.sin(v5) + 1) / 2
			return
				p4 / 2 + math.cos(v5) * (p4 / 2 + 8),
				p5 / 2 + math.sin(v5) * (p5 / 2 + 1),
				(p3 % 2 == 0 and 1 or 0.6) * (midpoint * 12 + 8),
				midpoint * 0.75 + 0.25,
				list[p3 % #list + 1],
				p3 % 2 == 0 and "star" or "soft",
				p2 * 60
		end,
	}
end

local function hop(p, p2): (number, number)
	return -math.max(0, math.sin(p * 3.2 - p2 * 0.55)) ^ 3 * 0.24, 0
end
local function ripple(p, p2): (number, number)
	return math.sin(p * 2.2 - p2 * 0.6) * 0.07, math.sin(p * 2.2 - p2 * 0.6 + 1) * 3
end
local function swing(p, p2): (number, number)
	return 0, math.sin(p * 2.4 + p2 * 0.9) * 7
end
local function jitter(p, p2)
	local v5 = math.floor(p * 3) + p2 * 5
	if hash(v5, 9) < 0.86 then -- inferred equivalent call
		return 0, 0
	end
	return (hash(v5, 7) - 0.5) * 0.3, 0 -- inferred equivalent call
end

function v.pulse(list)
	local v5 = list[2] or list[1]
	return {
		kind = "grad",
		f = function(p, p2) return list[1]:Lerp(v5, (math.sin(p * 1.5 - p2 * 2.5) + 1) * 0.42) end,
	}
end
function v.neon(list)
	return {
		kind = "solid",
		flat = true,
		glow = 0.35,
		strokeColor = list[1],
		f = function(p)
			local v5 = p % 5.5
			return color:Lerp(list[2], math.sin(p * 2) * 0.2 + 0.35 + (v5 < 0.5 and fade(v5 / 0.5) * 0.45 or 0)) -- inferred equivalent call
		end,
	}
end
function v.disco(list)
	return {
		kind = "grad",
		wave = hop,
		bits = stars(6, { color, list[2] }), -- inferred equivalent call
		f = function(p, p2) return palette(list, p2 * 0.9 - p / 2.8) end,
	}
end
function v.hearts(list)
	return {
		kind = "grad",
		wave = swing,
		bits = rising(6, "heart", 14, list, 14), -- inferred equivalent call
		f = function(p, p2) return list[1]:Lerp(list[2], (math.sin(p * 1.6 + p2 * 3) + 1) * 0.3) end,
	}
end
function v.notes(list)
	return {
		kind = "grad",
		wave = ripple,
		bits = rising(7, "note", 19, list, 16), -- inferred equivalent call
		f = function(p, p2)
			return palette({ list[1], list[2], list[1], list[3] }, p2 * 0.8 - p / 4)
		end,
	}
end
function v.twinkle(list)
	return {
		kind = "grad",
		bits = stars(8, { color, list[3] or list[2] }), -- inferred equivalent call
		f = function(p, p2)
			return palette({ list[1], list[2], list[3] or list[1] }, p2 * 0.7 - p / 6)
		end,
	}
end
function v.aurora(list)
	return {
		kind = "grad",
		rot = 12,
		wave = ripple,
		bits = stars(5, { color }), -- inferred equivalent call
		f = function(p, p2)
			return palette(list, p2 * 0.6 + math.sin(p * 0.5 + p2 * 2) * 0.25 - p / 9)
		end,
	}
end
function v.embers(list)
	local v5 = fire(1.4)(list) -- inferred equivalent call
	v5.bits = rising(9, "flame", 17, { list[2], list[1], Color3.fromRGB(255, 150, 40) }, 10) -- inferred equivalent call
	return v5
end
function v.orbit(list)
	return {
		kind = "grad",
		bits = orbit(8, list), -- inferred equivalent call
		f = function(p, p2)
			return palette({ list[1], list[2], list[1], list[3] or list[2] }, p2 * 0.7 - p / 4.5)
		end,
	}
end
function v.snowfall(p)
	local shimmer = v.shimmer(p)
	shimmer.bits = falling(9) -- inferred equivalent call
	shimmer.glow = 0.55
	return shimmer
end
function v.candycane(list)
	return {
		kind = "grad",
		rot = 18,
		whole = true,
		f = function(p, p2)
			local v5 = p2 * 3 - p * 0.35
			local v6 = v5 % 1
			local v7 = list[3] and math.floor(v5) % 2 == 0 and list[3] or list[1]
			return v7:Lerp(list[2], math.clamp((math.abs(v6 - 0.5) - 0.2) / 0.12, 0, 1) * 0.95)
		end,
	}
end
local v5 = {
	Color3.fromRGB(255, 70, 70),
	Color3.fromRGB(255, 205, 80),
	Color3.fromRGB(80, 220, 120),
	Color3.fromRGB(90, 165, 255),
}
function v.lights(p)
	local shimmer = v.shimmer(p)
	shimmer.bits = {
		n = 14,
		f = function(p2, p3, p4, p5)
			local v6 = (p3 - 1) % 7
			local v7 = p3 <= 7
			local v8 = (v6 + 0.5) / 7
			local midpoint = (math.sin(p2 * 2 + p3 * math.pi) + 1) / 2
			return
				v8 * p4,
				(v7 and -5 or p5 + 5) + math.sin(v8 * math.pi * 3) ^ 2 * 2,
				midpoint * 3 + 15,
				midpoint * 0.6 + 0.4,
				v5[(p3 + (v7 and 0 or 2)) % 4 + 1],
				"bulb",
				math.sin(p2 * 1.5 + p3) * 10
		end,
	}
	return shimmer
end
function v.santa(list)
	local v6 = falling(6) -- inferred equivalent call
	local v7 = stars(1, { list[3] }) -- inferred equivalent call
	return {
		kind = "grad",
		wave = hop,
		bits = {
			n = 10,
			f = function(p, p2, p3, p4) return (p2 <= 6 and v6 or v7).f(p, p2, p3, p4) end,
		},
		f = function(p, p2) return palette({ list[1], list[1], list[2] }, p2 * 0.8 - p / 3.5) end,
	}
end

local function more(list, fn)
	for _, item in ipairs(list) do
		local v6 = v[item]
		v[item] = function(p)
			local result = v6(p)
			for k, v7 in pairs(fn(p)) do
				result[k] = v7
			end
			return result
		end
	end
end
more({ "flame", "fire", "fire_gold" }, function(list)
	return {
		bits = rising(7, "flame", 15, { list[2], list[1] }, 10), -- inferred equivalent call
	}
end)
more({ "cosmic", "celestial", "sparkle", "flow" }, function(list)
	return {
		bits = stars(6, { color, list[2] }), -- inferred equivalent call
	}
end)
more({ "void" }, function(list)
	return {
		bits = orbit(6, { list[1], list[3] or list[1] }), -- inferred equivalent call
	}
end)
more({ "rainbow" }, function()
	return { bits = stars(5, { color }), wave = ripple } -- inferred equivalent call
end)
more({ "thunder" }, function() return { bolts = true } end)
more({ "glitch" }, function() return { wave = jitter } end)
local v6 = {
	rare_ice_cold = function()
		return falling(7) -- inferred equivalent call
	end, rare_toxic = function(list)
		return rising(6, "dot", 9, list) -- inferred equivalent call
	end, rare_blood_moon = function(list)
		return rising(5, "soft", 16, list) -- inferred equivalent call
	end,
	stat_diamond = function()
		return stars(6, { color }) -- inferred equivalent call
	end, stat_rich = function()
		return rising(6, "dot", 9, { Color3.fromRGB(255, 208, 70), Color3.fromRGB(255, 232, 150) }) -- inferred equivalent call
	end, stat_royal = function()
		return stars(4, { Color3.fromRGB(255, 224, 120) }) -- inferred equivalent call
	end,
	stat_champion = function(list)
		return stars(4, { list[2] }) -- inferred equivalent call
	end, music_headliner = function(list)
		return stars(4, { color, list[1] }) -- inferred equivalent call
	end, th_guitar_king = function(list)
		return stars(4, { color, list[1] }) -- inferred equivalent call
	end, th_golden_voice = function(list)
		return rising(5, "note", 16, list, 14) -- inferred equivalent call
	end,
	th_walking_legend = function(list)
		return stars(4, { list[2] }) -- inferred equivalent call
	end, special_staff = function(list)
		return stars(3, { list[2] }) -- inferred equivalent call
	end, xmas_reindeer = function()
		return falling(4) -- inferred equivalent call
	end,
}

local function styleFor(data)
	local v7 = hexList(data.Colors)
	local v8 = (v[data.Style] or v.static)(v7)
	if v6[data.Id] then v8.bits = v6[data.Id](v7) end
	v8.glow = v8.glow or (if data.Tier >= 4 then 0.5 elseif data.Tier == 3 then 0.7 else nil)
	return v8
end

local function isEmojiCp(p): boolean -- 1 equivalent call inferred from this helper
	return p >= 126976 and p <= 129791 or p >= 9728 and p <= 10175 or p == 11088 or p == 11093
end

local function splitEmoji(text)
	local v7 = {}
	local v8 = {}
	local lastValue
	local function flush()
		if #v8 > 0 then
			v7[#v7 + 1] = {
				text = table.concat(v8),
				emoji = lastValue == true,
			}
			v8 = {}
		end
	end
	for _, code in utf8.codes(text) do
		local v9
		if code == 65039 or code == 8205 then
			v9 = lastValue
		else
			v9 = isEmojiCp(code) -- inferred equivalent call
		end

		if v9 == nil then v9 = false end
		if lastValue ~= nil and v9 ~= lastValue then flush() end
		lastValue = v9
		v8[#v8 + 1] = utf8.char(code)
	end
	flush()
	return v7
end

local function genBolt(item, seed, w, h)
	local random = Random.new(seed)
	local integer = random:NextInteger(1, 4)
	local v7, v8, dx, dy
	if integer == 1 then
		v7 = random:NextNumber(0.1, 0.9) * w
		v8 = 3
		dx = random:NextNumber(-0.6, 0.6)
		dy = -1
	elseif integer == 2 then
		v7 = random:NextNumber(0.1, 0.9) * w
		v8 = h - 3
		dx = random:NextNumber(-0.6, 0.6)
		dy = 1
	else
		if integer == 3 then
			v7 = 3
			v8 = random:NextNumber(0.25, 0.75) * h
			dx = -1
		else
			v7 = w - 3
			v8 = random:NextNumber(0.25, 0.75) * h
			dx = 1
		end

		dy = random:NextNumber(-0.6, 0.6)
	end
	local v9 = math.atan2(dy, dx)
	dy = random:NextNumber(5, 8)
	local v10 = v7
	local v11 = v8
	for i, seg in ipairs(item.segs) do
		dx = v9 + (i % 2 == 0 and 1 or -1) * random:NextNumber(0.45, 0.95)
		local dx2 = math.cos(dx)
		local dy2 = math.sin(dx)
		local v12 = v10 + dx2 * dy
		local v13 = v11 + dy2 * dy
		seg.f.Position = UDim2.fromOffset((v10 + v12) / 2, (v11 + v13) / 2)
		seg.f.Size = UDim2.fromOffset(dy + 1, 2)
		seg.f.Rotation = math.deg(math.atan2(dy2, dx2))
		v10 = v12
		v11 = v13
	end
end

local function applyColors(state, p)
	local style = state.style
	local v7 = p == 0
	if style.kind == "solid" then
		local textColor = style.f(p)
		for _, seg in ipairs(state.segs) do
			if not seg.emoji then seg.label.TextColor3 = textColor end
		end
	else
		for _, seg in ipairs(state.segs) do
			if seg.grad then
				local colorSequenceKeypoints = table.create(12)
				for i = 1, 12 do
					local v8 = (i - 1) / 11
					colorSequenceKeypoints[i] = ColorSequenceKeypoint.new(
						v8,
						style.f(p, seg.x0 + (seg.x1 - seg.x0) * v8)
					)
				end
				seg.grad.Color = ColorSequence.new(colorSequenceKeypoints)
			elseif not seg.emoji then
				seg.label.TextColor3 = style.f(p, (seg.x0 + seg.x1) / 2)
			end
		end
	end
	for i, seg in ipairs(state.segs) do
		if seg.emoji then
			local scale = seg.scale
			if seg.fire then
				scale.Scale = if v7 then 1 else math.sin(p * 9 + i) * 0.07 + 1 + (math.sin)(p * 14.3 + 1.7) * 0.04
			elseif state.animated then
				scale.Scale = if v7 then 1 else (math.sin)(p * 2.6) * 0.05 + 1
			end
		elseif style.wave and state.letters then
			local wave = 0
			local rotation = 0
			if not v7 then wave, rotation = style.wave(p, i) end
			local inner = seg.inner
			local inner2 = seg.inner
			inner.Position = UDim2.new(0.5, 0, 0.5, wave * state.size)
			inner2.Rotation = rotation
		end
	end
	if state.glow then
		state.glow.ImageTransparency = math.clamp(style.glow + (v7 and 0 or (math.sin)(p * 1.7) * 0.08), 0, 1)
	end

	local bolts = state.bolts
	if bolts then
		for i, item in ipairs(bolts.list) do
			local v8 = 0
			local seed
			if v7 then
				if i <= 2 then
					v8 = 0.6
					seed = 40 + i
				end
			else
				local v9 = p + item.offset
				local v10 = math.floor(v9 / item.period)
				local v11 = v9 - v10 * item.period
				seed = v10 * 7 + i
				if v11 < 0.4 then v8 = v11 < 0.05 and v11 / 0.05 or 1 - (v11 - 0.05) / 0.35 end
			end
			if v8 > 0.03 and seed then
				if item.seed ~= seed then
					genBolt(item, seed, bolts.W, bolts.H)
					item.seed = seed
				end
				for _, seg in ipairs(item.segs) do
					seg.f.BackgroundTransparency = 1 - v8 * 0.95
					seg.st.Transparency = 1 - v8 * 0.6
					if not item.shown then seg.f.Visible = true end
				end
				item.shown = true
			elseif item.shown then
				for _, seg in ipairs(item.segs) do
					seg.f.Visible = false
				end
				item.shown = false
			end
		end
	end
	local bits = state.bits
	if bits then
		local v8 = if v7 then 1.7 else p

		for i, item in ipairs(bits.list) do
			local v9, v10, v11, v12, imageColor, v13, v14 = style.bits.f(v8, i, bits.W, bits.H)
			local udim = UDim2.fromOffset(v9, v10 - bits.H / 2)
			local udim2 = UDim2.fromOffset(v11 * bits.k, v11 * bits.k)
			item.Position = udim
			item.Size = udim2
			local imageTransparency = 1 - v12
			item.ImageColor3 = imageColor
			item.ImageTransparency = imageTransparency
			item.Rotation = v14 or 0
			if bits.pics[i] ~= v13 then
				bits.pics[i] = v13
				item.ImageRectOffset = v4[v13]
			end
		end
	end

	local digits = state.digits
	if digits then
		local numberSequenceKeypoints = table.create(12)

		local v8 = if v7 then -5 else -0.2 + p % 2.6 / 2.6 * 1.4
		local v9 = if v7 then -5 else -0.2 + (p + 1.3) % 2.6 / 2.6 * 1.4
		for i = 1, 12 do
			local v10 = (i - 1) / 11
			local v11 = math.max(math.max(0, 1 - math.abs(v10 - v8) / 0.2), math.max(0, 1 - math.abs(v10 - v9) / 0.2))
			numberSequenceKeypoints[i] = NumberSequenceKeypoint.new(v10, 1 - v11 * 0.7)
		end
		digits.grad.Transparency = NumberSequence.new(numberSequenceKeypoints)
		local digitStep = if v7 then -1 else (math.floor)(p * 4)
		if digitStep ~= state.digitStep then
			state.digitStep = digitStep
			local random = Random.new(digitStep + 7)
			local v10 = table.create(16)
			for i = 1, 16 do
				v10[i] = tostring(random:NextInteger(0, 1))
			end
			digits.label.Text = table.concat(v10, " ")
		end
	end
end

function VBNametagStyles.apply(state, value)
	applyColors(state, value or 0)
end

local function pieces(p, p2)
	local result = {}
	local flag = false
	local v7 = false
	for _, code in utf8.codes(p.Text) do
		if code >= 3584 and code <= 3711 then flag = true end
	end
	for _, v8 in ipairs(splitEmoji(p.Text)) do
		if v8.emoji or flag or not p2.wave then
			result[#result + 1] = v8
		else
			v7 = true
			for _, code in utf8.codes(v8.text) do
				result[#result + 1] = { text = utf8.char(code), emoji = false }
			end
		end
	end
	return result, v7
end
local font = Font.fromEnum(Enum.Font.GothamBold)
local Widths = script:FindFirstChild("Widths") and require(script.Widths) or {}

function VBNametagStyles.measure()
	local v7 = {
		"-- VB_NametagStyles > Widths: made by Styles.measure() in Studio, do not edit. Width of each piece of a tag / text size",
		"return {",
	}
	for _, v8 in ipairs(VB_NametagCatalog.all()) do
		local v9 = fontOf(v8)
		local values = {}
		for i, v10 in ipairs((pieces(v8, styleFor(v8)))) do
			local getTextBoundsParams = Instance.new("GetTextBoundsParams")
			local text = if v10.text == " " then "a a" else v10.text
			local font2 = v10.emoji and font or v9.face
			getTextBoundsParams.Text = text
			getTextBoundsParams.Size = 100
			getTextBoundsParams.Font = font2
			getTextBoundsParams.Width = 100000
			local x = TextService:GetTextBoundsAsync(getTextBoundsParams).X
			if v10.text == " " then
				getTextBoundsParams.Text = "aa"
				x -= TextService:GetTextBoundsAsync(getTextBoundsParams).X
			end
			values[i] = ("%.3f"):format(x / 100 * (v10.emoji and 1.12 or v9.scale))
		end
		v7[#v7 + 1] = ("\t[%q] = { %s },"):format(v8.Id, table.concat(values, ", "))
	end
	v7[#v7 + 1] = "}"
	return table.concat(v7, "\n")
end

function VBNametagStyles.build(parent, data, options)
	options = options or {}
	local size = options.size or 20
	local height = options.height or 24
	local style = styleFor(data)
	local v7 = fontOf(data)
	local VB_Potato = ReplicatedStorage:GetAttribute("VB_Potato") == true
	local v8 = parent:FindFirstChildOfClass("UIListLayout")
	if not v8 then
		v8 = Instance.new("UIListLayout")
		v8.Parent = parent
	end
	v8.FillDirection = Enum.FillDirection.Horizontal
	v8.HorizontalAlignment = Enum.HorizontalAlignment.Center
	v8.VerticalAlignment = Enum.VerticalAlignment.Center
	v8.SortOrder = Enum.SortOrder.LayoutOrder
	v8.Padding = UDim.new(0, 0)

	local v9, letters = pieces(data, style)
	local width = Widths[data.Id]
	local v10 = {}
	local total = 0
	for i, v11 in ipairs(v9) do
		local v12 = width and width[i] and width[i] * size
		if not v12 then
			local success, result = pcall(function()
				return TextService:GetTextSize(v11.text, size, Enum.Font.GothamBold, Vector2.new(10000, height))
			end)
			v12 = success and result.X > 0 and result.X or size * 0.6 * (utf8.len(v11.text) or #v11.text)
		end
		v10[i] = v12
		total += v12
	end

	local color3 = VB_NametagCatalog.color(data.Colors[1])
	local strokeColor = style.strokeColor or color3:Lerp(color2, 0.86)
	local result = {
		row = parent,
		style = style,
		segs = {},
		animated = not style.still,
		width = total + size * 0.2,
		size = size,
		letters = letters,
	}

	local function anchor(name, zIndex) -- 2 equivalent calls inferred from this helper
		local frame = Instance.new("Frame")
		local udim = UDim2.new()
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.Size = udim
		frame.LayoutOrder = 0
		frame.ZIndex = zIndex
		frame.Parent = parent
		return frame
	end
	if style.glow and not VB_Potato then
		local glow = Instance.new("ImageLabel")
		local vector2 = Vector2.new(0.5, 0.5)
		glow.Name = "Glow"
		glow.BackgroundTransparency = 1
		glow.AnchorPoint = vector2
		glow.ZIndex = 1
		local vector2_2 = Vector2.new(128, 128)
		local soft = v4.soft
		glow.Image = "rbxassetid://91434992261019"
		glow.ImageRectSize = vector2_2
		glow.ImageRectOffset = soft
		glow.ImageColor3 = color3
		local udim = UDim2.fromOffset(total / 2, 0)
		local udim2 = UDim2.fromOffset(total * 1.35 + size * 2, height * 2.3)
		glow.Position = udim
		glow.Size = udim2
		glow.Parent = anchor("Back", 1) -- inferred equivalent call
		result.glow = glow
	end
	local function word(frame, p, zIndex, p2)
		local textLabel = Instance.new("TextLabel")
		local udim = UDim2.fromScale(1, 1)
		local udim2 = UDim2.fromOffset(0, p2 + (p.emoji and 0 or v7.dy * size))
		textLabel.BackgroundTransparency = 1
		textLabel.Size = udim
		textLabel.Position = udim2
		textLabel.ZIndex = zIndex
		textLabel.FontFace = p.emoji and font or v7.face
		textLabel.Text, textLabel.TextSize = p.text, p.emoji and size or size * v7.scale
		textLabel.TextColor3 = color
		textLabel.Parent = frame
		return textLabel
	end
	local function outline(parent2, strokeColor2, thickness) -- 2 equivalent calls inferred from this helper
		local uiStroke = Instance.new("UIStroke")
		local round = Enum.LineJoinMode.Round
		uiStroke.Color = strokeColor2
		uiStroke.Thickness = thickness
		uiStroke.LineJoinMode = round
		uiStroke.Parent = parent2
	end
	local total2 = 0
	local thickness = math.max(1.6, size * 0.105)
	for i, v11 in ipairs(v9) do
		local frame = Instance.new("Frame")
		local name = if v11.emoji then "Emoji" else "Tag"
		local udim = UDim2.fromOffset(v10[i], height)
		frame.Name = name
		frame.BackgroundTransparency = 1
		frame.LayoutOrder = i
		frame.ZIndex = 3
		frame.Size = udim
		frame.Parent = parent
		local frame2 = Instance.new("Frame")
		local vector2 = Vector2.new(0.5, 0.5)
		local udim2 = UDim2.fromScale(0.5, 0.5)
		local udim3 = UDim2.fromScale(1, 1)
		frame2.BackgroundTransparency = 1
		frame2.AnchorPoint = vector2
		frame2.Position = udim2
		frame2.Size = udim3
		frame2.ZIndex = 3
		frame2.Parent = frame
		local v12 = { emoji = v11.emoji, inner = frame2, x0 = total2 / total, x1 = (total2 + v10[i]) / total }
		total2 += v10[i]
		if not (v11.emoji or style.flat or VB_Potato) then
			local depth = word(frame2, v11, 2, size * 0.1)
			local lerped = color3:Lerp(color2, 0.6)
			depth.Name = "Depth"
			depth.TextColor3 = lerped
			outline(depth, strokeColor, thickness) -- inferred equivalent call
		end

		local text = word(frame2, v11, 3, 0)
		text.Name = "Text"
		v12.label = text
		if v11.emoji then
			v12.fire = v11.text:find("🔥", 1, true) ~= nil
			if v12.fire then result.animated = true end
			v12.scale = Instance.new("UIScale")
			v12.scale.Parent = frame2
		else
			outline(text, strokeColor, thickness) -- inferred equivalent call

			if style.kind == "grad" and not letters then
				v12.grad = Instance.new("UIGradient")
				v12.grad.Rotation = style.rot or 0
				v12.grad.Parent = text
			end
			if not (style.flat or VB_Potato) then
				local gloss = word(frame2, v11, 4, 0)
				gloss.Name = "Gloss"
				local uiGradient = Instance.new("UIGradient")
				uiGradient.Rotation = 90
				uiGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.35),
					NumberSequenceKeypoint.new(0.46, 0.72),
					NumberSequenceKeypoint.new(0.52, 1),
					NumberSequenceKeypoint.new(1, 1),
				})
				uiGradient.Parent = gloss
			end
		end
		result.segs[#result.segs + 1] = v12
	end

	local parent2 = (style.bolts or style.bits) and not VB_Potato and anchor("Front", 6) -- inferred equivalent call
	if parent2 and style.bolts then
		local bolts = Instance.new("Frame")
		local udim = UDim2.fromOffset(0, -height / 2)
		local udim2 = UDim2.fromOffset(total, height)
		bolts.Name = "Bolts"
		bolts.BackgroundTransparency = 1
		bolts.Position = udim
		bolts.Size = udim2
		bolts.ZIndex = 6
		bolts.Parent = parent2
		local list = {}
		for i = 1, 3 do
			local v11 = {
				segs = {},
				seed = -1,
				shown = false,
				period = i * 0.55 + 1.9,
				offset = i * 0.83,
			}
			for j = 1, 6 do
				local frame = Instance.new("Frame")
				frame.AnchorPoint = Vector2.new(0.5, 0.5)
				frame.BorderSizePixel = 0
				frame.BackgroundColor3 = Color3.fromRGB(235, 248, 255)
				frame.BackgroundTransparency = 1
				frame.Visible = false
				frame.ZIndex = 6
				frame.Parent = bolts
				local uiStroke = Instance.new("UIStroke")
				uiStroke.Color = Color3.fromRGB(96, 180, 255)
				uiStroke.Thickness = 1.5
				uiStroke.Transparency = 1
				uiStroke.Parent = frame
				v11.segs[j] = { f = frame, st = uiStroke }
			end
			list[i] = v11
		end
		result.bolts = { W = total, H = height, list = list }
		result.animated = true
	end
	if parent2 and style.bits then
		local list = {}
		for i = 1, style.bits.n do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
			imageLabel.BackgroundTransparency = 1
			imageLabel.ZIndex = 6
			local vector2 = Vector2.new(128, 128)
			imageLabel.Image = "rbxassetid://91434992261019"
			imageLabel.ImageRectSize = vector2
			imageLabel.Parent = parent2
			list[i] = imageLabel
		end
		result.bits = { W = total, H = height, k = size / 20, list = list, pics = {} }
		result.animated = true
	end

	if style.digits then
		local digits = Instance.new("Frame")
		digits.Name = "Digits"
		digits.BackgroundTransparency = 1
		digits.Size = UDim2.fromScale(1, 1)
		digits.ClipsDescendants = true
		digits.ZIndex = 5
		digits.Parent = result.segs[1].inner
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Size = UDim2.fromScale(1, 1)
		textLabel.Font = Enum.Font.Code
		textLabel.TextSize = math.max(10, size - 5)
		textLabel.TextColor3 = Color3.fromRGB(190, 255, 215)
		textLabel.Text = ""
		textLabel.ZIndex = 5
		textLabel.Parent = digits
		local uiGradient = Instance.new("UIGradient")
		uiGradient.Parent = textLabel
		result.digits = { label = textLabel, grad = uiGradient }
	end

	applyColors(result, 0)
	return result
end

return VBNametagStyles