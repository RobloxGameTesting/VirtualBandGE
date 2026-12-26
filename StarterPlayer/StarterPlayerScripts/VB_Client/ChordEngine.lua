local ChordEngine = {}

local v = { "C", "D", "E", "F", "G", "A", "B" }
local v2 = { 0, 2, 4, 5, 7, 9, 11 }
local v3 = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }
local v4 = { "C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B" }

ChordEngine.ROOTS = {
	{ name = "C", pc = 0, letter = 1, alias = "C" },
	{ name = "Db", pc = 1, letter = 2, alias = "C#" },
	{ name = "D", pc = 2, letter = 2, alias = "D" },
	{ name = "Eb", pc = 3, letter = 3, alias = "D#" },
	{ name = "E", pc = 4, letter = 3, alias = "E" },
	{ name = "F", pc = 5, letter = 4, alias = "F" },
	{ name = "F#", pc = 6, letter = 4, alias = "Gb" },
	{ name = "G", pc = 7, letter = 5, alias = "G" },
	{ name = "Ab", pc = 8, letter = 6, alias = "G#" },
	{ name = "A", pc = 9, letter = 6, alias = "A" },
	{ name = "Bb", pc = 10, letter = 7, alias = "A#" },
	{ name = "B", pc = 11, letter = 7, alias = "B" },
}

local function T(id, sym, name, cat, iv, req) -- 21 equivalent calls inferred from this helper
	return { id = id, sym = sym, name = name, cat = cat, iv = iv, req = req }
end
local v5 = { 0, 1, "R" }
local v6 = { 4, 3, "3" }
local v7 = { 3, 3, "b3" }
local v8 = { 7, 5, "5" }
local v9 = { 6, 5, "b5" }
local v10 = { 8, 5, "#5" }
local v11 = { 9, 6, "6" }
local v12 = { 10, 7, "b7" }
local v13 = { 11, 7, "7" }
local v14 = { 14, 9, "9" }
local v15 = { 5, 4, "4" }

ChordEngine.CATEGORIES = {
	{
		id = "major",
		name = "MAJOR",
		types = { "maj", "6" },
	}, {
		id = "minor",
		name = "MINOR",
		types = { "m", "m6" },
	}, {
		id = "dom7",
		name = "7TH",
		types = { "7", "9" },
	}, {
		id = "maj7",
		name = "MAJ7",
		types = { "maj7", "maj9" },
	}, {
		id = "min7",
		name = "MIN7",
		types = { "m7", "m9" },
	}, {
		id = "sus",
		name = "SUS",
		types = { "sus2", "sus4", "7sus4" },
	}, {
		id = "dim",
		name = "DIM",
		types = { "dim", "dim7", "m7b5" },
	}, {
		id = "aug",
		name = "AUG",
		types = { "aug", "aug7" },
	}, {
		id = "ext",
		name = "ADD9+",
		types = { "add9", "madd9", "5" },
	},
}
ChordEngine.TYPES = {
	maj = T("maj", "", "Major", "major", { v5, v6, v8 }, { 0, 4, 7 }), -- inferred equivalent call
	["6"] = T("6", "6", "Major 6th", "major", { v5, v6, v8, v11 }, { 0, 4, 9 }), -- inferred equivalent call
	m = T("m", "m", "Minor", "minor", { v5, v7, v8 }, { 0, 3, 7 }), -- inferred equivalent call
	m6 = T("m6", "m6", "Minor 6th", "minor", { v5, v7, v8, v11 }, { 0, 3, 9 }), -- inferred equivalent call
	["7"] = T("7", "7", "Dominant 7th", "dom7", { v5, v6, v8, v12 }, { 0, 4, 10 }), -- inferred equivalent call
	["9"] = T("9", "9", "Dominant 9th", "dom7", { v5, v6, v8, v12, v14 }, { 0, 4, 10, 2 }), -- inferred equivalent call
	maj7 = T("maj7", "maj7", "Major 7th", "maj7", { v5, v6, v8, v13 }, { 0, 4, 11 }), -- inferred equivalent call
	maj9 = T("maj9", "maj9", "Major 9th", "maj7", { v5, v6, v8, v13, v14 }, { 0, 4, 11, 2 }), -- inferred equivalent call
	m7 = T("m7", "m7", "Minor 7th", "min7", { v5, v7, v8, v12 }, { 0, 3, 10 }), -- inferred equivalent call
	m9 = T("m9", "m9", "Minor 9th", "min7", { v5, v7, v8, v12, v14 }, { 0, 3, 10, 2 }), -- inferred equivalent call
	sus2 = T("sus2", "sus2", "Suspended 2nd", "sus", { v5, { 2, 2, "2" }, v8 }, { 0, 2, 7 }), -- inferred equivalent call
	sus4 = T("sus4", "sus4", "Suspended 4th", "sus", { v5, v15, v8 }, { 0, 5, 7 }), -- inferred equivalent call
	["7sus4"] = T("7sus4", "7sus4", "7th Suspended 4th", "sus", { v5, v15, v8, v12 }, { 0, 5, 10 }), -- inferred equivalent call
	dim = T("dim", "dim", "Diminished", "dim", { v5, v7, v9 }, { 0, 3, 6 }), -- inferred equivalent call
	dim7 = T("dim7", "dim7", "Diminished 7th", "dim", { v5, v7, v9, { 9, 7, "bb7" } }, { 0, 3, 6, 9 }), -- inferred equivalent call
	m7b5 = T("m7b5", "m7b5", "Half-diminished (m7b5)", "dim", { v5, v7, v9, v12 }, { 0, 3, 6, 10 }), -- inferred equivalent call
	aug = T("aug", "aug", "Augmented", "aug", { v5, v6, v10 }, { 0, 4, 8 }), -- inferred equivalent call
	aug7 = T("aug7", "aug7", "Augmented 7th", "aug", { v5, v6, v10, v12 }, { 0, 4, 8, 10 }), -- inferred equivalent call
	add9 = T("add9", "add9", "Add 9", "ext", { v5, v6, v8, v14 }, { 0, 4, 2 }), -- inferred equivalent call
	madd9 = T("madd9", "m(add9)", "Minor add 9", "ext", { v5, v7, v8, v14 }, { 0, 3, 2 }), -- inferred equivalent call
	["5"] = T("5", "5", "Power chord (5)", "ext", { v5, v8 }, { 0, 7 }), -- inferred equivalent call
}

local function pcOf(p) -- 5 equivalent calls inferred from this helper
	return p % 12
end

local function spell(root, p, p2)
	local v16 = (root.letter - 1 + p2 - 1) % 7
	local v17 = (pcOf(root.pc + p) - v2[v16 + 1] + 6) % 12 - 6 -- inferred equivalent call
	local v18
	if v17 == 0 then
		v18 = v[v16 + 1]
	elseif v17 == 1 then
		v18 = v[v16 + 1] .. "#"
	elseif v17 == -1 then
		v18 = v[v16 + 1] .. "b"
	end
	if v18 == "Cb" or v18 == "Fb" or v18 == "E#" or v18 == "B#" then v18 = nil end
	if not v18 then
		local v19 = root.name:find("b", 2, true) ~= nil or root.name == "F"
		v18 = (v19 and v4 or v3)[pcOf(root.pc + p) + 1] -- inferred equivalent call
		v17 = if v18:find("#", 1, true) then 1 elseif v18:find("b", 2, true) then -1 else 0
	end
	return v18, v17
end

local v16 = {}

function ChordEngine.chord(rootPc, key)
	rootPc = pcOf(rootPc) -- inferred equivalent call
	local id = rootPc .. ":" .. key
	if v16[id] then return v16[id] end
	local root = ChordEngine.ROOTS[rootPc + 1]
	local kind = ChordEngine.TYPES[key]
	if not kind then return nil end
	local result = {
		id = id, root = root, rootPc = rootPc, type = kind,
		symbol = root.name .. kind.sym, name = root.name .. " " .. kind.name,
		tones = {}, pcTone = {}, pcName = {}, pcAcc = {}, reqPc = {}, reqCount = 0,
		flatPref = root.name:find("b", 2, true) ~= nil or root.name == "F",
	}
	local set = {}
	for _, v17 in ipairs(kind.req) do
		set[v17 % 12] = true
	end
	for i, v17 in ipairs(kind.iv) do
		local pc = pcOf(rootPc + v17[1]) -- inferred equivalent call
		local name, acc = spell(root, v17[1], v17[2])
		local v18 = {
			idx = i,
			pc = pc,
			semi = v17[1] % 12,
			deg = v17[2],
			label = v17[3],
			name = name,
			acc = acc,
			required = set[v17[1] % 12] == true,
		}
		result.tones[i] = v18
		result.pcTone[pc] = i
		result.pcName[pc] = name
		result.pcAcc[pc] = acc
		if v18.required then
			result.reqPc[pc] = true
			result.reqCount += 1
		end
	end
	local names = {}
	for i, tone in ipairs(result.tones) do
		names[i] = tone.name
	end
	result.noteList = table.concat(names, " ")
	v16[id] = result
	return result
end

function ChordEngine.noteLabel(data, p)
	local v17 = pcOf(p) -- inferred equivalent call
	local v18, v19
	if data and data.pcName[v17] then
		v18 = data.pcName[v17]
		v19 = data.pcAcc[v17]
	else
		v18 = (data and data.flatPref and v4 or v3)[v17 + 1]
		v19 = if v18:find("#", 1, true) then 1 elseif v18:find("b", 2, true) then -1 else 0
	end
	return v18 .. math.floor((p - v19) / 12) - 1, v18
end

local function norm(value) -- 5 equivalent calls inferred from this helper
	value = string.lower(value or "")
	value = value:gsub("♯", "#"):gsub("♭", "b"):gsub("%s+", "")
	return value
end

function ChordEngine.search(value, value2)
	local v17 = norm(value) -- inferred equivalent call
	if v17 == "" then return {} end
	local result = {}
	for i, root in ipairs(ChordEngine.ROOTS) do
		for j, category in ipairs(ChordEngine.CATEGORIES) do
			for k, kind in ipairs(category.types) do
				local kind2 = ChordEngine.TYPES[kind]
				local v18 = norm(root.name .. kind2.sym) -- inferred equivalent call
				local v19 = norm(root.alias .. kind2.sym) -- inferred equivalent call
				local v20 = norm(root.name .. kind2.name) -- inferred equivalent call
				local v21 = norm(root.alias .. kind2.name) -- inferred equivalent call
				local v22
				if v17 == v18 or v17 == v19 then
					v22 = 0
				elseif v18:sub(1, #v17) == v17 or v19:sub(1, #v17) == v17 then
					v22 = #v18 * 0.01 + 1
				elseif v20:find(v17, 1, true) or v21:find(v17, 1, true) then
					v22 = #v20 * 0.01 + 2
				end
				if v22 then
					result[#result + 1] = {
						root = root.pc,
						typeId = kind,
						score = v22 + i * 0.0001 + (j * 10 + k) * 1e-6,
					}
				end
			end
		end
	end
	table.sort(result, function(a, b): boolean return a.score < b.score end)
	value2 = value2 or 60
	for i = #result, value2 + 1, -1 do
		result[i] = nil
	end
	return result
end

function ChordEngine.buildModel(data)
	local model = {
		instrument = data.instrument, rows = data.rows, frets = data.frets or 12, signature = data.signature or "",
		shiftMatters = data.shiftMatters ~= false, pitch = {}, bind = {}, stringNumber = {}, openPitch = {},
	}
	for _, row in ipairs(data.rows) do
		local pitch = model.pitch
		local bind = model.bind
		pitch[row] = {}
		bind[row] = {}
		model.stringNumber[row] = data.stringNumber(row)
		for i = 0, model.frets do
			model.pitch[row][i] = data.pitchAt(row, i)
			model.bind[row][i] = data.bindAt(row, i)
		end
		model.openPitch[row] = model.pitch[row][0]
	end
	return model
end

local v17 = {
	guitar = { easyNotes = 4, advNotes = 6, minNotes = 3, contiguous = true },
	bass = { easyNotes = 3, advNotes = 4, minNotes = 2, contiguous = false },
	banjo = { easyNotes = 3, advNotes = 4, minNotes = 3, contiguous = false },
	phin = { easyNotes = 3, advNotes = 3, minNotes = 2, contiguous = false },
}

local function voicingId(list)
	local v18 = {}
	for i, item in ipairs(list) do
		v18[i] = item.row .. ":" .. item.fret
	end
	return table.concat(v18, ",")
end

local function inversionOf(p, list)
	local v18 = list[1]
	for _, item in ipairs(list) do
		if item.midi < v18.midi then v18 = item end
	end
	local tone = p.tones[p.pcTone[v18.midi % 12]]
	local deg = tone.deg
	if deg == 1 then return 0, "Root position", tone end
	if deg == 3 then return 1, "1st inversion (" .. tone.label .. " in bass)", tone end
	if deg == 5 then return 2, "2nd inversion (" .. tone.label .. " in bass)", tone end
	if deg == 7 and #p.tones >= 4 then
		return 3, "3rd inversion (" .. tone.label .. " in bass)", tone
	end
	return 4, tone.label .. " in bass", tone
end

function ChordEngine.validate(data, p, p2)
	local notes = p2.notes
	if not notes or #notes == 0 then return false, "empty" end
	local rowSet = {}
	local set = {}
	local set2 = {}
	local set3 = {}
	for _, note in ipairs(notes) do
		local v18 = data.pitch[note.row]
		if not v18 or note.fret < 0 or note.fret > data.frets then
			return false, "position is not on this instrument"
		end
		local v19 = v18[note.fret]
		if v19 ~= note.midi then
			return false, "stored pitch differs from the instrument's pitch"
		end
		if rowSet[note.row] then return false, "two notes on one string" end
		rowSet[note.row] = true
		if set[v19] then return false, "the same pitch twice" end
		set[v19] = true
		local v20 = data.bind[note.row][note.fret]
		if v20 then
			if set2[v20.key] then return false, "the same key needed twice" end
			set2[v20.key] = true
		end
		if not p.pcTone[v19 % 12] then return false, "a note outside the chord" end
		set3[v19 % 12] = true
	end
	for k in pairs(p.reqPc) do
		if not set3[k] then return false, "a required chord tone is missing" end
	end
	return true
end

local function finish(data, _, list)
	local fret = 99
	local fret2 = -1
	local total = 0
	local count = 0
	local count2 = 0
	for _, item in ipairs(list) do
		if item.fret < fret then fret = item.fret end
		if fret2 < item.fret then fret2 = item.fret end
		total += item.fret
		local v18 = data.bind[item.row][item.fret]
		if v18 and v18.shift then
			count += 1
		else
			count2 += 1
		end
	end
	return { minF = fret, maxF = fret2, span = fret2 - fret, sumF = total, shifted = count, plain = count2 }
end

local function score(data, level) -- 1 equivalent call inferred from this helper
	local v18 = data.span * 2.5 + data.sumF * 0.3 + (data.inversion or 0) * 3
	if data.inversion == 4 then v18 += 4 end
	if data.mixShift then v18 += 3 end
	if level == "adv" then v18 -= #data.notes * 1.2 end
	return v18
end

local function generateUncached(data, p)
	local guitar = v17[data.instrument] or v17.guitar
	local rows = data.rows
	local count = #rows
	local v18 = {}
	for i = 1, count do
		local row = rows[i]
		local v19 = {}
		for j = 0, data.frets do
			local midi = data.pitch[row][j]
			local tone = p.pcTone[midi % 12]
			if tone then
				v19[#v19 + 1] = { row = row, fret = j, midi = midi, tone = tone, bind = data.bind[row][j] }
			end
		end
		v18[i] = v19
	end

	local v19 = { easy = {}, adv = {} }
	local function keep(level, p2)
		local group = p2.group
		local v20 = v19[level][group]
		if not v20 then
			v20 = {}
			v19[level][group] = v20
		end
		v20[#v20 + 1] = p2
		table.sort(v20, function(a, b): boolean return a.score < b.score end)
		if #v20 > 2 then v20[#v20] = nil end
	end

	local v20 = {}
	local v21 = {}
	local v22 = {}
	local function emit()
		local count2 = #v20
		if count2 < guitar.minNotes then return end
		local set = {}
		for _, v23 in ipairs(v20) do
			set[v23.midi % 12] = true
		end
		for k in pairs(p.reqPc) do
			if not set[k] then return end
		end
		local notes = {}
		for i, v23 in ipairs(v20) do
			notes[i] = {
				row = v23.row,
				fret = v23.fret,
				midi = v23.midi,
				pc = v23.midi % 12,
				tone = v23.tone,
				bind = v23.bind,
			}
		end
		local v23 = finish(data, p, notes)
		if v23.span > 5 then return end
		local inversion, inversionName, bassTone = inversionOf(p, notes)
		local v24 = {
			notes = notes, span = v23.span, minFret = v23.minF, maxFret = v23.maxF, sumF = v23.sumF,
			usesShift = v23.shifted > 0 and data.shiftMatters, mixShift = v23.shifted > 0
				and v23.plain > 0
				and data.shiftMatters,
			inversion = inversion, inversionName = inversionName, bassTone = bassTone,
		}
		v24.id = voicingId(notes)
		local v25 = count2 <= guitar.easyNotes and v23.span <= 3 and not v24.usesShift
		v24.level = v25 and "easy" or "adv"
		v24.score = score(v24, v24.level) -- inferred equivalent call
		v24.group = bassTone.idx .. ":" .. math.floor(v23.minF / 3) .. ":" .. count2
		if count2 <= guitar.advNotes then keep(v24.level, v24) end
	end

	local function rec(count2, p2, p3, p4)
		if count2 < 1 then
			emit()
			return
		end

		if guitar.contiguous then
			if p2 then
				emit()
			else
				rec(count2 - 1, false, p3, p4)
			end
		else
			rec(count2 - 1, p2, p3, p4)
		end

		if #v20 >= guitar.advNotes then return end
		for _, v23 in ipairs(v18[count2]) do
			local v24 = math.min(p3, v23.fret)
			local v25 = math.max(p4, v23.fret)
			local key = v23.bind and v23.bind.key or v23
			if v25 - v24 <= 5 and not (v21[v23.midi] or v22[key]) then
				v21[v23.midi] = true
				v22[key] = true
				v20[#v20 + 1] = v23
				rec(count2 - 1, true, v24, v25)
				v20[#v20] = nil
				v21[v23.midi] = nil
				v22[key] = nil
			end
		end
	end
	rec(count, false, 99, -1)

	local function collect(key, p2)
		local v23 = {}
		for _, list in pairs(v19[key]) do
			for _, item in ipairs(list) do
				v23[#v23 + 1] = item
			end
		end
		table.sort(v23, function(a, b): boolean
			if a.score ~= b.score then return a.score < b.score end
			return a.id < b.id
		end)

		local entries = {}
		local groupSet = {}
		local v24 = {}
		for _, v25 in ipairs(v23) do
			if groupSet[v25.group] then
				v24[#v24 + 1] = v25
			else
				groupSet[v25.group] = true
				entries[#entries + 1] = v25
			end
		end
		table.sort(
			entries,
			function(a, b): boolean
				return if a.score ~= b.score then a.score < b.score else a.id < b.id
			end
		)
		for _, v25 in ipairs(v24) do
			entries[#entries + 1] = v25
		end
		local result = {}
		for i = 1, math.min(p2, #entries) do
			local v25 = entries[i]
			if ChordEngine.validate(data, p, v25) then
				result[#result + 1] = v25
			end
		end
		return result
	end
	return { easy = collect("easy", 5), advanced = collect("adv", 8) }
end

local v18 = {}
local v19 = {}

function ChordEngine.generate(data, p)
	local v20 = data.signature .. "|" .. tostring(data.shiftMatters) .. "|" .. p.id
	local v21 = v18[v20]
	if v21 then return v21 end
	local v22 = generateUncached(data, p)
	v18[v20] = v22
	v19[#v19 + 1] = v20
	if #v19 > 60 then
		local v23 = table.remove(v19, 1)
		v18[v23] = nil
	end
	return v22
end

function ChordEngine.clearCache()
	v18 = {}
	v19 = {}
end

local v20 = {
	Backquote = { "`", "~" }, One = { "1", "!" }, Two = { "2", "@" }, Three = { "3", "#" }, Four = { "4", "$" },
	Five = { "5", "%" }, Six = { "6", "^" }, Seven = { "7", "&" }, Eight = { "8", "*" }, Nine = { "9", "(" },
	Zero = { "0", ")" }, Minus = { "-", "_" }, Equals = { "=", "+" },
	LeftBracket = { "[", "{" }, RightBracket = { "]", "}" }, BackSlash = { "\\", "|" },
	Semicolon = { ";", ":" }, Quote = { "'", "\"" }, Comma = { ",", "<" }, Period = { ".", ">" }, Slash = { "/", "?" },
}
for _, text in ipairs({
	"A",
	"B",
	"C",
	"D",
	"E",
	"F",
	"G",
	"H",
	"I",
	"J",
	"K",
	"L",
	"M",
	"N",
	"O",
	"P",
	"Q",
	"R",
	"S",
	"T",
	"U",
	"V",
	"W",
	"X",
	"Y",
	"Z",
}) do
	v20[text] = { string.lower(text), text }
end

function ChordEngine.keyBind(name, shift)
	local v21 = v20[name] or { name, name }
	local v22 = shift and v21[2] or v21[1]
	return {
		key = name,
		shift = shift == true,
		plain = v21[1],
		neck = v22,
		text = shift and "Sh+" .. v21[1] or v21[1],
		touchText = v22,
	}
end

local class = {}
class.__index = class

function ChordEngine.newPractice(options)
	options = options or {}
	local v21 = {
		mode = options.mode or "note", window = options.window or 0.5, anyOctave = options.anyOctave == true, voicing = nil, chord = nil,
		done = {}, times = {},
		complete = false,
		result = nil,
	}
	local object = setmetatable(
		v21,
		class
	)

	return object
end

function class:load(voicing, chord)
	self.voicing = voicing
	self.chord = chord
	self:reset()
end

function class:reset()
	self.done = {}
	self.times = {}
	self.complete = false
	self.result = nil
end

function class:setMode(mode)
	if mode ~= "note" and mode ~= "strum" then return end
	self.mode = mode
	self:reset()
end

function class:setWindow(window)
	self.window = math.max(0.1, math.min(2, window))
	self:reset()
end
function class:setAnyOctave(anyOctave)
	self.anyOctave = anyOctave == true
	self:reset()
end

function class:count()
	local count = 0
	if self.voicing then
		for i = 1, #self.voicing.notes do
			if self.done[i] then count += 1 end
		end
	end
	return count, self.voicing and #self.voicing.notes or 0
end

function class:expire(p)
	if self.mode ~= "strum" or self.complete then return false end
	local v21 = false
	for k, time in pairs(self.times) do
		if p - time > self.window then
			local times = self.times
			local done = self.done
			times[k] = nil
			done[k] = nil
			v21 = true
		end
	end
	return v21
end

function class:nextExpiry(p): nil | number
	if self.mode ~= "strum" or self.complete then return nil end
	local v21
	for _, time in pairs(self.times) do
		if not v21 or time < v21 then v21 = time end
	end
	if not v21 then return nil end
	return math.max(0, v21 + self.window - p)
end

function class:onNote(p, p2, midi, p3)
	local voicing = self.voicing
	local chord = self.chord
	if not voicing then return nil end
	local noteLabel = ChordEngine.noteLabel(chord, midi)
	local function out(kind, i, text) -- 6 equivalent calls inferred from this helper
		local v21 = { kind = kind, slot = i, midi = midi, label = noteLabel, text = text, complete = self.complete }
		self.result = v21
		return v21
	end
	if self.complete then
		return out("done", nil, "Chord already complete. Press RESET to play it again.") -- inferred equivalent call
	end
	if self.mode == "strum" then self:expire(p3) end

	local notes = voicing.notes
	local v21 = chord.pcName[midi % 12]

	for i, note in ipairs(notes) do
		if not self.done[i] and note.row == p and note.fret == p2 and note.midi == midi then
			return self:accept(i, "hit", p3, out)
		end
	end

	for i, note in ipairs(notes) do
		if not self.done[i] and note.midi == midi then
			return self:accept(i, "same", p3, out)
		end
	end

	for i, note in ipairs(notes) do
		if self.done[i] and note.midi == midi then
			if self.mode == "strum" then self.times[i] = p3 end
			return out("repeat", i, noteLabel .. " was already played. Each note counts once.") -- inferred equivalent call
		end
	end

	if self.anyOctave then
		local v22, v23
		for i, note in ipairs(notes) do
			if not self.done[i] and note.pc == midi % 12 then
				local v24 = math.abs(note.midi - midi)
				if not v23 or v24 < v23 then
					v22 = i
					v23 = v24
				end
			end
		end
		if v22 then return self:accept(v22, "oct", p3, out) end
	end

	if v21 then
		for i, note in ipairs(notes) do
			if not self.done[i] and note.pc == midi % 12 then
				return out( -- inferred equivalent call
					"near",
					i,
					v21
						.. " is right, but in another octave. Play "
						.. ChordEngine.noteLabel(chord, note.midi)
						.. " (or turn ANY OCTAVE on)."
				)
			end
		end
		return out("tone", nil, v21 .. " belongs to " .. chord.symbol .. " but this voicing does not use it.") -- inferred equivalent call
	end

	if self.mode == "strum" and next(self.times) ~= nil then
		self.done = {}
		self.times = {}
		return out("wrong", nil, noteLabel .. " is not in " .. chord.symbol .. ". The strum started over.") -- inferred equivalent call
	end
	return out("wrong", nil, noteLabel .. " is not in " .. chord.symbol .. ".") -- inferred equivalent call
end

function class:accept(key, p, p2, callback)
	self.done[key] = true
	self.times[key] = p2
	local count, v21 = self:count()
	local formatted
	if p == "hit" then
		formatted = "Correct!"
	elseif p == "same" then
		formatted = "Right pitch (another position): accepted."
	else
		formatted = "Right note name (another octave): accepted."
	end
	if count == v21 then
		local v22, v23
		for _, time in pairs(self.times) do
			if not v22 or time < v22 then v22 = time end
			if not v23 or v23 < time then v23 = time end
		end
		if self.mode == "note" or v23 - v22 <= self.window then
			self.complete = true
			self.elapsed = v23 - v22
			formatted = self.mode == "strum"
				and string.format("Strummed in %d ms!", math.floor(self.elapsed * 1000 + 0.5))
				or "Chord complete!"
		end
	end
	local v22 = callback(p, key, formatted)
	v22.complete = self.complete
	return v22
end

local object = setmetatable({}, { __mode = "k" })
local function reverseKeyMap(items)
	local v21 = object[items]
	if v21 then return v21 end
	local result = {}
	for k, item in pairs(items) do
		for k2, v22 in pairs(item) do
			result[v22[1] .. ":" .. v22[2]] = { name = k.Name, shift = k2 == true }
		end
	end
	object[items] = result
	return result
end

function ChordEngine.gameEnv(data)
	local state = data.State
	local play = data.Play
	local Shared = data.Shared
	if state.phin and play.profile() then
		local banjo = state.banjo == true
		local v21 = reverseKeyMap(banjo and play.banjoKeyMap or play.phinKeyMap)
		return {
			instrument = banjo and "banjo" or "phin",
			rows = banjo and { 1, 2, 3, 4 } or { 1, 2, 3 },
			frets = play.profile().PositionCount - 1,
			stringNumber = function(value) return value end,
			pitchAt = function(p, p2) return play.noteFor(p, p2, true) end,
			bindAt = function(p, p2)
				local v22 = v21[p .. ":" .. p2]
				if not v22 then return nil end
				return ChordEngine.keyBind(v22.name, v22.shift)
			end,
			signature = table.concat(
				{ banjo and "j" or "p", state.phinTuningIdx, state.capo, state.octaveUp and "up" or "dn" },
				"|"
			),
			shiftMatters = data.shiftMatters ~= false,
		}
	end
	local isBass = state.instrument == "bass"
	local bass = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Shared")).BASS
	local bassStrings = state.bassStrings or 4
	local v21 = reverseKeyMap(play.keyMap)
	local v22 = {
		[1] = state.stringTune[1] or 0, [2] = state.stringTune[2] or 0, [3] = state.stringTune[3] or 0, [4] = state.stringTune[4]
			or 0, [5] = state.stringTune[5] or 0, [6] = state.stringTune[6] or 0, [7] = state.stringTune[7] or 0,
	}
	return {
		instrument = isBass and "bass" or "guitar",
		rows = isBass and bass.uiRows(bassStrings)
			or state.guitarStrings == 7 and { 1, 2, 3, 4, 5, 6, 7 }
			or { 1, 2, 3, 4, 5, 6 },
		frets = Shared.FRETS,
		stringNumber = function(value)
			if isBass then return bass.rowFromUi(bassStrings, value) or 1 end

			return value
		end,
		pitchAt = function(p, p2)
			return play.noteFor(if isBass then bass.rowFromUi(bassStrings, p) or 1 else p, p2, true)
		end,
		bindAt = function(p, p2)
			local v23 = v21[p .. ":" .. p2]
			if not v23 then return nil end
			return ChordEngine.keyBind(v23.name, v23.shift)
		end,
		signature = table.concat(
			{
				isBass and "b" .. bassStrings or "g",
				state.tuningIdx,
				table.concat(v22, ","),
				state.capo,
				state.octaveUp and "up" or "dn",
			},
			"|"
		),
		shiftMatters = data.shiftMatters ~= false,
	}
end

return ChordEngine