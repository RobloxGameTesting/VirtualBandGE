local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local State = require(script.Parent.State)
local UiKit = require(script.Parent.UiKit)
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local VBEasyEdit = {}
VBEasyEdit.MIN = 0.5
VBEasyEdit.MAX = 1.8
VBEasyEdit.STEP = 0.1

local function saved(key) -- 1 equivalent call inferred from this helper
	local easy = type(State.easy) == "table" and State.easy or nil
	return easy and type(easy.pos) == "table" and easy.pos[key] or nil
end
local function rectOf(data, list, p, p2)
	local v = list and list[3] or 1
	local v2 = math.min(data.w * v, p)
	local v3 = math.min(data.h * v, p2)
	return
		math.clamp(data.x + (list and list[1] or 0) * p, v2 / 2, p - v2 / 2),
		math.clamp(data.y + (list and list[2] or 0) * p2, v3 / 2, p2 - v3 / 2),
		v2,
		v3
end
local function put(data, list, p, p2)
	local v, v2, v3, v4 = rectOf(data, list, p, p2)
	data.gui.AnchorPoint = Vector2.one / 2
	local gui = data.gui
	local gui2 = data.gui
	gui.Size, gui2.Position = UDim2.fromOffset(v3, v4), UDim2.fromOffset(v, v2)
end
function VBEasyEdit.place(key, list, p, p2, p3)
	local v = p3 or saved(key) or {} -- inferred equivalent call
	for _, item in ipairs(list) do
		put(item, v[item.id], p, p2)
	end
end

local fn
function VBEasyEdit.isOpen(): boolean
	return fn ~= nil
end
function VBEasyEdit.close()
	if fn then fn(false) end
end
function VBEasyEdit.start(key, instance, callback)
	VBEasyEdit.close()

	local pairs2 = pairs
	local easy = type(State.easy) == "table" and State.easy or nil

	local valuesByKey = {}

	for k, v in pairs2(easy and type(easy.pos) == "table" and easy.pos[key] or nil or {}) do
		valuesByKey[k] = table.clone(v)
	end
	local v = {}
	local textButtonsById = {}
	local id
	local textButton = VB_UI.new("TextButton", instance, {
		Name = "EasyEdit",
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 200,
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.55,
	})
	local v2 = VB_UI.playBar(textButton, {})
	local frame = v2.frame
	local frame2 = v2.frame
	local frame3 = v2.frame
	frame.AnchorPoint, frame2.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 2)
	frame3.ZIndex = 260
	local button, button2

	local function draw()
		local v3, v4, v5 = callback()
		VBEasyEdit.place(key, v3, v4, v5, valuesByKey)
		for _, v6 in ipairs(v3) do
			local v7 = textButtonsById[v6.id]
			local match = id == v6.id
			v7.Size, v7.Position = v6.gui.Size, v6.gui.Position
			v7.BackgroundTransparency = if match then 0.55 else 1
			local uiStroke = v7.UIStroke
			local uiStroke2 = v7.UIStroke
			local thickness = if match then 4 else 2
			local transparency = if match then 0 else 0.35
			uiStroke.Thickness = thickness
			uiStroke2.Transparency = transparency
			v7.ZIndex = if match then 230 else 210
		end
		VB_UI.setButton(button.btn, { disabled = not id })
		VB_UI.setButton(button2.btn, { disabled = not id })
	end
	local function entry(id2) -- 2 equivalent calls inferred from this helper
		valuesByKey[id2] = valuesByKey[id2] or { 0, 0, 1 }
		return valuesByKey[id2]
	end
	local function resize(p) -- 2 equivalent calls inferred from this helper
		if not id then return end
		local v3 = entry(id) -- inferred equivalent call
		v3[3] = math.clamp(math.round((v3[3] + p) * 10) / 10, VBEasyEdit.MIN, VBEasyEdit.MAX)
		draw()
	end
	fn = function(p)
		fn = nil
		for _, connection in ipairs(v) do
			connection:Disconnect()
		end
		textButton:Destroy()
		if p then
			for k, v3 in pairs(valuesByKey) do
				if math.abs(v3[1]) < 0.002 and math.abs(v3[2]) < 0.002 and v3[3] == 1 then
					valuesByKey[k] = nil
				end
			end
			State.easy = type(State.easy) == "table" and State.easy or {}
			local clone = table.clone(type(State.easy.pos) == "table" and State.easy.pos or {})
			clone[key] = next(valuesByKey) and valuesByKey or nil
			State.easy.pos = clone
			State.changed()
		end
		local v3, v4, v5 = callback()
		VBEasyEdit.place(key, v3, v4, v5)
	end
	v2.button({
		id = "Cancel",
		text = "Cancel",
		icon = "close",
		order = 1,
		on = function() VBEasyEdit.close() end,
	})
	button = v2.button({
		id = "Smaller",
		text = "Smaller",
		icon = "minus",
		order = 2,
		on = function()
			resize(-VBEasyEdit.STEP) -- inferred equivalent call
		end,
	})
	button2 = v2.button({
		id = "Bigger",
		text = "Bigger",
		icon = "plus",
		order = 3,
		on = function()
			resize(VBEasyEdit.STEP) -- inferred equivalent call
		end,
	})
	v2.button({
		id = "Reset",
		text = "Reset all",
		icon = "refresh",
		order = 4,
		on = function()
			table.clear(valuesByKey)
			id = nil
			draw()
		end,
	})
	v2.button({
		id = "Done",
		text = "Save",
		icon = "check",
		kind = "primary",
		order = 5,
		on = function()
			if fn then
				fn(true)
				VB_UI.toast("Buttons saved", "good")
			end
		end,
	})

	local v3 = callback()
	for _, v4 in ipairs(v3) do
		local textButton2 = VB_UI.new("TextButton", textButton, {
			Name = "Move_" .. v4.id,
			Text = "",
			AutoButtonColor = false,
			AnchorPoint = Vector2.one / 2,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			radius = 12,
		})
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Color, uiStroke.ApplyStrokeMode = Color3.new(1, 1, 1), Enum.ApplyStrokeMode.Border
		uiStroke.Parent = textButton2
		textButtonsById[v4.id] = textButton2
		textButton2.InputBegan:Connect(function(input)
			if not UiKit.isTap(input.UserInputType) then return end
			local ownerKey = UiKit.ownerKey(input)
			local v5, v6, v7 = callback()
			local v8
			for _, v9 in ipairs(v5) do
				if v9.id == v4.id then v8 = v9 end
			end
			id = v4.id
			draw()
			local v9 = instance.AbsoluteSize.X / math.max(1, v6)
			local v10, v11 = rectOf(v8, valuesByKey[v4.id], v6, v7)
			local position = input.Position
			local inputEndedConnection
			local inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
				if not UiKit.ownsMove(ownerKey, input2) then return end
				local v12 = entry(v4.id) -- inferred equivalent call
				local v13 = v12[3]
				local v14 = math.min(v8.w * v13, v6)
				local v15 = math.min(v8.h * v13, v7)
				local clamped = math.clamp(v10 + (input2.Position.X - position.X) / v9, v14 / 2, v6 - v14 / 2)
				local clamped2 = math.clamp(v11 + (input2.Position.Y - position.Y) / v9, v15 / 2, v7 - v15 / 2)
				local v16 = math.round((clamped - v8.x) / v6 * 1000) / 1000
				local v17 = math.round((clamped2 - v8.y) / v7 * 1000) / 1000
				v12[1] = v16
				v12[2] = v17
				draw()
			end)
			inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
				if UiKit.ownsEnd(ownerKey, input2) then
					inputChangedConnection:Disconnect()
					inputEndedConnection:Disconnect()
				end
			end)
			local v12 = #v + 1
			local v13 = #v + 2
			v[v12] = inputChangedConnection
			v[v13] = inputEndedConnection
		end)
	end
	v[#v + 1] = instance:GetPropertyChangedSignal("Visible"):Connect(function()
		if not instance.Visible then VBEasyEdit.close() end
	end)
	v[#v + 1] = instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		task.defer(function()
			if fn then draw() end
		end)
	end)
	draw()
end

return VBEasyEdit