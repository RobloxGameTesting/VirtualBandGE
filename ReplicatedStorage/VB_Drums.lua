local KeyCode = Enum.KeyCode
local VBDrums = {}
VBDrums.REMOTE_NAME = "VB_Drum"
VBDrums.REMOTE_DELAY = 0.08
VBDrums.VOLUME = 1.08
VBDrums.MAX_HITS_PER_SEC = 60
VBDrums.BURST_HITS = 24
VBDrums.POOL_DEFAULT = 4
VBDrums.POOL_MAX = 10
VBDrums.HEAR_NEAR = 12
VBDrums.HEAR_FAR = 40
VBDrums.OWN_NEAR = 16
VBDrums.OWN_FAR = 60
VBDrums.LIMITER = {
	Threshold = -9.5,
	Ratio = 40,
	Attack = 0.01,
	Release = 0.1,
	GainMakeup = 0,
}
VBDrums.VEL_NORMAL = 90
VBDrums.VEL_GHOST = 35
VBDrums.VEL_ACCENT = 127
VBDrums.VEL_KEYS = "1234567890qwertyuiopasdfghjklzxc"
VBDrums.VEL_CURVE = 1.5
VBDrums.VEL_MAX_BOOST = 1.4
VBDrums.VEL_TAP_EDGE = 45

function VBDrums.vel(p)
	p = tonumber(p)
	if not p or p ~= p then return VBDrums.VEL_NORMAL end
	return math.clamp(math.floor(p + 0.5), 1, 127)
end
function VBDrums.velGain(p): number
	return math.min(VBDrums.VEL_MAX_BOOST, (VBDrums.vel(p) / VBDrums.VEL_NORMAL) ^ VBDrums.VEL_CURVE)
end

function VBDrums.velTone(p)
	local v = VBDrums.vel(p) / VBDrums.VEL_NORMAL
	if v < 1 then return -12 * (1 - v), 0.35 + 0.65 * v end
	return math.min(3, 3 * (v - 1) / (127 / VBDrums.VEL_NORMAL - 1)), 1
end

VBDrums.PADS = {
	{
		id = "Kick",
		part = "Kick",
		sample = 132206946406745,
		keys = { KeyCode.B, KeyCode.N },
		volume = 1.6,
		max = 1.5,
		pool = 8,
		maxPool = 24,
	}, {
		id = "Snare",
		part = "Snare",
		sample = 103773272336118,
		keys = { KeyCode.C, KeyCode.V },
		volume = 1.5,
		max = 1.5,
		pool = 8,
		maxPool = 24,
	}, {
		id = "SnareSide",
		part = "Snare",
		sample = 106127155741993,
		keys = { KeyCode.S },
		volume = 1,
		max = 1,
		pool = 4,
		maxPool = 14,
	}, {
		id = "Tom1",
		part = "Tom1",
		sample = 73929886182134,
		keys = { KeyCode.D, KeyCode.F },
		volume = 1,
		max = 2,
		pool = 6,
		maxPool = 20,
	}, {
		id = "Tom2",
		part = "Tom2",
		sample = 100742337728046,
		keys = { KeyCode.G, KeyCode.H },
		volume = 1,
		max = 2,
		pool = 6,
		maxPool = 20,
	}, {
		id = "Tom3",
		part = "Tom3",
		sample = 125811503628208,
		keys = { KeyCode.J, KeyCode.K },
		volume = 1,
		max = 2.5,
		pool = 6,
		maxPool = 20,
	}, {
		id = "HiHatClosed",
		part = "HiHat",
		sample = 84123294249346,
		keys = { KeyCode.X, KeyCode.M },
		volume = 0.28,
		max = 0.6,
		pool = 10,
		maxPool = 24,
		cuts = { "HiHatOpen" },
	}, {
		id = "HiHatOpen",
		part = "HiHat",
		sample = 114952647693644,
		keys = { KeyCode.Z, KeyCode.Comma },
		volume = 0.28,
		max = 2,
		pool = 5,
		maxPool = 12,
		cymbal = true,
	}, {
		id = "CrashLeft",
		part = "CrashLeft",
		sample = 92742286677089,
		keys = { KeyCode.E },
		volume = 0.75,
		max = 5,
		cymbal = true,
	}, {
		id = "CrashRight",
		part = "CrashRight",
		sample = 117044245921955,
		keys = { KeyCode.R },
		volume = 0.75,
		max = 5,
		cymbal = true,
	}, {
		id = "China",
		part = "China",
		sample = 126866855316170,
		keys = { KeyCode.O },
		volume = 0.75,
		max = 4,
		cymbal = true,
	}, {
		id = "Splash",
		part = "Splash",
		sample = 133953225059043,
		keys = { KeyCode.W },
		volume = 0.7,
		max = 2.5,
		cymbal = true,
	}, {
		id = "Ride",
		part = "Ride",
		sample = 100190763747484,
		keys = { KeyCode.U },
		volume = 0.75,
		max = 4,
		cymbal = true,
	}, {
		id = "RideBell",
		part = "Ride",
		sample = 89556846347093,
		keys = { KeyCode.I },
		volume = 0.8,
		max = 3,
		cymbal = true,
	}, {
		id = "Cowbell",
		part = "Cowbell",
		sample = 107565886185454,
		keys = { KeyCode.A },
		volume = 0.8,
		max = 1.5,
		pool = 4,
		maxPool = 14,
	},
}

VBDrums.CYMBAL_TRIM_DB = 1.5
VBDrums.CYMBAL_IDS = { CrashLeft = true, CrashRight = true, China = true, Splash = true, Ride = true, RideBell = true }
if not VBDrums.cymbalTrimApplied then
	VBDrums.cymbalTrimApplied = true
	local v = 10 ^ (-VBDrums.CYMBAL_TRIM_DB / 20)
	for _, pad in ipairs(VBDrums.PADS) do
		if VBDrums.CYMBAL_IDS[pad.id] then pad.volume = math.clamp(pad.volume * v, 0, 10) end
	end
end

local v = {
	SnareSide = 129397328842232,
	HiHatOpen = 115188787250052,
	CrashLeft = 85152531077930,
	CrashRight = 114111468790744,
	China = 92842798011417,
	Splash = 115396562460555,
	Ride = 85483603707084,
	RideBell = 114941801158180,
	Cowbell = 107608925985707,
}

local v2 = { Tom1 = 102680065003512, Tom2 = 108820771520358, Tom3 = 113741514530269, HiHatClosed = 85220221215738 }
local v3 = { Tom1 = 80571903899812, Tom2 = 132921338681193, Tom3 = 92397490824693, HiHatClosed = 103506050302262 }
local function kitSamples(kick, snare, items)
	local result = { Kick = kick, Snare = snare }
	for k, v4 in pairs(v) do
		result[k] = v4
	end
	for k, item in pairs(items) do
		result[k] = item
	end
	return result
end

VBDrums.KITS = {
	Basic = { name = "Basic" },
	Powerkit = {
		name = "Power Kit",
		samples = kitSamples(138013275917308, 82571457042230, v2),
	},
	Power2 = {
		name = "Power Kit 2",
		samples = kitSamples(99520366936072, 133968539358507, v2),
	},
	Jazz = {
		name = "Jazz",
		samples = kitSamples(123661979606814, 73737839217909, v3),
	},
	Brush = {
		name = "Brush",
		samples = kitSamples(73958533651065, 138768775682932, v3),
	},
}
VBDrums.KIT_ORDER = { "Basic", "Powerkit", "Power2", "Jazz", "Brush" }

VBDrums.KITS.StudioPercussion = {
	name = "Studio Percussion",
	samples = {
		Kick = 81568570778091,
		Snare = 95054625658558,
		Tom1 = 113217208341947,
		Tom3 = 97364708995687,
		HiHatClosed = 119358420336763,
		HiHatOpen = 87563780285607,
		CrashLeft = 136018655360375,
		CrashRight = 110322205832773,
		Cowbell = 136293939641690,
	},
}
VBDrums.KIT_ORDER[#VBDrums.KIT_ORDER + 1] = "StudioPercussion"

VBDrums.KITS.Whippy = {
	name = "Whippy Kit",
	samples = {
		Kick = 71911341125773, Snare = 130112662468552,
		SnareSide = v.SnareSide, Tom1 = 106577053374857, Tom2 = 119293293605919, Tom3 = 105239003915483, HiHatClosed = 109547343123470, HiHatOpen = 115223454463912,
		CrashLeft = 106703731849284, CrashRight = 114527202154806, China = 104436442711726,

		Splash = v.Splash, Ride = 108572880846246,
		RideBell = v.RideBell, Cowbell = v.Cowbell,
	}, gain = { Kick = 1.45, Snare = 1.4, Tom1 = 1.1, Ride = 2 },
}
VBDrums.KIT_ORDER[#VBDrums.KIT_ORDER + 1] = "Whippy"

function VBDrums.sampleFor(key, key2)
	local pad = VBDrums.PADS[key2]
	local kit = VBDrums.KITS[VBDrums.KIT_ORDER[key] or ""]
	return kit and kit.samples and kit.samples[pad.id] or pad.sample
end

function VBDrums.gainFor(key, key2)
	local kit = VBDrums.KITS[VBDrums.KIT_ORDER[key] or ""]
	return kit and kit.gain and kit.gain[VBDrums.PADS[key2].id] or 1
end

local function pattern(id, name, items)
	local hits = {}
	for k, list in pairs(items) do
		for _, item in ipairs(list) do
			hits[#hits + 1] = { item, k }
		end
	end
	table.sort(hits, function(a, b): boolean return a[1] < b[1] end)
	return { id = id, name = name, hits = hits }
end
local function longPattern(id, name, p, concertGroove)
	local v4 = {}
	concertGroove(function(key, p2, p3)
		local v5 = v4[key]
		if not v5 then
			v5 = {}
			v4[key] = v5
		end
		v5[#v5 + 1] = (p2 - 1) * 16 + p3
	end)
	local v5 = pattern(id, name, v4)
	v5.steps = p * 16
	return v5
end

local function concertGroove(callback)
	local v4 = { [1] = "CrashLeft", [9] = "CrashRight", [13] = "Splash" }

	local v5 = {
		[4] = { from = 12, { "Snare", 12 }, { "Snare", 13 }, { "Snare", 14 }, { "Snare", 15 } },
		[8] = {
			from = 8,
			{ "Kick", 8 },
			{ "Snare", 8 },
			{ "Snare", 9 },
			{ "Tom1", 10 },
			{ "Tom1", 11 },
			{ "Kick", 12 },
			{ "Tom2", 12 },
			{ "Tom2", 13 },
			{ "Tom3", 14 },
			{ "Tom3", 15 },
		},
		[12] = { from = 12, { "Kick", 12 }, { "Snare", 12 }, { "Snare", 13 }, { "Tom1", 14 }, { "Tom2", 15 } },
		[16] = {
			from = 8,
			{ "Kick", 8 },
			{ "Snare", 8 },
			{ "Snare", 9 },
			{ "Snare", 10 },
			{ "Snare", 11 },
			{ "Tom1", 12 },
			{ "Tom1", 13 },
			{ "Tom2", 14 },
			{ "Kick", 15 },
			{ "Tom3", 15 },
		},
	}
	local v6 = {
		[false] = {
			[false] = { 0, 8, 10 },
			[true] = { 0, 6, 8, 10 },
		},
		[true] = { [false] = { 0, 6, 8, 10 }, [true] = { 0, 3, 8, 10, 14 } },
	}

	for i = 1, 16 do
		local v7 = v5[i]
		local from = v7 and v7.from or 16
		local v8 = i % 2 == 0

		for j = 0, 14, 2 do
			if j < from then
				if j == 0 and v4[i] then
					callback(v4[i], i, 0)
				elseif j == 14 and v8 then
					callback("HiHatOpen", i, j)
				else
					callback("HiHatClosed", i, j)
				end
			end
		end
		for _, v9 in ipairs({ 4, 12 }) do
			if v9 < from then callback("Snare", i, v9) end
		end
		if i == 6 or i == 14 then callback("Snare", i, 15) end

		for _, v9 in ipairs(v6[i > 8][v8]) do
			if v9 < from then callback("Kick", i, v9) end
		end
		if v7 then
			for _, v9 in ipairs(v7) do
				callback(v9[1], i, v9[2])
			end
		end
	end
end

VBDrums.PATTERNS = {
	pattern("BasicRock", "Basic Rock", {
		Kick = { 0, 8 },
		Snare = { 4, 12 },
		HiHatClosed = { 0, 2, 4, 6, 8, 10, 12, 14 },
	}),
	pattern("FourFloor", "Four on the Floor", {
		Kick = { 0, 4, 8, 12 },
		Snare = { 4, 12 },
		HiHatClosed = { 0, 4, 8, 12 },
		HiHatOpen = { 2, 6, 10, 14 },
	}),
	pattern("HalfTime", "Half-time", { Kick = { 0, 10 }, Snare = { 8 }, HiHatClosed = { 0, 2, 4, 6, 8, 10, 12, 14 } }),
	pattern("Funk", "Funk", {
		Kick = { 0, 6, 10 },
		Snare = { 4, 12 },
		HiHatClosed = {
			0,
			1,
			2,
			3,
			4,
			5,
			6,
			7,
			8,
			9,
			10,
			11,
			12,
			13,
			14,
			15,
		},
	}),
	longPattern("ConcertGroove", "Concert Groove (16 bars)", 16, concertGroove),
}
VBDrums.PATTERN_BY_ID = {}
for _, pattern2 in ipairs(VBDrums.PATTERNS) do
	VBDrums.PATTERN_BY_ID[pattern2.id] = pattern2
end
VBDrums.DEFAULT_BPM = 100
VBDrums.MIN_BPM = 40
VBDrums.MAX_BPM = 240

VBDrums.RESERVED = {
	Backspace = true,
	Space = true,
	Escape = true,
	Unknown = true,
	Return = true,
	Tab = true,
	Slash = true,
}

function VBDrums.keyFromName(value)
	if type(value) ~= "string" or VBDrums.RESERVED[value] then return nil end
	local success, result = pcall(function() return Enum.KeyCode[value] end)
	if success and typeof(result) == "EnumItem" then return result end
	return nil
end

VBDrums.MAX_PADS = 24
VBDrums.PHONE_BASE_PADS = 16
VBDrums.MAX_LAYOUT_PADS = 40

VBDrums.INDEX = {}
for i, pad in ipairs(VBDrums.PADS) do
	VBDrums.INDEX[pad.id] = i
end

return VBDrums