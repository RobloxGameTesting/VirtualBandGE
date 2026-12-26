local Players = game:GetService("Players")
local VRService = game:GetService("VRService")
local GuiService = game:GetService("GuiService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local connectionUtil = CommonUtils.get("ConnectionUtil")

local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))
local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local CameraToggleStateController = require(script.Parent:WaitForChild("CameraToggleStateController"))
local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUI = require(script.Parent:WaitForChild("CameraUI"))

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local CameraContext = InputContexts:WaitForChild("CameraContext")
local CameraGamepadZoomAction = CameraContext:WaitForChild("CameraGamepadZoomAction")

local LocalPlayer = Players.LocalPlayer

local _ = {
	CHARACTER_ADDED = "CHARACTER_ADDED",
	CAMERA_MODE_CHANGED = "CAMERA_MODE_CHANGED",
	CAMERA_MIN_DISTANCE_CHANGED = "CAMERA_MIN_DISTANCE_CHANGED",
	CAMERA_MAX_DISTANCE_CHANGED = "CAMERA_MAX_DISTANCE_CHANGED",
	SELECTION_MODE_CHANGED = "SELECTION_MODE_CHANGED",
}

local BaseCamera = {}
BaseCamera.__index = BaseCamera

function BaseCamera.new()
	local object = setmetatable({}, BaseCamera)

	object._connections = connectionUtil.new()

	object.gamepadZoomLevels = { 0, 10, 20 }

	object.FIRST_PERSON_DISTANCE_THRESHOLD = 1

	object.cameraType = nil
	object.cameraMovementMode = nil

	object.lastCameraTransform = nil
	object.lastUserPanCamera = tick()

	object.humanoidRootPart = nil
	object.humanoidCache = {}

	object.lastSubject = nil
	object.lastSubjectPosition = Vector3.new(0, 5, 0)
	object.lastSubjectCFrame = CFrame.new(object.lastSubjectPosition)

	object.currentSubjectDistance = math.clamp(
		12.5,
		LocalPlayer.CameraMinZoomDistance,
		LocalPlayer.CameraMaxZoomDistance
	)

	object.inFirstPerson = false
	object.inMouseLockedMode = false

	object.resetCameraAngle = true

	object.enabled = false

	object.cameraChangedConn = nil

	object.shouldUseVRRotation = false
	object.VRRotationIntensityAvailable = false
	object.lastVRRotationIntensityCheckTime = 0
	object.lastVRRotationTime = 0
	object.vrRotateKeyCooldown = {}
	object.cameraTranslationConstraints = Vector3.new(1, 1, 1)
	object.humanoidJumpOrigin = nil
	object.trackingHumanoid = nil
	object.cameraFrozen = false
	object.subjectStateChangedConn = nil

	object.gamepadZoomPressConnection = CameraGamepadZoomAction.Pressed:Connect(function()
		object:GamepadZoomPress()
	end)

	object.mouseLockOffset = Vector3.new(0, 0, 0)

	UserGameSettings:SetCameraYInvertVisible()
	UserGameSettings:SetGamepadCameraSensitivityVisible()

	return object
end

function BaseCamera:GetModuleName(): string
	return "BaseCamera"
end

local function onSelectedObjectChanged() -- 1 equivalent call inferred from this helper
	CameraGamepadZoomAction.Enabled = not GuiService.SelectedObject
end

function BaseCamera:_setUpConfigurations()
	self._connections:trackConnection(
		"CHARACTER_ADDED",
		LocalPlayer.CharacterAdded:Connect(function(character)
			self:OnCharacterAdded(character)
		end)
	)
	self.humanoidRootPart = nil

	self._connections:trackConnection(
		"CAMERA_MODE_CHANGED",
		LocalPlayer:GetPropertyChangedSignal("CameraMode"):Connect(function()
			self:OnPlayerCameraPropertyChange()
		end)
	)
	self._connections:trackConnection(
		"CAMERA_MIN_DISTANCE_CHANGED",
		LocalPlayer:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(function()
			self:OnPlayerCameraPropertyChange()
		end)
	)
	self._connections:trackConnection(
		"CAMERA_MAX_DISTANCE_CHANGED",
		LocalPlayer:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(function()
			self:OnPlayerCameraPropertyChange()
		end)
	)
	self._connections:trackConnection(
		"SELECTION_MODE_CHANGED",
		GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
			onSelectedObjectChanged() -- inferred equivalent call
		end)
	)
	self:OnPlayerCameraPropertyChange()
end

function BaseCamera:OnCharacterAdded(_)
	self.resetCameraAngle = self.resetCameraAngle or self:GetEnabled()
	self.humanoidRootPart = nil
end

function BaseCamera:GetHumanoidRootPart()
	if not self.humanoidRootPart and LocalPlayer.Character then
		local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			self.humanoidRootPart = humanoid.RootPart
		end
	end

	return self.humanoidRootPart
end

function BaseCamera:GetSubjectCFrame()
	local subjectCFrame = self.lastSubjectCFrame
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return subjectCFrame
	end

	if cameraSubject:IsA("Humanoid") then
		local isDead = cameraSubject:GetState() == Enum.HumanoidStateType.Dead

		local v = cameraSubject.CameraOffset

		if self:GetIsMouseLocked() then
			v = Vector3.new()
		end

		local part = cameraSubject.RootPart

		part = isDead
			and cameraSubject.Parent
			and cameraSubject.Parent:IsA("Model")
			and cameraSubject.Parent:FindFirstChild("Head")
			or part

		if part and part:IsA("BasePart") then
			local v2
			if cameraSubject.RigType == Enum.HumanoidRigType.R15 then
				if cameraSubject.AutomaticScalingEnabled then
					v2 = Vector3.new(0, 1.5, 0)

					local rootPart = cameraSubject.RootPart
					if part == rootPart then
						local v3 = (rootPart.Size.Y - 2) / 2
						v2 += Vector3.new(0, v3, 0)
					end
				else
					v2 = Vector3.new(0, 2, 0)
				end
			else
				v2 = Vector3.new(0, 1.5, 0)
			end

			if isDead then
				v2 = Vector3.new(0, 0, 0)
			end

			subjectCFrame = part.CFrame * CFrame.new(v2 + v)
		end
	elseif cameraSubject:IsA("BasePart") then
		subjectCFrame = cameraSubject.CFrame
	elseif cameraSubject:IsA("Model") then
		if cameraSubject.PrimaryPart then
			subjectCFrame = cameraSubject:GetPrimaryPartCFrame()
		else
			subjectCFrame = CFrame.new()
		end
	end

	if subjectCFrame then
		self.lastSubjectCFrame = subjectCFrame
	end

	return subjectCFrame
end

function BaseCamera:GetSubjectVelocity()
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return Vector3.new(0, 0, 0)
	end

	if cameraSubject:IsA("BasePart") then
		return cameraSubject.Velocity
	elseif cameraSubject:IsA("Humanoid") then
		local rootPart = cameraSubject.RootPart

		if rootPart then
			return rootPart.Velocity
		end
	elseif cameraSubject:IsA("Model") then
		local primaryPart = cameraSubject.PrimaryPart

		if primaryPart then
			return primaryPart.Velocity
		end
	end

	return Vector3.new(0, 0, 0)
end

function BaseCamera:GetSubjectRotVelocity()
	local currentCamera = workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if not cameraSubject then
		return Vector3.new(0, 0, 0)
	end

	if cameraSubject:IsA("BasePart") then
		return cameraSubject.RotVelocity
	elseif cameraSubject:IsA("Humanoid") then
		local rootPart = cameraSubject.RootPart

		if rootPart then
			return rootPart.RotVelocity
		end
	elseif cameraSubject:IsA("Model") then
		local primaryPart = cameraSubject.PrimaryPart

		if primaryPart then
			return primaryPart.RotVelocity
		end
	end

	return Vector3.new(0, 0, 0)
end

function BaseCamera:StepZoom(p: number?)
	local currentSubjectDistance = self.currentSubjectDistance
	local zoomDelta = CameraInput.getZoomDelta(p)

	if math.abs(zoomDelta) > 0 then
		local v

		if zoomDelta > 0 then
			v = currentSubjectDistance + zoomDelta * (currentSubjectDistance * 0.5 + 1)
			v = math.max(v, self.FIRST_PERSON_DISTANCE_THRESHOLD)
		else
			v = (currentSubjectDistance + zoomDelta) / (1 - zoomDelta * 0.5)
			v = math.max(v, 0.5)
		end

		if v < self.FIRST_PERSON_DISTANCE_THRESHOLD then
			v = 0.5
		end

		self:SetCameraToSubjectDistance(v)
	end

	return ZoomController.GetZoomRadius()
end

function BaseCamera:GetSubjectPosition()
	local lastSubjectPosition = self.lastSubjectPosition
	local currentCamera = game.Workspace.CurrentCamera
	local cameraSubject = currentCamera and currentCamera.CameraSubject

	if cameraSubject then
		if cameraSubject:IsA("Humanoid") then
			local isDead = cameraSubject:GetState() == Enum.HumanoidStateType.Dead

			local v = cameraSubject.CameraOffset

			if self:GetIsMouseLocked() then
				v = Vector3.new()
			end

			local part = cameraSubject.RootPart

			part = isDead
				and cameraSubject.Parent
				and cameraSubject.Parent:IsA("Model")
				and cameraSubject.Parent:FindFirstChild("Head")
				or part

			if part and part:IsA("BasePart") then
				local v2
				if cameraSubject.RigType == Enum.HumanoidRigType.R15 then
					if cameraSubject.AutomaticScalingEnabled then
						v2 = Vector3.new(0, 1.5, 0)
						if part == cameraSubject.RootPart then
							local v3 = cameraSubject.RootPart.Size.Y / 2 - 1
							v2 += Vector3.new(0, v3, 0)
						end
					else
						v2 = Vector3.new(0, 2, 0)
					end
				else
					v2 = Vector3.new(0, 1.5, 0)
				end

				if isDead then
					v2 = Vector3.new(0, 0, 0)
				end

				local position = part.CFrame.Position
				lastSubjectPosition = position + part.CFrame:vectorToWorldSpace(v2 + v)
			end
		elseif cameraSubject:IsA("VehicleSeat") then
			lastSubjectPosition = cameraSubject.CFrame.Position
				+ cameraSubject.CFrame:vectorToWorldSpace(Vector3.new(0, 5, 0))
		elseif cameraSubject:IsA("SkateboardPlatform") then
			lastSubjectPosition = cameraSubject.CFrame.Position + Vector3.new(0, 5, 0)
		elseif cameraSubject:IsA("BasePart") then
			lastSubjectPosition = cameraSubject.CFrame.Position
		elseif cameraSubject:IsA("Model") then
			if cameraSubject.PrimaryPart then
				lastSubjectPosition = cameraSubject:GetPrimaryPartCFrame().Position
			else
				lastSubjectPosition = cameraSubject:GetModelCFrame().Position
			end
		end
	else
		return nil
	end

	self.lastSubject = cameraSubject
	self.lastSubjectPosition = lastSubjectPosition

	return lastSubjectPosition
end

function BaseCamera:OnCurrentCameraChanged()
	if self.cameraSubjectChangedConn then
		self.cameraSubjectChangedConn:Disconnect()
		self.cameraSubjectChangedConn = nil
	end

	local currentCamera = game.Workspace.CurrentCamera
	if currentCamera then
		self.cameraSubjectChangedConn = currentCamera:GetPropertyChangedSignal("CameraSubject"):Connect(function()
			self:OnNewCameraSubject()
		end)
		self:OnNewCameraSubject()
	end
end

function BaseCamera:OnPlayerCameraPropertyChange()
	self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera:InputTranslationToCameraAngleChange(input, p)
	return input * p
end

function BaseCamera:GamepadZoomPress()
	local cameraToSubjectDistance = self:GetCameraToSubjectDistance()

	local v = LocalPlayer.CameraMaxZoomDistance

	for i = #self.gamepadZoomLevels, 1, -1 do
		local v2 = self.gamepadZoomLevels[i]

		if v < v2 then
			continue
		end

		if v2 < LocalPlayer.CameraMinZoomDistance then
			v2 = LocalPlayer.CameraMinZoomDistance

			if v == v2 then
				break
			end
		end

		if v2 + (v - v2) / 2 < cameraToSubjectDistance then
			self:SetCameraToSubjectDistance(v2)
			return
		end

		v = v2
	end

	self:SetCameraToSubjectDistance(self.gamepadZoomLevels[#self.gamepadZoomLevels])
end

function BaseCamera:Enable(enabled: boolean)
	if self.enabled ~= enabled then
		self.enabled = enabled

		self:OnEnabledChanged()
	end
end

function BaseCamera:OnEnabledChanged()
	if self.enabled then
		self:_setUpConfigurations()

		CameraInput.setInputEnabled(true)

		CameraGamepadZoomAction.Enabled = true

		if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
			self.currentSubjectDistance = 0.5
			if not self.inFirstPerson then
				self:EnterFirstPerson()
			end
		end

		if self.cameraChangedConn then
			self.cameraChangedConn:Disconnect()
			self.cameraChangedConn = nil
		end
		self.cameraChangedConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			self:OnCurrentCameraChanged()
		end)
		self:OnCurrentCameraChanged()
	else
		self._connections:disconnectAll()

		CameraInput.setInputEnabled(false)

		CameraGamepadZoomAction.Enabled = false

		self:Cleanup()
	end
end

function BaseCamera:GetEnabled()
	return self.enabled
end

function BaseCamera:Cleanup()
	if self.subjectStateChangedConn then
		self.subjectStateChangedConn:Disconnect()
		self.subjectStateChangedConn = nil
	end
	if self.cameraChangedConn then
		self.cameraChangedConn:Disconnect()
		self.cameraChangedConn = nil
	end

	self.lastCameraTransform = nil
	self.lastSubjectCFrame = nil

	CameraUtils.restoreMouseBehavior()
end

function BaseCamera:UpdateMouseBehavior()
	local isClickToMove = UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove

	if self.isCameraToggle and isClickToMove == false then
		CameraUI.setCameraModeToastEnabled(true)
		CameraInput.enableCameraToggleInput()
		CameraToggleStateController(self.inFirstPerson)
	else
		CameraUI.setCameraModeToastEnabled(false)
		CameraInput.disableCameraToggleInput()

		if self.inFirstPerson or self.inMouseLockedMode then
			CameraUtils.setRotationTypeOverride(Enum.RotationType.CameraRelative)
			CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
		else
			CameraUtils.restoreRotationType()

			local panActivated = CameraInput.getPanActivated()
			if panActivated then
				CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCurrentPosition)
			else
				CameraUtils.restoreMouseBehavior()
			end
		end
	end
end

function BaseCamera:UpdateForDistancePropertyChange()
	self:SetCameraToSubjectDistance(self.currentSubjectDistance)
end

function BaseCamera:SetCameraToSubjectDistance(value: number)
	local currentSubjectDistance = self.currentSubjectDistance

	if LocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson then
		self.currentSubjectDistance = 0.5
		if not self.inFirstPerson then
			self:EnterFirstPerson()
		end
	else
		local clamped = math.clamp(value, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance)
		if clamped < 1 then
			self.currentSubjectDistance = 0.5
			if not self.inFirstPerson then
				self:EnterFirstPerson()
			end
		else
			self.currentSubjectDistance = clamped
			if self.inFirstPerson then
				self:LeaveFirstPerson()
			end
		end
	end

	ZoomController.SetZoomParameters(
		self.currentSubjectDistance,
		math.sign(value - currentSubjectDistance)
	)

	return self.currentSubjectDistance
end

function BaseCamera:SetCameraType(cameraType)
	self.cameraType = cameraType
end

function BaseCamera:GetCameraType()
	return self.cameraType
end

function BaseCamera:SetCameraMovementMode(cameraMovementMode)
	self.cameraMovementMode = cameraMovementMode
end

function BaseCamera:GetCameraMovementMode()
	return self.cameraMovementMode
end

function BaseCamera:SetIsMouseLocked(inMouseLockedMode: boolean)
	self.inMouseLockedMode = inMouseLockedMode
end

function BaseCamera:GetIsMouseLocked()
	return self.inMouseLockedMode
end

function BaseCamera:SetMouseLockOffset(mouseLockOffset)
	self.mouseLockOffset = mouseLockOffset
end

function BaseCamera:GetMouseLockOffset()
	return self.mouseLockOffset
end

function BaseCamera:InFirstPerson()
	return self.inFirstPerson
end

function BaseCamera:EnterFirstPerson()
	self.inFirstPerson = true
	self:UpdateMouseBehavior()
end

function BaseCamera:LeaveFirstPerson()
	self.inFirstPerson = false
	self:UpdateMouseBehavior()
end

function BaseCamera:GetCameraToSubjectDistance()
	return self.currentSubjectDistance
end

function BaseCamera:GetMeasuredDistanceToFocus()
	local currentCamera = game.Workspace.CurrentCamera
	if currentCamera then
		return (currentCamera.CoordinateFrame.Position - currentCamera.Focus.Position).magnitude
	end
	return nil
end

function BaseCamera:GetCameraLookVector()
	return game.Workspace.CurrentCamera and game.Workspace.CurrentCamera.CFrame.LookVector or Vector3.new(0, 0, 1)
end

function BaseCamera:CalculateNewLookCFrameFromArg(vector3: Vector3?, vector2: Vector2)
	local y2 = vector3 or self:GetCameraLookVector()
	local v = math.asin(y2.Y)
	local y = math.clamp(vector2.Y, v + math.rad(-80), v + math.rad(80))
	local vector2_2 = Vector2.new(vector2.X, y)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), y2)
	return CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(-vector2_2.Y, 0, 0)
end

function BaseCamera:CalculateNewLookVectorFromArg(vector3: Vector3?, vector2: Vector2)
	local newLookCFrameFromArg = self:CalculateNewLookCFrameFromArg(vector3, vector2)
	return newLookCFrameFromArg.LookVector
end

function BaseCamera:CalculateNewLookVectorVRFromArg(vector2: Vector2)
	local subjectPosition = self:GetSubjectPosition()
	local unit = ((subjectPosition - game.Workspace.CurrentCamera.CFrame.Position) * Vector3.new(1, 0, 1)).unit
	local vector2_2 = Vector2.new(vector2.X, 0)
	local cframe = CFrame.new(Vector3.new(0, 0, 0), unit)
	local lookVector = (CFrame.Angles(0, -vector2_2.X, 0) * cframe * CFrame.Angles(
		-vector2_2.Y,
		0,
		0
	)).LookVector
	return (lookVector * Vector3.new(1, 0, 1)).unit
end

function BaseCamera:GetHumanoid()
	local character = LocalPlayer and LocalPlayer.Character
	if character then
		local humanoid = self.humanoidCache[LocalPlayer]
		if humanoid and humanoid.Parent == character then
			return humanoid
		end
		self.humanoidCache[LocalPlayer] = nil
		local humanoid2 = character:FindFirstChildOfClass("Humanoid")
		if humanoid2 then
			self.humanoidCache[LocalPlayer] = humanoid2
		end
		return humanoid2
	end

	return nil
end

function BaseCamera:OnNewCameraSubject()
	if self.subjectStateChangedConn then
		self.subjectStateChangedConn:Disconnect()
		self.subjectStateChangedConn = nil
	end
end

function BaseCamera:IsInFirstPerson()
	return self.inFirstPerson
end

function BaseCamera:Update(_)
	error("BaseCamera:Update() This is a virtual function that should never be getting called.", 2)
end

function BaseCamera:GetCameraHeight()
	if VRService.VREnabled and not self.inFirstPerson then
		return 0.25881904510252074 * self.currentSubjectDistance
	end
	return 0
end

return BaseCamera