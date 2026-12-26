local StarterGui = game:GetService("StarterGui")

local flag = false

local CameraUI = {}

function CameraUI.setCameraModeToastEnabled(cameraModeToastEnabled: boolean)
	if not (cameraModeToastEnabled or flag) then
		return
	end

	if not flag then
		flag = true
	end

	if not cameraModeToastEnabled then
		CameraUI.setCameraModeToastOpen(false)
	end
end

function CameraUI.setCameraModeToastOpen(cameraModeToastOpen: boolean)
	assert(flag)

	if cameraModeToastOpen then
		StarterGui:SetCore("SendNotification", {
			Title = "Camera Control Enabled",
			Text = "Right click to toggle",
			Duration = 3,
		})
	end
end

return CameraUI