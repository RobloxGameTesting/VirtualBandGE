local VB_DrumKits = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_DrumKits"))
local KitRack = {}

KitRack.TOUCH_MIN = 44

local v = {
	kick = "KICK",
	snare = "SNARE",
	tom = "TOM",
	floortom = "FLOOR",
	hihat = "HAT",
	crash = "CRASH",
	ride = "RIDE",
	splash = "SPLASH",
	china = "CHINA",
	fx = "FX",
}
local v2 = {
	kick = 1.4,
	snare = 1.15,
	tom = 1,
	floortom = 1.15,
	hihat = 1,
	crash = 1.1,
	ride = 1.15,
	splash = 0.85,
	china = 1.05,
	fx = 0.85,
	percussion = 0.9,
}
local function catOf(node) -- 4 equivalent calls inferred from this helper
	return VB_DrumKits.MODEL[node.c.m].cat
end

local function kindOf(item) -- 2 equivalent calls inferred from this helper
	local cat = catOf(item) -- inferred equivalent call
	if cat == "percussion" or item.art > 1 and cat ~= "hihat" then return "alt" end
	if VB_DrumKits.CYMBALS[cat] then return "cym" end
	return (cat == "kick" or cat == "snare") and cat or "drum"
end

function KitRack.labels(list)
	local valuesByKey = {}
	local result = {}
	for _, item in ipairs(list) do
		local name = v[catOf(item)] or VB_DrumKits.MODEL[item.c.m].name:upper() -- inferred equivalent call
		local cs = valuesByKey[name]
		if not cs then
			cs = {}
			valuesByKey[name] = cs
		end
		if not table.find(cs, item.c) then cs[#cs + 1] = item.c end
		result[item] = name
	end
	for _, list2 in pairs(valuesByKey) do
		table.sort(list2, function(a, b): boolean
			return if a.p[1] ~= b.p[1] then a.p[1] < b.p[1] else a.u < b.u
		end)
	end
	for _, item in ipairs(list) do
		local v3 = result[item]
		local v4 = valuesByKey[v3]
		if #v4 > 1 then v3 ..= " " .. table.find(v4, item.c) end
		if #VB_DrumKits.ARTS[catOf(item)] > 1 then -- inferred equivalent call
			v3 ..= "\n" .. item.name
		end
		result[item] = v3
	end
	return result
end

function KitRack.layout(list, p, p2, p3)
	local TOUCH_MIN = p3 and KitRack.TOUCH_MIN or 26
	local labels = KitRack.labels(list)
	local result = {}
	local minValue = math.huge
	local maxValue = -math.huge
	for i, item in ipairs(list) do
		local cat = catOf(item) -- inferred equivalent call
		local v3 = item.c.p[1]
		minValue = math.min(minValue, v3)
		maxValue = math.max(maxValue, v3)
		result[i] = {
			slot = item, n = i, label = labels[item], kind = kindOf(item), px = v3 + (item.art - 1) * 0.01, -- inferred equivalent call
			depth = if cat == "kick" then 1000 else item.c.p[3] - 0.35 * item.c.p[2],
			weight = (v2[cat] or 1) * (kindOf(item) == "alt" and cat ~= "percussion" and 0.75 or 1), -- inferred equivalent call
		}
	end
	if #result == 0 then return result end

	local clone = table.clone(result)
	table.sort(clone, function(a, b): boolean
		return if a.depth ~= b.depth then a.depth < b.depth else a.n < b.n
	end)
	local total = 0
	for _, v3 in ipairs(result) do
		total += v3.weight
	end
	local v3 = math.max(1, math.floor((p2 - 5) / (TOUCH_MIN + 5)))
	local clamped = math.clamp(math.floor(math.sqrt(#result * p2 / p * 1.3) + 0.5), math.min(2, #result, v3), v3)
	local v4
	while true do
		local total2 = 0
		local v5 = false
		local clamped2 = 1
		local c
		v4 = {}
		for i = 1, clamped do
			v4[i] = {}
		end
		for _, v6 in ipairs(clone) do
			if v6.slot.c ~= c then
				clamped2 = math.clamp(math.floor((total2 + v6.weight / 2) / total * clamped) + 1, 1, clamped)
			end
			c = v6.slot.c
			total2 += v6.weight
			table.insert(v4[clamped2], v6)
		end
		for _, v6 in ipairs(v4) do
			v5 = v5 or p < #v6 * (TOUCH_MIN + 5) + 5
		end
		if not v5 or v3 <= clamped then
			break
		end
		clamped += 1
	end

	local v5 = (p2 - 5) / clamped
	for i, list2 in ipairs(v4) do
		table.sort(list2, function(a, b): boolean
			return if a.px ~= b.px then a.px < b.px else a.n < b.n
		end)
		local v6 = p - (#list2 + 1) * 5
		local total2 = 0
		local total3 = 0
		for _, item in ipairs(list2) do
			total2 += item.weight
		end
		local v7 = math.min(v6 / total2, v5 * 1.45)
		for _, item in ipairs(list2) do
			item.w = math.max(TOUCH_MIN, item.weight * v7)
			total3 += item.w
		end
		if v6 < total3 then
			for _, item in ipairs(list2) do
				item.w = v6 / #list2
			end
		end
		local v8 = 0
		for _, item in ipairs(list2) do
			local v9 = (minValue < maxValue and (item.px - minValue) / (maxValue - minValue) or 0.5) * p - item.w / 2
			item.left = math.max(v9, v8 + 5)
			v8 = item.left + item.w
		end
		local v9 = p
		for j = #list2, 1, -1 do
			local item = list2[j]
			item.left = math.min(item.left, v9 - 5 - item.w)
			v9 = item.left
			item.x, item.y = item.left + item.w / 2, 2.5 + v5 * (i - 0.5)
			item.h = math.max(math.min(TOUCH_MIN, v5 - 5), (v5 - 5) * (item.kind == "alt" and 0.8 or 1))
		end
	end

	for _, v6 in ipairs(result) do
		v4 = v6.slot
		v4 = v4.t
		if v4 then
			local w = v6.w
			v6.w, v6.h = math.max(TOUCH_MIN, w * v4[3]), math.max(TOUCH_MIN, v6.h * v4[3])
			v6.x = math.clamp(v4[1] * p, math.min(v6.w / 2, p / 2), math.max(p - v6.w / 2, p / 2))
			v6.y = math.clamp(v4[2] * p2, math.min(v6.h / 2, p2 / 2), math.max(p2 - v6.h / 2, p2 / 2))
		end
	end
	return result
end

function KitRack.selfTest(): string
	for _, list in ipairs({
		{ 560, 240, true },
		{ 780, 290, true },
		{ 1000, 420, true },
		{ 748, 208, false },
		{
			1100,
			330,
			false,
		},
	}) do
		for _, preset in ipairs(VB_DrumKits.PRESETS) do
			local layout = KitRack.layout(VB_DrumKits.slots(preset.kit), unpack(list))
			local v3 = preset.id .. " " .. list[1]
			for i, v4 in ipairs(layout) do
				local v5 = false
				if v4.w >= (list[3] and 44 or 20) - 0.01 then
					v5 = v4.h >= (list[3] and 44 or 20) - 0.01
				end
				assert(v5, v3 .. " too small " .. v4.label .. (" %d x %d"):format(v4.w, v4.h))
				assert(
					v4.x - v4.w / 2 >= -0.5
						and v4.x + v4.w / 2 <= list[1] + 0.5
						and v4.y - v4.h / 2 >= -0.5
						and v4.y + v4.h / 2 <= list[2] + 0.5,
					v3 .. " outside " .. v4.label
				)
				for j = i + 1, #layout do
					local v6 = layout[j]
					assert(
						math.abs(v4.x - v6.x) >= (v4.w + v6.w) / 2 - 0.1
							or math.abs(v4.y - v6.y) >= (v4.h + v6.h) / 2 - 0.1,
						v3 .. " overlap " .. v4.label .. " / " .. v6.label
					)
				end
			end
		end
	end
	return "ok"
end

return KitRack