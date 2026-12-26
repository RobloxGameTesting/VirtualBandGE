local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = require(script.Parent.State)
local VB_Chords = require(ReplicatedStorage:WaitForChild("VB_Chords"))

local StrumData = {}

local result = VB_Chords.defaultConfig()
local v = {}

function StrumData.get()
	return result
end

function StrumData.adopt(p)
	local v2 = VB_Chords.sanitizeConfig(p)
	for k in pairs(result) do
		result[k] = nil
	end
	for k, v3 in pairs(v2) do
		result[k] = v3
	end
	for _, callback in ipairs(v) do
		local success, result2 = pcall(callback, result)
		if not success then warn("[VB] strum listener failed: " .. tostring(result2)) end
	end
end

function StrumData.onAdopted(p)
	v[#v + 1] = p
end

function StrumData.save()
	State.changed()
end

return StrumData