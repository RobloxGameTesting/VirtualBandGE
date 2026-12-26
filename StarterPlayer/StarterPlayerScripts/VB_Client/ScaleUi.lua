local UiKit = require(script.Parent.UiKit)
local Theme = require(script.Parent.Theme)
local Scales = require(script.Parent.Scales)
local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local VB_Layout = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Layout"))

local ScaleUi = {}
local v

if UiKit.dropDown then
	v = 44
else
	v = 34
end
local v2 = { v + 1, 2 * v + 6, 3 * v + 11 }
local v3 = 4 * v + 11 + 18

function ScaleUi.build(data)
	local panel = data.panel
	local gui = data.gui

	local scaleWindow = UiKit.newPopup(panel, UDim2.new(0, data.side, 0, 44), 100, v3)
	scaleWindow.Name = "ScaleWindow"
	scaleWindow.AnchorPoint = Vector2.new(0, 1)
	scaleWindow.Size = UDim2.new(1, -data.side, 0, v3)
	scaleWindow.ZIndex = 25
	scaleWindow.Active = true

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromOffset(8, 8)
	frame.Size = UDim2.new(1, -16, 1, -16)
	frame.ZIndex = 26
	frame.Parent = scaleWindow

	local readout = UiKit.newLabel(frame, "SCALE: OFF", UDim2.new(0, 4, 0, 0), UDim2.new(1, -124, 0, v - 4), 27)
	readout.Name = "Readout"
	local button = UiKit.button({
		parent = frame,
		name = "ScaleOff",
		text = "OFF",
		pos = UDim2.new(1, -118, 0, 0),
		size = UDim2.fromOffset(66, v - 4),
		z = 27,
	})
	local button2 = UiKit.button({
		parent = frame,
		name = "ScaleClose",
		icon = "x",
		iconSize = 24,
		pos = UDim2.new(1, -46, 0, 0),
		size = UDim2.fromOffset(46, v - 4),
		z = 27,
	})

	local buttons = {}
	for i, root in ipairs(Scales.ROOTS) do
		local sharp = root.sharp
		local button3 = UiKit.button({
			parent = frame, name = "Root" .. root.sharp, text = sharp, visual = "note",
			pos = UDim2.new((i - 1) / 12, 0, 0, v2[1]), size = UDim2.new(1 / 12, -3, 0, v - 1),
			z = 27,
		})
		buttons[i] = button3
		button3.btn.Activated:Connect(function() Scales.set(i - 1, nil) end)
	end

	local buttons2 = {}
	local v4 = {}
	local buttonsById = {}
	local v5 = Scales.groupIndexOf(Scales.id)
	local count = #Scales.GROUPS
	local function showGroup(p)
		v5 = p
		for i, v6 in ipairs(v4) do
			v6.Visible = i == p
		end
		for i, v6 in ipairs(buttons2) do
			v6.setOn(i == p)
		end
	end
	for i, group in ipairs(Scales.GROUPS) do
		local button3 = UiKit.button({
			parent = frame, name = "Group" .. group.name, text = group.name, visual = "tab",
			pos = UDim2.new((i - 1) / count, 0, 0, v2[2]), size = UDim2.new(1 / count, -3, 0, v - 1),
			z = 27,
		})
		buttons2[i] = button3
		button3.btn.Activated:Connect(function() showGroup(i) end)

		local frame2 = Instance.new("Frame")
		frame2.Name = "Chips" .. group.name
		frame2.BackgroundTransparency = 1
		frame2.Position = UDim2.fromOffset(0, v2[3])
		frame2.Size = UDim2.new(1, 0, 0, v)
		frame2.ZIndex = 27
		frame2.Visible = false
		frame2.Parent = frame
		v4[i] = frame2
		local count2 = #group.scales
		for j, scale in ipairs(group.scales) do
			local button4 = UiKit.button({
				parent = frame2, name = scale.id, text = scale.name,
				pos = UDim2.new((j - 1) / count2, 0, 0, 0), size = UDim2.new(1 / count2, -3, 1, 0),
				z = 28,
			})
			buttonsById[scale.id] = button4
			local v6 = scale
			button4.btn.Activated:Connect(function() Scales.set(nil, v6.id) end)
		end
	end

	button.btn.Activated:Connect(function() Scales.disable() end)
	button2.btn.Activated:Connect(function() scaleWindow.Visible = false end)

	local frame2 = VB_UI.new("Frame", data.settingsList, {
		Name = "ScaleRow",
		Size = UDim2.new(1, 0, 0, 48),
		LayoutOrder = 55,
	})
	local button3 = VB_UI.button(frame2, {
		name = "Scale",
		text = "Scale",
		icon = "note",
		size = UDim2.fromScale(1, 1),
	})

	local function place() -- 3 equivalent calls inferred from this helper
		local scale = data.uiScale.Scale
		if scale <= 0 then return end
		local total = 44
		local v6 = panel.AbsolutePosition.Y - gui.AbsolutePosition.Y
		local v7 = v6 + (total - v3) * scale
		if v7 < 4 then total += (4 - v7) / scale end
		scaleWindow.Position = UDim2.new(0, data.side, 0, total)
	end
	scaleWindow:GetPropertyChangedSignal("Visible"):Connect(function()
		VB_Layout.setToolExtra("scale", scaleWindow.Visible and v3 - 44 or 0)
		if scaleWindow.Visible then
			place() -- inferred equivalent call
		end
	end)
	panel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		if scaleWindow.Visible then
			place() -- inferred equivalent call
		end
	end)
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if scaleWindow.Visible then
			place() -- inferred equivalent call
		end
	end)

	local function refresh()
		local enabled = Scales.enabled
		VB_UI.setButton(button3, {
			text = enabled and Scales.label() or "Scales",
			kind = enabled and "primary" or "normal",
		})
		button.setOn(not enabled)
		if enabled then
			local joined = table.concat(Scales.noteList(), " ")
			if Scales.id == "chromatic" then joined = "all 12 notes" end
			readout.Text = Scales.label() .. "  |  " .. joined
		else
			readout.Text = "Scales: pick a root, a family, then a scale"
		end
		for i, v6 in ipairs(buttons) do
			v6.setOn(enabled and i - 1 == Scales.root)
		end
		for k, v6 in pairs(buttonsById) do
			v6.setOn(enabled and k == Scales.id)
		end
	end
	Scales.onChange(function()
		if Scales.enabled then
			local groupIndex = Scales.groupIndexOf(Scales.id)
			if groupIndex ~= v5 then showGroup(groupIndex) end
		end
		refresh()
	end)
	showGroup(v5)
	refresh()

	return { win = scaleWindow, btn = button3, refresh = refresh }
end

return ScaleUi