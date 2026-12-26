local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_PedalCatalog = require(ReplicatedStorage:WaitForChild("VB_PedalCatalog"))
local ShopState = require(script.Parent.ShopState)
local ShopNotifications = require(script.Parent.ShopNotifications)
local BrowseCards = require(script.Parent.BrowseCards)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local LocalPlayer = Players.LocalPlayer
local commas = VB_UI.commas

local function drawPedal(pic, data)
	local frame = VB_UI.new("Frame", pic, {
		Name = "PedalPicture",
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		Size = fromOffset(142, 174),
	})
	local uiScale = VB_UI.new("UIScale", frame, {})
	local offset = 142
	local function fit() -- 1 equivalent call inferred from this helper
		uiScale.Scale = math.clamp(
			math.min((pic.AbsoluteSize.X - 12) / offset, (pic.AbsoluteSize.Y - 12) / 174),
			0.05,
			2.4
		)
	end

	local root = pic:FindFirstAncestor("Root")
	local uiScale2 = root and root:FindFirstChildOfClass("UIScale")
	local function fitZoom() -- 3 equivalent calls inferred from this helper
		fit() -- inferred equivalent call
		uiScale.Scale /= uiScale2 and uiScale2.Scale or 1
	end
	fitZoom() -- inferred equivalent call

	pic:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if frame.Parent then
			fitZoom() -- inferred equivalent call
		end
	end)
	local virtualBand = LocalPlayer.PlayerGui:FindFirstChild("VirtualBand")
	for _, frame2 in ipairs(virtualBand and virtualBand:GetDescendants() or {}) do
		if frame2.Name == data.PedalId and frame2:IsA("Frame") and frame2:FindFirstChild("Footswitch") then
			local clone = frame2:Clone()
			if frame2.Size.X.Scale == 0 and frame2.Size.X.Offset > 142 then
				offset = frame2.Size.X.Offset
				fitZoom() -- inferred equivalent call
			end
			local anchorPoint = Vector2.one / 2
			local udim = fromScale(0.5, 0.5)
			local udim2 = fromOffset(offset, 174)
			clone.Visible = true
			clone.AnchorPoint = anchorPoint
			clone.Position = udim
			clone.Size = udim2
			clone.Rotation = 0
			for _, descendant in ipairs(clone:GetDescendants()) do
				if
					descendant.Name == "Cable"
					or descendant.Name == "TrialTag"
					or descendant:IsA("LuaSourceContainer")
				then
					descendant:Destroy()
				elseif descendant:IsA("GuiObject") then
					descendant.Active = false
					descendant.Selectable = false
					if descendant:IsA("GuiButton") then descendant.Interactable = false end
					if descendant:IsA("TextBox") then descendant.TextEditable = false end
					if descendant:IsA("TextLabel") and descendant.Text == "Label" then
						descendant.Text = ""
					end
				end
			end
			clone.Parent = frame
			return
		end
	end
	local frame2 = VB_UI.new("Frame", frame, {
		Size = fromScale(1, 1),
		BackgroundColor3 = data.Color,
		BackgroundTransparency = 0,
		radius = 12,
		line = "Line",
	})
	VB_UI.text(frame2, data.DisplayName, "heading", {
		Position = fromOffset(8, 96),
		Size = UDim2.new(1, -16, 0, 48),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	for i = 1, 3 do
		VB_UI.new("Frame", frame2, {
			Position = fromOffset(i * 38 - 26, 24),
			Size = fromOffset(28, 28),
			bg = "Sunk",
			radius = "full",
			line = "Line",
		})
	end
end
local PedalShopUI = {}
function PedalShopUI:build(data)
	local thread
	local flag = false
	local valuesByKey = {}
	local enabled = VB_PedalCatalog.enabled()
	local v = {}
	local openItem, closeItem

	local function status(p) -- 4 equivalent calls inferred from this helper
		return ShopState.pedalStatus(p.PedalId)
	end
	local function robuxOf(p) -- 2 equivalent calls inferred from this helper
		return ShopState.robux[p.PedalId] or p.RobuxFallback
	end

	local function call(p, p2) -- 3 equivalent calls inferred from this helper
		local success, result = pcall(p.InvokeServer, p, p2)
		if not success or type(result) ~= "table" then
			ShopNotifications.toast("Could not reach the server. You were not charged.", "error")
			return nil
		end
		return result
	end
	local function promptRobux(pedalId) -- 2 equivalent calls inferred from this helper
		if flag then return end
		flag = true
		task.spawn(function()
			local result = call(data.remotes.pedalRobux, pedalId) -- inferred equivalent call
			flag = false
			if result and not result.ok then
				ShopNotifications.toast(tostring(result.message or "Could not open the purchase window."), "error")
			end
		end)
	end

	local scroll = VB_UI.scroll(self, {
		Name = "Catalog",
		pad = { 2, 2, 12, 12 },
	}, 12)
	local strip, _, v2, v3 = BrowseCards.strip(scroll, "layers", "All Pedals pass", "", {
		"",
		function()
			if not ShopState.pedals.pass then
				promptRobux("ALL") -- inferred equivalent call
			end
		end,
		"primary",
	})
	strip.LayoutOrder = 1
	local badge = VB_UI.badge(strip, "Owned", "good", "check", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Visible = false,
	})
	local box = VB_UI.box(scroll, { Name = "Cards", LayoutOrder = 2 })
	local grid = VB_UI.grid(box, { 170, 180 }, 10)
	for i, v4 in ipairs(enabled) do
		local itemCard = BrowseCards.itemCard(box, v4.PedalId, function() openItem(v4) end)
		itemCard.frame.LayoutOrder = i
		valuesByKey[v4.PedalId] = itemCard
		BrowseCards.later(function() drawPedal(itemCard.pic, v4) end)
	end

	local itemPage = BrowseCards.itemPage(self, data, function() closeItem() end)
	itemPage.rows = 2
	local para = VB_UI.para(itemPage.info, "", "body", { LayoutOrder = 2, tx = "Text" })
	local para2 = VB_UI.para(itemPage.info, "", "caption", { LayoutOrder = 3 })
	local button = VB_UI.button(itemPage.actions, {
		name = "BuyCoins",
		text = "",
		icon = "coin",
		kind = "primary",
		on = function() v.buy(thread) end,
	})
	local button2 = VB_UI.button(itemPage.actions, {
		name = "BuyRobux",
		text = "",
		on = function()
			if thread then
				promptRobux(thread.PedalId) -- inferred equivalent call
			end
		end,
	})
	local button3 = VB_UI.button(itemPage.actions, {
		name = "TryIt",
		text = "",
		icon = "play",
		on = function() v.try(thread) end,
	})

	local function drawItem()
		local v4 = thread
		local status2 = status(thread) -- inferred equivalent call
		local isOwned = status2 == "owned"
		local v5 = {
			{ v4.Rarity, v4.Rarity, "star" },
		}
		if isOwned then
			table.insert(v5, 1, { ShopState.pedals.pass and "Owned, All Pedals pass" or "Owned", "good", "check" })
		end
		itemPage.setHead(v4.DisplayName, "Pedal", v5)
		para.Text = v4.Description or ""
		button.Visible = not isOwned
		button2.Visible = not isOwned
		button3.Visible = not isOwned
		para2.Visible = not isOwned
		if isOwned then
			itemPage.say("Switch it on with the pedalboard on your guitar screen.")
		else
			local v6 = v4.Price - ShopState.balance
			VB_UI.setButton(button, {
				text = "Buy for " .. commas(v4.Price),
				icon = "coin",
				disabled = not ShopState.loaded or v6 > 0,
			})
			VB_UI.setButton(button2, {
				text = ("Buy for %s R$"):format(tostring(robuxOf(v4))), -- inferred equivalent call
			})
			if v6 > 0 then
				itemPage.say(
					("You have %s. You need %s more Greed Coins."):format(commas(ShopState.balance), commas(v6)),
					"Bad"
				)
			else
				itemPage.say(("You have %s. %s left after buying."):format(commas(ShopState.balance), commas(-v6)))
			end
			if status2 == "trial" then
				VB_UI.setButton(button3, {
					text = ("Trying: %ds left"):format(math.ceil(ShopState.trialLeft(v4.PedalId))),
					disabled = true,
				})
				para2.Text = "Go play! It switches off by itself when the time runs out."
			elseif ShopState.pedals.used[v4.PedalId] then
				VB_UI.setButton(button3, { text = "Trial used", disabled = true })
				para2.Text = "You already tried this pedal this visit."
			else
				VB_UI.setButton(button3, {
					text = ("Try it (%d seconds)"):format(VB_PedalCatalog.TRIAL_SECONDS),
					disabled = false,
				})
				para2.Text = "Try it puts your guitar in your hands with this pedal switched on. Free, once per pedal."
			end
		end
		itemPage.fit()
		data.stage.pedal(v4, drawPedal)
	end
	local function placeButtons()
		local isOwned = thread and status(thread) == "owned" -- inferred equivalent call
		itemPage.rows = if isOwned then 0 else 2
		itemPage.layout()
		local rowH = itemPage.rowH
		button.Position, button.Size = fromOffset(0, 0), UDim2.new(0.5, -5, 0, rowH)
		button2.Position, button2.Size = UDim2.new(0.5, 5, 0, 0), UDim2.new(0.5, -5, 0, rowH)
		button3.Position, button3.Size = fromOffset(0, rowH + 8), UDim2.new(1, 0, 0, rowH)
	end

	local function drawBrowse()
		for _, thread2 in ipairs(enabled) do
			local status2 = status(thread2) -- inferred equivalent call

			valuesByKey[thread2.PedalId]:update({
				title = thread2.DisplayName, sub = thread2.Rarity .. (thread2.IsFeatured and "  ·  Featured" or ""),
				price = status2 == "owned" and "" or commas(thread2.Price), coin = status2 ~= "owned", dim = status2 == "owned", robux = status2 ~= "owned"
					and ("or %s R$"):format(tostring(robuxOf(thread2))) -- inferred equivalent call
					or nil,
				badge = status2 == "owned" and BrowseCards.BADGE.owned
					or status2 == "trial" and { "Trying", "info", "clock" }
					or nil,
			})
		end
		local pass = ShopState.pedals.pass
		v3.Visible = not pass
		badge.Visible = pass
		v2.Text = pass and "Thank you! Every pedal is yours, including all future ones."
			or "Every pedal, including all pedals added in the future. One-time purchase."
		VB_UI.setButton(v3, {
			text = ShopState.robux.ALL and ("Buy for %s R$"):format(tostring(ShopState.robux.ALL)) or "Buy pass",
		})
	end

	function v.buy(data2)
		if flag or not data2 then return end
		local v4 = data2.Price - ShopState.balance
		if v4 > 0 then
			ShopNotifications.toast(("You need %s more Greed Coins."):format(commas(v4)), "error")
			return
		end
		VB_UI.dialog({
			title = "Confirm purchase", text = ("Buy %s for %s Greed Coins?\nYou will have %s left."):format(
				data2.DisplayName,
				commas(data2.Price),
				commas(-v4)
			),
			buttons = {
				{ "Cancel", "normal" },
				{
					"Buy",
					"primary",
					function()
						task.spawn(function()
							if flag then return end
							flag = true
							VB_UI.setButton(button, { text = "One moment...", disabled = true })
							local result = call(data.remotes.pedalBuy, data2.PedalId) -- inferred equivalent call
							flag = false
							if result and result.ok then
								if type(result.balance) == "number" and result.balance ~= ShopState.balance then
									ShopState.setBalance(result.balance, 0, "sync")
								end
							elseif result then
								ShopNotifications.toast(
									tostring(result.message or "Could not buy this pedal."),
									"error"
								)
								data.desync()
							end
							v.refresh()
						end)
					end,
				},
			},
		})
	end

	function v.try(player)
		if flag or not player then return end
		flag = true
		task.spawn(function()
			local result = call(data.remotes.pedalTrial, player.PedalId) -- inferred equivalent call
			flag = false
			if not result then return end
			if not result.ok then
				ShopNotifications.toast(tostring(result.message or "Could not start the trial."), "error")
				data.desync()
				return
			end
			data.win.close()
			local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
			local guitar = backpack and backpack:FindFirstChild("Guitar")
			if humanoid and guitar then humanoid:EquipTool(guitar) end
			ShopNotifications.toast(
				("Trying %s for %d seconds. Play!"):format(player.DisplayName, VB_PedalCatalog.TRIAL_SECONDS),
				"info"
			)
		end)
	end

	function openItem(p)
		thread = p
		local frame = itemPage.frame
		scroll.Visible = false
		frame.Visible = true
		itemPage.info.CanvasPosition = Vector2.zero
		v.layout()
		v.refresh()
	end
	function closeItem()
		thread = nil
		VB_UI.closeDialog()
		local frame = itemPage.frame
		frame.Visible = false
		scroll.Visible = true
		data.stage.place(nil)
		data.stage.clear()
		v.refresh()
	end
	local lastValue
	function v.refresh()
		if not self.Visible then return end
		if not thread then
			drawBrowse()
			return
		end
		local isOwned = status(thread) == "owned" -- inferred equivalent call
		if isOwned ~= lastValue then
			lastValue = isOwned
			placeButtons()
		end
		drawItem()
	end
	function v.layout()
		BrowseCards.fit(
			grid,
			data.width() - 24,
			if VB_UI.device == "phone" then 158 else 168,
			BrowseCards.CARD[VB_UI.device]
		)
		for _, v4 in pairs(valuesByKey) do
			v4:layout()
		end
		placeButtons()
		if self.Visible then data.stage.place(thread and itemPage.holder or nil) end
	end
	local count = 0
	function v.show(_, value)
		self.Visible = true
		local v4 = type(value) == "string" and VB_PedalCatalog.get(value)
		if v4 and valuesByKey[v4.PedalId] then
			openItem(v4)
		else
			closeItem()
		end
		count += 1
		local previousCount = count
		task.spawn(function()
			while previousCount == count do
				task.wait(0.5)
				if previousCount ~= count then return end
				for k in pairs(ShopState.pedals.trials) do
					if ShopState.trialLeft(k) > 0 then
						v.refresh()
						break
					end
				end
			end
		end)
	end

	function v.hide()
		count += 1
		self.Visible = false
		VB_UI.closeDialog()
		data.stage.clear()
	end
	return v
end

ShopState.on("pedals", function(list, cx)
	for _, item in ipairs(list) do
		local v = VB_PedalCatalog.get(item)
		if v then
			ShopNotifications.toast(("%s unlocked!"):format(v.DisplayName), "success", "buy")
		end
	end
	if cx then
		ShopNotifications.toast("All Pedals pass unlocked! Every pedal is yours.", "success", "buy")
	end
end)
return PedalShopUI