local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VBLights = {}

VBLights.STATE = "VB_LightState"
VBLights.REMOTE = "VB_LightControl"
VBLights.DESK_RANGE = 16
VBLights.MAX_STROBE_HZ = 8

local function c(red, green, blue): Color3 -- 68 equivalent calls inferred from this helper
	return Color3.fromRGB(red, green, blue)
end

VBLights.SCENES = {
	{
		id = "neon",
		name = "Neon",
		front = { c(255, 214, 170), c(255, 150, 210) }, -- inferred equivalent call
		mid = { c(255, 60, 200), c(70, 100, 255) }, -- inferred equivalent call
		back = { c(70, 210, 255), c(150, 70, 255) }, -- inferred equivalent call
		led = { c(220, 30, 60), c(170, 40, 220) }, -- inferred equivalent call
	}, {
		id = "warm",
		name = "Warm",
		front = { c(255, 214, 170), c(255, 168, 80) }, -- inferred equivalent call
		mid = { c(255, 170, 70), c(255, 210, 140) }, -- inferred equivalent call
		back = { c(255, 190, 90), c(255, 140, 50) }, -- inferred equivalent call
		led = { c(255, 110, 30), c(255, 70, 20) }, -- inferred equivalent call
	}, {
		id = "rock",
		name = "Rock",
		front = { c(255, 240, 230), c(255, 80, 60) }, -- inferred equivalent call
		mid = { c(255, 30, 30), c(255, 240, 230) }, -- inferred equivalent call
		back = { c(255, 40, 20), c(255, 140, 40) }, -- inferred equivalent call
		led = { c(210, 20, 20), c(140, 0, 0) }, -- inferred equivalent call
	}, {
		id = "ocean",
		name = "Ocean",
		front = { c(200, 230, 255), c(130, 190, 255) }, -- inferred equivalent call
		mid = { c(40, 90, 255), c(60, 200, 255) }, -- inferred equivalent call
		back = { c(0, 170, 255), c(90, 60, 255) }, -- inferred equivalent call
		led = { c(20, 60, 220), c(0, 140, 200) }, -- inferred equivalent call
	}, {
		id = "toxic",
		name = "Toxic",
		front = { c(220, 255, 200), c(200, 180, 255) }, -- inferred equivalent call
		mid = { c(80, 255, 60), c(170, 40, 255) }, -- inferred equivalent call
		back = { c(60, 255, 120), c(140, 60, 255) }, -- inferred equivalent call
		led = { c(40, 200, 40), c(120, 30, 200) }, -- inferred equivalent call
	}, {
		id = "sunset",
		name = "Sunset",
		front = { c(255, 190, 140), c(255, 150, 170) }, -- inferred equivalent call
		mid = { c(255, 100, 40), c(255, 60, 140) }, -- inferred equivalent call
		back = { c(255, 140, 40), c(255, 60, 100) }, -- inferred equivalent call
		led = { c(255, 70, 20), c(200, 30, 90) }, -- inferred equivalent call
	}, {
		id = "ice",
		name = "Ice",
		front = { c(240, 248, 255), c(210, 235, 255) }, -- inferred equivalent call
		mid = { c(230, 245, 255), c(120, 220, 255) }, -- inferred equivalent call
		back = { c(200, 240, 255), c(255, 255, 255) }, -- inferred equivalent call
		led = { c(120, 200, 255), c(200, 230, 255) }, -- inferred equivalent call
	}, {
		id = "rainbow",
		name = "Rainbow",
		rainbow = true,
		front = { c(255, 255, 255) },
		mid = { c(255, 0, 120) },
		back = { c(0, 160, 255) },
		led = { c(120, 255, 0) },
	}, {
		id = "fire",
		name = "Fire",
		front = { c(255, 226, 180), c(255, 170, 60) }, -- inferred equivalent call
		mid = { c(255, 90, 0), c(255, 190, 30) }, -- inferred equivalent call
		back = { c(255, 50, 0), c(255, 150, 20) }, -- inferred equivalent call
		led = { c(255, 40, 0), c(255, 120, 0) }, -- inferred equivalent call
	}, {
		id = "gold",
		name = "Gold",
		front = { c(255, 236, 200), c(255, 210, 120) }, -- inferred equivalent call
		mid = { c(255, 190, 60), c(255, 240, 200) }, -- inferred equivalent call
		back = { c(255, 170, 40), c(255, 220, 120) }, -- inferred equivalent call
		led = { c(230, 150, 20), c(255, 200, 80) }, -- inferred equivalent call
	}, {
		id = "crimson",
		name = "Crimson",
		front = { c(255, 235, 235), c(255, 120, 120) }, -- inferred equivalent call
		mid = { c(200, 0, 30), c(255, 255, 255) }, -- inferred equivalent call
		back = { c(160, 0, 20), c(255, 40, 60) }, -- inferred equivalent call
		led = { c(150, 0, 20), c(255, 20, 40) }, -- inferred equivalent call
	}, {
		id = "candy",
		name = "Candy",
		front = { c(255, 225, 240), c(210, 235, 255) }, -- inferred equivalent call
		mid = { c(255, 110, 200), c(110, 200, 255) }, -- inferred equivalent call
		back = { c(255, 150, 220), c(150, 230, 255) }, -- inferred equivalent call
		led = { c(255, 90, 170), c(90, 190, 255) }, -- inferred equivalent call
	}, {
		id = "royal",
		name = "Royal",
		front = { c(240, 225, 255), c(255, 215, 140) }, -- inferred equivalent call
		mid = { c(120, 40, 255), c(255, 190, 60) }, -- inferred equivalent call
		back = { c(90, 30, 220), c(255, 210, 90) }, -- inferred equivalent call
		led = { c(100, 20, 200), c(230, 160, 30) }, -- inferred equivalent call
	}, {
		id = "aurora",
		name = "Aurora",
		front = { c(220, 255, 240), c(210, 220, 255) }, -- inferred equivalent call
		mid = { c(40, 255, 160), c(120, 90, 255) }, -- inferred equivalent call
		back = { c(0, 230, 200), c(170, 80, 255) }, -- inferred equivalent call
		led = { c(20, 200, 130), c(110, 60, 230) }, -- inferred equivalent call
	}, {
		id = "forest",
		name = "Forest",
		front = { c(235, 255, 215), c(255, 220, 150) }, -- inferred equivalent call
		mid = { c(60, 200, 60), c(200, 230, 80) }, -- inferred equivalent call
		back = { c(30, 160, 70), c(255, 190, 80) }, -- inferred equivalent call
		led = { c(20, 130, 40), c(150, 200, 40) }, -- inferred equivalent call
	}, {
		id = "cyber",
		name = "Cyber",
		front = { c(220, 255, 255), c(240, 255, 200) }, -- inferred equivalent call
		mid = { c(0, 255, 230), c(200, 255, 0) }, -- inferred equivalent call
		back = { c(0, 200, 255), c(160, 255, 40) }, -- inferred equivalent call
		led = { c(0, 220, 200), c(120, 230, 0) }, -- inferred equivalent call
	},
	{
		id = "retro",
		name = "Retro",
		front = { c(255, 220, 190), c(200, 245, 240) }, -- inferred equivalent call
		mid = { c(255, 120, 40), c(0, 200, 190) }, -- inferred equivalent call
		back = { c(255, 80, 120), c(40, 220, 210) }, -- inferred equivalent call
		led = { c(255, 100, 30), c(0, 170, 170) }, -- inferred equivalent call
	}, {
		id = "mono",
		name = "Mono",
		front = { c(255, 250, 240), c(235, 240, 255) }, -- inferred equivalent call
		mid = { c(255, 255, 255), c(210, 220, 255) }, -- inferred equivalent call
		back = { c(245, 245, 255), c(255, 240, 220) }, -- inferred equivalent call
		led = { c(200, 200, 215), c(255, 255, 255) }, -- inferred equivalent call
	},
}

VBLights.MODES = {
	{ id = "auto", name = "Auto" },
	{ id = "static", name = "Static" },
	{ id = "chase", name = "Chase" },
	{ id = "sweep", name = "Sweep" },
	{ id = "pulse", name = "Music" },
	{ id = "strobe", name = "Strobe" },
	{ id = "blackout", name = "Blackout" },

	{ id = "calm", name = "Calm" },
}

VBLights.DEFAULTS = {
	Scene = "neon",
	Mode = "auto",
	Dimmer = 0.9,
	Speed = 0.5,
	Haze = true,
	House = true,
	Operator = 0,
}

VBLights.AUTO_SCENES = {
	drums = { "rock", "neon", "toxic", "fire", "crimson" },
	guitar = { "neon", "sunset", "rock", "retro", "royal" },
	bass = { "ocean", "neon", "toxic", "cyber", "aurora" },
	keys = { "warm", "ice", "sunset", "candy", "gold" },
}
VBLights.AUTO_SCENE_SECONDS = 16

VBLights.GROUP_PALETTE = {
	front = "front",
	midPar = "front",
	midHead = "mid",
	backHead = "back",
	backPar = "led",
	led = "led",
}

function VBLights.find(list, id)
	for _, item in ipairs(list) do
		if item.id == id then return item end
	end
	return nil
end

VBLights.FX_KINDS = { "CO2", "Sparks", "Flame", "Confetti" }

VBLights.FX_COOLDOWN = { CO2 = 0.6, Sparks = 1.2, Flame = 0.25, Confetti = 4 }
VBLights.DESKS = {
	hall = {
		state = "VB_LightState",
		title = "CONCERT HALL",
		caps = {
			House = true,
			Haze = true,
			Lasers = true,
			FX = true,
			Smoke = true,
			Looks = true,
			Hits = true,
		},
	},
	fest = { state = "VB_FestLightState", title = "GREED FEST", caps = { Haze = true, Lasers = true, FX = true } },
}
VBLights.FEST_DEFAULTS = { Lasers = true }

VBLights.SMOKE_DEFAULTS = { HazeAmt = 0.6, Fog = 0.35, LaserLook = "auto", HeadLook = "auto", ScreenLook = "auto" }
VBLights.LASER_LOOKS = {
	{ id = "auto", name = "Auto" }, { id = "fan", name = "Fan" }, { id = "tunnel", name = "Tunnel" },
	{ id = "scan", name = "Scan" }, { id = "cross", name = "Cross" }, { id = "wave", name = "Wave" },
}
VBLights.HEAD_LOOKS = {
	{ id = "auto", name = "Auto" }, { id = "stage", name = "Band" }, {
		id = "solo",
		name = "Soloist",
	}, { id = "fan", name = "Fan" },
	{ id = "cross", name = "Cross" }, { id = "audience", name = "Crowd" }, {
		id = "tunnel",
		name = "Tunnel",
	}, { id = "ballyhoo", name = "Swirl" },
}
VBLights.SCREEN_LOOKS = {
	{ id = "auto", name = "Auto" }, { id = "spectrum", name = "Bars" }, {
		id = "radial",
		name = "Ring",
	}, { id = "wave", name = "Wave" },
	{ id = "grid", name = "Retro" }, { id = "tunnel", name = "Tunnel" }, {
		id = "stars",
		name = "Stars",
	}, { id = "logo", name = "Logo" }, { id = "meter", name = "Meter" },

	{ id = "eq", name = "Skyline" }, { id = "pulse", name = "Pulse" }, {
		id = "burst",
		name = "Burst",
	}, { id = "matrix", name = "Dots" },
	{ id = "plasma", name = "Plasma" }, { id = "rain", name = "Rain" },
}
VBLights.HIT_KINDS = { "Blinder", "Strobe", "FogBlast" }

VBLights.HIT_COOLDOWN = { Blinder = 0.12, Strobe = 0.2, FogBlast = 1.5 }
VBLights.STROBE_HOLD = 0.55

VBLights.KEYS = {
	modes = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight" }, scenePrev = "Q", sceneNext = "R",

	hits = { Blinder = "Z", Strobe = "X", FogBlast = "C" },
	fx = { CO2 = "V", Sparks = "B", Flame = "N", Confetti = "M" },
	dimUp = "Up",
	dimDown = "Down",
	speedUp = "Right",
	speedDown = "Left",
	haze = "H",
	lasers = "L",
	house = "K",
	bump = "Space",
	page = "T",
}

function VBLights.state(value)
	return ReplicatedStorage:FindFirstChild((VBLights.DESKS[value or "hall"] or VBLights.DESKS.hall).state)
end

local function hall() -- 2 equivalent calls inferred from this helper
	local virtualBandMap = workspace:FindFirstChild("VirtualBandMap")
	local mainStage = virtualBandMap and virtualBandMap:FindFirstChild("MainStage")
	return mainStage and mainStage:FindFirstChild("ConcertHall")
end
VBLights.hall = hall

function VBLights.rig()
	local v = hall() -- inferred equivalent call
	return v and v:FindFirstChild("Rig")
end

function VBLights.desk(p)
	if p == "fest" then
		for _, v in ipairs(game:GetService("CollectionService"):GetTagged("VB_StageModel")) do
			if v:GetAttribute("VB_Fest") then
				local FOH_Tent = v:FindFirstChild("FOH_Tent", true)
				return FOH_Tent and FOH_Tent:FindFirstChild("LightDesk")
			end
		end
		return nil
	else
		local v = hall() -- inferred equivalent call

		local foh = v and v:FindFirstChild("FOH")
		return foh and foh:FindFirstChild("LightDesk")
	end
end
return VBLights