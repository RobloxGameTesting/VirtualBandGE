local CameraInput = require(script.Parent:WaitForChild("CameraInput"))
local CameraUI = require(script.Parent:WaitForChild("CameraUI"))
local CameraUtils = require(script.Parent:WaitForChild("CameraUtils"))

local lastTogglePan = false
local lastTime = tick()

local flag = false
local togglePan = false
local lastValue = false

CameraUI.setCameraModeToastEnabled(false)

return function(flag2: boolean)
	local togglePan2 = CameraInput.getTogglePan()

	if flag2 and togglePan2 ~= lastTogglePan then
		flag = true
	end

	if lastTogglePan ~= togglePan2 or tick() - lastTime > 3 then
		local v = togglePan2 and tick() - lastTime < 3

		CameraUI.setCameraModeToastOpen(v)

		if togglePan2 then
			flag = false
		end
		lastTime = tick()
		lastTogglePan = togglePan2
	end

	if flag2 ~= lastValue then
		if flag2 then
			togglePan = CameraInput.getTogglePan()
			CameraInput.setTogglePan(true)
		elseif not flag then
			CameraInput.setTogglePan(togglePan)
		end
	end

	if flag2 then
		if CameraInput.getTogglePan() then
			CameraUtils.setMouseIconOverride("rbxasset://textures/Cursors/CrossMouseIcon.png")
			CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
		else
			CameraUtils.restoreMouseIcon()
			CameraUtils.restoreMouseBehavior()
		end

		CameraUtils.setRotationTypeOverride(Enum.RotationType.CameraRelative)
	elseif CameraInput.getTogglePan() then
		CameraUtils.setMouseIconOverride("rbxasset://textures/Cursors/CrossMouseIcon.png")
		CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCenter)
		CameraUtils.setRotationTypeOverride(Enum.RotationType.MovementRelative)
	elseif CameraInput.getHoldPan() then
		CameraUtils.restoreMouseIcon()
		CameraUtils.setMouseBehaviorOverride(Enum.MouseBehavior.LockCurrentPosition)
		CameraUtils.setRotationTypeOverride(Enum.RotationType.MovementRelative)
	else
		CameraUtils.restoreMouseIcon()
		CameraUtils.restoreMouseBehavior()
		CameraUtils.restoreRotationType()
	end

	lastValue = flag2
end