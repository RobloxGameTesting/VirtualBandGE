local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local CameraUtils = {}

local function round(p: number): number -- 1 equivalent call inferred from this helper
	return math.floor(p + 0.5)
end

local class = {}

class.__index = class

function class.new(freq, p)
	return setmetatable({
		freq = freq,
		goal = p,
		pos = p,
		vel = 0,
	}, class)
end

function class:step(dt: number)
	local v = self.freq * 2 * math.pi
	local goal = self.goal
	local pos = self.pos
	local vel = self.vel

	local v2 = pos - goal
	local v3 = math.exp(-v * dt)

	local pos2 = (v2 * (v * dt + 1) + vel * dt) * v3 + goal
	local vel2 = (vel * (1 - v * dt) - v2 * (v * v * dt)) * v3

	self.pos = pos2
	self.vel = vel2

	return pos2
end

CameraUtils.Spring = class

function CameraUtils.map(p: number, p2: number, p3: number, p4: number, p5: number)
	return (p - p2) * (p5 - p4) / (p3 - p2) + p4
end

function CameraUtils.mapClamp(p: number, p2: number, p3: number, p4: number, p5: number): number
	return math.clamp(
		(p - p2) * (p5 - p4) / (p3 - p2) + p4,
		math.min(p4, p5),
		math.max(p4, p5)
	)
end

function CameraUtils.getLooseBoundingSphere(list)
	local positions = table.create(#list)
	for k, item in pairs(list) do
		positions[k] = item.Position
	end

	local v = positions[1]

	local v2 = v
	local v3 = 0

	for _, v4 in ipairs(positions) do
		local magnitude = (v4 - v).Magnitude

		if v3 < magnitude then
			v2 = v4
			v3 = magnitude
		end
	end

	local v4 = v2
	local v5 = 0

	for _, v6 in ipairs(positions) do
		local magnitude = (v6 - v2).Magnitude

		if v5 < magnitude then
			v4 = v6
			v5 = magnitude
		end
	end

	local v6 = (v2 + v4) * 0.5
	local v7 = (v2 - v4).Magnitude * 0.5

	for _, v8 in ipairs(positions) do
		local magnitude = (v8 - v6).Magnitude

		if v7 < magnitude then
			v6 += (magnitude - v7) * 0.5 * (v8 - v6).Unit

			v7 = (magnitude + v7) * 0.5
		end
	end

	return v6, v7
end

function CameraUtils.sanitizeAngle(value: number)
	return (value + math.pi) % (2 * math.pi) - math.pi
end

function CameraUtils.Round(number: number, p: number)
	local v = 10 ^ p
	return math.floor(number * v + 0.5) / v
end

function CameraUtils.IsFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

function CameraUtils.IsFiniteVector3(vector3: Vector3)
	return CameraUtils.IsFinite(vector3.X) and CameraUtils.IsFinite(vector3.Y) and CameraUtils.IsFinite(vector3.Z)
end

function CameraUtils.GetAngleBetweenXZVectors(vector3: Vector3, vector3_2: Vector3): number
	return math.atan2(
		vector3_2.X * vector3.Z - vector3_2.Z * vector3.X,
		vector3_2.X * vector3.X + vector3_2.Z * vector3.Z
	)
end

function CameraUtils.RotateVectorByAngleAndRound(vector3: Vector3, p: number, axis: number)
	if vector3.Magnitude > 0 then
		vector3 = vector3.Unit
		local v = math.atan2(vector3.Z, vector3.X)
		local v2 = round((math.atan2(vector3.Z, vector3.X) + p) / axis) * axis -- inferred equivalent call
		return v2 - v
	end
	return 0
end

local function SCurveTranform(value: number) -- 1 equivalent call inferred from this helper
	value = math.clamp(value, -1, 1)
	if value >= 0 then
		return value * 0.35 / (0.35 - value + 1)
	end
	return -(-value * 0.8 / (value + 0.8 + 1))
end

local function toSCurveSpace(value: number): number -- 1 equivalent call inferred from this helper
	return (math.abs(value) * 2 - 1) * 1.1 - 0.1
end

local function fromSCurveSpace(p: number) -- 1 equivalent call inferred from this helper
	return p / 2 + 0.5
end

function CameraUtils.GamepadLinearToCurve(vector2: Vector2): Vector2
	local function onAxis(value): number -- 2 equivalent calls inferred from this helper
		local v = 1
		if value < 0 then
			v = -1
		end
		local v2 = fromSCurveSpace(SCurveTranform(toSCurveSpace(math.abs(value)))) -- inferred equivalent call
		local v3 = v2 * v
		return math.clamp(v3, -1, 1)
	end
	return Vector2.new(onAxis(vector2.X), onAxis(vector2.Y)) -- inferred equivalent call
end

function CameraUtils.ConvertCameraModeEnumToStandard(value)
	if value == Enum.TouchCameraMovementMode.Default then
		return Enum.ComputerCameraMovementMode.Follow
	end

	if value == Enum.ComputerCameraMovementMode.Default then
		return Enum.ComputerCameraMovementMode.Classic
	end

	if
		value == Enum.TouchCameraMovementMode.Classic
		or value == Enum.DevTouchCameraMovementMode.Classic
		or value == Enum.DevComputerCameraMovementMode.Classic
		or value == Enum.ComputerCameraMovementMode.Classic
	then
		return Enum.ComputerCameraMovementMode.Classic
	end

	if
		value == Enum.TouchCameraMovementMode.Follow
		or value == Enum.DevTouchCameraMovementMode.Follow
		or value == Enum.DevComputerCameraMovementMode.Follow
		or value == Enum.ComputerCameraMovementMode.Follow
	then
		return Enum.ComputerCameraMovementMode.Follow
	end

	if
		value == Enum.TouchCameraMovementMode.Orbital
		or value == Enum.DevTouchCameraMovementMode.Orbital
		or value == Enum.DevComputerCameraMovementMode.Orbital
		or value == Enum.ComputerCameraMovementMode.Orbital
	then
		return Enum.ComputerCameraMovementMode.Orbital
	end

	if
		value == Enum.ComputerCameraMovementMode.CameraToggle
		or value == Enum.DevComputerCameraMovementMode.CameraToggle
	then
		return Enum.ComputerCameraMovementMode.CameraToggle
	end

	if
		value == Enum.DevTouchCameraMovementMode.UserChoice
		or value == Enum.DevComputerCameraMovementMode.UserChoice
	then
		return Enum.DevComputerCameraMovementMode.UserChoice
	end

	return Enum.ComputerCameraMovementMode.Classic
end

local function getMouse() -- 2 equivalent calls inferred from this helper
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		localPlayer = Players.LocalPlayer
	end
	assert(localPlayer)
	return localPlayer:GetMouse()
end

local icon = ""
local v
function CameraUtils.setMouseIconOverride(icon2: string)
	local mouse = getMouse() -- inferred equivalent call
	if mouse.Icon ~= v then
		icon = mouse.Icon
	end

	mouse.Icon = icon2
	v = icon2
end

function CameraUtils.restoreMouseIcon()
	local mouse = getMouse() -- inferred equivalent call
	if mouse.Icon == v then
		mouse.Icon = icon
	end
	v = nil
end

local mouseBehavior2 = Enum.MouseBehavior.Default
local v2
function CameraUtils.setMouseBehaviorOverride(mouseBehavior)
	if UserInputService.MouseBehavior ~= v2 then
		mouseBehavior2 = UserInputService.MouseBehavior
	end

	UserInputService.MouseBehavior = mouseBehavior
	v2 = mouseBehavior
end

function CameraUtils.restoreMouseBehavior()
	if UserInputService.MouseBehavior == v2 then
		UserInputService.MouseBehavior = mouseBehavior2
	end
	v2 = nil
end

local rotationType2 = Enum.RotationType.MovementRelative
local v3
function CameraUtils.setRotationTypeOverride(rotationType)
	if UserGameSettings.RotationType ~= v3 then
		rotationType2 = UserGameSettings.RotationType
	end

	UserGameSettings.RotationType = rotationType
	v3 = rotationType
end

function CameraUtils.restoreRotationType()
	if UserGameSettings.RotationType == v3 then
		UserGameSettings.RotationType = rotationType2
	end
	v3 = nil
end

return CameraUtils