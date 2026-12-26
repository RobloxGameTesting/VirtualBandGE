local require2 = require
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_DrumShopLooks = require2(ReplicatedStorage:WaitForChild("VB_DrumShopLooks"))
local VB_Drums = require(script.Parent:WaitForChild("VB_Drums"))
local VBDrumKits = {}

VBDrumKits.VERSION = 2
VBDrumKits.MAX_KITS = 10
VBDrumKits.MAX_PARTS = 40
VBDrumKits.MAX_SLOTS = 48
VBDrumKits.NAME_LEN = 24
VBDrumKits.BOX = { x = { -10, 10 }, y = { 0, 11 }, z = { -10, 7 } }
VBDrumKits.SIZE = { 0.6, 1.6 }
VBDrumKits.DEPTH = { 0.5, 2 }

VBDrumKits.ARTS = {
	kick = { { "KICK", "Kick" } },
	snare = { { "HIT", "Snare" }, { "RIM", "SnareSide" } },
	tom = { { "HIT", "Tom1" } },
	floortom = { { "HIT", "Tom3" } },
	hihat = { { "CLOSED", "HiHatClosed" }, { "OPEN", "HiHatOpen" } },
	crash = { { "HIT", "CrashLeft" } },
	ride = { { "EDGE", "Ride" }, { "BELL", "RideBell" } },
	splash = { { "HIT", "Splash" } },
	china = { { "HIT", "China" } },
	fx = { { "HIT", "China" } },
	percussion = { { "HIT", "Cowbell" } },
	pedal = {}, stand = {}, throne = {},
}
VBDrumKits.CATS = {
	{ "kick", "KICKS" }, { "snare", "SNARES" }, { "tom", "RACK TOMS" }, { "floortom", "FLOOR TOMS" }, {
		"hihat",
		"HI-HATS",
	}, { "crash", "CRASHES" },
	{ "ride", "RIDES" }, { "splash", "SPLASHES" }, { "china", "CHINAS" }, { "fx", "FX + STACKS" }, {
		"percussion",
		"PERCUSSION",
	},
	{ "pedal", "PEDALS" }, { "stand", "STANDS" }, { "throne", "THRONES" },
}
VBDrumKits.DRUMS = { kick = true, snare = true, tom = true, floortom = true }
VBDrumKits.CYMBALS = { hihat = true, crash = true, ride = true, splash = true, china = true, fx = true }

VBDrumKits.MODELS = {
	{ id = "kick_studio", cat = "kick", name = "Studio 22", y = 1.72, head = 1.13 },
	{ id = "kick_vintage", cat = "kick", name = "Vintage 22", y = 1.72, head = 0.96 },
	{ id = "epad_kick", cat = "kick", name = "Electronic Kick", y = 1.44, head = 0.18 },
	{ id = "epad_snare", cat = "snare", name = "Electronic Snare", y = 3.75, hold = "tom" },
	{ id = "snare_steel", cat = "snare", name = "Steel 14", y = 3.66 },
	{ id = "snare_wood", cat = "snare", name = "Birch 14", y = 3.66 },
	{ id = "snare_piccolo", cat = "snare", name = "Piccolo 13", y = 3.75 },
	{ id = "tom_rack", cat = "tom", name = "Rack Tom", y = 4.35 },
	{ id = "epad_drum", cat = "tom", name = "Electronic Pad", y = 4.35 },
	{ id = "epad_floor", cat = "floortom", name = "Electronic Low Pad", y = 3.6, hold = "tom" },
	{ id = "tom_floor", cat = "floortom", name = "Floor Tom", y = 2.56 },
	{ id = "hat_14", cat = "hihat", name = "Hi-Hat 14", y = 5.3 },
	{ id = "hat_13", cat = "hihat", name = "Hi-Hat 13", y = 5.3 },
	{ id = "epad_hat", cat = "hihat", name = "Electronic Hat", y = 5.2 },
	{ id = "epad_crash", cat = "crash", name = "Electronic Crash", y = 5.9 },
	{ id = "epad_ride", cat = "ride", name = "Electronic Ride", y = 5 },
	{ id = "epad_splash", cat = "splash", name = "Electronic Splash", y = 6.2 },
	{ id = "epad_china", cat = "china", name = "Electronic China", y = 5.9 },
	{ id = "crash_16", cat = "crash", name = "Crash 16", y = 6.2 },
	{ id = "crash_18", cat = "crash", name = "Crash 18", y = 6.2 },
	{ id = "crash_20", cat = "crash", name = "Crash 20", y = 6.2 },
	{ id = "ride_20", cat = "ride", name = "Ride 20", y = 5 },
	{ id = "ride_22", cat = "ride", name = "Ride 22", y = 5 },
	{ id = "splash_08", cat = "splash", name = "Splash 8", y = 6.4 },
	{ id = "splash_10", cat = "splash", name = "Splash 10", y = 6.4 },
	{ id = "china_16", cat = "china", name = "China 16", y = 6 },
	{ id = "china_18", cat = "china", name = "China 18", y = 6 },
	{ id = "fx_perforated_18", cat = "fx", name = "Holey Crash 18", y = 6 },
	{ id = "fx_slot_16", cat = "fx", name = "Slot FX 16", y = 6, voice = "Splash" },
	{ id = "stack_10", cat = "fx", name = "Stack 10", y = 5.8, voice = "HiHatClosed" },
	{ id = "cowbell", cat = "percussion", name = "Cowbell", y = 4.2 },
	{ id = "tambourine", cat = "percussion", name = "Tambourine", y = 4.6, own = "Perc.Tambourine" },
	{ id = "woodblock", cat = "percussion", name = "Wood Block", y = 4.4, own = "Perc.Woodblock" },
	{ id = "triangle", cat = "percussion", name = "Triangle", y = 5, own = "Perc.Triangle" },
	{ id = "shaker", cat = "percussion", name = "Shaker", y = 4.4, own = "Perc.Shaker" },
	{ id = "pedal_single", cat = "pedal", name = "Kick Pedal", y = 0 },
	{ id = "pedal_double", cat = "pedal", name = "Double Pedal", y = 0 },
	{ id = "rack_bar", cat = "stand", name = "Rack Bar", y = 0 },
	{ id = "stand_cymbal", cat = "stand", name = "Cymbal Stand", y = 5.5 },
	{ id = "snare_basket", cat = "stand", name = "Snare Stand", y = 3.2 },
	{ id = "throne_round", cat = "throne", name = "Round Throne", y = 0 },
	{ id = "throne_saddle", cat = "throne", name = "Saddle Throne", y = 0 },
}
VBDrumKits.MODEL = {}
for i, model in ipairs(VBDrumKits.MODELS) do
	model.order = i
	VBDrumKits.MODEL[model.id] = model
end

VBDrumKits.EXTRA_SOUNDS = {
	["Perc.Tambourine"] = { 90923247311288, "Tambourine", 0.8, 1.5 }, ["Perc.TambourineShake"] = {
		111369047139457,
		"Tambourine Shake",
		0.8,
		1.5,
	},
	["Perc.Shaker"] = { 130829572092429, "Shaker", 0.8, 1 }, ["Perc.Triangle"] = { 104830199716194, "Triangle", 0.8, 3 },
	["Perc.Woodblock"] = { 74334077600742, "Wood Block", 0.8, 1 }, ["Perc.HatPedal"] = {
		101585218860225,
		"Hi-Hat Foot",
		0.5,
		0.6,
	},
}

function VBDrumKits.sound(key)
	local extraSound = VBDrumKits.EXTRA_SOUNDS[key]
	if extraSound then
		return extraSound[1], { id = "Perc", volume = extraSound[3], max = extraSound[4] }, extraSound[2], 1
	end
	local match, v = tostring(key):match("^(%w+)%.(%w+)$")
	local v2 = match and VB_Drums.KITS[match]
	local v3 = v and VB_Drums.INDEX[v]
	if not (v2 and v3) then return nil end
	return
		v2.samples and v2.samples[v] or VB_Drums.PADS[v3].sample,
		VB_Drums.PADS[v3],
		v2.name .. " " .. v,
		v2.gain and v2.gain[v] or 1
end

local v = {
	{ "KICKS", "Kick" }, { "SNARES", "Snare" }, { "SIDE STICKS", "SnareSide" }, { "HIGH TOMS", "Tom1" }, {
		"MID TOMS",
		"Tom2",
	}, { "LOW TOMS", "Tom3" },
	{ "CLOSED HATS", "HiHatClosed" }, { "OPEN HATS", "HiHatOpen" }, { "CRASHES", "CrashLeft", "CrashRight" }, {
		"RIDES",
		"Ride",
	}, { "RIDE BELLS", "RideBell" },
	{ "SPLASHES", "Splash" }, { "CHINAS", "China" }, { "PERCUSSION", "Cowbell" },
}
function VBDrumKits.soundLibrary()
	local result = {}
	for _, v2 in ipairs(v) do
		local v3 = { group = v2[1] }
		local soundSet = {}
		for i = 2, #v2 do
			for _, v4 in ipairs(VB_Drums.KIT_ORDER) do
				local v5 = v4 .. "." .. v2[i]
				local sound, _, v6 = VBDrumKits.sound(v5)
				if sound and not soundSet[sound] then
					soundSet[sound] = true
					local v7 = #v3 + 1
					v3[v7] = { v5, v6 }
				end
			end
		end
		if v2[1] == "PERCUSSION" then
			local v4 = {}
			for k in pairs(VBDrumKits.EXTRA_SOUNDS) do
				v4[#v4 + 1] = k
			end
			table.sort(v4)
			for _, v5 in ipairs(v4) do
				local v6 = #v3 + 1
				v3[v6] = { v5, VBDrumKits.EXTRA_SOUNDS[v5][2] }
			end
		end
		result[#result + 1] = v3
	end
	return result
end

function VBDrumKits.slots(node)
	local result = {}
	local count = 0
	local v2 = (node.v or 1) < 2
	for i, child in ipairs(node.c) do
		local v3 = VBDrumKits.MODEL[child.m]
		for j, v4 in ipairs(v3 and VBDrumKits.ARTS[v3.cat] or {}) do
			local v5 = child.a and child.a[j] or {}
			local pad = v4[2]
			if v3.cat == "tom" then
				count += 1
				if count > 1 then pad = "Tom2" end
			elseif v3.cat == "crash" and child.p[1] > 0 then
				pad = "CrashRight"
			end
			if #result < VBDrumKits.MAX_SLOTS then
				result[#result + 1] = {
					c = child,
					i = i,
					art = j,
					pad = pad,
					name = v4[1],
					own = not v2 and v5.sn or v3.own,
					voice = v3.voice or pad,
					keys = v5.k or {},
					t = v5.t,
				}
			end
		end
	end
	return result
end

local v2 = {
	Tom1 = { "Tom2", "Tom3" }, Tom2 = { "Tom1", "Tom3" }, Tom3 = { "Tom2", "Tom1" }, CrashLeft = { "CrashRight" }, CrashRight = { "CrashLeft" },
	China = { "CrashRight", "CrashLeft" }, Splash = { "CrashLeft", "CrashRight" }, SnareSide = { "Snare" }, RideBell = { "Ride" },
}
function VBDrumKits.slotSound(p, value)
	return p.own or (VB_Drums.KIT_ORDER[value or 1] or VB_Drums.KIT_ORDER[1]) .. "." .. p.voice
end

function VBDrumKits.resolve(list, key, p)
	local v3
	for _, item in ipairs(list) do
		if item.pad == key then
			if item.c.u == p then return item end
			v3 = v3 or item
		end
	end
	if v3 or p then return v3 end
	for _, v4 in ipairs(v2[key] or {}) do
		for _, item in ipairs(list) do
			if item.pad == v4 then return item end
		end
	end
	return nil
end

local v3 = {
	"Q", "T", "Y", "P", "L", "Period", "Semicolon", "Quote", "LeftBracket", "RightBracket", "One", "Two", "Three", "Four", "Five", "Six", "Seven",
	"Eight", "Nine", "Zero", "Minus", "Equals", "W", "A", "S", "E", "R", "U", "I", "O", "D", "F", "G", "H", "J", "K", "X", "M", "Z", "Comma",
	"C", "V", "B", "N",
}
function VBDrumKits.fillKeys(p)
	local set = {}
	local slots = VBDrumKits.slots(p)
	local count = 0
	for _, slot in ipairs(slots) do
		if slot.pad == "Kick" then count += 1 end
		for _, key in ipairs(slot.keys) do
			set[key] = true
		end
	end
	for _, slot in ipairs(slots) do
		local pad = slot.pad
		if #slot.keys == 0 then
			local v4 = {}
			for _, v5 in ipairs({
				pad,
				pad == "CrashLeft" and "CrashRight" or pad == "CrashRight" and "CrashLeft" or nil,
			}) do
				if #v4 == 0 then
					for _, key in ipairs(VB_Drums.PADS[VB_Drums.INDEX[v5]].keys) do
						if not set[key.Name] and (pad ~= "Kick" or not (count > 1 and #v4 > 0)) then
							v4[#v4 + 1] = key.Name
							set[key.Name] = true
						end
					end
				end
			end
			if #v4 == 0 then
				for _, v5 in ipairs(v3) do
					if not set[v5] then
						v4[1] = v5
						set[v5] = true
						break
					end
				end
			end

			slot.c.a = slot.c.a or {}
			for i = 1, slot.art do
				slot.c.a[i] = slot.c.a[i] or {}
			end
			slot.c.a[slot.art].k = v4
		end
	end
	return p
end

local function num(value, p, p2, p3) -- 12 equivalent calls inferred from this helper
	if type(value) ~= "number" or value ~= value or value < p or p2 < value then return nil end
	return math.floor(value / p3 + 0.5) * p3
end
local function id(value) -- 5 equivalent calls inferred from this helper
	return type(value) == "string" and #value <= 32 and value:match("^[%w_%.]+$") and value or nil
end
local function hex(value) -- 8 equivalent calls inferred from this helper
	return type(value) == "string" and value:match("^%x%x%x%x%x%x$") and value:upper() or nil
end
function VBDrumKits.sanitize(data)
	if type(data) ~= "table" or type(data.c) ~= "table" then return nil, "BAD_KIT" end
	if #data.c > VBDrumKits.MAX_PARTS then return nil, "TOO_MANY" end
	local v4 = {
		v = VBDrumKits.VERSION,
		c = {},
		mix = {
			vol = num(type(data.mix) == "table" and data.mix.vol, 0, 150, 1) or 100, -- inferred equivalent call
		},
	}
	local uSet = {}
	for i = 1, #data.c do
		local v5 = data.c[i]
		if type(v5) ~= "table" or type(v5.p) ~= "table" or type(v5.r) ~= "table" then
			return nil, "BAD_PART"
		end
		local v6 = { u = num(v5.u, 1, 9999, 1), m = id(v5.m), p = {}, r = {} } -- inferred equivalent call
		if not v6.u or uSet[v6.u] or not v6.m then return nil, "BAD_PART" end
		uSet[v6.u] = true
		for j, v7 in ipairs({
			"x",
			"y",
			"z",
		}) do
			v6.p[j] = num(v5.p[j], VBDrumKits.BOX[v7][1], VBDrumKits.BOX[v7][2], 0.01) -- inferred equivalent call
			v6.r[j] = num(v5.r[j], -180, 180, 0.5) -- inferred equivalent call
			if not (v6.p[j] and v6.r[j]) then return nil, "BAD_PLACE" end
		end
		local v7 = num(v5.s, VBDrumKits.SIZE[1], VBDrumKits.SIZE[2], 0.01) or 1 -- inferred equivalent call
		local v8 = num(v5.d, VBDrumKits.DEPTH[1], VBDrumKits.DEPTH[2], 0.01) or 1 -- inferred equivalent call
		v6.s = v7
		v6.d = v8
		local sc = hex(v5.sc) -- inferred equivalent call
		local hc = hex(v5.hc) -- inferred equivalent call
		local hw = hex(v5.hw) -- inferred equivalent call
		local v9 = id(v5.f) -- inferred equivalent call
		local v10 = id(v5.h) -- inferred equivalent call
		v6.sc = sc
		v6.hc = hc
		v6.hw = hw
		v6.f = v9
		v6.h = v10
		v6.h = VB_DrumShopLooks.SWAPPED[v6.h or ""] or v6.h
		if not VB_DrumShopLooks.HEAD[v6.h or ""] then v6.h = nil end
		local rc = hex(v5.rc) -- inferred equivalent call
		local lc = hex(v5.lc) -- inferred equivalent call
		local nt = if v5.nt == 1 then 1 else nil
		local tm = id(v5.tm) -- inferred equivalent call
		v6.rc = rc
		v6.lc = lc
		v6.nt = nt
		v6.tm = tm
		if v6.tm then
			v6.s2 = hex(v5.s2) -- inferred equivalent call
		end
		if v6.h then
			v6.a1, v6.a2 = hex(v5.a1), hex(v5.a2) -- inferred equivalent call
		end
		v6.st = if v5.st == 0 then 0 else 1
		local vol = num(v5.vol, 0, 150, 1) or 100 -- inferred equivalent call
		local pit = num(v5.pit, -12, 12, 0.5) or 0 -- inferred equivalent call
		local pan = num(v5.pan, -100, 100, 1) or 0 -- inferred equivalent call
		v6.vol = vol
		v6.pit = pit
		v6.pan = pan
		if type(v5.a) == "table" then
			v6.a = {}
			for j = 1, 4 do
				local v11 = v5.a[j]
				if type(v11) ~= "table" then
					break
				end
				local v12 = {
					sn = (data.v or 1) >= 2 and id(v11.sn) or nil, -- inferred equivalent call
				}
				if type(v11.k) == "table" then
					v12.k = {}
					for k = 1, 3 do
						if v11.k[k] and VB_Drums.keyFromName(v11.k[k]) then
							v12.k[#v12.k + 1] = v11.k[k]
						end
					end
				end
				if type(v11.t) == "table" then
					local v13 = num(v11.t[1], 0, 1, 0.001) -- inferred equivalent call
					local v14 = num(v11.t[2], 0, 1, 0.001) -- inferred equivalent call
					local v15 = num(v11.t[3], 0.6, 2, 0.01) -- inferred equivalent call
					if v13 and v14 and v15 then v12.t = { v13, v14, v15 } end
				end
				v6.a[j] = v12
			end
		end
		v4.c[i] = v6
	end
	return v4
end

function VBDrumKits.cleanName(value)
	if type(value) ~= "string" then return nil end
	value = value:gsub("[%c]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	local v4 = utf8.len(value)
	if not v4 or v4 < 1 then return nil end
	if VBDrumKits.NAME_LEN < v4 then
		value = value:sub(1, utf8.offset(value, VBDrumKits.NAME_LEN + 1) - 1)
	end
	return value
end

function VBDrumKits.copy(items)
	if type(items) ~= "table" then return items end
	local copies = {}
	for k, item in pairs(items) do
		copies[k] = VBDrumKits.copy(item)
	end
	return copies
end
function VBDrumKits.newId(node)
	local maxU = 0
	for _, child in ipairs(node.c) do
		maxU = math.max(maxU, child.u)
	end
	return maxU + 1
end

function VBDrumKits.faceDrummer(value, value2): number
	if math.abs(value) + math.abs(value2) < 0.05 then return 0 end
	return math.deg(math.atan2(-value, -value2))
end

function VBDrumKits.pedalSpot(node)
	for _, child in ipairs(node.c) do
		local v4 = VBDrumKits.MODEL[child.m]
		if v4 and v4.cat == "kick" then
			local v5 = math.rad(child.r[2])
			local v6 = v4.head * child.s * child.d
			local v7 = child.p[1] + math.sin(v5) * v6
			local v8 = child.p[3] + math.cos(v5) * v6
			local flag = false
			for _, child2 in ipairs(node.c) do
				local v9 = VBDrumKits.MODEL[child2.m]
				if
					v9
					and v9.cat == "pedal"
					and math.abs(child2.p[1] - v7) < 0.6
					and math.abs(child2.p[3] - v8) < 0.8
				then
					flag = true
				end
			end
			if not flag then return v7, v8, child.r[2] end
		end
	end
	return nil
end

function VBDrumKits.newPart(part2, key, value, p)
	local v4 = VBDrumKits.MODEL[key]
	local v5

	if v4.cat == "pedal" and not value then value, p, v5 = VBDrumKits.pedalSpot(part2) end
	value = value or 0
	p = p or v4.cat == "throne" and 0 or -5
	local part = {
		u = VBDrumKits.newId(part2),
		m = key,
		p = { value, v4.y, p },
		r = { 0, v5 or 0, 0 },
		s = 1,
		d = 1,
		st = 1,
		vol = 100,
		pit = 0,
		pan = 0,
		a = {},
	}
	if v4.cat ~= "kick" and v4.cat ~= "throne" and v4.cat ~= "pedal" and v4.cat ~= "stand" then
		part.r[2] = math.floor(VBDrumKits.faceDrummer(value, p) + 0.5)
	end
	for i in ipairs(VBDrumKits.ARTS[v4.cat]) do
		part.a[i] = {}
	end
	return part
end

local function kit(list, list2)
	local v4 = { v = VBDrumKits.VERSION, c = {}, mix = { vol = 100 } }
	for _, item in ipairs(list2) do
		local v5 = VBDrumKits.MODEL[item[1]]
		local part = VBDrumKits.newPart(v4, item[1], item[2], item[4])
		part.p = { item[2], item[3], item[4] }
		part.r[1] = item[5] or 0
		if VBDrumKits.DRUMS[v5.cat] then part.sc, part.f, part.h = list[1], list[2], list[3] end
		if list[4] then part.hw = list[4] end
		if v5.cat == "kick" then part.p[2] = v5.y * (item.set and item.set.s or 1) end
		for k, v6 in pairs(item.set or {}) do
			if k == "yaw" then
				part.r[2] = v6
			else
				part[k] = v6
			end
		end
		if v5.cat == "pedal" then
			local pedalSpot, v6, v7 = VBDrumKits.pedalSpot(v4)
			if pedalSpot then
				local p = part.p
				local p2 = part.p
				local r = part.r
				p[1] = pedalSpot
				p2[3] = v6
				r[2] = v7
			end
		end
		v4.c[#v4.c + 1] = part
	end
	return VBDrumKits.fillKeys(v4)
end
local v4 = { "throne_round", 0, 0, 0 }
local v5 = { "pedal_single", 0.23, 0, -2.05 }
local v6 = { "hat_14", -4.6, 5.3, -1.4 }
local _ = { -2.15, 3.66, -1.2 }
VBDrumKits.PRESETS = {
	{
		id = "stage",
		name = "Stage Standard",
		text = "The kit you know, ready to change",
		kit = kit({ "7A2A1E", "wood", "coated" }, {
			{
				"kick_studio",
				0.23,
				1.65,
				-3.4,
				0,
				set = { h = "greedrum" },
			}, {
				"snare_steel",
				-2.15,
				3.66,
				-1.2,
				4,
				set = { sc = "C9CED6", f = "plain" },
			}, { "tom_rack", -0.98, 4.33, -3.7, 14 }, {
				"tom_rack",
				1.2,
				4.33,
				-3.7,
				14,
				set = { s = 1.08 },
			}, { "tom_floor", 2.68, 2.56, -0.9, 3 }, v6,
			{ "crash_16", -2.86, 6.2, -4.4, 10 }, { "crash_18", 2.96, 6.35, -4.8, 10 }, {
				"ride_20",
				4.3,
				5,
				-1.3,
				9,
			}, { "splash_10", 0.05, 6.4, -4.35, 10 },
			{ "china_16", 4.6, 6, -3.5, 10 }, { "cowbell", 0.2, 3.9, -2.75, 0 }, v5, v4,
		}),
	}, {
		id = "jazz",
		name = "Jazz Club",
		text = "Four small drums, soft and warm",
		kit = kit({ "D9A441", "sparkle", "coated" }, {
			{
				"kick_vintage",
				0.1,
				1.45,
				-3.2,
				0,
				set = { s = 0.86 },
			}, { "snare_wood", -2, 3.66, -1.2, 4 }, { "tom_rack", 0.05, 4.05, -2.85, 12 },
			{
				"tom_floor",
				2.6,
				2.45,
				-0.9,
				2,
				set = { s = 0.94 },
			}, { "hat_14", -4.4, 5.1, -1.3 }, { "crash_18", -2.7, 5.9, -3.9, 5 }, { "ride_22", 3.6, 5, -2.6, 6 },
			{ "pedal_single", 0.1, 0, -2.05 }, v4,
		}),
	}, {
		id = "vintage",
		name = "Sixties Pop",
		text = "Pearl shells and one rack tom",
		kit = kit({ "2B2B30", "pearl", "coated" }, {
			{ "kick_vintage", 0.15, 1.65, -3.3, 0 }, {
				"snare_steel",
				-2.1,
				3.66,
				-1.2,
				4,
				set = { sc = "D8D8DC", f = "plain" },
			}, { "tom_rack", -0.6, 4.2, -3.4, 12 },
			{ "tom_floor", 2.7, 2.56, -0.9, 2 }, v6, { "crash_18", -2.9, 6, -4.1, 6 }, {
				"ride_20",
				3.5,
				5.3,
				-3.2,
				8,
			}, { "cowbell", 1.2, 4.2, -3, 0 }, v5, v4,
		}),
	}, {
		id = "rock",
		name = "Arena Rock",
		text = "Big shells, big crashes",
		kit = kit({ "B3121D", "sparkle", "clearline" }, {
			{
				"kick_studio",
				0.2,
				1.8,
				-3.5,
				0,
				set = { s = 1.1, h = "script" },
			}, {
				"snare_wood",
				-2.15,
				3.66,
				-1.2,
				4,
				set = { d = 1.2 },
			}, {
				"tom_rack",
				0.1,
				4.45,
				-3.05,
				13,
				set = { s = 1.12 },
			}, { "tom_floor", 2.75, 2.56, -1, 2 }, {
				"tom_floor",
				4.5,
				2.7,
				0.8,
				2,
				set = { s = 1.1, pit = -2 },
			}, v6, { "crash_18", -2.95, 6.4, -4.3, 8 },
			{ "crash_20", 2.9, 6.5, -4.7, 8 }, { "ride_22", 4.4, 5.1, -2, 9 }, {
				"china_18",
				5.6,
				6.4,
				-4.2,
				14,
			}, v5, v4,
		}),
	}, {
		id = "fusion",
		name = "Fusion",
		text = "Tight toms and many colours of cymbal",
		kit = kit({ "1E6F8C", "flame", "clearline" }, {
			{
				"kick_studio",
				0.2,
				1.5,
				-3.3,
				0,
				set = { s = 0.92 },
			}, { "snare_piccolo", -2.1, 3.72, -1.2, 4 }, {
				"tom_rack",
				-1.4,
				4.3,
				-3.4,
				12,
				set = { s = 0.84, pit = 3 },
			}, {
				"tom_rack",
				0.25,
				4.3,
				-3.75,
				12,
				set = { s = 0.94 },
			}, {
				"tom_rack",
				1.95,
				4.25,
				-3.3,
				12,
				set = { s = 1.05, pit = -2 },
			}, { "tom_floor", 3, 2.56, -0.9, 2 }, { "hat_13", -4.4, 5.2, -1.4 },
			{ "crash_16", -3, 6.1, -4, 9 }, { "crash_18", 3.2, 6.2, -4.5, 9 }, {
				"ride_20",
				4.6,
				5,
				-1.9,
				9,
			}, { "splash_08", -0.58, 6, -4.25, 8 }, { "splash_10", 1.05, 6.1, -4.25, 8 },
			{ "stack_10", -4.9, 5.9, -3, 6 }, v5, v4,
		}),
	}, {
		id = "metal",
		name = "Double Kick Metal",
		text = "Two kicks, two chinas, fast and heavy",
		kit = kit({ "151518", "carbon", "ebony", "3A3A40" }, {
			{
				"kick_studio",
				-1.75,
				1.7,
				-3.7,
				0,
				set = { h = "stencil", yaw = 12 },
			}, {
				"kick_studio",
				1.75,
				1.7,
				-3.7,
				0,
				set = { h = "stencil", yaw = -12 },
			}, { "snare_steel", -1.3, 3.66, -1.3, 4 },
			{
				"tom_rack",
				-1.9,
				4.45,
				-3.6,
				15,
				set = { s = 0.92, pit = 2 },
			}, { "tom_rack", 0, 4.45, -3.9, 15 }, {
				"tom_rack",
				1.95,
				4.4,
				-3.6,
				15,
				set = { s = 1.12, pit = -2 },
			}, { "tom_floor", 3.2, 2.56, -0.8, 2 }, {
				"tom_floor",
				4.9,
				2.7,
				0.9,
				2,
				set = { s = 1.12, pit = -3 },
			}, { "hat_14", -4.4, 5.3, -1.4 }, { "crash_18", -3.4, 6.4, -4.3, 10 },
			{ "crash_20", 3.4, 6.5, -4.6, 10 }, {
				"crash_16",
				0,
				6.8,
				-5,
				10,
				set = { pit = 2 },
			}, { "ride_22", 5, 5.2, -2.2, 10 }, { "china_18", 6.2, 6.6, -4, 16 }, {
				"china_16",
				-5.9,
				6.5,
				-3.6,
				16,
				set = { pit = 2 },
			}, { "splash_10", -1, 6.3, -4.6, 10 }, {
				"pedal_single",
				-1.4,
				0,
				-2.4,
				0,
				set = { yaw = 12 },
			}, {
				"pedal_single",
				1.4,
				0,
				-2.4,
				0,
				set = { yaw = -12 },
			}, v4,
		}),
	}, {
		id = "prog",
		name = "Prog Monster",
		text = "Everything, everywhere",
		kit = kit({ "4A2C7A", "burst", "clearline" }, {
			{
				"kick_studio",
				-1.75,
				1.7,
				-3.7,
				0,
				set = { h = "port_black", yaw = 12 },
			}, {
				"kick_studio",
				1.75,
				1.7,
				-3.7,
				0,
				set = { h = "port_black", yaw = -12 },
			}, { "snare_steel", -1.3, 3.66, -1.3, 4 },
			{
				"snare_piccolo",
				-4.2,
				3.7,
				0.4,
				4,
				set = { pit = 3 },
			}, {
				"tom_rack",
				-2.9,
				4.55,
				-3.4,
				16,
				set = { s = 0.72, pit = 5 },
			}, {
				"tom_rack",
				-1.35,
				4.55,
				-3.9,
				16,
				set = { s = 0.82, pit = 3 },
			}, {
				"tom_rack",
				0.35,
				4.5,
				-4.05,
				16,
				set = { s = 0.94 },
			}, {
				"tom_rack",
				2.2,
				4.4,
				-3.7,
				16,
				set = { s = 1.1, pit = -2 },
			}, { "tom_floor", 3.4, 2.56, -0.9, 2 },
			{
				"tom_floor",
				5,
				2.7,
				0.8,
				2,
				set = { s = 1.15, pit = -3 },
			}, { "hat_14", -4.7, 5.3, -1.8 }, { "hat_13", 3.6, 5.6, -2.6, 0 },
			{ "crash_16", -4.2, 6.4, -3.8, 10 }, { "crash_18", -2, 6.7, -4.7, 10 }, {
				"crash_18",
				2.2,
				6.7,
				-4.7,
				10,
			}, { "crash_20", 4.4, 6.6, -4, 10 },
			{ "ride_22", 5.6, 5.2, -1.9, 10 }, { "china_18", 6.9, 6.7, -3.6, 16 }, {
				"china_16",
				-6.4,
				6.6,
				-3,
				16,
				set = { pit = 2 },
			}, {
				"splash_08",
				-0.75,
				6.2,
				-5,
				10,
				set = { pit = 3 },
			}, { "splash_10", 0.8, 6.2, -5, 10 },
			{ "stack_10", -6, 5.6, -0.9, 6 }, { "cowbell", 0.1, 5.2, -3.4, 0 }, {
				"pedal_single",
				-1.4,
				0,
				-2.4,
				0,
				set = { yaw = 12 },
			}, {
				"pedal_single",
				1.4,
				0,
				-2.4,
				0,
				set = { yaw = -12 },
			}, v4,
		}),
	}, {
		id = "electro",
		name = "Electronic",
		text = "Rubber pads on a rack",
		kit = kit({ "1B1D22", nil, "ebony" }, {
			{ "epad_kick", 0.2, 1.65, -3.2, 0 }, { "epad_snare", -2, 3.75, -1.4, 6 }, {
				"epad_drum",
				-1.1,
				4.2,
				-3.3,
				18,
			}, { "epad_drum", 1.1, 4.2, -3.3, 18 },
			{ "epad_floor", 2.9, 3.6, -1.5, 14 }, { "epad_hat", -4.2, 5, -1.6 }, {
				"epad_crash",
				-2.9,
				5.8,
				-3.9,
				12,
			}, { "epad_crash", 2.9, 5.8, -3.9, 12 }, { "epad_ride", 4.5, 5, -2.2, 12 },
			{ "epad_splash", 0, 5.9, -4.6, 12 }, v5, v4,
		}),
	}, {
		id = "percussion",
		name = "Percussion Corner",
		text = "A small kit with hand percussion sounds",
		kit = kit({ "8A5A2B", "burl", "coated" }, {
			{
				"kick_vintage",
				0.1,
				1.45,
				-3.2,
				0,
				set = { s = 0.86 },
			}, { "snare_wood", -2, 3.66, -1.2, 4 }, { "tom_floor", 2.6, 2.5, -0.9, 2 }, {
				"hat_13",
				-4.2,
				5.1,
				-1.4,
			}, { "ride_20", 3.7, 5.1, -2.8, 8 },
			{ "cowbell", -0.9, 4.4, -3.2, 0 }, { "woodblock", 0.3, 4.4, -3.4, 0 }, {
				"tambourine",
				1.5,
				4.7,
				-3.3,
				0,
			}, { "triangle", -2.4, 5.4, -3.6, 0 }, { "shaker", 4.4, 4.4, -0.9, 0 }, { "splash_08", 0.3, 6, -4.4, 8 },
			{ "pedal_single", 0.1, 0, -2.05 }, v4,
		}),
	},
}
VBDrumKits.PRESET = {}
for _, preset in ipairs(VBDrumKits.PRESETS) do
	VBDrumKits.PRESET[preset.id] = preset
end

function VBDrumKits.selfTest(): string
	for _, preset in ipairs(VBDrumKits.PRESETS) do
		local v7, v8 = VBDrumKits.sanitize(preset.kit)
		assert(v7, preset.id .. ": " .. tostring(v8))
		local set = {}
		for _, v9 in ipairs(VBDrumKits.slots(v7)) do
			for i = 1, #VB_Drums.KIT_ORDER do
				local slotSound = VBDrumKits.slotSound(v9, i)
				assert(VBDrumKits.sound(slotSound), preset.id .. " sound " .. slotSound)
			end
			assert(#v9.keys > 0, preset.id .. " no key: " .. v9.c.m .. " " .. v9.name)
			for _, key in ipairs(v9.keys) do
				assert(not set[key], preset.id .. " key twice " .. key)
				set[key] = true
			end
		end
	end
	local function fn(fn2) -- 5 equivalent calls inferred from this helper
		local copy = VBDrumKits.copy(VBDrumKits.PRESETS[1].kit)
		fn2(copy)
		return VBDrumKits.sanitize(copy)
	end
	assert(
		not fn(function(node) node.c[1].p[1] = (0 / 0) end) -- inferred equivalent call
			and not fn(function(node) node.c[2].u = node.c[1].u end) -- inferred equivalent call
			and not fn(function(node) node.c[1].p[1] = 99 end) -- inferred equivalent call
	)
	assert(not fn(function(node) -- inferred equivalent call
		for i = 1, 41 do
			node.c[i] = VBDrumKits.newPart(node, "crash_16")
		end
	end), "too many parts passed")
	assert(fn(function(node) node.c[1].m = "future_model" end).c[1].m == "future_model", "unknown model was dropped") -- inferred equivalent call
	return "ok"
end

return VBDrumKits