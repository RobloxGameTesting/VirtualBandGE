local VBLayout = {}

local v = {}
local v2 = {}
local v3 = {}

local function biggest(items) -- 3 equivalent calls inferred from this helper
	local v4 = 0
	for _, item in pairs(items) do
		if v4 < item then v4 = item end
	end
	return v4
end

local function fire()
	for _, callback in pairs(v3) do
		local success, result = pcall(callback)
		if not success then warn("[VB] Layout listener failed: " .. tostring(result)) end
	end
end

local function set(value, key, value2) -- 3 equivalent calls inferred from this helper
	value2 = math.max(0, math.floor((tonumber(value2) or 0) + 0.5))
	if (value[key] or 0) == value2 then return end
	value[key] = value2 > 0 and value2 or nil
	fire()
end

function VBLayout.setTopReserve(value, value2)
	set(v, value, value2) -- inferred equivalent call
end
function VBLayout.topReserve()
	return biggest(v) -- inferred equivalent call
end
function VBLayout.setToolExtra(value, value2)
	set(v2, value, value2) -- inferred equivalent call
end
function VBLayout.toolExtra()
	return biggest(v2) -- inferred equivalent call
end

local v4 = {}
function VBLayout.setCover(cover)
	set(v4, "notes", cover) -- inferred equivalent call
end
function VBLayout.cover()
	return biggest(v4) -- inferred equivalent call
end

function VBLayout.onChange(p)
	local v5 = {}
	v3[v5] = p
	return function() v3[v5] = nil end
end

return VBLayout