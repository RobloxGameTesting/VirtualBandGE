local VBPlayerMix = {}

local v = {}

local localPlayer = game:GetService("Players").LocalPlayer
local userId = localPlayer and localPlayer.UserId
local lastValue = 1
local lastValue2 = 1
local bindableEvent = Instance.new("BindableEvent")
VBPlayerMix.changed = bindableEvent.Event

function VBPlayerMix.get(value)
	if typeof(value) ~= "number" then return 1 end
	return (v[value] or 1) * VBPlayerMix.level(value)
end
function VBPlayerMix.level(value)
	return value == userId and lastValue or lastValue2
end
function VBPlayerMix.setLevels(p, p2)
	if p == lastValue and p2 == lastValue2 then return end
	lastValue = p
	lastValue2 = p2
	for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
		bindableEvent:Fire(player.UserId, VBPlayerMix.get(player.UserId))
	end
end

function VBPlayerMix.set(value, value2)
	if typeof(value) ~= "number" then return end
	value2 = math.clamp(tonumber(value2) or 1, 0, 2)
	if (v[value] or 1) == value2 then return end
	v[value] = value2
	bindableEvent:Fire(value, VBPlayerMix.get(value))
end

return VBPlayerMix