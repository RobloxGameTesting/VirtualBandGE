local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_NametagCatalog = require(ReplicatedStorage:WaitForChild("VB_NametagCatalog"))
local VB_NametagStyles = require(ReplicatedStorage:WaitForChild("VB_NametagStyles"))
local ShopState = require(script.Parent.ShopState)
local ShopNotifications = require(script.Parent.ShopNotifications)
local BrowseCards = require(script.Parent.BrowseCards)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local LocalPlayer = Players.LocalPlayer
local commas = VB_UI.commas

local VB_ShopRemotes = ReplicatedStorage:WaitForChild("VB_ShopRemotes")
local RequestNametagData = VB_ShopRemotes:WaitForChild("RequestNametagData")
local RequestNametagBuy = VB_ShopRemotes:WaitForChild("RequestNametagBuy")
local RequestNametagEquip = VB_ShopRemotes:WaitForChild("RequestNametagEquip")

local v = { owned = {}, special = {}, equipped = nil }
local v2 = {}
local v3 = {}
local v4 = -1000
local fn
local function apply(p)
	if type(p) ~= "table" then return end
	local now = os.clock()
	v = p
	v2 = {}
	v3 = {}
	v4 = now
	for _, v5 in ipairs(p.owned or {}) do
		v2[v5] = true
	end
	for _, v5 in ipairs(p.special or {}) do
		v3[v5] = true
	end
	if fn then fn() end
end
VB_ShopRemotes:WaitForChild("NametagUpdate").OnClientEvent:Connect(function(p, p2)
	apply(p)
	local v5 = p2 and VB_NametagCatalog.get(p2)
	if v5 then
		ShopNotifications.toast("You received a special tag: " .. v5.Text, "success", "reward")
	end
end)
local function reduced(): boolean -- 4 equivalent calls inferred from this helper
	return LocalPlayer:GetAttribute("VBReduceTagAnim") == true
end
local function stateOf(p): string -- 6 equivalent calls inferred from this helper
	if p.Special then
		if not v3[p.Id] then return "hidden" end
	elseif not v2[p.Id] then
		return if VB_NametagCatalog.onSale(p) then "buy" else "hidden"
	end
	return if v.equipped == p.Id then "equipped" else "owned"
end

local function drawTag(frame, p, size, yOffset)
	local frame2 = VB_UI.new("Frame", frame, {
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		Size = fromOffset(10, yOffset),
	})
	local uiScale = VB_UI.new("UIScale", frame2, {})
	local v5 = VB_NametagStyles.build(frame2, p, { size = size, height = yOffset })
	frame2.Size = fromOffset(math.ceil(v5.width) + 4, yOffset)
	return v5, function(p2) uiScale.Scale = math.min(1, p2 / math.max(1, v5.width)) end
end

local TagShopUI = {}
function TagShopUI:build(p)
	local v5 = {}
	local v6 = "featured"
	local v7
	local lastValue
	local count = 0
	local flag = false
	local valuesByKey = {}
	local tabs2

	local frame = VB_UI.new("Frame", self, { Name = "Picked", bg = "Sunk", radius = 12, line = "LineSoft" })
	local frame2 = VB_UI.new("Frame", frame, { Name = "Tag" })
	local text = VB_UI.text(frame, LocalPlayer.DisplayName, "strong", {
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local text2 = VB_UI.text(frame, "", "caption", {
		TextXAlignment = Enum.TextXAlignment.Center,
		tx = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local button = VB_UI.button(frame, {
		name = "TagAction",
		text = "Equip",
		kind = "primary",
		on = function() v5.act() end,
		props = { AnchorPoint = Vector2.new(1, 0) },
	})
	local button2 = VB_UI.button(frame, {
		name = "TagMotion",
		text = "",
		icon = "sparkle",
		props = { AnchorPoint = Vector2.new(1, 0) },
		on = function()
			LocalPlayer:SetAttribute("VBReduceTagAnim", not reduced()) -- inferred equivalent call
		end,
	})
	local v8, v9

	local frame3 = VB_UI.new("Frame", self, { Name = "Categories" })
	local scroll = VB_UI.scroll(self, { Name = "Tags", pad = { 2, 2, 12, 12 } })
	local grid = VB_UI.grid(scroll, { 200, 92 }, 10)

	local function shows(data): boolean -- 1 equivalent call inferred from this helper
		if data.Special then return v6 == "special" end
		if v6 == "featured" then return data.Featured == true end
		return data.Category == v6
	end
	local function filled(p2): boolean
		if p2 ~= "special" and p2 ~= "event" then return true end
		for _, v10 in ipairs(VB_NametagCatalog.all()) do
			if v10.Category == p2 and stateOf(v10) ~= "hidden" then -- inferred equivalent call
				return true
			end
		end
		return false
	end
	local function tabs()
		VB_UI.clear(frame3)
		local v10 = { { "featured", "Featured" } }
		for _, category in ipairs(VB_NametagCatalog.CATEGORIES) do
			if filled(category.id) then v10[#v10 + 1] = { category.id, category.label } end
		end
		tabs2 = VB_UI.tabs(frame3, v10, function(p2)
			v6 = p2
			scroll.CanvasPosition = Vector2.zero
			v5.refresh()
		end, { Size = fromScale(1, 1) })
		tabs2(v6, true)
	end

	local offset = 200
	local function card(tag)
		local v10 = { tag = tag }
		v10.frame = VB_UI.card(scroll, {
			name = tag.Id,
			label = tag.Text,
			on = function()
				v7 = tag
				lastValue = nil
				v5.refresh()
			end,
		})
		local frame4 = VB_UI.new("Frame", v10.frame, {
			Position = fromOffset(8, 10),
			Size = UDim2.new(1, -16, 0, 32),
		})
		v10.entry, v10.fit = drawTag(frame4, tag, 18, 28)
		v10.fit(offset - 24)
		v10.foot = VB_UI.new("Frame", v10.frame, {
			Position = UDim2.new(0, 8, 1, -36),
			Size = UDim2.new(1, -16, 0, 26),
		})
		VB_UI.list(v10.foot, 6, true, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		valuesByKey[tag.Id] = v10
		return v10
	end

	function v5.refresh()
		if not self.Visible then return end
		if not filled(v6) then
			v6 = "featured"
			tabs()
		end
		if not v7 or stateOf(v7) == "hidden" then -- inferred equivalent call
			v7 = v.equipped and VB_NametagCatalog.get(v.equipped) or nil
		end

		local count2 = 0
		local set = {}
		for _, v10 in ipairs(VB_NametagCatalog.sorted(VB_NametagCatalog.all())) do
			local v11 = stateOf(v10) -- inferred equivalent call
			if not (shows(v10) and v11 ~= "hidden") then -- inferred equivalent call
				continue
			end
			count2 += 1
			local v12 = valuesByKey[v10.Id] or card(v10)
			local frame4 = v12.frame
			local frame5 = v12.frame
			frame4.LayoutOrder = count2
			frame5.Visible = true
			set[v12] = true
			local key = v11 .. v10.Id .. (v11 == "buy" and ShopState.balance >= v10.Price and "y" or "n")
			if v12.key ~= key then
				v12.key = key
				VB_UI.clear(v12.foot)
				if v11 == "buy" then
					VB_UI.coins(v12.foot, v10.Price, "strong")
					if v10.Event then VB_UI.badge(v12.foot, "Limited", "Limited", "clock") end
				elseif v11 == "equipped" then
					VB_UI.badge(v12.foot, "Equipped", "accent", "check")
				else
					VB_UI.badge(
						v12.foot,
						v10.Special and "Gifted" or "Owned",
						"good",
						v10.Special and "gift" or "check"
					)
				end
			end
			VB_UI.selectCard(v12.frame, v10 == v7)
		end

		for _, v10 in pairs(valuesByKey) do
			if not set[v10] then v10.frame.Visible = false end
			v10.shown = set[v10] == true
		end

		if frame2:GetAttribute("Tag") ~= (v7 and v7.Id or "") then
			frame2:SetAttribute("Tag", v7 and v7.Id or "")
			VB_UI.clear(frame2)
			v8 = nil
			v9 = nil
			if v7 then
				v8, v9 = drawTag(frame2, v7, 24, 34)
				v9(v5.slotW or 300)
			end
		end
		p.stage.tag(v7)
		if not v7 then
			text2.Text = "Pick a nametag to see it on your name."
			button.Visible = false
		else
			local v10 = stateOf(v7) -- inferred equivalent call
			button.Visible = true
			local v11 = v7.Price and v7.Price - ShopState.balance or 0
			text2.Text = v7.Event and VB_NametagCatalog.EVENT_NOTE[v7.Event]
				or VB_UI.device == "phone" and LocalPlayer.DisplayName
				or VB_NametagCatalog.TIER_NAMES[v7.Tier]
				or ""
			VB_UI.tag(text2, "Tx", "Muted")
			if flag then
				VB_UI.setButton(button, { text = "One moment...", icon = "", disabled = true })
			elseif v10 == "buy" and v11 > 0 then
				text2.Text = ("You need %s more Greed Coins."):format(commas(v11))
				VB_UI.tag(text2, "Tx", "Bad")
				VB_UI.setButton(button, {
					text = "Buy for " .. commas(v7.Price),
					icon = "coin",
					kind = "primary",
					disabled = true,
				})
			elseif v10 == "buy" then
				VB_UI.setButton(button, {
					text = lastValue == v7 and "Confirm" or "Buy for " .. commas(v7.Price),
					icon = lastValue == v7 and "check" or "coin",
					kind = "primary",
					disabled = false,
				})
			elseif v10 == "owned" then
				VB_UI.setButton(button, {
					text = "Equip",
					icon = "check",
					kind = "primary",
					disabled = false,
				})
			else
				VB_UI.setButton(button, {
					text = "Unequip",
					icon = "close",
					kind = "normal",
					disabled = false,
				})
			end
		end
		VB_UI.setButton(button2, {
			text = reduced() and "Animations: off" or "Animations: on", -- inferred equivalent call
		})
	end

	local function ask(p2, p3, p4, p5)
		flag = true
		lastValue = nil
		v5.refresh()
		local success, result = pcall(p2.InvokeServer, p2, p3)
		flag = false
		if not success or type(result) ~= "table" then
			ShopNotifications.toast("Could not reach the server. Try again.", "error")
		else
			if result.snapshot then apply(result.snapshot) end
			ShopNotifications.toast(result.ok and p4 or result.message or p5, result.ok and "success" or "error")
		end
		v5.refresh()
	end
	function v5.act()
		local v10 = v7
		if flag or not v10 then return end

		local v11 = stateOf(v10) -- inferred equivalent call
		if v11 == "owned" then
			task.spawn(ask, RequestNametagEquip, v10.Id, v10.Text .. " equipped.", "Could not change your tag.")
			return
		end
		if v11 == "equipped" then
			task.spawn(ask, RequestNametagEquip, nil, "Nametag removed.", "Could not change your tag.")
			return
		end
		if ShopState.balance < v10.Price then
			ShopNotifications.toast("Not enough Greed Coins.", "error")
			return
		end
		if lastValue == v10 then
			task.spawn(
				ask,
				RequestNametagBuy,
				v10.Id,
				v10.Text .. " is yours! Press Equip to wear it.",
				"Could not buy this tag."
			)
			return
		end

		lastValue = v10
		count += 1
		local previousCount = count
		v5.refresh()
		task.delay(3, function()
			if previousCount == count and lastValue == v10 then
				lastValue = nil
				v5.refresh()
			end
		end)
	end

	local heartbeatConnection
	local function run(p2) -- 2 equivalent calls inferred from this helper
		if heartbeatConnection then
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
		if not p2 then return end
		local elapsed = 0
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.08 then return end
			elapsed = 0
			if reduced() then -- inferred equivalent call
				return
			end
			local now = os.clock()
			for _, v10 in pairs(valuesByKey) do
				if v10.shown and v10.entry.animated then VB_NametagStyles.apply(v10.entry, now) end
			end
			if v8 and v8.animated then VB_NametagStyles.apply(v8, now) end
			p.stage.tickTag(now)
		end)
	end
	LocalPlayer:GetAttributeChangedSignal("VBReduceTagAnim"):Connect(function()
		for _, v10 in pairs(valuesByKey) do
			VB_NametagStyles.apply(v10.entry, 0)
		end
		if v8 then VB_NametagStyles.apply(v8, 0) end
		v5.refresh()
	end)

	function v5.layout()
		local width = p.width()
		local isPhone = VB_UI.device == "phone"
		local rowH = VB_UI.rowH()
		local v10 = isPhone and 156 or 176
		local v11 = if isPhone then 64 else rowH * 2 + 28
		frame.Size = UDim2.new(1, 0, 0, v11)
		button.Position, button.Size = UDim2.new(1, -10, 0, 10), fromOffset(v10, rowH)
		local udim = isPhone and UDim2.new(1, -18 - v10, 0, 10) or UDim2.new(1, -10, 0, 18 + rowH)
		local udim2 = fromOffset(v10, rowH)
		button2.Position = udim
		button2.Size = udim2
		v5.slotW = width - (isPhone and v10 * 2 + 52 or v10 + 44)
		local udim3 = fromOffset(12, isPhone and 6 or 12)
		local udim4 = fromOffset(v5.slotW, isPhone and 32 or 36)
		frame2.Position = udim3
		frame2.Size = udim4
		text.Position, text.Size = fromOffset(12, 48), fromOffset(v5.slotW, 22)
		text.Visible = not isPhone
		text2.Position, text2.Size = fromOffset(12, isPhone and 39 or 72), fromOffset(v5.slotW, 20)
		if v9 then v9(v5.slotW) end
		frame3.Position, frame3.Size = fromOffset(0, v11 + 6), UDim2.new(1, 0, 0, 48)
		scroll.Position, scroll.Size = fromOffset(0, v11 + 60), UDim2.new(1, 0, 1, -v11 - 60)
		BrowseCards.fit(grid, width - 24, isPhone and 170 or 190, 90)
		offset = grid.CellSize.X.Offset
		for _, v12 in pairs(valuesByKey) do
			v12.fit(offset - 24)
		end
		if self.Visible then p.stage.place(nil) end
	end
	function v5.show(_, value)
		self.Visible = true
		local v10 = type(value) == "string" and VB_NametagCatalog.get(value)
		if v10 and stateOf(v10) ~= "hidden" then -- inferred equivalent call
			v7 = v10
			v6 = v10.Special and "special" or v10.Category or v6
		end
		tabs()
		p.stage.place(nil)
		v5.refresh()
		run(false) -- inferred equivalent call
		local elapsed = 0
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.08 then return end
			elapsed = 0
			if reduced() then -- inferred equivalent call
				return
			end
			local now = os.clock()
			for _, v11 in pairs(valuesByKey) do
				if v11.shown and v11.entry.animated then VB_NametagStyles.apply(v11.entry, now) end
			end
			if v8 and v8.animated then VB_NametagStyles.apply(v8, now) end
			p.stage.tickTag(now)
		end)

		if os.clock() - v4 > 20 then
			task.spawn(function()
				local success, result = pcall(RequestNametagData.InvokeServer, RequestNametagData)
				if success and type(result) == "table" and result.ok then apply(result.snapshot) end
			end)
		end
	end
	function v5.hide()
		run(false) -- inferred equivalent call
		lastValue = nil
		self.Visible = false
		p.stage.clear()
	end
	local v10 = ""
	local function sections(): string -- 2 equivalent calls inferred from this helper
		return tostring(filled("special")) .. tostring(filled("event"))
	end
	for _, event in pairs(VB_NametagCatalog.EVENTS) do
		ReplicatedStorage:GetAttributeChangedSignal(event):Connect(function() fn() end)
	end
	fn = function()
		if not self.Visible then return end
		if v10 ~= sections() then -- inferred equivalent call
			v10 = sections() -- inferred equivalent call
			tabs()
		end
		v5.refresh()
	end
	return v5
end
return TagShopUI