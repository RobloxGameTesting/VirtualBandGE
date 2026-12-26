local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local CommonUtils = require(script.Parent:WaitForChild("CommonUtils"))
local Types = require(script.Parent.Types)

local flagUtil = CommonUtils.get("FlagUtil")
local v = flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationD")
	or flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationDGA")
local v2 = flagUtil.getUserFlag("UserPlayerScriptsPlayerControlState2")
	or flagUtil.getUserFlag("UserPlayerScriptsPlayerControlState2GA")
local userFlag = flagUtil.getUserFlag("UserAbilitiesUserInterfaceB")
local userFlag2 = flagUtil.getUserFlag("UserControlModuleDisabledUpdate")
local userFlag3 = flagUtil.getUserFlag("UserPlayerModuleEngineAPI")

local AvatarAbilitiesInterface = require(script.Parent:WaitForChild("ControlModule")
	:WaitForChild("AvatarAbilitiesInterface"))
local v3

if v then
	v3 = AvatarAbilitiesInterface.get(Players.LocalPlayer)
end
local v4

if userFlag then
	v4 = "ControlState"
else
	v4 = "PlayerControlState"
end

local InputSampler = ({})
InputSampler.__index = InputSampler

function InputSampler.new()
	local self = setmetatable({
		controlData = { enabled = true, isJumping = false, worldMoveVector = Vector3.new(0, 0, 0) },
	}, InputSampler)

	return self
end

function InputSampler:Update(data)
	if not userFlag2 then
		return
	end

	local player = data.engineInterface.player
	if not player then
		return
	end

	if v2 then
		local character = if userFlag3 then data.engineInterface.character else player.Character
		if not character then
			return
		end
		local v5
		if userFlag then
			v5 = character:FindFirstChildOfClass(v4)
		else
			v5 = character:FindFirstChild(v4)
		end
		if not v5 then
			return
		end
		local v6

		if userFlag3 then
			v6 = data.engineInterface.humanoid
		else
			v6 = character:FindFirstChildOfClass("Humanoid")
		end
		if not v6 then
			return
		end

		local isCameraRelative = UserGameSettings.RotationType == Enum.RotationType.CameraRelative
		local lookVector = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or Vector3.new(0, 0, 1)
		local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
		local lookDirection

		if vector3.Magnitude > 0.001 then
			lookDirection = vector3.Unit
		else
			lookDirection = Vector3.new(0, 0, 1)
		end
		local v7 = {
			RotateToLookDirection = isCameraRelative,
			LookDirection = lookDirection,
		}
		if data.controlModule.enabled or self.controlData.enabled then
			v7.Move = data.controlModule.worldMoveVector
			if not (v3 and v3:isEnabled()) then
				v7.Jump = data.controlModule.isJumping
			end
		end

		self.controlData.enabled = data.controlModule.enabled
		self.controlData.isJumping = data.controlModule.isJumping
		self.controlData.worldMoveVector = data.controlModule.worldMoveVector

		v5:UpdateFields(v7)
	elseif data.isServerAuthority then
		local inputContexts = player:FindFirstChild("InputContexts")
		if not inputContexts then
			return
		end
		local characterContext = inputContexts:FindFirstChild("CharacterContext")
		if not characterContext then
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
end

return InputSampler