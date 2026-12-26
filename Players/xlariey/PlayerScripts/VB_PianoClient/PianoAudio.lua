local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))
local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))

local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local VB_PlayerMix = require(ReplicatedStorage:WaitForChild("VB_PlayerMix"))

local PianoAudio = {}

PianoAudio.PREVIEW = "preview"
local v = { Tone = VB_Piano.DEFAULT_TONE, Volume = 0.8 }
function PianoAudio.setPreview(p, volume)
	v.Tone = p or VB_Piano.DEFAULT_TONE
	v.Volume = volume or 0.8
end

local object = setmetatable({}, { __mode = "k" })
function PianoAudio.setToneOverride(key, p)
	object[key] = p
end
local function attr(instance, attributeName, p) -- 5 equivalent calls inferred from this helper
	if attributeName == "Tone" and object[instance] then return object[instance] end
	if instance == PianoAudio.PREVIEW then return v[attributeName] or p end
	local attribute = instance:GetAttribute(attributeName)
	if attribute == nil then return p end
	return attribute
end

local valuesByKey = {}
local valuesByKey2 = {}

local v2 = {}
local function levelFor(key) -- 1 equivalent call inferred from this helper
	local v3 = v2[key]
	if v3 and v3.Parent then return v3 end
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = "VB_PianoLevel_" .. key
	soundGroup.Volume = VB_PlayerMix.get(key)
	soundGroup.Parent = SoundService
	v2[key] = soundGroup
	return soundGroup
end
VB_PlayerMix.changed:Connect(function(key, volume)
	local v3 = v2[key]
	if v3 and v3.Parent then v3.Volume = volume end
end)
Players.PlayerRemoving:Connect(function(player)
	local userId = player.UserId
	local v3 = v2[userId]
	v2[userId] = nil
	local v4 = "_u" .. userId
	for k in pairs(valuesByKey) do
		if k:sub(-#v4) == v4 then valuesByKey[k] = nil end
	end
	if v3 then task.delay(8, function() v3:Destroy() end) end
end)

local object2 = setmetatable({}, { __mode = "k" })
local count = 0
local object3 = setmetatable({}, { __mode = "k" })
local function fxGet(instance) -- 1 equivalent call inferred from this helper
	return function(key)
		return attr(instance, key, VB_Piano.FX_DEFAULTS[key]) -- inferred equivalent call
	end
end
local function syncFx(parent, p, p2)
	local fxState
	local v3 = "none"
	if p2 and p2 ~= PianoAudio.PREVIEW then
		fxState, v3 = VB_Piano.fxState(fxGet(p2)) -- inferred equivalent call
	end
	if parent:GetAttribute("FxSig") == v3 then return end
	parent:SetAttribute("FxSig", v3)
	local fxEffects = VB_Piano.fxEffects(p, fxState)
	for _, soundEffect in ipairs(parent:GetChildren()) do
		if soundEffect:IsA("SoundEffect") and soundEffect.Name ~= "Limiter" and not fxEffects[soundEffect.Name] then
			soundEffect:Destroy()
		end
	end
	for childName, fxEffect in pairs(fxEffects) do
		local v4 = parent:FindFirstChild(childName)
		if not v4 then
			local success, result = pcall(Instance.new, childName .. "SoundEffect")
			if success then
				v4 = result
				v4.Name = childName
				v4.Parent = parent
			end
		end
		if v4 then
			for k, v5 in pairs(fxEffect.props) do
				local v6 = k
				local v7 = v5
				pcall(function() v4[v6] = v7 end)
			end
			v4.Priority = fxEffect.prio
		end
	end
end
local function groupFor(tone, p, p2, p3)
	local v3 = ""
	if p3 and p3 ~= PianoAudio.PREVIEW then
		if not object2[p3] then
			count += 1
			object2[p3] = count
		end
		v3 = "_k" .. object2[p3]
	end
	local v4 = tone.id .. v3 .. (p and "_stage" or "") .. (p2 and "_u" .. p2 or "")
	local parent = valuesByKey[v4]
	if not (parent and parent.Parent) then
		parent = Instance.new("SoundGroup")
		parent.Name = "VB_Piano_" .. v4
		parent.Volume = 1
		parent.Parent = p2 and levelFor(p2) or SoundService -- inferred equivalent call
		parent:SetAttribute("Stage", p == true)

		local limiter = Instance.new("CompressorSoundEffect")
		limiter.Name = "Limiter"
		limiter.Threshold = -8
		limiter.Ratio = 40
		limiter.Attack = 0.01
		limiter.Release = 0.12
		limiter.GainMakeup = 0
		limiter.Priority = 1
		limiter.Parent = parent
		valuesByKey[v4] = parent
		if v3 ~= "" then
			local v5 = object3[p3]
			if not v5 then
				v5 = {}
				object3[p3] = v5
				p3.AttributeChanged:Connect(function(attribute)
					if not VB_Piano.FX_ATTR[attribute] then return end
					for k, v6 in pairs(v5) do
						if k.Parent then
							syncFx(k, v6, p3)
						else
							v5[k] = nil
						end
					end
				end)
			end
			v5[parent] = tone
		end
	end
	syncFx(parent, tone, p3)
	return parent
end

local function newVoice(data, soundId)
	local voice = Instance.new("Sound")
	voice.Name = "Voice"
	voice:SetAttribute("VB_PianoVoice", true)
	voice.SoundId = soundId
	voice.Volume = 0
	voice.RollOffMode = data.stage and Enum.RollOffMode.InverseTapered or Enum.RollOffMode.LinearSquare
	voice.RollOffMinDistance = data.stage and VB_Stage.NEAR or VB_Drums.HEAR_NEAR
	voice.RollOffMaxDistance = data.stage and VB_Stage.FAR or VB_Drums.HEAR_FAR
	voice.Parent = data.emitter
	local voice2 = { sound = voice, id = soundId, busy = false }
	table.insert(data.pools[soundId], voice2)
	return voice2
end

local function stageFor(instance)
	if not VB_Piano.isKeytar(instance) then return VB_Stage.stageOfInstance(instance) end
	local playerByUserId = Players:GetPlayerByUserId(instance:GetAttribute("Player") or 0)
	return playerByUserId and VB_Stage.stageOf(playerByUserId) or nil
end

function PianoAudio.drop(instance)
	local v3 = valuesByKey2[instance]
	if not v3 then return end
	valuesByKey2[instance] = nil
	for _, list in pairs(v3.pools) do
		for _, item in ipairs(list) do
			item.sound:Destroy()
		end
	end
end

local function stateOf(instance)
	local v3 = valuesByKey2[instance]
	if v3 and VB_Piano.isKeytar(instance) and stageFor(instance) ~= v3.stage then
		local sustain = v3.sustain
		PianoAudio.drop(instance)
		local v4 = stateOf(instance)
		if v4 then v4.sustain = sustain end
		return v4
	end
	if v3 and v3.emitter.Parent then return v3 end
	if instance == PianoAudio.PREVIEW then
		local VB_PianoPreview = SoundService:FindFirstChild("VB_PianoPreview") or Instance.new("Folder")
		VB_PianoPreview.Name = "VB_PianoPreview"
		VB_PianoPreview.Parent = SoundService
		local v4 = {
			emitter = VB_PianoPreview,
			stage = nil,
			pools = {},
			active = {},
			sustain = false,
			used = {},
			piano = instance,
		}
		valuesByKey2[instance] = v4
		return v4
	else
		local piano_Body = instance:FindFirstChild("Piano_Body")
			or instance.PrimaryPart
			or instance:FindFirstChildWhichIsA("BasePart", true)
		if not piano_Body then return nil end
		local stage = stageFor(instance)
		local VB_PianoEmitter = stage and VB_Stage.emitter(stage)
		if not VB_PianoEmitter then
			stage = nil
			VB_PianoEmitter = piano_Body:FindFirstChild("VB_PianoEmitter")
			if not VB_PianoEmitter then
				VB_PianoEmitter = Instance.new("Attachment")
				VB_PianoEmitter.Name = "VB_PianoEmitter"
				VB_PianoEmitter.Parent = piano_Body
				VB_PianoEmitter.WorldPosition = (instance:GetPivot() * CFrame.new(0, 3.4, 0)).Position
			end
		end
		local v4 = {
			emitter = VB_PianoEmitter,
			stage = stage,
			pools = {},
			active = {},
			sustain = false,
			used = {},
			piano = instance,
		}
		valuesByKey2[instance] = v4
		instance.Destroying:Connect(function()
			if VB_Piano.isKeytar(instance) then PianoAudio.drop(instance) end
			valuesByKey2[instance] = nil
		end)
		return v4
	end
end

local v3 = {}
local function toneIds(p)
	local v4 = v3[p.id]
	if v4 then return v4 end
	local result = {}
	for _, v5 in ipairs(VB_Piano.sampleIds(p)) do
		result[#result + 1] = "rbxassetid://" .. v5
	end
	v3[p.id] = result
	return result
end

local function warmTone(state, p)
	if state.warmTone == p.id then return end
	state.warmTone = p.id
	local sounds = {}
	local now = os.clock()
	for _, v4 in ipairs(toneIds(p)) do
		state.pools[v4] = state.pools[v4] or {}
		state.used[v4] = now
		for _ = #state.pools[v4] + 1, 5 do
			sounds[#sounds + 1] = newVoice(state, v4).sound
		end
	end
	if #sounds > 0 then
		task.spawn(function() pcall(ContentProvider.PreloadAsync, ContentProvider, sounds) end)
	end
end

local function freePools(state, p, value)
	local set = {}
	if p then
		for _, v4 in ipairs(toneIds(p)) do
			set[v4] = true
		end
	end
	local now = os.clock()
	for k, list in pairs(state.pools) do
		if not set[k] and (value or 0) < now - (state.used[k] or 0) then
			local found = false
			for _, item in ipairs(list) do
				if item.busy then
					found = true
					break
				end
			end

			if not found then
				for _, item in ipairs(list) do
					item.sound:Destroy()
				end
				local pools = state.pools
				local used = state.used
				pools[k] = nil
				used[k] = nil
			end
		end
	end
	if not p then state.warmTone = nil end
end

local function stopVoice(state) -- 2 equivalent calls inferred from this helper
	if state.tween then
		state.tween:Cancel()
		state.tween = nil
	end
	state.sound:Stop()
	state.sound.Volume = 0
	state.busy = false
	state.held = false
	state.fading = false
end

local function fade(state, duration)
	if not state.busy then return end
	if state.fading and (state.fadeEnd or 0) <= os.clock() + duration then return end
	state.fadeEnd = os.clock() + duration
	state.fading = true
	if state.tween then state.tween:Cancel() end
	local tween = TweenService:Create(
		state.sound,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Volume = 0 }
	)
	state.tween = tween
	tween.Completed:Connect(function(state2)
		if state2 == Enum.PlaybackState.Completed and state.tween == tween then
			stopVoice(state) -- inferred equivalent call
		end
	end)
	tween:Play()
end

local function take(data, sample)
	local v4 = data.pools[sample]
	if not v4 then
		data.pools[sample] = {}
		v4 = data.pools[sample]
	end
	for _, v5 in ipairs(v4) do
		if not v5.busy then return v5 end
	end
	if #v4 < 18 then return newVoice(data, sample) end

	local v5, v6
	for _, v7 in ipairs(v4) do
		local v8 = (v7.fading and 0 or not v7.held and 1 or 2) * 1000
			+ v7.sound.Volume * 100
			- (os.clock() - (v7.t0 or 0))
		if not v6 or v8 < v6 then
			v5 = v7
			v6 = v8
		end
	end

	stopVoice(v5) -- inferred equivalent call

	return v5
end

local function track(p, p2) -- 1 equivalent call inferred from this helper
	if not p2.tracked then
		p2.tracked = true
		table.insert(p.active, p2)
	end
end

function PianoAudio.setEmitter(instance, p)
	local v4 = stateOf(instance)
	if not v4 then return end
	v4.home = v4.home or v4.emitter
	v4.emitter = p or v4.home
	for _, list in pairs(v4.pools) do
		for _, item in ipairs(list) do
			item.sound.Parent = v4.emitter
		end
	end
end

function PianoAudio.hearable(instance): boolean
	local v4 = stageFor(instance)
	if v4 then return VB_Stage.audible(v4) > 0 end
	local currentCamera = workspace.CurrentCamera
	return not currentCamera
		or (instance:GetPivot().Position - currentCamera.CFrame.Position).Magnitude < VB_Drums.HEAR_FAR + 12
end

function PianoAudio.noteOn(instance, key, p, p2, value)
	local v4 = stateOf(instance)
	if not v4 then return end
	local tone = VB_Piano.tone(attr(instance, "Tone", VB_Piano.DEFAULT_TONE)) -- inferred equivalent call
	local sample, v5, v6, v7 = VB_Piano.sample(p, tone, p2)
	local v8 = attr(instance, "Volume", 0.8) * v7 * (tone.gain or 1) * (VB_Piano.GAIN or 1) * (value or 1) -- inferred equivalent call
	local player = instance ~= PianoAudio.PREVIEW and instance:GetAttribute("Player") or nil
	local v9 = typeof(player) == "number" and player ~= 0 and player ~= LocalPlayer.UserId and player or nil
	local v10 = player == LocalPlayer.UserId and player or nil
	if (v9 or v10) and v4.stage then v8 *= VB_PlayerMix.get(v9 or v10) end
	v4.used[sample] = os.clock()
	if v4.warmTone ~= tone.id then warmTone(v4, tone) end
	local v11 = { 0 }
	for _, v12 in ipairs(tone.detune or {}) do
		v11[#v11 + 1] = v12
	end
	local soundGroup = groupFor(tone, v4.stage ~= nil, not v4.stage and (v9 or v10) or nil, instance)
	local timePosition = VB_Piano.SAMPLE_START and v6 and VB_Piano.SAMPLE_START[v6] or 0

	for _, v12 in ipairs(v4.active) do
		if v12.busy and v12.key == key then
			v12.held = false
			v12.fading = false
			fade(v12, 0.09)
		end
	end
	for _, v12 in ipairs(v11) do
		local v13 = take(v4, sample)
		local sound = v13.sound
		if v13.tween then
			v13.tween:Cancel()
			v13.tween = nil
		end
		sound.SoundGroup = soundGroup
		if not v4.stage and instance ~= PianoAudio.PREVIEW then
			local v14 = instance:GetAttribute("Player") == LocalPlayer.UserId
			sound.RollOffMinDistance = v14 and VB_Drums.OWN_NEAR or VB_Drums.HEAR_NEAR
			sound.RollOffMaxDistance = v14 and VB_Drums.OWN_FAR or VB_Drums.HEAR_FAR
		end
		sound.PlaybackSpeed = v5 * 2 ^ (v12 / 1200)
		sound.Volume = v8 / math.sqrt(#v11)
		sound.TimePosition = timePosition
		sound:Play()
		local now = os.clock()
		local release = tone.release or 0.35
		v13.busy = true
		v13.held = true
		v13.fading = false
		v13.key = key
		v13.t0 = now
		v13.release = release
		track(v4, v13) -- inferred equivalent call
	end

	local v12 = 0
	for _, v13 in ipairs(v4.active) do
		if v13.busy and not v13.fading then v12 += 1 end
	end
	if VB_Piano.MAX_VOICES < v12 then
		local v13 = {}
		for _, v14 in ipairs(v4.active) do
			if v14.busy and not v14.fading and v14.key ~= key then v13[#v13 + 1] = v14 end
		end
		table.sort(v13, function(a, b): boolean
			if a.held ~= b.held then return not a.held end
			return a.t0 < b.t0
		end)
		for _, v14 in ipairs(v13) do
			if v12 <= VB_Piano.MAX_VOICES then
				break
			end
			fade(v14, 0.35)
			v12 -= 1
		end
	end
end

function PianoAudio.noteOff(key, key2)
	local v4 = valuesByKey2[key]
	if not v4 then return end
	for _, v5 in ipairs(v4.active) do
		if v5.busy and v5.key == key2 and v5.held then
			v5.held = false
			if not v4.sustain then fade(v5, v5.release) end
		end
	end
end

function PianoAudio.pedal(instance, sustain)
	local v4 = stateOf(instance)
	if not v4 then return end
	v4.sustain = sustain
	if not sustain then
		for _, v5 in ipairs(v4.active) do
			if v5.busy and not v5.held then fade(v5, v5.release) end
		end
	end
end

function PianoAudio.allOff(key)
	local v4 = valuesByKey2[key]
	if not v4 then return end
	v4.sustain = false
	for _, v5 in ipairs(v4.active) do
		v5.held = false
		fade(v5, 0.3)
	end
end

function PianoAudio.start()
	for _, tone in ipairs(VB_Piano.TONES) do
		groupFor(tone, false)
		groupFor(tone, true)
	end

	local v4 = VB_Drums.HEAR_FAR + 12
	local v5 = v4 + 23
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.5 then return end
		elapsed = 0
		local currentCamera = workspace.CurrentCamera
		local position = currentCamera and currentCamera.CFrame.Position
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		for _, v6 in ipairs(CollectionService:GetTagged(VB_Piano.TAG)) do
			if v6:IsDescendantOf(workspace) then
				local v7 = valuesByKey2[v6]
				local v8 = seatPart ~= nil and seatPart:IsDescendantOf(v6)
				local stageOfInstance = VB_Stage.stageOfInstance(v6)
				local magnitude = position and (v6:GetPivot().Position - position).Magnitude or math.huge
				local v9, v10
				if stageOfInstance then
					local v11 = VB_Stage.audible(stageOfInstance) > 0
					v9 = v8 or v11
					v10 = not v8 and not v11 and v5 < magnitude
				else
					v9 = v8 or magnitude < v4
					v10 = not v8 and v5 < magnitude
				end
				if v9 then
					local v11 = v7 or stateOf(v6)
					if v11 then
						local tone = VB_Piano.tone(attr(v6, "Tone", VB_Piano.DEFAULT_TONE)) -- inferred equivalent call
						warmTone(v11, tone)
						freePools(v11, tone, 30)
					end
				elseif v10 and v7 and next(v7.pools) then
					freePools(v7, nil, 0)
				end
			end
		end
		local v6 = valuesByKey2[PianoAudio.PREVIEW]
		if v6 then freePools(v6, nil, 30) end
	end)

	RunService.Heartbeat:Connect(function()
		local now = os.clock()

		for _, v6 in pairs(valuesByKey) do
			if v6:GetAttribute("Stage") and v6.Volume ~= 1 then v6.Volume = 1 end
		end
		for _, v6 in pairs(valuesByKey2) do
			local active = {}
			for _, v7 in ipairs(v6.active) do
				if v7.busy then
					if not v7.fading and now - v7.t0 > VB_Piano.NOTE_MAX_SECONDS then
						fade(v7, 0.8)
					end
					if v7.busy and not (v7.sound.IsPlaying or v7.fading) then v7.busy = false end
					if v7.busy then
						active[#active + 1] = v7
					else
						v7.tracked = false
					end
				else
					v7.tracked = false
				end
			end
			v6.active = active
		end
	end)
end

function PianoAudio.warm(instance): boolean
	local v4 = stateOf(instance)
	if not v4 then return false end
	warmTone(v4, VB_Piano.tone(attr(instance, "Tone", VB_Piano.DEFAULT_TONE))) -- inferred equivalent call
	return true
end

function PianoAudio.ready(key): boolean
	local v4 = valuesByKey2[key]
	if not v4 then return false end
	for _, list in pairs(v4.pools) do
		for _, item in ipairs(list) do
			if not item.sound.IsLoaded then return false end
		end
	end
	return true
end

return PianoAudio