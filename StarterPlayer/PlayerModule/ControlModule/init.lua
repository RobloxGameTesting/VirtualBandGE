local ControlModule = {}
ControlModule.__index = ControlModule

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local StarterPlayer = game:GetService("StarterPlayer")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local VRService = game:GetService("VRService")
local ContextActionService = game:GetService("ContextActionService")

local CommonUtils = require(script.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local userFlag = flagUtil.getUserFlag("UserVRFixCameraCloseArticulation")
local v = flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationD")
	or flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationDGA")
local userFlag2 = flagUtil.getUserFlag("UserPlayerScriptsBindActivateOnIAS")
local v2 = flagUtil.getUserFlag("UserPlayerScriptsPlayerControlState2")
	or flagUtil.getUserFlag("UserPlayerScriptsPlayerControlState2GA")
local userFlag3 = flagUtil.getUserFlag("UserPlayerScriptsTaskDeferSimulation")
local userFlag4 = flagUtil.getUserFlag("UserPlayerScriptsFixSAuthRenderStepMove")
local userFlag5 = flagUtil.getUserFlag("UserPlayerScriptsSupportMicroGamepad")
local userFlag6 = flagUtil.getUserFlag("UserAbilitiesUserInterfaceA")
local userFlag7 = flagUtil.getUserFlag("UserAbilitiesUserInterfaceC")
local userFlag8 = flagUtil.getUserFlag("UserPSUseBindToAnimation")
local userFlag9 = flagUtil.getUserFlag("UserServerAuthorityDontSetAutoRotate")
local userFlag10 = flagUtil.getUserFlag("UserPlayerModuleEngineAPI")
local userFlag11 = flagUtil.getUserFlag("UserControlModuleDisabledUpdate")

local v3 = { SERVER_AUTHORITY_CHANGED = "SERVER_AUTHORITY_CHANGED" }

local ActionController = require(script:WaitForChild("ActionController"))
local InputReplication

if v or v2 then
	InputReplication = require(script:WaitForChild("InputReplication"))
end
local InputSlots

if v then InputSlots = require(script:WaitForChild("InputSlots")) end
local DynamicThumbstick
if RunService:IsClient() then
	DynamicThumbstick = require(script:WaitForChild("DynamicThumbstick"))
end

local ClassicThumbstick = require(script:WaitForChild("ClassicThumbstick"))

local ClickToMoveController = require(script:WaitForChild("ClickToMoveController"))
local TouchJump = require(script:WaitForChild("TouchJump"))
local TouchAbilities

if v then
	TouchAbilities = require(script:WaitForChild("TouchAbilities"))
end
local AbilitiesOverflowMenu

if v then
	AbilitiesOverflowMenu = require(script:WaitForChild("AbilitiesOverflowMenu"))
end
local AbilitiesKeybindBar

if v then
	AbilitiesKeybindBar = require(script:WaitForChild("AbilitiesKeybindBar"))
end

local VehicleController = require(script:WaitForChild("VehicleController"))
local AvatarAbilitiesInterface
local v4
if v then
	AvatarAbilitiesInterface = require(script:WaitForChild("AvatarAbilitiesInterface"))
	v4 = AvatarAbilitiesInterface.get(Players.LocalPlayer)
end

local InputContexts = script.Parent:WaitForChild("InputContexts")
local CameraContext = InputContexts:WaitForChild("CameraContext")
local CameraRotationAction = CameraContext:WaitForChild("CameraRotationAction")

local vrFirstPersonState = CommonUtils.get("VRFirstPersonState")

local v5 = {
	[Enum.TouchMovementMode.DPad] = DynamicThumbstick,
	[Enum.DevTouchMovementMode.DPad] = DynamicThumbstick,
	[Enum.TouchMovementMode.Thumbpad] = DynamicThumbstick,
	[Enum.DevTouchMovementMode.Thumbpad] = DynamicThumbstick,
	[Enum.TouchMovementMode.Thumbstick] = ClassicThumbstick,
	[Enum.DevTouchMovementMode.Thumbstick] = ClassicThumbstick,
	[Enum.TouchMovementMode.DynamicThumbstick] = DynamicThumbstick,
	[Enum.DevTouchMovementMode.DynamicThumbstick] = DynamicThumbstick,
	[Enum.TouchMovementMode.ClickToMove] = ClickToMoveController,
	[Enum.DevTouchMovementMode.ClickToMove] = ClickToMoveController,
	[Enum.TouchMovementMode.Default] = DynamicThumbstick,
	[Enum.ComputerMovementMode.Default] = ActionController,
	[Enum.ComputerMovementMode.KeyboardMouse] = ActionController,
	[Enum.DevComputerMovementMode.KeyboardMouse] = ActionController,
	[Enum.DevComputerMovementMode.Scriptable] = nil,
	[Enum.ComputerMovementMode.ClickToMove] = ClickToMoveController,
	[Enum.DevComputerMovementMode.ClickToMove] = ClickToMoveController,
}

function ControlModule.new()
	local object = setmetatable({}, ControlModule)
	if RunService:IsServer() then
		return object
	end

	object.controllers = {}

	object.activeControlModule = nil
	object.activeController = nil
	object.touchJumpController = nil
	object.touchAbilitiesController = nil
	object.abilitiesOverflowController = nil
	object.abilitiesKeybindBarController = nil
	object.moveFunction = Players.LocalPlayer.Move
	object.humanoid = nil
	object.controlsEnabled = true
	object.enabled = false

	object.humanoidSeatedConn = nil
	object.vehicleController = nil

	object.touchControlFrame = nil
	object.abilitiesGui = nil
	object.abilitiesFrame = nil
	object.currentTorsoAngle = 0

	object.inputMoveVector = Vector3.new(0, 0, 0)

	object.renderedRotationOverride = nil

	object.vehicleController = VehicleController.new()

	if not userFlag10 then
		Players.LocalPlayer.CharacterAdded:Connect(function(character)
			object:OnCharacterAdded(character)
		end)
		Players.LocalPlayer.CharacterRemoving:Connect(function(character)
			object:OnCharacterRemoving(character)
		end)
		if Players.LocalPlayer.Character then
			object:OnCharacterAdded(Players.LocalPlayer.Character)
		end
	end

	UserGameSettings:GetPropertyChangedSignal("TouchMovementMode"):Connect(function()
		object:UpdateMovementMode()
	end)
	Players.LocalPlayer:GetPropertyChangedSignal("DevTouchMovementMode"):Connect(function()
		object:UpdateMovementMode()
	end)

	UserGameSettings:GetPropertyChangedSignal("ComputerMovementMode"):Connect(function()
		object:UpdateMovementMode()
	end)
	Players.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
		object:UpdateMovementMode()
	end)
	if v then
		v4:GetEnabledChangedSignal():Connect(function()
			object:UpdateAbilitiesControllers()
		end)
	end

	object.playerGui = nil
	object.touchGui = nil
	object.playerGuiAddedConn = nil

	GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(function()
		object:UpdateMovementMode()
		object:UpdateActiveControlModuleEnabled()
	end)

	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		object:UpdateMovementMode()
	end)

	object.playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not object.playerGui then
		object.playerGuiAddedConn = Players.LocalPlayer.ChildAdded:Connect(function(playerGui)
			if playerGui:IsA("PlayerGui") then
				object.playerGui = playerGui
				object.playerGuiAddedConn:Disconnect()
				object.playerGuiAddedConn = nil
				object:UpdateMovementMode()
				if v then
					object:UpdateAbilitiesControllers()
				end
			end
		end)
	end

	if userFlag2 then
		ContextActionService:BindActivate(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)
	end

	return object
end

local function _fireCustomInputs(localPlayer)
	assert(not userFlag11)
	local inputContexts = localPlayer:FindFirstChild("InputContexts")
	if inputContexts == nil then
		return
	end

	local characterContext = inputContexts:FindFirstChild("CharacterContext")
	if characterContext == nil then
		return
	end

	local rotationAction = characterContext:FindFirstChild("RotationAction")
	if rotationAction then
		local rotationScriptableBinding = rotationAction:FindFirstChild("RotationScriptableBinding")
		if rotationScriptableBinding then
			rotationScriptableBinding:Fire(UserGameSettings.RotationType == Enum.RotationType.CameraRelative)
		end
	end
end

function ControlModule:restoreSimulatedRotation()
	local renderedRotationOverride = self.renderedRotationOverride
	if renderedRotationOverride == nil then
		return
	end
	if renderedRotationOverride.rootPart.Parent ~= nil then
		renderedRotationOverride.rootPart.CFrame = CFrame.new(renderedRotationOverride.rootPart.CFrame.Position)
			* renderedRotationOverride.simulatedRotation
	end
	self.renderedRotationOverride = nil
end

function ControlModule:applyRenderedRotation()
	local currentCamera = Workspace.CurrentCamera
	local humanoid = self.humanoid
	local rootPart = humanoid and humanoid.RootPart
	if
		currentCamera == nil
		or rootPart == nil
		or humanoid.Sit
		or humanoid.SeatPart ~= nil
		or rootPart:IsGrounded()
		or humanoid:GetState() == Enum.HumanoidStateType.Swimming
	then
		return
	end
	local lookVector = currentCamera.CFrame.LookVector
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	if vector3.Magnitude < 0.001 then
		return
	end

	if self.renderedRotationOverride ~= nil and self.renderedRotationOverride.rootPart ~= rootPart then
		self:restoreSimulatedRotation()
	end

	if self.renderedRotationOverride == nil then
		self.renderedRotationOverride = { rootPart = rootPart, simulatedRotation = rootPart.CFrame.Rotation }
	end
	local position = rootPart.CFrame.Position
	rootPart.CFrame = CFrame.lookAt(position, position + vector3)
end

local function _cloneInputs(player) -- 1 equivalent call inferred from this helper
	local clone = StarterPlayer.PlayerModule.InputContexts:Clone()
	clone.CharacterContext.Enabled = true
	clone.CameraContext.Enabled = true
	clone.Parent = player
end

function ControlModule:InitializeServerAuthority()
	if RunService:IsServer() then
		if v then
			for k, player in Players:GetPlayers() do
				InputReplication.CloneInputsIfAbsent(player)
			end
			Players.PlayerAdded:Connect(InputReplication.CloneInputsIfAbsent)
		else
			for k, player in Players:GetPlayers() do
				_cloneInputs(player) -- inferred equivalent call
			end

			Players.PlayerAdded:Connect(_cloneInputs)
		end
		if v2 then
			for k, player in Players:GetPlayers() do
				InputReplication.createPlayerControlState(player)
			end
			Players.PlayerAdded:Connect(InputReplication.createPlayerControlState)
		end

		if v and userFlag3 then
			for k, player in Players:GetPlayers() do
				AvatarAbilitiesInterface.get(player)
			end
			Players.PlayerAdded:Connect(function(player)
				AvatarAbilitiesInterface.get(player)
			end)
		end

		if userFlag8 then
			RunService:BindToAnimation(function(p)
				for k, player in Players:GetPlayers() do
					self:ProcessInputs(player)
				end
			end, Enum.StepFrequency.Hz60)
		else
			RunService:BindToSimulation(function(p)
				for k, player in Players:GetPlayers() do
					self:ProcessInputs(player)
				end
			end, Enum.StepFrequency.Hz60)
		end
	else
		if v2 then
			InputReplication.watchForPlayerControlState(Players.LocalPlayer)
		end

		if userFlag9 then
			RunService.PreAnimation:Connect(function()
				self:restoreSimulatedRotation()
			end)
		end

		RunService:BindToRenderStep("CameraInput", Enum.RenderPriority.Last.Value, function()
			if not userFlag11 then
				if v2 then
					InputReplication.writeInputToCS(Players.LocalPlayer, self)
				elseif v then
					InputReplication.FireCustomInputs(Players.LocalPlayer)
				else
					_fireCustomInputs(Players.LocalPlayer)
				end
			end

			if
				userFlag9
				and UserGameSettings.RotationType == Enum.RotationType.CameraRelative
				and not (v and v4:isEnabled())
			then
				self:applyRenderedRotation()
			end
		end)

		if userFlag8 then
			RunService:BindToAnimation(function(p)
				self:ProcessInputs(Players.LocalPlayer)
			end, Enum.StepFrequency.Hz60)
		else
			RunService:BindToSimulation(function(p)
				self:ProcessInputs(Players.LocalPlayer)
			end, Enum.StepFrequency.Hz60)
		end
	end

	if self.data and self.data.eventBus then
		self.data.isServerAuthority = true
		self.data.eventBus:publish("SERVER_AUTHORITY_CHANGED", true)
	end
end

local function NormalizeAngle(p) -- 4 equivalent calls inferred from this helper
	p = (p + 4 * math.pi) % (2 * math.pi)
	if p > math.pi then
		p -= 2 * math.pi
	end
	return p
end

local function AverageAngle(p, p2) -- 1 equivalent call inferred from this helper
	return NormalizeAngle(p + NormalizeAngle(p2 - p) / 2) -- inferred equivalent call
end

function ControlModule:GetEstimatedVRTorsoFrame()
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local rx, ry, rz = userCFrame:ToEulerAnglesYXZ()
	local currentTorsoAngle = -ry

	if
		not (
			VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
			and VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
		)
	then
		self.currentTorsoAngle = currentTorsoAngle
	else
		local userCFrame2 = VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
		local userCFrame3 = VRService:GetUserCFrame(Enum.UserCFrame.RightHand)

		local offset = userCFrame.Position - userCFrame2.Position
		local v6 = userCFrame.Position - userCFrame3.Position
		local v7 = -math.atan2(offset.X, offset.Z)
		v6 = AverageAngle(v7, -math.atan2(v6.X, v6.Z)) -- inferred equivalent call

		local angle = NormalizeAngle(currentTorsoAngle - self.currentTorsoAngle) -- inferred equivalent call
		local v8 = v6 - self.currentTorsoAngle

		v8 = NormalizeAngle(v8) -- inferred equivalent call
		local v9 = v8 > math.rad(-90) and v8 < math.rad(90)

		if not v9 then
			v8 = angle
		end

		local v10 = math.min(v8, angle)
		local v11 = math.max(v8, angle)

		local v12 = 0
		if v10 > 0 then
			v12 = v10
		elseif v11 < 0 then
			v12 = v11
		end

		self.currentTorsoAngle = v12 + self.currentTorsoAngle
	end

	return CFrame.new(userCFrame.Position) * CFrame.fromEulerAnglesYXZ(0, -self.currentTorsoAngle, 0)
end

function ControlModule:GetActiveController()
	return self.activeController
end

function ControlModule:UpdateAbilitiesControllers()
	local v6 = self.enabled
		and self.touchControlFrame
		and UserInputService.PreferredInput == Enum.PreferredInput.Touch
		and (
			self.activeControlModule == ClickToMoveController
			or self.activeControlModule == ClassicThumbstick
			or self.activeControlModule == DynamicThumbstick
		)

	local v7 = v6 and not v4:isEnabled()
	local v8 = v6 and v4:isEnabled()
	if v7 then
		if not self.controllers[TouchJump] then
			self.controllers[TouchJump] = TouchJump.new(self.data)
		end

		self.touchJumpController = self.controllers[TouchJump]
		self.touchJumpController:Enable(true, self.touchControlFrame)
	elseif self.touchJumpController then
		if v8 then
			self.touchJumpController:Destroy()
			self.controllers[TouchJump] = nil
			self.touchJumpController = nil
		else
			self.touchJumpController:Enable(false)
		end
	end
	if v8 then
		if not self.controllers[TouchAbilities] then
			self.controllers[TouchAbilities] = TouchAbilities.new(self.touchControlFrame)
		end

		self.touchAbilitiesController = self.controllers[TouchAbilities]
		self.touchAbilitiesController:Enable(true)
	elseif self.touchAbilitiesController then
		if v7 then
			self.touchAbilitiesController:Destroy()
			self.controllers[TouchAbilities] = nil
			self.touchAbilitiesController = nil
		else
			self.touchAbilitiesController:Enable(false)
		end
	end

	local v9 = self.enabled and userFlag6 and userFlag7 and v4:isEnabled()
	if v9 then
		if not self.abilitiesGui then
			self:CreateAbilitiesGuiContainer()
		end
		if self.abilitiesGui then
			if not self.controllers[AbilitiesOverflowMenu] then
				self.controllers[AbilitiesOverflowMenu] = AbilitiesOverflowMenu.new(self.abilitiesFrame)
			end
			self.abilitiesOverflowController = self.controllers[AbilitiesOverflowMenu]
			self.abilitiesOverflowController:Enable(true)
			if AbilitiesKeybindBar then
				if not self.controllers[AbilitiesKeybindBar] then
					self.controllers[AbilitiesKeybindBar] = AbilitiesKeybindBar.new(self.abilitiesGui)
				end
				self.abilitiesKeybindBarController = self.controllers[AbilitiesKeybindBar]
				self.abilitiesKeybindBarController:Enable(true)
			end
			self.abilitiesGui.Enabled = true
		end
	else
		if self.abilitiesOverflowController then
			self.abilitiesOverflowController:Enable(false)
		end
		if self.abilitiesKeybindBarController then
			self.abilitiesKeybindBarController:Enable(false)
		end
		if self.abilitiesGui then
			self.abilitiesGui.Enabled = false
		end
	end
end

function ControlModule:UpdateActiveControlModuleEnabled()
	local function fn()
		if v then
			self.enabled = false
		end
		self.activeController:Enable(false)
		if v then
			self:UpdateAbilitiesControllers()
		elseif self.touchJumpController then
			self.touchJumpController:Enable(false)
		end

		if self.moveFunction and not (v and v4:isEnabled()) then
			self.moveFunction(Players.LocalPlayer, Vector3.new(0, 0, 0), true)
		end
	end

	local function fn2()
		if v then
			self.enabled = true
			self:UpdateAbilitiesControllers()
		elseif
			self.touchControlFrame
			and UserInputService.PreferredInput == Enum.PreferredInput.Touch
			and (
				self.activeControlModule == ClickToMoveController
				or self.activeControlModule == ClassicThumbstick
				or self.activeControlModule == DynamicThumbstick
			)
		then
			if not self.controllers[TouchJump] then
				self.controllers[TouchJump] = TouchJump.new(self.data)
			end
			self.touchJumpController = self.controllers[TouchJump]
			self.touchJumpController:Enable(true, self.touchControlFrame)
		elseif self.touchJumpController then
			self.touchJumpController:Enable(false)
		end

		if self.activeControlModule == ClickToMoveController then
			self.activeController:Enable(
				true,
				Players.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.UserChoice,
				self.touchJumpController
			)
		elseif self.touchControlFrame then
			self.activeController:Enable(true, self.touchControlFrame)
		else
			self.activeController:Enable(true)
		end
	end

	if not self.activeController then
		return
	end

	if not self.controlsEnabled then
		fn()
		return
	end

	if
		not GuiService.TouchControlsEnabled
		and UserInputService.PreferredInput == Enum.PreferredInput.Touch
		and (
			self.activeControlModule == ClickToMoveController
			or self.activeControlModule == ClassicThumbstick
			or self.activeControlModule == DynamicThumbstick
		)
	then
		fn()
		return
	end

	fn2()
end

function ControlModule:Enable(controlsEnabled: boolean?)
	if userFlag11 then
		warn(
			"ControlModule:Enable() and ControlModule:Disable() are deprecated and will be removed soon; set require(\"@rbx/PlayerModule\").ControlModule.Enabled instead"
		)
		return
	end
	if controlsEnabled == nil then
		controlsEnabled = true
	end
	if self.controlsEnabled == controlsEnabled then
		return
	end
	self.controlsEnabled = controlsEnabled

	if not self.activeController then
		return
	end

	self:UpdateActiveControlModuleEnabled()
end

function ControlModule:Disable()
	self:Enable(false)
end

function ControlModule:SelectComputerMovementModule()
	local isMicroGamepad = false
	if userFlag5 then
		pcall(function()
			isMicroGamepad = UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad
		end)
	end

	if
		UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse
		and UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad
		and not isMicroGamepad
	then
		return nil, false
	end

	local v6 = ActionController
	local devComputerMovementMode = Players.LocalPlayer.DevComputerMovementMode

	if devComputerMovementMode == Enum.DevComputerMovementMode.UserChoice then
		if UserGameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove then
			v6 = ClickToMoveController
		end
	else
		v6 = v5[devComputerMovementMode]

		if not v6 and devComputerMovementMode ~= Enum.DevComputerMovementMode.Scriptable then
			warn("No character control module is associated with DevComputerMovementMode ", devComputerMovementMode)
		end
	end

	if v6 then
		return v6, true
	elseif devComputerMovementMode == Enum.DevComputerMovementMode.Scriptable then
		return nil, true
	end

	return nil, false
end

function ControlModule:SelectTouchModule()
	local v6
	local devTouchMovementMode = Players.LocalPlayer.DevTouchMovementMode
	if devTouchMovementMode == Enum.DevTouchMovementMode.UserChoice then
		v6 = v5[UserGameSettings.TouchMovementMode]
	else
		if devTouchMovementMode == Enum.DevTouchMovementMode.Scriptable then
			return nil, true
		end
		v6 = v5[devTouchMovementMode]
	end
	return v6, true
end

function ControlModule:calculateRawMoveVector(humanoid, vector3: Vector3)
	local currentCamera = Workspace.CurrentCamera
	if not currentCamera then
		return vector3
	end
	local cframe = currentCamera.CFrame

	if VRService.VREnabled and humanoid.RootPart then
		local estimatedVRTorsoFrame = self:GetEstimatedVRTorsoFrame()

		local offset = currentCamera.Focus.Position - cframe.Position
		if offset.Magnitude < 3 then
			cframe *= estimatedVRTorsoFrame
		else
			cframe = currentCamera.CFrame
				* (estimatedVRTorsoFrame.Rotation + estimatedVRTorsoFrame.Position * currentCamera.HeadScale)
		end
	end

	if humanoid:GetState() == Enum.HumanoidStateType.Swimming then
		if VRService.VREnabled then
			vector3 = Vector3.new(vector3.X, 0, vector3.Z)
			if vector3.Magnitude < 0.01 then
				return Vector3.new(0, 0, 0)
			end

			local v6 = 0
			if CameraRotationAction and CameraRotationAction.Enabled then
				v6 = -CameraRotationAction:GetState().Y / 2.31
			end
			local v7 = math.atan2(-vector3.X, -vector3.Z)
			local rx, ry, rz = cframe:ToEulerAnglesYXZ()
			local v8 = v7 + ry
			local cframe2 = CFrame.fromEulerAnglesYXZ(v6, v8, 0)
			return cframe2.LookVector
		end
		return cframe:VectorToWorldSpace(vector3)
	end

	local v6, v7
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()
	if r12 < 1 and r12 > -1 then
		v6 = r22
		v7 = r02
	else
		v6 = r00
		v7 = -r01 * math.sign(r12)
	end
	local v8 = math.sqrt(v6 * v6 + v7 * v7)
	return Vector3.new(
		(v6 * vector3.X + v7 * vector3.Z) / v8,
		0,
		(v6 * vector3.Z - v7 * vector3.X) / v8
	)
end

function ControlModule:initialize(data)
	self.data = data

	self:UpdateMovementMode()

	if not userFlag10 then
		ActionController.initializeActions(self.data)
	end
	if v then
		InputSlots.setupSlotActions(self.data.engineInterface.player, self.data.isServerAuthority, self.data.eventBus)
	end
end

function ControlModule:Update(data, p)
	assert(data.engineInterface.player)

	local controlModule = data.controlModule
	local controlModule2 = data.playerModule.ControlModule
	local engineInterface = data.engineInterface

	if userFlag10 then
		local humanoid = engineInterface.humanoid

		if engineInterface.characterChanged then
			self:OnCharacterChanged(humanoid)
		end

		if not (userFlag11 or humanoid) then
			return
		end
	else
		assert(engineInterface.character)

		if not (userFlag11 or self.humanoid) then
			return
		end
	end

	local enabled = controlModule2.Enabled
	if userFlag11 then
		controlModule.enabled = enabled
		if enabled ~= self.controlsEnabled then
			self.controlsEnabled = enabled
			self:UpdateActiveControlModuleEnabled()
		elseif not enabled then
			return
		end
	end

	if not enabled then
		controlModule.isJumping = false
		controlModule.moveVector = Vector2.new()
		controlModule.worldMoveVector = Vector3.new()
		ActionController.update(data)
		self.inputMoveVector = Vector3.new()
		if self.vehicleController then
			self.vehicleController:Update(Vector3.new(), true)
		end
		self:characterMove(data)
		return
	end

	if userFlag11 and not self.humanoid then
		return
	end

	ActionController.initializeActions(data)
	if userFlag11 and not (controlModule.actions.MoveAction and controlModule.actions.JumpAction) then
		return
	end

	if self.activeController and self.activeController.enabled and self.humanoid then
		ActionController.update(data)

		local clickToMoveController = self:GetClickToMoveController()
		clickToMoveController:Update(data, p)

		local v6 = Vector3.new(controlModule.moveVector.X, 0, -controlModule.moveVector.Y)

		if self.vehicleController then
			local v7, v8 = self.vehicleController:Update(v6, true)
			_ = v8
			v6 = v7
		end

		v6 = self:calculateRawMoveVector(self.humanoid, v6)

		self.inputMoveVector = v6
		if VRService.VREnabled then
			v6 = self:updateVRMoveVector(v6)
		end

		controlModule.worldMoveVector = v6
		self:characterMove(data)
	end
end

function ControlModule:characterMove(data)
	if userFlag11 and not self.humanoid then
		return
	end

	local controlModule = data.controlModule

	if v2 then
		if not data.isServerAuthority then
			if v and v4:isEnabled() then
				if not userFlag11 then
					InputReplication.writeInputToCS(Players.LocalPlayer, self)
				end
			else
				self.moveFunction(Players.LocalPlayer, controlModule.worldMoveVector, false)
				self.humanoid.Jump = controlModule.isJumping
			end
		end
	elseif not (userFlag4 and data.isServerAuthority) and not (v and v4:isEnabled()) then
		self.moveFunction(Players.LocalPlayer, controlModule.worldMoveVector, false)

		self.humanoid.Jump = controlModule.isJumping
	end
end

function ControlModule:updateVRMoveVector(p)
	local currentCamera = workspace.CurrentCamera

	local offset = currentCamera.Focus.Position - currentCamera.CFrame.Position
	local v6
	if userFlag then
		v6 = vrFirstPersonState.inFirstPerson
	else
		local v7 = false
		if offset.Magnitude < 5 then v7 = true end
		v6 = v7
	end

	if p.Magnitude == 0 and v6 and VRService.AvatarGestures and self.humanoid and not self.humanoid.Sit then
		local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
		local v7 = userCFrame.Rotation + userCFrame.Position * currentCamera.HeadScale

		local y = -0.7 * self.humanoid.RootPart.Size.Y / 2
		local v8 = currentCamera.CFrame * v7 * CFrame.new(0, y, 0)

		local offset2 = v8.Position - self.humanoid.RootPart.CFrame.Position
		local vector3 = Vector3.new(offset2.x, 0, offset2.z)

		if userFlag then
			local magnitude = (currentCamera.Focus.Position - currentCamera.CFrame.Position).Magnitude
			if magnitude > math.max(4 * currentCamera.HeadScale, 1) then
				return p
			end
		end
		return vector3
	end

	return p
end

function ControlModule:OnHumanoidSeated(active: boolean, vehicleSeat)
	if active then
		if vehicleSeat and vehicleSeat:IsA("VehicleSeat") then
			if not self.vehicleController then
				self.vehicleController = self.vehicleController.new()
			end
			self.vehicleController:Enable(true, vehicleSeat)
		end
	elseif self.vehicleController then
		self.vehicleController:Enable(false, vehicleSeat)
	end
end

if userFlag10 then
	function ControlModule:OnCharacterChanged(humanoid)
		self.humanoid = humanoid
		self:UpdateMovementMode()

		if not humanoid then
			return
		end
		if self.humanoidSeatedConn then
			self.humanoidSeatedConn:Disconnect()
			self.humanoidSeatedConn = nil
		end
		self.humanoidSeatedConn = humanoid.Seated:Connect(function(active, seatPart)
			self:OnHumanoidSeated(active, seatPart)
		end)
	end
else
	function ControlModule:OnCharacterAdded(instance)
		self.humanoid = instance:FindFirstChildOfClass("Humanoid")
		while not self.humanoid do
			instance.ChildAdded:wait()
			self.humanoid = instance:FindFirstChildOfClass("Humanoid")
		end

		if self.humanoidSeatedConn then
			self.humanoidSeatedConn:Disconnect()
			self.humanoidSeatedConn = nil
		end
		self.humanoidSeatedConn = self.humanoid.Seated:Connect(function(active, seatPart)
			self:OnHumanoidSeated(active, seatPart)
		end)

		self:UpdateMovementMode()
	end

	function ControlModule:OnCharacterRemoving(character)
		self.humanoid = nil

		self:UpdateMovementMode()
	end
end

function ControlModule:UpdateTouchGuiVisibility()
	local isTouch = self.humanoid
		and GuiService.TouchControlsEnabled
		and UserInputService.PreferredInput == Enum.PreferredInput.Touch
	if isTouch and not self.touchGui then
		self:CreateTouchGuiContainer()
	end

	if self.touchGui then
		self.touchGui.Enabled = not not isTouch
	end
end

function ControlModule:SwitchToController(activeControlModule)
	if not activeControlModule then
		if self.activeController then
			self.activeController:Enable(false)
		end
		self.activeController = nil
		self.activeControlModule = nil
		return
	end

	if not self.controllers[activeControlModule] then
		self.controllers[activeControlModule] = activeControlModule.new(self.data)
	end

	if self.activeController ~= self.controllers[activeControlModule] then
		if self.activeController then
			self.activeController:Enable(false)
		end
		self.activeController = self.controllers[activeControlModule]
		self.activeControlModule = activeControlModule

		self:UpdateActiveControlModuleEnabled()
	end
end

function ControlModule:UpdateMovementMode()
	self:UpdateTouchGuiVisibility()

	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		local touchModule, v6 = self:SelectTouchModule()
		if v6 and self.touchControlFrame then
			self:SwitchToController(touchModule)
		end
	else
		local computerMovementModule = self:SelectComputerMovementModule()
		self:SwitchToController(computerMovementModule)
	end
end

function ControlModule:CreateTouchGuiContainer()
	if not self.playerGui then
		return
	end

	if self.touchGui then
		self.touchGui:Destroy()
	end

	self.touchGui = Instance.new("ScreenGui")
	self.touchGui.Name = "TouchGui"
	self.touchGui.ResetOnSpawn = false
	self.touchGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	if v and userFlag7 then
		self.touchGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end

	self.touchGui.ClipToDeviceSafeArea = false

	self.touchControlFrame = Instance.new("Frame")
	self.touchControlFrame.Name = "TouchControlFrame"
	self.touchControlFrame.Size = UDim2.fromScale(1, 1)
	self.touchControlFrame.BackgroundTransparency = 1
	self.touchControlFrame.Parent = self.touchGui

	self.touchGui.Parent = self.playerGui
end

function ControlModule:CreateAbilitiesGuiContainer()
	if not self.playerGui then
		return
	end

	if self.abilitiesGui then
		self.abilitiesGui:Destroy()
	end

	self.abilitiesGui = Instance.new("ScreenGui")
	self.abilitiesGui.Name = "AbilitiesGui"
	self.abilitiesGui.ResetOnSpawn = false
	self.abilitiesGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	self.abilitiesGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	self.abilitiesGui.ClipToDeviceSafeArea = false

	self.abilitiesFrame = Instance.new("Frame")
	self.abilitiesFrame.Name = "AbilitiesFrame"
	self.abilitiesFrame.Size = UDim2.fromScale(1, 1)
	self.abilitiesFrame.BackgroundTransparency = 1
	self.abilitiesFrame.Parent = self.abilitiesGui

	self.abilitiesGui.Parent = self.playerGui
end

function ControlModule:GetClickToMoveController()
	if not self.controllers[ClickToMoveController] then
		self.controllers[ClickToMoveController] = ClickToMoveController.new()
	end
	return self.controllers[ClickToMoveController]
end

function ControlModule:ProcessInputs(player)
	if v then
		if not AvatarAbilitiesInterface.get(player):isEnabled() then
			if v2 then
				InputReplication.processPCSInputs(player)
			else
				InputReplication.SendInputToHumanoidForServerAuth(player)
			end
		end
	elseif v2 then
		InputReplication.processPCSInputs(player)
	else
		local character = player.Character
		if character == nil then
			return
		end
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid == nil then
			return
		end
		local inputContexts = player:FindFirstChild("InputContexts")
		if inputContexts == nil then
			return
		end
		local characterContext = inputContexts:FindFirstChild("CharacterContext")
		if characterContext == nil then
			return
		end

		local moveAction = characterContext.MoveAction
		local rotationAction = characterContext.RotationAction
		local jumpAction = characterContext.JumpAction

		local function isValidInput2D(vector2: Vector2): boolean -- 1 equivalent call inferred from this helper
			local v6 = vector2.X ~= vector2.X
				or vector2.Y ~= vector2.Y
				or vector2.X == math.huge
				or vector2.Y == math.huge
			return not v6
		end

		local function isValidInput3D(vector: Vector3): boolean -- 1 equivalent call inferred from this helper
			local v6 = vector.X ~= vector.X
				or vector.Y ~= vector.Y
				or vector.Z ~= vector.Z
				or vector.X == math.huge
				or vector.Y == math.huge
				or vector.Z == math.huge
			return not v6
		end

		local v6 = if moveAction ~= nil then moveAction:GetState() else Vector2.new(0, 0)
		local vector = player:GetCameraState().CFrame.LookVector

		if isValidInput2D(v6) and isValidInput3D(vector) and vector.Magnitude > 0 then -- inferred equivalent call
			if humanoid:GetState() ~= Enum.HumanoidStateType.Swimming then
				vector = Vector3.new(vector.X, 0, vector.Z).Unit
			end

			local unit = vector:Cross(Vector3.new(0, 1, 0)).Unit

			local v7 = vector * v6.Y + unit * v6.X
			humanoid:Move(v7)

			local state = rotationAction:GetState()
			if state then
				humanoid.AutoRotate = false

				if
					humanoid.SeatPart == nil
					and humanoid.RootPart ~= nil
					and not humanoid.Sit
					and not humanoid.RootPart:IsGrounded()
				then
					humanoid.RootPart.CFrame = CFrame.new(
						humanoid.RootPart.CFrame.Position,
						humanoid.RootPart.CFrame.Position + vector
					)
				end
			else
				humanoid.AutoRotate = true
			end
		end

		local jump = jumpAction ~= nil and jumpAction:GetState()
		humanoid.Jump = jump
	end
end

if RunService:IsClient() then
	return ControlModule.new()
end
return ControlModule