local clamped = 0

local cframe = CFrame.fromOrientation(math.rad(-15), 0, 0)

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")

local userFlag = flagUtil.getUserFlag("UserFixCameraFPError")

local Players = game:GetService("Players")

local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))

local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local ClassicCamera = setmetatable({}, BaseCamera)
ClassicCamera.__index = ClassicCamera

function ClassicCamera.new()
	local self = setmetatable(BaseCamera.new(), ClassicCamera)

	self.isFollowCamera = false
	self.isCameraToggle = false
	self.lastUpdate = tick()
	self.cameraToggleSpring = CameraUtils.Spring.new(5, 0)

	return self
end

function ClassicCamera:GetCameraToggleOffset(p: number): Vector3
	if self.isCameraToggle then
		local currentSubjectDistance = self.currentSubjectDistance

		if CameraInput.getTogglePan() then
			self.cameraToggleSpring.goal = math.clamp(
				CameraUtils.map(currentSubjectDistance, 0.5, self.FIRST_PERSON_DISTANCE_THRESHOLD, 0, 1),
				0,
				1
			)
		else
			self.cameraToggleSpring.goal = 0
		end

		local v = math.clamp(CameraUtils.map(currentSubjectDistance, 0.5, 64, 0, 1), 0, 1) + 1
		return Vector3.new(0, self.cameraToggleSpring:step(p) * v, 0)
	end

	return Vector3.new()
end

function ClassicCamera:SetCameraMovementMode(cameraMovementMode)
	BaseCamera.SetCameraMovementMode(self, cameraMovementMode)

	self.isFollowCamera = cameraMovementMode == Enum.ComputerCameraMovementMode.Follow
	self.isCameraToggle = cameraMovementMode == Enum.ComputerCameraMovementMode.CameraToggle
end

function ClassicCamera:Update(p)
	local now = tick()

	local currentCamera = workspace.CurrentCamera
	local lastCameraTransform = currentCamera.CFrame
	local lastCameraFocus = currentCamera.Focus

	local lookVector
	if self.resetCameraAngle then
		local humanoidRootPart = self:GetHumanoidRootPart()
		if humanoidRootPart then
			lookVector = (humanoidRootPart.CFrame * cframe).lookVector
		else
			lookVector = cframe.lookVector
		end
		self.resetCameraAngle = false
	end

	local localPlayer = Players.LocalPlayer
	local humanoid = self:GetHumanoid()
	local cameraSubject = currentCamera.CameraSubject
	local isVehicleSeat = cameraSubject and cameraSubject:IsA("VehicleSeat")
	local isSkateboardPlatform = cameraSubject and cameraSubject:IsA("SkateboardPlatform")
	local isClimbing = humanoid and humanoid:GetState() == Enum.HumanoidStateType.Climbing

	if self.lastUpdate == nil or p > 1 then
		self.lastCameraTransform = nil
	end

	local rotation = CameraInput.getRotation(p)

	self:StepZoom(p)

	local cameraHeight = self:GetCameraHeight()

	if rotation ~= Vector2.new() then
		clamped = 0
		self.lastUserPanCamera = tick()
	end

	local v = now - self.lastUserPanCamera < 2
	local subjectPosition = self:GetSubjectPosition()

	if subjectPosition and localPlayer and currentCamera then
		local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
		if cameraToSubjectDistance < 0.5 then
			cameraToSubjectDistance = 0.5
		end

		if self:GetIsMouseLocked() and not self:IsInFirstPerson() then
			local newLookCFrameFromArg = self:CalculateNewLookCFrameFromArg(lookVector, rotation)

			local mouseLockOffset = self:GetMouseLockOffset()

			if humanoid then
				mouseLockOffset += humanoid.CameraOffset
			end
			local v2 = mouseLockOffset.X * newLookCFrameFromArg.RightVector
				+ mouseLockOffset.Y * newLookCFrameFromArg.UpVector
				+ mouseLockOffset.Z * newLookCFrameFromArg.LookVector

			if CameraUtils.IsFiniteVector3(v2) then
				subjectPosition += v2
			end
		elseif rotation == Vector2.new() and self.lastCameraTransform then
			local isInFirstPerson = self:IsInFirstPerson()

			if
				(isVehicleSeat or isSkateboardPlatform or self.isFollowCamera and isClimbing)
				and self.lastUpdate
				and humanoid
				and humanoid.Torso
			then
				if isInFirstPerson then
					if
						self.lastSubjectCFrame
						and (isVehicleSeat or isSkateboardPlatform)
						and cameraSubject:IsA("BasePart")
					then
						local x = -CameraUtils.GetAngleBetweenXZVectors(
							self.lastSubjectCFrame.lookVector,
							cameraSubject.CFrame.lookVector
						)
						if CameraUtils.IsFinite(x) then
							rotation += Vector2.new(x, 0)
						end
						clamped = 0
					end
				elseif not v then
					local lookVector2 = humanoid.Torso.CFrame.lookVector
					clamped = math.clamp(clamped + math.rad(220) * p, 0, math.rad(250))

					local clamped2 = math.clamp(clamped * p, 0, 1)
					if self:IsInFirstPerson() and not (self.isFollowCamera and self.isClimbing) then
						clamped2 = 1
					end

					local angleBetweenXZVectors = CameraUtils.GetAngleBetweenXZVectors(
						lookVector2,
						self:GetCameraLookVector()
					)
					if CameraUtils.IsFinite(angleBetweenXZVectors) and math.abs(angleBetweenXZVectors) > 0.0001 then
						rotation += Vector2.new(angleBetweenXZVectors * clamped2, 0)
					end
				end
			elseif self.isFollowCamera and not (isInFirstPerson or v) then
				local v2 = -(self.lastCameraTransform.Position - subjectPosition)

				local angleBetweenXZVectors = CameraUtils.GetAngleBetweenXZVectors(v2, self:GetCameraLookVector())

				if
					CameraUtils.IsFinite(angleBetweenXZVectors)
					and math.abs(angleBetweenXZVectors) > 0.0001
					and math.abs(angleBetweenXZVectors) > 0.4 * p
				then
					rotation += Vector2.new(angleBetweenXZVectors, 0)
				end
			end
		end

		if self.isFollowCamera then
			local newLookVectorFromArg = self:CalculateNewLookVectorFromArg(lookVector, rotation)

			lastCameraFocus = CFrame.new(subjectPosition)

			if userFlag then
				lastCameraTransform = CFrame.lookAlong(
					lastCameraFocus.Position - cameraToSubjectDistance * newLookVectorFromArg,
					newLookVectorFromArg
				)
			else
				local cframe2 = CFrame.new(
					lastCameraFocus.Position - cameraToSubjectDistance * newLookVectorFromArg,
					lastCameraFocus.Position
				)
				lastCameraTransform = cframe2 + Vector3.new(0, cameraHeight, 0)
			end
		else
			lastCameraFocus = CFrame.new(subjectPosition)

			local position = lastCameraFocus.Position
			local newLookVectorFromArg = self:CalculateNewLookVectorFromArg(lookVector, rotation)

			if userFlag then
				lastCameraTransform = CFrame.lookAlong(
					position - cameraToSubjectDistance * newLookVectorFromArg,
					newLookVectorFromArg
				)
			else
				lastCameraTransform = CFrame.new(position - cameraToSubjectDistance * newLookVectorFromArg, position)
			end
		end

		local cameraToggleOffset = self:GetCameraToggleOffset(p)
		lastCameraFocus += cameraToggleOffset
		lastCameraTransform += cameraToggleOffset

		self.lastCameraTransform = lastCameraTransform
		self.lastCameraFocus = lastCameraFocus
		if (isVehicleSeat or isSkateboardPlatform) and cameraSubject:IsA("BasePart") then
			self.lastSubjectCFrame = cameraSubject.CFrame
		else
			self.lastSubjectCFrame = nil
		end
	end

	self.lastUpdate = now
	return lastCameraTransform, lastCameraFocus
end

return ClassicCamera