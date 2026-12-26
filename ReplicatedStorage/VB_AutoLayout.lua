local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VBAutoLayout = {}

VBAutoLayout.CFG = {
	PC_SIZE = { 0.85, 1, 1.2 },
	TOUCH_SIZE = { 0.72, 0.86, 1 },
	PHONE_SIZE = { 0.8, 0.9, 1 },
	MIN_KEY = 50,
	MAX_ROWS = 3,
	MIN_ROW = 46,
	PC_MAX = 2.6,
	TALL = 600,
	TABLET_SHARE = 0.46,
	TABLET_SHARE_L = 0.6,
}
local cfg = VBAutoLayout.CFG

local lastTime = -math.huge
local isTouch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then lastTime = os.clock() end
end)
local function touching()
	local preferredInput = UserInputService.PreferredInput
	if preferredInput == Enum.PreferredInput.Gamepad then return false end
	if preferredInput == Enum.PreferredInput.Touch then return true end
	if isTouch then return true end
	if UserInputService.TouchEnabled and not (UserInputService.MouseEnabled or UserInputService.KeyboardEnabled) then
		return true
	end
	return UserInputService.TouchEnabled and os.clock() - lastTime < 6
end

function VBAutoLayout.isPhone()
	local currentCamera = workspace.CurrentCamera
	return currentCamera ~= nil
		and VBAutoLayout.screen({ AbsoluteSize = currentCamera.ViewportSize }).touch
		and currentCamera.ViewportSize.Y < cfg.TALL
end

function VBAutoLayout.screen(p)
	local v = p.AbsoluteSize.X
	local v2 = p.AbsoluteSize.Y
	local touch = touching()
	if RunService:IsStudio() then
		local v3, v4, v5 = string.match(
			tostring(ReplicatedStorage:GetAttribute("VB_LayoutTest") or ""),
			"^(%d+),(%d+),(%a+)$"
		)
		if v3 then
			v = tonumber(v3)
			v2 = tonumber(v4)
			touch = v5 == "touch"
		end
	end
	return { w = v, h = v2, touch = touch, tablet = touch and cfg.TALL <= v2 }
end

function VBAutoLayout.fit(data, data2)
	local w = data.w
	local h = data.h
	local size = data2.size or 2
	if w <= 0 or h <= 0 then return nil end
	local scale, width
	if data.touch and not data.tablet then
		scale = math.clamp((h - 38) / data2.h, 0.45, 2.2) * (cfg.PHONE_SIZE[size] or 1)
		width = (w - 8) / scale
	elseif data.touch then
		local v = size == 3
		local v2 = h - 8 - (if v then 14 else 68)
		if data.tablet then
			v2 = math.min(v2, h * (v and cfg.TABLET_SHARE_L or cfg.TABLET_SHARE))
		end
		local clamped = math.clamp(v2 / data2.h, 0.45, if v then 2.2 else 1.35)
		scale = clamped * (cfg.TOUCH_SIZE[size] or 1)
		width = (v and w - 4 or math.min(w * 0.98, 1500)) / clamped
	else
		scale = math.clamp(math.min(h * 0.4 / data2.h, w * 0.76 / data2.w), 0.7, cfg.PC_MAX) * (cfg.PC_SIZE[size] or 1)
		scale = math.max(math.min(scale, w * 0.98 / data2.w), 0.55)
		width = data2.w
	end
	local rows = 1
	if data.touch and data2.whites then
		rows = math.clamp(math.ceil(cfg.MIN_KEY * data2.whites / (width * scale)), 1, cfg.MAX_ROWS)
		local v = math.floor((data2.keysH or data2.h * 0.65) * scale / cfg.MIN_ROW)
		rows = math.max(1, math.min(rows, v))
	end
	return {
		scale = scale,
		width = width,
		rows = rows,
		letters = not data.touch,
		touch = data.touch,
		tablet = data.tablet,
	}
end

function VBAutoLayout.watch(instance, callback)
	local connections = {
		instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback),
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			callback()
			if UserInputService.TouchEnabled then
				task.delay(6.1, function()
					if instance.Parent then callback() end
				end)
			end
		end),
	}
	if RunService:IsStudio() then
		connections[3] = ReplicatedStorage:GetAttributeChangedSignal("VB_LayoutTest"):Connect(callback)
	end
	return function()
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

return VBAutoLayout