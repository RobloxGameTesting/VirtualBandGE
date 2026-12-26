local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local VB_Limited = require(ReplicatedStorage:WaitForChild("VB_Limited"))
local ShopState = require(script.Parent.ShopState)
local ShopNotifications = require(script.Parent.ShopNotifications)
local BrowseCards = require(script.Parent.BrowseCards)
local Window = require(ReplicatedStorage.VB_UI.Window)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local LocalPlayer = Players.LocalPlayer
local commas = VB_UI.commas

local v = { MODEL_MISSING = "Coming soon", STOCK = "Coming soon", EXCLUSIVE = "Unobtainable", PREVIEW = "Preview only" }
local v2 = { guitar = 1, bass = 2, acoustic = 3, sax = 4, sticks = 5 }
local v3 = {
	guitar = "guitars",
	bass = "basses",
	acoustic = "acoustic guitars",
	sax = "instruments",
	sticks = "drumsticks",
	mine = "items",
}
local v4 = {
	guitar = "Electric guitar",
	bass = "Bass",
	acoustic = "Acoustic guitar",
	sax = "Saxophone",
	sticks = "Drumsticks",
}
local v5 = { Common = 1, Uncommon = 2, Rare = 3, Legendary = 4, Limited = 5 }
local v6 = {
	fire = "Fire pillar",
	lightning = "Lightning strike",
	frost = "Ice and snow",
	saber = "Neon rings",
	prism = "Rainbow crystals",
	galaxy = "Supernova",
	gold = "Coin rain",
	shadow = "Demon smoke",
	sakura = "Petal storm",
	toxic = "Toxic bubbles",
}

local function modelOf(p) -- 8 equivalent calls inferred from this helper
	return VB_SkinCatalog.MODELS[p.ModelGroup]
end
local function brandOf(p) -- 4 equivalent calls inferred from this helper
	local v7 = modelOf(p) -- inferred equivalent call
	return v7 and VB_SkinCatalog.BRANDS[v7.Brand]
end
local function inHotbar(p): boolean -- 2 equivalent calls inferred from this helper
	return p.InstrumentType == "acoustic" or p.InstrumentType == "sax"
end

local free = VB_Limited.free
local limited = VB_Limited.limited
local left = VB_Limited.left
local function closed(data)
	if data.SoldOut then
		return
			("%d R$  ·  Sold out"):format(data.SoldOut),
			("Limited time edition, %d R$. Sold out."):format(data.SoldOut)
	end
	if data.GiftOnly then return "Gift only", "A personal guitar. It is only given as a gift." end
	if data.SantaGift then return "From Santa", "From Santa: check in on 7 days." end
	local def = VB_Limited.def(data)
	if def and def.Free then
		return "Free event only", "Free for everyone while its event is on."
	end
	if def and not def.Always then
		return "Not on sale now", "Limited edition. Not on sale right now."
	end
	local serverNow = ShopState.serverNow()
	if data.ReleaseTime and serverNow < data.ReleaseTime then
		return "Starts in " .. BrowseCards.duration(data.ReleaseTime - serverNow), nil
	end
	if data.ExpireTime and data.ExpireTime <= serverNow then
		return "Season over", "No longer on sale."
	end
	return nil
end
local function visible(data): boolean
	if data.Hidden then return false end
	if ShopState.owns(data) or free(data) then return true end
	if limited(data) then return left(data) ~= 0 end
	return not data.HideUnlessOwned and not closed(data)
end
local function finishes(p)
	local result = {}
	for _, v7 in ipairs(VB_SkinCatalog.finishesOf(p)) do
		if visible(v7) then result[#result + 1] = v7 end
	end
	return result
end
local function fullName(data) -- 3 equivalent calls inferred from this helper
	local v7 = modelOf(data) -- inferred equivalent call
	if v7 and data.FinishName and #finishes(data.ModelGroup) > 1 then
		return v7.Name .. " (" .. data.FinishName .. ")"
	end
	return data.DisplayName
end
local function mark(p): nil | string -- 3 equivalent calls inferred from this helper
	return if not ShopState.owns(p)
		then nil
		elseif ShopState.isEquipped(p) and not inHotbar(p) then "equipped" -- inferred equivalent call
		else "owned"
end
local function openCard(childName, skinId) -- 3 equivalent calls inferred from this helper
	local child = ReplicatedStorage:FindFirstChild(childName)
	if child then child:Fire(skinId) end
end

local SkinShopUI = {}
function SkinShopUI:build(data)
	local lastKey = "guitar"
	local v7
	local v8 = {}
	local v9 = { show = "all", brand = nil, rarity = nil, sort = nil, text = "" }
	local flag = false
	local valuesByKey = {}
	local v10 = {}
	local modelGroup
	local refresh, openItem, closeItem
	local v11 = {}

	local frame = VB_UI.new("Frame", self, { Name = "Browse", Size = fromScale(1, 1) })
	local frame2 = VB_UI.new("Frame", frame, { Name = "Tools" })
	local input = VB_UI.input(frame2, {
		hint = "Search",
		icon = "search",
		live = function(text)
			text = text:lower()
			if text ~= v9.text then
				v9.text = text
				task.delay(0.15, function()
					if v9.text == text and not v7 then refresh() end
				end)
			end
		end,
	})
	local button = VB_UI.button(frame2, {
		name = "FilterButton",
		text = "Filter and sort",
		icon = "sliders",
		props = { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) },
		on = function() v11.filters(true) end,
	})
	local scroll = VB_UI.scroll(frame, {
		Name = "Catalog",
		pad = { 2, 2, 12, 12 },
	}, 10)
	local box = VB_UI.box(scroll, { Name = "Sale", LayoutOrder = 1 })
	VB_UI.list(box, 8)
	local box2 = VB_UI.box(scroll, { Name = "Cards", LayoutOrder = 2 })
	local grid = VB_UI.grid(box2, { 170, 180 }, 10)
	local empty = VB_UI.empty(scroll, "search", "Nothing found", "Try another word or clear the filters.")
	empty.LayoutOrder = 3
	empty.Visible = false

	local frame3 = VB_UI.new("Frame", frame, {
		Name = "Filters",
		Size = fromScale(1, 1),
		bg = "Surface",
		Visible = false,
		Active = true,
		ZIndex = 5,
	})
	local scroll2 = VB_UI.scroll(frame3, {
		Size = UDim2.new(1, 0, 1, -58),
		pad = { 2, 2, 12, 12 },
	}, 8)
	local button2 = VB_UI.button(frame3, {
		text = "Show",
		kind = "primary",
		props = { AnchorPoint = Vector2.one, Position = fromScale(1, 1) },
		on = function() v11.filters(false) end,
	})
	local button3 = VB_UI.button(frame3, {
		text = "Clear",
		icon = "refresh",
		props = { AnchorPoint = Vector2.new(0, 1), Position = fromScale(0, 1) },
		on = function()
			v9.show = "all"
			v9.brand = nil
			v9.rarity = nil
			v9.sort = nil
			v11.drawFilters()
			refresh()
		end,
	})
	local count = 0
	local function group(layoutOrder, p, key, list)
		local box3 = VB_UI.box(scroll2, { LayoutOrder = layoutOrder })
		VB_UI.list(box3, 6)
		VB_UI.text(box3, p, "strong", { LayoutOrder = 1, tx = "Muted" })
		local box4 = VB_UI.box(box3, { LayoutOrder = 2 })
		VB_UI.list(box4, 8, true, { Wraps = true })
		for i, item in ipairs(list) do
			local _, v12 = BrowseCards.chip(box4, item[2], function()
				v9[key] = item[1]
				v11.drawFilters()
				refresh()
			end, i)
			v12(v9[key] == item[1])
		end
	end
	local function inSection(p) -- 2 equivalent calls inferred from this helper
		if not visible(p) then return false end
		if lastKey == "mine" then return ShopState.owns(p) end
		return p.InstrumentType == lastKey
	end
	function v11.drawFilters()
		VB_UI.clear(scroll2)
		local v12 = {
			{ nil, "All brands" },
		}
		local raritySet = {}
		local v13 = {
			{ nil, "Every rarity" },
		}
		local brandSet = {}
		for _, v14 in ipairs(VB_SkinCatalog.list()) do
			if inSection(v14) then -- inferred equivalent call
				local v15 = modelOf(v14) -- inferred equivalent call

				if v15 and not brandSet[v15.Brand] then
					brandSet[v15.Brand] = true
					v12[#v12 + 1] = { v15.Brand, VB_SkinCatalog.BRANDS[v15.Brand].Name }
				end
				if not raritySet[v14.Rarity] then
					raritySet[v14.Rarity] = true
					v13[#v13 + 1] = { v14.Rarity, v14.Rarity }
				end
			end
		end
		table.sort(v12, function(a, b): boolean
			if a[1] == nil or b[1] == nil then return a[1] == nil and b[1] ~= nil end
			return VB_SkinCatalog.BRANDS[a[1]].SortOrder < VB_SkinCatalog.BRANDS[b[1]].SortOrder
		end)
		table.sort(v13, function(a, b): boolean return (v5[a[1]] or 0) < (v5[b[1]] or 0) end)
		if lastKey ~= "mine" then
			group(1, "Show", "show", {
				{ "all", "All" },
				{ "owned", "Owned" },
				{ "unowned", "Not owned" },
				{ "limited", "Limited" },
				{ "featured", "Featured" },
			})
		end
		group(2, "Price", "sort", { { nil, "Shop order" }, { "asc", "Low to high" }, { "desc", "High to low" } })
		if #v12 > 2 then group(3, "Brand", "brand", v12) end
		if #v13 > 2 then group(4, "Rarity", "rarity", v13) end
		VB_UI.setButton(button2, { text = ("Show %d"):format(count) })
	end
	function v11.filters(visible2)
		frame3.Visible = visible2
		frame2.Visible = not visible2
		scroll.Visible = not visible2
		if visible2 then v11.drawFilters() end
	end

	local function passes(data2, text): boolean
		if not inSection(data2) then -- inferred equivalent call
			return false
		end
		local v12 = v9
		if v12.brand and data2.Brand ~= v12.brand and modelOf(data2).Brand ~= v12.brand then -- inferred equivalent call
			return false
		end
		if v12.rarity and data2.Rarity ~= v12.rarity then return false end
		if v12.show == "owned" and not ShopState.owns(data2) or v12.show == "unowned" and ShopState.owns(data2) then
			return false
		end
		if v12.show == "limited" and not data2.IsLimited or v12.show == "featured" and not data2.IsFeatured then
			return false
		end
		if text ~= "" then
			local v13 = brandOf(data2) -- inferred equivalent call

			local v14 = modelOf(data2) -- inferred equivalent call
			local lower = ((v13 and v13.Name or "") .. " " .. (v14 and v14.Name or "") .. " " .. data2.DisplayName .. " " .. (data2.FinishName or "")):lower()
			for k in text:gmatch("%S+") do
				if not lower:find(k, 1, true) then return false end
			end
		end
		return true
	end

	local function models()
		local result = {}
		local v12 = {}
		for i, v13 in ipairs(VB_SkinCatalog.list()) do
			if passes(v13, v9.text) then
				local v14 = v12[v13.ModelGroup]
				if not v14 then
					v14 = {
						group = v13.ModelGroup,
						skins = {},
						rank = i,
						kind = v2[v13.InstrumentType] or 9,
						price = math.huge,
					}
					v12[v13.ModelGroup] = v14
					result[#result + 1] = v14
				end
				v14.skins[#v14.skins + 1] = v13
				v14.price = math.min(v14.price, v13.Price)
			end
		end
		for _, v13 in ipairs(result) do
			table.sort(v13.skins, function(a, b): boolean
				return (a.FinishOrder or 0) < (b.FinishOrder or 0)
			end)
			v13.hero = v13.skins[1]
			for _, skin in ipairs(v13.skins) do
				if mark(skin) == "equipped" then -- inferred equivalent call
					v13.hero = skin
					break
				end
			end
		end

		table.sort(result, function(a, b): boolean
			if v9.sort and a.price ~= b.price then
				return (a.price < b.price) == (v9.sort == "asc")
			end
			if a.kind ~= b.kind then return a.kind < b.kind end
			return a.rank < b.rank
		end)
		return result
	end

	local function info(msg)
		local v12 = finishes(msg.group)
		local v13 = false
		local count2 = 0
		local v14
		local limited2 = false
		for _, v15 in ipairs(v12) do
			local v16 = mark(v15) -- inferred equivalent call
			if v16 then
				count2 += 1
			elseif not v15.PreviewOnly and (VB_Limited.coins(v15) or not (v15.Exclusive or closed(v15))) then
				v14 = math.min(v14 or math.huge, v15.Price)
			end
			v13 = v13 or v16 == "equipped"
			limited2 = limited2 or v15.IsLimited == true
		end
		local hero = msg.hero
		local v15 = brandOf(msg.hero) -- inferred equivalent call
		local v16 = {
			title = modelOf(hero) and #v12 > 1 and modelOf(hero).Name or hero.DisplayName, limited = limited2, badge = v13 -- inferred equivalent call
				and BrowseCards.BADGE.equipped
				or count2 > 0 and BrowseCards.BADGE.owned
				or nil,
			sub = (v15 and v15.Name or "") .. (#v12 > 1 and ("  ·  %d finishes"):format(#v12) or ""),
		}
		if free(hero) and count2 < #v12 then
			v16.price = "Free now"
		elseif count2 == 0 and limited(hero) and left(hero) then
			v16.price = left(hero) > 0 and ("%d R$  ·  %d left"):format(VB_Limited.robux(hero), left(hero))
				or "Sold out"
		elseif count2 == 0 and not v14 and closed(hero) then
			v16.price = closed(hero)
			v16.dim = true
		elseif lastKey == "mine" and count2 > 0 then
			v16.price = #v12 > 1 and ("%d of %d yours"):format(count2, #v12) or ""
			v16.dim = true
		elseif v14 then
			v16.price = (#v12 > 1 and "from " or "") .. commas(v14)
			v16.coin = true
			if count2 == 0 and VB_Limited.robux(hero) then
				v16.robux = ("or %d R$"):format(VB_Limited.robux(hero))
			end
		elseif count2 > 0 then
			v16.price = count2 == 1 and #v12 == 1 and "" or ("%d of %d yours"):format(count2, #v12)
			v16.dim = true
		else
			v16.price = hero.PreviewOnly and "Preview only" or "Unobtainable"
			v16.dim = true
		end

		return v16
	end

	local function drawSale()
		VB_UI.clear(box)
		if lastKey == "mine" and #ShopState.drumIds > 0 then
			BrowseCards.strip(
				box,
				"drums",
				"Drum kits and looks",
				#ShopState.drumIds == 1 and "1 thing is yours" or ("%d things are yours"):format(#ShopState.drumIds),
				{ "See them", function() data.open("drums", "mine") end, "primary" }
			)
		end
		if lastKey == "mine" or v9.text ~= "" then return end
		for _, v12 in ipairs(VB_SkinCatalog.list()) do
			local v13 = free(v12)
			if
				v12.InstrumentType == lastKey
				and not ShopState.owns(v12)
				and v12.LimitedSale
				and not v12.LimitedSale.Of
				and (v13 or limited(v12))
			then
				local v14 = VB_Limited.endText(v12, BrowseCards.duration)
				local v15 = not v13 and left(v12)
				BrowseCards.strip(
					box,
					v13 and "gift" or "star",
					(v13 and "Free now: " or "Limited edition: ") .. v12.DisplayName,
					v13 and "For everyone, " .. v14
						or (v15 and ("%d of %d left"):format(v15, VB_Limited.def(v12).Cap) or "Limited time")
						.. ", "
						.. v14,
					{ "See it", function() openItem(v12) end, "primary" }
				)
			end
		end
	end

	local function drawBrowse()
		local set = {}
		local v12 = models()
		count = #v12
		for i, v13 in ipairs(v12) do
			local v14 = valuesByKey[v13.group]
			if not v14 then
				v14 = BrowseCards.itemCard(box2, v13.group, function() openItem(v14.hero) end)
				v14.draw = BrowseCards.picture(v14.pic)
				local function look() -- 1 equivalent call inferred from this helper
					if data.stage.inRoom() and not v7 then data.stage.skin(v14.hero) end
				end
				v14.frame.MouseEnter:Connect(function()
					v14.over = true
					task.delay(0.12, function()
						if v14.over then
							look() -- inferred equivalent call
						end
					end)
				end)
				v14.frame.MouseLeave:Connect(function() v14.over = false end)
				v14.frame.SelectionGained:Connect(look)
				valuesByKey[v13.group] = v14
			end
			local frame4 = v14.frame
			local frame5 = v14.frame
			v14.hero = v13.hero
			frame4.LayoutOrder = i
			frame5.Visible = true
			v14:update(info(v13))
			v14.draw(v13.hero, {
				zoom = if v13.hero.Facing then 1.6 elseif v13.hero.InstrumentType == "sax" then 1 else 1.9,
			})
			set[v14] = true
		end
		for _, v13 in pairs(valuesByKey) do
			if not set[v13] then v13.frame.Visible = false end
		end
		empty.Visible, box2.Visible = count == 0, count > 0
		if count == 0 then
			local v13 = v9.text == "" and v9.show == "all" and not v9.brand and not v9.rarity
			local children = empty:GetChildren()
			for _, label in ipairs(children) do
				if label:IsA("TextLabel") then
					if label.LayoutOrder == 2 then
						label.Text = v13 and "Nothing here yet" or "Nothing found"
					else
						label.Text = v13 and "What you buy or win shows up here."
							or "Try another word or clear the filters."
					end
				end
			end
		end
		local v13 = (v9.show ~= "all" and 1 or 0)
			+ (v9.brand and 1 or 0)
			+ (v9.rarity and 1 or 0)
			+ (if v9.sort then 1 else 0)
		VB_UI.setButton(button, {
			text = (VB_UI.device == "phone" and "Filter" or "Filter and sort")
				.. (v13 > 0 and (" (%d)"):format(v13) or ""),
			kind = v13 > 0 and "good" or "normal",
		})
		if frame3.Visible then VB_UI.setButton(button2, { text = ("Show %d"):format(count) }) end
		VB_UI.setButton(button3, {
			disabled = v13 == 0,
		})
		drawSale()
		if data.stage.inRoom() then
			if v12[1] and not v11.kept then
				data.stage.skin(v12[1].hero)
				v11.kept = true
			end
		else
			data.stage.clear()
		end
	end

	local itemPage = BrowseCards.itemPage(self, data, function() closeItem() end)
	local box3 = VB_UI.box(itemPage.info, { Name = "FinishBox", LayoutOrder = 2 })
	VB_UI.list(box3, 6)
	local text = VB_UI.text(box3, "", "strong", { LayoutOrder = 1 })
	local box4 = VB_UI.box(box3, { Name = "Finishes", LayoutOrder = 2 })
	local grid2 = VB_UI.grid(box4, { BrowseCards.TILE.w, BrowseCards.TILE.h }, 10)
	local para = VB_UI.para(itemPage.info, "", "body", { Name = "Description", LayoutOrder = 3, tx = "Text" })
	local box5 = VB_UI.box(itemPage.info, { Name = "Facts", LayoutOrder = 4 })
	local grid3 = VB_UI.grid(box5, { 150, 40 }, 10)
	local button4
	button4 = VB_UI.button(itemPage.actions, {
		name = "MainAction",
		text = "",
		kind = "primary",
		size = fromScale(1, 1),
		on = function()
			if v7 and button4 then v11.act(v7) end
		end,
	})

	local button5 = VB_UI.button(itemPage.actions, {
		name = "RobuxAction",
		text = "",
		size = UDim2.new(0.5, -5, 1, 0),
		props = { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0), Visible = false },
		on = function()
			local v12 = v7
			if not v12 or flag or not ShopState.loaded or ShopState.owns(v12) then return end
			if limited(v12) then
				openCard("VB_LimitedOpen", v12.SkinId) -- inferred equivalent call
				return
			end
			task.spawn(function()
				local VB_LimitedSale = ReplicatedStorage:FindFirstChild("VB_LimitedSale")
				local success, result = pcall(function()
					return VB_LimitedSale:InvokeServer("buy", v12.SkinId)
				end)
				if not success or type(result) ~= "table" or not result.ok then
					ShopNotifications.toast(
						success and type(result) == "table" and result.message or "Could not reach the server.",
						"error"
					)
				end
			end)
		end,
	})

	local function facts(data2)
		local v12 = brandOf(data2) -- inferred equivalent call
		local instrumentType = data2.InstrumentType
		local isPhin = data2.Instrument == "phin"
		local v13 = {
			{ "Kind", data2.KindName or v4[instrumentType] or instrumentType },
			{ "Brand", v12 and v12.Name or "-" },
		}
		if instrumentType == "sticks" then
			v13[#v13 + 1] = { "Hit effect", data2.StickFx and (v6[data2.StickFx] or data2.StickFx) or "None" }
		elseif instrumentType == "sax" then
			v13[#v13 + 1] = { "Voices", data2.Voices or "Alto / Tenor" }
			if data2.StringCount then v13[#v13 + 1] = { "Strings", tostring(data2.StringCount) } end
		elseif data2.StringCount or isPhin or instrumentType ~= "bass" then
			v13[#v13 + 1] = { "Strings", tostring(data2.StringCount or isPhin and 3 or 6) }
		end
		v13[#v13 + 1] = {
			"Edition",
			data2.PreviewOnly and "Preview" or (data2.SoldOut or data2.LimitedSale and not VB_Limited.def(data2).Always) and "Limited" or data2.Exclusive and "Exclusive" or data2.IsLimited and "Limited" or data2.IsDefault and "Starter" or data2.IsFeatured and "Featured" or "Standard",
		}
		if isPhin then v13[#v13 + 1] = { "Neck", "Diatonic frets" } end
		if data2.SizeScale then
			v13[#v13 + 1] = { "Size", ("%d%% of normal"):format(math.floor(data2.SizeScale * 100 + 0.5)) }
		end
		return v13
	end

	local function drawItem()
		local thread = v7
		local v12 = modelOf(thread) -- inferred equivalent call

		local v13 = brandOf(thread) -- inferred equivalent call

		local status, v14 = ShopState.status(thread)
		local owns = ShopState.owns(thread)
		local visible2 = #v8 > 1

		if modelGroup ~= thread.ModelGroup then
			modelGroup = thread.ModelGroup
			VB_UI.clear(box4)
			table.clear(v10)
			if visible2 then
				for i, v15 in ipairs(v8) do
					local v16 = BrowseCards.finishTile(box4, v15, function(p)
						v7 = p
						drawItem()
					end)
					v16.frame.LayoutOrder = i
					v10[v15.SkinId] = v16
				end
			end
		end
		for _, v15 in ipairs(v8) do
			local v16 = v10[v15.SkinId]
			if v16 then
				v16.select(v15 == thread)
				v16.mark(mark(v15)) -- inferred equivalent call
			end
		end
		box3.Visible = visible2
		text.Text = "Finish: " .. (thread.FinishName or thread.DisplayName)

		local v15 = {
			{ thread.Rarity, thread.Rarity, "star" },
		}
		if status == "equipped" then
			table.insert(
				v15,
				1,
				inHotbar(thread) and { "Owned, in your hotbar", "good", "check" } or BrowseCards.BADGE.equipped -- inferred equivalent call
			)
		elseif owns then
			table.insert(v15, 1, BrowseCards.BADGE.owned)
		end
		if thread.IsLimited and thread.Rarity ~= "Limited" then
			v15[#v15 + 1] = { "Limited", "Limited", "star" }
		end
		itemPage.setHead(
			visible2 and v12 and v12.Name or thread.DisplayName,
			(v13 and v13.Name .. "  ·  " or "") .. (thread.KindName or v4[thread.InstrumentType] or ""),
			v15
		)

		para.Text = VB_SkinCatalog.descriptionFor(thread, LocalPlayer.LocaleId) or ""
		para.Visible = para.Text ~= ""
		BrowseCards.facts(box5, facts(thread))

		local text2, v16
		local disabled = false
		local v17 = ""
		local v18
		local flag2 = false
		local serial = VB_Limited.serial(LocalPlayer, thread)
		local visible3 = false
		if not ShopState.loaded then
			text2 = "Loading..."
			disabled = true
			v17 = "Loading your coins..."
		elseif flag then
			text2 = "One moment..."
			disabled = true
		elseif not owns and free(thread) then
			text2 = "Unlock free"
			v16 = "gift"
			v17 = (
					VB_Limited.def(thread).Steps and "Favorite and like the game to unlock it. "
					or "Free for everyone. "
				)
				.. (#v8 > 1 and "You get every finish. " or "")
				.. "Event: "
				.. VB_Limited.endText(thread, BrowseCards.duration)
				.. "."
		elseif not owns and limited(thread) and left(thread) then
			local v19 = left(thread)
			if v19 > 0 then
				text2 = ("Buy for %d R$"):format(VB_Limited.robux(thread))
			else
				flag2 = true
			end
			v17 = ("Numbered copy%s. %d of %d left, %s."):format(
				#v8 > 1 and " with every finish" or "",
				v19,
				VB_Limited.def(thread).Cap,
				VB_Limited.endText(thread, BrowseCards.duration)
			)
		elseif status == "buy" then
			local v19 = thread.Price - ShopState.balance
			text2 = "Buy for " .. commas(thread.Price)
			v16 = "coin"
			disabled = v19 > 0
			if v19 > 0 then
				v17 = ("You have %s. You need %s more Greed Coins."):format(commas(ShopState.balance), commas(v19))
				v18 = "Bad"
			else
				v17 = ("You have %s. %s left after buying."):format(commas(ShopState.balance), commas(-v19))
			end
			visible3 = VB_Limited.coins(thread) ~= nil and VB_Limited.robux(thread) ~= nil
			if limited(thread) then
				v17 = ("Limited time, %s. "):format(VB_Limited.endText(thread, BrowseCards.duration)) .. v17
			end
		elseif status == "owned" then
			text2 = "Equip"
			v16 = "check"
			v17 = ""
		elseif status == "equipped" then
			flag2 = true
		else
			text2 = v[v14] or "Not available"
			flag2 = true
			if v14 == "WINDOW" then
				text2 = thread.ReleaseTime and ShopState.serverNow() < thread.ReleaseTime and "Not on sale yet"
					or "No longer on sale"
			end
			v17 = select(2, closed(thread)) or text2 .. "."
			if thread.ReleaseTime and ShopState.serverNow() < thread.ReleaseTime then
				v17 = "Not on sale yet. Starts in "
					.. BrowseCards.duration(thread.ReleaseTime - ShopState.serverNow())
					.. "."
			end
		end
		if thread.LimitedSale and owns and serial then
			v17 = ("Your copy: #%d of %d."):format(serial, VB_Limited.def(thread).Cap)
		elseif status == "buy" and thread.ExpireTime and ShopState.serverNow() < thread.ExpireTime then
			v17 ..= " Ends in " .. BrowseCards.duration(thread.ExpireTime - ShopState.serverNow()) .. "."
		end
		itemPage.say(v17, v18)
		local v19 = button4
		local rows = if flag2 then 0 else 1
		v19.Visible = not flag2
		itemPage.rows = rows
		button4.Size = UDim2.new(visible3 and 0.5 or 1, visible3 and -5 or 0, 1, 0)
		button5.Visible = visible3
		if visible3 and status == "buy" and not flag and VB_UI.device == "phone" then
			text2 = commas(thread.Price)
		end
		if visible3 then
			VB_UI.setButton(button5, {
				text = ("Buy for %d R$"):format(VB_Limited.robux(thread)),
			})
		end
		itemPage.fit()
		VB_UI.setButton(button4, { text = text2, icon = v16 or "", kind = "primary", disabled = disabled })
		data.stage.skin(thread)
	end

	local function call(p, data2, p2)
		flag = true
		drawItem()
		local success, result = pcall(p.InvokeServer, p, data2.SkinId)
		flag = false
		if not success or type(result) ~= "table" then
			ShopNotifications.toast(p2, "error")
			refresh()
			return nil
		end
		if not result.ok then data.desync() end
		return result
	end
	local function buy(data2)
		if flag then return end
		local result = call(data.remotes.buy, data2, "Could not reach the server. You were not charged.")
		if not result then return end
		if result.ok then
			ShopState.markOwned(data2.SkinId)
			ShopNotifications.toast(("Purchased %s!"):format(fullName(data2)), "success", "buy") -- inferred equivalent call
			if type(result.balance) == "number" and result.balance ~= ShopState.balance then
				ShopState.setBalance(result.balance, 0, "sync")
			end
		else
			ShopNotifications.toast(tostring(result.message or "Could not buy this skin."), "error")
		end
		refresh()
	end
	local function equip(data2)
		if flag then return end
		local result = call(data.remotes.equip, data2, "Could not reach the server.")
		if not result then return end
		if result.ok then
			ShopState.setEquipped(data2.InstrumentType, data2.SkinId)
			ShopNotifications.toast(("%s equipped."):format(fullName(data2)), "success", "equip") -- inferred equivalent call
		else
			ShopNotifications.toast(tostring(result.message or "Could not equip this skin."), "error")
		end
		refresh()
	end
	function v11.act(thread)
		if flag or not ShopState.loaded then return end
		if not ShopState.owns(thread) and limited(thread) and left(thread) then
			openCard("VB_LimitedOpen", thread.SkinId) -- inferred equivalent call
			return
		end
		if not ShopState.owns(thread) and free(thread) then
			openCard("VB_FreeEventOpen", thread.SkinId) -- inferred equivalent call
			return
		end
		local status = ShopState.status(thread)
		if status == "owned" then
			task.spawn(equip, thread)
		elseif status == "buy" then
			local v12 = thread.Price - ShopState.balance
			if v12 > 0 then
				ShopNotifications.toast(("You need %s more Greed Coins."):format(commas(v12)), "error")
				return
			end
			VB_UI.dialog({
				title = "Confirm purchase", text = ("Buy %s for %s Greed Coins?\nYou will have %s left."):format(
					fullName(thread), -- inferred equivalent call
					commas(thread.Price),
					commas(-v12)
				),
				buttons = {
					{ "Cancel", "normal" },
					{ "Buy", "primary", function() task.spawn(buy, thread) end },
				},
			})
		end
	end

	function openItem(p)
		local v12 = finishes(p.ModelGroup)
		v7 = p
		v8 = v12
		if not table.find(v8, p) then v8[#v8 + 1] = p end
		VB_UI.closeDialog()
		local frame4 = itemPage.frame
		frame.Visible = false
		frame4.Visible = true
		itemPage.info.CanvasPosition = Vector2.zero
		itemPage.layout()
		v11.grids()
		data.stage.place(itemPage.holder)
		drawItem()
	end
	function closeItem()
		v7 = nil
		VB_UI.closeDialog()
		local frame4 = itemPage.frame
		frame4.Visible = false
		frame.Visible = true
		data.stage.place(nil)
		refresh()
	end
	local function step(dt)
		if not (self.Visible and data.win.isOpen() and v7 and #v8 > 1) or Window.dialogFrame then
			return
		end
		v7 = v8[((table.find(v8, v7) or 1) - 1 + dt) % #v8 + 1]
		drawItem()
	end
	UserInputService.InputBegan:Connect(function(input2, gameProcessed)
		if gameProcessed or UserInputService:GetFocusedTextBox() then return end
		local keyCode = input2.KeyCode
		if keyCode == Enum.KeyCode.Left or keyCode == Enum.KeyCode.ButtonL1 then
			step(-1)
		elseif keyCode == Enum.KeyCode.Right or keyCode == Enum.KeyCode.ButtonR1 then
			step(1)
		end
	end)

	function refresh()
		if not self.Visible then return end
		if v7 then
			v8 = finishes(v7.ModelGroup)
			if not table.find(v8, v7) then v8[#v8 + 1] = v7 end
			drawItem()
		else
			drawBrowse()
		end
	end
	local function again() -- 1 equivalent call inferred from this helper
		if data.win.isOpen() then refresh() end
	end
	VB_Limited.changed(again)
	LocalPlayer.AttributeChanged:Connect(function(attribute)
		if attribute:sub(1, 10) == "VB_Serial_" then
			again() -- inferred equivalent call
		end
	end)

	function v11.grids()
		local v12 = data.width() - 24
		BrowseCards.fit(grid, v12, if VB_UI.device == "phone" then 158 else 168, BrowseCards.CARD[VB_UI.device])
		if itemPage.infoWidth then
			BrowseCards.fit(grid2, itemPage.infoWidth - 24, BrowseCards.TILE.w, BrowseCards.TILE.h)
			BrowseCards.fit(grid3, itemPage.infoWidth - 24, 140, 40)
		end
	end
	function v11.layout()
		local rowH = VB_UI.rowH()
		local v12 = if VB_UI.device == "phone" then 130 else 190

		frame2.Size = UDim2.new(1, 0, 0, rowH)
		local parent = input.Parent
		parent.Size, button.Size = UDim2.new(1, -v12 - 10, 1, 0), fromOffset(v12, rowH)
		scroll.Position, scroll.Size = fromOffset(0, rowH + 10), UDim2.new(1, 0, 1, -rowH - 10)
		button2.Size, button3.Size = fromOffset(150, rowH + 4), fromOffset(130, rowH + 4)
		for _, v13 in pairs(valuesByKey) do
			v13:layout()
		end
		itemPage.layout()
		v11.grids()
		if self.Visible then data.stage.place(v7 and itemPage.holder or nil) end
	end
	function v11.show(key, value)
		self.Visible = true
		local v12 = type(value) == "string" and VB_SkinCatalog.get(value)
		if key ~= lastKey then
			lastKey = key
			v9.show = "all"
			v9.brand = nil
			v9.rarity = nil
			v9.sort = nil
			v9.text = ""
			input.Text = ""
			scroll.CanvasPosition = Vector2.zero
		end
		input.PlaceholderText = "Search " .. (v3[key] or "")
		v11.kept = false
		v11.filters(false)
		if v12 and visible(v12) then
			openItem(v12)
		else
			closeItem()
		end
	end
	function v11.hide()
		self.Visible = false
		VB_UI.closeDialog()
		data.stage.clear()
	end
	v11.refresh = refresh
	return v11
end
return SkinShopUI