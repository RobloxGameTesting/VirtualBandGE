local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local GuiService = game:GetService("GuiService")

local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local userFlag = flagUtil.getUserFlag("UserPSTextboxResetCameraInput")
local userFlag2 = flagUtil.getUserFlag("UserPlayerScriptsSupportTVRemoteKeycodes")

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local CameraContext = InputContexts:WaitForChild("CameraContext")

local CameraRotationAction = CameraContext:WaitForChild("CameraRotationAction")
local CameraZoomAction = CameraContext:WaitForChild("CameraZoomAction")

local GamepadBinding = CameraRotationAction:WaitForChild("GamepadBinding")
local microGamepadBinding

if userFlag2 then
	microGamepadBinding = CameraRotationAction:WaitForChild("MicroGamepadBinding")
end

local MouseBinding = CameraRotationAction:WaitForChild("MouseBinding")
local TrackpadBinding = CameraRotationAction:WaitForChild("TrackpadBinding")

local CameraToggleAction = CameraContext:WaitForChild("CameraToggleAction")
local CameraPanActiveAction = CameraContext:WaitForChild("CameraPanActiveAction")

local lastCameraYInvertValue = 1

local function updateCameraYInvert()
	local cameraYInvertValue = UserGameSettings:GetCameraYInvertValue()
	if cameraYInvertValue == lastCameraYInvertValue then
		return
	end
	lastCameraYInvertValue = cameraYInvertValue
	for _, inputBinding in CameraRotationAction:GetChildren() do
		if inputBinding:IsA("InputBinding") then
			local vector2Scale = inputBinding.Vector2Scale
			inputBinding.Vector2Scale = Vector2.new(vector2Scale.X, -vector2Scale.Y)
		end
	end
end

local function updateGamepadCameraSensitivity() -- 1 equivalent call inferred from this helper
	GamepadBinding.Scale = UserGameSettings.GamepadCameraSensitivity
	if userFlag2 and microGamepadBinding then
		microGamepadBinding.Scale = UserGameSettings.GamepadCameraSensitivity
	end
end

local function updateMouseCameraSensitivity() -- 1 equivalent call inferred from this helper
	local mouseSensitivity = UserGameSettings.MouseSensitivity
	MouseBinding.Scale = mouseSensitivity
	TrackpadBinding.Scale = mouseSensitivity
end

UserGameSettings:GetPropertyChangedSignal("GamepadCameraSensitivity"):Connect(updateGamepadCameraSensitivity)
updateGamepadCameraSensitivity() -- inferred equivalent call

UserGameSettings:GetPropertyChangedSignal("MouseSensitivity"):Connect(updateMouseCameraSensitivity)
updateMouseCameraSensitivity() -- inferred equivalent call

updateCameraYInvert()

local function adjustTouchPitchSensitivity(rotation: Vector2)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return rotation
	end

	local eulerAnglesYXZ = currentCamera.CFrame:ToEulerAnglesYXZ()

	if rotation.Y * eulerAnglesYXZ >= 0 then
		return rotation
	end

	local v = 1 - (math.abs(eulerAnglesYXZ) * 2 / math.pi) ^ 0.75

	local y = v * 0.75 + 0.25

	return Vector2.new(1, y) * rotation
end

local CameraInput = {}

local v = 0

local function incPanInputCount()
	v = math.max(0, v + 1)
end

local function decPanInputCount()
	v = math.max(0, v - 1)
end

local function resetPanInputCount() -- 1 equivalent call inferred from this helper
	v = 0
end

function CameraInput.getRotationActivated(): boolean
	return v > 0 or CameraRotationAction:GetState().Magnitude > 0
end

function CameraInput.getPanActivated(): boolean
	return v > 0
end

function CameraInput.getRotation(p)
	updateCameraYInvert()
	local rotation = CameraRotationAction:GetState() * p
	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		rotation = adjustTouchPitchSensitivity(rotation)
	end
	return rotation
end

function CameraInput.getZoomDelta(delta)
	return CameraZoomAction:GetState() * delta
end

CameraPanActiveAction.Pressed:Connect(incPanInputCount)
CameraPanActiveAction.Released:Connect(decPanInputCount)

local lastInputEnabled = false

function CameraInput.setInputEnabled(inputEnabled)
	if lastInputEnabled == inputEnabled then
		return
	end
	lastInputEnabled = inputEnabled
	resetPanInputCount() -- inferred equivalent call

	if lastInputEnabled then
		CameraZoomAction.Enabled = true
		CameraRotationAction.Enabled = true

		CameraPanActiveAction.Enabled = true
	else
		CameraZoomAction.Enabled = false
		CameraRotationAction.Enabled = false

		CameraPanActiveAction.Enabled = false
	end
end

function CameraInput.getInputEnabled()
	return lastInputEnabled
end

UserInputService.WindowFocused:Connect(resetPanInputCount)
UserInputService.WindowFocusReleased:Connect(resetPanInputCount)
GuiService.MenuOpened:Connect(resetPanInputCount)
if userFlag then
	UserInputService.TextBoxFocusReleased:Connect(resetPanInputCount)
end

local pressed = false
local togglePan = false
local lastTime = 0

function CameraInput.getHoldPan()
	return pressed
end

function CameraInput.getTogglePan()
	return togglePan
end

function CameraInput.getPanning()
	return togglePan or pressed
end

function CameraInput.setTogglePan(togglePan2: boolean)
	togglePan = togglePan2
end

local flag = false

CameraToggleAction.Pressed:Connect(function()
	pressed = true
	lastTime = tick()
end)

CameraToggleAction.Released:Connect(function()
	pressed = false
	if tick() - lastTime < 0.3 and (togglePan or UserInputService:GetMouseDelta().Magnitude < 2) then
		togglePan = not togglePan
	end
end)

function CameraInput.enableCameraToggleInput()
	if flag then
		return
	end
	flag = true

	pressed = false
	togglePan = false

	CameraToggleAction.Enabled = true
end

function CameraInput.disableCameraToggleInput()
	if not flag then
		return
	end
	flag = false

	CameraToggleAction.Enabled = false
end

return CameraInput