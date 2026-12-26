local VBPiano = {}
VBPiano.TAG = "VB_Piano"
VBPiano.REMOTE = "VB_PianoEvent"
VBPiano.LAYOUT = "1!2@34$5%6^78*9(0qQwWeErtTyYuiIoOpPasSdDfgGhHjJklLzZxcCvVbBnm"
VBPiano.FIRST_KEY = 36
VBPiano.LAST_KEY = 96
VBPiano.LOWEST = 21
VBPiano.HIGHEST = 108
VBPiano.TRANSPOSE_MIN = -12
VBPiano.TRANSPOSE_MAX = 12
VBPiano.VOLUME_STEPS = 10
VBPiano.VOLUME_MAX = 1.5
VBPiano.MAX_EVENTS_PER_SEC = 90
VBPiano.HEAR_NEAR = 12
VBPiano.HEAR_FAR = 40
VBPiano.MAX_VOICES = 48
VBPiano.NOTE_MAX_SECONDS = 6
VBPiano.SETS = {
	basic = {
		[36] = 92045143420319, [39] = 74389683195933, [42] = 103708338192677, [45] = 110651736522111,
		[48] = 111746575504187, [51] = 86428024778755, [54] = 96477866133053, [57] = 127926970673226,
		[60] = 106334276494219, [63] = 84510903987231, [66] = 110771136325246, [69] = 107057193049338,
		[72] = 83519289723983, [75] = 112318635494577, [78] = 136919844701523, [81] = 109020423943824,
		[84] = 111644864462229, [87] = 108631517248031, [90] = 116959285456348, [93] = 112586284170468,
		[96] = 83429462903327,
	},
	honkytonk = {
		[36] = 133170199332614, [39] = 72501075037997, [42] = 113326689160864, [45] = 119317166780977,
		[48] = 102538301815599, [51] = 126766131889475, [54] = 120995776034089, [57] = 129925048659696,
		[60] = 95288942725065, [63] = 111980114343604, [66] = 72214264221417, [69] = 96378552218161,
		[72] = 118061924396905, [75] = 134992838096812, [78] = 109290447590112, [81] = 88894826580496,
		[84] = 128604647641401, [87] = 82542460756107, [90] = 79632660923918, [93] = 75039416227363,
		[96] = 109043420843126,
	},

	upright = {
		[23] = 137817460083648,
		[31] = 133707434933019,
		[36] = 111101247339789,
		[43] = 96917888625364,
		[48] = 123548276062963,
		[55] = 114069023089047,
		[60] = 102185864422111,
		[67] = 140600122913865,
		[72] = 110262824359839,
		[79] = 80231136699563,
		[84] = 94520686185434,
		[91] = 82434798081118,
		[96] = 101571266575416,
		[103] = 85527615862930,
	},
	cp80 = {
		[27] = 93918484502726,
		[35] = 105689340473392,
		[42] = 134746980410864,
		[46] = 107519983623130,
		[53] = 82741613659753,
		[57] = 80994179390591,
		[60] = 80947857957961,
		[65] = 94687241848117,
		[68] = 108815879705558,
		[72] = 110908209350052,
		[76] = 103866339362220,
		[80] = 137270587461351,
		[85] = 126282124121934,
		[88] = 107829015424845,
		[95] = 116839218876036,
		[97] = 95650259912328,
		[102] = 77314052794002,
		[107] = 87602544710208,
	},
	strings = {
		[28] = 92162670993524,
		[32] = 92946040955786,
		[36] = 115819927692415,
		[40] = 115896870432783,
		[44] = 111596979965423,
		[48] = 107861215548763,
		[52] = 136592120060290,
		[56] = 99882975913500,
		[60] = 104312529476735,
		[64] = 130027641879750,
		[68] = 89407970165800,
		[72] = 94594317035272,
		[76] = 135306658008006,
		[80] = 135068407325019,
		[84] = 80647129151713,
	},
	rhodes = {
		[29] = 85975038414179, [35] = 117184950476610, [40] = 84214949046409, [45] = 101203548483676, [50] = 79002278894658,
		[55] = 77279015870485, [59] = 137171558595510, [62] = 105007205003176, [65] = 94428939588508, [71] = 93852814354701,
		[76] = 89754277079752, [81] = 96025454071932, [86] = 89768608910787, [91] = 117490960644041, [96] = 117464518284579,
	},
}

VBPiano.SETS.salamander = {
	layers = { 0.24, 0.49, 0.74, 1 },

	noteGain = {
		[21] = 0.94, [24] = 1.03, [27] = 0.94, [30] = 0.94, [33] = 1.06, [36] = 1.01, [39] = 0.98, [42] = 0.9, [45] = 0.92, [48] = 0.96,
		[51] = 0.92, [54] = 1.27, [57] = 1.48, [60] = 0.98, [63] = 1.11, [66] = 0.87, [69] = 1.24, [72] = 1.66, [75] = 1.16, [78] = 1.04,
		[81] = 1.43, [84] = 1.47, [87] = 1.48, [90] = 1.64, [93] = 1.75, [96] = 1.69, [99] = 2.45, [102] = 2.34, [105] = 1.83, [108] = 2.82,
	}, notes = {
		[21] = { 99076899264222, 125071224697171, 92357243026453, 131850165633886 },
		[24] = { 107520128845619, 119446538737908, 137981748978962, 139229326296822 },
		[27] = { 101651329010297, 93925686619657, 122611961342383, 114735050241836 },
		[30] = { 111495663091289, 77734751162371, 131022884174132, 138509769437133 },
		[33] = { 130612910756532, 121942197472152, 119316045389945, 75310162213773 },
		[36] = { 91926435704405, 124858121662630, 107098422978229, 108447370747722 },
		[39] = { 90790251872298, 74402790365632, 135905811695743, 87825468961781 },
		[42] = { 119481996946950, 107730283048373, 125618244609641, 74308821308474 },
		[45] = { 95366309479594, 98416004127971, 139990137433254, 139849905702975 },
		[48] = { 111357611533197, 95428944202737, 121908896806653, 110334284099201 },
		[51] = { 102102566246416, 77480277297390, 89340532956190, 107097573580731 },
		[54] = { 126482030757198, 127866561463967, 104256185701810, 120414489241857 },
		[57] = { 132201033738206, 100609307820583, 76235711659041, 140460360605414 },
		[60] = { 122397020707386, 124498982958596, 138335411659146, 102011628863677 },
		[63] = { 115476333540228, 100446328226490, 137574646134832, 112322273246792 },
		[66] = { 92588747009351, 124237228496461, 111294053307131, 140161961576370 },
		[69] = { 85323891777380, 131702743751569, 89194126117700, 115026710625446 },
		[72] = { 130105635944111, 109231979176040, 130992674141611, 103702165092793 },
		[75] = { 139689866960275, 107969745702191, 128556178632850, 86779614866918 },
		[78] = { 112305275977132, 125213514659896, 77392691136233, 84231005245323 },
		[81] = { 90783788947451, 73287004389745, 100652975620301, 118698738843243 },
		[84] = { 73416670827839, 114653878870048, 128576537592922, 87080343768773 },
		[87] = { 98655480210116, 133301176320881, 116397017298004, 77775359033340 },
		[90] = { 82331337667079, 76952283632051, 86340053628514, 74741136959899 },
		[93] = { 123799189915194, 104215925014196, 107758777780509, 128036333204039 },
		[96] = { 90852316873699, 117443475883365, 126905073424474, 88521675792007 },
		[99] = { 138368673653784, 118383444457737, 128866026935962, 136374576867002 },
		[102] = { 98078965494818, 107205406358853, 133042021910406, 101875363086782 },
		[105] = { 107425962935389, 94660013199736, 107247619440227, 81521600801545 },
		[108] = { 93417717105827, 105946972118929, 84678432712371, 120851884349705 },
	},
}

VBPiano.SAMPLES = VBPiano.SETS.basic

VBPiano.TONES = {
	{
		id = "salamander", name = "Grand Piano", category = "Pianos", gain = 1.8, release = 0.4, samples = VBPiano.SETS.salamander,
		fx = {
			Reverb = { DecayTime = 1.4, WetLevel = -16, DryLevel = 0 },
		},
	}, {
		id = "basic", name = "Basic Piano", category = "Pianos", gain = 1, release = 0.35, samples = VBPiano.SETS.basic,
		fx = {
			Reverb = { DecayTime = 1.4, WetLevel = -16, DryLevel = 0 },
		},
	}, {
		id = "honky", name = "Honky-Tonk", category = "Pianos", gain = 0.85, release = 0.3, samples = VBPiano.SETS.honkytonk,
		fx = {
			Reverb = { DecayTime = 1.2, WetLevel = -18, DryLevel = 0 },
		},
	}, {
		id = "rhodes", name = "Rhodes", category = "Electric", gain = 1.3, release = 0.3, samples = VBPiano.SETS.rhodes,
		fx = {
			Chorus = { Depth = 0.12, Rate = 0.6, Mix = 0.35 },
			Reverb = { DecayTime = 1.2, WetLevel = -16, DryLevel = 0 },
		},
	}, {
		id = "upright", name = "Upright Piano", category = "Pianos", gain = 1.7, release = 0.35, samples = VBPiano.SETS.upright,
		noteGain = {
			[23] = 1.42,
			[31] = 1.04,
			[36] = 1.02,
			[43] = 0.92,
			[48] = 1.08,
			[55] = 0.93,
			[60] = 0.87,
			[67] = 1.64,
			[72] = 1.82,
			[79] = 2.17,
			[84] = 1.75,
			[91] = 1.54,
			[96] = 2.23,
			[103] = 2.82,
		},
		fx = {
			Reverb = { DecayTime = 1.2, WetLevel = -18, DryLevel = 0 },
		},
	}, {
		id = "cp80", name = "Electric Grand", category = "Electric", gain = 1.75, release = 0.3, samples = VBPiano.SETS.cp80,
		noteGain = {
			[27] = 0.92,
			[35] = 0.98,
			[42] = 0.94,
			[46] = 0.99,
			[53] = 1.11,
			[57] = 1.08,
			[60] = 1.08,
			[65] = 1.14,
			[68] = 1.22,
			[72] = 1.49,
			[76] = 1.43,
			[80] = 1.45,
			[85] = 1.69,
			[88] = 1.67,
			[95] = 1.37,
			[97] = 1.64,
			[102] = 2.09,
			[107] = 1.9,
		},
		fx = {
			Chorus = { Depth = 0.08, Rate = 0.5, Mix = 0.25 },
			Reverb = { DecayTime = 1.2, WetLevel = -16, DryLevel = 0 },
		},
	}, {
		id = "strings", name = "Strings", category = "Strings", gain = 1.4, release = 0.7, samples = VBPiano.SETS.strings,
		fx = { Reverb = { DecayTime = 2.2, WetLevel = -12, DryLevel = 0 } },
	},
}

VBPiano.KEYTAR_FIRST = 36
VBPiano.KEYTAR_LAST = 84
VBPiano.KEYTAR_TONES = {
	{
		id = "ax_lead",
		name = "Lead",
		category = "Keytar",
		gain = 2,
		release = 0.12,
		samples = {
			[36] = 119860109807786,
			[40] = 133035476172850,
			[44] = 128619536037680,
			[48] = 85284605407655,
			[52] = 135811081677839,
			[56] = 73958319896371,
			[60] = 95903055213454,
			[64] = 98908138603064,
			[68] = 95278037476235,
			[72] = 135737607913806,
			[76] = 87804822891006,
			[80] = 103639932175552,
			[84] = 115270466161382,
		},
	}, {
		id = "ax_poly",
		name = "Poly",
		category = "Keytar",
		gain = 2,
		release = 0.3,
		samples = {
			[36] = 114059890746020,
			[40] = 84643026772466,
			[44] = 88756429506816,
			[48] = 106926629082202,
			[52] = 78019506253627,
			[56] = 112495679616887,
			[60] = 114913377631306,
			[64] = 120987251058746,
			[68] = 82692534459161,
			[72] = 75190114600237,
			[76] = 121840146680349,
			[80] = 135721153964242,
			[84] = 83444190252908,
		},
	},
}
function VBPiano.isKeytar(instance): boolean
	return typeof(instance) == "Instance" and instance:GetAttribute("VB_Inst") == "keytar"
end
function VBPiano.tonesFor(p)
	return VBPiano.isKeytar(p) and VBPiano.KEYTAR_TONES or VBPiano.TONES
end
VBPiano.DEFAULT_TONE = "salamander"
VBPiano.GAIN = 0.675

VBPiano.TONE_NUMBER = {
	grand = 1,
	bright = 2,
	honky = 3,
	epiano = 4,
	musicbox = 5,
	synth = 6,
	dream = 7,
	basic = 8,
	square = 9,
	salamander = 10,
	rhodes = 11,
	upright = 12,
	cp80 = 13,
	strings = 14,
	ax_lead = 15,
	ax_poly = 16,
}
VBPiano.RETIRED = {
	grand = "salamander",
	bright = "basic",
	epiano = "rhodes",
	musicbox = "basic",
	dream = "basic",
	synth = "rhodes",
	square = "rhodes",
}
VBPiano.MAX_TONE_NUMBER = 0
local v = {}
for k, value in pairs(VBPiano.TONE_NUMBER) do
	v[value] = k
	VBPiano.MAX_TONE_NUMBER = math.max(VBPiano.MAX_TONE_NUMBER, value)
end

VBPiano.FX_STEPS = 20
VBPiano.FX = {
	{
		id = "Trem",
		name = "TREMOLO",
		knobs = {
			{ id = "Rate", name = "RATE", def = 8 },
			{ id = "Depth", name = "DEPTH", def = 10 },
		},
	}, {
		id = "Drive",
		name = "DRIVE",
		knobs = {
			{ id = "Gain", name = "GAIN", def = 6 },
		},
	}, {
		id = "Eq",
		name = "EQ",
		always = true,
		knobs = {
			{ id = "Bass", name = "BASS", def = 10, center = true },
			{ id = "Mid", name = "MID", def = 10, center = true }, {
				id = "Treble",
				name = "TREBLE",
				def = 10,
				center = true,
			},
		},
	}, {
		id = "Chorus",
		name = "CHORUS",
		knobs = {
			{ id = "Rate", name = "RATE", def = 6 },
			{ id = "Depth", name = "DEPTH", def = 8 },
			{ id = "Mix", name = "MIX", def = 10 },
		},
	}, {
		id = "Delay",
		name = "DELAY",
		knobs = {
			{ id = "Time", name = "TIME", def = 7 },
			{ id = "Feedback", name = "FDBK", def = 6 },
			{ id = "Mix", name = "MIX", def = 6 },
		},
	}, {
		id = "Reverb",
		name = "REVERB",
		knobs = {
			{ id = "Size", name = "SIZE", def = 8 },
			{ id = "Mix", name = "MIX", def = 8 },
		},
	},
}
VBPiano.FX_ATTR = {}
VBPiano.FX_DEFAULTS = {}
for _, v2 in ipairs(VBPiano.FX) do
	if not v2.always then
		v2.onAttr = "Fx" .. v2.id .. "On"
		VBPiano.FX_ATTR[v2.onAttr] = "bool"
		VBPiano.FX_DEFAULTS[v2.onAttr] = false
	end
	for _, knob in ipairs(v2.knobs) do
		knob.attr = "Fx" .. v2.id .. knob.id
		VBPiano.FX_ATTR[knob.attr] = "knob"
		VBPiano.FX_DEFAULTS[knob.attr] = knob.def
	end
end

function VBPiano.fxState(callback)
	local result = {}
	local v2 = {}
	for _, v3 in ipairs(VBPiano.FX) do
		local v4 = {}
		v4.on = v3.always or callback(v3.onAttr) == true
		v2[#v2 + 1] = v4.on and "1" or "0"
		for _, knob in ipairs(v3.knobs) do
			local v5 = tonumber(callback(knob.attr))
			if v5 == nil or v5 ~= v5 then v5 = knob.def end
			v5 = math.clamp(math.floor(v5 + 0.5), 0, VBPiano.FX_STEPS)
			v4[knob.id] = v5 / VBPiano.FX_STEPS
			v2[#v2 + 1] = string.char(v5 + 65)
		end
		result[v3.id] = v4
	end
	return result, table.concat(v2)
end

function VBPiano.fxEffects(p, data)
	local result = {}
	local v2 = { Chorus = 50, Reverb = 30 }
	for k, props in pairs(p.fx or {}) do
		result[k] = { props = props, prio = v2[k] or 45 }
	end
	if not data then return result end
	local trem = data.Trem
	local drive = data.Drive
	local eq = data.Eq
	local chorus = data.Chorus
	local delay = data.Delay
	local reverb = data.Reverb
	if trem.on and trem.Depth > 0 then
		result.Tremolo = {
			prio = 70,
			props = { Frequency = 1 + trem.Rate * 9, Depth = trem.Depth, Duty = 1 },
		}
	end
	if drive.on and drive.Gain > 0 then
		result.Distortion = {
			prio = 65,
			props = {
				Level = 0.05 + drive.Gain * 0.55,
			},
		}
	end
	if eq.Bass ~= 0.5 or eq.Mid ~= 0.5 or eq.Treble ~= 0.5 then
		result.Equalizer = {
			prio = 60,
			props = {
				LowGain = (eq.Bass - 0.5) * 24,
				MidGain = (eq.Mid - 0.5) * 24,
				HighGain = (eq.Treble - 0.5) * 24,
			},
		}
	end
	if chorus.on then
		result.Chorus = {
			prio = 50,
			props = {
				Rate = 0.2 + chorus.Rate * 4.8,
				Depth = chorus.Depth * 0.5,
				Mix = chorus.Mix * 0.9,
			},
		}
	end
	if delay.on and delay.Mix > 0 then
		result.Echo = {
			prio = 40,
			props = {
				Delay = 0.08 + delay.Time * 0.92,
				Feedback = delay.Feedback * 0.85,
				DryLevel = 0,
				WetLevel = -30 + delay.Mix * 28,
			},
		}
	end
	if reverb.on then
		result.Reverb = {
			prio = 30,
			props = {
				DecayTime = 0.4 + reverb.Size * 5.6,
				Density = 1,
				Diffusion = 1,
				DryLevel = 0,
				WetLevel = -24 + reverb.Mix * 22,
			},
		}
	end
	return result
end

function VBPiano.tone(key)
	key = VBPiano.RETIRED[key] or key
	for _, tone in ipairs(VBPiano.TONES) do
		if tone.id == key then return tone end
	end
	for _, keytarTone in ipairs(VBPiano.KEYTAR_TONES) do
		if keytarTone.id == key then return keytarTone end
	end
	return VBPiano.TONES[1]
end
function VBPiano.toneNumber(value)
	return VBPiano.TONE_NUMBER[VBPiano.tone(value).id] or VBPiano.TONE_NUMBER[VBPiano.DEFAULT_TONE]
end
function VBPiano.toneFromNumber(key)
	return VBPiano.tone(v[key] or VBPiano.DEFAULT_TONE).id
end

VBPiano.LAYER_MAX_BOOST = 1.5
local function layered(samples): boolean -- 3 equivalent calls inferred from this helper
	return type(samples.layers) == "table"
end

function VBPiano.sampleIds(p)
	local samples = p and p.samples or VBPiano.SAMPLES
	local ids = {}
	if layered(samples) then -- inferred equivalent call
		for _, list in pairs(samples.notes) do
			for _, item in ipairs(list) do
				if item ~= 0 then ids[#ids + 1] = item end
			end
		end
	else
		for _, sample in pairs(samples) do
			if sample and sample ~= 0 then ids[#ids + 1] = sample end
		end
	end

	return ids
end

function VBPiano.sample(total, key, y)
	local samples = key and key.samples or VBPiano.SAMPLES
	total += key and key.shift or 0
	y = math.clamp(tonumber(y) or 1, 0, 1)
	local notes = layered(samples) and samples.notes or samples -- inferred equivalent call
	local v2, lastValue
	for k, note in pairs(notes) do
		if type(note) == "table" and note[1] and note[1] ~= 0 or type(note) == "number" and note ~= 0 then
			local v3 = math.abs(k - total)
			if not lastValue or v3 < lastValue or v3 == lastValue and k < v2 then
				v2 = k
				lastValue = v3
			end
		end
	end
	if not v2 then
		return "rbxasset://sounds/electronicpingshort.wav", 2 ^ ((total - 60) / 12), nil, VBPiano.velGain(y)
	end
	local v3 = 2 ^ ((total - v2) / 12)
	if not layered(samples) then -- inferred equivalent call
		return
			"rbxassetid://" .. notes[v2],
			v3,
			v2,
			VBPiano.velGain(y) * (key and key.noteGain and key.noteGain[v2] or 1)
	end
	local v4 = 1
	local v5 = math.huge
	for i, layer in ipairs(samples.layers) do
		if notes[v2][i] and notes[v2][i] ~= 0 and math.abs(layer - y) < v5 then
			v4 = i
			v5 = math.abs(layer - y)
		end
	end
	local v6 = math.min(VBPiano.LAYER_MAX_BOOST, (y / samples.layers[v4]) ^ VBPiano.VEL_CURVE)
		* (samples.noteGain and samples.noteGain[v2] or 1)
	return "rbxassetid://" .. notes[v2][v4], v3, v2, v6
end

local v2 = { ["!"] = "1", ["@"] = "2", ["$"] = "4", ["%"] = "5", ["^"] = "6", ["*"] = "8", ["("] = "9" }
local v3 = {
	["0"] = "Zero",
	["1"] = "One",
	["2"] = "Two",
	["3"] = "Three",
	["4"] = "Four",
	["5"] = "Five",
	["6"] = "Six",
	["7"] = "Seven",
	["8"] = "Eight",
	["9"] = "Nine",
}
VBPiano.KEYMAP = {}
VBPiano.LABEL = {}
for i = 1, #VBPiano.LAYOUT do
	local v4 = VBPiano.LAYOUT:sub(i, i)
	local v5 = VBPiano.FIRST_KEY + i - 1
	local v6 = v4
	local v7 = false
	if v2[v4] then
		v6 = v2[v4]
		v7 = true
	elseif v4:match("%u") then
		v6 = v4:lower()
		v7 = true
	end
	local v8 = Enum.KeyCode[v3[v6] or v6:upper()]
	VBPiano.KEYMAP[v8] = VBPiano.KEYMAP[v8] or {}
	VBPiano.KEYMAP[v8][v7 and "shift" or "plain"] = v5
	VBPiano.LABEL[v5] = v4
end
assert(#VBPiano.LAYOUT == VBPiano.LAST_KEY - VBPiano.FIRST_KEY + 1, "VB_Piano: the layout must have 61 characters")

VBPiano.CTRL_LOW = "1234567890qwert"
VBPiano.CTRL_HIGH = "yuiopasdfghj"
VBPiano.VEL_KEYS = "1234567890qwertyuiopasdfghjklzxc"
VBPiano.VEL_CURVE = 1.7
VBPiano.CTRLMAP = {}
VBPiano.VELMAP = {}
local function kcOf(value) -- 3 equivalent calls inferred from this helper
	return Enum.KeyCode[v3[value] or value:upper()]
end
for i = 1, #VBPiano.CTRL_LOW do
	VBPiano.CTRLMAP[kcOf(VBPiano.CTRL_LOW:sub(i, i))] = 20 + i -- inferred equivalent call
end
for i = 1, #VBPiano.CTRL_HIGH do
	VBPiano.CTRLMAP[kcOf(VBPiano.CTRL_HIGH:sub(i, i))] = 96 + i -- inferred equivalent call
end
for i = 1, #VBPiano.VEL_KEYS do
	VBPiano.VELMAP[kcOf(VBPiano.VEL_KEYS:sub(i, i))] = math.min(1, (4 * (i - 1) + 4) / 128) -- inferred equivalent call
end

function VBPiano.velGain(p)
	return math.clamp(tonumber(p) or 1, 0, 1) ^ VBPiano.VEL_CURVE
end

function VBPiano.isKey(value): boolean
	return type(value) == "number" and value % 1 == 0 and VBPiano.LOWEST <= value and value <= VBPiano.HIGHEST
end

local v4 = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }
function VBPiano.noteName(p)
	return v4[p % 12 + 1] .. math.floor(p / 12) - 1
end
function VBPiano.isBlack(p): boolean
	local v5 = p % 12
	return v5 == 1 or v5 == 3 or v5 == 6 or v5 == 8 or v5 == 10
end

return VBPiano