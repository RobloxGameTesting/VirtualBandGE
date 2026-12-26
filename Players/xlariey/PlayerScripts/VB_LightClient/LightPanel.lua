local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local VB_Lights = require(ReplicatedStorage:WaitForChild("VB_Lights"))
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local LightShow = require(script.Parent:WaitForChild("LightShow"))

local LightPanel = {}
local gui
local v = {}
local v2
local fromOffset = UDim2.fromOffset

function LightPanel.close()
	for _, connection in ipairs(v) do
		connection:Disconnect()
	end
	v = {}
	if gui then
		local v3 = gui
		gui = nil
		v3:Destroy()
	end
	if v2 ~= nil then
		require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar")).set(true, "light")
		v2 = nil
	end
end

local function cells(p, layoutOrder, p2, p3)
	local box = VB_UI.box(p, { LayoutOrder = layoutOrder })
	return
		box,
		VB_UI.new("UIGridLayout", box, {
			CellSize = UDim2.new(1 / p2, -8, 0, p3 or VB_UI.rowH() + 4),
			CellPadding = fromOffset(8, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
end
local function heading(p, layoutOrder, p2) -- 5 equivalent calls inferred from this helper
	return VB_UI.text(p, p2, "strong", { tx = "Muted", LayoutOrder = layoutOrder })
end

function LightPanel.open(remote, value)
	if gui then return end
	value = value or "hall"
	local hall = VB_Lights.DESKS[value] or VB_Lights.DESKS.hall
	local caps = hall.caps or {}
	local state = VB_Lights.state(value)
	if not state then return end

	v2 = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar")).get()
	require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar")).set(false, "light")

	local keyboardEnabled = UserInputService.KeyboardEnabled
	local keys = VB_Lights.KEYS or {}
	local function send(p, p2) -- 14 equivalent calls inferred from this helper
		remote:FireServer("set", p, p2)
	end
	local function on(attributeName): boolean -- 1 equivalent call inferred from this helper
		return state:GetAttribute(attributeName) ~= false
	end
	local function keyText(key) -- 3 equivalent calls inferred from this helper
		return ({
			One = "1",
			Two = "2",
			Three = "3",
			Four = "4",
			Five = "5",
			Six = "6",
			Seven = "7",
			Eight = "8",
			Up = "Up",
			Down = "Down",
			Left = "Left",
			Right = "Right",
		})[key] or key
	end
	local function named(p, name) -- 7 equivalent calls inferred from this helper
		return keyboardEnabled and name and p .. "  (" .. keyText(name) .. ")" or p -- inferred equivalent call
	end

	local function levels()
		if value == "hall" and not (shared.VB_StageLevels and shared.VB_StageLevels.hall) then
			return LightShow.levels and LightShow.levels() or {}
		end
		local v3 = shared.VB_StageLevels and shared.VB_StageLevels[value]
		return v3 and v3() or {}
	end

	local v3 = {}
	local window = VB_UI.window({
		name = "VB_LightPanel", kind = "tool", layer = 20, title = hall.title or "Light desk", icon = "light", size = Vector2.new(900, 460),
		anchor = Vector2.new(0.5, 1), position = UDim2.new(0.5, 0, 1, -8), onClose = function()
			remote:FireServer("release")
			task.defer(LightPanel.close)
		end,
	})
	gui = window.gui

	window.onLayout(function(_, p, p2)
		window.frame.Size = fromOffset(math.min(900, p - 16), math.min(460, math.max(210, p2 * 0.6)))
	end)
	local v4 = {}
	local v5 = "show"
	for _, name in ipairs({
		"show",
		"stage",
	}) do
		v4[name] = VB_UI.scroll(window.body, { Name = name, Visible = name == "show" }, 10)
		VB_UI.pad(v4[name], { 0, 0, 10, 10 })
	end
	local showPage
	if caps.Smoke or caps.Looks or caps.Hits then
		local segment = VB_UI.segment(window.actions, {
			{ "show", "Show" },
			{ "stage", named("Stage FX", keys.page or "T") }, -- inferred equivalent call
		}, function(p) showPage(p) end, { Size = fromOffset(270, VB_UI.rowH()), LayoutOrder = 10 })
		function showPage(p)
			v5 = p or v5 == "show" and "stage" or "show"
			for k, v6 in pairs(v4) do
				v6.Visible = k == v5
			end
			segment(v5)
		end
		segment("show")
	end

	local function fader(p, label, attributeName, order)
		local v6 = state:GetAttribute(attributeName) or 0.5
		local flag = false
		local lastTime = 0
		local slider = VB_UI.slider(p, {
			label = label, order = order, min = 0, max = 1, step = 0.01, fmt = function(p2): string
				return math.floor(p2 * 100 + 0.5) .. "%"
			end,
			get = function() return v6 end,
			set = function(value2)
				v6 = value2
				if os.clock() - lastTime > 0.12 then
					lastTime = os.clock()
					send(attributeName, value2) -- inferred equivalent call
				end
			end,
			begin = function() flag = true end, commit = function()
				flag = false
				send(attributeName, v6) -- inferred equivalent call
			end,
		})
		v3[#v3 + 1] = function()
			if not flag then
				v6 = state:GetAttribute(attributeName) or 0.5
				slider()
			end
		end
	end

	local function choice(state2, p, p2, list, attributeName, p3, callback)
		local v6 = cells(state2, p, p2)
		local v7 = {}
		for i, item in ipairs(list) do
			local id = item.id
			v7[id] = VB_UI.button(v6, {
				text = named(item.name, callback and callback(item)), -- inferred equivalent call
				size = fromOffset(100, VB_UI.rowH()),
				props = { LayoutOrder = i },
				on = function()
					send(attributeName, item.id) -- inferred equivalent call
				end,
			})
		end
		local lastAttribute
		v3[#v3 + 1] = function()
			local attribute = state:GetAttribute(attributeName) or p3
			if attribute == lastAttribute then return end
			lastAttribute = attribute
			for k, v8 in pairs(v7) do
				VB_UI.setButton(v8, {
					kind = k == attribute and "primary" or "normal",
				})
				v8:SetAttribute("Selected", k == attribute)
			end
		end
	end

	local function shot(p, i, p2, p3, p4, p5)
		local button = VB_UI.button(p, {
			text = named(p3, p4), -- inferred equivalent call
			props = { LayoutOrder = i },
			on = not p5 and function() remote:FireServer("fx", p2) end or nil,
		})
		if p5 then
			local flag = false
			button.InputBegan:Connect(function(input)
				if
					flag
					or input.UserInputType ~= Enum.UserInputType.MouseButton1
					and input.UserInputType ~= Enum.UserInputType.Touch
					and input.KeyCode ~= Enum.KeyCode.ButtonA
				then
					return
				end
				flag = true
				task.spawn(function()
					while flag and gui do
						remote:FireServer("fx", p2)
						task.wait(0.25)
					end
				end)
			end)
			button.InputEnded:Connect(function(input)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
					or input.KeyCode == Enum.KeyCode.ButtonA
				then
					flag = false
				end
			end)
			button.MouseLeave:Connect(function() flag = false end)
		end
		v[#v + 1] = state:GetAttributeChangedSignal("Fx_" .. p2):Connect(function()
			VB_UI.setButton(button, { kind = "primary" })
			task.delay(0.4, function()
				if button.Parent then VB_UI.setButton(button, { kind = "normal" }) end
			end)
		end)
	end

	local show = v4.show
	local box = VB_UI.box(show, { LayoutOrder = 1 })
	local box2 = VB_UI.box(box, { Name = "Auto" })
	VB_UI.list(box2, 8)
	local v6 = VB_UI.toggle(box2, {
		label = named("Auto", keys.modes and keys.modes[1]), order = 1, -- inferred equivalent call
		get = function(): boolean return state:GetAttribute("Mode") == "auto" end, set = function(value2)
			local v6 = if value2 then "auto" else "static"
			send("Mode", v6) -- inferred equivalent call
		end,
	})
	v3[#v3 + 1] = v6
	local para = VB_UI.para(box2, "", "caption", { LayoutOrder = 2 })
	local frame = VB_UI.new("Frame", box2, {
		Name = "Meters",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 92),
		bg = "Raised",
		radius = VB_UI.config.RADIUS.card,
		pad = { 12, 8 },
	})
	local v7 = {}
	for i, v8 in ipairs({
		{ "drums", "Drums" },
		{ "guitar", "Guitar" },
		{ "bass", "Bass" },
		{
			"keys",
			"Keys",
		},
	}) do
		local frame2 = VB_UI.new("Frame", frame, {
			Position = UDim2.fromScale((i - 1) / 4, 0),
			Size = UDim2.new(0.25, -6, 1, 0),
		})
		local frames = {}
		for j = 1, 10 do
			frames[j] = VB_UI.new("Frame", frame2, {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, -20 - (j - 1) * 6),
				Size = UDim2.new(1, 0, 0, 4),
				bg = "Sunk",
				radius = 2,
			})
		end
		VB_UI.text(frame2, v8[2], "caption", {
			tx = "Muted",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 16),
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		v7[v8[1]] = { segs = frames, n = 0 }
	end
	local box3 = VB_UI.box(box, { Name = "Scenes" })
	VB_UI.list(box3, 8)
	local v8 = heading(box3, 1, "") -- inferred equivalent call

	local v9, v10 = cells(box3, 2, 6, 40)
	local textButtonsById = {}
	for i, scene in ipairs(VB_Lights.SCENES) do
		local colorSequence = scene.rainbow and ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 90)), ColorSequenceKeypoint.new(
				0.33,
				Color3.fromRGB(255, 200, 60)
			),
			ColorSequenceKeypoint.new(0.66, Color3.fromRGB(60, 220, 140)), ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 100, 255)),
		}) or ColorSequence.new({
			ColorSequenceKeypoint.new(0, scene.mid[1]),
			ColorSequenceKeypoint.new(0.5, scene.back[1]),
			ColorSequenceKeypoint.new(1, scene.led[1]),
		})
		local textButton = VB_UI.new("TextButton", v9, {
			Name = "Scene_" .. scene.id,
			LayoutOrder = i,
			bg = "Raised",
			radius = VB_UI.config.RADIUS.button,
			line = "LineSoft",
		})
		textButton:SetAttribute("AccessibleName", scene.name)
		local frame2 = VB_UI.new("Frame", textButton, {
			Position = fromOffset(8, 6),
			Size = UDim2.new(1, -16, 0, 7),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			radius = "full",
		})
		VB_UI.new("UIGradient", frame2, { Color = colorSequence })
		VB_UI.text(textButton, scene.name, "caption", {
			Name = "Label",
			Position = fromOffset(4, 15),
			Size = UDim2.new(1, -8, 1, -17),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		require(ReplicatedStorage.VB_ReactiveUI).bind(
			textButton,
			function(_, p)
				VB_UI.tag(
					textButton,
					"Bg",
					textButton:GetAttribute("Selected") and "AccentSoft" or p and "RaisedHi" or "Raised"
				)
			end
		)
		textButton.Activated:Connect(function()
			send("Scene", scene.id) -- inferred equivalent call
		end)
		textButtonsById[scene.id] = textButton
	end
	v3[#v3 + 1] = function()
		local scene = state:GetAttribute("Scene")
		local isAuto = state:GetAttribute("Mode") == "auto"
		v8.Text = (
				keyboardEnabled
				and keys.scenePrev
				and "Scene  (" .. keyText(keys.scenePrev) .. " / " .. keyText(keys.sceneNext) .. ")" -- inferred equivalent call
				or "Scene"
			)
			.. (isAuto and ": between songs. Auto picks while the band plays" or "")
		for k, v11 in pairs(textButtonsById) do
			local v12 = k == scene
			if v11:GetAttribute("Selected") ~= v12 then
				v11:SetAttribute("Selected", v12)
				VB_UI.selectCard(v11, v12)
				VB_UI.tag(v11, "Bg", v12 and "AccentSoft" or "Raised")
			end
		end
	end

	heading(show, 2, "Effect") -- inferred equivalent call

	local modes = {}
	local v11 = {}
	for i, mode in ipairs(VB_Lights.MODES) do
		if mode.id ~= "auto" then
			modes[#modes + 1] = mode
			v11[mode.id] = keys.modes and keys.modes[i]
		end
	end
	choice(show, 3, 4, modes, "Mode", nil, function(p) return v11[p.id] end)
	local v12 = cells(show, 4, 2, 72)
	fader(v12, named("Dimmer", keys.dimUp and "Up / Down"), "Dimmer", 1) -- inferred equivalent call
	fader(v12, named("Speed", keys.speedUp and "Left / Right"), "Speed", 2) -- inferred equivalent call
	local v13
	for i, v14 in ipairs({
		{ "Haze", keys.haze },
		{ "Lasers", keys.lasers },
	}) do
		if caps[v14[1]] then
			v13 = v13 or cells(show, 5, 2, 58)
			v3[#v3 + 1] = VB_UI.toggle(v13, {
				label = named(v14[1], v14[2]), -- inferred equivalent call
				order = i,
				get = function()
					return on(v14[1]) -- inferred equivalent call
				end,
				set = function(value2)
					send(v14[1], value2) -- inferred equivalent call
				end,
			})
		end
	end
	if caps.FX then
		heading(show, 6, "FX") -- inferred equivalent call

		local v14 = cells(show, 7, 4)
		local v15 = { CO2 = "CO2 jets", Sparks = "Sparks", Flame = "Flames", Confetti = "Confetti" }
		for i, fxKind in ipairs(VB_Lights.FX_KINDS) do
			shot(v14, i, fxKind, v15[fxKind] or fxKind, keys.fx and keys.fx[fxKind])
		end
	end
	VB_UI.para(
		show,
		"Walk away or press X to free the desk."
			.. (keyboardEnabled and keys.bump and " Hold Space for a blackout." or ""),
		"caption",
		{ LayoutOrder = 9 }
	)
	local stage = v4.stage
	if caps.Hits then
		heading(stage, 1, "Hits") -- inferred equivalent call

		local v14 = cells(stage, 2, 3)
		local v15 = { Blinder = "Blinder", Strobe = "Strobe, hold", FogBlast = "Fog blast" }
		for i, hitKind in ipairs(VB_Lights.HIT_KINDS) do
			shot(v14, i, hitKind, v15[hitKind] or hitKind, keys.hits and keys.hits[hitKind], hitKind == "Strobe")
		end
	end
	if caps.Smoke then
		local v14 = cells(stage, 3, 2, 72)
		fader(v14, "Haze amount", "HazeAmt", 1)
		fader(v14, "Low fog", "Fog", 2)
	end
	if caps.Looks then
		VB_UI.para(
			stage,
			"Auto = the operator picks. Lasers fire in loud parts, and always in a manual effect.",
			"caption",
			{ LayoutOrder = 4 }
		)
		for i, v14 in ipairs({
			{ "Moving heads", "HeadLook", VB_Lights.HEAD_LOOKS },
			{ "Lasers", "LaserLook", VB_Lights.LASER_LOOKS },
			{ "Screens", "ScreenLook", VB_Lights.SCREEN_LOOKS },
		}) do
			heading(stage, 3 + i * 2, v14[1]) -- inferred equivalent call
			choice(stage, 4 + i * 2, 5, v14[3], v14[2], "auto")
		end
	end

	window.onLayout(function(_, p)
		local v14 = p < 640
		local udim = v14 and UDim2.fromScale(1, 0) or fromOffset(230, 0)
		local position = v14 and fromOffset(0, 210) or fromOffset(242, 0)
		local udim2 = v14 and UDim2.fromScale(1, 0) or UDim2.new(1, -242, 0, 0)
		box2.Size = udim
		box3.Position = position
		box3.Size = udim2
		v10.CellSize = UDim2.new(1 / (v14 and 3 or 6), -8, 0, math.max(VB_UI.rowH(), 44))
	end)
	local function refresh() -- 1 equivalent call inferred from this helper
		for _, v14 in ipairs(v3) do
			v14()
		end
	end

	refresh() -- inferred equivalent call
	v[#v + 1] = state.AttributeChanged:Connect(refresh)
	window.open()

	local ContextActionService = game:GetService("ContextActionService")

	local v14 = {}
	local mode
	local function nudge(attributeName, p) -- 1 equivalent call inferred from this helper
		send(attributeName, math.clamp((state:GetAttribute(attributeName) or 0.5) + p, 0, 1)) -- inferred equivalent call
	end
	local function sceneStep(dt)
		local scene = state:GetAttribute("Scene")
		local v15 = 1
		for i, scene2 in ipairs(VB_Lights.SCENES) do
			if scene2.id == scene then v15 = i end
		end
		send("Scene", VB_Lights.SCENES[(v15 - 1 + dt) % #VB_Lights.SCENES + 1].id) -- inferred equivalent call
	end
	local function holdLoop(key, duration, fn) -- 1 equivalent call inferred from this helper
		fn()
		task.spawn(function()
			task.wait(duration)
			while v14[key] and gui do
				fn()
				task.wait(duration)
			end
		end)
	end
	local valuesByKey = {}
	for i, v15 in ipairs(keys.modes or {}) do
		local mode2 = VB_Lights.MODES[i]
		if mode2 then
			valuesByKey[v15] = function(p)
				if p then
					send("Mode", mode2.id) -- inferred equivalent call
				end
			end
		end
	end
	if keys.scenePrev then
		valuesByKey[keys.scenePrev] = function(p)
			if p then sceneStep(-1) end
		end
	end
	if keys.sceneNext then
		valuesByKey[keys.sceneNext] = function(p)
			if p then sceneStep(1) end
		end
	end
	if caps.Hits then
		for k, v15 in pairs(keys.hits or {}) do
			valuesByKey[v15] = function(p)
				if not p then return end
				if k == "Strobe" then
					local function fn()
						remote:FireServer("fx", "Strobe")
					end

					holdLoop(v15, 0.25, fn) -- inferred equivalent call
				else
					remote:FireServer("fx", k)
				end
			end
		end
	end
	if caps.FX then
		for k, v15 in pairs(keys.fx or {}) do
			valuesByKey[v15] = function(p)
				if p then remote:FireServer("fx", k) end
			end
		end
	end
	local function rep(key, attributeName, p) -- 4 equivalent calls inferred from this helper
		if key then
			valuesByKey[key] = function(p2)
				if p2 then
					local v15 = key
					local function fn()
						local v16 = attributeName
						send(v16, math.clamp((state:GetAttribute(v16) or 0.5) + p, 0, 1)) -- inferred equivalent call
					end
					nudge(attributeName, p) -- inferred equivalent call
					local v16 = 0.12
					task.spawn(function()
						task.wait(v16)
						while v14[v15] and gui do
							fn()
							task.wait(v16)
						end
					end)
				end
			end
		end
	end
	rep(keys.dimUp, "Dimmer", 0.1) -- inferred equivalent call
	rep(keys.dimDown, "Dimmer", -0.1) -- inferred equivalent call
	rep(keys.speedUp, "Speed", 0.1) -- inferred equivalent call
	rep(keys.speedDown, "Speed", -0.1) -- inferred equivalent call
	local function toggle(key, attributeName) -- 2 equivalent calls inferred from this helper
		if key then
			valuesByKey[key] = function(p)
				if p then
					send(attributeName, state:GetAttribute(attributeName) == false) -- inferred equivalent call
				end
			end
		end
	end
	toggle(keys.haze, "Haze") -- inferred equivalent call
	if caps.Lasers then
		toggle(keys.lasers, "Lasers") -- inferred equivalent call
	end
	if keys.bump then
		valuesByKey[keys.bump] = function(p)
			if p then
				mode = state:GetAttribute("Mode")
				if mode ~= "blackout" then
					send("Mode", "blackout") -- inferred equivalent call
				end
			elseif mode then
				if mode ~= "blackout" then
					send("Mode", mode) -- inferred equivalent call
				end
				mode = nil
			end
		end
	end
	if keys.page then
		valuesByKey[keys.page] = function(p)
			if p and showPage then showPage(nil) end
		end
	end
	local v15 = {}
	for k in pairs(valuesByKey) do
		local success, result = pcall(function() return Enum.KeyCode[k] end)
		if success and result then v15[#v15 + 1] = result end
	end
	ContextActionService:BindActionAtPriority(
		"VB_LightDeskKeys",
		function(_, state2, input)
			if UserInputService:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
			local name = input.KeyCode.Name
			local v16 = valuesByKey[name]
			if not v16 then return Enum.ContextActionResult.Pass end
			if state2 == Enum.UserInputState.Begin then
				if not v14[name] then
					v14[name] = true
					v16(true)
				end
			elseif state2 == Enum.UserInputState.End or state2 == Enum.UserInputState.Cancel then
				v14[name] = nil
				v16(false)
			end
			return Enum.ContextActionResult.Sink
		end,
		false,
		Enum.ContextActionPriority.High.Value + 10,
		table.unpack(v15)
	)
	v[#v + 1] = {
		Disconnect = function()
			ContextActionService:UnbindAction("VB_LightDeskKeys")
			table.clear(v14)
			if mode and mode ~= "blackout" then
				send("Mode", mode) -- inferred equivalent call
			end
			mode = nil
		end,
	}

	local elapsed = 0
	v[#v + 1] = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.05 or v5 ~= "show" then return end
		elapsed = 0
		local v16 = levels()
		for k, v17 in pairs(v7) do
			local clamped = math.clamp(math.floor((v16[k] or 0) * 10 + 0.5), 0, 10)
			for i = math.min(clamped, v17.n) + 1, math.max(clamped, v17.n) do
				VB_UI.tag(v17.segs[i], "Bg", clamped < i and "Sunk" or i >= 9 and "Bad" or "Accent")
			end
			v17.n = clamped
		end
		local text

		if state:GetAttribute("Mode") ~= "auto" then
			text = "Off: you run the lights"
		elseif v16.playing then
			text = "Following the band"
		else
			text = "Waiting for the band"
		end
		if para.Text ~= text then para.Text = text end
	end)
end

return LightPanel