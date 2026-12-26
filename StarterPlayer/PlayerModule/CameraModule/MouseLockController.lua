local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")

local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local CameraContext = InputContexts:WaitForChild("CameraContext")
local MouseLockSwitchAction = CameraContext:WaitForChild("MouseLockSwitchAction")

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local gameSettings = UserSettings().GameSettings

local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))

local userFlag = flagUtil.getUserFlag("UserFixStuckShiftLock")

local MouseLockController = {}
MouseLockController.__index = MouseLockController

function MouseLockController.new()
	local object = setmetatable({}, MouseLockController)

	object.isMouseLocked = false
	object.savedMouseCursor = nil
	object.enabled = false

	object.mouseLockToggledEvent = Instance.new("BindableEvent")

	gameSettings.Changed:Connect(function(p)
		if p == "ControlMode" or p == "ComputerMovementMode" then
			object:UpdateMouseLockAvailability()
		end
	end)

	Players.LocalPlayer:GetPropertyChangedSignal("DevEnableMouseLock"):Connect(function()
		object:UpdateMouseLockAvailability()
	end)

	Players.LocalPlayer:GetPropertyChangedSignal("DevComputerMovementMode"):Connect(function()
		object:UpdateMouseLockAvailability()
	end)

	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		object:UpdateMouseLockAvailability()
	end)

	object:UpdateMouseLockAvailability()

	MouseLockSwitchAction.Pressed:Connect(function()
		object:OnMouseLockToggled()
	end)

	return object
end

function MouseLockController:GetIsMouseLocked()
	return self.isMouseLocked
end

function MouseLockController:GetBindableToggleEvent()
	return self.mouseLockToggledEvent.Event
end

function MouseLockController:GetMouseLockOffset(): Vector3
	return Vector3.new(1.75, 0, 0)
end

function MouseLockController:UpdateMouseLockAvailability()
	local devEnableMouseLock = Players.LocalPlayer.DevEnableMouseLock
	local devComputerMovementMode = Players.LocalPlayer.DevComputerMovementMode
	local isScriptable = devComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
	local isMouseLockSwitch = gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
	local isClickToMove = gameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove
	local isKeyboardAndMouse = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	local v = isKeyboardAndMouse and devEnableMouseLock and isMouseLockSwitch and not isClickToMove and not isScriptable

	if v ~= self.enabled then
		self:EnableMouseLock(v)
	end
end

function MouseLockController:OnMouseLockToggled()
	self.isMouseLocked = not self.isMouseLocked

	if self.isMouseLocked then
		local cursorImage = script:FindFirstChild("CursorImage")
		if cursorImage and cursorImage:IsA("StringValue") and cursorImage.Value then
			CameraUtils.setMouseIconOverride(cursorImage.Value)
		else
			if cursorImage then
				cursorImage:Destroy()
			end
			local cursorImage2 = Instance.new("StringValue")
			assert(cursorImage2, "")
			cursorImage2.Name = "CursorImage"
			cursorImage2.Value = "rbxasset://textures/MouseLockedCursor.png"
			cursorImage2.Parent = script
			CameraUtils.setMouseIconOverride("rbxasset://textures/MouseLockedCursor.png")
		end
	else
		CameraUtils.restoreMouseIcon()
	end

	self.mouseLockToggledEvent:Fire()
end

function MouseLockController:IsMouseLocked()
	return self.enabled and self.isMouseLocked
end

function MouseLockController:EnableMouseLock(enabled: boolean)
	if enabled == self.enabled then
		return
	end

	self.enabled = enabled
	if self.enabled then
		MouseLockSwitchAction.Enabled = true
	else
		CameraUtils.restoreMouseIcon()

		MouseLockSwitchAction.Enabled = false

		if userFlag then
			if self.isMouseLocked then
				self.isMouseLocked = false
				self.mouseLockToggledEvent:Fire()
			end
		else
			if self.isMouseLocked then
				self.mouseLockToggledEvent:Fire()
			end

			self.isMouseLocked = false
		end
	end
end

return MouseLockController