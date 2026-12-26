local CameraUtils = require(script.Parent.Parent.CameraUtils)
local VehicleCameraConfig = require(script.Parent.VehicleCameraConfig)

local map = CameraUtils.map
local mapClamp = CameraUtils.mapClamp
local sanitizeAngle = CameraUtils.sanitizeAngle

local function getYaw(cframe) -- 3 equivalent calls inferred from this helper
	local _, v = cframe:toEulerAnglesYXZ()
	return sanitizeAngle(v)
end

local function getPitch(cframe) -- 3 equivalent calls inferred from this helper
	local eulerAnglesYXZ = cframe:toEulerAnglesYXZ()
	return sanitizeAngle(eulerAnglesYXZ)
end

local function stepSpringAxis(value, p, p2, p3, p4) -- 2 equivalent calls inferred from this helper
	local v = sanitizeAngle(p3 - p2)
	local v2 = math.exp(-p * value)

	local v3 = sanitizeAngle((v * (1 + p * value) + p4 * value) * v2 + p2)
	return v3, (p4 * (1 - p * value) - v * (p * p * value)) * v2
end

local class = {}

class.__index = class

function class.new(fRising, fFalling, props)
	return setmetatable({
		fRising = fRising,
		fFalling = fFalling,
		g = props,
		p = props,
		v = props * 0,
	}, class)
end

function class:step(dt)
	local fRising = self.fRising
	local fFalling = self.fFalling
	local g = self.g
	local p = self.p
	local v = self.v

	local v2 = 2 * math.pi * (v > 0 and fRising or fFalling)

	local v3 = p - g
	local v4 = math.exp(-v2 * dt)

	local v5 = (v3 * (1 + v2 * dt) + v * dt) * v4 + g
	local v6 = (v * (1 - v2 * dt) - v3 * (v2 * v2 * dt)) * v4

	self.p = v5
	self.v = v6

	return v5
end

local class2 = {}

class2.__index = class2

function class2.new(cframe)
	assert(typeof(cframe) == "CFrame")

	return setmetatable({
		yawG = getYaw(cframe), -- inferred equivalent call
		yawP = getYaw(cframe), -- inferred equivalent call
		yawV = 0,

		pitchG = getPitch(cframe), -- inferred equivalent call
		pitchP = getPitch(cframe), -- inferred equivalent call
		pitchV = 0,

		fSpringYaw = class.new(
			VehicleCameraConfig.yawReponseDampingRising,
			VehicleCameraConfig.yawResponseDampingFalling,
			0
		),
		fSpringPitch = class.new(
			VehicleCameraConfig.pitchReponseDampingRising,
			VehicleCameraConfig.pitchResponseDampingFalling,
			0
		),
	}, class2)
end

function class2:setGoal(goal)
	assert(typeof(goal) == "CFrame")

	self.yawG = getYaw(goal) -- inferred equivalent call
	self.pitchG = getPitch(goal) -- inferred equivalent call
end

function class2:getCFrame(): CFrame
	return CFrame.fromEulerAnglesYXZ(self.pitchP, self.yawP, 0)
end

function class2:step(value, value2, value3, value4)
	assert(typeof(value) == "number")
	assert(typeof(value3) == "number")
	assert(typeof(value2) == "number")
	assert(typeof(value4) == "number")

	local fSpringYaw = self.fSpringYaw
	local fSpringPitch = self.fSpringPitch

	fSpringYaw.g = mapClamp(
		map(value4, 0, 1, value3, 0),
		math.rad(VehicleCameraConfig.cutoffMinAngularVelYaw),
		math.rad(VehicleCameraConfig.cutoffMaxAngularVelYaw),
		1,
		0
	)

	fSpringPitch.g = mapClamp(
		map(value4, 0, 1, value2, 0),
		math.rad(VehicleCameraConfig.cutoffMinAngularVelPitch),
		math.rad(VehicleCameraConfig.cutoffMaxAngularVelPitch),
		1,
		0
	)

	local v = 2 * math.pi * VehicleCameraConfig.yawStiffness * fSpringYaw:step(value)
	local v2 = 2
		* math.pi
		* VehicleCameraConfig.pitchStiffness
		* fSpringPitch:step(value)
		* map(value4, 0, 1, 1, VehicleCameraConfig.firstPersonResponseMul)
	local v3 = v * map(value4, 0, 1, 1, VehicleCameraConfig.firstPersonResponseMul)

	self.yawP, self.yawV = stepSpringAxis(value, v3, self.yawG, self.yawP, self.yawV) -- inferred equivalent call

	self.pitchP, self.pitchV = stepSpringAxis(value, v2, self.pitchG, self.pitchP, self.pitchV) -- inferred equivalent call

	return self:getCFrame()
end

local VehicleCameraCore = {}

VehicleCameraCore.__index = VehicleCameraCore

function VehicleCameraCore.new(p)
	return setmetatable({
		vrs = class2.new(p),
	}, VehicleCameraCore)
end

function VehicleCameraCore:step(dt, p, p2, p3)
	return self.vrs:step(dt, p, p2, p3)
end

function VehicleCameraCore:setTransform(transform)
	self.vrs:setGoal(transform)
end

return VehicleCameraCore