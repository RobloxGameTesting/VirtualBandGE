local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumShopLooks = require(ReplicatedStorage:WaitForChild("VB_DrumShopLooks"))
local VBDrumShop = {}

local v = {
	kit = {
		stage = 0,
		jazz = 1500,
		vintage = 1500,
		percussion = 1500,
		fusion = 2500,
		rock = 3000,
		electro = 3500,
		metal = 4000,
		prog = 6000,
	},

	part = {
		kick_vintage = 900,
		epad_kick = 800,
		snare_wood = 600,
		snare_piccolo = 500,
		epad_snare = 600,
		epad_drum = 500,
		epad_floor = 500,
		hat_13 = 400,
		epad_hat = 450,
		crash_20 = 700,
		epad_crash = 450,
		ride_22 = 800,
		epad_ride = 500,
		splash_08 = 300,
		epad_splash = 350,
		china_18 = 700,
		epad_china = 450,
		fx_perforated_18 = 700,
		fx_slot_16 = 650,
		stack_10 = 700,
		tambourine = 250,
		woodblock = 200,
		triangle = 200,
		shaker = 200,
		pedal_double = 800,
		rack_bar = 400,
		stand_cymbal = 200,
		snare_basket = 200,
		throne_saddle = 400,
	},

	colour = {
		basic = 0,
		classic = 150,
		pastel = 200,
		dark = 200,
		metal = 250,
		neon = 300,
		any = 800,
	},

	finish = {
		plain = 0,
		matte = 300,
		oak = 500,
		rust = 500,
		stripe = 500,
		leather = 600,
		satin = 600,
		brushed = 700,
		flame = 800,
		burl = 900,
		pearl = 900,
		diamond = 1000,
		copper = 1200,
		brass = 1200,
		marble = 1200,
		burst = 1400,
		carbon = 1400,
		acrylic = 1500,
		ice = 1600,
		sparkle = 1800,
		lava = 2500,
		glow = 2800,
		neon = 3000,
		candy = 3200,
		chrome = 3500,
		blackchrome = 4200,
		gold = 6000,
	},

	two = { stripes = 800, split = 1000, fade = 1800, duo = 1800 },

	head = {
		clearline = 200,
		ebony = 200,
		port_white = 300,
		port_black = 350,
		fiber = 350,
		jazz = 350,
		felt = 400,
		worn = 450,
		stencil = 500,
		script = 600,
		marching = 700,
		crest = 800,
	},
}

local v2 = { { 3500, "Legendary" }, { 1500, "Rare" }, { 600, "Uncommon" }, { 0, "Common" } }

VBDrumShop.PALETTES = {
	{
		id = "basic",
		name = "Basic",
		{ "F2EFE6", "White" },
		{ "C9CED6", "Silver" },
		{ "151518", "Black" },
		{ "7A2A1E", "Mahogany" },
		{ "B3121D", "Red" },
		{ "D9A441", "Amber" },
		{ "3F8F4E", "Green" },
		{ "2B5FD0", "Blue" },
	},
	{
		id = "classic",
		name = "Classic",
		{ "E2572B", "Orange" },
		{ "F2D13B", "Yellow" },
		{ "8DB33A", "Lime" },
		{ "1E6F8C", "Petrol" },
		{ "4A2C7A", "Purple" },
		{ "C43C8E", "Magenta" },
		{ "8A5A2B", "Brown" },
		{ "55585F", "Grey" },
	},
	{
		id = "pastel",
		name = "Pastel",
		{ "F4A6C6", "Rose" },
		{ "F8C8A8", "Peach" },
		{ "F6E7A1", "Butter" },
		{ "BFE3B4", "Mint" },
		{ "A8DCD1", "Sea foam" },
		{ "A9CDEE", "Sky" },
		{ "BDB8EE", "Lavender" },
		{ "E3BDEB", "Lilac" },
	},
	{
		id = "dark",
		name = "Dark",
		{ "1B1D22", "Night" },
		{ "2B2B30", "Charcoal" },
		{ "3A3A40", "Smoke" },
		{ "101B33", "Midnight blue" },
		{ "2A1240", "Dark purple" },
		{ "0F2A20", "Dark green" },
		{ "3A0C12", "Wine" },
		{ "2B1A10", "Espresso" },
	},
	{
		id = "metal",
		name = "Metal",
		{ "E8C36A", "Gold" },
		{ "C98B3B", "Bronze" },
		{ "B87345", "Copper" },
		{ "8C5A2A", "Old brass" },
		{ "DDE1E6", "Platinum" },
		{ "C4C8D0", "Steel" },
		{ "6B6F78", "Gun metal" },
		{ "1C1C20", "Black nickel" },
	},
	{
		id = "neon",
		name = "Neon",
		{ "39FF14", "Laser green" },
		{ "00E5FF", "Cyan" },
		{ "FF2BD6", "Hot pink" },
		{ "FFF01F", "Highlighter" },
		{ "FF6A00", "Blaze" },
		{ "9D00FF", "Ultraviolet" },
		{ "FF1744", "Signal red" },
		{ "2979FF", "Electric blue" },
	},
}

local colours = { "sc", "s2", "rc", "lc", "hc", "hw", "a1", "a2" }
VBDrumShop.COLOURS = colours
function VBDrumShop.things(node)
	local v3 = {}
	local set = {}
	local function add(key) -- 6 equivalent calls inferred from this helper
		if not set[key] then
			set[key] = true
			v3[#v3 + 1] = key
		end
	end
	for _, child in ipairs(node.c) do
		add("p:" .. child.m) -- inferred equivalent call
		if child.f then
			add("f:" .. child.f) -- inferred equivalent call
		end
		if child.nt == 1 then
			add("f:neon") -- inferred equivalent call
		end
		if child.tm then
			add("t:" .. child.tm) -- inferred equivalent call
		end
		if child.h then
			add("h:" .. child.h) -- inferred equivalent call
		end
		for _, v4 in ipairs(colours) do
			if child[v4] then
				add("#" .. child[v4]) -- inferred equivalent call
			end
		end
	end
	return v3
end

VBDrumShop.ITEMS = {}
VBDrumShop.ITEM = {}
local set = {}
local v3 = {}
VBDrumShop.SECTIONS = {
	{ "kit", "Kits" },
	{ "colour", "Colours" },
	{ "finish", "Finishes" },
	{ "two", "Two colours" },
	{ "head", "Head art" },
	{ "part", "Parts" },
}
local function sell(id, kind, ref, name, text, price, gives)
	if price == nil then
		for _, item in ipairs(gives) do
			if not set[item] then
				warn("[VB Drum Shop] no price for " .. id .. ": it is free now")
			end
		end
	end
	if (price or 0) <= 0 then
		for _, item in ipairs(gives) do
			set[item] = true
		end
		return
	end
	local v4 = {
		id = id,
		kind = kind,
		ref = ref,
		name = name,
		text = text,
		price = price,
		gives = gives,
		order = #VBDrumShop.ITEMS + 1,
	}
	for _, v5 in ipairs(v2) do
		if v5[1] <= price then
			v4.rarity = v5[2]
			break
		end
	end

	local items = VBDrumShop.ITEMS
	local v5 = #VBDrumShop.ITEMS + 1
	local item = VBDrumShop.ITEM
	items[v5] = v4
	item[id] = v4
	if kind ~= "kit" then
		for _, item2 in ipairs(gives) do
			v3[item2] = v4
		end
	end
end
for _, preset in ipairs(VB_DrumKits.PRESETS) do
	sell("k_" .. preset.id, "kit", preset.id, preset.name, preset.text, v.kit[preset.id], VBDrumShop.things(preset.kit))
end
for _, list in ipairs(VBDrumShop.PALETTES) do
	local gives = {}
	for _, item in ipairs(list) do
		gives[#gives + 1] = "#" .. item[1]
	end
	sell(
		"c_" .. list.id,
		"colour",
		list.id,
		list.name .. " colours",
		#list .. " colours for shells, rims, lugs, stands, heads and cymbals",
		v.colour[list.id],
		gives
	)
end
sell("c_any", "colour", "any", "Any colour", "The full colour picker: every colour there is, for good", v.colour.any, {
	"#any",
})
for _, finish in ipairs(VB_DrumShopLooks.FINISHES) do
	sell("f_" .. finish.id, "finish", finish.id, finish.name, finish.text, v.finish[finish.id], { "f:" .. finish.id })
end
sell("f_neon", "finish", "neon", "Neon trim", "Glowing rims, on top of any finish", v.finish.neon, { "f:neon" })
for _, v4 in ipairs(VB_DrumShopLooks.TWO) do
	sell("t_" .. v4.id, "two", v4.id, v4.name, v4.text, v.two[v4.id], { "t:" .. v4.id })
end
for _, head in ipairs(VB_DrumShopLooks.HEADS) do
	sell("h_" .. head.id, "head", head.id, head.name, head.text, v.head[head.id], { "h:" .. head.id })
end
for _, model in ipairs(VB_DrumKits.MODELS) do
	sell("p_" .. model.id, "part", model.id, model.name, "A part for your kits", v.part[model.id], { "p:" .. model.id })
end

local v4 = {}
for i, section in ipairs(VBDrumShop.SECTIONS) do
	v4[section[1]] = i
end
table.sort(VBDrumShop.ITEMS, function(a, b): boolean
	if a.kind ~= b.kind then return v4[a.kind] < v4[b.kind] end
	if a.price ~= b.price then return a.price < b.price end
	return a.order < b.order
end)

function VBDrumShop.set(options)
	local clone = table.clone(set)
	for _, v5 in ipairs(options or {}) do
		local v6 = VB_DrumShopLooks.SWAPPED[v5:match("^h_(.+)")]
		if v6 then v5 = "h_" .. v6 end
		clone[v5] = true
		for _, v7 in ipairs(VBDrumShop.ITEM[v5] and VBDrumShop.ITEM[v5].gives or {}) do
			clone[v7] = true
		end
	end
	return clone
end
function VBDrumShop.has(p, value): boolean
	return p[value] == true or p["#any"] == true and value:sub(1, 1) == "#"
end
function VBDrumShop.owns(p, p2): boolean
	if p[p2.id] then return true end
	for _, give in ipairs(p2.gives) do
		if not VBDrumShop.has(p, give) then return false end
	end
	return true
end
function VBDrumShop.itemFor(value)
	return v3[value] or value:sub(1, 1) == "#" and VBDrumShop.ITEM.c_any or nil
end
function VBDrumShop.lock(p, p2)
	if VBDrumShop.has(p, p2) then return nil end
	return VBDrumShop.itemFor(p2)
end

function VBDrumShop.locked(p, p2)
	local v5 = {}
	for _, v6 in ipairs(VBDrumShop.things(p2)) do
		v5[v6] = VBDrumShop.lock(p, v6)
	end
	local result = {}
	local function cost(p3)
		local total = 0
		local result2 = {}
		local set2 = {}
		for k, v6 in pairs(v5) do
			if (not p3 or p3[k]) and not set2[v6] then
				set2[v6] = true
				result2[#result2 + 1] = v6
				total += v6.price
			end
		end
		return total, result2
	end
	while next(v5) do
		local v6 = cost()
		local v7, v8
		for _, item in ipairs(VBDrumShop.ITEMS) do
			if item.kind == "kit" then
				local giveSet = {}
				for _, give in ipairs(item.gives) do
					giveSet[give] = true
				end
				local set2 = {}
				for k in pairs(v5) do
					if not giveSet[k] then set2[k] = true end
				end
				local v9 = v6 - cost(set2) - item.price
				if v9 > 0 and (v8 or 0) < v9 then
					v7 = item
					v8 = v9
				end
			end
		end
		if not v7 then
			break
		end
		result[#result + 1] = v7
		for _, give in ipairs(v7.gives) do
			v5[give] = nil
		end
	end
	local _, v6 = cost()
	local index = table.find(v6, VBDrumShop.ITEM.c_any)
	for _, v7 in ipairs(v6) do
		if not index or v7.kind ~= "colour" or v7 == VBDrumShop.ITEM.c_any then
			result[#result + 1] = v7
		end
	end
	table.sort(
		result,
		function(a, b): boolean
			return if a.price ~= b.price then a.price > b.price else a.order < b.order
		end
	)
	local total = 0
	for _, v7 in ipairs(result) do
		total += v7.price
	end
	return result, total
end

function VBDrumShop.cost(p, data)
	if data.kind == "kit" and not VBDrumShop.owns(p, data) then
		local locked, v5 = VBDrumShop.locked(p, VB_DrumKits.PRESET[data.ref].kit)
		if v5 < data.price then return locked, v5 end
	end
	return { data }, data.price
end

function VBDrumShop.freeVersion(p, kit)
	local copy = VB_DrumKits.copy(kit)
	for i = #copy.c, 1, -1 do
		local v5 = copy.c[i]
		local v6 = VB_DrumKits.MODEL[v5.m]
		if v6 and VBDrumShop.lock(p, "p:" .. v5.m) then
			local v7
			for _, model in ipairs(VB_DrumKits.MODELS) do
				if not v7 and model.cat == v6.cat and VBDrumShop.has(p, "p:" .. model.id) then
					v7 = model
				end
			end
			if v7 then
				v5.m = v7.id
				v5.p[2] = math.clamp(v5.p[2] + v7.y - v6.y, VB_DrumKits.BOX.y[1], VB_DrumKits.BOX.y[2])
			else
				table.remove(copy.c, i)
			end
		end
		for _, v7 in ipairs(colours) do
			if v5[v7] and VBDrumShop.lock(p, "#" .. v5[v7]) then v5[v7] = nil end
		end
		if v5.f and VBDrumShop.lock(p, "f:" .. v5.f) then v5.f = nil end
		if v5.nt and VBDrumShop.lock(p, "f:neon") then v5.nt = nil end
		if v5.tm and VBDrumShop.lock(p, "t:" .. v5.tm) then
			v5.tm = nil
			v5.s2 = nil
		end
		if v5.h and VBDrumShop.lock(p, "h:" .. v5.h) then
			v5.h = nil
			v5.a1 = nil
			v5.a2 = nil
		end
	end
	return VB_DrumKits.fillKeys(copy)
end

function VBDrumShop.selfTest(): string
	local v5 = VBDrumShop.set({})
	assert(#VBDrumShop.locked(v5, VB_DrumKits.PRESET.stage.kit) == 0, "the free kit is not free")
	for _, preset in ipairs(VB_DrumKits.PRESETS) do
		local id = "k_" .. preset.id
		local locked, v6 = VBDrumShop.locked(v5, preset.kit)
		if preset.id ~= "stage" then
			assert(
				#locked == 1 and locked[1].id == id and v6 == locked[1].price,
				preset.id .. ": its own kit is not the cheapest way"
			)
			assert(
				#VBDrumShop.locked(VBDrumShop.set({ id }), preset.kit) == 0,
				preset.id .. ": bought, but still locked"
			)
		end
		assert(
			#VBDrumShop.locked(v5, VBDrumShop.freeVersion(v5, preset.kit)) == 0,
			preset.id .. ": the free version is not free"
		)
	end
	for _, model in ipairs(VB_DrumKits.MODELS) do
		assert(set["p:" .. model.id] or v3["p:" .. model.id], "no price: " .. model.id)
	end
	for _, finish in ipairs(VB_DrumShopLooks.FINISHES) do
		assert(set["f:" .. finish.id] or v3["f:" .. finish.id], "no price: " .. finish.id)
	end
	for _, head in ipairs(VB_DrumShopLooks.HEADS) do
		assert(set["h:" .. head.id] or v3["h:" .. head.id], "no price: " .. head.id)
	end
	local set2 = {}
	for _, list in ipairs(VBDrumShop.PALETTES) do
		for _, item in ipairs(list) do
			assert(not set2[item[1]] and item[1]:match("^%x%x%x%x%x%x$"), "colour twice or bad: " .. item[1])
			set2[item[1]] = true
		end
	end
	for _, item in ipairs(VBDrumShop.ITEMS) do
		assert(item.price % 1 == 0 and item.price > 0 and #item.id <= 40, item.id)
	end
	assert(
		VBDrumShop.lock(v5, "#123456") == VBDrumShop.ITEM.c_any
			and VBDrumShop.lock(VBDrumShop.set({ "c_any" }), "#123456") == nil
			and VBDrumShop.owns(VBDrumShop.set({ "c_any" }), VBDrumShop.ITEM.c_neon),
		"any colour"
	)
	return "ok"
end

return VBDrumShop