local newVector3 = Vector3.new
local newCFrame = CFrame.new
local Angles = CFrame.Angles
local rad = math.rad
local sin = math.sin
local cos = math.cos
local _ = math.pi
local clamp = math.clamp
local floor = math.floor

local function smooth(value) -- 12 equivalent calls inferred from this helper
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function lerp(p, p2, p3) -- 6 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local v = { HiHatClosed = "HiHat", HiHatOpen = "HiHat", SnareSide = "Snare" }
local v2 = { HiHat = 3, Ride = 3, CrashRight = 4, Tom3 = 2, Tom2 = 1, Tom1 = -1, Snare = -2, CrashLeft = -4 }
local v3 = { L = Vector3.new(1, 3.75, -5.7), R = Vector3.new(-0.1, 3.8, -5.55) }

return function(state, data)
	local song = state.song
	local set = state.set
	local put = state.put
	local hits = { L = {}, R = {} }
	local feet = { L = {}, R = {} }
	local entries = {}
	local entries2 = {}
	local v4 = { HiHat = {}, Ride = {}, CrashLeft = {}, CrashRight = {} }
	local random = Random.new(7)

	local entries3 = {}
	for _, drum in ipairs(song.drums) do
		local v5 = drum[2]
		local v6 = v[v5] or v5
		if v4[v6] then table.insert(v4[v6], { drum[1], drum[3] / 90 }) end
		if v6 == "HiHat" then entries[#entries + 1] = { drum[1], v5 == "HiHatOpen" } end
		if v5 == "Kick" then
			local v7 = feet.R[#feet.R]
			local v8 = feet.L[#feet.L]
			local v9 = v7 and v7[1] or -9
			local v10 = v8 and v8[1] or -9
			table.insert(drum[1] - v9 < 0.12 and v10 < v9 and feet.L or feet.R, { drum[1] })
		else
			local v7 = entries3[#entries3]
			if not v7 or drum[1] - v7[1] > 0.02 then
				v7 = { drum[1], {} }
				entries3[#entries3 + 1] = v7
			end
			table.insert(v7[2], { drum[1], v6, clamp(drum[3] / 90, 0.45, 1.35) })
			if v6:find("Crash") or drum[3] > 104 then
				entries2[#entries2 + 1] = { drum[1], if v6:find("Crash") then 1 else 0.45 }
			end
		end
	end
	local v5 = { L = -9, R = -9 }
	local function give(key, list)
		local attribute = set:GetAttribute("Strike_" .. list[2])
		local v6 = attribute
			+ newVector3(
				(key == "L" and 0.13 or -0.13) * (v4[list[2]] and 0 or 1) + random:NextNumber(-0.05, 0.05),
				0,
				random:NextNumber(-0.07, 0.07)
			)
		table.insert(hits[key], { list[1], v6, list[3], list[2] })
		v5[key] = list[1]
	end
	for i, v6 in ipairs(entries3) do
		local v7 = v6[1]
		local v8 = v6[2]
		if #v8 > 1 then
			table.sort(v8, function(a, b): boolean return v2[a[2]] > v2[b[2]] end)
			give("R", v8[1])
			give("L", v8[2])
		else
			local v9 = v8[1][2]
			local v10 = if v2[v9] > 0 then "R" else "L"
			local v11 = math.min(
				v7 - (entries3[i - 1] and entries3[i - 1][1] or -9),
				(entries3[i + 1] and entries3[i + 1][1] or 1000000000) - v7
			)
			local isHiHat = v9 == "HiHat" or v9 == "Ride" or v9:find("Crash")
			if not isHiHat and v11 < 0.13 then v10 = v5.R > v5.L and "L" or "R" end
			if v7 - v5[v10] < 0.1 then v10 = v10 == "L" and "R" or "L" end
			give(v10, v8[1])
		end
	end
	state.hits = hits
	state.feet = feet

	local v6 = {}
	local v7 = {}
	local v8 = {}

	local entries4 = {}
	for _, list in pairs(hits) do
		for _, item in ipairs(list) do
			entries4[#entries4 + 1] = item
		end
	end
	table.sort(entries4, function(a, b): boolean return a[1] < b[1] end)
	local index = 1
	for i = 0, math.ceil(song.seconds * 40) + 40 do
		local v9 = i / 40 + 0.12
		while entries4[index] and entries4[index][1] < v9 - 0.6 do
			index += 1
		end
		local total = 0.05
		local total2 = 0.03
		local total3 = -0.29
		local total4 = 0.195
		local index2 = index
		while entries4[index2] and entries4[index2][1] < v9 + 0.6 do
			local v10 = entries4[index2]
			local v11 = math.exp(-((v10[1] - v9) / 0.2) ^ 2) * v10[3]
			total += v11
			total2 += v11 * v10[2].X
			total4 += v11 * v10[2].Y
			total3 += v11 * v10[2].Z
			index2 += 1
		end
		local v10 = clamp((total2 / total - 0.35) * 0.3, -0.62, 0.55)
		local v11 = total4 / total - 3.9
		local v12 = total3 / total + 5.8
		v6[i] = v10
		v8[i] = v11
		v7[i] = v12
	end

	local function read(list, p) -- 4 equivalent calls inferred from this helper
		local v9 = clamp(p * 40, 0, #list - 1)
		local v10 = floor(v9)
		return lerp(list[v10], list[v10 + 1], v9 - v10) -- inferred equivalent call
	end
	local function slam(p)
		local v9 = state.find(entries2, p)
		local v10 = entries2[v9]
		local v11 = entries2[v9 + 1]
		local total = 0
		if v11 and v11[1] - p < 0.26 then
			total += v11[2] * 0.5 * (1 - cos(math.pi * (1 - (v11[1] - p) / 0.26)))
		end
		if v10 then
			local v12 = p - v10[1]
			local v13 = v11 and v11[1] - v10[1] < 0.26 and clamp((v11[1] - p) / (v11[1] - v10[1]), 0, 1) or 1
			total += v10[2] * v13 * (v12 < 0.12 and cos(math.pi * v12 / 0.12) or -math.exp(-(v12 - 0.12) * 6))
		end
		return clamp(total, -1.1, 1.1)
	end

	local v9 = { L = set.Gear.StickL:GetChildren(), R = set.Gear.StickR:GetChildren() }
	local v10 = {}
	for _, list in pairs(v9) do
		for _, item in ipairs(list) do
			v10[item] = state.at:ToObjectSpace(item.CFrame)
		end
	end
	local v11 = {}
	for k, v12 in pairs(v4) do
		for _, child in ipairs(set.Drums[k]:GetChildren()) do
			if child.Name == "CymbalPlate" or child.Name:find("CymbalCup") then
				v11[#v11 + 1] = { child, state.at:ToObjectSpace(child.CFrame), v12, k }
			end
		end
	end
	local v12 = {}
	local v13 = {}
	local position, v14
	for _, child in ipairs(set.Drums.Pedals:GetChildren()) do
		local objectSpace = state.at:ToObjectSpace(child.CFrame)
		if child.Name:find("Main_Axle") then position = objectSpace.Position end
		if child.Name:find("Main_Beater") then
			v12[#v12 + 1] = { child, objectSpace }
		elseif child.Name:find("Main_TractionBoard") or child.Name:find("Main_DeckInlay") then
			v13[#v13 + 1] = { child, objectSpace }
			if child.Name:find("Traction") then
				v14 = objectSpace.Position - Vector3.new(0, 0.05, 0.45)
			end
		end
	end

	local v15 = {
		L = Vector3.new(1, 4.52, -6.85),
		R = Vector3.new(-0.93, 4.52, -6.85),
	}
	local function around(key, p, p2, alpha)
		local vector = p - v15[key]
		local v16 = p2 - v15[key]
		local angle = vector:Angle(v16)
		if angle < 0.02 then return p:Lerp(p2, alpha) end
		local v17 = (vector.Unit * sin((1 - alpha) * angle) + v16.Unit * sin(alpha * angle)) / sin(angle)
		return v15[key] + v17 * lerp(vector.Magnitude, v16.Magnitude, alpha) -- inferred equivalent call
	end

	local function stroke(key, p)
		local v16 = hits[key]
		local v17 = state.find(v16, p)
		local v18 = v16[v17]
		local v19 = v16[v17 + 1]
		local v20 = v18 and v18[2] or v3[key]
		local v21 = v19 and v19[2] or v3[key]
		local v22 = v19 and v19[3] or 0.7
		local v23 = v18 and p - v18[1] or 9
		local v24 = v19 and v19[1] - p or 9
		local flag = false
		if v23 + v24 > 1.1 then
			if v24 < 0.6 then
				v23 = 0.6 - v24
				v20 = v3[key]
				flag = true
			else
				local v25 = smooth(v23 / 0.5) -- inferred equivalent call
				return
					around(key, v20, v3[key], v25),
					(1 - (1 - clamp(v23 / 0.12, 0, 1)) ^ 2) * math.rad(20),
					0.32 * v25
			end
		end
		local v25 = v23 + v24
		local v26 = math.min(math.rad(335) * v25 / 3.3, math.rad(76)) * math.min(1, v22 / 1.15) ^ 0.8
		local v27 = math.max(v26 * 1.571 / math.rad(335), 0.045)
		local v28 = math.max(v25 - v27, 0.02)
		local v29
		if flag then
			v29 = lerp(math.rad(20) / v26, 1, smooth(v23 / v28)) -- inferred equivalent call
		elseif v25 > 0.26 then
			v29 = (1 - (1 - clamp(v23 / 0.12, 0, 1)) ^ 2) * 0.36 + 0.64 * smooth((v23 / v28 - 0.2) / 0.8) -- inferred equivalent call
		else
			v29 = sin(math.pi / 2 * clamp(v23 / v28, 0, 1))
		end
		local v30 = v24 < v27 and sin(math.pi / 2 * v24 / v27) or 1
		local v31 = math.min(0.95, 0.05 + 0.9 * v25) * math.min(1.1, v22) ^ 1.3
		local v32 = clamp(v25 * 0.55, 0.06, 0.26)
		local v35 = v31 * smooth(v23 / math.max(v25 - v32, 0.03)) * smooth(v24 / v32) -- inferred equivalent call
		if flag then
			v35 = math.max(v35, 0.32 * smooth(v24 / 0.3)) -- inferred equivalent call
		end
		local magnitude = (v21 - v20).Magnitude
		local v36 = clamp(
			(v23 - 0.005)
				/ math.min(v25 * (v25 < 0.26 and 1 or 0.7 + 0.2300000000000001 * clamp(magnitude / 2.4, 0, 1)), 0.45),
			0,
			1
		)
		local v37 = v25 < 0.36 and lerp(v36, smooth(v36), 0.18) or smooth(v36) -- inferred equivalent call
		local v38 = math.min(0.16 * magnitude, 0.4) * sin(math.pi * v37) * math.min(1, (v25 / 0.3) ^ 2)
		return around(key, v20, v21, v37), v26 * v29 * v30, v35 + v38
	end

	local function foot(p, p2)
		local v16 = state.find(p, p2)
		local v17 = p[v16] and p2 - p[v16][1] or 9
		local v18 = p[v16 + 1] and p[v16 + 1][1] - p2 or 9
		local v19 = math.min(0.24, (v17 + v18) * 0.85)
		local v20 = v18 < v19 and sin(math.pi * (1 - v18 / v19)) * math.min(1, (v17 + v18) / 0.45) or 0
		return math.max(1 - smooth((v17 - 0.03) / 0.11), 1 - smooth(v18 / 0.07)), v20, math.min(v17, v18) -- inferred equivalent call
	end

	local v16 = if song.bpm > 150 then 0.5 else 1
	return function(p, p2, p3)
		local energy = if p2 then 0 else state.energy(p)
		local beat = state.beat(p)
		local v17 = if p2 then 0 else (cos(2 * math.pi * v16 * (beat - 1)) * 0.5 + 0.5) ^ 1.5
		local v18 = if p2 then 0 else cos(2 * math.pi * beat) * 0.5 + 0.5
		local v19 = if p2 then 0 else sin(p3 * 1.6)
		local v20 = if p2 then 0 else slam(p)
		local v21 = if p2 then 0 else slam(p + 0.05)
		local v22 = read(v6, p) -- inferred equivalent call
		local v23 = read(v7, p) -- inferred equivalent call
		local v24 = read(v8, p) -- inferred equivalent call
		local v25, v26, v27 = stroke("L", p)
		local v28, v29, v30 = stroke("R", p)
		local _, _, v31 = stroke("L", p + 0.055)
		local _, _, v32 = stroke("R", p + 0.055)
		local v35 = clamp((v32 - v31) * 0.2, -0.22, 0.22)
		data.torso(
			newCFrame(0.04 + 0.06 * v22, 2.94 - 0.035 * v18 * energy + 0.05 * v20, -6.92)
				* Angles(0.05 * v21, math.pi + v22 * 0.35, v35 * 0.25),
			Angles(
				rad(-3 - 3 * v17 * energy + 0.8 * v19)
					- 0.12 * v23
					+ clamp(v24, -1, 1) * 0.09
					+ 0.17 * v21
					+ 0.05 * (v27 + v30),
				v22 * 1.05,
				v35 - v22 * 0.12
			),
			Angles(
				math.rad(2) - rad(9 + 12 * energy) * v17 * energy + 0.16 * v21,
				clamp(read(v6, p + 0.18) * 0.75, -0.5, 0.5), -- inferred equivalent call
				-v35 * 0.6 + sin(math.pi * beat / 2) * math.rad(3) * energy
			)
		)
		for _, v36 in ipairs({
			"L",
			"R",
		}) do
			local v37 = v36 == "L" and v25 or v28
			local v38 = v36 == "L" and v26 or v29
			local v39 = v36 == "L" and v27 or v30
			local v40 = if v36 == "L" then "Left" else "Right"
			local shoulder = data.shoulder(v40)
			local vector3 = newVector3(if v36 == "L" then 1 else -1, 0, 0)
			local unit = ((v37 - shoulder) * Vector3.new(1, 0, 1)).Unit
			local unit2 = (unit - vector3 * 0.14).Unit
			local v41 = -0.42 + 0.52 * clamp((v37.Y - 3.2) / 2.4, 0, 1)
			local v42 = unit2 * cos(v41) + Vector3.new(0, 1, 0) * sin(v41)
			local v43 = clamp(((v37 - shoulder) * Vector3.new(1, 0, 1)).Magnitude - 1.15, 0.72, 1.42)
			local v44 = v37
				- v42 * v43
				+ Vector3.new(0, 1, 0) * (0.66 * v39)
				- unit2 * (0.14 * v39)
				+ vector3 * (0.14 * v39)
			local dot = (v44 - shoulder):Dot(unit2)
			v44 += unit2 * (math.log(math.exp((0.74 + 0.15 * v39 - dot) * 6) + 1) / 6) * smooth(v39 / 0.5) -- inferred equivalent call
			local v45 = math.min(v41 + v38, 1.35)
			local v46 = unit2 * cos(v45) + Vector3.new(0, 1, 0) * sin(v45)

			local unit3 = (v44 - v46 * 0.16 - shoulder).Unit
			local cframe = CFrame.fromRotationBetweenVectors(Vector3.new(0, 0, 1), unit3)
				* (vector3 * (0.5 + 0.35 * v39) - Vector3.new(0, 1, 0))
			local arm = data.arm(v40, v44 - v46 * 0.16, cframe, v46)
			local v47 = arm + v46 * (v43 + 0.16)
			local cframe2 = CFrame.lookAlong(v47 - v46 * 1.55, -v46)
			for _, v48 in ipairs(v9[v36]) do
				put(v48, cframe2 * v10[v48])
			end
			local probe = state.probe
			local probe2 = state.probe
			local v48 = v36 .. "dir"
			probe[v36] = v47
			probe2[v48] = v46
		end
		local kick, v37 = foot(feet.R, p)
		state.probe.kick = kick
		data.leg(
			"Right",
			newVector3(-0.07, 1.08 + 0.17 * v37 + 0.06 * (1 - kick), -6.15 - 0.05 * v37),
			Vector3.new(-0.35, 0.8, 1),
			CFrame.lookAlong(Vector3.new(0, 0, 0), newVector3(0, -0.3 * kick - 0.1 - 0.2 * v37, 1))
		)
		local v38, v39, v40 = foot(feet.L, p)
		local v41 = 1 - smooth((v40 - 0.25) / 0.3) -- inferred equivalent call
		local v42 = (if p2 then 0 else (cos(2 * math.pi * beat) * 0.5 + 0.5) ^ 2) * math.min(energy, 1)
		local v43 = math.min(energy, 1) - v42
		data.leg(
			"Left",
			newVector3(1.22, 1.1 + lerp(0.1 * v43, 0.12 * v39, v41), -6.2), -- inferred equivalent call
			Vector3.new(0.45, 0.8, 1),
			CFrame.lookAlong(
				Vector3.new(0, 0, 0),
				newVector3(0.3, lerp(-0.05 - 0.2 * v43, -0.3 * v38 - 0.1 - 0.2 * v39, v41), 1) -- inferred equivalent call
			)
		)
		for _, v44 in ipairs(v12) do
			put(v44[1], newCFrame(position) * Angles(rad(-34 * (1 - kick)), 0, 0) * newCFrame(-position) * v44[2])
		end
		for _, v44 in ipairs(v13) do
			put(v44[1], newCFrame(v14) * Angles(rad(-9 * (1 - kick)), 0, 0) * newCFrame(-v14) * v44[2])
		end
		local v44 = state.find(entries, p)
		local v45 = if entries[v44] and entries[v44][2] then 0.07 else 0
		for _, v46 in ipairs(v11) do
			local v47 = v46[3][state.find(v46[3], p)]
			local v48 = v47 and p - v47[1] or 9
			local isHiHat = v46[4] == "HiHat"
			local v49 = v48 < 2 and (isHiHat and 0.04 or 0.24) * v47[2] * math.exp(-v48 * 2.6) * sin(v48 * 13 + 0.5)
				or 0
			put(
				v46[1],
				newCFrame(v46[2].Position + newVector3(0, isHiHat and v45 or 0, 0))
					* Angles(v49, 0, v49 * 0.4)
					* v46[2].Rotation
			)
		end
	end
end