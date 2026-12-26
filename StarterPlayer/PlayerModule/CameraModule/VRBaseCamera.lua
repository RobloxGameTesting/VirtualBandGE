local VRService = game:GetService("VRService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local ZoomController = require(script.Parent:WaitForChild("ZoomController"))

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local CameraContext = InputContexts:WaitForChild("CameraContext")
local CameraGamepadResetAction = CameraContext:WaitForChild("CameraGamepadResetAction")

local BaseCamera = require(script.Parent:WaitForChild("BaseCamera"))
local VRBaseCamera = setmetatable({}, BaseCamera)
VRBaseCamera.__index = VRBaseCamera

function VRBaseCamera.new()
	local object = setmetatable(BaseCamera.new(), VRBaseCamera)

	object.gamepadZoomLevels = { 0, 7 }

	object.headScale = 1

	object:SetCameraToSubjectDistance(7)

	object.VRFadeResetTimer = 0
	object.VREdgeBlurTimer = 0

	object.needsReset = true
	object.recentered = false

	object.gamepadResetConnection = CameraGamepadResetAction.Pressed:Connect(function()
		object:GamepadReset()
	end)

	object:Reset()

	return object
end

function VRBaseCamera:Reset()
	self.stepRotateTimeout = 0
end

function VRBaseCamera:GetModuleName(): string
	return "VRBaseCamera"
end

function VRBaseCamera:GamepadZoomPress()
	BaseCamera.GamepadZoomPress(self)

	self:GamepadReset()
	self:ResetZoom()
end

function VRBaseCamera:GamepadReset()
	self.stepRotateTimeout = 0
	self.needsReset = true
end

function VRBaseCamera:ResetZoom()
	ZoomController.SetZoomParameters(self.currentSubjectDistance, 0)
	ZoomController.ReleaseSpring()
end

function VRBaseCamera:OnEnabledChanged()
	BaseCamera.OnEnabledChanged(self)

	if self.enabled then
		CameraGamepadResetAction.Enabled = true

		self.thirdPersonOptionChanged = VRService:GetPropertyChangedSignal("ThirdPersonFollowCamEnabled")
			:Connect(function()
				self:Reset()
			end)

		self.vrRecentered = VRService.UserCFrameChanged:Connect(function(p, _)
			if p == Enum.UserCFrame.Floor then
				self.recentered = true
			end
		end)
	else
		if self.inFirstPerson then
			self:GamepadZoomPress()
		end

		if self.thirdPersonOptionChanged then
			self.thirdPersonOptionChanged:Disconnect()
			self.thirdPersonOptionChanged = nil
		end

		if self.vrRecentered then
			self.vrRecentered:Disconnect()
			self.vrRecentered = nil
		end

		if self.cameraHeadScaleChangedConn then
			self.cameraHeadScaleChangedConn:Disconnect()
			self.cameraHeadScaleChangedConn = nil
		end

		CameraGamepadResetAction.Enabled = false

		local vrFade = Lighting:FindFirstChild("VRFade")
		if vrFade then
			vrFade.Brightness = 0
		end
	end
end

function VRBaseCamera:OnCurrentCameraChanged()
	BaseCamera.OnCurrentCameraChanged(self)

	if self.cameraHeadScaleChangedConn then
		self.cameraHeadScaleChangedConn:Disconnect()
		self.cameraHeadScaleChangedConn = nil
	end

	local currentCamera = workspace.CurrentCamera
	if currentCamera then
		self.cameraHeadScaleChangedConn = currentCamera:GetPropertyChangedSignal("HeadScale"):Connect(function()
			self:OnHeadScaleChanged()
		end)
		self:OnHeadScaleChanged()
	end
end

function VRBaseCamera:OnHeadScaleChanged()
	local currentCamera = workspace.CurrentCamera
	local headScale = currentCamera.HeadScale

	for k, gamepadZoomLevel in self.gamepadZoomLevels do
		self.gamepadZoomLevels[k] = gamepadZoomLevel * headScale / self.headScale
	end

	self:SetCameraToSubjectDistance(self:GetCameraToSubjectDistance() * headScale / self.headScale)
	self.headScale = headScale
end

function VRBaseCamera:GetVRFocus(p, p2)
	local lastCameraFocus = self.lastCameraFocus or p

	self.cameraTranslationConstraints = Vector3.new(
		self.cameraTranslationConstraints.x,
		math.min(1, self.cameraTranslationConstraints.y + p2),
		self.cameraTranslationConstraints.z
	)

	local vector3 = Vector3.new(0, self:GetCameraHeight(), 0)
	local cframe = CFrame.new(
		Vector3.new(p.x, lastCameraFocus.y, p.z)
			:Lerp(p + vector3, self.cameraTranslationConstraints.y)
	)

	return cframe
end

function VRBaseCamera:StartFadeFromBlack()
	if UserGameSettings.VignetteEnabled == false then
		return
	end

	local vrFade = Lighting:FindFirstChild("VRFade")
	if not vrFade then
		vrFade = Instance.new("ColorCorrectionEffect")
		vrFade.Name = "VRFade"
		vrFade.Parent = Lighting
	end
	vrFade.Brightness = -1
	self.VRFadeResetTimer = 0.1
end

function VRBaseCamera:UpdateFadeFromBlack(p: number)
	local vrFade = Lighting:FindFirstChild("VRFade")
	if self.VRFadeResetTimer > 0 then
		self.VRFadeResetTimer = math.max(self.VRFadeResetTimer - p, 0)

		if vrFade and vrFade.Brightness < 0 then
			vrFade.Brightness = math.min(vrFade.Brightness + p * 10, 0)
		end
	elseif vrFade then
		vrFade.Brightness = 0
	end
end

function VRBaseCamera:StartVREdgeBlur(p, p2)
	if not p2 and UserGameSettings.VignetteEnabled == false then
		return
	end

	local vrBlurPart = workspace.CurrentCamera:FindFirstChild("VRBlurPart")
	if not vrBlurPart then
		vrBlurPart = Instance.new("Part")
		vrBlurPart.Name = "VRBlurPart"
		vrBlurPart.Parent = workspace.CurrentCamera
		vrBlurPart.CanTouch = false
		vrBlurPart.CanCollide = false
		vrBlurPart.CanQuery = false
		vrBlurPart.Anchored = true
		vrBlurPart.Size = Vector3.new(0.44, 0.47, 1)
		vrBlurPart.Transparency = 1
		vrBlurPart.CastShadow = false

		RunService.RenderStepped:Connect(function(_)
			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)

			local cframe = workspace.CurrentCamera.CFrame

			local cframe2 = CFrame.new(userCFrame.Position * workspace.CurrentCamera.HeadScale)
			local v = cframe * (cframe2 * (userCFrame - userCFrame.Position))

			vrBlurPart.CFrame = v * CFrame.Angles(0, math.pi, 0)
				+ v.LookVector * (1.05 * workspace.CurrentCamera.HeadScale)
			vrBlurPart.Size = Vector3.new(0.44, 0.47, 1) * workspace.CurrentCamera.HeadScale
		end)
	end

	local vrBlurScreen = p.PlayerGui:FindFirstChild("VRBlurScreen")
	local vrBlur
	if vrBlurScreen then
		vrBlur = vrBlurScreen:FindFirstChild("VRBlur")
	end

	if not vrBlur then
		if not vrBlurScreen then
			vrBlurScreen = Instance.new("SurfaceGui")
		end

		vrBlurScreen.Name = "VRBlurScreen"
		vrBlurScreen.Parent = p.PlayerGui

		vrBlurScreen.Adornee = vrBlurPart

		vrBlur = Instance.new("ImageLabel")
		vrBlur.Name = "VRBlur"
		vrBlur.Parent = vrBlurScreen

		vrBlur.Image = "rbxasset://textures/ui/VR/edgeBlur.png"
		vrBlur.AnchorPoint = Vector2.new(0.5, 0.5)
		vrBlur.Position = UDim2.fromScale(0.5, 0.5)

		local v = workspace.CurrentCamera.ViewportSize.X * 2.3 / 512
		local v2 = workspace.CurrentCamera.ViewportSize.Y * 2.3 / 512

		vrBlur.Size = UDim2.fromScale(v, v2)
		vrBlur.BackgroundTransparency = 1
		vrBlur.Active = true
		vrBlur.ScaleType = Enum.ScaleType.Stretch
	end

	vrBlur.Visible = true
	vrBlur.ImageTransparency = 0
	self.VREdgeBlurTimer = 0.14
end

function VRBaseCamera:UpdateEdgeBlur(p, p2)
	local vrBlurScreen = p.PlayerGui:FindFirstChild("VRBlurScreen")
	local vrBlur
	if vrBlurScreen then
		vrBlur = vrBlurScreen:FindFirstChild("VRBlur")
	end

	if vrBlur then
		if self.VREdgeBlurTimer > 0 then
			self.VREdgeBlurTimer -= p2

			vrBlur.ImageTransparency = 1 - math.clamp(self.VREdgeBlurTimer, 0.01, 0.14) * 7.142857142857142
		else
			vrBlur.Visible = false
		end
	end
end

function VRBaseCamera:GetCameraHeight()
	if not self.inFirstPerson then
		return 0.25881904510252074 * self.currentSubjectDistance
	end
	return 0
end

function VRBaseCamera:GetSubjectCFrame()
	local subjectCFrame = BaseCamera.GetSubjectCFrame(self)
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return subjectCFrame
	end

	if
		cameraSubject:IsA("Humanoid")
		and cameraSubject:GetState() == Enum.HumanoidStateType.Dead
		and cameraSubject == self.lastSubject
	then
		subjectCFrame = self.lastSubjectCFrame
	end

	if subjectCFrame then
		self.lastSubjectCFrame = subjectCFrame
	end

	return subjectCFrame
end

function VRBaseCamera:GetSubjectPosition()
	local lastSubjectPosition = BaseCamera.GetSubjectPosition(self)

	local currentCamera = game.Workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject
	if cameraSubject then
		if cameraSubject:IsA("Humanoid") then
			if cameraSubject:GetState() == Enum.HumanoidStateType.Dead and cameraSubject == self.lastSubject then
				lastSubjectPosition = self.lastSubjectPosition
			end
		elseif cameraSubject:IsA("VehicleSeat") then
			lastSubjectPosition = cameraSubject.CFrame.Position
				+ cameraSubject.CFrame:vectorToWorldSpace(Vector3.new(0, 4, 0))
		end
	else
		return nil
	end

	self.lastSubjectPosition = lastSubjectPosition

	return lastSubjectPosition
end

function VRBaseCamera:getRotation(p)
	local rotation = CameraInput.getRotation(p)

	if UserGameSettings.VRSmoothRotationEnabled then
		return rotation.X
	end

	if math.abs(rotation.X) > 0.03 then
		if self.stepRotateTimeout > 0 then
			self.stepRotateTimeout -= p
		end

		if self.stepRotateTimeout <= 0 then
			local v = 1
			if rotation.X < 0 then
				v = -1
			end

			v *= math.rad(30)
			self:StartFadeFromBlack()
			self.stepRotateTimeout = 0.25
			return v
		end
	elseif math.abs(rotation.X) < 0.02 then
		self.stepRotateTimeout = 0
	end

	return 0
end

function VRBaseCamera.HandleSubjectDistance(object, object2)
	if object2 and object2.IsInFirstPerson and object2:IsInFirstPerson() then
		object:SetCameraToSubjectDistance(0)
	end
end

return VRBaseCamera