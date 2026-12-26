local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local UiKit = {}
local VB_ReactiveUI = require(game:GetService("ReplicatedStorage").VB_ReactiveUI)
local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local color = VB_UI.config.COLOR

local screen = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_AutoLayout")).screen
UiKit.dropDown = UserInputService.TouchEnabled or screen({ AbsoluteSize = Vector2.zero }).touch

UiKit.GREY = color.Raised

UiKit.RADIUS = VB_UI.config.RADIUS.button
UiKit.OUTLINE = 1
UiKit.LIFT = 3

function UiKit.isTap(p): boolean
	return p == Enum.UserInputType.Touch or p == Enum.UserInputType.MouseButton1
end
local isTap = UiKit.isTap

function UiKit.ownerKey(input)
	if input.UserInputType == Enum.UserInputType.Touch then return input end
	return input.UserInputType
end
function UiKit.ownsEnd(p, p2): boolean
	return p ~= nil and UiKit.ownerKey(p2) == p
end
function UiKit.ownsMove(a, b): boolean
	if a == nil then return false end
	if a == Enum.UserInputType.MouseButton1 then
		return b.UserInputType == Enum.UserInputType.MouseMovement
	end
	return b == a
end

local object = setmetatable({}, { __mode = "k" })
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch and not object[input] then
		object[input] = os.clock()
	end
end)
UserInputService.InputEnded:Connect(function(input) object[input] = nil end)
function UiKit.isFreshTap(input): boolean
	if input.UserInputType ~= Enum.UserInputType.Touch then return true end
	if input.UserInputState ~= Enum.UserInputState.Begin then return false end
	local v = object[input]
	return v == nil or os.clock() - v < 0.1
end
function UiKit.ownerAlive(input)
	if input == nil then return false end
	if input == Enum.UserInputType.MouseButton1 then
		return game:GetService("UserInputService"):IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	end
	local userInputState = input.UserInputState
	return userInputState ~= Enum.UserInputState.End and userInputState ~= Enum.UserInputState.Cancel
end

local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })
local object4 = setmetatable({}, { __mode = "k" })
local object5 = setmetatable({}, { __mode = "k" })

function UiKit.setPressed(button, pressed)
	local v = object2[button]
	if not v then return end
	v.pressed = pressed
	v.paint(button, pressed, pressed)
	if button:IsA("GuiButton") then VB_ReactiveUI.press(button, pressed) end
end

function UiKit.style(button, options)
	options = options or {}
	local radius = options.radius or UiKit.RADIUS
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, radius)
	uiCorner.Parent = button

	local outline = Instance.new("UIStroke")
	outline.Name = "Outline"
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	outline.Thickness = UiKit.OUTLINE
	outline.Color = Theme.skin().outline
	outline.Parent = button
	object3[outline] = true

	local shade = Instance.new("UIGradient")
	shade.Name = "Shade"
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(222, 222, 222))
	shade.Parent = button

	local zIndex = button.ZIndex
	local shine = Instance.new("Frame")
	shine.Name = "Shine"
	shine.Size = UDim2.fromScale(1, 1)
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BackgroundTransparency = 1
	shine.BorderSizePixel = 0
	shine.ZIndex = zIndex
	shine.Active = false
	shine.Parent = button
	local uiCorner2 = Instance.new("UICorner")
	uiCorner2.CornerRadius = UDim.new(0, radius)
	uiCorner2.Parent = shine

	local side = Instance.new("UIShadow")
	side.Name = "Side"
	local udim = UDim.new()
	local color2 = Color3.fromRGB(10, 8, 7)
	side.BlurRadius = udim
	side.Transparency = 0.25
	side.Color = color2
	side.Offset = UDim2.fromOffset(0, UiKit.LIFT)
	side.Parent = button

	local function paint(_, p, p2)
		VB_ReactiveUI.animate(shine, if p2 then 0.05 else 0.12, {
			BackgroundTransparency = if p2 then 0.8 elseif p then 0.9 else 1,
		})
		side.Offset = UDim2.fromOffset(0, p2 and 0 or UiKit.LIFT)
	end
	object2[button] = { paint = paint, pressed = false }
	if button:IsA("GuiButton") then VB_ReactiveUI.bind(button, paint) end
	return shade
end

function UiKit.pinOutline(instance, p)
	local outline = instance:FindFirstChild("Outline")
	if outline and outline:IsA("UIStroke") then
		object3[outline] = nil
		outline.Color = p or Theme.SKINS[Theme.DEFAULT_FOR.guitar].outline
	end
end

function UiKit.mk(parent, text, backgroundColor, position, size, zIndex)
	local textButton = Instance.new("TextButton")
	textButton.Text = text
	textButton.BackgroundColor3 = backgroundColor
	textButton.BackgroundTransparency = 0
	textButton.BorderSizePixel = 0
	textButton.AutoButtonColor = false
	textButton.TextColor3 = Color3.new(1, 1, 1)
	textButton.FontFace = VB_UI.font("body", "Bold")
	textButton.TextScaled = true
	textButton.Position = position
	textButton.Size = size
	textButton.ZIndex = zIndex or 1
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = 17
	uiTextSizeConstraint.MinTextSize = 9
	uiTextSizeConstraint.Parent = textButton
	textButton.Parent = parent
	UiKit.style(textButton)
	return textButton
end

function UiKit.rect(parent, name, backgroundColor, size, position, p, zIndex)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundColor3 = backgroundColor
	frame.BorderSizePixel = 0
	frame.Size = size
	frame.Position = position
	frame.AnchorPoint = p or Vector2.zero
	frame.ZIndex = zIndex or 1
	frame.Parent = parent
	return frame
end

function UiKit.newLabel(parent, text, position, size, zIndex)
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Text = text
	textLabel.FontFace = VB_UI.font("body", "Bold")
	textLabel.TextScaled = true
	textLabel.TextColor3 = Theme.skin().text
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Position = position
	textLabel.Size = size
	textLabel.ZIndex = zIndex or 1
	local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
	uiTextSizeConstraint.MaxTextSize = 17
	uiTextSizeConstraint.MinTextSize = 9
	uiTextSizeConstraint.Parent = textLabel
	textLabel.Parent = parent
	object5[textLabel] = true
	return textLabel
end

local object6 = setmetatable({}, { __mode = "k" })

function UiKit.newPopup(parent, position, xOffset, yOffset)
	local frame = Instance.new("Frame")
	if UiKit.dropDown then
		frame.AnchorPoint = Vector2.new(0, 0)
		frame.Position = UDim2.new(position.X.Scale, position.X.Offset, 0, 46)
	else
		frame.AnchorPoint = Vector2.new(0, 1)
		frame.Position = position
	end
	frame.Size = UDim2.fromOffset(xOffset, yOffset)
	frame.BackgroundColor3 = Theme.skin().popupBg
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.ZIndex = 20
	frame.Parent = parent
	VB_UI.corner(frame, VB_UI.config.RADIUS.window)
	local uiStroke = Instance.new("UIStroke")
	local popupLine = Theme.skin().popupLine
	uiStroke.Thickness = 1
	uiStroke.Color = popupLine
	uiStroke.Transparency = 0.3
	uiStroke.Parent = frame
	VB_UI.shadow(frame)
	object6[frame] = uiStroke
	return frame
end

function UiKit.newModal(parent, p)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position, frame.Size = UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.62, 0.6)
	frame.BackgroundColor3 = Theme.skin().popupBg
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.ZIndex = 30
	frame.Parent = parent
	VB_UI.corner(frame, VB_UI.config.RADIUS.window)
	local uiStroke = Instance.new("UIStroke")
	local popupLine = Theme.skin().popupLine
	uiStroke.Thickness = 1
	uiStroke.Color = popupLine
	uiStroke.Transparency = 0.3
	uiStroke.Parent = frame
	VB_UI.shadow(frame)
	object6[frame] = uiStroke
	local uiSizeConstraint = Instance.new("UISizeConstraint")
	uiSizeConstraint.MaxSize = Vector2.new(820, 520)
	uiSizeConstraint.Parent = frame
	local label = UiKit.newLabel(frame, p, UDim2.fromOffset(18, 6), UDim2.new(1, -80, 0, 40), 31)
	label.FontFace = VB_UI.font("title", "Bold")
	label.UITextSizeConstraint.MaxTextSize = 26
	local button = UiKit.button({
		parent = frame,
		name = "Close",
		icon = "x",
		pos = UDim2.new(1, -52, 0, 6),
		size = UDim2.fromOffset(44, 40),
		iconSize = 20,
		z = 31,
	})
	button.btn:SetAttribute("AccessibleName", "Close")
	button.btn.Activated:Connect(function() frame.Visible = false end)
	return frame
end

local v = { x = "close", gear = "settings", tuning = "sliders", tone = "amp" }
function UiKit.icon(p, key, list, value)
	local icon = VB_UI.icon(p, v[key] or key, value or 24, nil, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = p.ZIndex + 2,
		Name = "Icon_" .. key,
		Active = false,
	})
	local v2 = #list + 1
	list[v2] = { inst = icon, prop = "ImageColor3" }
	return icon
end

function UiKit.button(props)
	Theme.skin()
	local textButton = Instance.new("TextButton")
	textButton.Name = props.name or props.text or props.value or "Button"
	textButton.Text = ""
	textButton.AutoButtonColor = false
	textButton.BackgroundColor3 = Color3.new(1, 1, 1)
	textButton.BorderSizePixel = 0
	textButton.Position, textButton.Size = props.pos or UDim2.new(), props.size
	if props.anchor then textButton.AnchorPoint = props.anchor end
	textButton.ZIndex = props.z or 1
	textButton.Parent = props.parent
	local style = UiKit.style(textButton, { radius = props.radius })
	textButton.Shine.ZIndex = textButton.ZIndex + 1

	local v2 = {
		btn = textButton,
		role = props.role or "base",
		on = false,
		grad = style,
		labels = {},
		parts = {},
		extra = {},
	}
	object4[textButton] = v2

	local function label(name, position, size, maxTextSize, p, hint)
		local textLabel = Instance.new("TextLabel")
		textLabel.Name = name
		textLabel.BackgroundTransparency = 1
		textLabel.FontFace = VB_UI.font("body", hint and "Medium" or "Bold")
		textLabel.TextScaled = true
		textLabel.TextXAlignment = p or Enum.TextXAlignment.Center
		textLabel.Position = position
		textLabel.Size = size
		textLabel.ZIndex = textButton.ZIndex + 2
		textLabel.Active = false
		local uiTextSizeConstraint = Instance.new("UITextSizeConstraint")
		uiTextSizeConstraint.MaxTextSize = maxTextSize
		uiTextSizeConstraint.MinTextSize = 9
		uiTextSizeConstraint.Parent = textLabel
		textLabel.Parent = textButton
		v2.labels[#v2.labels + 1] = { inst = textLabel, hint = hint }
		return textLabel
	end

	if props.caption then
		local v3 = 10
		if props.icon then
			local icon = UiKit.icon(textButton, props.icon, v2.parts, 22)
			icon.Position = UDim2.new(0, 23, 0.5, 0)
			v3 = 44
		end
		local label_2 = label(
			"Caption",
			UDim2.new(0, v3, 0, 3),
			UDim2.new(1, -v3 - 8, 0.36, 0),
			14,
			Enum.TextXAlignment.Left,
			true
		)
		label_2.Text = props.caption
		v2.valueLabel = label(
			"Value",
			UDim2.new(0, v3, 0.42, 0),
			UDim2.new(1, -v3 - 8, 0.5, 0),
			18,
			Enum.TextXAlignment.Left
		)
		v2.valueLabel.Text = props.value or ""
	elseif props.icon and not props.text then
		v2.iconHolder = UiKit.icon(textButton, props.icon, v2.parts, props.iconSize or 24)
		v2.iconHolder.Position = UDim2.fromScale(0.5, 0.5)
	else
		local v3 = props.hint ~= nil
		v2.mainLabel = label(
			"Main",
			UDim2.new(0, 6, 0, v3 and 3 or 0),
			UDim2.new(1, -12, v3 and 0.58 or 1, v3 and 0 or -2),
			18
		)
		v2.mainLabel.Text = props.text or ""
		if v3 then
			local label_2 = label("Hint", UDim2.new(0, 6, 0.56, 0), UDim2.new(1, -12, 0.34, 0), 14, nil, true)
			label_2.Text = props.hint
		end
	end

	function v2.setText(text)
		if v2.mainLabel then v2.mainLabel.Text = text end
	end
	function v2.setValue(text)
		if v2.valueLabel then v2.valueLabel.Text = text end
	end
	function v2.setIcon(icon)
		if v2.iconHolder then v2.iconHolder:Destroy() end
		for i = #v2.parts, 1, -1 do
			v2.parts[i] = nil
		end
		v2.iconHolder = UiKit.icon(textButton, icon, v2.parts, props.iconSize or 24)
		v2.iconHolder.Position = UDim2.fromScale(0.5, 0.5)
		v2.repaint()
	end
	function v2.repaint()
		textButton:SetAttribute("VB_UISelected", v2.on == true)
		local skin = Theme.skin()
		local v3, v4
		if v2.role == "gold" then
			if v2.on then
				v3 = skin.accentTop
				v4 = skin.accentBottom
			else
				v3 = skin.buttonTop
				v4 = skin.buttonBottom
			end
		elseif v2.role == "danger" then
			v3 = skin.dangerTop
			v4 = skin.dangerBottom
		elseif v2.on then
			v3 = skin.accentTop
			v4 = skin.accentBottom
		else
			v3 = skin.buttonTop
			v4 = skin.buttonBottom
		end
		if props.visual == "tab" and not v2.on then
			v3 = skin.popupBg
			v4 = skin.popupBg
		end
		if props.visual == "note" and not v2.on then
			v3 = skin.buttonBottom
			v4 = skin.buttonBottom
		end
		v2.grad.Color = ColorSequence.new(v3, v4)
		local outline = textButton:FindFirstChild("Outline")
		if outline then
			outline.Transparency = if v2.on then 0.15 elseif props.visual == "tab" then 1 else 0.28
		end
		local accentText = v2.on and v2.role ~= "danger" and skin.accentText or skin.text
		local accentText2 = v2.on and v2.role ~= "danger" and skin.accentText or skin.hint
		for _, label2 in ipairs(v2.labels) do
			label2.inst.TextColor3 = label2.hint and accentText2 or accentText
		end
		for _, part in ipairs(v2.parts) do
			part.inst[part.prop] = accentText
		end
		for _, v5 in ipairs(v2.extra) do
			v5(skin, v2)
		end
	end
	function v2.setMarked(marked)
		local skin = Theme.skin()
		local outline = textButton.Outline
		local thickness = marked and 2 or UiKit.OUTLINE
		local accent = marked and skin.accent or skin.outline
		outline.Thickness = thickness
		outline.Color = accent
	end
	function v2.setOn(on)
		on = on == true
		if v2.on == on then return end
		v2.on = on
		v2.repaint()
	end
	v2.repaint()
	return v2
end

function UiKit.switch(data)
	local button = UiKit.button({
		parent = data.parent,
		pos = data.pos,
		size = data.size,
		anchor = data.anchor,
		z = data.z,
		text = data.text,
		name = data.text,
	})
	button.mainLabel.Size = UDim2.new(1, -78, 1, -2)
	button.mainLabel.Position = UDim2.new(0, 10, 0, 0)
	button.mainLabel.TextXAlignment = Enum.TextXAlignment.Left

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.new(1, -10, 0.5, -1)
	track.Size = UDim2.fromOffset(48, 24)
	track.BorderSizePixel = 0
	track.ZIndex = button.btn.ZIndex + 2
	track.Active = false
	track.Parent = button.btn
	local uiCorner = Instance.new("UICorner", track)
	uiCorner.CornerRadius = UDim.new(1, 0)
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 2
	uiStroke.Parent = track

	local dot = Instance.new("Frame")
	dot.Name = "Dot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.new(0, 12, 0.5, 0)
	dot.Size = UDim2.fromOffset(16, 16)
	dot.BorderSizePixel = 0
	dot.ZIndex = track.ZIndex + 1
	dot.Active = false
	dot.Parent = track
	local uiCorner_2 = Instance.new("UICorner", dot)
	uiCorner_2.CornerRadius = UDim.new(1, 0)
	local uiStroke2 = Instance.new("UIStroke")
	uiStroke2.Thickness = 5
	uiStroke2.Transparency = 0.45
	uiStroke2.Parent = dot

	local outline = button.btn:FindFirstChild("Outline")
	button.extra[#button.extra + 1] = function(_)
		local on = button.on and Theme.RING.on or Theme.RING.off
		button.grad.Color = ColorSequence.new(on.top, on.bottom)
		if outline then outline.Color = on.outline end
		for _, label in ipairs(button.labels) do
			label.inst.TextColor3 = on.text
		end
		track.BackgroundColor3 = on.track
		uiStroke.Color = on.trackLine
		dot.BackgroundColor3 = on.knob
		uiStroke2.Color = on.glow or on.outline
		uiStroke2.Enabled = button.on
		TweenService:Create(dot, TweenInfo.new(0.12), {
			Position = UDim2.new(0, button.on and 36 or 12, 0.5, 0),
		}):Play()
	end
	button.repaint()
	return button
end

Theme.bind(function(data)
	for k in pairs(object3) do
		k.Color = data.outline
	end
	for k, v2 in pairs(object6) do
		k.BackgroundColor3 = data.popupBg
		v2.Color = data.popupLine
	end
	for k in pairs(object5) do
		k.TextColor3 = data.text
	end
	for _, v2 in pairs(object4) do
		v2.repaint()
	end
end)

return UiKit