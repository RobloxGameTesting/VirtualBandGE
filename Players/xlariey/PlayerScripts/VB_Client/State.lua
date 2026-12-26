local Players = game:GetService("Players")

local State = {}
State.player = Players.LocalPlayer

State.TUNINGS = {
	{
		name = "STANDARD",
		desc = "E A D G B e",
		off = { 0, 0, 0, 0, 0, 0 },
	}, {
		name = "DROP D",
		desc = "D A D G B e",
		off = { 0, 0, 0, 0, 0, -2 },
	}, {
		name = "HALF STEP DOWN",
		desc = "Eb Ab Db Gb Bb eb",
		off = { -1, -1, -1, -1, -1, -1 },
	}, {
		name = "FULL STEP DOWN",
		desc = "D G C F A d",
		off = { -2, -2, -2, -2, -2, -2 },
	}, {
		name = "DADGAD",
		desc = "D A D G A d",
		off = { -2, -2, 0, 0, 0, -2 },
	}, { name = "OPEN C#", desc = "C# G# C# F G# C#", off = { -3, -3, -2, -1, -1, -3 } },
}
for i, tuning in ipairs(State.TUNINGS) do
	tuning.off[7] = if i == 3 then -1 elseif i == 4 then -2 else 0
end
State.guitarStrings = 6

State.TONES = {
	"CLEAN",
	"CHORUS CLEAN",
	"DISTORTION",
	"OVERDRIVE",
	"LEAD SPICY",
	"PHIN CLEAN",
	"PHIN CHORUS",
	"ACOUSTIC",
	"BLUES",
	"NYLON",
	"AMERICAN LEAD",
	"BANJO",
}
State.GUITAR_TONE_COUNT = 5
local set = { [9] = true, [11] = true }
State.EXTRA_GUITAR_TONES = set
function State.isGuitarTone(toneIdx): boolean
	return toneIdx >= 1 and toneIdx <= State.GUITAR_TONE_COUNT or State.EXTRA_GUITAR_TONES[toneIdx] == true
end
State.PHIN_TONE_FIRST = 6
State.PHIN_TONE_LAST = 7

State.tuningIdx = 1
State.toneIdx = 1

State.phin = false

State.banjo = false

State.acoustic = false
State.ACOUSTIC_TONE = 8
local set2 = { [8] = true, [10] = true }
State.ACOUSTIC_TONES = set2
State.acousticToneIdx = 8
State.phinTuningIdx = 1
State.phinToneIdx = 6

State.stringTune = { 0, 0, 0, 0, 0, 0, 0 }
State.bassStrings = 4
State.STRING_TUNE_MAX = 50
State.BASS_TONE_COUNT = 2

function State.toneFor()
	if State.acoustic then
		return State.ACOUSTIC_TONES[State.acousticToneIdx] and State.acousticToneIdx or State.ACOUSTIC_TONE
	end
	if State.banjo then return 12 end
	if State.phin then return State.phinToneIdx end
	if State.instrument == "bass" and State.toneIdx > State.BASS_TONE_COUNT then return 1 end
	if not State.isGuitarTone(State.toneIdx) then return 1 end
	return State.toneIdx
end
State.capo = 0
State.volume = 1
State.ringOn = true
State.octaveUp = false
State.clickOn = false
State.pedalOn = {}
State.MAX_PEDALS = 6
State.held = { mute = false, harm = false, vib = false }
State.mutedKeys = {}
State.active = false
State.strum = false
State.instrument = "guitar"
State.skinId = "auto"

State.neck = "classic"
State.fretShift = 0
State.uiSize = 2

local VB_Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Settings"))
State.feel = VB_Settings.sanitizeFeel(nil)
local VB_Feel = game:GetService("ReplicatedStorage"):WaitForChild("VB_Feel", 10)
local flag = false
function State.sendFeel()
	if not VB_Feel or flag then return end
	flag = true
	task.delay(0.3, function()
		flag = false
		VB_Feel:FireServer(VB_Settings.feelText(State.feel))
	end)
end
function State.setFeel(key, p)
	local clone = table.clone(State.feel)
	clone[key] = p
	State.feel = VB_Settings.sanitizeFeel(clone)
	State.sendFeel()
	State.changed()
	State.hook("refreshUI")
end

State.PEDALS = {
	{
		id = "dist", name = "DISTORTION", custom = "dist", color = Color3.fromRGB(214, 112, 30), fixed = {}, gain = 0.4,
		params = {
			{ prop = "Level", label = "DRIVE", min = 0, max = 1, v = 0.6, cap = 0.6 },
			{ prop = "Tone", label = "TONE", min = -12, max = 6, v = 0.67, cap = 3 },
			{
				prop = "Out",
				label = "LEVEL",
				min = -12,
				max = 0,
				v = 1,
			},
		},
	}, {
		id = "chorus", name = "CHORUS", class = "ChorusSoundEffect", color = Color3.fromRGB(40, 110, 200), fixed = {},

		params = {
			{ prop = "Depth", label = "DEPTH", min = 0, max = 1, v = 0.33, cap = 0.33 },
			{ prop = "Mix", label = "MIX", min = 0, max = 1, v = 0.5, cap = 0.7 },
			{
				prop = "Rate",
				label = "RATE",
				min = 0.1,
				max = 10,
				v = 0.07,
				cap = 1.49,
			},
		},
	}, {
		id = "flange", name = "FLANGER", class = "FlangeSoundEffect", color = Color3.fromRGB(120, 60, 170), fixed = {},
		params = {
			{ prop = "Depth", label = "DEPTH", min = 0, max = 1, v = 0.45, cap = 0.8 },
			{ prop = "Mix", label = "MIX", min = 0, max = 1, v = 0.8, cap = 0.8 },
			{
				prop = "Rate",
				label = "RATE",
				min = 0.1,
				max = 10,
				v = 0.5,
				cap = 6,
			},
		},
	}, {
		id = "trem", name = "TREMOLO", class = "TremoloSoundEffect", color = Color3.fromRGB(30, 140, 130), fixed = {},
		params = {
			{ prop = "Depth", label = "DEPTH", min = 0, max = 1, v = 0.7 },
			{ prop = "Frequency", label = "SPEED", min = 0.5, max = 20, v = 0.28 },
			{
				prop = "Duty",
				label = "SHAPE",
				min = 0.1,
				max = 0.9,
				v = 0.5,
			},
		},
	}, {
		id = "delay", name = "DELAY", class = "EchoSoundEffect", color = Color3.fromRGB(50, 150, 70), fixed = {
			DryLevel = 0,
		},
		params = {
			{ prop = "Delay", label = "TIME", min = 0.05, max = 1, v = 0.26 },
			{ prop = "Feedback", label = "FDBK", min = 0, max = 0.95, v = 0.37, cap = 0.8 },
			{
				prop = "WetLevel",
				label = "MIX",
				min = -30,
				max = 0,
				v = 0.8,
			},
		},
	}, {
		id = "reverb", name = "REVERB", custom = "reverb", color = Color3.fromRGB(110, 120, 140), fixed = {},
		params = {
			{ prop = "DecayTime", label = "DECAY", min = 0.2, max = 10, v = 0.2 },
			{ prop = "WetLevel", label = "MIX", min = -30, max = 0, v = 0.87 },
			{ prop = "Kind", label = "TYPE", min = 0, max = 1, v = 1 },
		},
	},
}

local v = {
	{
		id = "whammy", name = "WHAMMY", custom = "whammy", paid = true, color = Color3.fromRGB(190, 45, 60), fixed = {},
		params = {
			{ prop = "Mode", label = "MODE", min = 0, max = 1, v = 0.1 },
			{ prop = "Glide", label = "GLIDE", min = 0, max = 0.3, v = 0.25 },
			{
				prop = "Speed",
				label = "WHEEL",
				min = 0.3,
				max = 4,
				v = 0.3,
			},
		},
	}, {
		id = "wah", name = "WAH", custom = "wah", paid = true, color = Color3.fromRGB(150, 104, 30), fixed = {},
		params = {
			{ prop = "Sweep", label = "PEDAL", min = 0, max = 1, v = 0.5 },
			{
				prop = "Auto",
				label = "AUTO",
				min = 0,
				max = 4,
				v = 0,
			},
		},
	}, {
		id = "octave", name = "OCTAVER", custom = "octave", paid = true, color = Color3.fromRGB(70, 70, 170), fixed = {},
		params = {
			{ prop = "Blend", label = "BLEND", min = 0, max = 1, v = 0.6, cap = 0.8 },
			{
				prop = "Dry",
				label = "ORIG",
				min = 0.2,
				max = 1,
				v = 1,
			},
		},
	}, {
		id = "fuzz", name = "FUZZ", custom = "fuzz", paid = true, gain = 0.5, color = Color3.fromRGB(86, 92, 100), fixed = {},
		params = {
			{ prop = "Fuzz", label = "FUZZ", min = 0.4, max = 1, v = 0.33, cap = 0.6 },
			{
				prop = "Tone",
				label = "TONE",
				min = -16,
				max = 2,
				v = 0.5,
			},
		},
	}, {
		id = "comp", name = "COMPRESSOR", custom = "comp", paid = true, color = Color3.fromRGB(196, 74, 52), fixed = {},
		params = {
			{ prop = "Sustain", label = "SUSTAIN", min = 0, max = 1, v = 0.5 },
			{
				prop = "Level",
				label = "LEVEL",
				min = 0,
				max = 6,
				v = 0.2,
				cap = 3,
			},
		},
	}, {
		id = "eq", name = "TONE SHAPER", custom = "eq", paid = true, color = Color3.fromRGB(46, 128, 150), fixed = {},
		params = {
			{ prop = "Low", label = "LOW", min = -12, max = 6, v = 0.67, cap = 3 },
			{ prop = "Mid", label = "MID", min = -12, max = 6, v = 0.67, cap = 3 },
			{
				prop = "High",
				label = "HIGH",
				min = -12,
				max = 6,
				v = 0.67,
				cap = 3,
			},
		},
	}, {
		id = "drive", name = "BLUES DRIVE", custom = "drive", paid = true, gain = 0.7, color = Color3.fromRGB(70, 140, 80), fixed = {},
		params = {
			{ prop = "Drive", label = "DRIVE", min = 0, max = 1, v = 0.4, cap = 0.5 },
			{ prop = "Tone", label = "TONE", min = -14, max = 0, v = 0.5 },
			{
				prop = "Out",
				label = "LEVEL",
				min = -12,
				max = 0,
				v = 1,
			},
		},
	}, {
		id = "stutter", name = "STUTTER", class = "TremoloSoundEffect", paid = true, color = Color3.fromRGB(222, 170, 40), fixed = {},
		params = {
			{ prop = "Frequency", label = "RATE", min = 1, max = 16, v = 0.3 },
			{ prop = "Duty", label = "CHOP", min = 0.1, max = 0.9, v = 0.4 },
			{
				prop = "Depth",
				label = "DEPTH",
				min = 0,
				max = 1,
				v = 0.9,
			},
		},
	}, {
		id = "harmony", name = "HARMONIZER", custom = "harmony", paid = true, color = Color3.fromRGB(150, 70, 150), fixed = {},
		params = {
			{ prop = "Interval", label = "INTERVAL", min = 3, max = 12, v = 0.44 },
			{
				prop = "Blend",
				label = "BLEND",
				min = 0,
				max = 1,
				v = 0.5,
				cap = 0.6,
			},
		},
	}, {
		id = "shimmer", name = "SHIMMER", custom = "shimmer", paid = true, color = Color3.fromRGB(110, 90, 200), fixed = {},
		params = {
			{ prop = "Decay", label = "DECAY", min = 1, max = 8, v = 0.45 },
			{ prop = "Mix", label = "MIX", min = -30, max = 0, v = 0.6, cap = -6 },
			{
				prop = "Glow",
				label = "GLOW",
				min = 0,
				max = 1,
				v = 0.4,
				cap = 0.5,
			},
		},
	},
}
for _, v2 in ipairs(v) do
	State.PEDALS[#State.PEDALS + 1] = v2
end

State.PEDALS[#State.PEDALS + 1] = {
	id = "phaser", name = "PHASER", class = "FlangeSoundEffect", paid = true, color = Color3.fromRGB(200, 90, 140), fixed = {},
	params = {
		{ prop = "Depth", label = "DEPTH", min = 0, max = 1, v = 0.35, cap = 0.6 },
		{ prop = "Mix", label = "MIX", min = 0, max = 1, v = 0.45, cap = 0.6 },
		{
			prop = "Rate",
			label = "SPEED",
			min = 0.1,
			max = 4,
			v = 0.1,
			cap = 2,
		},
	},
}
State.PEDALS[#State.PEDALS + 1] = {
	id = "swell", name = "VOLUME SWELL", custom = "swell", paid = true, color = Color3.fromRGB(90, 160, 190), fixed = {},
	params = {
		{ prop = "Attack", label = "ATTACK", min = 0.05, max = 1.5, v = 0.3 },
	},
}

State.PEDALS[#State.PEDALS + 1] = {
	id = "gate", name = "NOISE GATE", custom = "gate", paid = true, color = Color3.fromRGB(70, 74, 82), fixed = {},
	params = {
		{ prop = "Hold", label = "HOLD", min = 0.05, max = 1, v = 0.2 },
		{
			prop = "Release",
			label = "RELEASE",
			min = 0.02,
			max = 0.5,
			v = 0.15,
		},
	},
}
State.PEDALS[#State.PEDALS + 1] = {
	id = "freeze", name = "FREEZE", custom = "freeze", paid = true, color = Color3.fromRGB(120, 190, 230), fixed = {},
	params = {
		{ prop = "Time", label = "TIME", min = 1, max = 8, v = 0.43 },
		{ prop = "Level", label = "LEVEL", min = 0, max = 1, v = 0.8 },
		{ prop = "Attack", label = "ATTACK", min = 0.02, max = 2, v = 0.05 },
		{
			prop = "Decay",
			label = "DECAY",
			min = 0.05,
			max = 4,
			v = 0.1,
		},
	},
}
State.PEDALS[#State.PEDALS + 1] = {
	id = "looper", name = "LOOPER", custom = "looper", paid = true, color = Color3.fromRGB(40, 160, 110), fixed = {},
	params = {
		{ prop = "Length", label = "LENGTH", min = 1, max = 8, v = 0.43 },
		{ prop = "Level", label = "LEVEL", min = 0, max = 1, v = 0.8 },
		{ prop = "Mode", label = "MODE", min = 0, max = 1, v = 0.5 },
		{ prop = "Tempo", label = "TEMPO", min = 60, max = 160, v = 0.4 },
		{ prop = "Count", label = "COUNT", min = 0, max = 2, v = 0.5 },
	},
}

State.access = {}
State.pedalOrder = VB_Settings.fullOrder(nil)
State.pedalSets = {}
State.pedalPaint = {}
State.pedalHold = {}
function State.usable(pedal): boolean
	return pedal.paid ~= true or State.access[pedal.id] == true
end

function State.pedalCount()
	local count = 0
	for _, pedal in ipairs(State.PEDALS) do
		if State.pedalOn[pedal.id] == true and State.usable(pedal) then count += 1 end
	end
	return count
end

function State.valueAt(data, p)
	local v2 = data.min + (data.max - data.min) * p
	if data.cap and data.cap < v2 then v2 = data.cap end
	return v2
end
function State.pv(p)
	return State.valueAt(p, p.v)
end

State.pedalsDirty = true
State.pedalsSentAt = 0

State.hooks = {}
function State.hook(key, ...)
	local hook = State.hooks[key]
	if hook then return hook(...) end
end

State.onChanged = nil
function State.changed()
	local onChanged = State.onChanged
	if onChanged then onChanged() end
end

State.trials = {}
local function readAccess() -- 3 equivalent calls inferred from this helper
	local function read(attributeName)
		local attribute = State.player:GetAttribute(attributeName)
		local result = {}
		if type(attribute) == "string" then
			for k in attribute:gmatch("[%w_]+") do
				result[k] = true
			end
		end
		return result
	end
	State.access = read("VB_PedalAccess")
	State.trials = read("VB_PedalTrial")
end

readAccess() -- inferred equivalent call
State.player:GetAttributeChangedSignal("VB_PedalAccess"):Connect(function()
	readAccess() -- inferred equivalent call
	State.hook("access")
end)
State.player:GetAttributeChangedSignal("VB_PedalTrial"):Connect(function()
	readAccess() -- inferred equivalent call
	State.hook("access")
end)

return State