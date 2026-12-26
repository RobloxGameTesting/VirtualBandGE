local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))

local StageGate = {}
local flag = false
local object = setmetatable({}, { __mode = "k" })
local valuesByKey = {}
local object2 = setmetatable({}, { __mode = "k" })
local function groupFor(p) -- 2 equivalent calls inferred from this helper
	if not p then return nil end
	local v = valuesByKey[p]
	if v and v.Parent then return v end
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = "VB_StageMix_" .. p.Name
	soundGroup.Parent = SoundService
	valuesByKey[p] = soundGroup
	object2[soundGroup] = true
	return soundGroup
end

local function isStageSound(instance) -- 1 equivalent call inferred from this helper
	local parent = instance.Parent
	if parent and parent.Name:sub(1, 11) == "VB_Drum_Pan" then return true end
	return VB_Stage.isEmitter(parent) and not instance:GetAttribute("VB_PianoVoice")
end

local v = {}
local function groupsOf(player) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		local playerScripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
		local VB_Client = playerScripts and playerScripts:FindFirstChild("VB_Client")
		local Audio = VB_Client and VB_Client:FindFirstChild("Audio") and require(VB_Client.Audio)
		if not Audio then return nil end
		if player == Players.LocalPlayer then return Audio.groups end
		local Remote = require(VB_Client:FindFirstChild("Remote"))
		local remoteFor = Remote.remoteFor(player.UserId)
		return remoteFor and remoteFor.groups
	end)
	return success and result or nil
end

local function syncPlayerGroups()
	local groupSet = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local parent = groupFor(VB_Stage.stageOf(player)) -- inferred equivalent call
		if parent then
			local v2 = groupsOf(player) -- inferred equivalent call
			if v2 then
				for _, v3 in ipairs(v2) do
					local group = v3.group
					if group and group.Parent then
						groupSet[group] = true
						if group.Parent ~= parent then group.Parent = parent end
						v[group] = true
					end
				end
			end
		end
	end
	for k in pairs(v) do
		if not groupSet[k] then
			v[k] = nil
			if k.Parent and object2[k.Parent] then k.Parent = SoundService end
		end
	end
end

local function tag(sound, soundGroup) -- 1 equivalent call inferred from this helper
	if sound.SoundGroup ~= soundGroup then sound.SoundGroup = soundGroup end
	object[sound] = true
end

function StageGate.start()
	if flag then return end
	flag = true

	local elapsed = 0
	local total = 0.2
	local total2 = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 1 / 30 then return end
		elapsed = 0

		for _, v2 in ipairs(VB_Stage.stages()) do
			local soundGroup = groupFor(v2) -- inferred equivalent call

			local audible = VB_Stage.audible(v2)
			if soundGroup.Volume ~= audible then soundGroup.Volume = audible end

			local emitter = VB_Stage.emitter(v2)
			for _, v3 in ipairs(emitter and emitter.Parent:GetChildren() or {}) do
				for _, sound in ipairs(
					(v3 == emitter or v3.Name:sub(1, 11) == "VB_Drum_Pan") and v3:GetChildren() or {}
				) do
					if sound:IsA("Sound") and not sound:GetAttribute("VB_PianoVoice") then
						tag(sound, soundGroup) -- inferred equivalent call
					end
				end
			end
		end
		for k, v2 in pairs(valuesByKey) do
			if not k.Parent then
				valuesByKey[k] = nil
				v2:Destroy()
			end
		end
		total += 1 / 30
		if total >= 0.2 then
			total = 0
			syncPlayerGroups()
		end

		total2 += 1 / 30
		if total2 < 0.2 then return end
		total2 = 0
		for k in pairs(object) do
			if not (k.Parent and isStageSound(k)) then -- inferred equivalent call
				object[k] = nil
				if k.Parent and k.SoundGroup and object2[k.SoundGroup] then k.SoundGroup = nil end
			end
		end
	end)
end

return StageGate