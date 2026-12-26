local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumShop = require(ReplicatedStorage:WaitForChild("VB_DrumShop"))
local VB_DrumShopLooks = require(ReplicatedStorage:WaitForChild("VB_DrumShopLooks"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local ShopState = require(script.Parent.ShopState)
local ShopNotifications = require(script.Parent.ShopNotifications)
local BrowseCards = require(script.Parent.BrowseCards)
local Thumbs = require(script.Parent.Parent:WaitForChild("VB_DrumKitClient"):WaitForChild("Thumbs"))
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local commas = VB_UI.commas

local v = {
	kit = "Drum kit",
	colour = "Colour pack",
	finish = "Shell finish",
	two = "Two-colour shell",
	head = "Head art",
	part = "Drum part",
}
local v2 = {
	kit = "You get the kit, and every part, colour, finish and head art in it for your own kits too.",
	colour = "Yours for good. Changing between colours you own is always free.",
	finish = "Use it on any drum shell, in your own colours where the finish allows it.",
	two = "Pick two colours for each drum. It goes with every finish.",
	head = "A printed head for any drum in your kits.",
	part = "Use it as often as you like, in all of your kits.",
}

local function picture(p, p2)
	if p2.kind == "colour" then
		local frame = VB_UI.new("Frame", p, {
			AnchorPoint = Vector2.one / 2,
			Position = fromScale(0.5, 0.5),
			Size = fromScale(0.8, 0.62),
		})
		VB_UI.new("UIAspectRatioConstraint", frame, { AspectRatio = 2.1 })
		if p2.ref == "any" then
			local frame2 = VB_UI.new("Frame", frame, {
				Size = fromScale(1, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0,
				radius = 9,
			})
			local colorSequenceKeypoints = {}
			for i = 0, 6 do
				colorSequenceKeypoints[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 0.85, 1))
			end
			VB_UI.new("UIGradient", frame2, {
				Color = ColorSequence.new(colorSequenceKeypoints),
			})
			return
		end
		for _, list in ipairs(VB_DrumShop.PALETTES) do
			if list.id == p2.ref then
				for i, item in ipairs(list) do
					VB_UI.new("Frame", frame, {
						Position = fromScale((i - 1) % 4 / 4 + 0.01, (i - 1) // 4 / 2 + 0.02),
						Size = fromScale(0.23, 0.46),
						BackgroundColor3 = Color3.fromHex(item[1]),
						BackgroundTransparency = 0,
						radius = 6,
						line = "LineSoft",
					})
				end
			end
		end
		return
	end
	local viewportFrame = VB_UI.new("ViewportFrame", p, {
		Name = "DrumPicture",
		Size = fromScale(1, 1),
	})
	if p2.kind == "kit" then
		Thumbs.kit(viewportFrame, VB_DrumKits.PRESET[p2.ref].kit)
	elseif p2.kind == "part" then
		Thumbs.model(viewportFrame, p2.ref)
	elseif p2.kind == "head" then
		Thumbs.look(
			viewportFrame,
			"kick_studio",
			{ h = p2.ref, f = "plain", sc = "151518" },
			Vector3.new(0.22, 0.08, -1)
		)
	elseif p2.kind == "two" then
		Thumbs.look(viewportFrame, "tom_rack", { tm = p2.ref, f = "plain", sc = "2B5FD0", s2 = "F2D13B" })
	elseif p2.ref == "neon" then
		Thumbs.look(viewportFrame, "tom_rack", { nt = 1, f = "plain", sc = "151518", rc = "00E5FF" })
	else
		Thumbs.look(viewportFrame, "tom_rack", { f = p2.ref, sc = "5AA0E0" })
	end
	return viewportFrame
end

local function bigPicture(p, p2)
	local v3 = picture(p, p2)
	if not v3 then return end
	v3.Active = true
	local v4, v5
	local function turn(ry) -- 2 equivalent calls inferred from this helper
		local currentCamera = v3.CurrentCamera
		if currentCamera then
			currentCamera.CFrame = currentCamera.Focus
				* CFrame.Angles(0, ry, 0)
				* currentCamera.Focus:ToObjectSpace(currentCamera.CFrame)
		end
	end
	local v6 = {
		RunService.Heartbeat:Connect(function(dt)
			if not (v5 or VB_UI.motion.reduced()) then
				turn(dt * 0.35) -- inferred equivalent call
			end
		end),
		UserInputService.InputChanged:Connect(function(input)
			if
				v4
				and (
					input == v4
					or v4.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			then
				turn((v5 - input.Position.X) * 0.011) -- inferred equivalent call
				v5 = input.Position.X
			end
		end),
		UserInputService.InputEnded:Connect(function(input)
			if input == v4 then v4 = nil end
		end),
	}
	v3.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local x = input.Position.X
			v4 = input
			v5 = x
		end
	end)
	v3.Destroying:Connect(function()
		for _, connection in ipairs(v6) do
			connection:Disconnect()
		end
	end)
end

local VBDrumShopUI = {}
function VBDrumShopUI:build(data)
	local v3 = "kit"
	local v4
	local flag = false
	local valuesByKey = {}
	local valuesByKey2 = {}
	local v5 = {}

	local scroll = VB_UI.scroll(self, { Name = "Kinds", ScrollBarThickness = 0 }, 8, true)
	local scroll2 = VB_UI.scroll(self, {
		Name = "Catalog",
		pad = { 2, 2, 12, 12 },
	}, 10)
	local box = VB_UI.box(scroll2, { Name = "Cards", LayoutOrder = 2 })
	local grid = VB_UI.grid(box, { 170, 180 }, 10)
	local empty = VB_UI.empty(scroll2, "drums", "Nothing here yet", "Everything you buy for your drums shows up here.")
	empty.LayoutOrder = 3
	local clone = table.clone(VB_DrumShop.SECTIONS)
	clone[#clone + 1] = { "mine", "Mine" }
	for i, v6 in ipairs(clone) do
		local _, v7 = BrowseCards.chip(scroll, v6[2], function()
			v3 = v6[1]
			scroll2.CanvasPosition = Vector2.zero
			v5.refresh()
		end, i)
		valuesByKey2[v6[1]] = v7
	end

	local itemPage = BrowseCards.itemPage(self, data, function() v5.closeItem() end)
	local para = VB_UI.para(itemPage.info, "", "body", { LayoutOrder = 2, tx = "Text" })
	local para2 = VB_UI.para(itemPage.info, "", "body", { LayoutOrder = 3 })
	local box2 = VB_UI.box(itemPage.info, { Name = "Facts", LayoutOrder = 4 })
	local grid2 = VB_UI.grid(box2, { 150, 40 }, 10)
	local button = VB_UI.button(itemPage.actions, {
		name = "BuyDrums",
		text = "",
		icon = "coin",
		kind = "primary",
		on = function() v5.buy(v4) end,
	})
	local button2 = VB_UI.button(itemPage.actions, {
		name = "TryDrums",
		text = "",
		icon = "wrench",
		props = { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) },
		on = function()
			local v6 = v4
			data.win.close(true)
			if
				VB_SheetsBus.openDrumKitEditor
				and VB_SheetsBus.openDrumKitEditor(v6.kind == "kit" and "preset:" .. v6.ref or nil)
				and v6.kind ~= "kit"
			then
				ShopNotifications.toast("Open a kit and tap a drum. You can try everything before you buy it.", "info")
			end
		end,
	})

	local function facts(data2)
		if data2.kind == "part" then
			for _, cat in ipairs(VB_DrumKits.CATS) do
				if cat[1] == VB_DrumKits.MODEL[data2.ref].cat then
					return {
						{ "Kind", cat[2]:sub(1, 1) .. cat[2]:sub(2):lower() },
					}
				end
			end
		end
		if data2.kind == "colour" then
			return {
				{ "Colours", data2.ref == "any" and "All of them" or tostring(#data2.gives) },
			}
		else
			if data2.kind ~= "kit" then return {} end
			local kit = VB_DrumKits.PRESET[data2.ref].kit
			local v6 = { drums = 0, cymbals = 0, fin = nil, art = nil }
			for _, child in ipairs(kit.c) do
				local cat = VB_DrumKits.MODEL[child.m].cat
				if VB_DrumKits.DRUMS[cat] then
					v6.drums += 1
					v6.fin = child.f ~= "plain" and child.f or v6.fin
					if cat == "kick" then v6.art = child.h end
				elseif VB_DrumKits.CYMBALS[cat] then
					v6.cymbals += 1
				end
			end
			return {
				{ "Parts", tostring(#kit.c) },
				{ "Drums", tostring(v6.drums) },
				{ "Cymbals", tostring(v6.cymbals) },
				{ "Finish", VB_DrumShopLooks.FINISH[v6.fin or "plain"].name },
				{ "Front head", VB_DrumShopLooks.HEAD[v6.art or "coated"].name },
			}
		end
	end
	local function drawItem()
		local v6 = v4
		local owns = VB_DrumShop.owns(ShopState.drums, v6)
		local v7 = {
			{ v6.rarity, v6.rarity, "star" },
		}
		if owns then table.insert(v7, 1, BrowseCards.BADGE.owned) end
		itemPage.setHead(v6.name, v[v6.kind], v7)
		para.Text, para2.Text = v6.text .. ".", v2[v6.kind]
		if not owns and select(2, VB_DrumShop.cost(ShopState.drums, v6)) < v6.price then
			para2.Text ..= " You have part of it already, so you pay only for the rest."
		end
		BrowseCards.facts(box2, facts(v6))
		button.Visible = not owns
		button2.Size = UDim2.new(owns and 1 or 0.5, owns and 0 or -5, 1, 0)
		button.Size = UDim2.new(0.5, -5, 1, 0)
		VB_UI.setButton(button2, {
			text = owns and "Open the builder" or VB_UI.device == "phone" and "Try" or "Try in the builder",
			kind = owns and "primary" or "normal",
		})
		if owns then
			itemPage.say("It is yours. Use it in the drum kit builder.", "Good")
		else
			local _, v8 = VB_DrumShop.cost(ShopState.drums, v6)
			local v9 = v8 - ShopState.balance
			VB_UI.setButton(button, {
				text = flag and "One moment..." or VB_UI.device == "phone" and commas(v8) or "Buy for " .. commas(v8),
				disabled = flag or not ShopState.loaded or v9 > 0,
			})
			if not ShopState.loaded then
				itemPage.say("Loading your coins...")
			elseif v9 > 0 then
				itemPage.say(
					("You have %s. You need %s more Greed Coins."):format(commas(ShopState.balance), commas(v9)),
					"Bad"
				)
			else
				itemPage.say(("You have %s. %s left after buying."):format(commas(ShopState.balance), commas(-v9)))
			end
		end
		itemPage.fit()
		data.stage.pedal(v6, bigPicture)
	end

	function v5.buy(p)
		if flag or not p then return end
		local cost, v6 = VB_DrumShop.cost(ShopState.drums, p)
		VB_UI.dialog({
			title = "Confirm purchase", text = ("Buy %s for %s Greed Coins?\nYou will have %s left."):format(
				p.name,
				commas(v6),
				commas(ShopState.balance - v6)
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
							v5.refresh()
							local buyDrums, v7 = ShopState.buyDrums(cost, v6)
							flag = false
							ShopNotifications.toast(
								buyDrums and p.name .. " is yours!" or v7,
								buyDrums and "success" or "error",
								buyDrums and "buy" or nil
							)
							if not buyDrums then data.desync() end
							v5.refresh()
						end)
					end,
				},
			},
		})
	end
	local function drawBrowse()
		local count = 0

		for i, item in ipairs(VB_DrumShop.ITEMS) do
			local owns = VB_DrumShop.owns(ShopState.drums, item)
			local visible = v3 == item.kind or v3 == "mine" and owns
			local v6 = valuesByKey[item.id]
			if visible and not v6 then
				v6 = BrowseCards.itemCard(box, item.id, function() v5.openItem(item) end)
				v6.frame.LayoutOrder = i
				valuesByKey[item.id] = v6
				picture(v6.pic, item)
			end
			if v6 then v6.frame.Visible = visible end
			if visible then
				count += 1
				v6:update({
					title = item.name,
					sub = item.rarity,
					price = owns and "" or commas(select(2, VB_DrumShop.cost(ShopState.drums, item))),
					coin = not owns,
					badge = owns and BrowseCards.BADGE.owned or nil,
				})
			end
		end
		empty.Visible = count == 0
		for k, v6 in pairs(valuesByKey2) do
			v6(k == v3)
		end
		data.stage.clear()
	end

	function v5.openItem(p)
		v4 = p
		VB_UI.closeDialog()
		local frame = itemPage.frame
		scroll.Visible = false
		scroll2.Visible = false
		frame.Visible = true
		itemPage.info.CanvasPosition = Vector2.zero
		v5.layout()
		drawItem()
	end
	function v5.closeItem()
		v4 = nil
		VB_UI.closeDialog()
		local frame = itemPage.frame
		frame.Visible = false
		scroll.Visible = true
		scroll2.Visible = true
		data.stage.place(nil)
		v5.refresh()
	end
	function v5.refresh()
		if not self.Visible then return end
		if v4 then
			drawItem()
		else
			drawBrowse()
		end
	end
	function v5.layout()
		local v6 = VB_UI.rowH() + 2
		scroll.Size = UDim2.new(1, 0, 0, v6)
		scroll2.Position, scroll2.Size = fromOffset(0, v6 + 8), UDim2.new(1, 0, 1, -v6 - 8)
		BrowseCards.fit(
			grid,
			data.width() - 24,
			if VB_UI.device == "phone" then 158 else 168,
			BrowseCards.CARD[VB_UI.device]
		)
		for _, v7 in pairs(valuesByKey) do
			v7:layout()
		end
		itemPage.layout()
		if itemPage.infoWidth then BrowseCards.fit(grid2, itemPage.infoWidth - 24, 130, 40) end
		if self.Visible then data.stage.place(v4 and itemPage.holder or nil) end
	end
	function v5.show(_, value)
		self.Visible = true
		Thumbs.resume()
		if valuesByKey2[value or ""] then v3 = value end
		if VB_DrumShop.ITEM[value or ""] then
			v5.openItem(VB_DrumShop.ITEM[value])
		else
			v5.closeItem()
		end
	end
	function v5.hide()
		self.Visible = false
		VB_UI.closeDialog()
		data.stage.clear()
	end
	return v5
end
return VBDrumShopUI