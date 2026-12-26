local VBSax = {}

VBSax.REMOTE = "VB_SaxEvent"

VBSax.TOOL_NAME = "Saxophone"
VBSax.MAX_EVENTS_PER_SEC = 40
VBSax.HEAR_NEAR = 21
VBSax.HEAR_FAR = 28
VBSax.OWN_NEAR = 22.4
VBSax.OWN_FAR = 84
VBSax.SAMPLE_LEN = 4.5

VBSax.VOICES = {
	{
		id = "alto", label = "ALTO", low = 49, high = 81,

		samples = {
			[49] = 89215952655680, [52] = 82103237771988, [55] = 110441654258816, [58] = 95013534165893,
			[61] = 135185766657300, [64] = 138645006922749, [67] = 118674686008117, [70] = 133600381619115,
			[73] = 114308171725164, [76] = 130567719436526, [79] = 95918014594979, [81] = 125378789677983,
		},
	}, {
		id = "tenor", label = "TENOR", low = 44, high = 76,

		samples = {
			[44] = 86848289368321, [47] = 73206191322041, [50] = 117920757736647, [53] = 129528361871947,
			[56] = 99340695413523, [59] = 115394626578994, [62] = 102047617756358, [65] = 137512037579070,
			[68] = 116092596039875, [71] = 76989983263579, [74] = 98117263400604, [76] = 123356760765528,
		},
	},
}
VBSax.VOICE_BY_ID = {}
for i, voice in ipairs(VBSax.VOICES) do
	VBSax.VOICE_BY_ID[voice.id] = voice
	voice.index = i
	voice.inst = "sax"
	voice.gain = 1
end

VBSax.BY_INST = { sax = VBSax.VOICES }

local VB_Orchestra = require(script.Parent:WaitForChild("VB_Orchestra"))
local v = { normal = "NORMAL", soft = "SOFT", pizz = "PLUCKED" }
for _, instrument in ipairs(VB_Orchestra.INSTRUMENTS) do
	local v2 = {}
	for _, v3 in ipairs({
		"normal",
		"soft",
		"pizz",
	}) do
		local set = instrument.sets[v3]
		if set then
			local isPizz = v3 == "pizz"
				or instrument.id == "violin"
				or instrument.id == "cello"
				or instrument.id == "flute" and v3 == "normal"
			local v4 = {
				id = instrument.id .. "_" .. v3, label = v[v3], low = set.low, high = set.high, samples = set.samples, inst = instrument.id, gain = instrument.gain,
				index = #v2 + 1, once = v3 == "pizz", loopAt = VB_Orchestra.LOOP_AT, loopTo = VB_Orchestra.LOOP_TO, loopFade = VB_Orchestra.LOOP_FADE,
				autoVib = if isPizz then 0 else 6,
			}
			v2[#v2 + 1] = v4
			VBSax.VOICE_BY_ID[v4.id] = v4
		end
	end
	VBSax.BY_INST[instrument.id] = v2
end

function VBSax.fold(p, total)
	while total < p.low do
		total += 12
	end
	while p.high < total do
		total -= 12
	end
	return total
end

function VBSax.sample(p, p2)
	local v2, lastValue
	for k in pairs(p.samples) do
		local v3 = math.abs(k - p2)
		if not lastValue or v3 < lastValue or v3 == lastValue and k < v2 then
			v2 = k
			lastValue = v3
		end
	end
	return "rbxassetid://" .. p.samples[v2], 2 ^ ((p2 - v2) / 12)
end

VBSax.FEEL = {
	ATTACK = 0.025,
	LEGATO_FADE = 0.06,
	LEGATO_SKIP = 0.07,
	RELEASE = 0.12,
	LOOP_AT = 3.7,
	LOOP_TO = 1.3,
	LOOP_FADE = 0.35,
	AUTO_VIB_AFTER = 0.55,
	AUTO_VIB_CENTS = 9,
	VIB_CENTS = 28,
	VIB_HZ = 5.4,
	BEND_UP = 3,
	BEND_DOWN = 0,
	BEND_RATE = 14,
	BEND_TIME = 0.18,
	GAIN = 0.85,
	VOLUME_STEPS = 10,
	VOLUME_MAX = 1.5,
}

VBSax.TRANSPOSE_MIN = -12
VBSax.TRANSPOSE_MAX = 12

VBSax.ROW_SIZES = { 9, 10, 10 }
VBSax.ROWS_KEYS = {
	"Z", "X", "C", "V", "B", "N", "M", "Comma", "Period",
	"A", "S", "D", "F", "G", "H", "J", "K", "L", "Semicolon",
	"Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P",
}
local v2 = {
	Zero = "0",
	One = "1",
	Two = "2",
	Three = "3",
	Four = "4",
	Five = "5",
	Six = "6",
	Seven = "7",
	Eight = "8",
	Nine = "9",
	Semicolon = ";",
	Quote = "'",
	Comma = ",",
	Period = ".",
	Minus = "-",
	Equals = "=",
	LeftBracket = "[",
	RightBracket = "]",
}

VBSax.ROWS_ALLOWED = {}
for i = 65, 90 do
	VBSax.ROWS_ALLOWED[string.char(i)] = true
end
for k in pairs(v2) do
	VBSax.ROWS_ALLOWED[k] = true
end
function VBSax.keyLabel(key)
	return v2[key] or key
end

function VBSax.rowsKeys(list)
	if type(list) ~= "table" or #list ~= #VBSax.ROWS_KEYS then return nil end
	local result = {}
	local set = {}
	for i = 1, #VBSax.ROWS_KEYS do
		local item = list[i]
		if type(item) ~= "string" or not VBSax.ROWS_ALLOWED[item] or set[item] then return nil end
		set[item] = true
		result[i] = item
	end
	return result
end

function VBSax.rowsRebind(p, key, key2)
	local clone = table.clone(p)
	if not (VBSax.ROWS_ALLOWED[key2] and clone[key]) then return clone end
	local index = table.find(clone, key2)
	if index then clone[index] = clone[key] end
	clone[key] = key2
	return clone
end

return VBSax