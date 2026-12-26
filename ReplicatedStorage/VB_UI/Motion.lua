local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)

local Motion = {}
function Motion.reduced()
	local localPlayer = Players.LocalPlayer
	return GuiService.ReducedMotionEnabled
		or ReplicatedStorage:GetAttribute("VB_UIReducedMotion") == true
		or localPlayer ~= nil and localPlayer:GetAttribute("VB_UIReducedMotion") == true
end
local object = setmetatable({}, { __mode = "k" })
function Motion:to(duration, goal, p, p2)
	if object[self] then object[self]:Cancel() end
	if Motion.reduced() or duration <= 0 then
		for k, v in pairs(goal) do
			self[k] = v
		end
		return nil
	else
		local tween = TweenService:Create(
			self,
			TweenInfo.new(duration, p or Enum.EasingStyle.Quint, p2 or Enum.EasingDirection.Out),
			goal
		)
		object[self] = tween
		tween:Play()
		return tween
	end
end

local v = {}
local connection
local function step(dt)
	dt = math.min(dt, 0.05)
	for k, callback in pairs(v) do
		local success, result = pcall(callback, dt)
		if not success or result then v[k] = nil end
	end
	if next(v) == nil then
		connection:Disconnect()
		connection = nil
	end
end
function Motion.follow(key, fn)
	v[key] = fn
	connection = connection or RunService.RenderStepped:Connect(step)
end
function Motion.unfollow(key)
	v[key] = nil
end
function Motion.spring(p, total, p2, callback)
	if Motion.reduced() then
		callback(p2)
		return
	end
	local total2 = 0
	local v2 = Config.MOTION.spring * 2 * math.pi
	local damping = Config.MOTION.damping
	Motion.follow(p, function(p3): boolean
		total2 += (-(v2 * v2) * (total - p2) - 2 * damping * v2 * total2) * p3
		total += total2 * p3
		if math.abs(total - p2) < 0.02 and math.abs(total2) < 0.5 then
			callback(p2)
			return true
		end
		callback(total)
		return false
	end)
end
return Motion