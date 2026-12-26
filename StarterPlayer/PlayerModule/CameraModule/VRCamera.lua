local Players = game:GetService("Players")
local VRService = game:GetService("VRService")

local VRCameraTeleportDetector = require(script.Parent:WaitForChild("VRCameraTeleportDetector"))
local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")

local userFlag = flagUtil.getUserFlag("UserVRRecenterOnExternalTeleport")
local userFlag2 = flagUtil.getUserFlag("UserVRSkipOcclusionInFirstPerson")
local userFlag3 = flagUtil.getUserFlag("UserFixVRImmersionAutoRotate")

local VRBaseCamera = require(script.Parent:WaitForChild("VRBaseCamera"))
local VRCamera = setmetatable({}, VRBaseCamera)
VRCamera.__index = VRCamera

function VRCamera.new()
	local self = setmetatable(VRBaseCamera.new(), VRCamera)

	self.lastUpdate = tick()
	self.focusOffset = CFrame.new()
	self:Reset()

	self.controlModule = require(script.Parent.Parent:WaitForChild("ControlModule"))
	self.savedAutoRotate = true
	self.autoRotateOverridden = false

	return self
end

function VRCamera:Reset()
	self.needsReset = true
	self.needsBlackout = true
	self.motionDetTime = 0
	self.blackOutTimer = 0
	self.lastCameraResetPosition = nil
	VRBaseCamera.Reset(self)
end

function VRCamera:Update(value)
	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera.CFrame
	local lastCameraFocus = currentCamera.Focus

	local localPlayer = Players.LocalPlayer

	if self.lastUpdate == nil or value > 1 then
		self.lastCameraTransform = nil
	end

	self:UpdateFadeFromBlack(value)

	local lastSubjectPosition = self.lastSubjectPosition
	local subjectPosition = self:GetSubjectPosition()

	if self.needsBlackout then
		self:StartFadeFromBlack()

		local clamped = math.clamp(value, 0.0001, 0.1)
		self.blackOutTimer += clamped
		if self.blackOutTimer > 0.1 and game:IsLoaded() then
			self.needsBlackout = false
			self.needsReset = true
		end
	end

	if subjectPosition and localPlayer and currentCamera then
		local vrFocus = self:GetVRFocus(subjectPosition, value)

		if userFlag2 then
			self.skipOcclusion = self:IsInFirstPerson()
				and localPlayer.DevCameraOcclusionMode ~= Enum.DevCameraOcclusionMode.Invisicam
		end

		if self:IsInFirstPerson() then
			if VRService.AvatarGestures then
				cframe, lastCameraFocus = self:UpdateImmersionCamera(
					value,
					cframe,
					vrFocus,
					lastSubjectPosition,
					subjectPosition
				)
			else
				cframe, lastCameraFocus = self:UpdateFirstPersonTransform(value, cframe, vrFocus)
			end
		elseif VRService.ThirdPersonFollowCamEnabled then
			cframe, lastCameraFocus = self:UpdateThirdPersonFollowTransform(
				value,
				cframe,
				vrFocus,
				lastSubjectPosition,
				subjectPosition
			)
		else
			cframe, lastCameraFocus = self:UpdateThirdPersonComfortTransform(
				value,
				cframe,
				vrFocus,
				lastSubjectPosition,
				subjectPosition
			)
		end

		self.lastCameraTransform = cframe
		self.lastCameraFocus = lastCameraFocus
	end

	self.lastUpdate = tick()
	return cframe, lastCameraFocus
end

function VRCamera:GetAvatarFeetWorldYValue()
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera.CameraSubject
	if not cameraSubject then
		return nil
	end

	if cameraSubject:IsA("Humanoid") and cameraSubject.RootPart then
		local rootPart = cameraSubject.RootPart
		return rootPart.Position.Y - rootPart.Size.Y / 2 - cameraSubject.HipHeight
	end

	return nil
end

function VRCamera:UpdateFirstPersonTransform(value, cframe, vrFocus)
	if self.needsReset then
		self:StartFadeFromBlack()
		self.needsReset = false
	end

	local position = vrFocus.Position
	local cameraLookVector = self:GetCameraLookVector()
	local unit = Vector3.new(cameraLookVector.X, 0, cameraLookVector.Z).Unit

	local rotation = self:getRotation(value)

	local newLookVectorFromArg = self:CalculateNewLookVectorFromArg(unit, Vector2.new(rotation, 0))
	cframe = CFrame.new(position - 0.5 * newLookVectorFromArg, position)

	return cframe, vrFocus
end

function VRCamera:UpdateImmersionCamera(value, cframe, _, lastSubjectPosition, data)
	local subjectCFrame = self:GetSubjectCFrame()
	local currentCamera = workspace.CurrentCamera

	local character = Players.LocalPlayer.Character
	local humanoid = self:GetHumanoid()
	if not humanoid then
		return currentCamera.CFrame, currentCamera.Focus
	end
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return currentCamera.CFrame, currentCamera.Focus
	end

	local magnitude
	if userFlag then
		if lastSubjectPosition then
			magnitude = Vector3.new(data.X - lastSubjectPosition.X, 0, data.Z - lastSubjectPosition.Z).Magnitude
		else
			magnitude = 0
		end
	end
	self.characterOrientation = humanoidRootPart:FindFirstChild("CharacterAlignOrientation")
	if not self.characterOrientation then
		local rootAttachment = humanoidRootPart:FindFirstChild("RootAttachment")
		if not rootAttachment then
			return
		end
		self.characterOrientation = Instance.new("AlignOrientation")
		self.characterOrientation.Name = "CharacterAlignOrientation"
		self.characterOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		self.characterOrientation.Attachment0 = rootAttachment
		self.characterOrientation.RigidityEnabled = true
		self.characterOrientation.Parent = humanoidRootPart
	end
	if self.characterOrientation.Enabled == false then
		self.characterOrientation.Enabled = true
	end

	if self.needsReset then
		self.needsReset = false

		if userFlag3 then
			self:updateImmersionAutoRotate()
		else
			self.savedAutoRotate = humanoid.AutoRotate
			humanoid.AutoRotate = false
		end

		if userFlag then
			VRService:RecenterUserHeadCFrame()
			self.lastTeleportRecenter = tick()
		end

		self:StartFadeFromBlack()

		cframe = subjectCFrame
	elseif humanoid.Sit then
		cframe = subjectCFrame
	else
		local estimatedVRTorsoFrame = self.controlModule:GetEstimatedVRTorsoFrame()
		self.characterOrientation.CFrame = currentCamera.CFrame * estimatedVRTorsoFrame

		if self.controlModule.inputMoveVector.Magnitude > 0 then
			self.motionDetTime = 0.1
		end

		if self.controlModule.inputMoveVector.Magnitude > 0 or self.motionDetTime > 0 then
			self.motionDetTime -= value

			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local v = userCFrame.Rotation + userCFrame.Position * currentCamera.HeadScale

			local humanoidRootPart2 = character.HumanoidRootPart
			local y = -0.7 * humanoidRootPart2.Size.Y / 2
			local v2 = currentCamera.CFrame * v * CFrame.new(0, y, 0)
			local lookVector = humanoidRootPart2.CFrame.LookVector
			local v3 = v2 - Vector3.new(lookVector.X, 0, lookVector.Z).Unit * humanoidRootPart2.Size.Y * 0.125

			local v4 = data - v3.Position + currentCamera.CFrame.Position

			v4 = Vector3.new(v4.X, data.Y, v4.Z)

			cframe = currentCamera.CFrame.Rotation + v4
		elseif userFlag and VRCameraTeleportDetector.shouldRecenter(
			self.prevSubjStep,
			magnitude,
			self.lastTeleportRecenter,
			tick()
		) then
			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local v = userCFrame.Rotation + userCFrame.Position * currentCamera.HeadScale

			local humanoidRootPart2 = character.HumanoidRootPart
			local y = -0.7 * humanoidRootPart2.Size.Y / 2
			local v2 = currentCamera.CFrame * v * CFrame.new(0, y, 0)
			local lookVector = humanoidRootPart2.CFrame.LookVector
			local v3 = v2 - Vector3.new(lookVector.X, 0, lookVector.Z).Unit * humanoidRootPart2.Size.Y * 0.125

			local v4 = data - v3.Position + currentCamera.CFrame.Position
			v4 = Vector3.new(v4.X, data.Y, v4.Z)
			cframe = currentCamera.CFrame.Rotation + v4

			VRService:RecenterUserHeadCFrame()
			self:StartFadeFromBlack()
			self.lastTeleportRecenter = tick()
		else
			local rotation = currentCamera.CFrame.Rotation
			cframe = rotation + Vector3.new(currentCamera.CFrame.Position.X, data.Y, currentCamera.CFrame.Position.Z)
		end

		local rotation = self:getRotation(value)
		if math.abs(rotation) > 0 then
			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local cframe2 = userCFrame.Rotation + userCFrame.Position * currentCamera.HeadScale
			local v = cframe * cframe2

			local cframe3 = CFrame.new(v.Position)
			cframe = cframe3 * CFrame.Angles(0, -math.rad(rotation * 90), 0) * v.Rotation * cframe2:Inverse()
		end
	end

	if userFlag then
		self.prevSubjStep = magnitude
	end

	return cframe, cframe * CFrame.new(0, 0, -0.5)
end

function VRCamera:UpdateThirdPersonComfortTransform(
	value,
	cframe,
	cframe2,
	lastSubjectPosition,
	lastCameraResetPosition
)
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
	if cameraToSubjectDistance < 0.5 then
		cameraToSubjectDistance = 0.5
	end

	if lastSubjectPosition ~= nil and self.lastCameraFocus ~= nil then
		local v = lastSubjectPosition - lastCameraResetPosition
		local inputMoveVector = self.controlModule.inputMoveVector

		local v2 = v.magnitude > 0.01 or inputMoveVector.magnitude > 0.01
		if v2 then
			self.motionDetTime = 0.1
		end

		self.motionDetTime -= value
		if self.motionDetTime > 0 then
			v2 = true
		end

		if v2 and not self.needsReset then
			cframe2 = self.lastCameraFocus

			self.VRCameraFocusFrozen = true
		else
			local v3 = self.lastCameraResetPosition == nil
				or (lastCameraResetPosition - self.lastCameraResetPosition).Magnitude > 1

			local rotation = self:getRotation(value)
			if math.abs(rotation) > 0 then
				local objectSpace = cframe2:ToObjectSpace(cframe)
				cframe = cframe2 * CFrame.Angles(0, -rotation, 0) * objectSpace
			end

			if self.VRCameraFocusFrozen and v3 or self.needsReset then
				VRService:RecenterUserHeadCFrame()

				self.VRCameraFocusFrozen = false
				self.needsReset = false
				self.lastCameraResetPosition = lastCameraResetPosition

				self:ResetZoom()
				self:StartFadeFromBlack()

				local humanoid = self:GetHumanoid()
				local lookVector = humanoid.Torso and humanoid.Torso.CFrame.lookVector or Vector3.new(1, 0, 0)

				local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
				local v4 = cframe2.Position - vector3 * cameraToSubjectDistance

				local vector3_2 = Vector3.new(cframe2.Position.X, v4.Y, cframe2.Position.Z)

				cframe = CFrame.new(v4, vector3_2)
			end
		end
	end

	return cframe, cframe2
end

function VRCamera:UpdateThirdPersonFollowTransform(value, cframe, vrFocus, lastSubjectPosition, subjectPosition)
	local currentCamera = workspace.CurrentCamera
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()
	local vrFocus2 = self:GetVRFocus(subjectPosition, value)

	if self.needsReset then
		self.needsReset = false

		VRService:RecenterUserHeadCFrame()
		self:ResetZoom()
		self:StartFadeFromBlack()
	end

	if self.recentered then
		local subjectCFrame = self:GetSubjectCFrame()
		if not subjectCFrame then
			return currentCamera.CFrame, currentCamera.Focus
		end

		cframe = vrFocus2 * subjectCFrame.Rotation * CFrame.new(0, 0, cameraToSubjectDistance)

		self.focusOffset = vrFocus2:ToObjectSpace(cframe)

		self.recentered = false
		return cframe, vrFocus2
	end

	local worldSpace = vrFocus2:ToWorldSpace(self.focusOffset)

	local v = lastSubjectPosition - subjectPosition
	local controlModule = self.controlModule
	local inputMoveVector = controlModule.inputMoveVector

	if v.magnitude > 0.01 or inputMoveVector.magnitude > 0 then
		local estimatedVRTorsoFrame = controlModule:GetEstimatedVRTorsoFrame()

		local v2 = estimatedVRTorsoFrame.Rotation + estimatedVRTorsoFrame.Position * currentCamera.HeadScale
		local cframe2 = currentCamera.CFrame * v2
		local lookVector = cframe2.LookVector

		local v3 = Vector3.new(lookVector.X, 0, lookVector.Z).Unit * cameraToSubjectDistance
		local v4 = vrFocus2.Position - v3

		local cframe3 = CFrame.new(currentCamera.CFrame.Position + v4 - cframe2.Position)
		local v5 = cframe3 * worldSpace.Rotation

		cframe = worldSpace:Lerp(v5, 0.01)
	else
		cframe = worldSpace
	end

	local rotation = self:getRotation(value)
	if math.abs(rotation) > 0 then
		local objectSpace = vrFocus2:ToObjectSpace(cframe)
		cframe = vrFocus2 * CFrame.Angles(0, -rotation, 0) * objectSpace
	end

	self.focusOffset = vrFocus2:ToObjectSpace(cframe)

	vrFocus = cframe * CFrame.new(0, 0, -cameraToSubjectDistance)

	return cframe, vrFocus
end

function VRCamera:updateImmersionAutoRotate()
	local humanoid = self:GetHumanoid()
	if not humanoid then
		return
	end

	if self:IsInFirstPerson() and VRService.AvatarGestures then
		if not self.autoRotateOverridden then
			self.savedAutoRotate = humanoid.AutoRotate
			self.autoRotateOverridden = true
		end
		humanoid.AutoRotate = false
	elseif self.autoRotateOverridden then
		humanoid.AutoRotate = self.savedAutoRotate
		self.autoRotateOverridden = false
	end
end

function VRCamera:OnEnabledChanged()
	VRBaseCamera.OnEnabledChanged(self)

	if not userFlag3 then
		return
	end

	if self.enabled then
		if not self.avatarGesturesChangedConn then
			self.avatarGesturesChangedConn = VRService:GetPropertyChangedSignal("AvatarGestures"):Connect(function()
				self:updateImmersionAutoRotate()
			end)
		end
	elseif self.avatarGesturesChangedConn then
		self.avatarGesturesChangedConn:Disconnect()
		self.avatarGesturesChangedConn = nil
	end
end

function VRCamera:LeaveFirstPerson()
	VRBaseCamera.LeaveFirstPerson(self)

	self.needsReset = true
	if self.VRBlur then
		self.VRBlur.Visible = false
	end

	if self.characterOrientation then
		self.characterOrientation.Enabled = false
	end
	if userFlag3 then
		self:updateImmersionAutoRotate()
	else
		local humanoid = self:GetHumanoid()
		if humanoid then
			humanoid.AutoRotate = self.savedAutoRotate
		end
	end
end

return VRCamera