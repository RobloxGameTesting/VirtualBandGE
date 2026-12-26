local VBLoadRig = {}
local newVector3 = Vector3.new
local newCFrame = CFrame.new
local Angles = CFrame.Angles
local rad = math.rad
local sin = math.sin
local cos = math.cos
local _ = math.pi
local clamp = math.clamp
local floor = math.floor

local function smooth(value) -- 11 equivalent calls inferred from this helper
	value = clamp(value, 0, 1)
	return value * value * (3 - 2 * value)
end
local function lerp(p, p2, p3) -- 7 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local function align(p, unit, vector)
	local unit2 = p.Unit
	local v = Vector3.new(0, 0, 1) - unit2 * unit2.Z
	if v.Magnitude < 0.001 then v = Vector3.new(1, 0, 0) - unit2 * unit2.X end
	v = v.Unit
	local unit3 = unit.Unit
	local v2 = vector - unit3 * vector:Dot(unit3)
	if v2.Magnitude < 0.001 then v2 = Vector3.new(0, 1, 0) - unit3 * unit3.Y end
	return CFrame.fromMatrix(Vector3.new(0, 0, 0), unit3, v2.Unit)
		* CFrame.fromMatrix(Vector3.new(0, 0, 0), unit2, v):Inverse()
end
local function hinge(p, p2, vector)
	local unit = p.Unit
	local unit2 = (Vector3.new(1, 0, 0) - unit * unit.X).Unit
	local unit3 = p2.Unit
	local v = vector - unit3 * vector:Dot(unit3)
	if v.Magnitude < 0.001 then v = Vector3.new(1, 0, 0) end
	return CFrame.fromMatrix(Vector3.new(0, 0, 0), unit3, v.Unit)
		* CFrame.fromMatrix(Vector3.new(0, 0, 0), unit, unit2):Inverse()
end
local v = {
	Waist = { "LowerTorso", "UpperTorso", "WaistRigAttachment" }, Neck = { "UpperTorso", "Head", "NeckRigAttachment" },
}
for _, v2 in ipairs({
	"Left",
	"Right",
}) do
	local v3 = v2 .. "Shoulder"
	v[v3] = { "UpperTorso", v2 .. "UpperArm", v2 .. "ShoulderRigAttachment" }
	local v4 = v2 .. "Elbow"
	v[v4] = { v2 .. "UpperArm", v2 .. "LowerArm", v2 .. "ElbowRigAttachment" }
	local v5 = v2 .. "Wrist"
	v[v5] = { v2 .. "LowerArm", v2 .. "Hand", v2 .. "WristRigAttachment" }
	local v6 = v2 .. "Hip"
	v[v6] = { "LowerTorso", v2 .. "UpperLeg", v2 .. "HipRigAttachment" }
	local v7 = v2 .. "Knee"
	v[v7] = { v2 .. "UpperLeg", v2 .. "LowerLeg", v2 .. "KneeRigAttachment" }
	local v8 = v2 .. "Ankle"
	v[v8] = { v2 .. "LowerLeg", v2 .. "Foot", v2 .. "AnkleRigAttachment" }
end
local function readBody(instance)
	local body = { part = {}, j = {}, extra = {} }
	for _, part in ipairs(instance:GetChildren()) do
		if part:IsA("BasePart") then body.part[part.Name] = part end
	end
	for k, v2 in pairs(v) do
		local v3 = body.part[v2[1]]
		local v4 = body.part[v2[2]]
		body.j[k] = { v3[v2[3]].Position, v4[v2[3]].Position }
	end
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:GetAttribute("On") then
			body.extra[#body.extra + 1] = {
				descendant,
				descendant:GetAttribute("On"),
				descendant:GetAttribute("Part") or "Head",
			}
		end
	end
	return body
end

local v2 = {}

function VBLoadRig.new(song, instance, list)
	local v3 = {
		song = song,
		set = instance,
		at = instance:GetPivot(),
		parts = {},
		cfs = {},
		n = 0,
		probe = {},
		miss = 0,
		align = align,
	}
	local function put(p, p2) -- 2 equivalent calls inferred from this helper
		v3.n += 1
		local parts = v3.parts
		local n = v3.n
		local cfs = v3.cfs
		local n2 = v3.n
		local v4 = v3.at * p2
		parts[n] = p
		cfs[n2] = v4
	end
	v3.put = put
	local v4 = {}
	function v3.find(node, p)
		local index = v4[node] or 0
		if index > 0 and p < node[index][1] then index = 0 end
		while node[index + 1] and node[index + 1][1] <= p do
			index += 1
		end
		v4[node] = index
		return index
	end
	local v5 = {}
	for _, item in ipairs(list) do
		local v6 = { body = readBody(instance.Band[item]) }
		local body = v6.body
		local at = {}
		v6.at = at
		function v6.torso(lowerTorso, p, p2)
			at.LowerTorso = lowerTorso
			at.UpperTorso = lowerTorso * newCFrame(body.j.Waist[1]) * p * newCFrame(-body.j.Waist[2])
			at.Head = at.UpperTorso * newCFrame(body.j.Neck[1]) * p2 * newCFrame(-body.j.Neck[2])
		end
		local function limb(key, key2, key3, key4, key5, key6, key7, p, vector, p2, p3)
			local v7 = at[key] * body.j[key5][1]
			local v8 = body.j[key6][1] - body.j[key5][2]
			local v9 = body.j[key7][1] - body.j[key6][2]
			local magnitude = v8.Magnitude
			local magnitude2 = v9.Magnitude
			local v10 = p - v7
			local magnitude3 = clamp(
				v10.Magnitude,
				math.abs(magnitude - magnitude2) + 0.02,
				magnitude + magnitude2 - 0.005
			)
			if v10.Magnitude - magnitude3 > 0.02 then v3.miss += 1 end
			local unit = v10.Unit
			local v11 = clamp(
				(magnitude * magnitude + magnitude3 * magnitude3 - magnitude2 * magnitude2)
					/ (2 * magnitude * magnitude3),
				-1,
				1
			)
			local v12 = vector - unit * vector:Dot(unit)
			local unit2 = v12.Magnitude > 0.001 and v12.Unit or Vector3.new(0, 1, 0)
			local v13 = unit * v11 + unit2 * math.sqrt(1 - v11 * v11)
			local v14 = v7 + v13 * magnitude
			local v15 = v7 + unit * magnitude3
			local v16 = unit2:Cross(unit) * p2
			at[key2] = newCFrame(v7) * hinge(v8, v13, v16) * newCFrame(-body.j[key5][2])
			local v17 = hinge(v9, v15 - v14, v16)
			at[key3] = newCFrame(v14) * v17 * newCFrame(-body.j[key6][2])

			at[key4] = newCFrame(v15)
				* (typeof(p3) == "Vector3" and hinge(-Vector3.new(0, 1, 0), p3, v17.RightVector) or p3 or v17)
				* newCFrame(-body.j[key7][2])
			return v15
		end
		function v6.arm(p, p2, vector, p3)
			return limb(
				"UpperTorso",
				p .. "UpperArm",
				p .. "LowerArm",
				p .. "Hand",
				p .. "Shoulder",
				p .. "Elbow",
				p .. "Wrist",
				p2,
				vector,
				1,
				p3
			)
		end
		function v6.leg(p, p2, vector, p3)
			return limb(
				"LowerTorso",
				p .. "UpperLeg",
				p .. "LowerLeg",
				p .. "Foot",
				p .. "Hip",
				p .. "Knee",
				p .. "Ankle",
				p2,
				vector,
				-1,
				p3
			)
		end
		function v6.shoulder(p)
			return at.UpperTorso * body.j[p .. "Shoulder"][1]
		end
		v6.pose = v2[item](v3, v6)
		v5[#v5 + 1] = v6
	end

	local v6 = {
		Intro = 0.35,
		["Band in"] = 0.7,
		["Verse 1"] = 0.6,
		["Verse 2"] = 0.7,
		Build = 0.85,
		Chorus = 1,
		Break = 0.45,
		Solo = 1,
		["Last chorus"] = 1.1,
		Ending = 1.1,
	}
	function v3.energy(p)
		local v7 = v3.find(song.sections, p)
		local section = song.sections[math.max(v7, 1)]
		local section2 = song.sections[math.max(v7 - 1, 1)]
		return lerp(section2[4] or v6[section2[2]] or 0.7, section[4] or v6[section[2]] or 0.7, smooth(p - section[1])) -- inferred equivalent call
	end
	function v3.beat(p)
		return p * song.bpm / 60
	end

	function v3.step(dt, p, p2)
		v3.n = 0
		for _, v7 in ipairs(v5) do
			v7.pose(dt, p2, p)
			for k, v8 in pairs(v7.at) do
				local v9 = v7.body.part[k]
				if v9 then
					put(v9, v8) -- inferred equivalent call
				end
			end
			for _, v8 in ipairs(v7.body.extra) do
				put(v8[1], v7.at[v8[3]] * v8[2]) -- inferred equivalent call
			end
		end
		for i = #v3.parts, v3.n + 1, -1 do
			local parts = v3.parts
			local cfs = v3.cfs
			parts[i] = nil
			cfs[i] = nil
		end
		workspace:BulkMoveTo(v3.parts, v3.cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end

	v3.step(0, 0, true)
	local n = v3.n
	v3.count = n
	return v3
end

v2.Drums = require(script:WaitForChild("Drummer", 15))

local function guitarist(key, position, degrees, data) -- 3 equivalent calls inferred from this helper
	return function(state, data2)
		local song = state.song
		local set = state.set
		local put = state.put
		local v3 = song[data.part]
		local v4 = set.Gear[key]
		local nut = v4:GetAttribute("Nut")
		local bridge = v4:GetAttribute("Bridge")
		local stringY = v4:GetAttribute("StringY")
		local v5 = nut.Z - bridge.Z
		local v6 = {}
		for _, child in ipairs(v4:GetChildren()) do
			v6[#v6 + 1] = { child, newCFrame(0, 0, -bridge.Z) * state.at:ToObjectSpace(child.CFrame) }
		end
		local v7 = data.bass and 4 or 6
		local v8 = data.bass and 0.055 or 0.033
		local function lane(p) -- 2 equivalent calls inferred from this helper
			return ((v7 + 1) / 2 - p) * v8
		end
		local v9 = 30 / song.bpm
		local v10 = {}
		local fret2 = 3
		for i, v11 in ipairs(v3) do
			local minValue = 99
			local maxValue = 0
			local total = 0
			for _, v12 in ipairs(v11[5]) do
				total += lane(v12[1]) / #v11[5] -- inferred equivalent call
				if v12[2] > 0 then
					minValue = math.min(minValue, v12[2])
					maxValue = math.max(maxValue, v12[2])
				end
			end
			if maxValue > 0 then
				fret2 = #v11[5] > 1 and (minValue + maxValue) / 2 or v11[5][1][2]
			end
			local v12 = v11[1] / v9
			local v13 = math.min(
				v11[1] - (v3[i - 1] and v3[i - 1][1] or -9),
				(v3[i + 1] and v3[i + 1][1] or 1000000000) - v11[1]
			)
			local v14 = math.round(v13 < v9 * 0.75 and v12 * 2 or v12) % 2 == 0
			local v15

			if data.bass then
				v15 = 0.07
			elseif #v11[5] > 2 then
				v15 = 0.3
			elseif #v11[5] > 1 then
				v15 = 0.15
			elseif v13 < v9 * 0.75 then
				v15 = 0.08
			else
				v15 = 0.11
			end
			v10[i] = {
				v11[1],
				fret = fret2,
				dir = v14 and 1 or -1,
				amp = math.min(v15, v13 * 0.72 + 0.02) * (v11[3] / 90),
				lane = total,
				mute = v11[4] == "mute",
				top = #v11[5] == 1 and lane(v11[5][1][1]) or 0, -- inferred equivalent call
				bend = v11[6],
			}
		end
		state.plays = state.plays or {}
		state.plays[key] = v10
		local function neckZ(p) -- 2 equivalent calls inferred from this helper
			return v5 * 2 ^ (-math.max(p - 0.5, 0.4) / 12)
		end
		local v11 = newCFrame(position) * Angles(0, rad(degrees), 0)
		local rightVector = v11.RightVector
		local lookVector = v11.LookVector
		local phase = data.phase or 0
		local v12 = song.bpm > 150 and 0.5 or 1
		local v13, v14
		if data.part == "lead" then
			for i, section in ipairs(song.sections) do
				if section[2] == "Solo" then
					v13 = v13 or section[1]
					v14 = song.sections[i + 1] and song.sections[i + 1][1] or song.seconds
				end
			end
		end
		return function(p, p2, p3)
			local energy = if p2 then 0 else state.energy(p)
			local v15 = state.beat(p) + phase * 0.02
			local v16 = (cos(2 * math.pi * v15) * 0.5 + 0.5) ^ 1.5 * energy
			local v17 = (cos(2 * math.pi * v12 * (v15 - 1)) * 0.5 + 0.5) ^ 1.6 * energy
			local v18 = sin(math.pi * v15 / 2 * v12 + phase) * math.min(energy, 1.1)
			local v19 = if p2 then 0 else sin(p3 * 1.5 + phase)
			local v20 = v13 and not p2 and smooth((p - v13) / 1.4) * (1 - smooth((p - v14) / 1.4)) or 0 -- inferred equivalent call
			local v21 = v20 * (sin(p * 0.8) * 0.5 + 0.5)
			local v22 = state.find(v10, p)
			local v23 = v10[v22]
			local v24 = v10[v22 + 1]
			data2.torso(
				v11
					* newCFrame(v18 * 0.2, 2.28 - 0.1 * v16 - 0.05 * energy, 0.05 * v20)
					* Angles(rad(3 * v20), rad(v18 * 7), rad(v18 * -4)),
				Angles(
					rad(-5 - 5 * v16 - 6 * v17 * (1 - 0.6 * v20) + v19 + 9 * v20 + 6 * v21),
					rad(v18 * 6),
					rad(v18 * 5)
				),
				Angles(
					rad(-8 - (8 + 14 * energy) * v17 * (1 - 0.55 * v20) + 4 * v20 + 8 * v21),
					rad(data.look or 12) * (1 + 0.8 * v20) + rad(v18 * 7),
					rad(v18 * 5)
				)
			)

			local v25 = rad(data.tilt or 17) + rad(v18 * 4 + 9 * v20 + 7 * v21 + 2 * v16)
			local unit = newVector3(-cos(v25), sin(v25), -0.16).Unit
			local vector = Vector3.new(0, 0.1, -1)
			local unit2 = (vector - unit * vector:Dot(unit)).Unit
			local v26 = data2.at.UpperTorso
				* CFrame.fromMatrix(newVector3(data.x or 0.5, data.y or -0.62, -0.7), unit2:Cross(unit), unit2, unit)
			for _, v27 in ipairs(v6) do
				put(v27[1], v26 * v27[2])
			end
			local rightVector2 = v26.RightVector
			local upVector = v26.UpVector
			local v27 = -v26.LookVector

			local fret = v23 and v23.fret or v10[1] and v10[1].fret or 3
			local v28 = fret
			local v29 = v23 and math.exp(-(p - v23[1]) * 9) or 0
			local v30 = 0
			if v24 and v24.fret ~= fret then
				local v31 = math.min(math.abs(v24.fret - fret) * 0.022 + 0.21, v24[1] - (v23 and v23[1] or -1))
				local v32 = clamp(1 - (v24[1] - p) / v31, 0, 1)
				v32 = lerp(v32, smooth(v32), clamp((v31 - 0.08) / 0.12, 0.1, 1)) -- inferred equivalent call
				v28 = lerp(fret, v24.fret, v32) -- inferred equivalent call
				v30 = sin(math.pi * v32) * 0.06
			end
			local v31 = v23 and v20 > 0.5 and p - v23[1] > 0.22 and sin(p * 34) * 0.02 or 0
			local v32 = 0
			local v34 = 0
			if v23 and v23.bend then
				local v35 = v24 and smooth((v24[1] - p) / 0.1) or 1 -- inferred equivalent call
				v32 = 0.1 * smooth((p - v23[1]) / 0.2) * v35 -- inferred equivalent call
				v34 = v23.bend * v35
			end
			if v24 and v24.bend then
				v34 = math.max(v34, v24.bend * smooth(1 - (v24[1] - p) / 0.14)) -- inferred equivalent call
			end
			local v35 = neckZ(v28 - v34) + v31 -- inferred equivalent call
			local unit3 = (rightVector2 * 0.85 + upVector * 0.4).Unit
			local v36 = v26
				* newVector3(-0.24 - v30 + v32 + (v23 and v23.top or 0) * 0.5, stringY - 0.3 + 0.05 * v29 - v30, v35)
			state.probe[key .. "Fret"] = { v36, v26 * newVector3(0, stringY, neckZ(fret)) } -- inferred equivalent call
			local v37 = -Vector3.new(0, 1, 0) - rightVector * 0.5 - lookVector * 0.2
			data2.arm("Left", v36 - unit3 * 0.2, v37, align(-Vector3.new(0, 1, 0), unit3, -v27))

			local v38 = 0

			local v39 = v23 and p - v23[1] or 9
			local v40 = v24 and v24[1] - p or 9
			local v41 = v23 and v24 and v24[1] - v23[1] or 9
			local v42 = math.min(0.06, v41 * 0.3)
			local v43 = v23 and v23.lane - v23.dir * v23.amp or 0
			local v44 = v24 and v24.lane + v24.dir * v24.amp or 0
			local selected

			if v23 and v39 < v42 then
				selected = v23.lane - v23.dir * v23.amp * sin(math.pi / 2 * v39 / v42)
			elseif v24 and v40 < v42 then
				selected = v24.lane + v24.dir * v24.amp * sin(math.pi / 2 * v40 / v42)
			else
				local v46 = math.min(v41 - v42 * 2, 0.3)
				local v47 = v24 and smooth(1 - (v40 - v42) / math.max(v46, 0.01)) or 0 -- inferred equivalent call
				selected = lerp(v43, v44, v47) -- inferred equivalent call

				v38 = sin(math.pi * v47) * 0.05
			end
			local v46 = v5 * (if v23 and v23.mute then 0.08 else 0.17)
			local v47 = v26 * newVector3(selected, stringY + 0.03 + v38, v46)
			state.probe[key .. "Pick"] = selected
			local unit4 = (v27 * 0.62 - rightVector2 * (0.42 - selected * 0.95) - upVector * 0.5).Unit
			data2.arm(
				"Right",
				v47 - unit4 * 0.32 + upVector * 0.1,
				-Vector3.new(0, 1, 0) * (0.8 - selected) + rightVector * 1 - lookVector * 0.55,
				align(-Vector3.new(0, 1, 0), unit4, rightVector2)
			)

			local v48 = energy * (cos(2 * math.pi * v15) * 0.5 + 0.5) ^ 2
			data2.leg(
				"Left",
				v11 * Vector3.new(-0.62, 0.27, -0.28),
				lookVector * 1 - rightVector * 0.2,
				v11.Rotation * Angles(0, math.rad(14), 0)
			)
			data2.leg(
				"Right",
				v11 * newVector3(0.62, 0.27 + 0.1 * (energy - v48), 0.12),
				lookVector * 1 + rightVector * 0.2,
				v11.Rotation * Angles(rad(-9 * (energy - v48)), math.rad(-16), 0)
			)
		end
	end
end

v2.Lead = guitarist("Lead", Vector3.new(-3.1, 0, 3.4), 194, { -- inferred equivalent call
	part = "lead",
	tilt = 20,
	look = 14,
	phase = 0,
	x = 0.6,
})
v2.Bass = guitarist("Bass", Vector3.new(3.7, 0, 2.7), 164, { -- inferred equivalent call
	part = "bass",
	bass = true,
	tilt = 22,
	look = 10,
	phase = 1.3,
	x = 0.8,
	y = -0.68,
})
v2.Rhythm = guitarist("Rhythm", Vector3.new(8.3, 0, 0.9), 154, { -- inferred equivalent call
	part = "rhythm",
	tilt = 14,
	look = 16,
	phase = 2.4,
	x = 0.98,
	y = -0.5,
})

local set = { [1] = true, [3] = true, [6] = true, [8] = true, [10] = true }
function v2.Keys(data, data2)
	local song = data.song
	local set2 = data.set
	local put = data.put
	local cframe = data.at:ToObjectSpace(set2.Keys:GetPivot())
	local valuesByKey = {}
	local v3 = { L = {}, R = {} }
	local set3 = {}
	for _, child in ipairs(set2.Keys:GetChildren()) do
		local v4 = tonumber(child.Name:match("^Key_(%d+)$"))
		if v4 then
			local objectSpace = cframe:ToObjectSpace(data.at:ToObjectSpace(child.CFrame))
			valuesByKey[v4] = {
				part = child,
				cf = objectSpace,
				x = objectSpace.X,
				top = objectSpace.Y + child.Size.Y / 2,
				hinge = newCFrame(objectSpace.X, objectSpace.Y, objectSpace.Z + child.Size.Z / 2),
				press = 0,
			}
		end
	end
	for _, key in ipairs(song.keys) do
		local total = 0
		local total2 = 0
		for _, v4 in ipairs(key[5]) do
			total += valuesByKey[v4].x / #key[5]
			total2 += set[v4 % 12] and 1 / #key[5] or 0
		end
		table.insert(v3[key[4]], { key[1], key[2], total, total2, key[3] / 90 })
	end
	local function hand(key, p)
		local v4 = v3[key]
		local v5 = data.find(v4, p)
		local v6 = v4[v5]
		local v7 = v4[v5 + 1]
		local v8 = (v6 or v7)[3]
		local v9 = 0.3
		local v10 = (v6 or v7)[4]
		if v6 then
			v9 = 0.24 * smooth((p - v6[1] - v6[2]) / 0.12) -- inferred equivalent call
		end
		if v7 then
			local v11 = v7[1] - (v6 and v6[1] or -9)
			local v12 = math.min(0.24, v11 * 0.6)
			local v13 = 1 - (v7[1] - p) / v12
			if v13 > 0 then
				if v6 then
					v8 = lerp(v8, v7[3], smooth(v13 * 1.25)) -- inferred equivalent call
					v10 = lerp(v10, v7[4], v13) -- inferred equivalent call
				end
				local v14 = math.min(0.14 + v11 * 0.25, 0.34) * v7[5]
				v9 = v13 < 0.6 and lerp(v9, v14, smooth(v13 / 0.6)) or v14 * (1 - ((v13 - 0.6) / 0.4) ^ 2) -- inferred equivalent call
			end
		end
		return v8, v9, v10
	end
	local rotation = cframe.Rotation
	local vectorToWorldSpace = cframe:VectorToWorldSpace(Vector3.new(0, 0, 1))
	local vectorToWorldSpace2 = cframe:VectorToWorldSpace(Vector3.new(1, 0, 0))
	return function(p, p2, p3)
		local energy = if p2 then 0 else data.energy(p)
		local beat = data.beat(p)
		local v4 = (cos(2 * math.pi * beat * (song.bpm > 150 and 0.5 or 1)) * 0.5 + 0.5) ^ 1.6 * energy
		local v5 = sin(math.pi * beat / 4) * (if p2 then 0 else 0.6 + 0.5 * energy)
		local v6 = if p2 then 0 else sin(p3 * 1.4)
		local v7, keysL, v8 = hand("L", p)
		local v9, keysR, v10 = hand("R", p)
		local v11 = (hand("L", p - 0.1) + hand("R", p - 0.1) + v7 + v9) / 4
		data2.torso(
			cframe * newCFrame(v11 * 0.2, 2.62, -2.2) * Angles(0, math.pi, 0),
			Angles(
				rad(-9 - 9 * v4 + v6) + 0.12 * (keysL + keysR),
				rad(7 * v5),
				rad(5 * v5) + v11 * -0.07 + 0.25 * (keysL - keysR)
			),
			Angles(rad(-10 - 19 * v4), rad(-14 + 14 * v5), rad(4 * v5))
		)
		local probe = data.probe
		local probe2 = data.probe
		probe.KeysL = keysL
		probe2.KeysR = keysR
		for _, v12 in ipairs({
			"L",
			"R",
		}) do
			local v13 = v12 == "L" and v7 or v9
			local v14 = v12 == "L" and keysL or keysR
			local v15 = v12 == "L" and v8 or v10
			local v16 = if v12 == "L" then 1 else -1
			local v17 = cframe * newVector3(v13, 3.12 + v14, -0.72 + 0.12 * v15)
			local unit = (vectorToWorldSpace * 0.93 - Vector3.new(0, 1, 0) * (0.36 + v14 * 0.4)).Unit
			data2.arm(
				v12 == "L" and "Left" or "Right",
				v17 - unit * 0.42 + Vector3.new(0, 0.05, 0),
				vectorToWorldSpace2 * (0.75 * v16) - Vector3.new(0, 1, 0) - vectorToWorldSpace * 0.35,
				align(-Vector3.new(0, 1, 0), unit, Vector3.new(0, 1, 0))
			)
		end
		local v12 = cframe * Vector3.new(0.62, 0.62, -1.62)
		local v13 = cframe * Vector3.new(-0.62, 0.68, -1.5)
		local v14 = (cos(2 * math.pi * beat) * 0.5 + 0.5) ^ 2 * energy
		data2.leg(
			"Left",
			v12,
			vectorToWorldSpace + Vector3.new(0, 0.6, 0),
			rotation * Angles(0, math.pi, 0) * Angles(rad(8 * (energy - v14)), 0, 0)
		)
		data2.leg(
			"Right",
			v13,
			vectorToWorldSpace + Vector3.new(0, 0.6, 0),
			rotation * Angles(0, math.pi, 0) * Angles(math.rad(-8), 0, 0)
		)

		table.clear(set3)
		local v15 = data.find(song.keys, p)
		while v15 > 0 and song.keys[v15][1] > p - 3.6 do
			local key = song.keys[v15]
			if p < key[1] + key[2] then
				for _, v16 in ipairs(key[5]) do
					set3[v16] = true
				end
			end
			v15 -= 1
		end
		for k, v16 in pairs(valuesByKey) do
			local v17 = if set3[k] then 1 else 0
			if v16.press ~= v17 then
				v16.press = if v17 == 1 then 1 else math.max(0, v16.press - 0.25)
				put(
					v16.part,
					cframe
						* v16.hinge
						* Angles(rad((set[k % 12] and -5.5 or -4.2) * v16.press), 0, 0)
						* v16.hinge:Inverse()
						* v16.cf
				)
			end
		end
	end
end

return VBLoadRig