local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local VBReactiveUI = {}
local object = setmetatable({}, { __mode = "k" })

local VB_UISound = require(ReplicatedStorage:WaitForChild("VB_UISound"))
local v = { primary = true, good = true, danger = true }
local function reduced() -- 1 equivalent call inferred from this helper
	local localPlayer = Players.LocalPlayer
	return ReplicatedStorage:GetAttribute("VB_UIReducedMotion") == true
		or ReplicatedStorage:GetAttribute("VB_UIReactiveEnabled") == false
		or localPlayer and localPlayer:GetAttribute("VB_UIReducedMotion") == true
end
VBReactiveUI.reduced = reduced

local valuesByKey = {}
local function usable(instance)
	if not instance.Interactable or instance:GetAttribute("Disabled") then return false end
	local parent = instance
	while parent do
		if parent:IsA("GuiObject") and not parent.Visible or parent:IsA("LayerCollector") and not parent.Enabled then
			return false
		end
		parent = parent.Parent
	end
	return instance:IsDescendantOf(game)
end
function VBReactiveUI.animate(instance, p, goal, p2)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new((p2 or reduced()) and 0 or p, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), -- inferred equivalent call
		goal
	)
	tween:Play()
	return tween
end
local function defaultVisual(instance, p, p2, p3)
	local referenceButtonFace = instance:FindFirstChild("ReferenceButtonFace")
	if not referenceButtonFace then return end
	referenceButtonFace.BackgroundColor3 = p2 and Color3.fromRGB(16, 9, 6) or Color3.fromRGB(255, 230, 173)
	VBReactiveUI.animate(referenceButtonFace, if p2 then 0.05 else 0.14, {
		BackgroundTransparency = if p2 then 0.76 elseif p then 0.89 else 1,
	}, p3)
	local uiStroke = referenceButtonFace:FindFirstChildOfClass("UIStroke")
	if uiStroke then
		VBReactiveUI.animate(uiStroke, 0.12, {
			Transparency = if p then 0.18 else 1,
		}, p3)
	end
end
function VBReactiveUI.bind(button, render)
	if not button:IsA("GuiButton") then return end
	local v2 = object[button]
	if v2 then
		if render and v2.render ~= render then
			v2.render = render
			v2.paint(true)
		end
		return
	end
	local v3 = {
		render = render or defaultVisual,
	}
	object[button] = v3
	local connections = {}
	local function unwatch() -- 3 equivalent calls inferred from this helper
		valuesByKey[button] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end
	local function paint(p)
		local down = v3.input ~= nil or v3.forced == true
		local hot = down or v3.hover or v3.focus or false
		if not p and hot == v3.hot and down == v3.down then return end
		v3.hot = hot
		v3.down = down
		if hot and not valuesByKey[button] then
			valuesByKey[button] = v3
			local parent = button
			while parent do
				local v4 = if parent:IsA("GuiObject") then "Visible" else parent:IsA("LayerCollector") and "Enabled"
				if v4 then
					table.insert(connections, parent:GetPropertyChangedSignal(v4):Connect(function()
						if not usable(button) then v3.clear() end
					end))
				end
				parent = parent.Parent
			end
		elseif not hot then
			unwatch() -- inferred equivalent call
		end
		v3.render(button, hot, down, p)
	end
	v3.paint = paint
	function v3.clear()
		v3.input = nil
		v3.forced = false
		v3.hover = false
		v3.focus = false
		unwatch() -- inferred equivalent call

		if button.Parent then
			paint(true)
		else
			v3.down = false
			v3.hot = false
		end
	end
	button.MouseEnter:Connect(function()
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and usable(button) then
			v3.hover = true
			paint()
			if button:GetAttribute("VB_UISoundEnabled") ~= false then VB_UISound.play("hover") end
		end
	end)
	button.MouseLeave:Connect(function()
		v3.hover = false
		if v3.input and v3.input.UserInputType == Enum.UserInputType.MouseButton1 then
			v3.input = nil
		end
		paint()
	end)
	button.SelectionGained:Connect(function()
		if usable(button) then
			v3.focus = true
			paint()
		end
	end)
	button.SelectionLost:Connect(function()
		v3.focus = false
		paint()
	end)
	button.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
			and input.KeyCode ~= Enum.KeyCode.ButtonA
		then
			return
		end
		if v3.input or not usable(button) then return end
		if input.UserInputType == Enum.UserInputType.Touch then v3.hover = false end
		v3.input = input
		paint()
	end)
	button.InputEnded:Connect(function(input)
		if v3.input == input then
			v3.input = nil
			paint()
		end
	end)
	button:GetAttributeChangedSignal("Disabled"):Connect(function()
		if button:GetAttribute("Disabled") then v3.clear() end
	end)
	button:GetPropertyChangedSignal("Interactable"):Connect(function()
		if not button.Interactable then v3.clear() end
	end)
	button.AncestryChanged:Connect(function()
		if valuesByKey[button] then v3.clear() end
	end)
	button.Activated:Connect(function()
		if button:GetAttribute("VB_UISoundEnabled") ~= false and usable(button) then
			VB_UISound.play(v[button:GetAttribute("Kind")] and "primary" or "click")
		end
	end)
	button.Destroying:Connect(function()
		unwatch() -- inferred equivalent call
		object[button] = nil
	end)
end
function VBReactiveUI.press(key, p)
	if not object[key] then VBReactiveUI.bind(key) end
	local v2 = object[key]
	if v2 then
		v2.forced = p and usable(key) or false
		v2.paint()
	end
end
function VBReactiveUI.reset(ancestor)
	for k, v2 in valuesByKey do
		if not ancestor or k == ancestor or k:IsDescendantOf(ancestor) then v2.clear() end
	end
end
UserInputService.InputEnded:Connect(function(input)
	for _, v2 in valuesByKey do
		if
			v2.input
			and (
				v2.input == input
				or input.UserInputType == Enum.UserInputType.MouseButton1
				and v2.input.UserInputType == input.UserInputType
			)
		then
			v2.input = nil
			v2.paint()
		end
	end
end)
UserInputService.WindowFocusReleased:Connect(function() VBReactiveUI.reset() end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function() VBReactiveUI.reset() end)
return VBReactiveUI