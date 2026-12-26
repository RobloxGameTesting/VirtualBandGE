local VBSettings = {}

VBSettings.VERSION = 1
VBSettings.TUNING_COUNT = 6
VBSettings.TONE_COUNT = 12
VBSettings.GUITAR_TONE_COUNT = 5
VBSettings.PHIN_TONE_FIRST = 6
VBSettings.PHIN_TONE_LAST = 7
VBSettings.PHIN_TUNING_COUNT = 4
VBSettings.VOLUME_MIN = 0.1
VBSettings.VOLUME_MAX = 1.5
VBSettings.MAX_ACTIVE_PEDALS = 6
VBSettings.UI_SIZE_COUNT = 3

VBSettings.GAME_KEYS = {
	"potato",
	"lights",
	"fx",
	"shadows",
	"motion",
	"tags",
	"fps",
	"slowTip",
	"reduceMotion",
	"uiSound",
}

VBSettings.GAME_NUMS = { accent = { 1, 8 }, mine = { 0, 150 }, others = { 0, 150 }, ambience = { 0, 150 } }
VBSettings.PEDAL_SETS = 6
VBSettings.PEDAL_PAINTS = 10
VBSettings.PEDALS = {
	{
		id = "dist",
		n = 3,
		caps = { 0.6, 0.83, 1 },
		add = { [2] = 0.67, [3] = 1 },
	}, {
		id = "chorus",
		n = 3,
		caps = { 0.33, 0.7, 0.14 },
	}, {
		id = "flange",
		n = 3,
		caps = { 0.8, 0.8, 0.6 },
	}, {
		id = "trem",
		n = 3,
		add = { [3] = 0.5 },
	}, {
		id = "delay",
		n = 3,
		caps = { 1, 0.84 },
	}, {
		id = "reverb",
		n = 3,
		add = { [3] = 1 },
	}, { id = "whammy", n = 3, paid = true },
	{ id = "wah", n = 2, paid = true },
	{
		id = "octave",
		n = 2,
		paid = true,
		caps = { 0.8 },
	}, {
		id = "fuzz",
		n = 2,
		paid = true,
		caps = { 0.33 },
	}, {
		id = "comp",
		n = 2,
		paid = true,
		caps = { 1, 0.5 },
	}, {
		id = "eq",
		n = 3,
		paid = true,
		caps = { 0.83, 0.83, 0.83 },
	}, {
		id = "drive",
		n = 3,
		paid = true,
		caps = { 0.5, 1, 1 },
		add = { [3] = 1 },
	}, { id = "stutter", n = 3, paid = true },
	{
		id = "harmony",
		n = 2,
		paid = true,
		caps = { 1, 0.6 },
	}, { id = "shimmer", n = 3, paid = true, caps = { 1, 0.8, 0.5 } },

	{
		id = "phaser",
		n = 3,
		paid = true,
		caps = { 0.6, 0.6, 0.487 },
	}, { id = "swell", n = 1, paid = true },
	{ id = "gate", n = 2, paid = true },

	{
		id = "freeze",
		n = 4,
		paid = true,
		add = { [2] = 0.8, [3] = 0.05, [4] = 0.1 },
	}, { id = "looper", n = 5, paid = true, add = { [2] = 0.8, [3] = 0.5, [4] = 0.4, [5] = 0.5 } },
}

VBSettings.DEFAULT_ORDER = {
	"dist",
	"chorus",
	"flange",
	"trem",
	"delay",
	"reverb",
	"stutter",
	"shimmer",
	"eq",
	"wah",
	"fuzz",
	"drive",
	"comp",
	"phaser",
}
VBSettings.HOLD_PEDALS = { wah = true, whammy = true, stutter = true, freeze = true }

function VBSettings.fullOrder(list)
	local set = {}
	local set2 = {}
	local result = {}
	for _, v in ipairs(VBSettings.DEFAULT_ORDER) do
		set[v] = true
	end
	if type(list) == "table" then
		for i = 1, #VBSettings.DEFAULT_ORDER * 2 do
			local item = list[i]
			if type(item) == "string" and set[item] and not set2[item] then
				set2[item] = true
				result[#result + 1] = item
			end
		end
	end
	for _, v in ipairs(VBSettings.DEFAULT_ORDER) do
		if not set2[v] then result[#result + 1] = v end
	end
	return result
end

function VBSettings.orderText(p)
	local v = {}
	for i, pedal in ipairs(VBSettings.PEDALS) do
		v[pedal.id] = i
	end
	local v2 = { "0" }
	for _, v3 in ipairs(VBSettings.fullOrder(p)) do
		v2[#v2 + 1] = tostring(v[v3])
	end
	return table.concat(v2, ",")
end

function VBSettings.orderFromText(value)
	local ids = {}
	if type(value) == "string" then
		local parts = value:split(",")
		for i = 2, math.min(#parts, 40) do
			local pedal = VBSettings.PEDALS[tonumber(parts[i]) or 0]
			if pedal then ids[#ids + 1] = pedal.id end
		end
	end
	return VBSettings.fullOrder(ids)
end

local function isNum(value): boolean -- 17 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end
local function isInt(value, lo, hi) -- 16 equivalent calls inferred from this helper
	return isNum(value) and value % 1 == 0 and lo <= value and value <= hi -- inferred equivalent call
end
local function round2(p): number -- 9 equivalent calls inferred from this helper
	return math.floor(p * 100 + 0.5) / 100
end

function VBSettings.clampPedalText(value)
	local parts = value:split(";")
	for i, pedal in ipairs(VBSettings.PEDALS) do
		local part = parts[i]
		if part and #part > 0 then
			local parts2 = part:split(",")
			local values = { parts2[1] == "1" and "1" or "0" }
			for j = 1, pedal.n do
				local v = tonumber(parts2[j + 1]) or pedal.add and pedal.add[j] or 0
				if v ~= v then v = 0 end
				values[#values + 1] = string.format("%.2f", math.clamp(v, 0, pedal.caps and pedal.caps[j] or 1))
			end
			parts[i] = table.concat(values, ",")
		end
	end
	local count = #VBSettings.PEDALS
	for i = 1, count do
		parts[i] = parts[i] or ""
	end
	local orderText = VBSettings.orderText(VBSettings.orderFromText(parts[count + 1]))
	for i = #parts, count + 1, -1 do
		parts[i] = nil
	end
	parts[count + 1] = orderText
	return VBSettings.limitActive(table.concat(parts, ";"))
end

function VBSettings.limitActive(value)
	local parts = value:split(";")
	local count = 0
	for i = 1, #VBSettings.PEDALS do
		local part = parts[i]
		if part and part:sub(1, 1) == "1" then
			count += 1
			if VBSettings.MAX_ACTIVE_PEDALS < count then parts[i] = "0" .. part:sub(2) end
		end
	end
	return table.concat(parts, ";")
end

local VB_Drums = script.Parent:FindFirstChild("VB_Drums")
local v

if VB_Drums then
	local success, result = pcall(require, VB_Drums)
	v = success and result or nil
end

local function sanitizeDrums(drums)
	if type(drums) ~= "table" or not v then return nil end
	local result = {}
	if type(drums.kit) == "string" and v.KITS[drums.kit] then result.kit = drums.kit end
	if type(drums.pattern) == "string" and v.PATTERN_BY_ID[drums.pattern] then
		result.pattern = drums.pattern
	end
	if isNum(drums.bpm) then -- inferred equivalent call
		result.bpm = math.floor(math.clamp(drums.bpm, v.MIN_BPM, v.MAX_BPM) + 0.5)
	end
	if type(drums.hatsRight) == "boolean" then result.hatsRight = drums.hatsRight end
	if drums.look == "real" or drums.look == "glass" then result.look = drums.look end
	for _, v2 in ipairs({
		"ghostKey",
		"accentKey",
	}) do
		local v3 = drums[v2]
		if type(v3) == "string" and #v3 <= 24 and v.keyFromName(v3) then result[v2] = v3 end
	end
	if isNum(drums.layoutV) then -- inferred equivalent call
		result.layoutV = math.floor(math.clamp(drums.layoutV, 0, 99))
	end
	if type(drums.keys) == "table" then
		local keys = {}
		for k, key in pairs(drums.keys) do
			local v2 = type(k) == "string" and v.INDEX[k]
			if v2 and type(key) == "table" then
				local v3 = {}
				for i = 1, #v.PADS[v2].keys do
					local v4 = key[i]
					if type(v4) ~= "string" or not (#v4 <= 24 and v.keyFromName(v4)) then
						break
					end
					v3[#v3 + 1] = v4
				end
				if #v3 > 0 then keys[k] = v3 end
			end
		end
		result.keys = keys
	end
	if type(drums.layout) == "table" then
		local layout = {}
		for k, v2 in pairs(drums.layout) do
			local v3 = tonumber(k)
			if not (v3 and v3 % 1 == 0 and v3 >= 1 and v3 <= v.MAX_LAYOUT_PADS) then
				continue
			end
			if not (type(v2) == "table" and isNum(v2.x) and isNum(v2.y)) then -- inferred equivalent call
				continue
			end
			layout[tostring(v3)] = {
				x = round2(math.clamp(v2.x, -40, 1000)), y = round2(math.clamp(v2.y, -40, 700)), -- inferred equivalent call
				s = isNum(v2.s) and round2(math.clamp(v2.s, 0.6, 1.6)) or nil, -- inferred equivalent call
			}
		end
		result.layout = layout
	end
	if type(drums.added) == "table" then
		local added = {}
		local v2 = (v.MAX_PADS or 24) - (v.PHONE_BASE_PADS or 16)
		for _, v3 in ipairs(drums.added) do
			if v2 <= #added then
				break
			end
			if
				type(v3) ~= "table"
				or type(v3.piece) ~= "string"
				or not (v.INDEX[v3.piece] and isNum(v3.x) and isNum(v3.y)) -- inferred equivalent call
			then
				continue
			end
			added[#added + 1] = {
				piece = v3.piece, x = round2(math.clamp(v3.x, -40, 1000)), y = round2(math.clamp(v3.y, -40, 700)), -- inferred equivalent call
				s = isNum(v3.s) and round2(math.clamp(v3.s, 0.6, 1.6)) or nil, -- inferred equivalent call
			}
		end
		result.added = added
	end
	return result
end

local VB_Chords = script.Parent:FindFirstChild("VB_Chords")
local selected

if VB_Chords then
	local success, result = pcall(require, VB_Chords)
	selected = success and result or nil
end

VBSettings.FEEL_DEFAULT = {
	legato = 0,
	gap = 160,
	pinch = true,
	mute = 2,
	rel = 0.45,
	scr = 0.6,
	str = 0.5,
	vib = 0.3,
	sct = 0.55,
	human = 0.4,
	chordStop = false,
	bstyle = 0,
}
local v2 = { "rel", "scr", "str", "vib", "sct", "human" }

function VBSettings.sanitizeFeel(data)
	local FEEL_DEFAULT = VBSettings.FEEL_DEFAULT
	local clone = table.clone(FEEL_DEFAULT)
	if type(data) ~= "table" then return clone end
	if isInt(data.legato, 0, 2) then -- inferred equivalent call
		clone.legato = data.legato
	end
	if isNum(data.gap) then -- inferred equivalent call
		clone.gap = math.floor(math.clamp(data.gap, 80, 250) + 0.5)
	end
	if type(data.pinch) == "boolean" then clone.pinch = data.pinch end
	if isInt(data.mute, 1, 3) then -- inferred equivalent call
		clone.mute = data.mute
	end
	for _, v3 in ipairs(v2) do
		if isNum(data[v3]) then -- inferred equivalent call
			clone[v3] = round2(math.clamp(data[v3], 0, 1)) -- inferred equivalent call
		end
	end
	if type(data.chordStop) == "boolean" then clone.chordStop = data.chordStop end
	if isInt(data.bstyle, 0, 2) then -- inferred equivalent call
		clone.bstyle = data.bstyle
	end
	return clone
end

function VBSettings.feelText(data): string
	data = VBSettings.sanitizeFeel(data)
	return string.format(
		"%d,%d,%d,%d,%.2f,%.2f,%.2f,%.2f,%.2f,%d",
		data.legato,
		data.gap,
		data.pinch and 1 or 0,
		data.mute,
		data.rel,
		data.scr,
		data.str,
		data.vib,
		data.sct,
		data.bstyle
	)
end

function VBSettings.parseFeelText(value)
	if type(value) ~= "string" or #value > 80 or not value:match("^[%d%.,]+$") then return nil end
	local parts = value:split(",")
	return VBSettings.sanitizeFeel({
		legato = tonumber(parts[1]), gap = tonumber(parts[2]), pinch = parts[3] == "1", mute = tonumber(parts[4]),
		rel = tonumber(parts[5]), scr = tonumber(parts[6]), str = tonumber(parts[7]), vib = tonumber(parts[8]), sct = tonumber(parts[9]), bstyle = tonumber(parts[10]),
	})
end

VBSettings.EASY_SCALES = {
	"major",
	"majpent",
	"natminor",
	"minpent",
	"blues",
	"dorian",
	"mixolydian",
	"phrygian",
	"harmminor",
	"lydian",
}
local function sanitizeEasy(easy)
	local v3 = {}
	if type(easy) ~= "table" then return v3 end
	if easy.mode == "easy" or easy.mode == "pro" then v3.mode = easy.mode end
	if easy.strum == "easy" or easy.strum == "pro" then v3.strum = easy.strum end
	if type(easy.seen) == "boolean" then v3.seen = easy.seen end
	if isInt(easy.touch, 0, 2) then -- inferred equivalent call
		v3.touch = easy.touch
	end
	if isInt(easy.key, 0, 11) then -- inferred equivalent call
		v3.key = easy.key
	end
	if type(easy.scale) == "string" and table.find(VBSettings.EASY_SCALES, easy.scale) then
		v3.scale = easy.scale
	end
	if type(easy.pos) == "table" then
		v3.pos = {}
		for _, v4 in ipairs({
			"drums",
			"guitar",
		}) do
			local po = easy.pos[v4]
			local v5 = {}
			for _, v6 in ipairs({
				"p1",
				"p2",
				"p3",
				"p4",
				"p5",
				"p6",
				"p7",
				"p8",
				"p9",
				"p10",
				"c1",
				"c2",
				"c3",
				"c4",
				"c5",
				"c6",
				"c7",
				"c8",
				"mute",
				"strings",
			}) do
				local v7 = type(po) == "table" and po[v6]
				if type(v7) == "table" and isNum(v7[1]) and isNum(v7[2]) and isNum(v7[3]) then -- inferred equivalent call
					v5[v6] = {
						math.clamp(math.round(v7[1] * 1000) / 1000, -1, 1),
						math.clamp(math.round(v7[2] * 1000) / 1000, -1, 1),
						math.clamp(math.round(v7[3] * 10) / 10, 0.5, 1.8),
					}
				end
			end
			if next(v5) then v3.pos[v4] = v5 end
		end
	end
	return v3
end

function VBSettings.sanitize(data)
	local v3 = {}
	if type(data) ~= "table" then return v3 end
	if isInt(data.tuning, 1, VBSettings.TUNING_COUNT) then -- inferred equivalent call
		v3.tuning = data.tuning
	end

	if isInt(data.tone, 1, VBSettings.GUITAR_TONE_COUNT) or data.tone == 9 or data.tone == 11 then -- inferred equivalent call
		v3.tone = data.tone
	end
	if data.acousticTone == 8 or data.acousticTone == 10 then
		v3.acousticTone = data.acousticTone
	end
	if isInt(data.phinTone, VBSettings.PHIN_TONE_FIRST, VBSettings.PHIN_TONE_LAST) then -- inferred equivalent call
		v3.phinTone = data.phinTone
	end
	if isInt(data.phinTuning, 1, VBSettings.PHIN_TUNING_COUNT) then -- inferred equivalent call
		v3.phinTuning = data.phinTuning
	end
	if type(data.stringTune) == "table" then
		local stringTune = {}
		for i = 1, 6 do
			local v4 = data.stringTune[i]
			if not isInt(v4, -50, 50) then -- inferred equivalent call
				stringTune = nil
				break
			end

			stringTune[i] = v4
		end
		if stringTune then
			local v4 = data.stringTune[7]
			local v5 = isInt(v4, -50, 50) and v4 or 0 -- inferred equivalent call
			stringTune[7] = v5
			v3.stringTune = stringTune
		end
	end
	if isInt(data.uiSize, 1, VBSettings.UI_SIZE_COUNT) then -- inferred equivalent call
		v3.uiSize = data.uiSize
	end
	if isInt(data.phoneSize, 1, VBSettings.UI_SIZE_COUNT) then -- inferred equivalent call
		v3.phoneSize = data.phoneSize
	end
	if data.neck == "slide" or data.neck == "classic" then v3.neck = data.neck end
	if data.pianoLayout == "phone" or data.pianoLayout == "full" or data.pianoLayout == "all" then
		v3.pianoLayout = data.pianoLayout
	end

	if isNum(data.pianoKeySize) then -- inferred equivalent call
		v3.pianoKeySize = math.floor(math.clamp(data.pianoKeySize, 0.7, 1.4) * 10 + 0.5) / 10
	end
	if type(data.autoPlug) == "boolean" then v3.autoPlug = data.autoPlug end
	if isInt(data.bassStrings, 4, 6) then -- inferred equivalent call
		v3.bassStrings = data.bassStrings
	end
	if data.ampTip == true then v3.ampTip = true end
	local drums = sanitizeDrums(data.drums)
	if drums then v3.drums = drums end
	if type(data.strum) == "table" and selected then
		v3.strum = selected.sanitizeConfig(data.strum)
	end
	if type(data.feel) == "table" then v3.feel = VBSettings.sanitizeFeel(data.feel) end
	if isNum(data.volume) then -- inferred equivalent call
		v3.volume = round2(math.clamp(data.volume, VBSettings.VOLUME_MIN, VBSettings.VOLUME_MAX)) -- inferred equivalent call
	end
	if type(data.pedals) == "table" then
		local valuesByKey = {}
		for _, pedal in ipairs(VBSettings.PEDALS) do
			local v4 = data.pedals[pedal.id]
			if type(v4) == "table" and type(v4.on) == "boolean" and type(v4.k) == "table" then
				if pedal.id == "looper" and #v4.k == 3 and v4.k[3] == 0 then
					v4 = { on = v4.on, k = { v4.k[1], v4.k[2] } }
				end
				local v5 = {}
				local flag = true
				for i = 1, pedal.n do
					local v6 = v4.k[i]
					if v6 == nil and pedal.add then v6 = pedal.add[i] end
					if isNum(v6) then -- inferred equivalent call
						v5[i] = round2(math.clamp(v6, 0, pedal.caps and pedal.caps[i] or 1)) -- inferred equivalent call
					else
						flag = false
						break
					end
				end
				if flag then valuesByKey[pedal.id] = { on = v4.on, k = v5 } end
			end
		end
		local count = 0
		for _, pedal in ipairs(VBSettings.PEDALS) do
			local v4 = valuesByKey[pedal.id]
			if v4 and v4.on then
				count += 1
				if VBSettings.MAX_ACTIVE_PEDALS < count then v4.on = false end
			end
		end
		if next(valuesByKey) ~= nil then v3.pedals = valuesByKey end
	end
	if type(data.pedalOrder) == "table" then
		v3.pedalOrder = VBSettings.fullOrder(data.pedalOrder)
	end
	if type(data.game) == "table" then
		local Game = {}
		for _, gameKey in ipairs(VBSettings.GAME_KEYS) do
			if type(data.game[gameKey]) == "boolean" then Game[gameKey] = data.game[gameKey] end
		end
		for k, gameNum in pairs(VBSettings.GAME_NUMS) do
			if isInt(data.game[k], gameNum[1], gameNum[2]) then -- inferred equivalent call
				Game[k] = data.game[k]
			end
		end
		v3.game = Game
	end
	if type(data.sax) == "table" then
		local VB_Sax = require(script.Parent.VB_Sax)
		local sax = {}
		if data.sax.layout == "classic" or data.sax.layout == "rows" then
			sax.layout = data.sax.layout
		end
		if data.sax.labels == "both" or data.sax.labels == "notes" then
			sax.labels = data.sax.labels
		end
		sax.keys = VB_Sax.rowsKeys(data.sax.keys)
		if next(sax) ~= nil then v3.sax = sax end
	end
	if type(data.bag) == "table" and type(data.bag.pins) == "table" then
		local pins = {}
		for i = 1, 4 do
			local pin = data.bag.pins[i]
			if type(pin) == "string" and #pin > 0 and #pin <= 50 and not table.find(pins, pin) then
				pins[#pins + 1] = pin
			end
		end
		v3.bag = { pins = pins }
	end
	local easy = sanitizeEasy(data.easy)
	if next(easy) ~= nil then v3.easy = easy end
	if type(data.pedalSets) == "table" then
		local pedalSets = {}
		for i = 1, VBSettings.PEDAL_SETS do
			local pedalSet = data.pedalSets[tostring(i)]
			if pedalSet == "" then
				pedalSets[tostring(i)] = ""
			elseif type(pedalSet) == "string" and #pedalSet <= 700 and pedalSet:match("^[%d%.,;]+$") then
				pedalSets[tostring(i)] = VBSettings.clampPedalText(pedalSet)
			end
		end
		if next(pedalSets) ~= nil then v3.pedalSets = pedalSets end
	end
	if type(data.pedalPaint) == "table" then
		local pedalPaint = {}
		for _, pedal in ipairs(VBSettings.PEDALS) do
			if isInt(data.pedalPaint[pedal.id], 0, VBSettings.PEDAL_PAINTS) then -- inferred equivalent call
				pedalPaint[pedal.id] = data.pedalPaint[pedal.id]
			end
		end
		if next(pedalPaint) ~= nil then v3.pedalPaint = pedalPaint end
	end
	if type(data.pedalHold) == "table" then
		local pedalHold = {}
		for k in pairs(VBSettings.HOLD_PEDALS) do
			pedalHold[k] = data.pedalHold[k] == true
		end
		v3.pedalHold = pedalHold
	end
	return v3
end

function VBSettings.merge(options, options2)
	options = options or {}
	options2 = options2 or {}
	local result = { v = VBSettings.VERSION }
	for _, v3 in ipairs({
		"tuning",
		"tone",
		"acousticTone",
		"phinTone",
		"phinTuning",
		"volume",
		"uiSize",
		"phoneSize",
		"autoPlug",
		"ampTip",
		"bassStrings",
		"pianoLayout",
		"pianoKeySize",
		"neck",
	}) do
		if options2[v3] ~= nil then
			result[v3] = options2[v3]
		else
			result[v3] = options[v3]
		end
	end
	local stringTune = options2.stringTune or options.stringTune
	if stringTune then result.stringTune = table.clone(stringTune) end
	local feel = options2.feel or options.feel
	if feel then result.feel = VBSettings.sanitizeFeel(feel) end
	if selected and (options2.strum or options.strum) then
		result.strum = selected.sanitizeConfig(options2.strum or options.strum)
	end
	if options.drums or options2.drums then
		local clones = {}
		for _, v3 in ipairs({ options.drums or {}, options2.drums or {} }) do
			for k, v4 in pairs(v3) do
				clones[k] = type(v4) == "table" and table.clone(v4) or v4
			end
		end
		result.drums = clones
	end
	local pedals = {}
	for _, pedal in ipairs(VBSettings.PEDALS) do
		local v3 = options2.pedals and options2.pedals[pedal.id] or options.pedals and options.pedals[pedal.id]
		if v3 then pedals[pedal.id] = { on = v3.on, k = table.clone(v3.k) } end
	end
	if next(pedals) ~= nil then result.pedals = pedals end
	local pedalOrder = options2.pedalOrder or options.pedalOrder
	if pedalOrder then result.pedalOrder = table.clone(pedalOrder) end
	local pedalHold = options2.pedalHold or options.pedalHold
	if pedalHold then result.pedalHold = table.clone(pedalHold) end
	for _, v3 in ipairs({
		"pedalSets",
		"pedalPaint",
		"easy",
		"sax",
		"bag",
	}) do
		if options[v3] or options2[v3] then
			local v4 = {}
			for _, v5 in ipairs({ options[v3] or {}, options2[v3] or {} }) do
				for k, v6 in pairs(v5) do
					v4[k] = v6
				end
			end
			result[v3] = v4
		end
	end
	if options.game or options2.game then
		local Game = {}
		for _, v3 in ipairs({ options.game or {}, options2.game or {} }) do
			for k, v4 in pairs(v3) do
				Game[k] = v4
			end
		end
		result.game = Game
	end
	return result
end

function VBSettings.matchesPedals(list): boolean
	if #list ~= #VBSettings.PEDALS then return false end
	for i, pedal in ipairs(VBSettings.PEDALS) do
		if list[i].id ~= pedal.id or #list[i].params ~= pedal.n then return false end
	end
	return true
end

return VBSettings