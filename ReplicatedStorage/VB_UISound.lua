local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v = {
	click = { 97292590629934, 0.25, 0.07 }, primary = { 120536937022529, 0.3, 0.07 }, hover = {
		109785019909179,
		0.04,
		0.08,
	}, tab = { 106286489501076, 0.25, 0.07 },
	open = { 114980813645719, 0.25, 0.1 }, close = { 92195929911752, 0.22, 0.1 }, on = { 78040258218768, 0.2, 0.07 }, off = {
		113779159267762,
		0.2,
		0.07,
	},
	slider = { 113164641346820, 0.07, 0.05 }, success = { 71003618074189, 0.3, 0.3 }, error = {
		116330712861606,
		0.3,
		0.3,
	}, notice = { 98509946716032, 0.25, 0.3 },
	buy = { 76005883198396, 0.45, 0.3 }, coin = { 133698501791304, 0.25, 0.15 }, equip = { 125852748980303, 0.35, 0.2 }, reward = {
		114830500830708,
		0.35,
		0.3,
	},
}
local VBUISound = {}
local v2 = {}
local nows = {}
local VB_UIFeedback = Instance.new("Folder")
VB_UIFeedback.Name = "VB_UIFeedback"
VB_UIFeedback.Parent = game:GetService("SoundService")
for k, v3 in v do
	local sound = Instance.new("Sound")
	local soundId = "rbxassetid://" .. string.format("%d", v3[1])
	local volume = v3[2]
	sound.Name = k
	sound.SoundId = soundId
	sound.Volume = volume
	sound.Parent = VB_UIFeedback
	v2[k] = sound
end
task.spawn(function()
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ VB_UIFeedback }) end)
end)

function VBUISound.play(key)
	local v3 = v2[key]
	local localPlayer = Players.LocalPlayer
	if
		not v3
		or ReplicatedStorage:GetAttribute("VB_UISoundEnabled") == false
		or localPlayer
		and (
			localPlayer:GetAttribute("VB_UISoundOff") == true
			or localPlayer:GetAttribute("VB_UISoundEnabled") == false
		)
	then
		return
	end
	local now = os.clock()
	if now - (nows[key] or -1) < v[key][3] then return end
	nows[key] = now
	v3.TimePosition = 0
	v3:Play()
end
return VBUISound