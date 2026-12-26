local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))
local VB_JamSync = require(ReplicatedStorage:WaitForChild("VB_JamSync"))
local PianoAudio = require(script.Parent:WaitForChild("PianoAudio"))
local PianoAnim = require(script.Parent:WaitForChild("PianoAnim"))

local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))

local VB_Client = script.Parent.Parent:FindFirstChild("VB_Client")
local state = VB_Client and VB_Client:WaitForChild("State", 10)
local success, result = pcall(function() return state and require(state) end)
local v = success and result or nil

local PianoUI = {}
local LocalPlayer = Players.LocalPlayer

local v2 = {
	white = Color3.fromRGB(244, 243, 238), whiteDown = Color3.fromRGB(255, 176, 100), black = Color3.fromRGB(22, 22, 26), blackDown = Color3.fromRGB(230, 112, 26),
	guide = Color3.fromRGB(110, 230, 140), guideBlack = Color3.fromRGB(40, 170, 90),
	auto = Color3.fromRGB(120, 180, 255), autoBlack = Color3.fromRGB(60, 120, 220),
}

local texts = { "", "", "" }
local v3 = 1
local clamped = 18

local v4
local v5 = {}
local v6 = {}

local VB_TourArt = require(game.ReplicatedFirst:WaitForChild("VB_TourArt"))
local object = setmetatable({}, { __mode = "k" })
local function paintKey(key)
	local v7 = v4 and v4.keyGui[key]
	if not v7 then return end
	local black = VB_Piano.isBlack(key)
	if object[v7] then
		object[v7]:Cancel()
		object[v7] = nil
	end
	if v4.down[key] then
		v7.BackgroundColor3 = black and v2.blackDown or v2.whiteDown
		return
	end
	if v6[key] then
		v7.BackgroundColor3 = black and v2.autoBlack or v2.auto
		return
	end
	if v5[key] then
		v7.BackgroundColor3 = black and v2.guideBlack or v2.guide
		return
	end
	object[v7] = VB_TourArt.go(v7, 0.13, {
		BackgroundColor3 = black and v2.black or v2.white,
	})
end

local function make(className, items, parent) -- 15 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function round(parent, value) -- 4 equivalent calls inferred from this helper
	make("UICorner", { -- inferred equivalent call
		CornerRadius = UDim.new(0, value or 8),
	}, parent)
end
local function setOn(p, fn) -- 3 equivalent calls inferred from this helper
	VB_UI.setButton(p, {
		kind = fn and "primary" or "normal",
	})
end

local function draggable(frame, frame2)
	local v7, v8, v9
	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local position = input.Position
			local position2 = frame2.Position
			v7 = input
			v8 = position
			v9 = position2
		end
	end)
	local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
		if v7 and (input.UserInputType == Enum.UserInputType.MouseMovement or input == v7) then
			local v10 = input.Position - v8
			frame2.Position = UDim2.new(v9.X.Scale, v9.X.Offset + v10.X, v9.Y.Scale, v9.Y.Offset + v10.Y)
		end
	end)
	local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
		if input == v7 or input.UserInputType == Enum.UserInputType.MouseButton1 then v7 = nil end
	end)
	return { inputChangedConnection, inputEndedConnection }
end
local VB_NoteBatch = require(ReplicatedStorage:WaitForChild("VB_NoteBatch"))
local object2 = setmetatable({}, { __mode = "k" })
local function pianoSend(remote, ...)
	local v7 = object2[remote]
	if not v7 then
		v7 = VB_NoteBatch.sender(function(...) remote:FireServer(...) end, 6)
		object2[remote] = v7
	end
	v7(...)
end

local function sustainNow() -- 2 equivalent calls inferred from this helper
	return v4 and v4.sustainToggle ~= v4.sustainHeld or false
end
local function applySustain()
	if not v4 then return end

	local sustainSent = sustainNow() -- inferred equivalent call
	if sustainSent == v4.sustainSent then return end
	v4.sustainSent = sustainSent
	PianoAudio.pedal(v4.piano, sustainSent)
	PianoAnim.pedal(v4.piano, sustainSent)
	pianoSend(v4.remote, "ped", sustainSent)
	if v4.sustainBtn then
		setOn(v4.sustainBtn, sustainSent) -- inferred equivalent call
	end
	if VB_SheetsBus.piano then task.spawn(VB_SheetsBus.piano, 0, if sustainSent then 1 else 0) end
end

local function press(key)
	if not v4 or v4.down[key] then return end
	local clamped2 = math.clamp(key + v4.tr, VB_Piano.LOWEST, VB_Piano.HIGHEST)
	if v4.keytar and (clamped2 < v4.first - 12 or v4.last + 12 < clamped2) then return end
	v4.down[key] = clamped2
	local vel = v4.vel or 1
	PianoAudio.noteOn(v4.piano, key, clamped2, vel)
	PianoAnim.keyDown(v4.piano, key)
	pianoSend(v4.remote, "on", key, clamped2, vel, workspace:GetServerTimeNow(), VB_JamSync.myLag())
	paintKey(key)
	if VB_SheetsBus.piano then
		task.spawn(VB_SheetsBus.piano, clamped2, math.clamp(math.floor(vel * 127 + 0.5), 1, 127))
	end
end

local function release(key)
	if not (v4 and v4.down[key]) then return end
	local v7 = v4.down[key]
	v4.down[key] = nil
	PianoAudio.noteOff(v4.piano, key)
	PianoAnim.keyUp(v4.piano, key)
	pianoSend(v4.remote, "off", key, v7, workspace:GetServerTimeNow(), VB_JamSync.myLag())
	paintKey(key)
	if VB_SheetsBus.piano then task.spawn(VB_SheetsBus.piano, v7, 0) end
end

function VB_SheetsBus.pianoState()
	if not v4 then return nil end
	return {
		piano = v4.piano,
		sustain = sustainNow(), -- inferred equivalent call
		tone = v4.piano:GetAttribute("Tone"),
		transpose = v4.piano:GetAttribute("Transpose") or 0,
	}
end
function VB_SheetsBus.pianoGuide(key, p)
	v5[key] = p or nil
	paintKey(key)
end
function VB_SheetsBus.pianoShow(key, p)
	v6[key] = p or nil
	paintKey(key)
end
function VB_SheetsBus.pianoShowClear()
	local v7 = {}
	for k in pairs(v6) do
		v7[#v7 + 1] = k
	end
	v6 = {}
	for _, v8 in ipairs(v7) do
		paintKey(v8)
	end
end

local function setValue(attributeName, p) -- 4 equivalent calls inferred from this helper
	if not v4 then return end
	v4.piano:SetAttribute(attributeName, p)
	v4.remote:FireServer("set", attributeName, p)
end

local function transpose(p) -- 2 equivalent calls inferred from this helper
	if not v4 then return end
	v4.tr = math.clamp(v4.tr + p * (v4.keytar and 12 or 1), VB_Piano.TRANSPOSE_MIN, VB_Piano.TRANSPOSE_MAX)
	setValue("Transpose", v4.tr) -- inferred equivalent call
end
local function volume(p) -- 2 equivalent calls inferred from this helper
	if not v4 then return end
	v4.vol = math.clamp(
		math.floor((v4.vol + p / VB_Piano.VOLUME_STEPS) * VB_Piano.VOLUME_STEPS + 0.5) / VB_Piano.VOLUME_STEPS,
		0,
		VB_Piano.VOLUME_MAX or 1
	)
	setValue("Volume", v4.vol) -- inferred equivalent call
end

local function bindKeys()
	local v7 = {
		Enum.KeyCode.Backspace, Enum.KeyCode.Space, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.LeftShift,
		Enum.KeyCode.RightShift,
		Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt, Enum.KeyCode.LeftControl, Enum.KeyCode.RightControl,
	}
	for k in pairs(VB_Piano.KEYMAP) do
		v7[#v7 + 1] = k
	end
	local v8 = {}
	ContextActionService:BindActionAtPriority(
		"VB_PianoKeys",
		function(_, state2, input)
			if UserInputService:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
			local keyCode = input.KeyCode
			local isBegin = state2 == Enum.UserInputState.Begin
			local isEnd = state2 == Enum.UserInputState.End or state2 == Enum.UserInputState.Cancel
			local v9 = VB_Piano.KEYMAP[keyCode]
			if isBegin and (VB_Piano.VELMAP[keyCode] or VB_Piano.CTRLMAP[keyCode]) then
				local v10 = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
				local v11 = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
				if v10 and VB_Piano.VELMAP[keyCode] then
					v4.vel = VB_Piano.VELMAP[keyCode]
					if v4.refresh then v4.refresh() end
					return Enum.ContextActionResult.Sink
				elseif v11 and VB_Piano.CTRLMAP[keyCode] then
					v8[keyCode] = VB_Piano.CTRLMAP[keyCode]
					press(v8[keyCode])
					return Enum.ContextActionResult.Sink
				end
			end
			if v9 then
				if isBegin then
					local v10 = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
						or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
					local shift = v10 and v9.shift or v9.plain or v9.shift
					v8[keyCode] = shift
					press(shift)
				elseif isEnd and v8[keyCode] then
					release(v8[keyCode])
					v8[keyCode] = nil
				end
			elseif keyCode == Enum.KeyCode.Space then
				if isBegin then
					v4.sustainHeld = true
				elseif isEnd then
					v4.sustainHeld = false
				end
				applySustain()
			elseif isBegin and keyCode == Enum.KeyCode.Backspace then
				PianoUI.leave()
			elseif isBegin and keyCode == Enum.KeyCode.Down then
				transpose(-1) -- inferred equivalent call
			elseif isBegin and keyCode == Enum.KeyCode.Up then
				transpose(1) -- inferred equivalent call
			elseif isBegin and keyCode == Enum.KeyCode.Right then
				volume(1) -- inferred equivalent call
			elseif isBegin and keyCode == Enum.KeyCode.Left then
				volume(-1) -- inferred equivalent call
			end

			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.ContextActionPriority.High.Value + 50,
		table.unpack(v7)
	)
end

local function buildSheets(p)
	local frame = VB_UI.new("Frame", p, {
		Name = "Sheets",
		Size = UDim2.fromOffset(380, 440),
		Position = UDim2.new(1, -396, 0, 16),
		Visible = false,
		bg = "Surface",
		radius = 16,
		line = "LineSoft",
		Active = true,
		ZIndex = 50,
	})
	local frame2 = VB_UI.new("Frame", frame, { Size = UDim2.new(1, 0, 0, 56) })
	VB_UI.icon(frame2, "sheets", 24, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
	})
	VB_UI.text(frame2, "Song pages", "heading", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 46, 0.5, 0),
	})
	VB_UI.iconButton(frame2, "close", "Close", function()
		frame.Visible = false
		if v4 then
			setOn(v4.sheetsBtn) -- inferred equivalent call
		end
	end, {
		props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) },
	})
	local frame3 = VB_UI.new("Frame", frame, {
		Size = UDim2.new(1, -24, 0, 44),
		Position = UDim2.fromOffset(12, 56),
	})
	local v7
	local segment = VB_UI.segment(frame3, {
		{ 1, "1" },
		{ 2, "2" },
		{ 3, "3" },
	}, function(key)
		texts[v3] = v7.Text
		v3 = key
		v7.Text = texts[key]
	end, { Size = UDim2.new(1, -150, 1, 0) })
	segment(v3)
	local function size(p2) -- 2 equivalent calls inferred from this helper
		clamped = math.clamp(clamped + p2, 14, 36)
		v7.TextSize = clamped
	end
	for i, v8 in ipairs({
		{
			"minus",
			"Smaller text",
			function()
				size(-2) -- inferred equivalent call
			end,
		},
		{
			"plus",
			"Bigger text",
			function()
				size(2) -- inferred equivalent call
			end,
		},
		{ "trash", "Clear this page", function() v7.Text = "" end },
	}) do
		VB_UI.iconButton(frame3, v8[1], v8[2], v8[3], {
			props = {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, (i - 3) * 48, 0, 0),
			},
		})
	end
	local parent = make("ScrollingFrame", { -- inferred equivalent call
		Size = UDim2.new(1, -24, 1, -132), Position = UDim2.fromOffset(12, 108), BackgroundColor3 = Color3.fromRGB(250, 250, 248), BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Color3.fromRGB(120, 120, 128), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, frame)
	round(parent) -- inferred equivalent call

	VB_UI.pad(parent, { 10, 8, 12, 8 })
	v7 = make("TextBox", { -- inferred equivalent call
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, MultiLine = true, ClearTextOnFocus = false,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.Code, TextSize = clamped,
		TextColor3 = Color3.fromRGB(24, 24, 28), PlaceholderText = "Paste a song sheet here", PlaceholderColor3 = Color3.fromRGB(100, 100, 108),
		Text = texts[v3],
	}, parent)
	v7:GetPropertyChangedSignal("Text"):Connect(function() texts[v3] = v7.Text end)

	local textButton = VB_UI.new("TextButton", frame, {
		Name = "Resize",
		Size = UDim2.fromOffset(44, 24),
		AnchorPoint = Vector2.one,
		Position = UDim2.fromScale(1, 1),
	})
	VB_UI.icon(textButton, "more", 18, "Muted", {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
	})
	textButton:SetAttribute("AccessibleName", "Drag to resize")
	local v8, v9, v10
	textButton.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local absoluteSize = frame.AbsoluteSize
			local position = input.Position
			v8 = input
			v9 = absoluteSize
			v10 = position
		end
	end)
	local connections = draggable(frame2, frame)
	connections[#connections + 1] = UserInputService.InputChanged:Connect(function(input)
		if v8 and (input.UserInputType == Enum.UserInputType.MouseMovement or input == v8) then
			local v11 = input.Position - v10
			frame.Size = UDim2.fromOffset(math.clamp(v9.X + v11.X, 300, 900), math.clamp(v9.Y + v11.Y, 220, 900))
		end
	end)
	connections[#connections + 1] = UserInputService.InputEnded:Connect(function(input)
		if input == v8 or input.UserInputType == Enum.UserInputType.MouseButton1 then v8 = nil end
	end)
	return frame, connections
end

local function toneTab(p, touch, close)
	local empty
	local v7 = {}
	local v8 = {}
	VB_UI.input(p, {
		hint = "Search tones",
		icon = "search",
		order = -1,
		live = function(value)
			value = value:lower()
			local categorySet = {}
			for _, v9 in ipairs(v7) do
				v9.frame.Visible = value == ""
					or v9.tone.name:lower():find(value, 1, true) ~= nil
					or v9.tone.category:lower():find(value, 1, true) ~= nil
				if v9.frame.Visible then categorySet[v9.tone.category] = true end
			end
			for k, v9 in pairs(v8) do
				v9.Visible = categorySet[k] == true
			end
			empty.Visible = next(categorySet) == nil
		end,
	})
	empty = VB_UI.empty(p, "search", "No tone found", "Try another word.")
	empty.Visible = false
	local entries = {}
	local choices = {}
	for _, tone in ipairs(VB_Piano.tonesFor(v4.piano)) do
		if not entries[tone.category] then
			entries[tone.category] = {}
			entries[#entries + 1] = tone.category
		end
		local v9 = entries[tone.category]
		local v10 = { tone.id, tone.name, tone = tone }
		table.insert(v9, v10)
	end
	local function show()
		local id = v4 and VB_Piano.tone(v4.piano:GetAttribute("Tone")).id
		for _, v9 in ipairs(choices) do
			v9(id)
		end
	end
	for i, v9 in ipairs(entries) do
		v8[v9] = VB_UI.text(p, v9, "strong", {
			LayoutOrder = i * 100,
			Size = UDim2.new(1, 0, 0, 26),
			tx = "Muted",
		})
		local choices2, v10 = VB_UI.choices(p, entries[v9], function(p2)
			setValue("Tone", p2) -- inferred equivalent call
			if v4 then PianoAudio.warm(v4.piano) end
			show()
			if touch then close() end
		end, i * 100)
		choices[#choices + 1] = choices2
		for _, v11 in ipairs(entries[v9]) do
			v7[#v7 + 1] = { tone = v11.tone, frame = v10[v11[1]] }
		end
	end
	show()
	return show
end

local v7 = {}
local v8 = {}
local function sendFx(attributeName, p)
	if not v4 then return end
	v4.piano:SetAttribute(attributeName, p)
	v8[attributeName] = p
	local v9 = v7[attributeName] or 0
	if os.clock() < v9 then return end
	v7[attributeName] = os.clock() + 0.08
	v4.remote:FireServer("set", attributeName, p)
	v8[attributeName] = nil
	task.delay(0.09, function()
		if v8[attributeName] ~= nil and v4 then
			v4.remote:FireServer("set", attributeName, v8[attributeName])
		end
		v8[attributeName] = nil
	end)
end
local function fxOn(instance): boolean
	local fxState = VB_Piano.fxState(function(attributeName)
		return instance:GetAttribute(attributeName)
	end)
	for _, v9 in ipairs(VB_Piano.FX) do
		if not v9.always and fxState[v9.id].on then return true end
	end
	return fxState.Eq.Bass ~= 0.5 or fxState.Eq.Mid ~= 0.5 or fxState.Eq.Treble ~= 0.5
end

local function view(p): Vector2 -- 4 equivalent calls inferred from this helper
	local screen = VB_AutoLayout.screen(p)
	return Vector2.new(screen.w, screen.h + GuiService:GetGuiInset().Y)
end

local function keysTab(p, p2, p3, pianoKeySize, pick)
	local v9 = view(p2) -- inferred equivalent call
	local count = 0
	for i = v4.first, v4.last do
		if not VB_Piano.isBlack(i) then count += 1 end
	end
	local v10 = math.min(1, v9.Y / 430, (v9.X - 16) / 920)
	local v11 = math.clamp(math.floor((v9.X - 16 - v10 * 156) / (46 * pianoKeySize)), 10, count) / 7
	VB_UI.choices(p, {
		{ "phone", "Big keys", ("You scroll them. About %.1f octaves on the screen"):format(v11) },
		{
			"full",
			"All keys",
			("%d keys in one row, %d octaves"):format(v4.last - v4.first + 1, (v4.last - v4.first) / 12),
		},
	}, function(p4)
		if p4 ~= p3 then pick(p4, pianoKeySize) end
	end, 0)(p3)
	local v12 = pianoKeySize
	VB_UI.slider(p, {
		label = "Key size", order = 5, min = 70, max = 140, step = 10, fmt = "%d %%", get = function()
			return v12 * 100
		end, set = function(value) v12 = math.floor(value / 10 + 0.5) / 10 end,
		commit = function()
			if v12 ~= pianoKeySize then pick(p3, v12) end
		end,
	})
end

function PianoUI.open(instance, remote, data)
	if v4 and v4.piano == instance and not data then return end
	PianoUI.close()
	v4 = {
		piano = instance,
		remote = remote,
		down = {},
		keyGui = {},
		conns = {},
		sustainToggle = true,
		sustainHeld = false,
		sustainSent = false,
		tr = 0,
		vol = 1,
		vel = 1,
	}
	v4.keytar = VB_Piano.isKeytar(instance)
	local v9 = v4
	local v10 = v4
	local KEYTAR_FIRST = v4.keytar and VB_Piano.KEYTAR_FIRST or VB_Piano.FIRST_KEY
	local KEYTAR_LAST = v4.keytar and VB_Piano.KEYTAR_LAST or VB_Piano.LAST_KEY
	v9.first = KEYTAR_FIRST
	v10.last = KEYTAR_LAST
	if v4.keytar then v4.sustainToggle = false end
	if data then
		local v11 = v4
		local v12 = v4
		local v13 = v4
		local v14 = v4
		v11.tr, v12.vol, v13.vel, v14.sustainToggle = data.tr, data.vol, data.vel, data.sustain
	end
	require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar")).set(false)
	bindKeys()

	if not data then
		instance:SetAttribute("Transpose", 0)
		instance:SetAttribute("Volume", 1)
		remote:FireServer("set", "Transpose", 0)
		remote:FireServer("set", "Volume", 1)
		for attributeName, fxDefault in pairs(VB_Piano.FX_DEFAULTS) do
			instance:SetAttribute(attributeName, fxDefault)
		end
	end
	v4.conns[#v4.conns + 1] = instance:GetAttributeChangedSignal("Transpose"):Connect(function()
		if v4 and v4.piano == instance and instance:GetAttribute("Transpose") ~= v4.tr then
			instance:SetAttribute("Transpose", v4.tr)
		end
	end)
	v4.conns[#v4.conns + 1] = instance:GetAttributeChangedSignal("Volume"):Connect(function()
		if v4 and v4.piano == instance and instance:GetAttribute("Volume") ~= v4.vol then
			instance:SetAttribute("Volume", v4.vol)
		end
	end)

	local v11 = make( -- inferred equivalent call
		"ScreenGui",
		{ Name = "VB_PianoUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 5 },
		LocalPlayer:WaitForChild("PlayerGui")
	)
	v11:SetAttribute("VB_OwnStyle", true)
	VB_UI.sheet.link(v11)
	v4.gui = v11

	local v12 = 1080
	local v13 = 170

	local touch = VB_AutoLayout.screen(v11).touch

	local VB_PianoLayoutOff = ReplicatedStorage:GetAttribute("VB_PianoLayoutOff") == true
	local v14 = touch and v ~= nil and not VB_PianoLayoutOff

	local pianoLayout = v ~= nil and v.pianoLayout or nil
	local isAll = touch
		and not VB_PianoLayoutOff
		and (pianoLayout == "all" or pianoLayout ~= "phone" and VB_AutoLayout.screen(v11).tablet)
	local clipsDescendants = touch and not isAll
	local pianoKeySize = v14 and math.clamp(tonumber(v.pianoKeySize) or 1, 0.7, 1.4) or 1
	if isAll and v14 and pianoKeySize ~= 1 then v13 = math.floor(170 * pianoKeySize) end
	local v15
	if clipsDescendants then
		local v16 = view(v11) -- inferred equivalent call
		v15 = math.min(1, v16.Y / 430, (v16.X - 16) / 920)
		v12 = (v16.X - 16) / v15
		v13 = math.floor(v16.Y * 0.62 / v15) - 84
	end
	local v16 = v13 + 16
	local frame = VB_UI.new("Frame", v11, {
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.fromOffset(v12, v16),
		bg = "Surface",
		radius = 12,
		line = "LineSoft",
		Active = true,
	})
	local uiScale = make("UIScale", {}, frame) -- inferred equivalent call
	local v17, v18
	local v19 = {}
	local function fit()
		local v20 = view(v11) -- inferred equivalent call
		uiScale.Scale = clipsDescendants and v15
			or math.min(
				math.clamp(v20.Y / 1080, 1, 2.6),
				(v20.X - 20) / v12,
				v20.Y * (isAll and pianoKeySize > 1 and 0.66 or 0.5) / (v13 + 92)
			)
		for _, v21 in ipairs(v19) do
			v21[1].TextSize = math.max(v21[2], 12 / uiScale.Scale)
		end
		if v17 then v17.place(v16 * uiScale.Scale + 6, v20.X, v20.Y, v18) end
	end
	fit()
	v4.conns[#v4.conns + 1] = v11:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local function drawnFor() -- 2 equivalent calls inferred from this helper
		local v20 = view(v11) -- inferred equivalent call
		return tostring(VB_AutoLayout.screen(v11).touch) .. (clipsDescendants and (":%d,%d"):format(v20.X, v20.Y) or "")
	end

	local v20 = drawnFor() -- inferred equivalent call

	local flag = false
	local disconnect = VB_AutoLayout.watch(v11, function()
		if flag then return end
		flag = true
		task.spawn(function()
			task.wait(0.3)
			while v4 and v4.gui == v11 and next(v4.down) do
				task.wait(0.2)
			end
			flag = false
			if v4 and v4.gui == v11 and not v4.leaving and drawnFor() ~= v20 then -- inferred equivalent call
				PianoUI.open(v4.piano, v4.remote, {
					tr = v4.tr,
					vol = v4.vol,
					vel = v4.vel,
					sustain = v4.sustainToggle,
				})
			end
		end)
	end)
	v4.conns[#v4.conns + 1] = { Disconnect = disconnect }

	local v21
	local function pick(p, pianoKeySize2)
		if not v4 then return end
		v.pianoLayout = p == "full" and "all" or p
		v.pianoKeySize = pianoKeySize2
		if v.changed then v.changed() end
		PianoUI.open(v4.piano, v4.remote, {
			tr = v4.tr,
			vol = v4.vol,
			vel = v4.vel,
			sustain = v4.sustainToggle,
			tab = "keys",
		})
	end
	local tabs = {
		{
			"tone",
			"Tone",
			"piano",
			function(p, p2) v21 = toneTab(p, touch, p2.close) end,
		},
		{
			"effects",
			"Effects",
			"wave",
			function(p)
				VB_UI.effects(p, {
					fx = VB_Piano.FX,
					steps = VB_Piano.FX_STEPS,
					get = function(attributeName) return instance:GetAttribute(attributeName) end,
					set = sendFx,
				})
			end,
		},
	}
	if v14 then
		tabs[3] = {
			"keys",
			"Keys",
			"sliders",
			function(p) keysTab(p, v11, isAll and "full" or "phone", pianoKeySize, pick) end,
		}
	end
	v17 = VB_UI.playBar(v11, {
		fold = touch and not VB_AutoLayout.screen(v11).tablet,
	})
	local toolPanel = VB_UI.toolPanel({
		name = "VB_PianoPanel",
		title = v4.keytar and "Keytar" or "Piano",
		icon = "piano",
		host = v11,
		size = Vector2.new(420, 520),
		above = v17.top,
		tabs = tabs,
	})
	if not touch then v17.label("piano", v4.keytar and "Keytar" or "Piano") end
	local button = v17.button({
		id = "Tone",
		text = "Tone",
		icon = v4.keytar and "loop" or "down",
		w = if v4.keytar then 110 elseif touch then 158 else 190,
		on = function()
			if not v4.keytar then
				toolPanel.toggle("tone")
				return
			end
			local KEYTAR_TONES = VB_Piano.KEYTAR_TONES
			setValue( -- inferred equivalent call
				"Tone",
				KEYTAR_TONES[VB_Piano.tone(instance:GetAttribute("Tone")).id == KEYTAR_TONES[1].id and 2 or 1].id
			)
			PianoAudio.warm(instance)
		end,
	})
	v4.sheetsBtn = v17.button({ id = "SheetsBtn", text = "Song pages", icon = "sheets", iconOnly = touch }).btn
	v4.sustainBtn = v17.button({
		id = "Sustain",
		text = touch and "Sustain" or "Sustain  (Space)",
		w = if touch then 78 else nil,
		on = function()
			v4.sustainToggle = not v4.sustainToggle
			applySustain()
		end,
	}).btn
	local button2 = v17.button({
		id = "Fx",
		text = "Effects",
		icon = "wave",
		iconOnly = touch,
		on = function() toolPanel.toggle("effects") end,
	})
	local stepper = v17.stepper({
		id = "Transpose",
		label = v4.keytar and "Octave" or "Transpose",
		get = function()
			local v22 = (instance:GetAttribute("Transpose") or 0) / (if v4.keytar then 12 else 1)
			return (v22 > 0 and "+" or "") .. v22
		end,
		step = transpose,
	})
	local stepper2 = v17.stepper({
		id = "Volume",
		label = "Volume",
		get = function(): string
			return math.floor((instance:GetAttribute("Volume") or 0.8) * 100 + 0.5) .. " %"
		end,
		step = volume,
	})
	local v22 = not touch and v17.button({
		id = "Vel",
		text = "Level 127",
		w = 108,
		on = function()
			v4.vel = 1
			v4.refresh()
		end,
	}) or nil
	if v14 then
		v17.button({
			id = "LayoutBtn",
			text = "Keys",
			icon = "sliders",
			iconOnly = true,
			on = function() toolPanel.toggle("keys") end,
		})
	end
	v17.button({
		id = "Exit",
		text = v4.keytar and "Put away" or "Leave",
		icon = "exit",
		iconOnly = true,
		kind = "danger",
		on = function() PianoUI.leave() end,
	})
	if not touch and v4.keytar then
		v18 = VB_UI.hintLine(
			v11,
			"Shift + key = black key     Hold Space = sustain     Alt + key = level     Up / Down = octave     Left / Right = volume     Backspace = put away"
		)
	elseif not touch then
		v18 = VB_UI.hintLine(
			v11,
			"Shift + key = black key     Hold Space = lift the sustain     Alt + key = level     Up / Down = transpose     Left / Right = volume     Backspace = leave"
		)
	end
	v17.onResize(fit)
	v4.showPanel = toolPanel.show
	if data and data.tab then
		task.defer(function()
			if v4 and v4.gui == v11 then toolPanel.show(data.tab) end
		end)
	end

	local v23 = if clipsDescendants then 60 else 0
	local keyboard = make("Frame", { -- inferred equivalent call
		Size = UDim2.new(1, -16 - 2 * v23, 0, v13), Position = UDim2.fromOffset(8 + v23, 8), BackgroundColor3 = Color3.fromRGB(10, 10, 12),
		ClipsDescendants = clipsDescendants,
	}, frame)
	keyboard.Name = "Keyboard"
	round(keyboard) -- inferred equivalent call

	make( -- inferred equivalent call
		"UIPadding",
		{
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		},
		keyboard
	)
	local parent = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, keyboard) -- inferred equivalent call
	local count = 0
	for i = v4.first, v4.last do
		if not VB_Piano.isBlack(i) then count += 1 end
	end
	if clipsDescendants then
		local clamped2 = math.clamp(math.floor((v12 - 16 - 12 - 2 * v23) * v15 / (46 * pianoKeySize)), 10, count)
		parent.Size = UDim2.fromScale(count / clamped2, 1)
		local clamped3 = 0
		local v24 = count - clamped2
		local function setView(value, p) -- 1 equivalent call inferred from this helper
			clamped3 = math.clamp(value, 0, v24)
			local udim = UDim2.fromScale(-clamped3 / clamped2, 0)
			if p then
				parent.Position = udim
			else
				TweenService:Create(parent, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Position = udim }):Play()
			end
		end
		setView(14 - math.floor(clamped2 / 2) + 3, true) -- inferred equivalent call
		for _, v25 in ipairs({
			-1,
			1,
		}) do
			VB_UI.button(frame, {
				name = v25 < 0 and "OctaveDown" or "OctaveUp", icon = v25 < 0 and "left" or "right", label = v25 < 0
					and "Lower keys"
					or "Higher keys", iconSize = 28, size = UDim2.fromOffset(v23 - 6, v13),
				props = {
					AnchorPoint = Vector2.new(v25 < 0 and 0 or 1, 0),
					Position = UDim2.new(v25 < 0 and 0 or 1, v25 * -8, 0, 8),
				}, on = function() setView(clamped3 + v25 * 7) end,
			})
		end
	end
	local count2 = 0

	local valuesByKey = {}
	local function keyAt(position)
		local absolutePosition = keyboard.AbsolutePosition
		local absoluteSize = keyboard.AbsoluteSize
		if
			position.X < absolutePosition.X
			or position.X > absolutePosition.X + absoluteSize.X
			or position.Y < absolutePosition.Y
			or position.Y > absolutePosition.Y + absoluteSize.Y
		then
			return nil
		end
		local v24
		for k, v25 in pairs(v4.keyGui) do
			local absolutePosition2 = v25.AbsolutePosition
			local absoluteSize2 = v25.AbsoluteSize
			if
				position.X >= absolutePosition2.X
				and position.X <= absolutePosition2.X + absoluteSize2.X
				and position.Y >= absolutePosition2.Y
				and position.Y <= absolutePosition2.Y + absoluteSize2.Y
			then
				if VB_Piano.isBlack(k) then return k end
				v24 = k
			end
		end
		return v24
	end
	local function heldByOther(p, p2): boolean -- 2 equivalent calls inferred from this helper
		for k, v24 in pairs(valuesByKey) do
			if v24 == p and k ~= p2 then return true end
		end
		return false
	end
	v4.conns[#v4.conns + 1] = UserInputService.TouchMoved:Connect(function(input)
		local v24 = v4 and valuesByKey[input]
		if not v24 then return end
		local v25 = keyAt(input.Position)
		if v25 and v25 ~= v24 then
			valuesByKey[input] = v25
			if not heldByOther(v24, input) then -- inferred equivalent call
				release(v24)
			end
			press(v25)
		end
	end)
	v4.conns[#v4.conns + 1] = UserInputService.TouchEnded:Connect(function(otherPart)
		local v24 = valuesByKey[otherPart]
		if not v24 then return end
		valuesByKey[otherPart] = nil
		if v4 and not heldByOther(v24, otherPart) then -- inferred equivalent call
			release(v24)
		end
	end)
	local function hook(p, i)
		p.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then
				if not valuesByKey[input] then
					valuesByKey[input] = i
					press(i)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
				press(i)
			end
		end)
		p.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then release(i) end
		end)
	end
	for i = v4.first, v4.last do
		if not VB_Piano.isBlack(i) then
			local parent2 = make("TextButton", { -- inferred equivalent call
				Text = "", AutoButtonColor = false, BackgroundColor3 = v2.white, Size = UDim2.new(1 / count, -2, 1, 0),
				Position = UDim2.new(count2 / count, 1, 0, 0),
				ZIndex = 2,
			}, parent)
			round(parent2, 4) -- inferred equivalent call

			local textLabel = make("TextLabel", { -- inferred equivalent call
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -22), Text = VB_Piano.LABEL[i],
				FontFace = VB_UI.font("body", "ExtraBold"), TextSize = 16, TextColor3 = Color3.fromRGB(30, 30, 36),
				ZIndex = 3,
			}, parent2)
			v19[#v19 + 1] = { textLabel, 16 }
			make("UIGradient", { -- inferred equivalent call
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(214, 212, 206)),
					ColorSequenceKeypoint.new(0.12, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(240, 238, 232)),
				}),
			}, parent2)
			if i % 12 == 0 then
				v19[#v19 + 1] = {
					make("TextLabel", { -- inferred equivalent call
						BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -42), Text = VB_Piano.noteName(i),
						FontFace = VB_UI.font("body", "Medium"), TextSize = 12, TextColor3 = Color3.fromRGB(104, 104, 112),
						ZIndex = 3,
					}, parent2), 12,
				}
			end

			v4.keyGui[i] = parent2
			hook(parent2, i)
			count2 += 1
		end
	end
	local count3 = 0
	for i = v4.first, v4.last do
		if VB_Piano.isBlack(i) then
			local parent2 = make("TextButton", { -- inferred equivalent call
				Text = "", AutoButtonColor = false, BackgroundColor3 = v2.black, Size = UDim2.new(0.62 / count, 0, 0.6, 0),
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(count3 / count, 0, 0, 0),
				ZIndex = 4,
			}, parent)
			round(parent2, 3) -- inferred equivalent call

			make( -- inferred equivalent call
				"UIStroke",
				{ Color = Color3.fromRGB(70, 70, 78), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border },
				parent2
			)
			local textLabel = make("TextLabel", { -- inferred equivalent call
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -19), Text = VB_Piano.LABEL[i],
				FontFace = VB_UI.font("body", "ExtraBold"), TextSize = 13, TextColor3 = Color3.fromRGB(240, 240, 245),
				ZIndex = 5,
			}, parent2)
			v19[#v19 + 1] = { textLabel, 13 }
			v4.keyGui[i] = parent2
			hook(parent2, i)
		else
			count3 += 1
		end
	end
	for i = v4.first, v4.last do
		paintKey(i)
	end

	local sheets, v24 = buildSheets(v11)
	for _, v25 in ipairs(v24) do
		v4.conns[#v4.conns + 1] = v25
	end
	v4.sheetsBtn.Activated:Connect(function()
		sheets.Visible = not sheets.Visible
		setOn(v4.sheetsBtn, sheets.Visible) -- inferred equivalent call
		if sheets.Visible and not sheets:GetAttribute("Placed") then
			sheets:SetAttribute("Placed", true)
			sheets.Size = UDim2.fromOffset(380, math.clamp(v17.frame.AbsolutePosition.Y - 24, 220, 440))
		end
	end)
	applySustain()

	local function refresh()
		button.setText(VB_Piano.tone(instance:GetAttribute("Tone")).name)
		button2.setOn(fxOn(instance))
		stepper()
		stepper2()
		if v22 then v22.setText("Level " .. math.floor((v4 and v4.vel or 1) * 127 + 0.5)) end
		if v21 then v21() end
	end
	v4.refresh = refresh
	refresh()
	fit()
	v4.conns[#v4.conns + 1] = instance.AttributeChanged:Connect(refresh)
	PianoAnim.screen(instance)
end

function VB_SheetsBus.openPianoSettings(): boolean
	if not (v4 and v4.showPanel and v4.gui.Enabled) then return false end
	v4.showPanel("tone")
	return true
end

function PianoUI.leave()
	if not v4 or v4.leaving then return end
	local v9 = v4
	if v9.keytar then
		local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid:UnequipTools() end
		return
	end
	v9.leaving = true
	task.delay(2, function() v9.leaving = nil end)
	local seat = v9.piano:FindFirstChild("Seat", true)
	v9.remote:FireServer("leave")
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid then humanoid.Sit = false end

	if humanoid and humanoidRootPart and seat then
		task.spawn(function()
			local startTime = os.clock()
			while humanoid.Parent and humanoid.SeatPart ~= nil and os.clock() - startTime < 1.5 do
				task.wait()
			end
			if
				not (humanoid.Parent and humanoidRootPart.Parent)
				or humanoid.SeatPart ~= nil
				or humanoid.Health <= 0
			then
				return
			end
			local v10 = (seat.CFrame * CFrame.new(0, 0, 2.4)).Position + Vector3.new(0, 2.6, 0)
			humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			character:PivotTo(CFrame.lookAt(v10, v10 + seat.CFrame.LookVector))
		end)
	end
end

function PianoUI.close()
	if not v4 then return end
	local v9 = v4
	for k in pairs(v9.down) do
		release(k)
	end
	v9.sustainToggle = false
	v9.sustainHeld = false
	applySustain()
	ContextActionService:UnbindAction("VB_PianoKeys")
	for _, conn in ipairs(v9.conns) do
		conn:Disconnect()
	end
	if v9.gui then v9.gui:Destroy() end
	require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar")).set(true)
	PianoAudio.allOff(v9.piano)
	PianoAnim.allUp(v9.piano)
	v4 = nil
	v6 = {}
end

return PianoUI