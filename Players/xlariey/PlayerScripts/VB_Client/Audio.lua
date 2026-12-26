local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local State = require(script.Parent.State)
local Hands = require(script.Parent.Hands)
local VB_PlayerMix = require(ReplicatedStorage:WaitForChild("VB_PlayerMix"))
local VB_Pedals = ReplicatedStorage:WaitForChild("VB_Pedals")
local VB_Settings = require(ReplicatedStorage:WaitForChild("VB_Settings"))
local VB_Volume = ReplicatedStorage:WaitForChild("VB_Volume")

local v

local VB_Stage = ReplicatedStorage:FindFirstChild("VB_Stage")
if VB_Stage then
	local success, result = pcall(require, VB_Stage)
	if success then v = result end
end

local player = State.player
local TONES = State.TONES
local PEDALS = State.PEDALS
local pv = State.pv

local VB_Phin = ReplicatedStorage:WaitForChild("VB_Phin", 15)
local function load(childName) -- 3 equivalent calls inferred from this helper
	local child = VB_Phin and VB_Phin:WaitForChild(childName, 15)
	local success, result = pcall(function() return child and require(child) end)
	return success and result or nil
end

local PhinProfile = load("PhinProfile") -- inferred equivalent call
local PhinSamples = load("PhinSamples") -- inferred equivalent call
local PhinTones = load("PhinTones") -- inferred equivalent call
local v2 = { ["PHIN CLEAN"] = true, ["PHIN CHORUS"] = true }

local Audio = {}

local v3 = {
	DISTORTION = true,
	OVERDRIVE = true,
}

local v4 = {
	floor = { low = -14, mid = -9, high = -18 },
	peak = { low = 4, mid = 4, high = 3 },
	centre = { low = 0, mid = 0.5, high = 1 },
	width = 0.38,
}

local v5 = {}
local object = setmetatable({}, { __mode = "k" })

function v5.whammy()
	return {}
end

function v5.dist(parent)
	local distortionSoundEffect = Instance.new("DistortionSoundEffect")
	distortionSoundEffect.Priority = 40
	distortionSoundEffect.Enabled = false
	distortionSoundEffect.Parent = parent
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.Priority = 39
	equalizerSoundEffect.LowGain = 0
	equalizerSoundEffect.MidGain = 0
	equalizerSoundEffect.HighGain = 0
	equalizerSoundEffect.Enabled = false
	equalizerSoundEffect.Parent = parent
	local v6 = 0
	local v7 = 0
	local function apply() -- 2 equivalent calls inferred from this helper
		local lowGain = v7
		local midGain = v7
		local highGain = v6 + v7
		equalizerSoundEffect.LowGain = lowGain
		equalizerSoundEffect.MidGain = midGain
		equalizerSoundEffect.HighGain = highGain
	end
	return setmetatable({}, {
		__newindex = function(_, key, enabled)
			if key == "Enabled" then
				distortionSoundEffect.Enabled = enabled
				equalizerSoundEffect.Enabled = enabled
			elseif key == "Level" then
				distortionSoundEffect.Level = math.clamp(enabled, 0, 0.6)
			elseif key == "Tone" then
				v6 = math.min(enabled, 3)
				apply() -- inferred equivalent call
			elseif key == "Out" then
				v7 = math.min(enabled, 0)
				apply() -- inferred equivalent call
			end
		end,
	})
end

function v5.reverb(parent)
	local reverbSoundEffect = Instance.new("ReverbSoundEffect")
	reverbSoundEffect.Priority = 40
	reverbSoundEffect.DryLevel = 0
	reverbSoundEffect.Enabled = false
	reverbSoundEffect.Parent = parent
	return setmetatable({}, {
		__newindex = function(_, key, value)
			if key == "Kind" then
				if value < 0.34 then
					reverbSoundEffect.Density = 0.35
					reverbSoundEffect.Diffusion = 0.45
					return
				end
				if value < 0.67 then
					reverbSoundEffect.Density = 1
					reverbSoundEffect.Diffusion = 0.55
					return
				end
				reverbSoundEffect.Density = 1
				reverbSoundEffect.Diffusion = 1
			else
				reverbSoundEffect[key] = value
			end
		end,
	})
end
function v5.octave()
	return {}
end
function v5.swell()
	return {}
end
function v5.gate()
	return {}
end
function v5.freeze()
	return {}
end
function v5.looper()
	return {}
end

function v5.fuzz(parent)
	local distortionSoundEffect = Instance.new("DistortionSoundEffect")
	distortionSoundEffect.Priority = 10
	distortionSoundEffect.Enabled = false
	distortionSoundEffect.Parent = parent
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.Priority = 11
	equalizerSoundEffect.LowGain = 0
	equalizerSoundEffect.MidGain = 0
	equalizerSoundEffect.HighGain = -6
	equalizerSoundEffect.Enabled = false
	equalizerSoundEffect.Parent = parent
	return setmetatable({}, {
		__newindex = function(_, key, value)
			if key == "Enabled" then
				distortionSoundEffect.Enabled = value
				equalizerSoundEffect.Enabled = value
			elseif key == "Fuzz" then
				distortionSoundEffect.Level = value
			elseif key == "Tone" then
				equalizerSoundEffect.HighGain = value
			end
		end,
	})
end

local v6 = { 3, 4, 5, 7, 12 }

function v5.comp(parent)
	local compressorSoundEffect = Instance.new("CompressorSoundEffect")
	compressorSoundEffect.Priority = 5
	compressorSoundEffect.Attack = 0.02
	compressorSoundEffect.Release = 0.3
	compressorSoundEffect.Enabled = false
	compressorSoundEffect.Parent = parent
	return setmetatable({}, {
		__newindex = function(_, key, enabled)
			if key == "Enabled" then
				compressorSoundEffect.Enabled = enabled
			elseif key == "Sustain" then
				compressorSoundEffect.Threshold = -12 + -30 * enabled
				compressorSoundEffect.Ratio = 2 + 8 * enabled
			elseif key == "Level" then
				compressorSoundEffect.GainMakeup = math.clamp(enabled, 0, 3)
			end
		end,
	})
end

function v5.eq(parent)
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.Priority = 20
	equalizerSoundEffect.Enabled = false
	equalizerSoundEffect.Parent = parent
	return setmetatable({}, {
		__newindex = function(_, key, enabled)
			if key == "Enabled" then
				equalizerSoundEffect.Enabled = enabled
			elseif key == "Low" then
				equalizerSoundEffect.LowGain = math.clamp(enabled, -12, 3)
			elseif key == "Mid" then
				equalizerSoundEffect.MidGain = math.clamp(enabled, -12, 3)
			elseif key == "High" then
				equalizerSoundEffect.HighGain = math.clamp(enabled, -12, 3)
			end
		end,
	})
end

function v5.drive(parent)
	local distortionSoundEffect = Instance.new("DistortionSoundEffect")
	distortionSoundEffect.Priority = 8
	distortionSoundEffect.Enabled = false
	distortionSoundEffect.Parent = parent
	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.Priority = 9
	equalizerSoundEffect.LowGain = 0
	equalizerSoundEffect.MidGain = 1
	equalizerSoundEffect.HighGain = -4
	equalizerSoundEffect.Enabled = false
	equalizerSoundEffect.Parent = parent
	local v7 = -4
	local v8 = 0
	local function apply() -- 2 equivalent calls inferred from this helper
		local lowGain = v8
		local midGain = v8 + 1
		local highGain = v7 + v8
		equalizerSoundEffect.LowGain = lowGain
		equalizerSoundEffect.MidGain = midGain
		equalizerSoundEffect.HighGain = highGain
	end
	return setmetatable({}, {
		__newindex = function(_, key, enabled)
			if key == "Enabled" then
				distortionSoundEffect.Enabled = enabled
				equalizerSoundEffect.Enabled = enabled
			elseif key == "Drive" then
				distortionSoundEffect.Level = math.clamp(enabled, 0, 0.5)
			elseif key == "Tone" then
				v7 = enabled
				apply() -- inferred equivalent call
			elseif key == "Out" then
				v8 = math.min(enabled, 0)
				apply() -- inferred equivalent call
			end
		end,
	})
end

function v5.harmony()
	return {}
end

function v5.shimmer(parent)
	local reverbSoundEffect = Instance.new("ReverbSoundEffect")
	reverbSoundEffect.Priority = 30
	reverbSoundEffect.DryLevel = 0
	reverbSoundEffect.Enabled = false
	reverbSoundEffect.Parent = parent
	return setmetatable({}, {
		__newindex = function(_, key, value)
			if key == "Enabled" then
				reverbSoundEffect.Enabled = value
			elseif key == "Decay" then
				reverbSoundEffect.DecayTime = value
			elseif key == "Mix" then
				reverbSoundEffect.WetLevel = math.min(value, -6)
			end
		end,
	})
end

function v5.wah(parent)
	local valuesByKey = {}

	local equalizerSoundEffect = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect.Name = "Wah" .. 1
	equalizerSoundEffect.Priority = 12
	equalizerSoundEffect.Enabled = false
	equalizerSoundEffect.Parent = parent
	valuesByKey[1] = equalizerSoundEffect
	local equalizerSoundEffect2 = Instance.new("EqualizerSoundEffect")
	equalizerSoundEffect2.Name = "Wah" .. 2
	equalizerSoundEffect2.Priority = 11
	equalizerSoundEffect2.Enabled = false
	equalizerSoundEffect2.Parent = parent
	valuesByKey[2] = equalizerSoundEffect2

	local v7 = { eq = valuesByKey[1], eqs = valuesByKey, sweep = 0.5, auto = 0, on = false }
	function v7.apply(value)
		value = math.clamp(value, 0, 1)
		local v8 = {}
		for _, v9 in ipairs({ "low", "mid", "high" }) do
			local v10 = (value - v4.centre[v9]) / v4.width
			v8[v9] = v4.floor[v9] + (v4.peak[v9] - v4.floor[v9]) * math.exp(-v10 * v10)
		end
		for _, v9 in ipairs(valuesByKey) do
			v9.LowGain, v9.MidGain, v9.HighGain = v8.low, v8.mid, v8.high
		end
	end
	v7.apply(0.5)
	local self = setmetatable({}, {
		__newindex = function(_, key, value)
			if key == "Enabled" then
				v7.on = value
				for _, v8 in ipairs(valuesByKey) do
					v8.Enabled = value
				end
				if value then v7.apply(v7.sweep) end
			elseif key == "Sweep" then
				v7.sweep = value
				if v7.auto <= 0.05 then v7.apply(value) end
			elseif key == "Auto" then
				v7.auto = value
				if value <= 0.05 then v7.apply(v7.sweep) end
			end
		end,
	})
	object[self] = v7
	return self
end

local pedalsById = {}
for _, pedal in ipairs(PEDALS) do
	pedalsById[pedal.id] = pedal
end

local function pedalActive(key) -- 7 equivalent calls inferred from this helper
	local v7 = pedalsById[key]
	return v7 ~= nil and State.pedalOn[key] == true and State.usable(v7)
end
Audio.pedalActive = pedalActive

function Audio.applyOrder(list, p)
	for _, item in ipairs(list) do
		local priority = 40
		for _, v7 in ipairs(VB_Settings.fullOrder(p)) do
			for _, v8 in ipairs(item.chain[v7] or {}) do
				if v8.Priority ~= priority then
					v8.Priority = priority
					v8.Parent = nil
					v8.Parent = item.group
				end
				priority -= 1
			end
		end
	end
end

local function addPedal(data, pedal)
	local group = data.group
	local childSet = {}
	for _, child in ipairs(group:GetChildren()) do
		childSet[child] = true
	end
	local result = pedal.custom and v5[pedal.custom](group) or Instance.new(pedal.class)
	for k, v7 in pairs(pedal.fixed) do
		result[k] = v7
	end
	for _, param in ipairs(pedal.params) do
		result[param.prop] = pv(param)
	end
	if not pedal.custom and result.Priority == 0 then result.Priority = 40 end
	result.Enabled = false
	if not pedal.custom then result.Parent = group end
	data.fx[pedal.id] = result
	local soundEffects = {}
	for _, soundEffect in ipairs(group:GetChildren()) do
		if not childSet[soundEffect] and soundEffect:IsA("SoundEffect") then
			soundEffects[#soundEffects + 1] = soundEffect
		end
	end
	table.sort(soundEffects, function(a, b): boolean return a.Priority > b.Priority end)
	data.chain[pedal.id] = soundEffects
	return result
end
local function removePedal(data, id)
	data.fx[id].Enabled = false
	for _, v7 in ipairs(data.chain[id] or {}) do
		v7:Destroy()
	end
	local fx = data.fx
	local chain = data.chain
	fx[id] = nil
	chain[id] = nil
end

local function makeGroup(p, i, p2)
	local tone = TONES[i]
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = p .. tone
	soundGroup.Volume = 1
	soundGroup.Parent = SoundService
	if tone == "CHORUS CLEAN" then
		local chorusSoundEffect = Instance.new("ChorusSoundEffect")
		chorusSoundEffect.Depth = 0.11
		chorusSoundEffect.Mix = 0.29
		chorusSoundEffect.Rate = 0.991
		chorusSoundEffect.Parent = soundGroup
	end
	if tone == "PHIN CHORUS" then
		local chorusSoundEffect = Instance.new("ChorusSoundEffect")
		local phinChorus = PhinTones and PhinTones.get("PhinChorus")
		local effect = phinChorus and phinChorus.Effect or { Depth = 0.45, Mix = 0.5, Rate = 0.8 }
		local depth = effect.Depth
		local mix = effect.Mix
		local rate = effect.Rate
		chorusSoundEffect.Depth = depth
		chorusSoundEffect.Mix = mix
		chorusSoundEffect.Rate = rate
		chorusSoundEffect.Parent = soundGroup
	end
	if v3[tone] then
		local VB_Smooth = Instance.new("EqualizerSoundEffect")
		VB_Smooth.Name = "VB_Smooth"
		VB_Smooth.HighGain = -7
		VB_Smooth.MidGain = -1.5
		VB_Smooth.LowGain = 0

		VB_Smooth.Priority = 2
		VB_Smooth.Parent = soundGroup
	end
	local group = { group = soundGroup, fx = {}, chain = {} }
	if not p2 then
		for _, pedal in ipairs(PEDALS) do
			addPedal(group, pedal)
		end
	end
	if VB_Shared.LIMITER then
		local compressorSoundEffect = Instance.new("CompressorSoundEffect")
		for k, v7 in pairs(VB_Shared.LIMITER) do
			compressorSoundEffect[k] = v7
		end
		compressorSoundEffect.Priority = 1
		compressorSoundEffect.Name = "VB_Limiter"
		compressorSoundEffect.Parent = soundGroup
	end
	group.base = soundGroup.Volume
	return group
end
Audio.makeGroup = makeGroup
local function makeGroups(p)
	local groups = {}
	for i in ipairs(TONES) do
		groups[i] = makeGroup(p, i)
	end
	Audio.applyOrder(groups, nil)
	return groups
end
Audio.makeGroups = makeGroups

function Audio.dressGroup(data, p, p2)
	for _, pedal in ipairs(PEDALS) do
		local v7 = p[pedal.id]
		if v7 then
			local v8 = data.fx[pedal.id] or addPedal(data, pedal)
			for k, v9 in pairs(v7) do
				v8[k] = v9
			end
			v8.Enabled = true
		elseif data.fx[pedal.id] then
			removePedal(data, pedal.id)
		end
	end
	if p2 ~= false then Audio.applyOrder({ data }, p2) end
end
local groups = makeGroups("VB_")
Audio.groups = groups

local function pedalText()
	local v7 = {}
	for i, pedal in ipairs(PEDALS) do
		local values = { pedalActive(pedal.id) and "1" or "0" } -- inferred equivalent call
		for _, param in ipairs(pedal.params) do
			values[#values + 1] = string.format("%.2f", param.v)
		end
		v7[i] = table.concat(values, ",")
	end
	v7[#v7 + 1] = VB_Settings.orderText(State.pedalOrder)
	return table.concat(v7, ";")
end
local function sendPedals() -- 1 equivalent call inferred from this helper
	State.pedalsDirty = false
	State.pedalsSentAt = os.clock()
	VB_Pedals:FireServer(pedalText())
end

function Audio.pedalGain(callback)
	local v7 = 1
	for _, pedal in ipairs(PEDALS) do
		if pedal.gain and callback(pedal.id) then v7 *= pedal.gain end
	end
	return v7
end

function Audio.setParam(p, param)
	for _, group in ipairs(groups) do
		group.fx[p.id][param.prop] = pv(param)
	end
end

local userId = game:GetService("Players").LocalPlayer.UserId
VB_PlayerMix.changed:Connect(function(p)
	if p ~= userId then return end
	for _, group in ipairs(groups) do
		group.group.Volume = group.base * Audio.pedalGain(pedalActive) * VB_PlayerMix.level(userId)
	end
end)

function Audio.applyPedals()
	local count = 0
	for _, pedal in ipairs(PEDALS) do
		if pedalActive(pedal.id) then -- inferred equivalent call
			count += 1
			if State.MAX_PEDALS < count then State.pedalOn[pedal.id] = nil end
		end
	end
	for _, group in ipairs(groups) do
		for k, v7 in pairs(group.fx) do
			v7.Enabled = pedalActive(k) -- inferred equivalent call
		end
		group.group.Volume = group.base * Audio.pedalGain(pedalActive) * VB_PlayerMix.level(userId)
	end
	State.pedalsDirty = true
	State.changed()
end

local v7 = {}
local object2 = setmetatable({}, { __mode = "k" })
local v8 = {}

local function make3D(p) -- 4 equivalent calls inferred from this helper
	p.RollOffMode = Enum.RollOffMode.LinearSquare
	p.RollOffMinDistance = VB_Shared.HEAR_NEAR
	p.RollOffMaxDistance = VB_Shared.HEAR_FAR
end

local function buildPools(key, p, count, p2, high, POOL_EAGER_LOW, POOL_EAGER_HIGH)
	local self = {}
	local v9 = {}
	local function build(key2, list)
		local sample, playbackSpeed = VB_Shared.pickSample(p, key2)
		local v10 = { sounds = {}, i = 0, n = count }
		for i = 1, count do
			local sound = Instance.new("Sound")
			sound.SoundId = sample
			sound.PlaybackSpeed = playbackSpeed
			sound.Volume = VB_Shared.VOLUME
			make3D(sound) -- inferred equivalent call

			sound.Parent = SoundService
			v10.sounds[i] = sound
			list[#list + 1] = sound
			object2[sound] = playbackSpeed
		end
		rawset(self, key2, v10)
		return v10
	end

	local v10 = math.max(p2, POOL_EAGER_LOW or VB_Shared.POOL_EAGER_LOW or p2)
	local limit = math.min(high, POOL_EAGER_HIGH or VB_Shared.POOL_EAGER_HIGH or high)
	for i = v10, limit do
		build(i, v9)
	end
	if p2 < v10 or limit < high then
		setmetatable(self, {
			__index = function(_, value)
				if type(value) ~= "number" or value < p2 or high < value or value % 1 ~= 0 then
					return nil
				end
				local v11 = {}
				local v12 = build(value, v11)
				task.spawn(function() ContentProvider:PreloadAsync(v11) end)
				return v12
			end,
		})
	end
	v7[key] = self
	v8[key] = os.clock()
	task.spawn(function() ContentProvider:PreloadAsync(v9) end)
	return self
end

local function buildPhinPools()
	if v7["phin/normal"] then
		v8["phin/normal"] = os.clock()
		return v7["phin/normal"]
	end
	if not (PhinSamples and PhinSamples.isReady()) then return nil end
	local result = {}
	local v9 = {}
	for i = 48, VB_Shared.PHIN_HIGH do
		local resolved, playbackSpeed = PhinSamples.resolve(i)
		if resolved then
			local v10 = { sounds = {}, i = 0, n = 4 }
			for j = 1, v10.n do
				local sound = Instance.new("Sound")
				sound.SoundId = resolved.AssetId
				sound.PlaybackSpeed = playbackSpeed
				sound.Volume = VB_Shared.VOLUME
				make3D(sound) -- inferred equivalent call

				sound.Parent = SoundService
				v10.sounds[j] = sound
				v9[#v9 + 1] = sound
				object2[sound] = playbackSpeed
			end
			result[i] = v10
		end
	end
	v7["phin/normal"] = result
	v8["phin/normal"] = os.clock()
	task.spawn(function() ContentProvider:PreloadAsync(v9) end)
	return result
end

local function getPoolsFor(key, key2, p, value)
	value = value or "guitar"
	if v2[key] then
		if value ~= "guitar" or key2 ~= "normal" then return nil end
		return buildPhinPools()
	else
		local v9 = value .. "/" .. key .. "/" .. key2
		if v7[v9] then
			v8[v9] = os.clock()
			return v7[v9]
		end
		local isBass = value == "bass"
		local sets = isBass and VB_Shared.BASS.SETS or VB_Shared.SETS
		local v10 = sets[key] and sets[key][key2]
		if isBass and key == "CLEAN" and key2 == "normal" and (not v10 or VB_Shared.setIsEmpty(v10)) then
			v10 = VB_Shared.SETS.CLEAN.normal
		end
		if not v10 or VB_Shared.setIsEmpty(v10) and not p then return nil end
		local v11 = VB_Shared.LOW
		local high = VB_Shared.HIGH
		if isBass then
			v11 = VB_Shared.BASS.SOUND_LOW or VB_Shared.BASS.LOW
			high = VB_Shared.BASS.HIGH
		end

		return buildPools(
			v9,
			v10,
			if key2 == "normal" then isBass and 4 or 6 else 3,
			v11,
			high,
			isBass and VB_Shared.BASS.POOL_EAGER_LOW or nil,
			isBass and VB_Shared.BASS.POOL_EAGER_HIGH or nil
		)
	end
end

local lastValue

local function articulationWanted(p): boolean
	local feel = State.feel or {}
	if p == "hopo" then
		return (feel.legato or 0) > 0
	elseif p == "pinch" then
		return feel.pinch == true
	elseif p == "mute_half" then
		return feel.mute == 1
	elseif p == "dead" then
		return feel.mute == 3
	end
	if p == "slap" or p == "pop" or p == "slap_dead" or p == "pop_dead" then
		return (feel.bstyle or 0) == 1
	end
	if p == "tap" then return (feel.bstyle or 0) == 2 end
	return true
end
function Audio.prepare(instrument, p)
	instrument = instrument or State.instrument or "guitar"
	p = p or TONES[State.toneFor()] or "CLEAN"
	local feel = State.feel or {}
	local v9 = instrument
		.. "/"
		.. p
		.. "|"
		.. tostring(feel.legato)
		.. tostring(feel.pinch)
		.. tostring(feel.mute)
		.. tostring(feel.bstyle)
	if lastValue == v9 then return end
	lastValue = v9
	task.spawn(function()
		local poolsFor = getPoolsFor(p, "normal", false, instrument)
		local v10 = poolsFor and p or "CLEAN"
		if not poolsFor then getPoolsFor("CLEAN", "normal", true, instrument) end
		for _, v11 in ipairs({
			"mute",
			"harmonic",
		}) do
			task.wait(0.05)
			getPoolsFor(v10, v11, false, instrument)
		end
		for _, v11 in ipairs(VB_Shared.ARTICULATIONS or {}) do
			local sets = instrument == "bass" and VB_Shared.BASS.SETS or VB_Shared.SETS
			if sets[v10] and sets[v10][v11] and articulationWanted(v11) then
				task.wait(0.05)
				getPoolsFor(v10, v11, false, instrument)
			end
		end
	end)
end

local elapsed = 0
local elapsed2 = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	elapsed2 += dt
	if elapsed >= 0.5 then
		elapsed = 0
		if State.active then Audio.prepare(State.instrument, TONES[State.toneFor()]) end
	end
	if elapsed2 >= 10 then
		elapsed2 = 0
		local now = os.clock()
		local v9 = {}
		if State.active and lastValue then
			local match, v10 = lastValue:match("^(%a+)/([^|]+)")
			for _, v11 in ipairs({ "normal", "mute", "harmonic" }) do
				v9[match .. "/" .. v10 .. "/" .. v11] = true
				v9[match .. "/CLEAN/" .. v11] = true
			end
			for _, v11 in ipairs(VB_Shared.ARTICULATIONS or {}) do
				v9[match .. "/" .. v10 .. "/" .. v11] = true
			end
			v9["phin/normal"] = State.phin or nil
		end
		for k, v10 in pairs(v7) do
			if not v9[k] and now - (v8[k] or 0) > 90 then
				local found = false
				for _, v11 in pairs(v10) do
					for _, sound in ipairs(v11.sounds) do
						if sound.IsPlaying then
							found = true
							break
						end
					end

					if found then
						break
					end
				end
				if not found then
					for _, v11 in pairs(v10) do
						for _, sound in ipairs(v11.sounds) do
							object2[sound] = nil
							sound:Destroy()
						end
					end
					v7[k] = nil
					v8[k] = nil
				end
			end
		end
		if not State.active then lastValue = nil end
	end
end)

local sound = Instance.new("Sound")
sound.SoundId = VB_Shared.CLICK_ID and "rbxassetid://" .. VB_Shared.CLICK_ID or VB_Shared.PLACEHOLDER
sound.Volume = 0.5
sound.Parent = SoundService

local v9 = { __mode = "k" }
local object3 = setmetatable({}, v9)
local object4 = setmetatable({}, v9)
local object5 = setmetatable({}, v9)
local v10 = {}
local object6 = setmetatable({}, v9)
local v11 = {}

local v12 = {}
local nows = {}
function Audio.setBend(userId2, value)
	local v13 = if userId2 == player.UserId then "me" else userId2 .. "_"
	if value == nil or math.abs(value) < 0.02 then
		if v12[v13] ~= nil then v12[v13] = 0 end
	else
		v12[v13] = value
		nows[v13] = os.clock()
	end
end

local _ = {
	upStiff = 30,
	downStiff = 24,
	upSpeed = 12,
	downSpeed = 16,
	step = 0.008,
}
local v13 = {}
local v14 = {}
local v15 = {}
local object7 = setmetatable({}, { __mode = "k" })
function Audio.setStringBend(p, p2, value)
	local v16 = p .. "|" .. p2
	if value and value > 0.01 then
		v13[v16] = value
	elseif v14[v16] then
		v13[v16] = 0
	end
end
local function stringSemis(key) -- 6 equivalent calls inferred from this helper
	local v16 = object6[key]
	local v17 = object7[key]
	if not (v16 and v17) then return 0 end
	return v14[v16 .. "|" .. v17] or 0
end
Audio.stringSemis = stringSemis

function Audio.stringBendNow(p, p2)
	return v14[p .. "|" .. p2] or 0
end

local function octaveState(data)
	local octave = pedalsById.octave
	if not octave then return nil end
	local param = octave.params[1]
	local param2 = octave.params[2]
	if data then
		if not data.using.octave or data.off then return nil end
		local octave2 = data.knobs.octave or {}
		local v16 = octave2[1] and State.valueAt(param, octave2[1]) or pv(param)
		local v17 = octave2[2] and State.valueAt(param2, octave2[2]) or pv(param2)
		return v16, v17
	end

	if not pedalActive("octave") then -- inferred equivalent call
		return nil
	end
	return pv(param), pv(param2)
end

local function freezeSeconds(data)
	local freeze = pedalsById.freeze
	if not freeze then return nil end
	local param = freeze.params[1]
	if not data then
		return pedalActive("freeze") and pv(param) or nil -- inferred equivalent call
	end
	if not (data.using and data.using.freeze) or data.off then return nil end
	local freeze2 = data.knobs and data.knobs.freeze or {}
	return freeze2[1] and State.valueAt(param, freeze2[1]) or pv(param)
end

local function pedalValues(key, data)
	local v16 = pedalsById[key]
	if not v16 then return nil end
	local result = {}
	if data then
		if not data.using[key] or data.off then return nil end
		local v17 = data.knobs[key] or {}
		for i, param in ipairs(v16.params) do
			result[i] = v17[i] and State.valueAt(param, v17[i]) or pv(param)
		end
	else
		if not pedalActive(key) then -- inferred equivalent call
			return nil
		end
		for i, param in ipairs(v16.params) do
			result[i] = pv(param)
		end
	end

	return result
end

local function extraVoices(data)
	local v16
	local v17 = pedalValues("harmony", data)
	if v17 and v17[2] > 0.02 then
		local shift = v6[1]
		local v18 = math.huge
		for _, v19 in ipairs(v6) do
			if math.abs(v19 - v17[1]) < v18 then
				shift = v19
				v18 = math.abs(v19 - v17[1])
			end
		end
		v16 = {
			{ vol = v17[2], shift = shift, tag = 105 },
		}
	end
	local v18 = pedalValues("shimmer", data)
	if v18 and v18[3] > 0.02 then
		v16 = v16 or {}
		v16[#v16 + 1] = { vol = v18[3], shift = 12, tag = 113 }
	end
	return v16
end

local v16 = {
	off = 1.5,
	on = 2.5,
}

local v17 = {
	CLEAN = { off = 1.5, on = 5, max = 8.5 },
	["CHORUS CLEAN"] = { off = 1.5, on = 5, max = 8.5 },
	BLUES = { off = 1.5, on = 5, max = 8.5 },
	NYLON = { off = 1.5, on = 5, max = 8.5 },
	["AMERICAN LEAD"] = { off = 1.5, on = 4, max = 8 },
	["LEAD SPICY"] = { off = 1.5, on = 4, max = 5.4 },
	OVERDRIVE = { off = 1.5, on = 4, max = 5.4 },
	DISTORTION = { off = 1.5, on = 4, max = 5.4 },
}

local v18 = {}

local v19 = {}

local v20 = {
	[1] = { gain = 1.15, len = 1.3 },
	[2] = { gain = 1, len = 1 },
	[3] = { gain = 0.8, len = 0 },
}

local object8 = setmetatable({}, { __mode = "k" })
local object9 = setmetatable({}, { __mode = "k" })
local object10 = setmetatable({}, { __mode = "k" })
local object11 = setmetatable({}, { __mode = "k" })
local v21 = {}
local v22 = {}
local function feelOf(p) -- 2 equivalent calls inferred from this helper
	return p and p.feel or State.feel
end

local function fadeStop(instance, duration, duration2)
	duration = duration or 0.07
	local v23 = (object3[instance] or 0) + 1
	object3[instance] = v23
	local tweenInfo = duration2 and TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		or TweenInfo.new(duration)
	local tween = TweenService:Create(instance, tweenInfo, { Volume = 0 })
	object4[instance] = tween
	tween:Play()
	task.delay(duration + 0.01, function()
		if object3[instance] == v23 then instance:Stop() end
	end)
end

local entries = {}

local object12 = setmetatable({}, { __mode = "k" })

local _ = {
	OTHER = 12,
	OTHER_STAGE = 24,
	LOW_DETAIL = 0.5,
	CUT_FADE = 0.12,
}
local function trimVoices()
	local index = 1
	while index <= #entries do
		if entries[index].IsPlaying then
			index += 1
		else
			table.remove(entries, index)
		end
	end
	while #entries > VB_Shared.MAX_VOICES do
		local found = 1
		for i, v23 in ipairs(entries) do
			if object6[v23] ~= "me" then
				found = i
				break
			end
		end

		fadeStop(table.remove(entries, found), 0.5)
	end
	if ReplicatedStorage:GetAttribute("VB_SoundPoolOff") == true then return end
	local VB_PedalFxOff = ReplicatedStorage:GetAttribute("VB_PedalFxOff") == true
	local v23 = {}
	local v24 = {}
	for i = #entries, 1, -1 do
		local v25 = entries[i]
		local v26 = object6[v25]

		if not (v26 and v26 ~= "me") then
			continue
		end

		local v27 = v24[v26]
		if not v27 then
			local v28 = tonumber(tostring(v26):match("^(%d+)"))
			local playerByUserId = v28 and Players:GetPlayerByUserId(v28)
			local v29 = playerByUserId ~= nil and v ~= nil and playerByUserId:GetAttribute(v.STAGE_ATTR) ~= nil
			v27 = if v29 then 24 else 12
			if VB_PedalFxOff then v27 = math.max(2, math.floor(v27 * 0.5)) end
			v24[v26] = v27
		end
		v23[v26] = (v23[v26] or 0) + 1
		if v27 < v23[v26] then
			table.remove(entries, i)
			fadeStop(v25, 0.12)
		end
	end
end

local _ = {
	LOOP_FROM_MIN = 0.3,
	LOOP_FROM_MAX = 1.2,
	LOOP_LEN = 0.6,
	MAX_VOICES = 8,
	MIN_VOLUME = 0.02,
	HOLD_AT = 0.995,
	REMOTE_MAX = 60,
}
local v23 = {}
local function releaseDrone(key, duration)
	local v24 = v23[key]
	if not v24 then return end
	v23[key] = nil
	duration = math.max(0.03, duration or v24.decay or 0.2)
	for _, sound2 in ipairs(v24.sounds) do
		TweenService:Create(sound2, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Volume = 0,
		})
			:Play()
		task.delay(duration + 0.05, function() sound2:Destroy() end)
	end
end

function Audio.freezeKnobs(p)
	local freeze = pedalsById.freeze
	local params = freeze and freeze.params or {}
	local function val(key, p2) -- 4 equivalent calls inferred from this helper
		local param = params[key]
		if not param then return p2, 0 end
		local v24 = p and p[key] or param.v
		return State.valueAt(param, v24), v24
	end

	local time, v24 = val(1, 4) -- inferred equivalent call
	if v24 >= 0.995 then time = nil end
	return { time = time, level = val(2, 0.8), attack = val(3, 0.1), decay = val(4, 0.3) } -- inferred equivalent call
end

function Audio.freezeCapture(key, data, p)
	releaseDrone(key, 0.12)
	local v24 = v11[key]
	if not v24 then return 0 end
	local entries2 = {}
	for k in pairs(v24) do
		if object6[k] == key and k.IsPlaying and not object4[k] and k.Volume > 0.02 then
			entries2[#entries2 + 1] = k
		end
	end
	table.sort(entries2, function(a, b): boolean return a.TimePosition < b.TimePosition end)
	local v25 = { sounds = {}, decay = data.decay }
	for i = 1, math.min(#entries2, 8) do
		local v26 = entries2[i]
		local VB_Drone = v26:Clone()
		VB_Drone.Name = "VB_Drone"
		local timePosition = math.clamp(v26.TimePosition, 0.3, 1.2)
		if v26.TimeLength > 0 then
			timePosition = math.max(0, math.min(timePosition, v26.TimeLength - 0.6 - 0.05))
		end
		VB_Drone.PlaybackRegionsEnabled = true
		VB_Drone.LoopRegion = NumberRange.new(timePosition, timePosition + 0.6)
		VB_Drone.Looped = true
		VB_Drone.TimePosition = timePosition
		local volume = v26.Volume * data.level
		VB_Drone.Volume = 0
		VB_Drone.Parent = v26.Parent
		VB_Drone:Play()
		TweenService:Create(
			VB_Drone,
			TweenInfo.new(math.max(0.02, data.attack), Enum.EasingStyle.Sine, Enum.EasingDirection.In),
			{ Volume = volume }
		)
			:Play()
		v25.sounds[#v25.sounds + 1] = VB_Drone
	end
	if #v25.sounds == 0 then return 0 end
	v23[key] = v25
	local time = data.time or p and 60
	if time then
		task.delay(time, function()
			if v23[key] == v25 then releaseDrone(key) end
		end)
	end
	return #v25.sounds
end
function Audio.freezeRelease(p, duration)
	releaseDrone(p, duration)
end
function Audio.droneCount(key)
	local v24 = v23[key]
	return v24 and #v24.sounds or 0
end

local function dampOwner(key, duration)
	local v24 = v11[key]
	if not v24 then return end
	for k in pairs(v24) do
		if object6[k] == key and k.IsPlaying then fadeStop(k, duration) end
		v24[k] = nil
	end
end
Audio.dampOwner = dampOwner

function Audio.setVibrato(vibrato)
	local me = v11.me
	if not me then return end
	local me2 = v12.me or 0
	local flag = false
	for k in pairs(me) do
		if k.IsPlaying and object6[k] == "me" then
			if vibrato then
				if not object5[k] and not flag and Audio.noise then
					flag = true
					Audio.noise("vibrato", nil, State.feel.vib)
				end
				object5[k] = os.clock()
			else
				object5[k] = nil
				k.PlaybackSpeed = object2[k] * 2 ^ ((me2 + stringSemis(k)) / 12) -- inferred equivalent call
			end
		end
	end
end

local valuesByKey = {}
function Audio.release(key)
	local v24 = valuesByKey[key]
	if not v24 then return end
	valuesByKey[key] = nil
	local flag = false
	local flag2 = false

	for _, v25 in ipairs(v24) do
		v25.down = false
		if v25.main and not flag2 and object3[v25.s] == v25.id and v25.s.IsPlaying and Audio.noise then
			Audio.noise("release", v25.src, feelOf(v25.src).rel) -- inferred equivalent call
			flag2 = true
		end
		if v25.waiting and object3[v25.s] == v25.id then fadeStop(v25.s, 0.4, v25.soft) end
		if not v25.main or not v25.own or flag then
			continue
		end
		flag = true
		if Audio.onOwnRelease then Audio.onOwnRelease(v25.midi) end
	end
end
function Audio.releaseAll()
	for k in pairs(valuesByKey) do
		Audio.release(k)
	end
end

local object13 = setmetatable({}, { __mode = "k" })
local function sourcePos(playerByUserId)
	if v then
		local route = v.routeOf(playerByUserId)
		if route then return route.Position end
	end
	local character = playerByUserId.Character
	if not character then return nil end
	local v24 = object13[playerByUserId]
	if not v24 or not v24.Parent or v24.Parent.Parent ~= character then
		v24 = nil
		for _, tool in ipairs(character:GetChildren()) do
			if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then
				v24 = tool:FindFirstChild("Handle")
				break
			end
		end

		object13[playerByUserId] = v24
	end
	if v24 then return v24.Position end
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	return humanoidRootPart and humanoidRootPart.Position
end
Audio.sourcePos = sourcePos

local valuesByKey2 = {}
local function emitterFor(uid) -- 2 equivalent calls inferred from this helper
	local v24 = valuesByKey2[uid]
	if v24 and v24.Parent then return v24 end
	local attachment = Instance.new("Attachment")
	attachment.Name = "VB_Source_" .. uid
	local currentCamera = workspace.CurrentCamera
	attachment.Position = currentCamera and currentCamera.CFrame.Position or Vector3.new(0, 0, 0)
	attachment.Parent = workspace.Terrain
	valuesByKey2[uid] = attachment
	return attachment
end

Players.PlayerRemoving:Connect(function(player2)
	local v24 = valuesByKey2[player2.UserId]
	if not v24 then return end
	valuesByKey2[player2.UserId] = nil
	for _, sound2 in ipairs(v24:GetChildren()) do
		if sound2:IsA("Sound") then sound2.Parent = SoundService end
	end
	v24:Destroy()
end)

function Audio.hearGain(userId2): number
	local playerByUserId = Players:GetPlayerByUserId(userId2)
	local v24 = playerByUserId and sourcePos(playerByUserId)
	local currentCamera = workspace.CurrentCamera
	if not (v24 and currentCamera) then
		return if workspace.StreamingEnabled then 0 else 1
	else
		local magnitude = (v24 - currentCamera.CFrame.Position).Magnitude

		local v25 = VB_Shared.HEAR_FAR
		if playerByUserId and v and v.routeOf(playerByUserId) then
			v25 = v.FAR
			if v.audible and v.audible(v.stageOf(playerByUserId) or v.MODEL_NAME) <= 0 then
				return 0
			end
		end

		return if magnitude < v25 then 1 else 0
	end
end

local v24 = {}
local lastToneOf = {}
Audio.lastToneOf = lastToneOf
function Audio.noise(key, data, p)
	local v25 = VB_Shared.NOISE and VB_Shared.NOISE[key]
	if not v25 or #v25 == 0 or not p or p <= 0.01 then return end
	if VB_Shared.NOISE_TONES then
		local v26 = lastToneOf[data and data.uid or "me"] or not data and TONES[State.toneIdx] or nil
		if not (v26 and VB_Shared.NOISE_TONES[v26]) then return end
	end
	if data and (data.gain < 0.02 or data.vol <= 0) then return end
	local v26 = v25[math.random(#v25)]
	local v27 = v24[v26]
	if not v27 then
		v27 = { i = 0 }
		for i = 1, 3 do
			local sound2 = Instance.new("Sound")
			sound2.SoundId = "rbxassetid://" .. tostring(v26)
			make3D(sound2) -- inferred equivalent call

			sound2.Parent = SoundService
			v27[i] = sound2
		end
		v24[v26] = v27
	end
	v27.i = v27.i % 3 + 1
	local v28 = v27[v27.i]
	local v29
	if data and data.getGroup then
		v29 = data.getGroup(1)
	else
		local groups2 = data and data.groups or groups
		v29 = groups2 and groups2[1]
	end
	if v29 and v28.SoundGroup ~= v29.group then v28.SoundGroup = v29.group end
	local v30 = if data then data.theirVol or 1 else State.volume
	v28.Volume = VB_Shared.VOLUME * (VB_Shared.NOISE_VOLUME or 0.5) * p * v30
	v28.RollOffMinDistance = data and VB_Shared.HEAR_NEAR or VB_Shared.OWN_NEAR
	v28.RollOffMaxDistance = data and VB_Shared.HEAR_FAR or VB_Shared.OWN_FAR

	local parent = data and data.emitter and data.emitter.Parent and data.emitter
	if not parent then
		local uid = data and data.uid or player.UserId
		parent = emitterFor(uid) -- inferred equivalent call
	end

	if v28.Parent ~= parent then v28.Parent = parent end
	v28.TimePosition = 0
	v28:Play()
end
function Audio.scrape()
	Audio.noise("scrape", nil, State.feel.scr)
end

local v25 = { DISTORTION = true, OVERDRIVE = true, ["LEAD SPICY"] = true, ["AMERICAN LEAD"] = true }

local nows2 = {}

local nows3 = {}
local object14 = setmetatable({}, v9)
local object15 = setmetatable({}, v9)
local function highLift(p) -- 1 equivalent call inferred from this helper
	if p <= 64 then return 1 end
	local v26 = math.min(1, (p - 64) / 12) * 4
	return 10 ^ (v26 / 20)
end

function Audio.play(midi, value, value2, src, key2, p, key)
	value = value or 0
	if key and not key2 and valuesByKey[key] then Audio.release(key) end
	if bit32.band(value, 1024) ~= 0 and bit32.band(value, 56) == 0 then
		if value2 then dampOwner(value2:sub(1, -2)) end
		return
	end
	if key2 and value2 then
		value2 = value2:sub(1, -2) .. string.char(key2.tag + (tonumber(value2:sub(-1)) or 0))
	end
	local v26 = bit32.band(value, 32768) ~= 0
	local v27 = v26 and "bass" or "guitar"
	local v28 = false

	if not v26 then
		local tone = VB_Shared.toneOf(value)
		v28 = State.PHIN_TONE_FIRST <= tone and tone <= State.PHIN_TONE_LAST
	end
	local v29 = not v26 and VB_Shared.toneOf(value) == VB_Shared.BANJO_TONE

	if not (key2 or p) then
		local v30 = bit32.band(bit32.rshift(value, 3), 7) + (v26 and 2 or 0)
		local v31 = bit32.band(bit32.rshift(value, 11), 15)
		if v26 and v30 > 6 then v30 = v30 == 7 and 6 or 3 end
		local v32
		if v28 then
			v32 = math.clamp(bit32.band(bit32.rshift(value, 3), 7), 1, 3)
			v30 = ({ 2, 4, 6 })[v32]
			v31 = math.min(PhinProfile and PhinProfile.FretOffsets[v31 + 1] or v31, 15)
		elseif v29 then
			v32 = math.clamp(v30, 1, 5)
			if v32 == 5 then v31 = math.max(v31 - 5, 0) end
		end
		Hands.note(
			src and src.uid or player.UserId,
			v30,
			v31,
			bit32.band(value, 1) ~= 0,
			v32,
			v26 and bit32.band(bit32.rshift(value, 3), 7) or nil
		)
	end
	if src and (src.gain < 0.02 or src.vol <= 0) then return end
	local v30 = bit32.band(value, 1) ~= 0
	local v31 = bit32.band(value, 2) ~= 0
	local v32 = bit32.band(value, 4) ~= 0
	local v34 = bit32.band(value, 512) ~= 0
	local tone = VB_Shared.toneOf(value)
	local v35 = TONES[tone] or TONES[1]
	lastToneOf[src and src.uid or "me"] = v35

	local v36 = v34 and "harmonic" or v30 and "mute" or "normal"
	local poolsFor = getPoolsFor(v35, "normal", false, v27)
	local v37 = poolsFor and v35 or "CLEAN"
	local v38 = v36 ~= "normal" and getPoolsFor(v37, v36, false, v27) or nil
	local v39 = v38 ~= nil
	local v40 = v38 or getPoolsFor(v37, "normal", v37 == "CLEAN", v27)
	local v41 = poolsFor ~= nil
	local v42 = v40[key2 and midi + key2.shift or midi]
	if not v42 then return end
	local vol, v44

	if not key2 then vol, v44 = octaveState(src) end
	local v45 = v30 and not v34 and not v39
	local soft = v41 and v3[v35] == true
	local v47 = v41 and v19[v35] or nil
	local v48 = feelOf(src) -- inferred equivalent call

	local v49 = key2 and midi + key2.shift or midi
	local v50 = value2 and v10[value2]
	local flag = false
	local flag2 = false
	local flag3 = false
	local flag4 = false

	if
		v48.legato > 0
		and v36 == "normal"
		and v50
		and v50.IsPlaying
		and not object4[v50]
		and object8[v50]
		and object8[v50] ~= v49
		and object9[v50] == tone
		and nows2[value2]
		and os.clock() - nows2[value2] < v48.gap / 1000
	then
		local v51 = v49 - object8[v50]
		if v48.legato == 2 and math.abs(v51) <= 7 and object2[v50] then
			if not object11[v50] then object11[v50] = object2[v50] end
			local to = (object10[v50] and object10[v50].to or object2[v50]) * 2 ^ (v51 / 12)
			object10[v50] = { from = object2[v50], to = to, t0 = os.clock(), dur = math.abs(v51) * 0.014 + 0.05 }
			object8[v50] = v49
			nows2[value2] = os.clock()
			object14[v50] = os.clock()
			if not key2 then nows3[value2:sub(1, -2)] = os.clock() end
			object3[v50] = (object3[v50] or 0) + 1
			local id = object3[v50]
			local v54 = soft and 1.2 or 0.6
			local v55 = VB_Shared.NOTE_MAX_SECONDS.normal or 6
			if soft then v55 = math.min(v55, 4) end
			local v56 = if not v26 then v17[v35] or v16 or nil else nil
			if v56 then v55 = math.max(0.5, (v32 and v56.on or v56.off) - v54) end
			local v57
			if v56 and key then
				v57 = {
					s = v50,
					id = id,
					t0 = os.clock(),
					down = true,
					soft = soft,
					midi = midi,
					main = not key2,
					own = not src,
					src = src,
				}
				local v58 = valuesByKey[key]
				if not v58 then
					v58 = {}
					valuesByKey[key] = v58
				end
				v58[#v58 + 1] = v57
				object15[v50] = v57
			end
			task.delay(v55, function()
				if object3[v50] ~= id then return end
				if v57 and v57.down then
					v57.waiting = true
					local v58 = math.max(
						0.05,
						(v56.max or VB_Shared.NOTE_MAX_SECONDS.normal or 6) - v54 - (os.clock() - v57.t0)
					)
					task.delay(v58, function()
						if object3[v50] == id then fadeStop(v50, v54, soft) end
					end)
				else
					fadeStop(v50, v54, soft)
				end
			end)
			if vol and vol > 0.02 then
				Audio.play(midi, value, value2, src, { vol = vol, shift = -12, tag = 97 }, nil, key)
			end

			local v58 = not key2 and extraVoices(src)
			if v58 then
				for _, v59 in ipairs(v58) do
					Audio.play(midi, value, value2, src, v59, nil, key)
				end
			end

			return
		end

		flag4 = true
	end
	if flag4 then
		local poolsFor2 = getPoolsFor(v37, "hopo", false, v27)
		if poolsFor2 and poolsFor2[v49] then
			v42 = poolsFor2[v49]
			flag = true
		end
	elseif v36 == "harmonic" and v48.pinch then
		local poolsFor2 = getPoolsFor(v37, "pinch", false, v27)
		if poolsFor2 and poolsFor2[v49 - 19] then
			v42 = poolsFor2[v49 - 19]
			flag3 = true
		end
	elseif v36 == "mute" and v39 and v48.mute ~= 2 then
		local poolsFor2 = getPoolsFor(v37, v48.mute == 1 and "mute_half" or "dead", false, v27)
		if poolsFor2 and poolsFor2[v49] then
			v42 = poolsFor2[v49]
			flag2 = true
		end
	end

	local v51
	if v26 and (v48.bstyle or 0) > 0 and not flag and not flag3 and (v36 == "normal" or v36 == "mute") then
		local v52 = bit32.band(bit32.rshift(value, 3), 7)
		local v53
		if v48.bstyle == 1 then
			v53 = ((v52 == 1 or v52 == 2 or v52 == 6) and "pop" or "slap") .. (v36 == "mute" and "_dead" or "")
		elseif v36 == "normal" then
			v53 = "tap"
		end
		local v54 = v53 and getPoolsFor(v37, v53, false, v27)
		if v54 and v54[v49] then
			v42 = v54[v49]
			v51 = v53
			flag2 = false
		end
	end

	if v36 == "normal" and not (flag or v51) then
		local v52 = object2[v42.sounds[1]]
		local function sameNote(p2) -- 2 equivalent calls inferred from this helper
			return p2 and math.abs((object2[p2.sounds[1]] or 0) - (v52 or 1)) < 0.0005
		end
		local poolsFor2 = getPoolsFor(v37, "normal2", false, v27)
		local poolsFor3 = getPoolsFor(v37, "normal3", false, v27)
		local v53 = poolsFor2 and poolsFor2[v49]
		local v54 = poolsFor3 and poolsFor3[v49]
		if not sameNote(v53) then -- inferred equivalent call
			v53 = nil
		end
		if not sameNote(v54) then -- inferred equivalent call
			v54 = nil
		end

		if v53 or v54 then
			local v55 = { v42 }
			if v53 then v55[#v55 + 1] = v53 end
			if v54 then v55[#v55 + 1] = v54 end
			v21[v49] = (v21[v49] or 0) + 1
			v42 = v55[(v21[v49] - 1) % #v55 + 1]
		end
	end

	local v52
	for i = 1, v42.n do
		local v53 = (v42.i + i - 1) % v42.n + 1
		if not v42.sounds[v53].IsPlaying then
			v52 = v42.sounds[v53]
			v42.i = v53
			break
		end
	end

	if not v52 then
		if v42.n < VB_Shared.MAX_POOL then
			v52 = Instance.new("Sound")
			v52.SoundId = v42.sounds[1].SoundId
			v52.Volume = VB_Shared.VOLUME
			make3D(v52) -- inferred equivalent call
			v52.Parent = SoundService
			object2[v52] = object2[v42.sounds[1]]
			v42.n += 1
			v42.sounds[v42.n] = v52
			v42.i = v42.n
		else
			v42.i = v42.i % v42.n + 1
			v52 = v42.sounds[v42.i]
		end
	end
	if object4[v52] then
		object4[v52]:Cancel()
		object4[v52] = nil
	end
	if object11[v52] then
		object2[v52] = object11[v52]
		object11[v52] = nil
	end
	object10[v52] = nil
	object8[v52] = v36 == "normal" and v49 or nil
	object9[v52] = tone
	if value2 then
		local v53 = v10[value2]
		local now = os.clock()
		local v54 = not key2 and nows2[value2] ~= nil and now - nows2[value2] < 0.16
		if not key2 then nows2[value2] = now end
		if v53 and v53 ~= v52 and v53.IsPlaying then
			local v55 = v32 and (soft and 1.1 or 0.9) or 0.3
			local v56 = false
			if v54 then
				v55 = math.min(v55, v32 and 0.35 or 0.08)
				if v47 then
					v55 = math.max(v55, v47.fade)
					v56 = true
				end
			end

			if flag4 then
				v55 = 0.05
				v56 = true
			end

			fadeStop(v53, v55, soft and v32 and not v56)
		end
		v10[value2] = v52
		local v55 = value2:sub(1, -2)
		local v56 = object6[v52]
		if v56 and v56 ~= v55 and v11[v56] then v11[v56][v52] = nil end
		object6[v52] = v55

		local v57 = if not (key2 and key2.loopReplay) then bit32.band(bit32.rshift(value, 3), 7) else nil
		object7[v52] = v57
		v11[v55] = v11[v55] or setmetatable({}, v9)
		v11[v55][v52] = true
		if not key2 then
			local v58 = nows3[v55]
			nows3[v55] = now
			if v25[v35] and not v30 and v58 and now - v58 >= 0.06 then
				for k in pairs(v11[v55]) do
					local v59 = object15[k]
					if k ~= v52 and k.IsPlaying and object6[k] == v55 and not (object4[k] or v59 and v59.down) then
						fadeStop(k, v32 and 0.3 or 0.12)
					end
				end
			end
			if v58 and now - v58 < 0.16 then
				local v59 = v32 and 0.45 or 0.14

				for k in pairs(v11[v55]) do
					local v60 = object15[k]
					if
						k ~= v52
						and k.IsPlaying
						and object6[k] == v55
						and not object4[k]
						and object14[k]
						and v59 < now - object14[k]
						and not (v60 and v60.down)
					then
						fadeStop(k, math.max(v32 and 0.25 or 0.1, v47 and v47.fade or 0))
					end
				end
			end
		end
		if not key2 then
			local v58 = object7[v52]
			local v59 = v22[v55]
			if not v59 or now - v59.t0 > 0.08 then
				v59 = { t0 = now, rows = {}, n = 0, first = v58 }
				v22[v55] = v59
			end
			if not v59.rows[v58] then
				v59.rows[v58] = true
				v59.n += 1
				if v59.n == 2 then v59.second = v58 end
				if v59.n == 3 then
					Audio.noise(
						v30 and "scratch" or (v59.second or 0) < (v59.first or 0) and "strumDown" or "strumUp",
						src,
						v30 and v48.sct or v48.str
					)
				end
			end
		end
		object14[v52] = now
	end
	object3[v52] = (object3[v52] or 0) + 1
	local id = object3[v52]

	local v54 = (not v41 or v3[v35] or v2[v35]) and TONES[tone] and tone or 1
	local v55
	if src and src.getGroup then
		v55 = src.getGroup(v54)
	else
		local groups2 = src and src.groups or groups
		v55 = groups2[v54] or groups2[1]
	end
	local group = v55.group
	if v52.SoundGroup ~= group then v52.SoundGroup = group end
	local v56 = value2 and v12[value2:sub(1, -2)]
	v52.PlaybackSpeed = object2[v52] * 2 ^ (((v56 or 0) + stringSemis(v52)) / 12) -- inferred equivalent call
	local v57 = v39 and VB_Shared.STYLE_VOLUME[v36] or 1
	local v58 = v26
		and VB_Shared.BASS.SET_GAIN
		and VB_Shared.BASS.SET_GAIN[v37]
		and getPoolsFor(v37, "normal", false, "bass")
		and VB_Shared.BASS.SET_GAIN[v37]
		or VB_Shared.SET_GAIN and VB_Shared.SET_GAIN[v37]

	local v59 = v51 or flag2 and (v48.mute == 1 and "mute_half" or "dead") or flag and "hopo" or nil
	local v60 = v57 * (v58 and (v59 and v58[v59] or v58[flag3 and "pinch" or v39 and v36 or "normal"] or 1) or 1)

	local v61 = if src then src.theirVol or 1 else State.volume
	object12[v52] = soft or nil
	local v62 = VB_Shared.VOLUME
		* v61
		* v60
		* (v45 and 0.55 or 1)
		* 1
		* (v41 and not (v30 or v34) and v18[v35] or 1)
		* (key2 and key2.vol or v44 or 1)
		* (not (key2 or v26 or v28 or v29) and highLift(midi) or 1) -- inferred equivalent call
	v52.Volume = v62
		* (flag4 and not flag and 0.8 or 1)
		* (v36 == "mute" and v39 and not (flag2 or v51) and v20[v48.mute].gain or 1)
	v52.TimePosition = (v47 and v36 == "normal" and v47.skip or 0) + (flag4 and not flag and 0.035 or 0)
	local parent = src and src.emitter
	if not parent then
		local uid = src and src.uid or player.UserId
		parent = emitterFor(uid) -- inferred equivalent call
	end
	local rollOffMinDistance = src and VB_Shared.HEAR_NEAR or VB_Shared.OWN_NEAR
	local rollOffMaxDistance = src and VB_Shared.HEAR_FAR or VB_Shared.OWN_FAR
	local attribute
	if v then
		local playerByUserId = src and Players:GetPlayerByUserId(src.uid) or player
		if playerByUserId and v.routeOf(playerByUserId) then
			rollOffMinDistance = v.NEAR
			rollOffMaxDistance = v.FAR
			attribute = playerByUserId:GetAttribute(v.ROUTE_ATTR)
		end
	end
	if src and src.emitter then
		rollOffMinDistance = 80
		rollOffMaxDistance = 160
	end

	v52.RollOffMinDistance = rollOffMinDistance
	v52.RollOffMaxDistance = rollOffMaxDistance
	if v52.Parent ~= parent then v52.Parent = parent end
	if v52.Looped then
		v52.Looped = false
		v52.PlaybackRegionsEnabled = false
	end
	v52:Play()

	local swell = pedalsById.swell
	local v66
	if swell then
		local param = swell.params[1]
		if src then
			if src.using and src.using.swell and not src.off then
				local swell2 = src.knobs and src.knobs.swell or {}
				v66 = swell2[1] and State.valueAt(param, swell2[1]) or pv(param)
			end
		elseif pedalActive("swell") then -- inferred equivalent call
			v66 = pv(param)
		end
	end

	if v66 and v66 > 0.02 then
		local volume = v52.Volume
		v52.Volume = 0
		TweenService:Create(v52, TweenInfo.new(v66, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
			Volume = volume,
		})
			:Play()
	end
	if attribute and not key2 and Audio.onStageNote then Audio.onStageNote(attribute, who) end
	object5[v52] = v31 and os.clock() or nil

	for i = #entries, 1, -1 do
		if entries[i] == v52 then
			table.remove(entries, i)
			break
		end
	end

	entries[#entries + 1] = v52
	trimVoices()
	if soft then
		local v67 = 0

		for _, v68 in ipairs(entries) do
			if object12[v68] and v68.IsPlaying then v67 += 1 end
		end

		for i = 1, 2 do
			local index = 1

			while v67 > 8 and index <= #entries do
				local v68 = entries[index]
				if v68 == v52 or not object12[v68] or not v68.IsPlaying or i ~= 2 and object6[v68] == "me" then
					index += 1
				else
					table.remove(entries, index)
					object12[v68] = nil
					fadeStop(v68, 0.25, true)
					v67 -= 1
				end
			end
		end
	end

	local v67 = v39 and v36 or "normal"
	local v68 = VB_Shared.NOTE_MAX_SECONDS[v67] or 4
	if soft then v68 = math.min(v68, 4) end

	local v69 = if soft then 1.2 else 0.6
	local v70 = if not (v26 or v30 or v34 or v67 ~= "normal") then v17[v35] or v16 or nil else nil
	if v70 then
		v68 = math.max(0.5, (v32 and v70.on or v70.off) - v69)
	end
	if v67 == "mute" and not flag2 then
		if v48.mute == 3 then
			v68 = 0.07
			v69 = 0.06
		elseif v20[v48.mute] then
			v68 *= v20[v48.mute].len
		end
	end
	local v71
	if v70 and key then
		v71 = {
			s = v52,
			id = id,
			t0 = os.clock(),
			down = true,
			soft = soft,
			midi = midi,
			main = not key2,
			own = not src,
			src = src,
		}
		local v72 = valuesByKey[key]
		if not v72 then
			v72 = {}
			valuesByKey[key] = v72
		end
		v72[#v72 + 1] = v71
		object15[v52] = v71
	end
	task.delay(v68, function()
		if object3[v52] ~= id then return end
		if v71 and v71.down then
			v71.waiting = true
			local v72 = math.max(
				0.05,
				(v70.max or VB_Shared.NOTE_MAX_SECONDS.normal or 6) - v69 - (os.clock() - v71.t0)
			)
			local v73 = freezeSeconds(src)
			if v73 then
				local timePosition = v52.TimePosition
				if timePosition > 0.44999999999999996 then
					v52.PlaybackRegionsEnabled = true
					v52.LoopRegion = NumberRange.new(timePosition - 0.35, timePosition)
					v52.Looped = true
				end
				v72 = math.max(0.05, v73 - v69 - (os.clock() - v71.t0))
			end
			task.delay(v72, function()
				if object3[v52] == id then fadeStop(v52, v69, soft) end
			end)
		else
			fadeStop(v52, v69, soft)
		end
	end)
	if v45 then
		task.delay(0.14, function()
			if object3[v52] == id then fadeStop(v52) end
		end)
	end
	if vol and vol > 0.02 then
		Audio.play(midi, value, value2, src, { vol = vol, shift = -12, tag = 97 }, nil, key)
	end

	local v72 = not key2 and extraVoices(src)
	if v72 then
		for _, v73 in ipairs(v72) do
			Audio.play(midi, value, value2, src, v73, nil, key)
		end
	end
end

local lastValue2 = -1
function Audio.resetBeat()
	lastValue2 = -1
end

local elapsed3 = 0
local v26
local v27 = 0
RunService.Heartbeat:Connect(function(dt)
	for userId2, v28 in pairs(valuesByKey2) do
		local playerByUserId = Players:GetPlayerByUserId(userId2)
		local position = playerByUserId and sourcePos(playerByUserId)
		if position then v28.Position = position end
	end

	for k, v28 in pairs(v13) do
		local v29 = v14[k] or 0
		local v30 = v15[k] or 0
		local count = math.max(1, math.ceil(dt / 0.008))
		local v31 = dt / count

		for _ = 1, count do
			local v32 = if v29 < v28 then 30 else 24
			v30 = math.clamp(v30 + (v32 * v32 * (v28 - v29) - 2 * v32 * v30) * v31, -16, 12)
			v29 += v30 * v31
		end
		if v29 < 0 then
			v29 = 0
			v30 = 0
		end
		if math.abs(v28 - v29) < 0.004 and math.abs(v30) < 0.1 then
			v29 = v28
			v30 = 0
		end
		v14[k] = v29
		v15[k] = v30
		local match, v32 = k:match("^(.-)|(%d+)$")
		v32 = tonumber(v32)
		local v34 = match and v11[match]
		if v34 then
			local v35 = v12[match] or 0
			for k2 in pairs(v34) do
				if object7[k2] == v32 and object6[k2] == match and not object5[k2] and k2.IsPlaying then
					k2.PlaybackSpeed = object2[k2] * 2 ^ ((v29 + v35) / 12)
				end
			end
		end

		if not (v28 == 0 and v29 == 0) then
			continue
		end

		v13[k] = nil
		v14[k] = nil
		v15[k] = nil
	end

	if State.pedalsDirty and os.clock() - State.pedalsSentAt >= 0.3 then
		sendPedals() -- inferred equivalent call
	end
	if State.volume ~= v26 and os.clock() - v27 >= 0.25 then
		v26, v27 = State.volume, os.clock()
		VB_Volume:FireServer(State.volume)
	end

	local now = os.clock()

	for k, v28 in pairs(object10) do
		local clamped = math.clamp((now - v28.t0) / v28.dur, 0, 1)
		local v29 = 1 - (1 - clamped) * (1 - clamped)
		object2[k] = v28.from * (v28.to / v28.from) ^ v29
		if not object5[k] then
			k.PlaybackSpeed = object2[k] * 2 ^ ((stringSemis(k) + (v12[object6[k] or ""] or 0)) / 12) -- inferred equivalent call
		end
		if v29 >= 1 or not k.IsPlaying then
			object2[k] = v28.to
			object10[k] = nil
		end
	end
	for k, v28 in pairs(object5) do
		if k.IsPlaying or now - v28 < 0.3 then
			k.PlaybackSpeed = object2[k]
				* 2 ^ ((math.sin((now - v28) * 34.5) * 0.4 + stringSemis(k) + (v12[object6[k] or ""] or 0)) / 12) -- inferred equivalent call
		else
			k.PlaybackSpeed = object2[k] * 2 ^ ((stringSemis(k) + (v12[object6[k] or ""] or 0)) / 12) -- inferred equivalent call
			object5[k] = nil
		end
	end

	for k, v28 in pairs(v12) do
		if k ~= "me" and v28 ~= 0 and now - (nows[k] or 0) > 1.5 then
			v28 = 0
			v12[k] = 0
		end
		local v29 = v11[k]
		if v29 then
			for k2 in pairs(v29) do
				if k2.IsPlaying and object6[k2] == k then
					local v30 = object5[k2] and math.sin((now - object5[k2]) * 34.5) * 0.4 or 0
					k2.PlaybackSpeed = object2[k2] * 2 ^ ((v28 + v30 + stringSemis(k2)) / 12) -- inferred equivalent call
				end
			end
		end
		if v28 == 0 then v12[k] = nil end
	end

	elapsed3 += dt
	if elapsed3 >= 1 / 30 then
		elapsed3 = 0
		for _, v28 in pairs(object) do
			if v28.on and v28.auto > 0.05 then
				v28.apply(v28.sweep + math.sin(now * 2 * math.pi * v28.auto) * 0.45)
			end
		end
	end

	if State.clickOn then
		local serverTimeNow = workspace:GetServerTimeNow()
		local VB_BPM = workspace:GetAttribute("VB_BPM") or VB_Shared.BPM
		local v28 = math.floor((serverTimeNow - (workspace:GetAttribute("VB_T0") or 0)) * VB_BPM / 60)
		if v28 ~= lastValue2 then
			lastValue2 = v28
			sound.PlaybackSpeed = if v28 % 4 == 0 then 2 else 1.4
			sound:Play()
		end
	end
end)

return Audio