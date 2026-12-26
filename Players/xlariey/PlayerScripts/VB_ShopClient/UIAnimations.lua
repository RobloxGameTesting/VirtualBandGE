local TweenService = game:GetService("TweenService")

local UIAnimations = {}

UIAnimations.FAST = 0.12
UIAnimations.MED = 0.18
UIAnimations.SLOW = 0.25

local object = setmetatable({}, { __mode = "k" })

local function infoOf(duration, p, direction): TweenInfo -- 1 equivalent call inferred from this helper
	return TweenInfo.new(duration, p or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
end

function UIAnimations.play(instance, duration, goal, p, p2)
	local v = object[instance]
	if not v then
		v = {}
		object[instance] = v
	end
	for k in pairs(goal) do
		local v2 = v[k]
		if v2 then
			v2:Cancel()
			v[k] = nil
		end
	end
	local tween = TweenService:Create(instance, infoOf(duration, p, p2), goal) -- inferred equivalent call
	for k in pairs(goal) do
		v[k] = tween
	end
	tween.Completed:Once(function()
		for k in pairs(goal) do
			if v[k] == tween then v[k] = nil end
		end
	end)
	tween:Play()
	return tween
end

function UIAnimations.cancelTree(ancestor)
	for k, v in pairs(object) do
		if k == ancestor or k:IsDescendantOf(ancestor) then
			for k2, v2 in pairs(v) do
				v2:Cancel()
				v[k2] = nil
			end
		end
	end
end

function UIAnimations.scaleOf(parent)
	local v = parent:FindFirstChildOfClass("UIScale")
	if not v then
		v = Instance.new("UIScale")
		v.Parent = parent
	end
	return v
end

function UIAnimations.feedback(p)
	require(game.ReplicatedStorage.VB_Theme).decorateButton(p)
	return p
end
return UIAnimations