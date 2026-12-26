local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))

local Sound = {}
local v = {}

function Sound.play(p, value, value2, pan, p2)
	if VB_SheetsBus.drumPreviewSound then
		return VB_SheetsBus.drumPreviewSound(p, value, value2, pan, p2)
	end
	local sound, v2, _, v3 = VB_DrumKits.sound(p)
	if not sound then return end
	local sound2 = Instance.new("Sound")
	sound2.SoundId = "rbxassetid://" .. sound
	sound2.Volume = math.clamp(VB_Drums.VOLUME * v2.volume * v3 * (value or 100) / 100, 0, 10)
	sound2.PlaybackSpeed = 2 ^ ((value2 or 0) / 12)
	sound2.Parent = SoundService
	sound2:Play()
	v[#v + 1] = sound2
	if #v > 16 then table.remove(v, 1):Destroy() end
	task.delay(v2.max or 3, function()
		local index = table.find(v, sound2)
		if index then table.remove(v, index) end
		sound2:Destroy()
	end)
end
function Sound.kit(p)
	return VB_SheetsBus.drumSoundKit and VB_SheetsBus.drumSoundKit(p) or VB_Drums.KIT_ORDER[1]
end
function Sound.ref(p)
	return VB_DrumKits.slotSound(p, table.find(VB_Drums.KIT_ORDER, Sound.kit()))
end
function Sound.slot(node, p)
	local c = node.c
	Sound.play(Sound.ref(node), c.vol * p.mix.vol / 100, c.pit, c.pan, node.pad:find("HiHat") and "u" .. c.u or nil)
end
function Sound.stop()
	for _, v2 in ipairs(v) do
		v2:Destroy()
	end
	table.clear(v)
	if VB_SheetsBus.drumPreviewStop then VB_SheetsBus.drumPreviewStop() end
end
local soundSet = {}
function Sound.warm(p)
	local v2 = {}
	for _, v3 in ipairs(VB_DrumKits.slots(p)) do
		local sound = VB_DrumKits.sound(Sound.ref(v3))
		if sound and not soundSet[sound] then
			soundSet[sound] = true
			local sound2 = Instance.new("Sound")
			sound2.SoundId = "rbxassetid://" .. sound
			v2[#v2 + 1] = sound2
		end
	end
	if #v2 > 0 then
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, v2)
			for _, v3 in ipairs(v2) do
				v3:Destroy()
			end
		end)
	end
end

return Sound