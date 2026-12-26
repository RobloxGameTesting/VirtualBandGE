local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")

local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local userFlag = flagUtil.getUserFlag("UserFixCameraFPError")

local class = {}

class.__index = class

local cframe = CFrame.new()

local function cframeToAxis(cframe2: CFrame) -- 1 equivalent call inferred from this helper
	local axis, angle = cframe2:ToAxisAngle()
	return axis * angle
end

local function axisToCFrame(vector3: Vector3) -- 1 equivalent call inferred from this helper
	local magnitude = vector3.Magnitude
	if magnitude > 0.00001 then
		return CFrame.fromAxisAngle(vector3, magnitude)
	end
	return cframe
end

local function extractRotation(lastCFrame: CFrame): CFrame -- 2 equivalent calls inferred from this helper
	local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = lastCFrame:GetComponents()
	return CFrame.new(0, 0, 0, r00, r01, r02, r10, r11, r12, r20, r21, r22)
end

function class.new()
	return setmetatable(
		{ lastCFrame = nil },
		class
	)
end

function class:Step(p: number, lastCFrame: CFrame)
	local lastCFrame2 = self.lastCFrame or lastCFrame
	self.lastCFrame = lastCFrame

	local position = lastCFrame.Position
	local rotation = extractRotation(lastCFrame) -- inferred equivalent call

	local position2 = lastCFrame2.Position
	local rotation2 = extractRotation(lastCFrame2) -- inferred equivalent call

	local posVelocity = (position - position2) / p
	local rotVelocity = cframeToAxis(rotation * rotation2:inverse()) / p -- inferred equivalent call

	local function extrapolate(p2)
		local v = posVelocity * p2 + position
		local v2 = axisToCFrame(rotVelocity * p2) * rotation -- inferred equivalent call
		return v2 + v
	end

	return {
		extrapolate = extrapolate,
		posVelocity = posVelocity,
		rotVelocity = rotVelocity,
	}
end

function class:Reset()
	self.lastCFrame = nil
end

local BaseOcclusion = require(script.Parent:WaitForChild("BaseOcclusion"))
local Poppercam = setmetatable({}, BaseOcclusion)
Poppercam.__index = Poppercam

function Poppercam.new()
	local self = setmetatable(BaseOcclusion.new(), Poppercam)
	self.focusExtrapolator = class.new()
	return self
end

function Poppercam.GetOcclusionMode(_)
	return Enum.DevCameraOcclusionMode.Zoom
end

function Poppercam:Enable(_)
	self.focusExtrapolator:Reset()
end

function Poppercam:Update(p, p2, p3)
	local v
	if userFlag then
		local cframe2 = CFrame.lookAlong(p3.Position, -p2.LookVector)
		v = cframe2 * CFrame.new(0, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1)
	else
		local cframe2 = CFrame.new(p3.Position, p2.Position)
		v = cframe2 * CFrame.new(0, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1)
	end

	local v2 = self.focusExtrapolator:Step(p, v)
	local z = ZoomController.Update(p, v, v2)
	return v * CFrame.new(0, 0, z), p3
end

function Poppercam.CharacterAdded(_, _, _) end

function Poppercam.CharacterRemoving(_, _, _) end

function Poppercam.OnCameraSubjectChanged(_, _) end

return Poppercam