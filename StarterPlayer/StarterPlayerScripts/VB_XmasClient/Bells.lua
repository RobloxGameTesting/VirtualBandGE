local SoundService = game:GetService("SoundService")
local Bells = {}
local function make(parent, soundId, volume, rollOffMaxDistance) -- 2 equivalent calls inferred from this helper
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume
	local inverseTapered = Enum.RollOffMode.InverseTapered
	local rollOffMinDistance = rollOffMaxDistance / 7
	sound.RollOffMode = inverseTapered
	sound.RollOffMinDistance = rollOffMinDistance
	sound.RollOffMaxDistance = rollOffMaxDistance
	sound.SoundGroup = SoundService:FindFirstChild("VB_AmbienceGroup")
	sound.Parent = parent
	return sound
end
function Bells.loop(parent, soundId, volume, rollOffMaxDistance)
	local sound = make(parent, soundId, volume, rollOffMaxDistance) -- inferred equivalent call
	sound.Looped = true
	sound:Play()
	return sound
end
function Bells.play(parent, soundId, volume, rollOffMaxDistance)
	local sound = make(parent, soundId, volume, rollOffMaxDistance) -- inferred equivalent call
	sound:Play()
	sound.Ended:Once(function() sound:Destroy() end)
	return sound
end
return Bells