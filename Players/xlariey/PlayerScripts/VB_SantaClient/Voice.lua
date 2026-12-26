local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local v = {
	hoho = 89326539871483,
	welcome = 134658242957186,
	gift = 89270662633676,
	tomorrow = 84126412476047,
	day7 = 80376754028415,
	play = 128989197260741,
	laugh = 124077991285948,
}
local v2 = { open = 71870303913491, coins = 81967343896779 }

local _ = { VOLUME = 0.7, FX_VOLUME = 0.35, HEAR = 60, GREET = 20, LEAVE = 45, AGAIN = 120, LAUGH_EVERY = 70 }
local Voice = {}
local v3, lastInstance
local function sound(p, volume, parent)
	local sound2 = Instance.new("Sound")
	local soundId = "rbxassetid://" .. p
	local VB_AmbienceGroup = SoundService:FindFirstChild("VB_AmbienceGroup")
	sound2.SoundId = soundId
	sound2.Volume = volume
	sound2.SoundGroup = VB_AmbienceGroup
	sound2.RollOffMode = Enum.RollOffMode.InverseTapered
	sound2.RollOffMinDistance = 14
	sound2.RollOffMaxDistance = 60
	sound2.Parent = parent
	sound2.Ended:Once(function() sound2:Destroy() end)
	task.delay(10, sound2.Destroy, sound2)
	sound2:Play()
	return sound2
end
local function distance() -- 2 equivalent calls inferred from this helper
	local humanoidRootPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	return lastInstance
		and lastInstance.Parent
		and humanoidRootPart
		and (humanoidRootPart.Position - lastInstance:GetPivot().Position).Magnitude
		or math.huge
end
local function holding(): boolean -- 2 equivalent calls inferred from this helper
	return LocalPlayer.Character ~= nil and LocalPlayer.Character:FindFirstChildOfClass("Tool") ~= nil
end
function Voice.say(key, value)
	task.delay(value or 0, function()
		local head = lastInstance and lastInstance:FindFirstChild("Head")
		if not head then return end
		if v3 then v3:Destroy() end
		v3 = sound(v[key], 0.7, head)
	end)
end
function Voice.fx(key)
	sound(v2[key], 0.35, SoundService)
end
local function talking() -- 2 equivalent calls inferred from this helper
	return v3 ~= nil and v3.Parent ~= nil and v3.IsPlaying
end

function Voice.watch(instance)
	lastInstance = instance
	local lastTime = -math.huge
	local v4 = false
	local flag = false
	local lastTime2 = 0
	local humanoid = instance:WaitForChild("Humanoid", 10)
	local animator = humanoid and humanoid:WaitForChild("Animator", 10)
	if not animator then return end
	animator.AnimationPlayed:Connect(function(animationTrack)
		if not (animationTrack.Animation and animationTrack.Animation.AnimationId:find("507770818", 1, true)) then
			return
		end

		if distance() > 45 or talking() or holding() or os.clock() - lastTime2 < 70 then -- inferred equivalent call
			return
		end
		lastTime2 = os.clock()
		Voice.say("laugh")
	end)
	while lastInstance == instance and instance.Parent do
		local v5 = distance() -- inferred equivalent call
		if v5 < 20 and not flag then
			flag = true
			if os.clock() - lastTime > 120 and not talking() then -- inferred equivalent call
				lastTime = os.clock()
				lastTime2 = os.clock()
				Voice.say(holding() and "play" or not v4 and "welcome" or "hoho") -- inferred equivalent call
				v4 = true
			end
		elseif v5 > 45 then
			flag = false
		end
		task.wait(0.5)
	end
end
return Voice