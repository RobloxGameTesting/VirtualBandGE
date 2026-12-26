local UserInputService = game:GetService("UserInputService")
local Config = require(script.Parent.Config)
local Core = require(script.Parent.Core)
local Sheet = require(script.Parent.Sheet)
local Motion = require(script.Parent.Motion)
local Button = require(script.Parent.Button)
local VB_UISound = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UISound"))
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local Inputs = {}
local function own(textButton) -- 4 equivalent calls inferred from this helper
	textButton:SetAttribute("VB_UISoundEnabled", false)
end

function Inputs.tabs(p, list, callback, options)
	local v = math.max(Config.TOUCH, Core.rowH())
	local result = Core.scroll(p, {
		Name = "Tabs",
		Size = UDim2.new(1, 0, 0, v + 2),
		ScrollBarThickness = 0,
	}, nil, true)
	for k, v2 in pairs(options or {}) do
		result[k] = v2
	end
	local frame = Core.new("Frame", result, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
	Core.list(frame, if Core.device == "phone" then 2 else 6, true)
	local frame2 = Core.new("Frame", result, {
		Name = "Bar",
		Size = fromOffset(0, 3),
		bg = "Accent",
		radius = "full",
		ZIndex = 3,
	})
	local textButtons = {}
	local v2
	local function move(p2)
		local v3 = textButtons[v2]
		if not v3 then
			frame2.Visible = false
			return
		end
		frame2.Visible = true
		local v4 = v3.AbsoluteSize.Y / v
		if v4 <= 0 then return end
		local v5 = (v3.AbsolutePosition.X - frame.AbsolutePosition.X) / v4
		local v6 = {
			Position = fromOffset(v5 + 10, v - 2),
			Size = fromOffset(math.max(8, v3.AbsoluteSize.X / v4 - 20), 3),
		}
		if p2 then
			for k, v7 in pairs(v6) do
				frame2[k] = v7
			end
		else
			Motion.to(frame2, 0.18, v6)
		end
	end
	local function set(value, value2)
		v2 = value
		for k, v3 in pairs(textButtons) do
			local v4 = k == value
			Sheet.tag(v3.Row.Label, "Tx", v4 and "Text" or "Muted")
			Sheet.tag(v3.Row.Icon, "Ic", v4 and "Accent" or "Muted")
			v3:SetAttribute("Selected", v4)
		end
		move(value2)
	end
	for i, item in ipairs(list) do
		local textButton = Core.new("TextButton", frame, {
			Name = "Tab_" .. tostring(item[1]),
			Size = UDim2.new(0, 0, 0, v),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = i,
		})
		local frame3 = Core.new("Frame", textButton, {
			Name = "Row",
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			pad = { 10, 0 },
		})
		Core.list(frame3, 7, true)
		Core.icon(frame3, item[3] or "", 20, "Muted", { LayoutOrder = 1 })
		Core.text(frame3, item[2], "button", { Name = "Label", tx = "Muted", LayoutOrder = 2 })
		textButton:SetAttribute("AccessibleName", item[2])
		own(textButton) -- inferred equivalent call

		textButton.Activated:Connect(function()
			if v2 ~= item[1] then
				VB_UISound.play("tab")
				set(item[1])
				callback(item[1])
			end
		end)
		textButton:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() move(true) end)
		textButtons[item[1]] = textButton
	end
	result:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() move(true) end)
	return set, result, textButtons
end

function Inputs.field(p, value, note, layoutOrder, icon)
	local box = Core.box(p, {
		Name = "Row_" .. (value or ""),
		LayoutOrder = layoutOrder or 0,
		bg = "Raised",
		radius = Config.RADIUS.card,
		pad = { 14, 8 },
	})
	box.BackgroundTransparency = 0
	Core.new("UISizeConstraint", box, {
		MinSize = Vector2.new(0, Core.rowH() + 16),
	})
	local box2 = Core.box(box, {
		Size = UDim2.new(1, -170, 0, 0),
		Position = fromScale(0, 0.5),
		AnchorPoint = Vector2.new(0, 0.5),
		Name = "Left",
	})
	if icon then
		Core.icon(box2, icon, 24, "Muted", {
			Position = UDim2.new(0, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
		})
	end
	local box3 = Core.box(box2, {
		Position = fromOffset(icon and 38 or 0, 0),
		Size = UDim2.new(1, icon and -38 or 0, 0, 0),
	})
	Core.list(box3, 1)
	Core.para(box3, value or "", "strong", { tx = "Text", Name = "Label", LayoutOrder = 1 })
	if note then Core.para(box3, note, "caption", { Name = "Note", LayoutOrder = 2 }) end
	local frame = Core.new("Frame", box, {
		Name = "Right",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = fromScale(1, 0.5),
		Size = fromOffset(160, Core.rowH()),
	})
	return box, frame
end

function Inputs.toggle(p, data)
	local field, v = Inputs.field(p, data.label, data.note, data.order, data.icon)
	local textButton = Core.new("TextButton", field, {
		Name = "Hit",
		Position = fromOffset(-14, -8),
		Size = UDim2.new(1, 28, 1, 16),
		ZIndex = 5,
	})
	textButton:SetAttribute("AccessibleName", data.label)
	own(textButton) -- inferred equivalent call

	local frame = Core.new("Frame", v, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = fromScale(1, 0.5),
		Size = fromOffset(54, 30),
		bg = "Sunk",
		radius = "full",
		line = "Line",
	})
	local frame2 = Core.new("Frame", frame, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = fromOffset(22, 22),
		bg = "Text",
		radius = "full",
	})
	local text = Core.text(v, "", "strong", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -64, 0.5, 0),
		tx = "Muted",
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local function show(p2)
		local v2 = data.get() == true
		local v3 = data.disabled and data.disabled()
		text.Text = v2 and "ON" or "OFF"
		Sheet.tag(text, "Tx", v2 and "Text" or "Muted")
		Sheet.tag(frame, "Bg", v2 and "Accent" or "Sunk")
		Sheet.tag(frame2, "Bg", v2 and "Surface" or "Text")
		local v4 = {
			Position = UDim2.new(v2 and 1 or 0, v2 and -26 or 4, 0.5, 0),
		}
		if p2 == true then
			frame2.Position = v4.Position
		else
			Motion.to(frame2, 0.14, v4)
		end

		local backgroundTransparency = if v3 then 0.6 else 0
		local textTransparency = if v3 then 0.5 else 0
		frame.BackgroundTransparency = backgroundTransparency
		text.TextTransparency = textTransparency
	end
	require(game.ReplicatedStorage.VB_ReactiveUI).bind(
		textButton,
		function(_, p2) Sheet.tag(field, "Bg", p2 and "RaisedHi" or "Raised") end
	)
	textButton.Activated:Connect(function()
		if not (data.disabled and data.disabled()) then
			data.set(data.get() ~= true)
			VB_UISound.play(data.get() == true and "on" or "off")
			show()
		end
	end)
	show(true)
	return show, field
end

local function holdRepeat(button, begin, fn, commit) -- 1 equivalent call inferred from this helper
	button.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
			and input.KeyCode ~= Enum.KeyCode.ButtonA
		then
			return
		end
		begin()
		fn()
		local flag = true
		local changedConnection
		task.delay(0.4, function()
			while flag and button.Parent do
				fn()
				task.wait(0.06)
			end
		end)
		changedConnection = input.Changed:Connect(function(p)
			if
				p == "UserInputState"
				and (
					input.UserInputState == Enum.UserInputState.End
					or input.UserInputState == Enum.UserInputState.Cancel
				)
			then
				flag = false
				changedConnection:Disconnect()
				commit()
			end
		end)
	end)
end
Inputs.holdRepeat = holdRepeat
local function none() end
local function say(data, p) -- 2 equivalent calls inferred from this helper
	return type(data.fmt) == "function" and data.fmt(p) or (data.fmt or "%g"):format(p)
end

function Inputs.stepper(p, data)
	local field, v = Inputs.field(p, data.label, data.note, data.order, data.icon)
	local rowH = Core.rowH()
	local text = Core.text(v, "", "strong", {
		Size = UDim2.new(1, -rowH * 2, 1, 0),
		Position = fromOffset(rowH, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	local function show() -- 2 equivalent calls inferred from this helper
		text.Text = say(data, data.get()) -- inferred equivalent call
	end
	for _, v2 in ipairs({ -1, 1 }) do
		local button = Button.button(v, {
			icon = v2 < 0 and "minus" or "plus",
			label = data.label .. (v2 < 0 and " less" or " more"),
			size = fromOffset(rowH, rowH),
			props = {
				AnchorPoint = Vector2.new(v2 < 0 and 0 or 1, 0),
				Position = fromScale(v2 < 0 and 0 or 1, 0),
			},
		})
		local begin = data.begin or none
		local function fn()
			data.set(math.clamp(data.get() + v2 * (data.step or 1), data.min, data.max))
			show() -- inferred equivalent call
		end
		local commit = data.commit or none
		holdRepeat(button, begin, fn, commit) -- inferred equivalent call
	end

	show() -- inferred equivalent call

	return show, field
end

function Inputs.slider(p, data)
	local box = Core.box(p, {
		Name = "Row_" .. data.label,
		LayoutOrder = data.order or 0,
		bg = "Raised",
		radius = Config.RADIUS.card,
		pad = { 14, 8 },
	})
	Core.text(box, data.label, "strong", {
		Name = "Label",
		Size = UDim2.new(0.7, 0, 0, 22),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local text = Core.text(box, "", "strong", {
		Size = UDim2.new(0.3, 0, 0, 22),
		Position = fromScale(0.7, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		tx = "Accent",
	})
	local textButton = Core.new("TextButton", box, {
		Name = "Hit",
		Position = fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, math.max(32, Core.rowH() - 8)),
	})
	textButton:SetAttribute("AccessibleName", data.label)
	local frame = Core.new("Frame", textButton, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 11, 0.5, 0),
		Size = UDim2.new(1, -22, 0, 8),
		bg = "Sunk",
		radius = "full",
		line = "LineSoft",
	})
	local frame2 = Core.new("Frame", frame, {
		Size = fromScale(0, 1),
		bg = "Accent",
		radius = "full",
	})
	local frame3 = Core.new("Frame", frame, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = fromScale(0, 0.5),
		Size = fromOffset(22, 22),
		bg = "Text",
		radius = "full",
		ZIndex = 3,
	})
	Core.line(frame3, "Surface", 3)
	local v = data.max - data.min
	local function show()
		local clamped = math.clamp((data.get() - data.min) / v, 0, 1)
		local v2 = data.mid and -data.min / v or 0
		local udim = fromScale(clamped, 0.5)
		local udim2 = fromScale(math.min(clamped, v2), 0)
		local udim3 = fromScale(math.abs(clamped - v2), 1)
		frame3.Position = udim
		frame2.Position = udim2
		frame2.Size = udim3
		text.Text = say(data, data.get()) -- inferred equivalent call
	end
	local function put(p2)
		p2 = math.clamp(math.floor(p2 / data.step + 0.5) * data.step, data.min, data.max)
		if math.abs(p2 - data.get()) > 1e-6 then
			data.set(p2)
			show()
			VB_UISound.play("slider")
		end
	end
	local function at(x) -- 2 equivalent calls inferred from this helper
		put(data.min + math.clamp((x - frame.AbsolutePosition.X) / math.max(1, frame.AbsoluteSize.X), 0, 1) * v)
	end
	textButton.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.DPadLeft then
			put(data.get() - data.step)
			if data.commit then data.commit() end
			return
		end
		if input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.DPadRight then
			put(data.get() + data.step)
			if data.commit then data.commit() end
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local scrollingFrame = box:FindFirstAncestorOfClass("ScrollingFrame")
		if scrollingFrame then scrollingFrame.ScrollingEnabled = false end
		if data.begin then data.begin() end
		at(input.Position.X) -- inferred equivalent call
		Motion.to(frame3, 0.1, { Size = fromOffset(26, 26) })
		local inputEndedConnection
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
			if
				input2 == input
				or input.UserInputType == Enum.UserInputType.MouseButton1
				and input2.UserInputType == Enum.UserInputType.MouseMovement
			then
				at(input2.Position.X) -- inferred equivalent call
			end
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
			if input2 ~= input then return end
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			if scrollingFrame then scrollingFrame.ScrollingEnabled = true end
			if frame3.Parent then Motion.to(frame3, 0.12, { Size = fromOffset(22, 22) }) end
			if data.commit then data.commit() end
		end)
	end)
	show()
	return show, box
end

function Inputs.segment(p, list, callback, options)
	local frame = Core.new("Frame", p, {
		Name = "Segment",
		Size = UDim2.new(1, 0, 0, Core.rowH()),
		bg = "Sunk",
		radius = Config.RADIUS.button,
		line = "LineSoft",
		pad = 3,
	})
	for k, v in pairs(options or {}) do
		frame[k] = v
	end
	local textButtons = {}
	local function set(value)
		for k, v in pairs(textButtons) do
			Sheet.tag(v, "Bg", k == value and "Accent" or "Sunk")
			Sheet.tag(v.Label, "Tx", k == value and "OnAccent" or "Muted")
		end
	end
	for i, item in ipairs(list) do
		local textButton = Core.new("TextButton", frame, {
			Size = fromScale(1 / #list, 1),
			Position = fromScale((i - 1) / #list, 0),
			bg = "Sunk",
			radius = Config.RADIUS.small,
		})
		Core.text(textButton, item[2], "button", {
			Name = "Label",
			Size = fromScale(1, 1),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
			tx = "Muted",
		})
		textButton:SetAttribute("AccessibleName", item[2])
		textButton.Activated:Connect(function()
			set(item[1])
			callback(item[1])
		end)
		own(textButton) -- inferred equivalent call

		textButton.Activated:Connect(function() VB_UISound.play("tab") end)
		textButtons[item[1]] = textButton
	end
	return set, frame
end

function Inputs.swatches(p, list, callback, p2)
	local touch = if Core.device == "pc" then 40 else Config.TOUCH
	local box = Core.box(p, p2)
	Core.list(box, 8, true, { Wraps = true })
	local textButtons = {}
	local function set(value)
		for k, v in pairs(textButtons) do
			v.UIStroke.Thickness = if k == value then 3 else 1
			Sheet.tag(v.UIStroke, "Ln", k == value and "Text" or "LineSoft")
			v.Icon.Visible = k == value
		end
	end
	for i, item in ipairs(list) do
		local textButton = Core.new("TextButton", box, {
			Name = "Swatch",
			Size = fromOffset(touch, touch),
			BackgroundColor3 = item[2],
			BackgroundTransparency = 0,
			radius = Config.RADIUS.button,
			line = "LineSoft",
			LayoutOrder = i,
		})
		Core.icon(textButton, "check", 22, "OnAccent", {
			AnchorPoint = Vector2.one / 2,
			Position = fromScale(0.5, 0.5),
			Visible = false,
		})
		textButton:SetAttribute("AccessibleName", item[3] or "colour")
		own(textButton) -- inferred equivalent call

		textButton.Activated:Connect(function() VB_UISound.play("tab") end)
		textButton.Activated:Connect(function()
			set(item[1])
			callback(item[1])
		end)
		textButtons[item[1]] = textButton
	end
	return set, box
end

function Inputs.input(input, data)
	local frame = Core.new("Frame", input, {
		Name = "Input",
		Size = data.size or UDim2.new(1, 0, 0, Core.rowH()),
		bg = "Sunk",
		radius = Config.RADIUS.button,
		line = "Line",
		LayoutOrder = data.order or 0,
	})
	for k, v in pairs(data.props or {}) do
		frame[k] = v
	end
	if data.icon then
		Core.icon(frame, data.icon, 20, "Muted", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
		})
	end
	local v = if data.icon then 40 else 12
	local textBox = Core.new("TextBox", frame, {
		Position = fromOffset(v, 0), Size = UDim2.new(1, -v - 10, 1, 0), Text = data.text or "", PlaceholderText = data.hint
			or "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, tx = "Text", PlaceholderColor3 = Config.COLOR.Muted,
	})
	Core.style(textBox, "body")
	textBox.Focused:Connect(function() Sheet.tag(frame.UIStroke, "Ln", "Accent") end)
	textBox.FocusLost:Connect(function(enterPressed)
		Sheet.tag(frame.UIStroke, "Ln", "Line")
		if data.on then data.on(textBox.Text, enterPressed) end
	end)
	if data.live then
		textBox:GetPropertyChangedSignal("Text"):Connect(function() data.live(textBox.Text) end)
	end
	return textBox, frame
end
return Inputs