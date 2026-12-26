local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))

local VB_PlayerMix = require(ReplicatedStorage:WaitForChild("VB_PlayerMix"))

local SaxFx = {}

local function read(instance, key) -- 3 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute("VB_Sax" .. key)
	if attribute == nil then return VB_Piano.FX_DEFAULTS[key] end
	return attribute
end

local valuesByKey = {}
local v = {}

local function sync(parent, instance)
	local fxState = VB_Piano.fxState(function(p)
		return read(instance, p) -- inferred equivalent call
	end)
	local fxEffects = VB_Piano.fxEffects({}, fxState)
	for _, soundEffect in ipairs(parent:GetChildren()) do
		if soundEffect:IsA("SoundEffect") and soundEffect.Name ~= "Limiter" and not fxEffects[soundEffect.Name] then
			soundEffect:Destroy()
		end
	end
	for childName, fxEffect in pairs(fxEffects) do
		local v2 = parent:FindFirstChild(childName)
		if not v2 then
			local success, result = pcall(Instance.new, childName .. "SoundEffect")
			if success then
				v2 = result
				v2.Name = childName
				v2.Parent = parent
			end
		end
		if v2 then
			for k, v3 in pairs(fxEffect.props) do
				local v4 = k
				local v5 = v3
				pcall(function() v2[v4] = v5 end)
			end
			v2.Priority = fxEffect.prio
		end
	end
end

function SaxFx.group(player)
	local v2 = valuesByKey[player]
	if v2 and v2.Parent then return v2 end
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = "VB_SaxFx_" .. player.UserId
	soundGroup.Volume = VB_PlayerMix.get(player.UserId)
	local limiter = Instance.new("CompressorSoundEffect")
	limiter.Name = "Limiter"
	limiter.Threshold = -6
	limiter.Ratio = 20
	limiter.Attack = 0.01
	limiter.Release = 0.12
	limiter.GainMakeup = 0
	limiter.Priority = 1
	limiter.Parent = soundGroup
	soundGroup.Parent = SoundService
	valuesByKey[player] = soundGroup
	sync(soundGroup, player)
	if not v[player] then
		v[player] = player.AttributeChanged:Connect(function(attribute)
			if attribute:sub(1, 8) == "VB_SaxFx" and valuesByKey[player] and valuesByKey[player].Parent then
				sync(valuesByKey[player], player)
			end
		end)
	end
	return soundGroup
end

VB_PlayerMix.changed:Connect(function(userId, volume)
	for k, v2 in pairs(valuesByKey) do
		if k.UserId == userId and v2.Parent then v2.Volume = volume end
	end
end)

function SaxFx.forget(key)
	if v[key] then
		v[key]:Disconnect()
		v[key] = nil
	end
	if valuesByKey[key] then
		valuesByKey[key]:Destroy()
		valuesByKey[key] = nil
	end
end

function SaxFx.count(instance)
	local fxState = VB_Piano.fxState(function(p)
		return read(instance, p) -- inferred equivalent call
	end)
	local count = 0
	for _, v2 in ipairs(VB_Piano.FX) do
		if not v2.always and fxState[v2.id].on then count += 1 end
	end
	if fxState.Eq.Bass ~= 0.5 or fxState.Eq.Mid ~= 0.5 or fxState.Eq.Treble ~= 0.5 then
		count += 1
	end
	return count
end

local v2 = {}
local v3 = {}
function SaxFx.read(p)
	return read(Players.LocalPlayer, p) -- inferred equivalent call
end
function SaxFx.write(key, p, value)
	Players.LocalPlayer:SetAttribute("VB_Sax" .. key, p)
	v3[key] = p
	local v4 = v2[key] or 0
	if os.clock() < v4 then return end
	v2[key] = os.clock() + 0.08
	value("fx", key, p)
	task.delay(0.09, function()
		if v3[key] ~= nil then
			value("fx", key, v3[key])
			v3[key] = nil
		end
	end)
end

return SaxFx