local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Lights = require(ReplicatedStorage:WaitForChild("VB_Lights"))
local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))

local UserInputService = game:GetService("UserInputService")

local _ = {
	HZ = 30,
	MOBILE_HZ = 12,
	BRIGHT_STEP = 0.06,
	COLOR_STEP = 0.035,
}

local v = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local function colorDiff(data, data2): number -- 3 equivalent calls inferred from this helper
	return math.max(math.abs(data.R - data2.R), math.abs(data.G - data2.G), math.abs(data.B - data2.B))
end

local LightShow = {}
local v2 = {}
local v3 = {}
local object = setmetatable({}, { __mode = "k" })
local color = Color3.fromRGB(14, 14, 16)
local color2 = Color3.new(1, 1, 1)
local v4 = 0
local total = 0
local v5 = 0

local function collect()
	v2 = {}
	v3 = {}
	local rig = VB_Lights.rig()
	if not rig then return end
	for _, child in ipairs(rig:GetChildren()) do
		local aim = child:FindFirstChild("Aim")
		local VB_Group = child:GetAttribute("VB_Group")

		if not (aim and VB_Group) then
			continue
		end

		local spotLight = aim:FindFirstChildOfClass("SpotLight")
		local beam = aim:FindFirstChildOfClass("Beam")
		local children = {}
		for _, child2 in ipairs(child:GetChildren()) do
			if child2.Name:match("_Lens$") then children[#children + 1] = child2 end
		end
		if not object[child] then
			object[child] = {
				pivot = child:GetPivot(),
				bright = spotLight and spotLight.Brightness or 2,
			}
		end
		local v6 = {
			model = child, group = VB_Group, index = child:GetAttribute("VB_Index") or 1, count = child:GetAttribute("VB_Count")
				or 1,
			spot = spotLight, beam = beam, lenses = children, home = object[child], head = child.Name == "MovingHead",
			k = 0,
			pop = 0,
		}
		v2[#v2 + 1] = v6
		v3[VB_Group] = v3[VB_Group] or {}
		table.insert(v3[VB_Group], v6)
	end

	for _, list in pairs(v3) do
		table.sort(list, function(a, b): boolean return a.index < b.index end)
	end
end

local v6 = {
	Kick = "kick",
	Snare = "snare",
	SnareSide = "snare",
	Tom1 = "tom",
	Tom2 = "tom",
	Tom3 = "tom",
	HiHatClosed = "hat",
	HiHatOpen = "hat",
	Ride = "hat",
	RideBell = "hat",
	CrashLeft = "crash",
	CrashRight = "crash",
	China = "crash",
	Splash = "crash",
	Cowbell = "bell",
}

local set = {}

local success, result = pcall(function()
	return require(ReplicatedStorage:WaitForChild("VB_Shared", 10))
end)
local itemsSet = {}
local function walk(bass)
	if itemsSet[bass] then return end
	itemsSet[bass] = true
	for _, item in pairs(bass) do
		if type(item) == "number" and item > 100000 then
			set["rbxassetid://" .. string.format("%d", item)] = true
		elseif type(item) == "string" and item:find("rbxassetid://") then
			set[item] = true
		elseif type(item) == "table" then
			walk(item)
		end
	end
end
if success and type(result) == "table" and type(result.BASS) == "table" then walk(result.BASS) end

local v7 = {
	lv = { drums = 0, guitar = 0, bass = 0, keys = 0 },
	energy = 0,
	last = -math.huge,
	kick = 0,
	snare = 0,
	tom = 0,
	tomStep = 0,
	crash = 0,
	hat = 0,
	bell = 0,
	bass = 0,
	gStep = 0,
	kStep = 0,
}
local v8 = { drums = 0.16, guitar = 0.14, bass = 0.2, keys = 0.12 }
local isAuto = false

local function hallStage() -- 1 equivalent call inferred from this helper
	return workspace:FindFirstChild(VB_Stage.MODEL_NAME)
end

local function classify(instance)
	local parent = instance.Parent
	if not (parent and parent:IsA("Attachment")) then return nil end
	local name = parent.Name
	local v9 = name == VB_Stage.EMITTER_NAME
		or name == "VB_PianoEmitter"
		or name:sub(1, 10) == "VB_Source_"
		or name:sub(1, 8) == "VB_Drum_"
	if not v9 then return nil end
	local v10 = hallStage() -- inferred equivalent call

	local v11 = VB_Stage.inHall(parent.WorldPosition, 6, v10)
	if v11 == nil then
		local v12 = v10 and VB_Stage.outputPart(v10)
		v11 = v12 ~= nil and (v12.Position - parent.WorldPosition).Magnitude < 70
	end
	if not v11 then return nil end
	local v12 = v6[instance.Name]
	if v12 then return "drums", v12 end
	if instance.Name == "Voice" or name == "VB_PianoEmitter" then return "keys" end
	if set[instance.SoundId] then return "bass" end
	return "guitar"
end

local function nextOf(key, p) -- 2 equivalent calls inferred from this helper
	local v9 = v3[key]
	if not v9 or #v9 == 0 then return nil end
	return v9[(p - 1) % #v9 + 1]
end

local fn

local function onBand(result2, p)
	v7.last = os.clock()
	v7.lv[result2] = math.min(1, v7.lv[result2] + v8[result2])
	if result2 == "drums" then
		if p == "kick" then
			v7.kick = 1
			fn(os.clock())
		elseif p == "snare" then
			v7.snare = 1
		elseif p == "tom" then
			v7.tom = 1
			v7.tomStep += 1
		elseif p == "crash" then
			v7.crash = 1
		elseif p == "hat" then
			v7.hat = math.min(1, v7.hat + 0.45)
		elseif p == "bell" then
			v7.bell = 1
		end
	elseif result2 == "guitar" then
		v7.gStep += 1
		local v9 = nextOf("midHead", v7.gStep) -- inferred equivalent call
		if v9 then v9.pop = 1 end
	elseif result2 == "bass" then
		v7.bass = 1
	elseif result2 == "keys" then
		v7.kStep += 1
		local v9 = nextOf("front", v7.kStep) -- inferred equivalent call
		if v9 then v9.pop = math.max(v9.pop, 0.8) end
	end
end

local object2 = setmetatable({}, { __mode = "k" })
local function watch(sound) -- 2 equivalent calls inferred from this helper
	if object2[sound] then return end
	object2[sound] = true
	sound.Played:Connect(function()
		if not isAuto then return end
		local success2, result2, v9 = pcall(classify, sound)
		if success2 and result2 then onBand(result2, v9) end
	end)
end

local function decay(p)
	local function d(p2, p3) -- 9 equivalent calls inferred from this helper
		return p2 * math.exp(-p * p3)
	end
	v7.kick, v7.snare, v7.tom = d(v7.kick, 7), d(v7.snare, 8), d(v7.tom, 6) -- inferred equivalent call
	v7.crash, v7.hat, v7.bell = d(v7.crash, 2.4), d(v7.hat, 6), d(v7.bell, 6) -- inferred equivalent call
	v7.bass = d(v7.bass, 2.2) -- inferred equivalent call
	for k, v9 in pairs(v7.lv) do
		v7.lv[k] = d(v9, 0.9) -- inferred equivalent call
	end
	for _, v9 in ipairs(v2) do
		v9.pop = d(v9.pop, 4.5) -- inferred equivalent call
	end
	v7.energy = math.clamp(v7.lv.drums * 0.55 + v7.lv.guitar * 0.35 + v7.lv.bass * 0.3 + v7.lv.keys * 0.3, 0, 1)
end

local function autoScene(p, serverTimeNow)
	if os.clock() - v7.last > 4 then return p end
	local v9 = "guitar"
	local v10 = -1
	for k, v11 in pairs(v7.lv) do
		if v10 < v11 then
			v9 = k
			v10 = v11
		end
	end
	local v11 = VB_Lights.AUTO_SCENES and VB_Lights.AUTO_SCENES[v9]
	if not v11 or #v11 == 0 then return p end
	local v12 = v11[math.floor(serverTimeNow / (VB_Lights.AUTO_SCENE_SECONDS or 16)) % #v11 + 1]
	return VB_Lights.find(VB_Lights.SCENES, v12) or p
end

function LightShow.levels()
	return {
		drums = v7.lv.drums,
		guitar = v7.lv.guitar,
		bass = v7.lv.bass,
		keys = v7.lv.keys,
		energy = v7.energy,
		playing = os.clock() - v7.last <= 4,
	}
end

local function loudness(): number
	local maxPlaybackLoudness = 0
	local child = workspace:FindFirstChild(VB_Stage.MODEL_NAME)
	local v9 = child and VB_Stage.emitter(child)
	if v9 then
		for _, sound in ipairs(v9:GetChildren()) do
			if sound:IsA("Sound") and sound.IsPlaying then
				maxPlaybackLoudness = math.max(maxPlaybackLoudness, sound.PlaybackLoudness)
			end
		end
	end
	for _, attachment in ipairs(workspace.Terrain:GetChildren()) do
		if attachment:IsA("Attachment") and attachment.Name:sub(1, 10) == "VB_Source_" then
			local playerByUserId = Players:GetPlayerByUserId(tonumber(attachment.Name:sub(11)) or 0)
			if playerByUserId and child and VB_Stage.stageOf(playerByUserId) == child then
				for _, sound in ipairs(attachment:GetChildren()) do
					if sound:IsA("Sound") and sound.IsPlaying then
						maxPlaybackLoudness = math.max(maxPlaybackLoudness, sound.PlaybackLoudness)
					end
				end
			end
		end
	end
	return math.clamp((maxPlaybackLoudness / 350) ^ 0.6, 0, 1)
end

local function setHouse(enabled)
	local hall = VB_Lights.hall()
	local houseLights = hall and hall:FindFirstChild("HouseLights")
	if not houseLights then return end
	for _, descendant in ipairs(houseLights:GetDescendants()) do
		if descendant:IsA("Light") then
			descendant.Enabled = enabled
		elseif descendant:IsA("BasePart") and descendant.Material == Enum.Material.Neon then
			descendant:SetAttribute("VB_On", descendant:GetAttribute("VB_On") or descendant.Color:ToHex())
			descendant.Color = enabled and Color3.fromHex(descendant:GetAttribute("VB_On"))
				or Color3.fromRGB(40, 36, 30)
		end
	end
end

local function setHaze(haze)
	for _, v9 in ipairs({ VB_Lights.hall(), workspace:FindFirstChild(VB_Stage.MODEL_NAME) }) do
		for _, emitter in ipairs(v9 and v9:GetDescendants() or {}) do
			if emitter:IsA("ParticleEmitter") and emitter.Name == "Haze" then
				emitter.Enabled = haze
			end
		end
	end
end

local function colourOf(data, p, serverTimeNow, p2)
	if p.rainbow then
		local v9 = ({ front = 0, midPar = 0.1, midHead = 0.33, backHead = 0.5, backPar = 0.7, led = 0.85 })[data.group]
			or 0
		return Color3.fromHSV(
			(serverTimeNow * 0.07 * p2 + data.index / math.max(data.count, 1) * 0.5 + v9) % 1,
			0.85,
			1
		)
	end
	local front = p[VB_Lights.GROUP_PALETTE[data.group] or "front"] or p.front
	return front[(data.index - 1) % #front + 1]
end

local v9 = { idle = 18, low = 14, mid = 10, high = 8 }
local v10 = {
	idle = { "home", "sky" },
	low = { "home", "center", "fan" },
	mid = { "fan", "cross", "audience", "center" },
	high = { "fan", "ballyhoo", "cross", "audience", "sky" },
}
local v11 = {
	idle = { front = 0.24, head = 0.14, back = 0.14, led = 0.18 },
	low = { front = 0.48, head = 0.3, back = 0.24, led = 0.3 },
	mid = { front = 0.58, head = 0.52, back = 0.42, led = 0.42 },
	high = { front = 0.66, head = 0.78, back = 0.66, led = 0.56 },
}
local v12 = {
	eS = 0,
	section = "idle",
	sectionAt = -math.huge,
	look = "home",
	lookKey = nil,
	lookOff = 0,
	lookAt = 0,
	drop = 0,
	beatStep = 0,
	lastKick = nil,
	beat = 0.5,
	palShift = 0,
}

local function lookPos(look, data, p)
	local v13 = math.max(data.count, 1)
	local v14 = data.index - 1 - (v13 - 1) / 2
	if look == "fan" then
		return v14 * 0.16, 0.05
	elseif look == "center" then
		return -v14 * 0.1, -0.05
	elseif look == "cross" then
		return if data.index % 2 == 0 then 0.26 else -0.26, 0.02
	elseif look == "audience" then
		return v14 * 0.08, -0.24
	elseif look == "sky" then
		return v14 * 0.12, 0.28
	elseif look == "ballyhoo" then
		local v15 = p * 0.9 + data.index * 0.7
		return math.sin(v15) * 0.24, math.cos(v15) * 0.13
	end
	return 0, 0
end

local function direct(p, serverTimeNow, now)
	local v13 = now - v7.last > 4
	v12.eS += (v7.energy - v12.eS) * math.min(1, p * 0.7)
	local section
	if v13 then
		section = "idle"
	else
		local eS = v12.eS
		if (if v12.section == "high" then 0.48 else 0.55) < eS then
			section = "high"
		else
			local eS2 = v12.eS
			if (if v12.section == "mid" then 0.2 else 0.25) < eS2 then
				section = "mid"
			else
				section = "low"
			end
		end
	end

	if section ~= v12.section and (now - v12.sectionAt > 5 or section == "high" or v12.sectionAt == -math.huge) then
		if v12.section == "high" and (section == "low" or section == "idle") then v12.drop = 1 end
		v12.section = section
		v12.sectionAt = now
		v12.lookOff += 1
		v12.lookKey = nil
	end

	if v7.crash > 0.9 and (v12.section == "high" or v12.section == "mid") and now - v12.lookAt > 4 then
		v12.lookOff += 1
		v12.lookKey = nil
	end
	section = v9[v12.section] or 12
	local lookKey = v12.section .. ":" .. math.floor(serverTimeNow / section) + v12.lookOff
	if lookKey ~= v12.lookKey then
		v12.lookKey = lookKey
		v12.lookAt = now
		local v14 = v10[v12.section]
		local v15 = math.floor(serverTimeNow / section) + v12.lookOff
		v12.look = v14[v15 % #v14 + 1]
		v12.palShift = (v12.section == "high" or v12.section == "mid") and v15 or 0
	end
	v12.drop *= math.exp(-p * 0.6)
end

fn = function(now)
	if v12.lastKick then
		local v13 = now - v12.lastKick
		if v13 > 0.25 and v13 < 1.2 then v12.beat = v12.beat * 0.8 + v13 * 0.2 end
	end
	v12.lastKick = now
	v12.beatStep += 1
end

local function autoFixture(data, p, serverTimeNow, p2, p3)
	local section = v12.section
	local idle = v11[section] or v11.idle
	local group = data.group
	local v13
	if section == "idle" then
		local v14 = math.sin(serverTimeNow * 0.5 + data.index * 0.8) * 0.5 + 0.5
		v13 = (
				(group == "front" or group == "midPar") and idle.front
				or (group == "midHead" or group == "backHead") and idle.head
				or idle.led
			)
			* (v14 * 0.5 + 0.75)
	elseif group == "front" or group == "midPar" then
		v13 = idle.front + (section == "high" and 0.45 or 0.3) * v7.kick + 0.45 * data.pop
	elseif group == "midHead" then
		v13 = idle.head + 0.4 * data.pop
		if data.pop > 0.6 then p = p:Lerp(color2, 0.18 * data.pop) end
	elseif group == "backHead" then
		v13 = idle.back + 0.45 * v7.snare
		p = p:Lerp(color2, 0.25 * v7.snare)
	else
		local hat = data.index % 2 == math.floor(serverTimeNow * 8) % 2 and v7.hat or 0
		v13 = idle.led + 0.5 * v7.bass + 0.18 * hat + 0.45 * v7.bell
		if section == "high" and data.count > 1 and data.index - 1 == v12.beatStep % data.count then
			v13 += 0.35
		end
	end

	if v12.palShift ~= 0 and not p3.rainbow then
		local front = p3[VB_Lights.GROUP_PALETTE[group] or "front"] or p3.front
		p = front[(data.index - 1 + v12.palShift) % #front + 1]
		if data.pop > 0.6 and group == "midHead" then p = p:Lerp(color2, 0.18 * data.pop) end
	end
	if v7.tom > 0.1 and data.count > 0 and data.index - 1 == (v7.tomStep - 1) % math.max(data.count, 1) then
		v13 += 0.45 * v7.tom
	end
	if v7.crash > 0.02 then
		local v14 = if group == "front" or group == "midPar" then 0.9 else 0.5
		v13 += v14 * v7.crash
		p = p:Lerp(color2, (group == "front" or group == "midPar") and 0.7 * v7.crash or 0.35 * v7.crash)
	end
	if v12.drop > 0.05 then
		local v14 = data.head and group == "midHead" and data.index == math.max(1, math.ceil(data.count / 2))
		if v14 then
			v13 = math.max(v13, 0.9 * v12.drop)
			p = p:Lerp(color2, 0.5 * v12.drop)
		else
			v13 *= 1 - 0.85 * v12.drop
		end
	end
	local v14 = 0
	local v15 = 0
	if data.head then
		v14, v15 = lookPos(v12.look, data, serverTimeNow)

		local v16 = ({ idle = 0.05, low = 0.04, mid = 0.06, high = 0.08 })[section] or 0.05
		v14 += v16 * math.sin(serverTimeNow * 0.37 * p2 + data.index * 1.3)
		v15 += v16 * 0.5 * math.sin(serverTimeNow * 0.29 * p2 + data.index * 0.9)
		v14 = math.clamp(v14, -0.45, 0.45)
		v15 = math.clamp(v15, -0.35, 0.35)
	end
	return v13, p, v14, v15
end

local v13, lastHaze
local function step(dt)
	local state = VB_Lights.state()
	if not state then return end
	local v14 = VB_Lights.find(VB_Lights.SCENES, state:GetAttribute("Scene")) or VB_Lights.SCENES[1]
	local mode = state:GetAttribute("Mode") or "auto"
	local dimmer = state:GetAttribute("Dimmer") or 0.9
	local speed = state:GetAttribute("Speed") or 0.5
	local haze = state:GetAttribute("Haze") ~= false

	if v13 ~= true then
		v13 = true
		setHouse(true)
	end
	if haze ~= lastHaze then
		lastHaze = haze
		setHaze(haze)
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	local v15 = 0.3 + 2.2 * speed
	isAuto = mode == "auto"
	decay(dt)
	if isAuto then direct(dt, serverTimeNow, os.clock()) end

	local v16 = isAuto and (v12.section == "mid" or v12.section == "high") and autoScene(v14, serverTimeNow) or v14

	if mode == "pulse" then
		local v17 = loudness()
		v4 = v4 < v17 and v17 or v4 + (v17 - v4) * math.min(1, dt * 4)
		if v17 - total > 0.22 then v5 = 1 end
		total += (v17 - total) * math.min(1, dt * 2)
	end
	v5 = math.max(0, v5 - dt * 6)
	local v17 = math.min(VB_Lights.MAX_STROBE_HZ, 3 + 5 * speed)
	local v18 = serverTimeNow * v17 % 1 < 0.3

	for _, v19 in ipairs(v2) do
		local model = v19.model
		if not model.Parent then
			collect()
			break
		end

		local col2 = colourOf(v19, v16, serverTimeNow, v15)
		local v20 = 1
		local ay2 = 0
		local ap = 0
		local v21 = (v19.index - 1) / math.max(v19.count, 1)
		if mode == "auto" then
			v20, col2, ay2, ap = autoFixture(v19, col2, serverTimeNow, v15, v16)
		elseif mode == "chase" then
			local v22 = (serverTimeNow * v15 * 0.6 - v21) % 1
			v20 = (math.cos(v22 * math.pi * 2) * 0.5 + 0.5) ^ 4 * 0.9 + 0.1
		elseif mode == "sweep" then
			if v19.head then
				ay2 = math.sin(serverTimeNow * 0.55 * v15 + v19.index * 1.3) * 0.55
				ap = math.sin(serverTimeNow * 0.41 * v15 + v19.index * 0.9) * 0.22
			end
		elseif mode == "pulse" then
			v20 = (v19.group == "front" and 0.55 or 0.2) + v4 * 0.8 + v5 * 0.4
			if v19.head then
				ay2 = math.sin(serverTimeNow * 0.9 + v19.index * 1.7) * 0.25 * (v4 + 0.3)
				ap = math.sin(serverTimeNow * 1.3 + v19.index) * 0.12 * (v4 + 0.3)
			end
			if v5 > 0.5 and v19.group ~= "front" then col2 = col2:Lerp(color2, 0.5) end
		elseif mode == "strobe" then
			v20 = if v18 then 1 else 0
			col2 = color2
			if v19.group == "led" then
				v20 = 0.15
				col2 = colourOf(v19, v16, serverTimeNow, v15)
			end
		elseif mode == "blackout" then
			v20 = 0
		end
		v20 = math.clamp(v20, 0, 1.2)

		if mode == "strobe" then
			v19.k = v20
		else
			local v22 = 16
			local v23 = 5
			if mode == "auto" then
				v22 = 34
				v23 = 4.5
			end
			local v24 = v19.k < v20 and v22 or v23
			v19.k += (v20 - v19.k) * math.min(1, dt * v24)
		end

		if mode == "strobe" or not v19.col then
			v19.col = col2
		else
			v19.col = v19.col:Lerp(col2, math.min(1, dt * (v7.crash > 0.5 and 20 or 3.2)))
		end
		local col = v19.col
		local clamped = math.clamp(v19.k * dimmer, 0, 1.2)
		if v19.spot then
			local v22 = clamped > 0.02
			if v22 ~= v19.lastOn then
				v19.lastOn = v22
				v19.spot.Enabled = v22
			end
			if v22 then
				if not v19.lastK or math.abs(clamped - v19.lastK) >= 0.06 or (clamped == 0) ~= (v19.lastK == 0) then
					v19.lastK = clamped
					v19.spot.Brightness = v19.home.bright * clamped
				end
				if not v19.lastCol or colorDiff(col, v19.lastCol) >= 0.035 then -- inferred equivalent call
					v19.lastCol = col
					v19.spot.Color = col
				end
			end
		end
		if v19.beam then
			local v22 = haze and clamped > 0.04
			if v22 ~= v19.beamOn then
				v19.beamOn = v22
				v19.beam.Enabled = v22
			end
			if v22 then
				local beamA = math.min(clamped, 1)
				if not v19.beamCol or colorDiff(col, v19.beamCol) >= 0.01 then -- inferred equivalent call
					v19.beamCol = col
					v19.beam.Color = ColorSequence.new(col)
				end
				if not v19.beamA or math.abs(beamA - v19.beamA) >= 0.02 then
					v19.beamA = beamA
					v19.beam.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1 - beamA * 0.28),
						NumberSequenceKeypoint.new(0.6, 1 - beamA * 0.12),
						NumberSequenceKeypoint.new(1, 1),
					})
				end
			end
		end
		local lerped = color:Lerp(col, math.clamp(clamped * 1.2, 0, 1))
		if not v19.lensCol or colorDiff(lerped, v19.lensCol) >= 0.01 then -- inferred equivalent call
			v19.lensCol = lerped
			for _, lens in ipairs(v19.lenses) do
				lens.Color = lerped
			end
		end
		if v19.head then
			if mode == "auto" then
				local function ease(p, p2) -- 2 equivalent calls inferred from this helper
					local v22 = (p2 - p) * math.min(1, dt * 1.8)
					local v23 = 0.6 * dt
					return p + math.clamp(v22, -v23, v23)
				end
				local ay = v19.ay or 0
				v19.ay, v19.ap = ease(ay, ay2), ease(v19.ap or 0, ap) -- inferred equivalent call
				ay2 = v19.ay
				ap = v19.ap
				if math.abs(ay2) < 0.002 and math.abs(ap) < 0.002 then
					ay2 = 0
					ap = 0
				end
			else
				v19.ay = ay2
				v19.ap = ap
			end
		end
		if v then
			ay2 = 0
			ap = 0
		end
		if v19.head then
			local pivot = v19.home.pivot
			if ay2 ~= 0 or ap ~= 0 then
				model:PivotTo(
					CFrame.new(pivot.Position)
						* CFrame.Angles(0, ay2, 0)
						* (pivot - pivot.Position)
						* CFrame.Angles(ap, 0, 0)
				)
				v19.moved = true
			elseif v19.moved then
				model:PivotTo(pivot)
				v19.moved = false
			end
		end
	end
end

local CollectionService = game:GetService("CollectionService")
local flag = false
local descendants = {}
local function inPracticeRoom(position): boolean
	for _, v14 in ipairs(CollectionService:GetTagged("VB_RoomDoor")) do
		local boxMin = v14:GetAttribute("BoxMin")
		local boxMax = v14:GetAttribute("BoxMax")
		if
			typeof(boxMin) == "Vector3"
			and typeof(boxMax) == "Vector3"
			and position.X >= boxMin.X
			and position.X <= boxMax.X
			and position.Y >= boxMin.Y - 2
			and position.Y <= boxMax.Y + 2
			and position.Z >= boxMin.Z
			and position.Z <= boxMax.Z
		then
			return true
		end
	end
	return false
end

function LightShow.start()
	collect()

	task.spawn(function()
		for i, sound in ipairs(workspace:GetDescendants()) do
			if sound:IsA("Sound") then
				watch(sound) -- inferred equivalent call
			end
			if i % 4000 == 0 then task.wait() end
		end
	end)
	workspace.DescendantAdded:Connect(function(sound)
		if sound:IsA("Sound") then
			watch(sound) -- inferred equivalent call
		end
	end)

	local elapsed = 0
	local elapsed2 = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		elapsed2 += dt
		if elapsed < 1 / (v and 12 or 30) then return end
		if game:GetService("ReplicatedStorage"):GetAttribute("VB_LightsOff") then
			elapsed = 0
			return
		end
		local v14 = elapsed
		elapsed = 0
		if #v2 == 0 then
			if elapsed2 > 2 then
				elapsed2 = 0
				collect()
			end
			return
		end
		local currentCamera = workspace.CurrentCamera

		if currentCamera and inPracticeRoom(currentCamera.CFrame.Position) then
			if not flag then
				flag = true
				for _, v15 in ipairs(v2) do
					if v15.spot then
						v15.spot.Enabled = false
						v15.lastOn = false
					end
					if v15.beam then
						v15.beam.Enabled = false
						v15.beamOn = false
					end
				end

				local mainStage = workspace:FindFirstChild("VirtualBandMap")
					and workspace.VirtualBandMap:FindFirstChild("MainStage")
				if mainStage then
					for _, descendant in ipairs(mainStage:GetDescendants()) do
						if
							(descendant:IsA("Light") or descendant:IsA("Beam"))
							and descendant.Enabled
							and not descendant:FindFirstAncestor("Exterior")
						then
							descendant.Enabled = false
							descendants[#descendants + 1] = descendant
						end
					end
				end
			end
			decay(v14)
			return
		end
		if flag then
			flag = false
			for _, v15 in ipairs(descendants) do
				if v15.Parent then v15.Enabled = true end
			end
			table.clear(descendants)
		end
		if currentCamera and VB_Stage.inHall(currentCamera.CFrame.Position, 40) == false then
			decay(v14)
			return
		end
		local success2, result2 = pcall(step, v14)
		if not success2 then warn("[VB lights] " .. tostring(result2)) end
	end)
end

return LightShow