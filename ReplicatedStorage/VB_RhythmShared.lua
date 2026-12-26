local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_SheetsShared = require(ReplicatedStorage:WaitForChild("VB_SheetsShared"))

local VBRhythmShared = {}

VBRhythmShared.CFG = {
	LOOKAHEAD_MS = 1700,
	CHORD_MS = 25,
	LANE_WINDOW_MS = 2000,
	PHRASE_REST_MS = 600,
	PHRASE_MAX = 16,
	SLIDE_JOIN_MS = 40,
	SLIDE_MAX_STEP = 7,
	SLIDE_MAX_MS = 1600,
	SLIDE_EVERY_MS = 2500,
	SLIDE_MIN_MS = 220,
	SLIDE_HOLD_GRACE_MS = 150,
	SUSTAIN_MIN_MS = 350,
	SUSTAIN_GAP_MS = 80,
	NOTE_POINTS = 50,
	SUSTAIN_POINTS_PER_S = 25,
	MULT_STEP = 10,
	MULT_MAX = 4,
	END_PAD_MS = 1500,
	OFFSET_MS = 0,

	DRIVE_EVERY = 40,
	DRIVE_LEN = 6,
	DRIVE_FILL = 0.25,
	DRIVE_MIN = 0.5,
	DRIVE_SECONDS_PER_FILL = 4,

	HYPE_START = 0.5,
	HYPE_HIT = 0.015,
	HYPE_MISS = -0.04,

	HIT_CORE = false,
	DRIVE_RAIN = false,
	PICK_FILL = "rbxassetid://128873273244061",
	PICK_RIM = "rbxassetid://94706001275723",

	SFX = {
		miss = { id = 87198765153563, vol = 0.9, speed = 0.8, len = 0.28 },
		wrong = { id = 102479599518837, vol = 0.45, speed = 1.35, len = 0.12 },
		perfect = { id = 132802473313103, vol = 0.25, speed = 1, len = 0 },
		combo = { id = 86248149030401, vol = 0.35, speed = 1, len = 0 },
		drive = { id = 96905256252667, vol = 0.6, speed = 1, len = 0 },
		driveEnd = { id = 96905256252667, vol = 0.35, speed = 0.6, len = 0.6 },
		ready = { id = 110802683693826, vol = 0.45, speed = 1, len = 0 },

		chordLow = { id = 127887107353346, vol = 0.7, speed = 1, len = 1.6 },
		chordFifth = { id = 91008403563903, vol = 0.6, speed = 1.0595, len = 1.6 },
		chordOct = { id = 104685772750752, vol = 0.55, speed = 1, len = 1.6 },

		coin1 = { id = 133698501791304, vol = 0.3, speed = 1, len = 0 },
		coin2 = { id = 133698501791304, vol = 0.3, speed = 1.12, len = 0 },
		coin3 = { id = 133698501791304, vol = 0.3, speed = 1.25, len = 0 },
	},
	OWN_PART_BOOST = 1.4,
	WRONG_NEAR_MS = 250,
	COMBO_BURSTS = { 25, 50, 100 },
}

VBRhythmShared.JUDGE = {
	{ name = "PERFECT", ms = 45, share = 1 },
	{ name = "GREAT", ms = 80, share = 0.8 },
	{ name = "GOOD", ms = 120, share = 0.5 },
	{ name = "OK", ms = 150, share = 0.25 },
}
VBRhythmShared.MISS_MS = 150
VBRhythmShared.VENUES = {
	GARAGE = { order = 1, lanes = 3, minGap = 240, maxChord = 1 },
	CLUB = { order = 2, lanes = 4, minGap = 140, maxChord = 2 },
	ARENA = { order = 3, lanes = 5, minGap = 80, maxChord = 3 },
	STADIUM = { order = 4, lanes = 5, minGap = 0, maxChord = 3 },
}
VBRhythmShared.SLIDES = {
	CLUB = { joined = true },
	ARENA = { joined = true, bend = true },
	STADIUM = { joined = true, bend = true },
}
VBRhythmShared.VENUE_ORDER = { "GARAGE", "CLUB", "ARENA", "STADIUM" }

VBRhythmShared.KEYS = { Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L }
VBRhythmShared.LANE_COLORS = {
	Color3.fromRGB(60, 220, 100),
	Color3.fromRGB(255, 90, 95),
	Color3.fromRGB(255, 194, 60),
	Color3.fromRGB(79, 163, 255),
	Color3.fromRGB(176, 124, 255),
}
VBRhythmShared.GRADES = {
	{ "S+", 0.99 },
	{ "S", 0.95 },
	{ "A", 0.9 },
	{ "B", 0.8 },
	{ "C", 0.7 },
	{
		"D",
		0,
	},
}

VBRhythmShared.SONG_GENRES = {
	{ match = "halloween", tab = "EVENT", genre = "halloween medley" },
	{ match = "dragonforce", tab = "METAL", genre = "power metal" },
	{ match = "avenged", tab = "METAL", genre = "metal" },
	{ match = "oxt", tab = "ROCK", genre = "anime rock" },
	{ match = "tattoo_colour", tab = "THAI POP", genre = "thai pop" },
	{ match = "bodyslam", tab = "ROCK", genre = "thai rock" },
	{ match = "silly", tab = "ROCK", genre = "thai rock" },
	{ match = "lomosonic", tab = "ROCK", genre = "thai rock" },
}
function VBRhythmShared.songGenre(text, p)
	if type(p) == "table" and p.tab then return p.tab, p.genre or string.lower(p.tab) end
	local v = string.lower(text)
	for _, songGenre in ipairs(VBRhythmShared.SONG_GENRES) do
		if string.find(v, songGenre.match, 1, true) then return songGenre.tab, songGenre.genre end
	end
	return "ALL", "band song"
end

function VBRhythmShared.decode(data)
	local success, result = pcall(VB_SheetsShared.b64decode, data)
	if not success or type(result) ~= "string" or #result < 3 then
		return nil, "the part is empty or damaged"
	end
	local v, instrument = result:byte(1, 2)
	if v ~= 1 and v ~= 2 then return nil, "unsupported format version" end
	local drumBytes = VB_SheetsShared.drumBytes(v)
	local events = {}
	local total = 4
	local count = #result
	local total2 = 0
	while total <= count do
		local v2 = result:byte(total)
		total += 1
		if v2 == 255 then
			if count < total + 1 then return nil, "the part is cut off" end
			v2 = string.unpack(">I2", result, total)
			total += 2
		end
		total2 += v2
		if instrument == 3 then
			if count < total + drumBytes - 1 then return nil, "the part is cut off" end
			events[#events + 1] = {
				t = total2 * 10,
				a = result:byte(total),
				b = drumBytes == 2 and result:byte(total + 1) or 0,
			}
			total += drumBytes
		else
			if count < total + 2 then return nil, "the part is cut off" end
			events[#events + 1] = {
				t = total2 * 10,
				a = result:byte(total),
				b = string.unpack(">I2", result, total + 1),
			}
			total += 3
		end
		if #events > 100000 then return nil, "too many notes" end
	end
	return { instrument = instrument, events = events }
end
function VBRhythmShared.partKeys(part2)
	local result = {}
	local count = 0
	for i, part in ipairs(part2.parts) do
		local key = part.role
		if key == "rhythm" then
			count += 1
			key = "rhythm" .. count
		end
		result[#result + 1] = { key = key, inst = part.inst, index = i }
	end
	return result
end

local function findPart(part, key)
	for _, v in ipairs(VBRhythmShared.partKeys(part)) do
		if v.key == key then return part.parts[v.index], v end
	end
	return nil
end

local v = {
	1,
	2,
	2,
	4,
	4,
	4,
	3,
	3,
	5,
	5,
	5,
	5,
	5,
	5,
	3,
}
VBRhythmShared.DRUM_LANES = {
	[3] = { 1, 2, 3, 3, 3 },
	[4] = { 1, 2, 3, 4, 3 },
	[5] = { 1, 2, 3, 4, 5 },
}

VBRhythmShared.TOM_LANES = { [4] = { [4] = 3, [5] = 4, [6] = 4 }, [5] = { [4] = 3, [5] = 4, [6] = 5 } }
local v2 = { [1] = 1, [2] = 2, [5] = 3, [3] = 4, [4] = 5 }
VBRhythmShared.DRUM_CHORD = { GARAGE = 2, CLUB = 2, ARENA = 3, STADIUM = 3 }
VBRhythmShared.DRUM_GAP = { GARAGE = 400, CLUB = 250, ARENA = 140, STADIUM = 0 }

function VBRhythmShared.groupOf(p): string
	return if p == 3 then "drums" elseif p == 4 then "keys" else "guitar"
end

local v3 = {}
function VBRhythmShared.buildChart(p, key2, venue2)
	local venue = VBRhythmShared.VENUES[venue2]
	if not venue then return nil, "unknown venue" end
	local part = findPart(p, key2)
	if not part then return nil, "the song has no " .. tostring(key2) .. " part" end
	local inst = part.inst
	if inst < 1 or inst > 4 then return nil, "unknown instrument" end
	local v4 = tostring(p) .. "|" .. key2 .. "|" .. venue2
	if v3[v4] then return v3[v4] end
	local decoded, v5 = VBRhythmShared.decode(part.data)
	if not decoded then return nil, v5 end
	local cfg = VBRhythmShared.CFG

	local v6 = {}
	local v7 = {}
	local ts = {}
	for i, event in ipairs(decoded.events) do
		if inst == 3 then
			v6[#v6 + 1] = { t = event.t, midi = event.a, i = i }
		elseif inst <= 2 and event.a == 0 then
			ts[#ts + 1] = event.t
		elseif inst <= 2 and event.b == 1024 then
			for _, v8 in pairs(v7) do
				v8.off = v8.off or event.t
			end
			v7 = {}
		elseif event.b == 0 then
			local v8 = v7[event.a]
			if v8 then
				v8.off = event.t
				v7[event.a] = nil
			end
		else
			local v8 = { t = event.t, midi = event.a, i = i }
			if v7[event.a] then v7[event.a].off = v7[event.a].off or event.t end
			v7[event.a] = v8
			v6[#v6 + 1] = v8
		end
	end

	local v8 = {}
	for _, v9 in ipairs(v6) do
		local v10 = v8[#v8]
		if v10 and v9.t - v10.t <= cfg.CHORD_MS then
			table.insert(v10.notes, v9)
		else
			v8[#v8 + 1] = { t = v9.t, notes = { v9 } }
		end
	end

	local entries = {}
	local t = -math.huge
	local minGap = inst == 3 and (VBRhythmShared.DRUM_GAP[venue2] or venue.minGap) or venue.minGap
	for _, v9 in ipairs(v8) do
		if minGap <= v9.t - t then
			entries[#entries + 1] = v9
			t = v9.t
		end
	end

	local lanes = venue.lanes
	if inst == 3 then
		local drumLane = VBRhythmShared.DRUM_LANES[lanes]
		for _, v9 in ipairs(entries) do
			local v10 = {}
			local set = {}
			local v11
			for _, note in ipairs(v9.notes) do
				local v12 = v[note.midi] or 5
				if v12 == 4 and VBRhythmShared.TOM_LANES[lanes] then
					v11 = v11 or VBRhythmShared.TOM_LANES[lanes][note.midi]
				end
				if not set[v12] then
					set[v12] = true
					v10[#v10 + 1] = v12
				end
			end
			table.sort(v10, function(a, b): boolean return v2[a] < v2[b] end)
			local laneList = {}
			local set2 = {}
			for _, v12 in ipairs(v10) do
				local v13 = v12 == 4 and v11 or drumLane[v12]
				if not set2[v13] and #laneList < (VBRhythmShared.DRUM_CHORD[venue2] or 2) then
					set2[v13] = true
					laneList[#laneList + 1] = v13
				end
			end
			table.sort(laneList)
			v9.laneList = laneList
		end
	else
		for _, v9 in ipairs(entries) do
			local midi = -1
			local midis = {}
			local midiSet = {}
			for _, note in ipairs(v9.notes) do
				if midi < note.midi then midi = note.midi end
				if not midiSet[note.midi] then
					midiSet[note.midi] = true
					midis[#midis + 1] = note.midi
				end
			end
			local size = #midis
			v9.pitch = midi
			v9.size = size
		end

		local index = 1
		local limit = 1
		local lane, pitch, v9, t2
		local count = 0
		local v10 = 0
		local function anchorOf(p2)
			while entries[index].t < p2.t - cfg.LANE_WINDOW_MS do
				index += 1
			end
			while limit < #entries and entries[limit + 1].t <= p2.t + cfg.LANE_WINDOW_MS do
				limit += 1
			end
			local v11 = math.huge
			local v12 = -math.huge
			for i = index, limit do
				local pitch2 = entries[i].pitch
				if pitch2 < v11 then v11 = pitch2 end
				if v12 < pitch2 then v12 = pitch2 end
			end
			local v13 = v12 - v11
			if v13 < lanes then
				local v14 = lanes - 1 - v13
				return p2.pitch - v11 + (count * 3 + math.floor(v14 / 2)) % (v14 + 1) + 1
			end
			return math.floor((p2.pitch - v11) / (v13 + 1) * lanes) + 1
		end
		for _, v11 in ipairs(entries) do
			v10 += 1
			local v12 = t2 == nil or v11.t - t2 >= cfg.PHRASE_REST_MS or cfg.PHRASE_MAX < v10
			if v12 and t2 then
				count += 1
				v10 = 1
			end
			t2 = v11.t
			local clamped = math.clamp(anchorOf(v11), 1, lanes)
			local v13
			if not lane or v12 then
				v13 = clamped
			elseif v11.pitch == pitch then
				v13 = lane
			else
				local v14 = v11.pitch - pitch
				local v15 = if v14 > 0 then 1 else -1
				local v16 = math.abs(v14)
				if v16 <= 2 then
					v14 = 1
				elseif v16 <= 5 then
					v14 = 2
				else
					v14 = 3
				end
				if lanes >= 5 and v9 == v11.pitch then v14 = math.max(v14, 2) end
				v14 = math.min(v14, lanes - 1)
				v13 = lane + v15 * v14
				if v13 < 1 or lanes < v13 or math.abs(v13 - clamped) >= 3 then
					v13 = clamped
					if v13 == lane then v13 = lane - v15 end
					if v13 < 1 or lanes < v13 then v13 = lane + v15 end
				end
			end
			v11.lane = math.clamp(v13, 1, lanes)
			v9 = pitch
			lane = v11.lane
			pitch = v11.pitch
			local v14 = math.min(v11.size, venue.maxChord, lanes)
			local clamped2 = math.clamp(v11.lane - v14 + 1, 1, lanes - v14 + 1)
			v11.laneList = {}
			for i = 0, v14 - 1 do
				v11.laneList[#v11.laneList + 1] = clamped2 + i
			end
		end
	end

	local gems = {}
	local groups = {}
	local set = {}
	local v9 = VBRhythmShared.SLIDES[venue2] or {}
	local index = 1
	local v10 = {}
	local v11 = -math.huge
	for i, v12 in ipairs(entries) do
		local evs = {}
		local minValue = math.huge
		local maxOff = -math.huge
		for _, note in ipairs(v12.notes) do
			evs[#evs + 1] = note.i
			set[note.i] = true
			minValue = math.min(minValue, (note.off or note.t) - note.t)
			maxOff = math.max(maxOff, note.off or note.t)
		end
		local v13 = entries[i + 1]
		local t2 = v13 and v13.t or math.huge
		minValue = math.min(minValue, t2 - v12.t - cfg.SUSTAIN_GAP_MS)
		local len = inst ~= 3 and cfg.SUSTAIN_MIN_MS <= minValue and minValue < math.huge and minValue or 0
		local phrase = (i - 1) % cfg.DRIVE_EVERY >= cfg.DRIVE_EVERY - cfg.DRIVE_LEN
			and (i - 1) // cfg.DRIVE_EVERY + 1
			or nil
		groups[#groups + 1] = { t = v12.t, evs = evs, gems = #v12.laneList, phrase = phrase }
		local v14 = inst ~= 3 and #v12.laneList == 1
		for _, lane in ipairs(v12.laneList) do
			gems[#gems + 1] = { t = v12.t, lane = lane, len = len, g = #groups, slideFrom = v14 and v10[i] or nil }
		end
		local v15 = gems[#gems]
		while index <= #ts and ts[index] < v12.t do
			index += 1
		end
		if not v14 or not (inst <= 2) or v15.slideFrom or not (v12.t - v11 >= cfg.SLIDE_EVERY_MS) then
			continue
		end

		if
			v9.joined
			and v13
			and #v13.laneList == 1
			and v13.laneList[1] ~= v15.lane
			and v13.pitch ~= v12.pitch
			and v13.t - cfg.SLIDE_JOIN_MS <= maxOff
			and math.abs(v13.pitch - v12.pitch) <= cfg.SLIDE_MAX_STEP
			and v13.t - v12.t >= cfg.SLIDE_MIN_MS
			and v13.t - v12.t <= cfg.SLIDE_MAX_MS
		then
			v15.len, v15.slideTo, v15.slideAt = v13.t - v12.t, v13.laneList[1], v13.t
			v10[i + 1] = #gems
			v11 = v13.t
		elseif
			v9.bend
			and len > 0
			and ts[index]
			and ts[index] - v12.t >= cfg.SLIDE_MIN_MS
			and ts[index] < v12.t + len - 60
		then
			local slideAt = ts[index]
			local v16 = v15.lane < lanes and v15.lane + 1 or v15.lane - 1
			local v17 = v12.t + len - slideAt
			v15.len = slideAt - v12.t
			v15.slideTo = v16
			v15.slideAt = slideAt
			v11 = slideAt
			groups[#groups + 1] = { t = slideAt, evs = {}, gems = 1, phrase = phrase }
			gems[#gems + 1] = {
				t = slideAt,
				lane = v16,
				len = cfg.SUSTAIN_MIN_MS <= v17 and v17 or 0,
				g = #groups,
				slideFrom = #gems,
			}
		end
	end

	local v12 = gems[#gems]

	local marks
	if type(p.sections) == "table" then
		marks = {}
		for _, section in ipairs(p.sections) do
			if
				type(section) == "table"
				and type(section.t) == "number"
				and type(section.name) == "string"
				and section.name ~= ""
			then
				marks[#marks + 1] = { t = section.t, name = string.upper(section.name):sub(1, 16) }
			end
		end
		table.sort(marks, function(a, b): boolean return a.t < b.t end)
		if #marks == 0 then marks = nil end
	end
	local v13 = {
		gems = gems, groups = groups, skip = set, lanes = lanes, venue = venue2, key = key2, inst = inst,
		endMs = v12 and v12.t + v12.len or 0, marks = marks,
	}
	v3[v4] = v13
	return v13
end

VBRhythmShared.DEFAULT_KEYS = { "D", "F", "J", "K", "L" }
VBRhythmShared.DEFAULT_SETTINGS = {
	keys = {
		guitar = VBRhythmShared.DEFAULT_KEYS,
		drums = VBRhythmShared.DEFAULT_KEYS,
		keys = VBRhythmShared.DEFAULT_KEYS,
	},
	stomp = "Space",
	speed = 6,
	letters = true,
	noFail = true,
	calm = false,
	offset = 0,
	fine = 0,
	camera = "AUDIENCE",
	bandVol = 0.8,
	partVol = 1,
	sfx = true,
	tips = true,
}

function VBRhythmShared.lookahead(value)
	return VBRhythmShared.CFG.LOOKAHEAD_MS + (6 - math.clamp(value or 6, 1, 10)) * 180
end
local v4 = {
	Escape = true,
	Return = true,
	Tab = true,
	Backspace = true,
	Slash = true,
	Unknown = true,
	LeftSuper = true,
	RightSuper = true,
}
function VBRhythmShared.keyAllowed(value)
	if type(value) ~= "string" or v4[value] then return false end
	local success, result = pcall(function() return Enum.KeyCode[value] end)
	return success and result ~= nil and result.Value < 1000
end
local function num(value, min, max, p) -- 5 equivalent calls inferred from this helper
	if type(value) ~= "number" or value ~= value then return p end
	return math.clamp(value, min, max)
end
function VBRhythmShared.cleanSettings(data)
	data = type(data) == "table" and data or {}
	local DEFAULT_SETTINGS = VBRhythmShared.DEFAULT_SETTINGS
	local result = { keys = {} }
	for k, key in pairs(DEFAULT_SETTINGS.keys) do
		local v5 = type(data.keys) == "table" and data.keys[k]
		local v6 = type(v5) == "table" and #v5 == 5
		local set = {}
		if v6 then
			for i = 1, 5 do
				if not VBRhythmShared.keyAllowed(v5[i]) or set[v5[i]] then
					v6 = false
					break
				end

				set[v5[i]] = true
			end
		end
		result.keys[k] = v6 and table.clone(v5) or table.clone(key)
	end
	result.stomp = VBRhythmShared.keyAllowed(data.stomp) and data.stomp or DEFAULT_SETTINGS.stomp
	for _, list in pairs(result.keys) do
		if table.find(list, result.stomp) then result.stomp = DEFAULT_SETTINGS.stomp end
	end
	result.speed = math.floor(num(data.speed, 1, 10, DEFAULT_SETTINGS.speed) + 0.5) -- inferred equivalent call
	result.offset = math.floor(num(data.offset, -300, 300, DEFAULT_SETTINGS.offset) + 0.5) -- inferred equivalent call
	result.fine = math.floor(num(data.fine, -200, 200, DEFAULT_SETTINGS.fine) + 0.5) -- inferred equivalent call
	result.bandVol = num(data.bandVol, 0, 1, DEFAULT_SETTINGS.bandVol) -- inferred equivalent call
	result.partVol = num(data.partVol, 0, 1, DEFAULT_SETTINGS.partVol) -- inferred equivalent call
	for _, v5 in ipairs({ "letters", "noFail", "calm", "sfx", "tips" }) do
		if type(data[v5]) == "boolean" then
			result[v5] = data[v5]
		else
			result[v5] = DEFAULT_SETTINGS[v5]
		end
	end
	result.camera = (data.camera == "AUDIENCE" or data.camera == "CONCERT" or data.camera == "BEHIND")
		and data.camera
		or DEFAULT_SETTINGS.camera
	return result
end

function VBRhythmShared.judge(value)
	local v5 = math.abs(value)
	for _, v6 in ipairs(VBRhythmShared.JUDGE) do
		if v5 <= v6.ms then return v6.name, v6.share end
	end
	return nil
end

function VBRhythmShared.multiplier(p): number
	return math.min(VBRhythmShared.CFG.MULT_MAX, 1 + p // VBRhythmShared.CFG.MULT_STEP)
end

function VBRhythmShared.grade(p)
	for _, grade in ipairs(VBRhythmShared.GRADES) do
		if grade[2] <= p then return grade[1] end
	end
	return "D"
end

VBRhythmShared.PAY = {
	SCORE_PER_COIN = 2000,
	FINISH = 5,
	MIN_SECONDS = 30,
	MIN_SHARE = 0.5,
	GIG_MAX = 100,
	DAILY_MAX = nil,
}
function VBRhythmShared.payFor(value, p): number
	local v5 = math.floor(math.max(0, value or 0) / VBRhythmShared.PAY.SCORE_PER_COIN)
	if p then v5 += VBRhythmShared.PAY.FINISH end
	return math.min(VBRhythmShared.PAY.GIG_MAX, v5)
end
VBRhythmShared.MAX_FAVS = 200
VBRhythmShared.JOIN_LEAD_MS = 2500
VBRhythmShared.MAX_RECENT = 12
VBRhythmShared.TOP_SIZE = 10

function VBRhythmShared.songKey(text)
	local v5 = 5381
	for i = 1, #text do
		v5 = (v5 * 33 + string.byte(text, i)) % 4294967296
	end
	return text:gsub("[^%w]", ""):sub(1, 24) .. "_" .. string.format("%08x", v5)
end

return VBRhythmShared