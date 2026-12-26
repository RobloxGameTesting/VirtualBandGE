local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)
local Core = require(script.Parent.Core)
local Sheet = require(script.Parent.Sheet)
local Motion = require(script.Parent.Motion)
local Button = require(script.Parent.Button)
local Data = require(script.Parent.Data)
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local Room = require(script.Parent.Room)
local VB_UISound = require(ReplicatedStorage:WaitForChild("VB_UISound"))
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local Window = { room = Room }

function Window.deviceOf(data): string
	if data.h < 520 or data.w < 700 then
		return "phone"
	elseif data.touch or data.w < 1100 then
		return "tablet"
	end
	return "pc"
end

function Window.screen(data)
	local screenGui = Instance.new("ScreenGui")
	local name = data.name
	local sibling = Enum.ZIndexBehavior.Sibling
	screenGui.Name = name
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = sibling
	screenGui.DisplayOrder = type(data.layer) == "number" and data.layer or Config.LAYER[data.layer or "page"]
	screenGui.ScreenInsets = data.insets or Enum.ScreenInsets.CoreUISafeInsets
	screenGui:SetAttribute("VB_OwnStyle", true)
	Sheet.link(screenGui)
	local frame = Core.new("Frame", screenGui, {
		Name = "Root",
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		Size = fromScale(1, 1),
	})
	local uiScale = Core.new("UIScale", frame, {})
	local callbacks = {}
	local function fit()
		local screen = VB_AutoLayout.screen(screenGui)
		if screen.w <= 0 or not screenGui.Parent then return end
		local clamped = if screen.touch then 1 else math.clamp(screen.h / 900, 1, 2)
		uiScale.Scale = clamped
		local clipsDescendants = math.abs(screen.w - screenGui.AbsoluteSize.X) > 1
			or math.abs(screen.h - screenGui.AbsoluteSize.Y) > 1
		frame.Size = clipsDescendants and fromOffset(screen.w / clamped, screen.h / clamped)
			or fromScale(1 / clamped, 1 / clamped)
		frame.ClipsDescendants = clipsDescendants
		Core.setDevice(Window.deviceOf(screen))
		for _, callback in ipairs(callbacks) do
			task.spawn(callback, Core.device, screen.w / clamped, screen.h / clamped)
		end
	end
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	fit()
	screenGui.Destroying:Connect(VB_AutoLayout.watch(screenGui, fit))
	return screenGui, frame, function(callback)
		callbacks[#callbacks + 1] = callback
		local screen = VB_AutoLayout.screen(screenGui)
		callback(Core.device, screen.w / uiScale.Scale, screen.h / uiScale.Scale)
	end
end

local v = 0
local v2 = {}
local VB_Hotbar = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar"))
function Window.quiet(p)
	v = math.max(0, v + (p and 1 or -1))
	VB_Hotbar.set(v == 0, "page")
	if v > 0 and #v2 == 0 then
		for _, v3 in ipairs({ Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList }) do
			local success, coreGuiEnabled = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, v3)
			if success and coreGuiEnabled and pcall(StarterGui.SetCoreGuiEnabled, StarterGui, v3, false) then
				v2[#v2 + 1] = v3
			end
		end
	elseif v == 0 then
		for _, v3 in ipairs(v2) do
			pcall(StarterGui.SetCoreGuiEnabled, StarterGui, v3, true)
		end
		table.clear(v2)
	end
end

local lastValue
Window.windows = {}
local function backKey(_, state)
	if state == Enum.UserInputState.Begin and lastValue and not UserInputService:GetFocusedTextBox() then
		if Window.menuFrame then
			Window.closeMenu()
		elseif Window.dialogFrame then
			Window.closeDialog()
		else
			lastValue.back()
		end
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end

function Window.window(opts)
	local v3 = { opts = opts }
	local v4 = opts.kind ~= "tool"
	local screen, root, v5 = Window.screen({ name = opts.name, layer = opts.layer or v4 and "page" or "play" })
	screen.Enabled = false
	v3.gui = screen
	v3.root = root
	local flag = false
	local flag2 = false
	local count = 0
	local selectedObject
	local textButton
	if v4 then
		textButton = Core.new("TextButton", root, {
			Name = "Scrim",
			AnchorPoint = Vector2.one / 2,
			Position = fromScale(0.5, 0.5),
			Size = fromScale(3, 3),
			bg = "Scrim",
			BackgroundTransparency = 1,
			Selectable = false,
			ZIndex = 0,
		})
		textButton:SetAttribute("AccessibleName", "")
	end
	local canvasGroup = Core.new("CanvasGroup", nil, {})
	canvasGroup:Destroy()
	local frame = Core.new("Frame", root, {
		Name = "Window",
		bg = "Surface",
		radius = Config.RADIUS.window,
		Active = true,
		ZIndex = 1,
	})
	Core.line(frame, "LineSoft", 1)
	if v4 then Core.shadow(frame, 10, 30, 0.45) end
	local uiScale = Core.new("UIScale", frame, {})
	local frame2 = Core.new("Frame", frame, { Name = "Header", ZIndex = 2 })
	local icon = Core.icon(frame2, opts.icon or "", 26, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
	})
	local text = Core.text(frame2, opts.title or "", "title", {
		Name = "Title",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 52, 0.5, 0),
	})
	local frame3 = Core.new("Frame", frame2, {
		Name = "Actions",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	Core.list(frame3, 8, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	v3.actions = frame3
	if opts.coins then
		local _, setCoins = Data.coins(frame3, 0, "strong", { LayoutOrder = 90 })
		v3.setCoins = setCoins
		if type(opts.coins) == "function" then v3.coinSource = opts.coins end
	end
	v3.closeButton = Button.iconButton(frame3, "close", "Close", function() v3.back() end, {
		name = "Close",
		props = { LayoutOrder = 100 },
	})
	v3.closeButton:SetAttribute("VB_UISoundEnabled", false)
	local frame4 = Core.new("Frame", frame, {
		Name = "Rule",
		bg = "LineSoft",
		Size = UDim2.new(1, 0, 0, 1),
	})
	local frame5 = Core.new("Frame", frame, { Name = "Body" })
	v3.body = frame5
	v3.head = frame2
	v3.frame = frame

	local size = opts.size or Vector2.new(1040, 660)
	local v6 = false
	local v7
	local v8 = {}
	if opts.room then task.delay(6, Room.warm) end
	local function tell(callback) -- 1 equivalent call inferred from this helper
		callback(v7.device == "pc" and v6 and v3.size.X < 900 and "tablet" or v7.device, v7.w, v7.h)
	end
	local function layout(device, w, h)
		v7 = { device = device, w = w, h = h }
		local v9 = if device == "phone" then 52 else 64
		local isPhone = v4 and device == "phone"
		frame.UICorner.CornerRadius = UDim.new(0, isPhone and 0 or Config.RADIUS.window)
		frame.BackgroundTransparency = if isPhone and v6 then 0.25 else 0
		if isPhone then
			frame.AnchorPoint, frame.Position, frame.Size = Vector2.zero, fromScale(0, 0), fromScale(1, 1)
			if v6 and flag then Room.aim(0) end
		elseif v4 and v6 then
			local v10 = math.min(size.X, w * 0.6)
			frame.AnchorPoint, frame.Position = Vector2.new(1, 0.5), UDim2.new(1, -24, 0.5, 0)
			frame.Size = fromOffset(v10, math.min(size.Y, h - 32))
			if flag then Room.aim((w - 24 - v10) / w - 1) end
		elseif v4 then
			frame.AnchorPoint, frame.Position = Vector2.one / 2, fromScale(0.5, 0.5)
			frame.Size = fromOffset(math.min(size.X, w - 32), math.min(size.Y, h - 32))
		else
			frame.AnchorPoint = opts.anchor or Vector2.new(1, 0.5)
			frame.Position = opts.position or UDim2.new(1, -16, 0.5, 0)
			frame.Size = fromOffset(math.min(size.X, w - 16), math.min(size.Y, h - 16))
		end
		frame2.Size, frame4.Position = UDim2.new(1, 0, 0, v9), fromOffset(0, v9)
		if opts.icon then
		end

		icon.Position = UDim2.new(0, 16, 0.5, 0)
		text.Position = UDim2.new(0, opts.icon and 52 or 18, 0.5, 0)
		local v10 = if opts.flush then 0 elseif device == "phone" then 10 else 16
		local udim = fromOffset(v10, v9 + 1 + (opts.flush and 0 or v10 * 0.6))
		local udim2 = UDim2.new(1, -v10 * 2, 1, -(v9 + 1 + v10 * (opts.flush and 0 or 1.6)))
		frame5.Position = udim
		frame5.Size = udim2
		v3.size = isPhone and Vector2.new(w, h) or Vector2.new(frame.Size.X.Offset, frame.Size.Y.Offset)
		for _, v11 in ipairs(v8) do
			task.spawn(tell, v11)
		end
	end
	v5(layout)
	function v3.onLayout(callback)
		v8[#v8 + 1] = callback
		tell(callback) -- inferred equivalent call
	end
	local function setRoom(room) -- 2 equivalent calls inferred from this helper
		v6 = room
		layout(v7.device, v7.w, v7.h)
	end
	if opts.room then
		Room.onChange(function(newValue)
			if not (flag and v6) then return end
			if newValue == "photo" then
				layout(v7.device, v7.w, v7.h)
			else
				setRoom(false) -- inferred equivalent call

				Motion.to(textButton, Config.MOTION.base, { BackgroundTransparency = 0.35 })
			end
		end)
	end

	function v3.setTitle(text2)
		text.Text = text2
	end
	function v3.isOpen()
		return flag
	end

	function v3.nav(list, callback)
		local scroll = Core.scroll(frame5, { Name = "Nav", ScrollBarThickness = 0 }, 4)
		local frame6 = Core.new("Frame", frame5, { Name = "Content" })
		local textButtons = {}
		local function set(tab)
			for k, v9 in pairs(textButtons) do
				local visible = k == tab
				Sheet.tag(v9, "Bg", visible and "AccentSoft" or "Surface")
				v9.Mark.Visible = visible
				Sheet.tag(v9.Icon, "Ic", visible and "Accent" or "Muted")
				Sheet.tag(v9.Label, "Tx", visible and "Text" or "Muted")
				v9:SetAttribute("Selected", visible)
			end
			v3.tab = tab
		end
		for i, item in ipairs(list) do
			local textButton2 = Core.new("TextButton", scroll, {
				Name = "Nav_" .. item[1],
				bg = "Surface",
				radius = Config.RADIUS.button,
				LayoutOrder = i,
			})
			Core.new("Frame", textButton2, {
				Name = "Mark",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = fromScale(0, 0.5),
				Size = UDim2.new(0, 4, 0.55, 0),
				bg = "Accent",
				radius = "full",
			})
			Core.icon(textButton2, item[3] or "", 22, "Muted")
			Core.text(textButton2, item[2], "button", { Name = "Label", tx = "Muted" })
			textButton2:SetAttribute("AccessibleName", item[2])
			require(ReplicatedStorage.VB_ReactiveUI).bind(textButton2, function(_, p)
				if v3.tab ~= item[1] then
					Sheet.tag(textButton2, "Bg", p and "Raised" or "Surface")
				end
			end)
			textButton2:SetAttribute("VB_UISoundEnabled", false)
			textButton2.Activated:Connect(function()
				if v3.tab ~= item[1] then
					VB_UISound.play("tab")
					set(item[1])
					callback(item[1])
				end
			end)
			textButtons[item[1]] = textButton2
		end
		v3.onLayout(function(p)
			local isPhone = p == "phone"
			local v9 = isPhone and 76 or p == "tablet" and 150 or 190
			local udim = UDim2.new(0, v9, 1, 0)
			local udim2 = fromOffset(v9 + 12, 0)
			local udim3 = UDim2.new(1, -v9 - 12, 1, 0)
			scroll.Size = udim
			frame6.Position = udim2
			frame6.Size = udim3
			for _, v10 in pairs(textButtons) do
				v10.Size = UDim2.new(1, 0, 0, isPhone and 54 or 48)
				local icon2 = v10.Icon
				local icon3 = v10.Icon
				local vector2 = isPhone and Vector2.new(0.5, 0) or Vector2.new(0, 0.5)
				local udim4 = isPhone and UDim2.new(0.5, 0, 0, 7) or UDim2.new(0, 14, 0.5, 0)
				icon2.AnchorPoint = vector2
				icon3.Position = udim4
				Core.style(v10.Label, isPhone and "caption" or "button")
				v10.Label.AutomaticSize = Enum.AutomaticSize.None
				v10.Label.TextXAlignment = isPhone and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
				local label = v10.Label
				local label2 = v10.Label
				local position = isPhone and fromOffset(0, 30) or fromOffset(46, 0)
				local udim5 = isPhone and UDim2.new(1, 0, 0, 20) or UDim2.new(1, -50, 1, 0)
				label.Position = position
				label2.Size = udim5
			end
		end)
		return function(tab) set(tab) end, frame6
	end

	function v3.open(...)
		if flag then
			if opts.onOpen then opts.onOpen(v3, ...) end
			return
		end
		if v4 then
			if lastValue and lastValue ~= v3 then lastValue.close(true) end
			selectedObject = GuiService.SelectedObject
			lastValue = v3
			Window.quiet(true)
			ContextActionService:BindActionAtPriority(
				"VB_UI_Back",
				backKey,
				false,
				Enum.ContextActionPriority.High.Value + 200,
				Enum.KeyCode.ButtonB
			)
		end
		flag = true
		count += 1
		Window.openedAt = os.clock()
		VB_UISound.play("open")
		if opts.room then
			setRoom(v4 and (v7.device ~= "phone" or opts.room == "hub") and Room.show(opts.room) ~= nil) -- inferred equivalent call
		end
		screen.Enabled = true
		if not flag2 then
			flag2 = true
			if opts.build then opts.build(v3) end
		end
		if v3.coinSource then v3.setCoins(v3.coinSource() or 0, true) end
		if textButton then
			Motion.to(textButton, Config.MOTION.base, {
				BackgroundTransparency = if v6 then 0.9 else 0.35,
			})
		end
		uiScale.Scale = 0.96
		Motion.to(uiScale, 0.22, { Scale = 1 })
		if opts.onOpen then opts.onOpen(v3, ...) end
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			task.defer(function() GuiService:Select(frame5) end)
		end
		Window.changed:Fire(v3, true)
	end
	function v3.close(p)
		if not flag then return end
		flag = false
		count += 1
		if not p then
			task.delay(0.05, function()
				if os.clock() - (Window.openedAt or 0) > 0.1 then VB_UISound.play("close") end
			end)
		end
		local previousCount = count
		if v4 then
			Window.quiet(false)
			if lastValue == v3 then
				lastValue = nil
				ContextActionService:UnbindAction("VB_UI_Back")
			end
			if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(screen) then
				GuiService.SelectedObject = selectedObject and selectedObject:IsDescendantOf(game) and selectedObject
					or nil
			end
		end
		if v6 then Room.hide() end
		if opts.onClose then opts.onClose(v3) end
		if p or Motion.reduced() then
			screen.Enabled = false
			if textButton then textButton.BackgroundTransparency = 1 end
		else
			if textButton then Motion.to(textButton, 0.12, { BackgroundTransparency = 1 }) end
			Motion.to(uiScale, 0.12, { Scale = 0.97 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.12, function()
				if previousCount == count then screen.Enabled = false end
			end)
		end
		Window.changed:Fire(v3, false)
	end
	function v3.back()
		if opts.canClose and opts.canClose(v3) == false then return end
		v3.close()
	end
	function v3.toggle(...)
		if flag then
			v3.back()
		else
			v3.open(...)
		end
	end
	if textButton then
		textButton.Activated:Connect(function(inputObject)
			local position = inputObject.Position
			local absolutePosition = frame.AbsolutePosition
			local absoluteSize = frame.AbsoluteSize
			local v9 = position.X >= absolutePosition.X
				and position.X <= absolutePosition.X + absoluteSize.X
				and position.Y >= absolutePosition.Y
				and position.Y <= absolutePosition.Y + absoluteSize.Y
			if not (opts.keepOpen or v9) then v3.back() end
		end)
	end
	Window.windows[opts.name] = v3
	return v3
end
Window.changed = {
	fns = {},
	Fire = function(self, ...)
		for _, callback in ipairs(self.fns) do
			task.spawn(callback, ...)
		end
	end,
	Connect = function(self, p) self.fns[#self.fns + 1] = p end,
}
function Window.page()
	return lastValue
end
function Window.closeAll()
	if lastValue then lastValue.close(true) end
end

local v3
local function host()
	if not v3 then
		local screen, root = Window.screen({ name = "VB_UI_Top", layer = "dialog" })
		v3 = { gui = screen, root = root }
	end
	return v3.root
end
function Window.closeDialog()
	if not Window.dialogFrame then return end
	Window.dialogFrame:Destroy()
	Window.dialogFrame = nil
	if lastValue and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		task.defer(function()
			if lastValue and not GuiService.SelectedObject then
				GuiService:Select(lastValue.body)
			end
		end)
	end
end

function Window.dialog(data)
	Window.closeDialog()
	local textButton = Core.new("TextButton", host(), {
		Name = "Dialog",
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		Size = fromScale(3, 3),
		bg = "Scrim",
		BackgroundTransparency = 0.35,
		Selectable = false,
		ZIndex = 10,
	})
	Window.dialogFrame = textButton
	local frame = Core.new("Frame", textButton, {
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		Size = fromOffset(math.min(data.width or 420, v3.root.AbsoluteSize.X / v3.root.UIScale.Scale - 16), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		bg = "Surface",
		radius = Config.RADIUS.window,
		line = "Line",
		pad = { 20, 18 },
		Active = true,
	})
	Core.shadow(frame, 10, 30, 0.4)
	Core.list(frame, 10)
	Core.text(frame, data.title, "heading", { LayoutOrder = 1 })
	local para = Core.para(frame, data.text or "", "body", {
		LayoutOrder = 2,
		Visible = data.text ~= nil,
	})
	local input
	if data.input then
		input = require(script.Parent.Inputs).input(frame, { text = data.input, hint = data.hint, order = 3 })
		if UserInputService.PreferredInput ~= Enum.PreferredInput.Touch then
			task.defer(function()
				if input.Parent then input:CaptureFocus() end
			end)
		end
	end
	if data.build then data.build(Core.box(frame, { Name = "Content", LayoutOrder = 4 })) end
	local function say(text)
		if para.Parent then
			para.Text = text
			para.Visible = true
			Sheet.tag(para, "Tx", "Bad")
		end
	end
	local frame2 = Core.new("Frame", frame, {
		Size = UDim2.new(1, 0, 0, Core.rowH() + 6),
		LayoutOrder = 5,
	})
	if data.stack then
		frame2.Size, frame2.AutomaticSize = UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y
		Core.list(frame2, 6)
	end
	local count = #data.buttons
	local flag = false
	local selectedObject
	for i, button in ipairs(data.buttons) do
		local button2 = Button.button(frame2, {
			text = button[1],
			kind = button[2],
			size = data.stack and UDim2.new(1, 0, 0, Core.rowH() + 4) or UDim2.new(1 / math.max(2, count), -6, 1, 0),
			props = data.stack and { LayoutOrder = i } or {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1 - (count - i) / math.max(2, count), 0, 0, 0),
			},
			on = function()
				if flag then return end
				flag = true
				local v4 = button[3] and button[3](input and input.Text, say) == false
				flag = false
				if not v4 and Window.dialogFrame == textButton then Window.closeDialog() end
			end,
		})
		selectedObject = selectedObject or button2
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = selectedObject
	end
	return textButton
end

function Window.menu(p, list)
	local v4 = host()
	Window.closeMenu()
	local textButton = Core.new("TextButton", v4, {
		Name = "Menu",
		Size = fromScale(1, 1),
		Selectable = false,
		ZIndex = 9,
	})
	textButton:SetAttribute("AccessibleName", "")
	Window.menuFrame = textButton
	textButton.Activated:Connect(Window.closeMenu)
	local scale = v4.UIScale.Scale
	local v5 = v4.AbsoluteSize / scale
	local v6 = Core.rowH() + 2
	local v7 = math.min(#list * v6 + 12, v5.Y - 16)
	local v8 = (p.AbsolutePosition - v4.AbsolutePosition) / scale
	local v9 = v8.Y + p.AbsoluteSize.Y / scale + 6
	local frame = Core.new("Frame", textButton, {
		Name = "List", Size = fromOffset(230, v7), bg = "Surface", radius = Config.RADIUS.card, line = "Line", Active = true, ZIndex = 9,
		Position = fromOffset(
			math.clamp(v8.X + p.AbsoluteSize.X / scale - 230, 8, math.max(8, v5.X - 230 - 8)),
			v9 + v7 <= v5.Y - 8 and v9 or math.max(8, math.min(v8.Y - v7 - 6, v5.Y - v7 - 8))
		),
	})
	Core.shadow(frame, 6, 18, 0.45)
	local scroll = Core.scroll(frame, {
		pad = { 6, 6 },
	}, 2)
	local selectedObject
	for i, item in ipairs(list) do
		local button = Button.button(scroll, {
			text = item[1],
			icon = item[2],
			kind = item[3] or "quiet",
			align = Enum.HorizontalAlignment.Left,
			size = UDim2.new(1, 0, 0, v6 - 2),
			props = { LayoutOrder = i },
			on = function()
				Window.closeMenu()
				item[4]()
			end,
		})
		selectedObject = selectedObject or button
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = selectedObject
	end
	return frame
end
function Window.closeMenu()
	if Window.menuFrame then
		Window.menuFrame:Destroy()
		Window.menuFrame = nil
	end
end
local count = 0
local frame
function Window.toast(cx, level, text)
	VB_UISound.play(text or level == "good" and "success" or level == "bad" and "error" or "notice")
	local v4 = host()
	if frame then frame:Destroy() end
	count += 1
	local previousCount = count
	frame = Core.new("Frame", v4, {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -10),
		Size = fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		bg = "Raised",
		radius = "full",
		line = level == "bad" and "Bad" or level == "good" and "Good" or "Line",
		pad = { 18, 0 },
		ZIndex = 20,
	})
	Core.shadow(frame, 6, 18, 0.5)
	Core.list(frame, 8, true)
	Core.icon(
		frame,
		level == "bad" and "warn" or level == "good" and "check" or "info",
		20,
		level == "bad" and "Bad" or level == "good" and "Good" or "Accent",
		{ LayoutOrder = 1 }
	)
	Core.text(frame, cx, "strong", { LayoutOrder = 2 })
	local previousFrame = frame
	Motion.to(previousFrame, 0.2, { Position = UDim2.new(0.5, 0, 0, 14) })
	task.delay(if #cx > 60 then 5 else 3, function()
		if previousCount ~= count then return end
		Motion.to(previousFrame, 0.15, { Position = UDim2.new(0.5, 0, 0, -60) })
		task.delay(0.16, function()
			previousFrame:Destroy()
			if frame == previousFrame then frame = nil end
		end)
	end)
end
return Window