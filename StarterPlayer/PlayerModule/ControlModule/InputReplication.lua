local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local v = flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationD")
	or flagUtil.getUserFlag("UserPlayerScriptsCCLIntegrationDGA")
local userFlag = flagUtil.getUserFlag("UserControlModuleDisabledUpdate")
local StarterPlayer = game:GetService("StarterPlayer")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local Workspace = game:GetService("Workspace")
local AvatarAbilitiesInterface = require(script.Parent:WaitForChild("AvatarAbilitiesInterface"))
local userFlag2 = flagUtil.getUserFlag("UserAbilitiesUserInterfaceB")
local v2

if userFlag2 then
	v2 = "ControlState"
else
	v2 = "PlayerControlState"
end

local InputReplication = {}
InputReplication.__index = InputReplication

function InputReplication._calculatePlayerInputValues(player)
	local character = player.Character
	if character == nil then
		return Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), false
	end
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid == nil then
		return Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), false
	end
	local inputContexts = player:FindFirstChild("InputContexts")
	if inputContexts == nil then
		return Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), false
	end
	local characterContext = inputContexts:FindFirstChild("CharacterContext")
	if characterContext == nil then
		return Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), false
	end
	local moveAction = characterContext.MoveAction
	local rotationAction = characterContext:FindFirstChild("RotationAction")
	local state = rotationAction ~= nil and rotationAction:GetState()

	local function isValidInput2D(vector2: Vector2): boolean -- 1 equivalent call inferred from this helper
		local v3 = vector2.X ~= vector2.X or vector2.Y ~= vector2.Y or vector2.X == math.huge or vector2.Y == math.huge
		return not v3
	end

	local function isValidInput3D(vector: Vector3): boolean -- 1 equivalent call inferred from this helper
		local v3 = vector.X ~= vector.X
			or vector.Y ~= vector.Y
			or vector.Z ~= vector.Z
			or vector.X == math.huge
			or vector.Y == math.huge
			or vector.Z == math.huge
		return not v3
	end

	local v3 = if moveAction ~= nil then moveAction:GetState() else Vector2.new(0, 0)
	local vector = player:GetCameraState().CFrame.LookVector

	if isValidInput2D(v3) and isValidInput3D(vector) and vector.Magnitude > 0 then -- inferred equivalent call
		if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Swimming then
			vector = Vector3.new(vector.X, 0, vector.Z).Unit
		end

		local unit = vector:Cross(Vector3.new(0, 1, 0)).Unit

		return vector * v3.Y + unit * v3.X, vector, state
	end

	return Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), false
end

function InputReplication.CloneInputsIfAbsent(parent)
	if parent:FindFirstChild("InputContexts") then
		return
	end
	local clone = StarterPlayer.PlayerModule.InputContexts:Clone()
	clone.CharacterContext.Enabled = true
	clone.CameraContext.Enabled = true
	clone.Parent = parent
end

function InputReplication.FireCustomInputs(instance)
	local inputContexts = instance:FindFirstChild("InputContexts")
	if not inputContexts then
		return
	end
	local characterContext = inputContexts:FindFirstChild("CharacterContext")
	if not characterContext then
		return
	end
	local cameraContext = inputContexts:FindFirstChild("CameraContext")
	if not cameraContext then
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

function InputReplication.SendInputToCCLCharacter(instance)
	if not instance then
		return
	end
	local v3 = AvatarAbilitiesInterface.get(instance)
	local inputContexts = instance:FindFirstChild("InputContexts")
	if not inputContexts then
		return
	end
	local characterContext = inputContexts:FindFirstChild("CharacterContext")
	if not characterContext then
		return
	end

	for _, ability in v3:GetAbilities() do
		local child = characterContext:FindFirstChild(ability .. "Action")
		if child then
			v3:SendInput(ability, child:GetState())
		end
	end
	local playerInputValues, v4, v5 = InputReplication._calculatePlayerInputValues(instance)
	v3:SendInput("Move", playerInputValues)
	v3:SendInput("CameraLookDirection", v4)
	v3:SendInput("CameraRelativeRotation", v5)
end

function InputReplication.SendInputToHumanoidForServerAuth(player)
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
	local jumpAction = characterContext.JumpAction

	local playerInputValues, v3, v4 = InputReplication._calculatePlayerInputValues(player)
	humanoid:Move(playerInputValues)
	humanoid.AutoRotate = not v4

	if
		v4
		and humanoid.SeatPart == nil
		and humanoid.RootPart ~= nil
		and not humanoid.Sit
		and not humanoid.RootPart:IsGrounded()
	then
		humanoid.RootPart.CFrame = CFrame.new(humanoid.RootPart.CFrame.Position, humanoid.RootPart.CFrame.Position + v3)
	end

	local jump = jumpAction ~= nil and jumpAction:GetState()
	humanoid.Jump = jump
end

function InputReplication.setupPlayerControlState(object)
	object:AddVector3Field("Move", Vector3.new(0, 0, 0), 1)
	object:AddBoolField("Jump", false)
	object:AddBoolField("RotateToLookDirection", false)
	object:AddUnitVector3Field("LookDirection", Vector3.new(0, 0, 1))
end

function InputReplication.watchForPlayerControlState(player)
	local function watchCharacter(character) -- 1 equivalent call inferred from this helper
		local function onPCSAdded(child)
			if child:IsA(v2) then
				InputReplication.setupPlayerControlState(child)
			end
		end
		local firstChildOfClass = character:FindFirstChildOfClass(v2)
		if firstChildOfClass then
			InputReplication.setupPlayerControlState(firstChildOfClass)
		end
		character.ChildAdded:Connect(onPCSAdded)
	end
	if player.Character then
		watchCharacter(player.Character) -- inferred equivalent call
	end
	player.CharacterAdded:Connect(watchCharacter)
end

function InputReplication.createPlayerControlState(owner)
	local function createForCharacter(character) -- 1 equivalent call inferred from this helper
		if userFlag2 then
			if character:FindFirstChildOfClass(v2) then
				return
			end
		elseif character:FindFirstChild(v2) then
			return
		end

		local instance = Instance.new(v2)
		instance.Owner = owner
		instance.Parent = character
		InputReplication.setupPlayerControlState(instance)
	end
	if owner.Character then
		createForCharacter(owner.Character) -- inferred equivalent call
	end
	owner.CharacterAdded:Connect(createForCharacter)
end

function InputReplication.writeInputToCS(player, p)
	assert(not userFlag)
	local data = p.data

	local character = player.Character
	if not character then
		return
	end
	local v3
	if userFlag2 then
		v3 = character:FindFirstChildOfClass(v2)
	else
		v3 = character:FindFirstChild(v2)
	end
	if not v3 then
		return
	end
	local humanoid = p.humanoid
	if not humanoid then
		return
	end
	local isJumping = data.controlModule.isJumping
	local worldMoveVector = data.controlModule.worldMoveVector

	local isCameraRelative = UserGameSettings.RotationType == Enum.RotationType.CameraRelative
	local lookVector = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.LookVector or Vector3.new(0, 0, 1)
	local vector3 = Vector3.new(lookVector.X, 0, lookVector.Z)
	local lookDirection = if vector3.Magnitude > 0.001 then vector3.Unit else Vector3.new(0, 0, 1)
	local v4 = {
		Move = worldMoveVector,
		RotateToLookDirection = isCameraRelative,
		LookDirection = lookDirection,
	}
	if not (v and AvatarAbilitiesInterface.get(player):isEnabled()) then
		v4.Jump = isJumping
	end
	v3:UpdateFields(v4)
end

function InputReplication.processPCSInputs(player)
	local character = player.Character
	if character == nil then
		return
	end
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid == nil then
		return
	end
	local v3
	if userFlag2 then
		v3 = character:FindFirstChildOfClass(v2)
	else
		v3 = character:FindFirstChild(v2)
	end
	if v3 == nil then
		return
	end
	local state = v3:GetState()
	v3 = state.Move
	local jump = state.Jump
	local rotateToLookDirection = state.RotateToLookDirection
	local lookDirection = state.LookDirection
	if v3 then
		humanoid:Move(v3)
	end
	humanoid.AutoRotate = not rotateToLookDirection
	if
		rotateToLookDirection
		and lookDirection ~= nil
		and humanoid.RootPart ~= nil
		and not humanoid.Sit
		and humanoid.SeatPart == nil
		and not humanoid.RootPart:IsGrounded()
	then
		humanoid.RootPart.CFrame = CFrame.new(
			humanoid.RootPart.CFrame.Position,
			humanoid.RootPart.CFrame.Position + lookDirection
		)
	end
	humanoid.Jump = jump or false
end

return InputReplication