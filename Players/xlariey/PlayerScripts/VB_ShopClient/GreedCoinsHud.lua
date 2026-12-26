local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local CollectionService = game:GetService("CollectionService")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")

local VB_EconomyConfig = require(ReplicatedStorage:WaitForChild("VB_EconomyConfig"))
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_AutoLayout = require(ReplicatedStorage:WaitForChild("VB_AutoLayout"))
local ShopState = require(script.Parent.ShopState)
local ShopNotifications = require(script.Parent.ShopNotifications)

local GreedCoinsHud = {}

local function commas(p) -- 2 equivalent calls inferred from this helper
	return VB_UI.commas(p + 0.5)
end
GreedCoinsHud.commas = commas

local function claim(instance) -- 3 equivalent calls inferred from this helper
	instance:SetAttribute("VB_OwnStyle", true)
	VB_UI.sheet.link(instance)
end
Players.LocalPlayer:WaitForChild("PlayerGui").ChildAdded:Connect(function(child)
	if child.Name == "VirtualBandCoins" then
		claim(child) -- inferred equivalent call
	end
end)

local v = {}
local v2 = {}
local function textWidth(data, text)
	local fontFace = data.FontFace
	local v3 = fontFace.Family .. "|" .. fontFace.Weight.Name .. "|" .. data.TextSize .. "|" .. text
	local v4 = v[v3]
	if v4 then return v4 end
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	local textSize = data.TextSize
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = fontFace
	getTextBoundsParams.Size = textSize
	getTextBoundsParams.Width = 10000
	local success, result = pcall(function()
		return TextService:GetTextBoundsAsync(getTextBoundsParams)
	end)
	local x = success and result.X or data.TextBounds.X
	v[v3] = x
	return x
end
local function widestDigit(char)
	local fontFace = char.FontFace
	local v3 = fontFace.Family .. "|" .. fontFace.Weight.Name .. "|" .. char.TextSize
	local v4 = v2[v3]
	if v4 then return v4 end
	local v5 = "0"
	local v6 = -1
	for i = 0, 9 do
		local v7 = textWidth(char, tostring(i))
		if v6 < v7 then
			v5 = tostring(i)
			v6 = v7
		end
	end
	v2[v3] = v5
	return v5
end
local function stableWidth(data) -- 2 equivalent calls inferred from this helper
	local v3 = widestDigit(data)
	return textWidth(data, data.Text:gsub("%d", v3))
end

local function rect(x, y, p, p2) -- 10 equivalent calls inferred from this helper
	return { x = x, y = y, w = p, h = p2 }
end
local function overlaps(data, data2): boolean -- 1 equivalent call inferred from this helper
	return data.x < data2.x + data2.w
		and data.x + data.w > data2.x
		and data.y < data2.y + data2.h
		and data.y + data.h > data2.y
end
local function pad(data, width) -- 4 equivalent calls inferred from this helper
	return rect(data.x + width, data.y + width, data.w - 2 * width, data.h - 2 * width) -- inferred equivalent call
end
local function rectValid(data) -- 1 equivalent call inferred from this helper
	return data and data.w > 0 and data.h > 0
end
local function clip(data, data2)
	local v3 = math.max(data.x, data2.x)
	local v4 = math.max(data.y, data2.y)
	return rect( -- inferred equivalent call
		v3,
		v4,
		math.min(data.x + data.w, data2.x + data2.w) - v3,
		math.min(data.y + data.h, data2.y + data2.h) - v4
	)
end
local function findFit(data, list, x, p, p2, p3)
	if not rectValid(data) or data.w < x or data.h < p then -- inferred equivalent call
		return nil
	end
	local v3 = { data.x, data.x + data.w - x }
	local v4 = { data.y }
	if p3 then v4[1] = data.y + data.h - p end
	for _, item in ipairs(list) do
		table.insert(v3, item.x + item.w)
		table.insert(v3, item.x - x)
		if not p3 then table.insert(v4, item.y + item.h) end
	end
	table.sort(v4)
	table.sort(v3)
	for _, v5 in ipairs(v4) do
		if data.y <= v5 and v5 + p <= data.y + data.h then
			for i = 1, #v3 do
				local v6 = v3[p2 and #v3 - i + 1 or i]
				if data.x <= v6 and v6 + x <= data.x + data.w then
					local v7 = rect(v6, v5, x, p) -- inferred equivalent call
					local flag = true
					for _, item in ipairs(list) do
						if overlaps(v7, item) then -- inferred equivalent call
							flag = false
							break
						end
					end

					if flag then return v7 end
				end
			end
		end
	end
end

local function planHud(data, data2, list, list2)
	local v3 = data and rect(data.x + 8, data.y + 2, data.w - 16, data.h - 4) -- inferred equivalent call
	local v4 = data2 and pad(data2, 8) -- inferred equivalent call
	local result = {}
	if #list2 == 0 then return result, "empty" end
	local v5 = -8
	local maxH = 0
	for _, item in ipairs(list2) do
		v5 = v5 + item.w + 8
		maxH = math.max(maxH, item.h)
	end

	local fit = findFit(v3, list, v5, maxH, false, true)
	if fit then
		local v6 = fit.x
		for _, item in ipairs(list2) do
			result[item.id] = rect(v6, fit.y + fit.h - item.h, item.w, item.h) -- inferred equivalent call
			v6 = v6 + item.w + 8
		end
		return result, "top"
	end

	local fit2 = findFit(v4, list, v5, maxH, false, false)
	if fit2 then
		local v6 = fit2.x
		for _, item in ipairs(list2) do
			result[item.id] = rect(v6, fit2.y, item.w, item.h) -- inferred equivalent call
			v6 = v6 + item.w + 8
		end
		return result, "body"
	end

	local v6 = {}
	for i, item in ipairs(list2) do
		v6[i] = item
	end
	table.sort(v6, function(a, b): boolean
		if a.priority == b.priority then return a.order < b.order end
		return a.priority < b.priority
	end)
	local v7 = {}
	for i, item in ipairs(list) do
		v7[i] = item
	end
	for _, v8 in ipairs(v6) do
		local v9 = findFit(v3, v7, v8.w, v8.h, false, true) or findFit(v4, v7, v8.w, v8.h, true, false)
		if v9 then
			result[v8.id] = v9
			table.insert(v7, pad(v9, -8)) -- inferred equivalent call
		else
			result[v8.id] = false
		end
	end

	return result, "split"
end

local v3 = { "ChatWindowConfiguration", "ChatInputBarConfiguration", "ChannelTabsConfiguration" }
local v4 = { "VirtualBand", "VB_DrumsGui", "VB_PianoUI", "VB_SaxUI" }

local v5 = {
	MenuButton = { "menu", "Menu", kind = "primary", small = 9, playing = true },
	TravelButton = { "travel", "Travel", small = 1 },
	RhythmButton = { "note", "Rhythm", small = 3, playing = true },
	ConcertButton = { "mic", "Concert", small = 2, playing = true },
	CommunitySheetsButton = {
		"sheets",
		"Sheets",
		small = 4,
	}, OutfitsButton = { "shirt", "Outfits", small = 5 },
	AdminButton = {
		"shield",
		"Admin",
		small = 6,
	}, ShopButton = { "shop", "Shop", small = 7 },
}
local object = setmetatable({}, { __mode = "k" })
local function dress(button, request)
	local v6 = v5[button.Name]
	if not (v6 and button:IsA("TextButton")) or VB_UI.isButton(button) then return end
	VB_UI.skin(button, {
		icon = v6[1],
		text = v6[2],
		kind = v6.kind,
		radius = 22,
		style = "strong",
		keep = { Badge = true, Notice = true },
	})
	local label = button.Face.Content.Label
	local function measure() -- 2 equivalent calls inferred from this helper
		task.spawn(function()
			object[button] = math.ceil(textWidth(label, label.Text)) + 20 + 8 + 34
			request()
		end)
	end
	if button.Name == "ConcertButton" then
		local function read()
			local v7 = button.Text:find("EXIT") ~= nil
			VB_UI.setButton(button, {
				text = v7 and "Exit" or button.Text == "..." and "Wait" or v6[2],
				icon = v7 and "exit" or v6[1],
				kind = v7 and "danger" or "normal",
			})
			measure() -- inferred equivalent call
		end
		button:GetPropertyChangedSignal("Text"):Connect(read)
		read()
	else
		measure() -- inferred equivalent call
	end
end

local function signedRect(value)
	return rect( -- inferred equivalent call
		math.ceil(value.Min.X),
		math.ceil(value.Min.Y),
		math.floor(value.Max.X) - math.ceil(value.Min.X),
		math.floor(value.Max.Y) - math.ceil(value.Min.Y)
	)
end
local function objectRect(p)
	local absolutePosition = p.AbsolutePosition
	local absoluteSize = p.AbsoluteSize
	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then return end
	return rect( -- inferred equivalent call
		math.floor(absolutePosition.X),
		math.floor(absolutePosition.Y),
		math.ceil(absolutePosition.X + absoluteSize.X) - math.floor(absolutePosition.X),
		math.ceil(absolutePosition.Y + absoluteSize.Y) - math.floor(absolutePosition.Y)
	)
end
local function shownInThisPlayer(guiObject, parent)
	local parent2 = guiObject
	while parent2 and not parent2:IsA("LayerCollector") do
		if parent2:IsA("GuiObject") and not parent2.Visible then return false end
		parent2 = parent2.Parent
	end
	return parent2 and parent2.Enabled and parent2:IsDescendantOf(parent)
end

local function areas(instance)
	local success, result, v6, v7 = pcall(function()
		return
			GuiService:GetInsetArea(Enum.ScreenInsets.DeviceSafeInsets),
			GuiService:GetInsetArea(Enum.ScreenInsets.CoreUISafeInsets),
			GuiService:GetInsetArea(Enum.ScreenInsets.TopbarSafeInsets)
	end)
	if not success then return end
	local v8 = signedRect(result)
	local screen = VB_AutoLayout.screen(instance)
	if RunService:IsStudio() and math.abs(screen.w - instance.AbsoluteSize.X) > 1 then
		local v9 = math.floor(v8.x + (v8.w - screen.w) / 2)
		local v10 = math.floor(v8.y + (v8.h - screen.h) / 2)
		return v8, rect(v9, v10 + 58, screen.w, screen.h - 58), rect(v9 + 112, v10, screen.w - 112, 58), true -- inferred equivalent call
	end
	return v8, clip(signedRect(v6), v8), clip(signedRect(v7), v8), false
end

function GreedCoinsHud.attachToTopbar(instance, instance2, object2)
	local v6 = object2 ~= nil
	local parent = instance.Parent
	local v7 = {}
	local v8 = {}
	local flag = false
	local fn
	local function request() -- 7 equivalent calls inferred from this helper
		if flag then return end
		flag = true
		task.defer(function()
			flag = false
			if instance2.Parent then fn() end
		end)
	end
	local function parkFocus(button, p) -- 2 equivalent calls inferred from this helper
		if not button:IsA("GuiButton") then return end
		if p then
			if v7[button] == nil then v7[button] = button.Selectable end
			if button.Selectable then button.Selectable = false end
			if GuiService.SelectedObject == button then GuiService.SelectedObject = nil end
		elseif v7[button] ~= nil then
			button.Selectable = v7[button]
			v7[button] = nil
		end
	end
	fn = function()
		if not instance.Enabled or parent ~= Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") then
			return
		end
		if instance.AbsoluteSize.X < 1 or instance.AbsoluteSize.Y < 1 then return end
		local v9, v10, v11, v12 = areas(instance)
		local isPhone = VB_UI.deviceOf(VB_AutoLayout.screen(instance)) == "phone"

		local x = 0
		local y = 0
		if v9 then
			x = v9.x
			y = v9.y
		end
		local v13 = {}
		local flag2 = true
		for i, className in ipairs(v3) do
			if v12 then
				break
			end
			local firstChildOfClass = TextChatService:FindFirstChildOfClass(className)
			local success, result, v14 = pcall(function()
				if not firstChildOfClass then return nil, i < 3 end
				if not firstChildOfClass.Enabled then return nil, false end
				local v14 = objectRect(firstChildOfClass)
				return v14, i < 3 and v14 == nil
			end)
			if success and result then
				local v15 = pad(result, -8) -- inferred equivalent call

				if v11 and result.y >= v11.y + v11.h then
					local v16 = math.max(v15.y, v11.y + v11.h)
					v15.h -= v16 - v15.y
					v15.y = v16
				end
				table.insert(v13, v15)
			end
			if not success or v14 then flag2 = false end
		end

		local found = false
		for _, childName in ipairs(v4) do
			local screenGui = parent:FindFirstChild(childName)
			if screenGui and screenGui:IsA("ScreenGui") and screenGui.Enabled then
				found = true
				break
			end
		end

		if not flag2 or found then
			v10 = nil
		elseif v10 then
			v10.h = math.min(v10.h, math.min(296, math.floor(v10.h * 0.59)))
		end
		for _, guiObject in ipairs(CollectionService:GetTagged("VB_TopRightCorner")) do
			if guiObject:IsA("GuiObject") and shownInThisPlayer(guiObject, parent) then
				local v14 = objectRect(guiObject)
				if v14 then
					table.insert(v13, pad(v14, -8)) -- inferred equivalent call
				end
			end
		end
		local v14 = math.ceil(instance.AbsoluteSize.X + 48)
		local function put(id, p, w, h) -- 1 equivalent call inferred from this helper
			local udim = UDim2.fromOffset(w, h)
			if id.Size ~= udim then id.Size = udim end
			parkFocus(id, not p) -- inferred equivalent call
			local udim2 = p and UDim2.fromOffset(p.x - x, p.y - y) or UDim2.fromOffset(v14, 0)
			if id.Position ~= udim2 then id.Position = udim2 end
		end
		local v15 = isPhone and found
		local v16 = {}
		for _, guiObject in ipairs(v6 and instance2:GetChildren() or { instance2 }) do
			if guiObject:IsA("GuiObject") and guiObject.Visible then
				local v17 = v5[guiObject.Name]
				local v18 = math.max(guiObject.Size.X.Offset, 1)
				local small
				if guiObject == object2 then
					v18 = math.clamp(guiObject:GetAttribute("WantW") or 120, 72, 240)
				elseif v17 and object[guiObject] then
					v18 = if v15 then 48 else object[guiObject]
					small = v17.small
				end
				if v15 and not (v17 and v17.playing) then
					put(guiObject, nil, v18, 44) -- inferred equivalent call
				else
					local priority

					if guiObject == object2 then
						priority = 1
					elseif guiObject.Name == "MenuButton" then
						priority = 2
					elseif guiObject.Name == "TravelButton" then
						priority = 3
					else
						priority = 4
					end
					table.insert(v16, {
						id = guiObject,
						order = if guiObject == object2 then -1 else guiObject.LayoutOrder,
						w = math.ceil(v18),
						h = if v6 then 44 else guiObject.Size.Y.Offset,
						priority = priority,
						small = small,
					})
				end
			end
		end
		table.sort(v16, function(a, b): boolean return a.order < b.order end)

		local v17, v18 = planHud(v11, v10, v13, v16)
		local v19 = {}
		for _, v20 in ipairs(v16) do
			if v20.small and v20.w > 48 then table.insert(v19, v20) end
		end
		table.sort(v19, function(a, b): boolean return a.small < b.small end)
		for _, v20 in ipairs(v19) do
			if v18 == "top" then
				break
			end
			v20.w = 48
			v17, v18 = planHud(v11, v10, v13, v16)
		end
		if v6 and instance2.Position ~= UDim2.fromOffset(0, 0) then
			instance2.Position = UDim2.fromOffset(0, 0)
		end
		instance2:SetAttribute("VB_HudDockMode", v18)
		for _, v20 in ipairs(v16) do
			local id = v20.id
			if object[id] then
				local label = id.Face.Content.Label
				local visible = v20.w > 48
				if label.Visible ~= visible then label.Visible = visible end
			end
			put(id, v17[id], v20.w, v20.h)
		end
	end
	local function watchChild(guiObject)
		if not guiObject:IsA("GuiObject") or v8[guiObject] then return end
		if v6 then
			task.defer(function()
				if guiObject.Parent == instance2 then
					dress(guiObject, request)
					request() -- inferred equivalent call
				end
			end)
		end
		v8[guiObject] = {
			guiObject:GetPropertyChangedSignal("Visible"):Connect(request),
			guiObject:GetPropertyChangedSignal("Size"):Connect(request),
			guiObject:GetPropertyChangedSignal("LayoutOrder"):Connect(request),
		}
	end
	if v6 then
		for _, child in ipairs(instance2:GetChildren()) do
			watchChild(child)
		end
		instance2.ChildAdded:Connect(function(child)
			watchChild(child)
			request() -- inferred equivalent call
		end)
		instance2.ChildRemoved:Connect(function(child)
			if v8[child] then
				for _, connection in ipairs(v8[child]) do
					connection:Disconnect()
				end
				v8[child] = nil
			end

			parkFocus(child) -- inferred equivalent call
			request() -- inferred equivalent call
		end)
	else
		instance2:GetPropertyChangedSignal("Visible"):Connect(request)
	end
	if object2 then object2:GetAttributeChangedSignal("WantW"):Connect(request) end
	instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(request)
	instance:GetPropertyChangedSignal("AbsolutePosition"):Connect(request)
	instance:GetPropertyChangedSignal("Enabled"):Connect(request)
	pcall(function() GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(request) end)

	local v9 = {}
	local function watchChat(child)
		if v9[child] then return end
		for _, className in ipairs(v3) do
			if child:IsA(className) then
				local v10 = {}
				for _, v11 in ipairs({ "AbsolutePosition", "AbsoluteSize", "Enabled" }) do
					local v12 = v11
					local success, result = pcall(function()
						return child:GetPropertyChangedSignal(v12):Connect(request)
					end)
					if success then table.insert(v10, result) end
				end
				v9[child] = v10
				request() -- inferred equivalent call
				break
			end
		end
	end
	for _, child in ipairs(TextChatService:GetChildren()) do
		watchChat(child)
	end
	TextChatService.ChildAdded:Connect(watchChat)
	TextChatService.ChildRemoved:Connect(function(child)
		if not v9[child] then return end
		for _, connection in ipairs(v9[child]) do
			connection:Disconnect()
		end
		v9[child] = nil
		request() -- inferred equivalent call
	end)

	task.spawn(function()
		while instance2.Parent do
			task.wait(0.25)
			request() -- inferred equivalent call
		end
	end)
	request() -- inferred equivalent call
end

local function pillFrame(p, name)
	return VB_UI.new("Frame", p, {
		Name = name,
		Size = UDim2.fromOffset(120, 44),
		bg = "Surface",
		BackgroundTransparency = 0.06,
		radius = "full",
		line = "LineSoft",
	})
end

function GreedCoinsHud:build()
	claim(self) -- inferred equivalent call
	self.ClipToDeviceSafeArea = true
	self.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None

	local frame = VB_UI.new("Frame", self, {
		Name = "CoinsRow",
		Active = false,
		Position = UDim2.fromOffset(100000, 0),
		Size = UDim2.fromScale(1, 1),
	})

	local pill = pillFrame(frame, "Balance")
	pill.LayoutOrder = 1
	local icon = VB_UI.icon(pill, "coin", 22, "Coin", {
		Name = "Coin",
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.new(0, 23, 0.5, 0),
	})
	local uiScale = VB_UI.new("UIScale", icon, {})
	local text = VB_UI.text(pill, "0", "strong", {
		Name = "BalanceText",
		Position = UDim2.fromOffset(42, 5),
		Size = UDim2.new(1, -50, 0, 18),
	})
	local text2 = VB_UI.text(pill, "", "caption", {
		Name = "Countdown",
		Position = UDim2.fromOffset(42, 23),
		Size = UDim2.new(1, -50, 0, 15),
		tx = "Muted",
	})

	local count = 0
	local function fit()
		count += 1
		local previousCount = count
		local isPhone = VB_UI.deviceOf(VB_AutoLayout.screen(self)) == "phone"
		text2.Visible = not isPhone and text2.Text ~= ""
		text.Position = UDim2.new(0, 42, 0, text2.Visible and 5 or 13)
		task.spawn(function()
			local v6 = math.max(stableWidth(text), text2.Visible and stableWidth(text2) or 0) + 42 + 16 -- inferred equivalent call
			if previousCount == count then pill:SetAttribute("WantW", v6) end
		end)
	end
	text:GetPropertyChangedSignal("Text"):Connect(fit)
	text2:GetPropertyChangedSignal("Text"):Connect(fit)
	VB_AutoLayout.watch(self, fit)
	fit()
	GreedCoinsHud.attachToTopbar(self, frame, pill)

	local numberValue = Instance.new("NumberValue")
	numberValue.Value = ShopState.balance
	local function drawBalance() -- 1 equivalent call inferred from this helper
		text.Text = commas(numberValue.Value) -- inferred equivalent call
	end
	numberValue.Changed:Connect(drawBalance)
	drawBalance() -- inferred equivalent call

	local v6
	local count2 = 0

	ShopState.on("balance", function(value, cx, p)
		if v6 then v6:Cancel() end
		if cx == 0 or VB_UI.motion.reduced() then
			numberValue.Value = value
		else
			v6 = TweenService:Create(
				numberValue,
				TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Value = value }
			)
			v6:Play()
		end
		if cx == 0 then return end

		VB_UI.motion.spring(uiScale, 1.25, 1, function(scale) uiScale.Scale = scale end)
		VB_UI.tag(text, "Tx", cx > 0 and "Good" or "Bad")
		count2 += 1
		local previousCount = count2
		task.delay(0.6, function()
			if previousCount == count2 then VB_UI.tag(text, "Tx", "Text") end
		end)
		if cx > 0 and p == "reward" then
			require(game:GetService("ReplicatedStorage").VB_UISound).play("coin")
			ShopNotifications.floatText(
				pill,
				"+" .. commas(cx) .. " " .. VB_EconomyConfig.CurrencyName, -- inferred equivalent call
				VB_UI.color("Coin")
			)
		end
	end)

	task.spawn(function()
		local lastReward
		while pill.Parent do
			local reward = GreedCoinsHud.nextReward()
			if reward ~= lastReward then
				lastReward = reward
				text2.Text = reward
			end
			task.wait(1)
		end
	end)

	return { row = frame, pill = pill, setShopVisible = function() end }
end

function GreedCoinsHud.nextReward(): string
	if not ShopState.nextRewardAt then return "" end
	local v6 = math.max(0, math.ceil(ShopState.nextRewardAt - os.clock()))
	return ("+%d in %d:%02d"):format(VB_EconomyConfig.RewardAmount, v6 // 60, v6 % 60)
end

function GreedCoinsHud:buildDisabled(p)
	claim(self) -- inferred equivalent call
	self.ClipToDeviceSafeArea = true
	self.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
	local disabled = pillFrame(self, "CoinsNote")
	disabled.Position, disabled.Size = UDim2.fromOffset(100000, 0), UDim2.fromOffset(190, 44)
	VB_UI.icon(disabled, "coin", 22, "Muted", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
	})
	VB_UI.text(disabled, p.CurrencyName, "strong", {
		Position = UDim2.fromOffset(42, 5),
		Size = UDim2.new(1, -50, 0, 18),
	})
	VB_UI.text(disabled, p.DisabledNote or "Work in progress", "caption", {
		Position = UDim2.fromOffset(42, 23),
		Size = UDim2.new(1, -50, 0, 15),
		tx = "Muted",
	})
	GreedCoinsHud.attachToTopbar(self, disabled, nil)
	return disabled
end

return GreedCoinsHud