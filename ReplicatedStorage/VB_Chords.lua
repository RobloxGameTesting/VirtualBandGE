local VBChords = {}

VBChords.ROOT_NAMES = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }

VBChords.TYPES = {
	{
		id = "maj",
		label = "Major",
		suffix = "",
		iv = { 0, 4, 7 },
	}, {
		id = "min",
		label = "Minor",
		suffix = "m",
		iv = { 0, 3, 7 },
	}, {
		id = "dom7",
		label = "Dominant 7",
		suffix = "7",
		iv = { 0, 4, 7, 10 },
		opt5 = true,
	}, {
		id = "maj7",
		label = "Major 7",
		suffix = "maj7",
		iv = { 0, 4, 7, 11 },
		opt5 = true,
	}, {
		id = "min7",
		label = "Minor 7",
		suffix = "m7",
		iv = { 0, 3, 7, 10 },
		opt5 = true,
	}, {
		id = "sus2",
		label = "Sus2",
		suffix = "sus2",
		iv = { 0, 2, 7 },
	}, {
		id = "sus4",
		label = "Sus4",
		suffix = "sus4",
		iv = { 0, 5, 7 },
	}, {
		id = "dim",
		label = "Diminished",
		suffix = "dim",
		iv = { 0, 3, 6 },
	}, {
		id = "aug",
		label = "Augmented",
		suffix = "aug",
		iv = { 0, 4, 8 },
	}, {
		id = "6",
		label = "Major 6",
		suffix = "6",
		iv = { 0, 4, 7, 9 },
		opt5 = true,
	}, {
		id = "m6",
		label = "Minor 6",
		suffix = "m6",
		iv = { 0, 3, 7, 9 },
		opt5 = true,
	}, {
		id = "9",
		label = "Dominant 9",
		suffix = "9",
		iv = { 0, 4, 7, 10, 2 },
		opt5 = true,
	}, {
		id = "maj9",
		label = "Major 9",
		suffix = "maj9",
		iv = { 0, 4, 7, 11, 2 },
		opt5 = true,
	}, {
		id = "m9",
		label = "Minor 9",
		suffix = "m9",
		iv = { 0, 3, 7, 10, 2 },
		opt5 = true,
	}, {
		id = "7sus4",
		label = "7th Sus4",
		suffix = "7sus4",
		iv = { 0, 5, 7, 10 },
		opt5 = true,
	}, { id = "dim7", label = "Diminished 7", suffix = "dim7", iv = { 0, 3, 6, 9 } },
	{
		id = "m7b5",
		label = "Half-diminished",
		suffix = "m7b5",
		iv = { 0, 3, 6, 10 },
	}, {
		id = "aug7",
		label = "Augmented 7",
		suffix = "aug7",
		iv = { 0, 4, 8, 10 },
	}, {
		id = "add9",
		label = "Add 9",
		suffix = "add9",
		iv = { 0, 4, 7, 2 },
		opt5 = true,
	}, {
		id = "madd9",
		label = "Minor add 9",
		suffix = "m(add9)",
		iv = { 0, 3, 7, 2 },
		opt5 = true,
	}, { id = "pow", label = "Power chord", suffix = "5", iv = { 0, 7 }, minNotes = 3 },
}
local typesById = {}
for _, kind in ipairs(VBChords.TYPES) do
	typesById[kind.id] = kind
end

VBChords.SLOT_COUNT = 12
VBChords.BASS_STYLES = { "root", "rootfifth", "full" }
VBChords.BASS_STYLE_LABEL = { root = "Root Notes", rootfifth = "Root + Fifth", full = "Full Chords" }
local v = { root = true, rootfifth = true, full = true }

VBChords.STANDARD = {
	guitar = { 40, 45, 50, 55, 59, 64 },
	bass = { 28, 33, 38, 43 },
}

local function clamp(value, low, high) -- 7 equivalent calls inferred from this helper
	if value < low then
		return low
	elseif high < value then
		return high
	end
	return value
end
VBChords.clamp = clamp

local function copyArray(list) -- 3 equivalent calls inferred from this helper
	local result = {}
	for i = 1, #list do
		result[i] = list[i]
	end
	return result
end

function VBChords.typeInfo(key)
	return typesById[key]
end

function VBChords.isValidSlot(value, t, value2): boolean
	if type(value) ~= "number" or value % 1 ~= 0 or not (value >= 0) or not (value <= 11) or typesById[t] == nil then
		return false
	end
	if value2 ~= nil and (type(value2) ~= "number" or value2 % 1 ~= 0 or not (value2 >= 0 and value2 <= 11)) then
		return false
	end
	return true
end

function VBChords.name(p, key, p2)
	local v2 = typesById[key]
	local v3 = VBChords.ROOT_NAMES[p % 12 + 1] .. (v2 and v2.suffix or "")
	if p2 and p2 % 12 ~= p % 12 then v3 ..= "/" .. VBChords.ROOT_NAMES[p2 % 12 + 1] end
	return v3
end

function VBChords.longName(p, key, p2)
	local v2 = typesById[key]
	local v3 = VBChords.ROOT_NAMES[p % 12 + 1] .. " " .. (v2 and v2.label or "?")
	if p2 and p2 % 12 ~= p % 12 then v3 ..= " / " .. VBChords.ROOT_NAMES[p2 % 12 + 1] .. " bass" end
	return v3
end

function VBChords.noteName(p)
	return VBChords.ROOT_NAMES[p % 12 + 1] .. tostring(math.floor(p / 12) - 1)
end

local open = {
	[0] = { maj = { -1, 3, 2, 0, 1, 0 }, dom7 = { -1, 3, 2, 3, 1, 0 }, maj7 = { -1, 3, 2, 0, 0, 0 } },
	[2] = {
		maj = { -1, -1, 0, 2, 3, 2 }, min = { -1, -1, 0, 2, 3, 1 }, dom7 = { -1, -1, 0, 2, 1, 2 },
		maj7 = { -1, -1, 0, 2, 2, 2 }, sus2 = { -1, -1, 0, 2, 3, 0 }, sus4 = { -1, -1, 0, 2, 3, 3 },
	}, [7] = { maj = { 3, 2, 0, 0, 0, 3 }, dom7 = { 3, 2, 0, 0, 0, 1 }, maj7 = { 3, 2, 0, 0, 0, 2 } },
}

local v2 = {
	maj = { 0, 2, 2, 1, 0, 0 }, min = { 0, 2, 2, 0, 0, 0 }, dom7 = { 0, 2, 0, 1, 0, 0 }, maj7 = { 0, 2, 1, 1, 0, 0 },
	min7 = { 0, 2, 0, 0, 0, 0 }, sus2 = { 0, 2, 4, 4, 0, 0 }, sus4 = { 0, 2, 2, 2, 0, 0 },
	dim = { 0, 1, 2, 0, -1, -1 }, aug = { 0, 3, 2, 1, 1, 0 },
}
local v3 = {
	maj = { -1, 0, 2, 2, 2, 0 }, min = { -1, 0, 2, 2, 1, 0 }, dom7 = { -1, 0, 2, 0, 2, 0 }, maj7 = { -1, 0, 2, 1, 2, 0 },
	min7 = { -1, 0, 2, 0, 1, 0 }, sus2 = { -1, 0, 2, 2, 0, 0 }, sus4 = { -1, 0, 2, 2, 3, 0 },
	dim = { -1, 0, 1, 2, 1, -1 }, aug = { -1, 0, 3, 2, 2, 1 },
}
VBChords._LIBRARY = { OPEN = open, E_FORM = v2, A_FORM = v3 }

local function shifted(list, p)
	local result = {}
	for i = 1, #list do
		result[i] = if list[i] < 0 then -1 else list[i] + p
	end
	return result
end

local function toneSet(p, p2, bass) -- 1 equivalent call inferred from this helper
	local result = {}
	for _, v4 in ipairs(p2.iv) do
		result[(p + v4) % 12] = true
	end
	if bass then result[bass] = true end
	return result
end

local function requiredSet(p, p2, relaxed)
	local result = {}
	for i, v4 in ipairs(p2.iv) do
		if relaxed then
			if i <= 2 then result[(p + v4) % 12] = true end
		elseif not p2.opt5 or i ~= 3 then
			result[(p + v4) % 12] = true
		end
	end
	return result
end

local function evaluate(list, list2, p, p2, data): boolean
	local v4 = toneSet(p, p2, data.bass)
	local v5 = requiredSet(p, p2, data.relaxed)
	local result = toneSet(p, p2) -- inferred equivalent call

	local set = {}
	local v6
	local count = 0
	for i = 1, #list2 do
		local item = list[i]

		if not (item and item >= 0) then
			continue
		end

		if (data.maxFret or 12) < item then return false end
		local v7 = list2[i] + item
		if data.lo and v7 < data.lo or data.hi and data.hi < v7 then return false end
		local v8 = v7 % 12
		if not v4[v8] then return false end
		if v6 and data.bass and v8 == data.bass and not result[v8] then return false end
		set[v8] = true
		count += 1
		v6 = v6 or v7
	end

	if count < (data.minSounding or 3) then return false end
	if v6 % 12 ~= (data.bass or p) then return false end
	for k in pairs(v5) do
		if not set[k] then return false end
	end
	return true
end

local function cost(list, count)
	local v4
	local maxValue = 0
	local count2 = 0
	local count3 = 0
	local count4 = 0
	local v5, v6
	for i = 1, count do
		local item = list[i]
		if item >= 0 then
			v5 = v5 or i
			v6 = i
			if item > 0 then
				count2 += 1
				v4 = v4 and math.min(v4, item) or item
				maxValue = math.max(maxValue, item)
			end
		end
	end
	for i = 1, count do
		if list[i] < 0 then
			count3 += 1
			if v5 and v6 and v5 < i and i < v6 then count4 += 1 end
		end
	end

	local v7 = v4 and maxValue - v4 or 0
	return (v4 or 0) * 0.6 + count3 * 0.8 + count4 * 3 + count2 * 0.3 + math.max(0, v7 - 3) * 4
end

local function generate(value, p, list, data)
	local count = #list
	local v4 = toneSet(value, p, data.bass)
	local maxFret = data.maxFret or 12
	local v5 = {}
	for i = 1, count do
		local v6 = { -1 }
		for j = 0, maxFret do
			local v7 = list[i] + j
			if v4[v7 % 12] and not (data.lo and v7 < data.lo or data.hi and data.hi < v7) then
				v6[#v6 + 1] = j
			end
		end
		v5[i] = v6
	end
	local v6, v7
	local v8 = {}
	local function dfs(key, p2, p3, p4)
		if count < key then
			if evaluate(v8, list, value, p, data) then
				local v9 = cost(v8, count)
				if not v7 or v9 < v7 - 1e-9 then
					v6 = copyArray(v8) -- inferred equivalent call
					v7 = v9
				end
			end
			return
		end
		for _, value2 in ipairs(v5[key]) do
			local flag = true
			local v9 = p2
			local v10 = p3
			local v11 = p4
			if value2 >= 0 then
				if not p4 and (list[key] + value2) % 12 ~= (data.bass or value) then
					flag = false
				end
				v11 = true
				if value2 > 0 then
					v9 = v9 and math.min(v9, value2) or value2
					v10 = v10 and math.max(v10, value2) or value2
					if v10 - v9 > 3 then flag = false end
				end
			end
			if flag then
				v8[key] = value2
				dfs(key + 1, v9, v10, v11)
			end
		end
	end
	dfs(1, nil, nil, false)
	return v6
end

local v4 = {}

function VBChords.voicing(value, key, list, options)
	options = options or {}
	local v5 = typesById[key]
	if not v5 or type(value) ~= "number" or value % 1 ~= 0 or value < 0 or value > 11 then
		return nil
	end
	local count = #list
	local bass = options.bass
	if type(bass) ~= "number" or bass % 1 ~= 0 or bass < 0 or bass > 11 or bass == value then
		bass = nil
	end
	local v6 = table.concat(list, ",")
		.. "|"
		.. value
		.. key
		.. "|"
		.. tostring(options.instrument)
		.. "|"
		.. tostring(options.lo)
		.. "|"
		.. tostring(options.hi)
		.. "|"
		.. tostring(options.minSounding)
		.. "|"
		.. tostring(options.maxFret)
		.. "|"
		.. tostring(options.noLibrary)
		.. "|"
		.. tostring(bass)
	local v7 = v4[v6]
	if v7 ~= nil then return v7 or nil end

	local minSounding
	if options.minSounding then
		minSounding = { options.minSounding }
	elseif v5.minNotes then
		minSounding = { v5.minNotes, 2 }
	elseif options.instrument == "bass" or count < 5 then
		minSounding = { 3, 2 }
	else
		minSounding = { 4, 3, 2 }
	end

	local v8 = {}
	for _, minS in ipairs(minSounding) do
		v8[#v8 + 1] = { minS = minS, relaxed = false }
	end
	if options.instrument == "bass" or count < 5 then v8[#v8 + 1] = { minS = 2, relaxed = true } end

	local v9
	for _, v10 in ipairs(v8) do
		minSounding = v10.minS
		local v11 = {
			lo = options.lo,
			hi = options.hi,
			minSounding = minSounding,
			maxFret = options.maxFret,
			relaxed = v10.relaxed,
			bass = bass,
		}

		if count == 6 and not options.noLibrary then
			minSounding = {}
			local v12 = open[value] and open[value][key]
			if v12 then
				minSounding[#minSounding + 1] = {
					frets = copyArray(v12), -- inferred equivalent call
					extra = 0,
					source = "open",
				}
			end
			local v13 = v2[key]
			if v13 then
				local v14 = (value - 4) % 12
				minSounding[#minSounding + 1] = {
					frets = shifted(v13, v14),
					extra = if v14 > 0 then 2 else 0,
					source = v14 == 0 and "open" or "form",
				}
			end
			local v14 = v3[key]
			if v14 then
				local v15 = (value - 9) % 12
				minSounding[#minSounding + 1] = {
					frets = shifted(v14, v15),
					extra = if v15 > 0 then 2 else 0,
					source = v15 == 0 and "open" or "form",
				}
			end
			local v15, v16
			for _, v17 in ipairs(minSounding) do
				if evaluate(v17.frets, list, value, v5, v11) then
					local v18 = cost(v17.frets, count) + v17.extra
					if not v16 or v18 < v16 then
						v15 = v17
						v16 = v18
					end
				end
			end
			if v15 then v9 = { frets = v15.frets, source = v15.source } end
		end

		if not v9 then
			local frets = generate(value, v5, list, v11)
			if frets then v9 = { frets = frets, source = "generated" } end
		end
		if v9 then
			break
		end
	end
	v4[v6] = v9 or false
	return v9
end

function VBChords.notes(list, list2)
	local result = {}
	for i = 1, #list2 do
		local item = list[i]
		if item and item >= 0 then
			result[#result + 1] = { string = i, midi = list2[i] + item, fret = item }
		end
	end
	return result
end

function VBChords.stringFor(p, list, value)
	value = value or 12
	local v5, v6
	for i = 1, #list do
		local v7 = p - list[i]

		if not (v7 >= 0 and v7 <= value and (not v6 or v7 < v6)) then
			continue
		end

		v5 = i
		v6 = v7
	end
	return v5, v6
end

local v5 = {
	maj = 7, min = 7, dom7 = 7, maj7 = 7, min7 = 7, sus2 = 7, sus4 = 7, dim = 6, aug = 8,
	["6"] = 7, m6 = 7, ["9"] = 7, maj9 = 7, m9 = 7, ["7sus4"] = 7, dim7 = 6, m7b5 = 6, aug7 = 8, add9 = 7, madd9 = 7, pow = 7,
}

function VBChords.rootNote(p, list, lo, hi)
	local v6 = list[1]
	if lo and v6 < lo then v6 = lo end
	local v7 = v6 + (p - v6) % 12
	if hi and hi < v7 then return nil end
	return v7
end

function VBChords.styleNotes(p, key, p2, instrument, p3, options)
	options = options or {}
	local result = {}
	if instrument == "bass" and p3 ~= "full" then
		local v6 = options.bass and options.bass % 12 ~= p % 12 and options.bass % 12 or p % 12
		local rootNote = VBChords.rootNote(v6, p2, options.lo, options.hi)
		if not rootNote then return result end
		local v7 = { rootNote }
		if p3 == "rootfifth" then
			local v8 = (p + (v5[key] or 7)) % 12
			if v8 == v6 then v8 = p % 12 end
			local v9 = (v8 - rootNote) % 12
			local v10 = rootNote + v9
			if options.hi and options.hi < v10 then v10 = rootNote + v9 - 12 end
			if not (options.lo and v10 < options.lo or options.hi and options.hi < v10) then
				v7[#v7 + 1] = v10
			end
		end
		table.sort(v7)
		for _, midi in ipairs(v7) do
			local stringFor, v8 = VBChords.stringFor(midi, p2, 12)
			result[#result + 1] = { string = stringFor or 1, midi = midi, fret = v8 or 0 }
		end
		return result
	else
		local voicing = VBChords.voicing(p, key, p2, {
			instrument = instrument, lo = options.lo, hi = options.hi, maxFret = if instrument == "bass" then 7 else nil, bass = options.bass,
		})
		if not voicing then return result end
		return VBChords.notes(voicing.frets, p2)
	end
end

function VBChords.velocity(value, value2, value3)
	local v6 = 0.5 + 0.5 * clamp(value or 0, 0, 1) -- inferred equivalent call
	return clamp(v6 * (1 - 0.12 * clamp(value2 or 0, 0, 1)) * (value3 or 1), 0.12, 1) -- inferred equivalent call
end

function VBChords.planStrum(list, p, value, p2)
	local result2 = copyArray(list) -- inferred equivalent call
	table.sort(result2, function(a, b): boolean return a.string < b.string end)
	if p < 0 then
		local v6 = {}
		for i = #result2, 1, -1 do
			v6[#v6 + 1] = result2[i]
		end
		result2 = v6
	end
	local count = #result2
	local v6 = clamp(value or 0.4, 0, 1) -- inferred equivalent call
	local v7 = 0.085 + -0.067 * v6
	local v8 = count > 1 and v7 / (count - 1) or 0
	local result = {}
	for i, v9 in ipairs(result2) do
		result[i] = {
			string = v9.string, midi = v9.midi, fret = v9.fret, delay = (i - 1) * v8,
			vel = VBChords.velocity(v6, count > 1 and (i - 1) / (count - 1) or 0, p2),
		}
	end
	return result
end

VBChords.CONFIG_VERSION = 1

local v6 = {
	{ r = 7, t = "maj" },
	{ r = 4, t = "min" },
	{ r = 9, t = "min" },
	{ r = 2, t = "maj" },
	{ r = 11, t = "min" },
	{ r = 9, t = "maj" },
	{ r = 5, t = "maj" },
	{ r = 0, t = "maj" },
	{ r = 2, t = "min" },
	{ r = 4, t = "maj" },
	{ r = 10, t = "maj" },
	{ r = 7, t = "dom7" },
}

function VBChords.defaultSlot(i)
	local v7 = v6[i]
	return { r = v7.r, t = v7.t }
end

function VBChords.defaultSlots()
	local result = {}
	for i = 1, VBChords.SLOT_COUNT do
		result[i] = VBChords.defaultSlot(i)
	end
	return result
end

function VBChords.defaultConfig()
	return {
		v = VBChords.CONFIG_VERSION,
		guitar = { slots = VBChords.defaultSlots() },
		bass = { slots = VBChords.defaultSlots(), style = "root" },
		sens = 1,
		holdSec = 0.25,
		strumSpeed = 100,
	}
end

function VBChords.sanitizeConfig(data)
	local defaultConfig = VBChords.defaultConfig()
	if type(data) ~= "table" then return defaultConfig end
	local function slotsFrom(slots, slots2)
		if type(slots) ~= "table" then return end
		for i = 1, VBChords.SLOT_COUNT do
			local item = slots[i]
			if type(item) == "table" and VBChords.isValidSlot(item.r, item.t, item.b) then
				slots2[i] = { r = item.r, t = item.t, b = item.b ~= nil and item.b ~= item.r and item.b or nil }
			end
		end
	end
	if type(data.guitar) == "table" then
		slotsFrom(data.guitar.slots, defaultConfig.guitar.slots)
	end
	if type(data.bass) == "table" then
		slotsFrom(data.bass.slots, defaultConfig.bass.slots)
		if v[data.bass.style] then defaultConfig.bass.style = data.bass.style end
	end
	if type(data.sens) == "number" and data.sens == data.sens then
		defaultConfig.sens = clamp(data.sens, 0.5, 1.5) -- inferred equivalent call
	end
	if type(data.holdSec) == "number" and data.holdSec == data.holdSec then
		defaultConfig.holdSec = clamp(data.holdSec, 0.15, 0.6) -- inferred equivalent call
	end
	if type(data.strumSpeed) == "number" and data.strumSpeed == data.strumSpeed then
		defaultConfig.strumSpeed = clamp(math.floor(data.strumSpeed + 0.5), 0, 100) -- inferred equivalent call
	end
	return defaultConfig
end

return VBChords