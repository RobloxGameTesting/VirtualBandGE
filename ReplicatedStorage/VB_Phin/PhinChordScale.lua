local PhinProfile = require(script.Parent:WaitForChild("PhinProfile"))

local PhinChordScale = {}

local v = {}

local function set(list) -- 2 equivalent calls inferred from this helper
	local result = {}
	for _, item in ipairs(list) do
		result[item % 12] = true
	end
	return result
end

local function pitchOf(i, p, id, p2) -- 4 equivalent calls inferred from this helper
	if p2 and p2.pitchAt then
		return p2.pitchAt(i, p)
	end
	return PhinProfile.midiAt(i, p, id)
end

function PhinChordScale.findVoicings(list, p, p2, options)
	options = options or {}
	local maxSpan = options.maxSpan or 4
	local limit = options.limit or 5
	local id = PhinProfile.getTuning(p2).Id
	local joined = table.concat(
		{ id, options.signature or "", table.concat(list, ","), tostring(p), maxSpan, limit },
		"|"
	)
	if v[joined] then
		return v[joined]
	end

	local result2 = set(list) -- inferred equivalent call

	local count = 0
	for _ in pairs(result2) do
		count += 1
	end

	local v2 = {}
	for i = 1, PhinProfile.StringCount do
		local v3 = { false }
		for j = 0, PhinProfile.PositionCount - 1 do
			local v4 = pitchOf(i, j, id, options) -- inferred equivalent call
			if v4 and result2[v4 % 12] then
				table.insert(v3, j)
			end
		end
		v2[i] = v3
	end

	local result = {}
	for _, v3 in ipairs(v2[1]) do
		for _, v4 in ipairs(v2[2]) do
			for _, v5 in ipairs(v2[3]) do
				local positions = { v3, v4, v5 }
				local count2 = 0
				local set2 = {}
				local v6, v7, v8
				for i = 1, 3 do
					local v9 = positions[i]
					if v9 ~= false then
						count2 += 1

						local v10 = pitchOf(i, v9, id, options) -- inferred equivalent call
						set2[v10 % 12] = true
						if v6 == nil or v10 < v6 then
							v6 = v10
						end
						if v9 > 0 then
							v7 = v7 and math.min(v7, v9) or v9
							v8 = v8 and math.max(v8, v9) or v9
						end
					end
				end
				local v9 = v7 and v8 - v7 or 0

				if not (count2 >= 2 and v9 <= maxSpan) then
					continue
				end

				local count3 = 0
				for _ in pairs(set2) do
					count3 += 1
				end
				local missing = {}
				for k in pairs(result2) do
					if not set2[k] then
						table.insert(missing, k)
					end
				end
				table.sort(missing)
				local score = count3 * 100 + count2 * 5 - v9 * 3
				if p ~= nil then
					if set2[p % 12] then score += 30 end
					if v6 % 12 == p % 12 then score += 20 end
				end
				table.insert(result, {
					Positions = positions,
					Complete = #missing == 0,
					Missing = missing,
					Score = score,
					Tie = (v3 == false and 0 or v3 + 1) * 289
						+ (v4 == false and 0 or v4 + 1) * 17
						+ (v5 == false and 0 or v5 + 1),
				})
			end
		end
	end

	table.sort(result, function(a, b): boolean
		if a.Score ~= b.Score then
			return a.Score > b.Score
		end
		return a.Tie < b.Tie
	end)
	while limit < #result do
		table.remove(result)
	end
	v[joined] = result
	return result
end

function PhinChordScale.availability(pcs, rootPc, p, options)
	local v2 = {}
	for k, v3 in pairs(options or {}) do
		v2[k] = v3
	end
	v2.limit = 1
	local v3 = PhinChordScale.findVoicings(pcs, rootPc, p, v2)[1]
	if not v3 then
		return "none"
	end
	if v3.Complete then
		return "full", v3
	end
	if rootPc ~= nil then
		local id = PhinProfile.getTuning(p).Id
		local flag = false
		for i = 1, 3 do
			local position = v3.Positions[i]
			if position ~= false and pitchOf(i, position, id, v2) % 12 == rootPc % 12 then -- inferred equivalent call
				flag = true
			end
		end
		if not flag then
			return "none"
		end
	end
	return "partial", v3
end

function PhinChordScale.scalePositions(list, p, p2)
	local id = PhinProfile.getTuning(p).Id
	local result = set(list) -- inferred equivalent call

	local perString = {}
	local set2 = {}
	for i = 1, PhinProfile.StringCount do
		perString[i] = {}
		for j = 0, PhinProfile.PositionCount - 1 do
			local v2 = pitchOf(i, j, id, p2) % 12 -- inferred equivalent call
			if result[v2] then
				table.insert(perString[i], j)
				set2[v2] = true
			end
		end
	end
	local missing = {}
	for k in pairs(result) do
		if not set2[k] then
			table.insert(missing, k)
		end
	end
	table.sort(missing)
	return { PerString = perString, Missing = missing }
end
local function inversionOf(data, list)
	local v2 = list[1]
	for _, item in ipairs(list) do
		if item.midi < v2.midi then v2 = item end
	end
	local tone = data.tones[data.pcTone[v2.midi % 12]]
	local deg = tone.deg
	if deg == 1 then return 0, "Root position", tone end
	if deg == 3 then return 1, "1st inversion (" .. tone.label .. " in bass)", tone end
	if deg == 5 then return 2, "2nd inversion (" .. tone.label .. " in bass)", tone end
	if deg == 7 and #data.tones >= 4 then
		return 3, "3rd inversion (" .. tone.label .. " in bass)", tone
	end
	return 4, tone.label .. " in bass", tone
end

function PhinChordScale.asEngineVoicings(data, data2, p, limit)
	local pcs = {}
	for i, tone in ipairs(data2.tones) do
		pcs[i] = tone.pc
	end
	local v2 = {
		limit = limit or 5,
		signature = data.signature,
		pitchAt = function(i, key) return data.pitch[i] and data.pitch[i][key] end,
	}
	local availability = PhinChordScale.availability(pcs, data2.rootPc, p, v2)
	if availability == "none" then return {} end
	local result = {}
	for _, v3 in ipairs(PhinChordScale.findVoicings(pcs, data2.rootPc, p, v2)) do
		local notes = {}
		local set2 = {}
		for i = PhinProfile.StringCount, 1, -1 do
			local position = v3.Positions[i]
			if position ~= false then
				local midi = data.pitch[i][position]
				notes[#notes + 1] = {
					row = i,
					fret = position,
					midi = midi,
					pc = midi % 12,
					tone = data2.pcTone[midi % 12],
					bind = data.bind[i][position],
				}
				set2[midi % 12] = true
			end
		end
		local v4 = set2[data2.rootPc] == true
		if not (#notes >= 2 and v4) then
			continue
		end
		local fret = 99
		local fret2 = -1
		local total = 0
		local count = 0
		for _, v5 in ipairs(notes) do
			if v5.fret < fret then fret = v5.fret end
			if fret2 < v5.fret then fret2 = v5.fret end
			total += v5.fret
			if v5.bind and v5.bind.shift then count += 1 end
		end
		local v5 = {}
		for i, v6 in ipairs(notes) do
			v5[i] = v6.row .. ":" .. v6.fret
		end
		local inversion, inversionName, bassTone = inversionOf(data2, notes)
		local names = {}
		for _, tone in ipairs(data2.tones) do
			if not set2[tone.pc] then names[#names + 1] = tone.name end
		end
		result[#result + 1] = {
			notes = notes, span = fret2 - fret, minFret = fret, maxFret = fret2, sumF = total,
			usesShift = count > 0 and data.shiftMatters ~= false,
			mixShift = count > 0 and count < #notes and data.shiftMatters ~= false,
			inversion = inversion, inversionName = inversionName, bassTone = bassTone,
			id = table.concat(v5, ","), level = "adv", score = -v3.Score, group = "partial" .. #result, partial = true,
			missing = names,
		}
	end

	return result
end

return PhinChordScale