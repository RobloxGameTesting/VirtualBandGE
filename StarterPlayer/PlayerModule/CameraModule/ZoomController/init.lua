local Popper = require(script:WaitForChild("Popper"))

local clamp = math.clamp
local exp = math.exp
local min = math.min
local max = math.max

local cameraMinZoomDistance, cameraMaxZoomDistance

local localPlayer = game:GetService("Players").LocalPlayer
assert(localPlayer)

local function updateBounds() -- 1 equivalent call inferred from this helper
	cameraMinZoomDistance = localPlayer.CameraMinZoomDistance
	cameraMaxZoomDistance = localPlayer.CameraMaxZoomDistance
end

updateBounds() -- inferred equivalent call

localPlayer:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(updateBounds)
localPlayer:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(updateBounds)

local class = {}

class.__index = class

function class.new(freq: number, goal: number, min2: number, max2: number)
	goal = clamp(goal, min2, max2)
	return setmetatable({
		freq = freq,
		x = goal,
		v = 0,
		minValue = min2,
		maxValue = max2,
		goal = goal,
	}, class)
end

function class:Step(dt: number)
	local v = self.freq * 2 * math.pi
	local x = self.x
	local v2 = self.v
	local minValue = self.minValue
	local maxValue = self.maxValue
	local goal = self.goal

	local v3 = goal - x
	local v4 = v * dt
	local v5 = exp(-v4)

	local v6 = goal + (v2 * dt - v3 * (v4 + 1)) * v5
	local v7 = ((v3 * v - v2) * v4 + v2) * v5

	if v6 < minValue then
		v6 = minValue
		v7 = 0
	elseif maxValue < v6 then
		v6 = maxValue
		v7 = 0
	end

	self.x = v6
	self.v = v7

	return v6
end

local v = class.new(4.5, 12.5, 0.5, cameraMaxZoomDistance)

local function stepTargetZoom(goal: number, p: number, cameraMinZoomDistance2: number, cameraMaxZoomDistance2: number) -- 1 equivalent call inferred from this helper
	goal = clamp(goal + p * (goal * 0.0375 + 1), cameraMinZoomDistance2, cameraMaxZoomDistance2)
	if goal < 1 then
		goal = p <= 0 and cameraMinZoomDistance2 or 1
	end
	return goal
end

local v2 = 0

local ZoomController = {}

function ZoomController.Update(p: number, cframe: CFrame, p2)
	local v3 = math.huge

	if v.goal > 1 then
		local v4 = max(
			v.x,
			stepTargetZoom(v.goal, v2, cameraMinZoomDistance, cameraMaxZoomDistance) -- inferred equivalent call
		)

		v3 = Popper(
			cframe * CFrame.new(0, 0, 0.5),
			v4 - 0.5,
			p2
		) + 0.5
	end

	v.minValue = 0.5
	v.maxValue = min(cameraMaxZoomDistance, v3)

	return v:Step(p)
end

function ZoomController.GetZoomRadius()
	return v.x
end

function ZoomController.SetZoomParameters(goal, p)
	v.goal = goal
	v2 = p
end

function ZoomController.ReleaseSpring()
	v.x = v.goal
	v.v = 0
end

return ZoomController