local CameraInput = require(script.Parent:WaitForChild("CameraInput"))

local Players = game:GetService("Players")

local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local LegacyCamera = setmetatable({}, BaseCamera)
LegacyCamera.__index = LegacyCamera

function LegacyCamera.new()
	local self = setmetatable(BaseCamera.new(), LegacyCamera)

	self.cameraType = Enum.CameraType.Fixed
	self.lastUpdate = tick()
	self.lastDistanceToSubject = nil

	return self
end

function LegacyCamera:GetModuleName(): string
	return "LegacyCamera"
end

function LegacyCamera:Update(p: number)
	if not self.cameraType then
		return nil, nil
	end

	local now = tick()
	local v = now - self.lastUpdate
	local currentCamera = workspace.CurrentCamera
	local v2 = currentCamera.CFrame
	local v3 = currentCamera.Focus
	local localPlayer = Players.LocalPlayer
	local rotation = CameraInput.getRotation(p)

	if self.lastUpdate == nil or v > 1 then
		self.lastDistanceToSubject = nil
	end
	local subjectPosition = self:GetSubjectPosition()

	if self.cameraType == Enum.CameraType.Fixed then
		if subjectPosition and localPlayer and currentCamera then
			local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
			local newLookVectorFromArg = self:CalculateNewLookVectorFromArg(nil, rotation)

			v3 = currentCamera.Focus

			v2 = CFrame.new(
				currentCamera.CFrame.Position,
				currentCamera.CFrame.Position + cameraToSubjectDistance * newLookVectorFromArg
			)
		end
	elseif self.cameraType == Enum.CameraType.Attach then
		local subjectCFrame = self:GetSubjectCFrame()
		local eulerAnglesYXZ = currentCamera.CFrame:ToEulerAnglesYXZ()
		local _, ry = subjectCFrame:ToEulerAnglesYXZ()

		local clamped = math.clamp(eulerAnglesYXZ - rotation.Y, math.rad(-80), math.rad(80))

		v3 = CFrame.new(subjectCFrame.Position) * CFrame.fromEulerAnglesYXZ(clamped, ry, 0)
		v2 = v3 * CFrame.new(0, 0, self:StepZoom(p))
	elseif self.cameraType == Enum.CameraType.Watch then
		if subjectPosition and localPlayer and currentCamera then
			local unit

			if subjectPosition == currentCamera.CFrame.Position then
				warn("Camera cannot watch subject in same position as itself")
				return currentCamera.CFrame, currentCamera.Focus
			end

			local humanoid = self:GetHumanoid()
			if humanoid and humanoid.RootPart then
				local v4 = subjectPosition - currentCamera.CFrame.Position
				unit = v4.unit

				if self.lastDistanceToSubject and self.lastDistanceToSubject == self:GetCameraToSubjectDistance() then
					local magnitude = v4.magnitude
					self:SetCameraToSubjectDistance(magnitude)
				end
			end

			local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
			local newLookVectorFromArg = self:CalculateNewLookVectorFromArg(unit, rotation)

			v3 = CFrame.new(subjectPosition)
			v2 = CFrame.new(subjectPosition - cameraToSubjectDistance * newLookVectorFromArg, subjectPosition)

			self.lastDistanceToSubject = cameraToSubjectDistance
		end
	else
		return currentCamera.CFrame, currentCamera.Focus
	end

	self.lastUpdate = now
	return v2, v3
end

return LegacyCamera