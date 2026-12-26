local AvatarEditorService = game:GetService("AvatarEditorService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_OutfitCompose = require(ReplicatedStorage:WaitForChild("VB_OutfitCompose"))
local OutfitState = require(script.Parent.OutfitState)
local UiParts = require(script.Parent.UiParts)

local ItemPage = {}

local v = {}
local v2 = {}
local function itemType(t) -- 3 equivalent calls inferred from this helper
	return t == "bundle" and Enum.AvatarItemType.Bundle or Enum.AvatarItemType.Asset
end

local function details(resolved) -- 1 equivalent call inferred from this helper
	local v3 = resolved.t .. ":" .. resolved.id
	if v[v3] then return v[v3] end
	local success, result = pcall(function()
		return AvatarEditorService:GetItemDetailsAsync(resolved.id, itemType(resolved.t)) -- inferred equivalent call
	end)
	if success and type(result) == "table" then
		v[v3] = result
		return result
	end
	return nil
end

local function recommended(resolved)
	local v3 = resolved.t .. ":" .. resolved.id
	if v2[v3] then return v2[v3] end
	local result = {}
	local success, result2 = pcall(function()
		if resolved.t == "bundle" then
			return AvatarEditorService:GetRecommendedBundlesAsync(resolved.id)
		end
		return AvatarEditorService:GetRecommendedAssetsAsync(Enum.AvatarAssetType[resolved.typeName], resolved.id)
	end)
	if success and type(result2) == "table" then
		for _, v4 in ipairs(result2) do
			local item = type(v4) == "table" and (v4.Item or v4) or nil
			local assetId = item and (item.AssetId or item.BundleId or item.Id)
			if type(assetId) == "number" and assetId ~= resolved.id and #result < 10 then
				result[#result + 1] = { t = resolved.t, id = assetId, name = tostring(item.Name or "") }
			end
		end
	end
	v2[v3] = result
	return result
end

function ItemPage.open(data, data2)
	UiParts.toast("Loading item...", false)
	local resolved, v3 = VB_OutfitCompose.resolve({ t = data.t, id = data.id })
	if not resolved then
		UiParts.toast(UiParts.messageFor(v3), true)
	else
		local v4 = details(resolved) or {} -- inferred equivalent call
		local creatorName = v4.CreatorName or data.creator
		local item = OutfitState.hasItem(resolved.t, resolved.id)
		local price = type(resolved.price) == "number" and resolved.price or nil
		local v5 = resolved.forSale and not resolved.limited and price ~= nil and price >= 0
		local v6 = "Price not shown"
		local tx = "Muted"
		if resolved.limited then
			v6 = "Limited (not sold here)"
		elseif resolved.saleKnown and not resolved.forSale then
			v6 = "Off sale"
		elseif price == 0 then
			v6 = "Free"
			tx = "Good"
		elseif price then
			v6 = "R$ " .. price
			tx = "Text"
		end
		local v7
		if resolved.limited then
			v7 = "Limited items can be tried on here, and worn only if you own them. Find them on the Roblox website."
		elseif resolved.saleKnown and not resolved.forSale then
			v7 = "Not on sale: it can be worn here only if you already own it."
		elseif v5 then
			v7 = "Buying opens Roblox's own window and is paid in Robux, never in Greed Coins. The item goes to your Roblox account."
		end

		local buttons = { { "Close", "normal" } }
		if creatorName and creatorName ~= "" then
			buttons[#buttons + 1] = { "More by creator", "normal", function()
					data2.showCreator(creatorName)
				end }
		end
		if v5 then
			buttons[#buttons + 1] = {
				price == 0 and "Get free" or "Buy R$" .. price,
				"normal",
				function() data2.buy(resolved) end,
			}
		end
		buttons[#buttons + 1] = { item and "Take off" or "Try on", "primary", function()
				data2.pick(data)
			end }

		VB_UI.dialog({
			title = resolved.name,
			width = 660,
			buttons = buttons,
			build = function(p)
				local isPhone = VB_UI.device == "phone"
				local scroll = VB_UI.scroll(p, {
					Size = UDim2.new(1, 0, 0, isPhone and 210 or 400),
				}, 12)
				local box = VB_UI.box(scroll, { LayoutOrder = 1 })
				UiParts.picture(box, resolved.t, resolved.id, {
					Size = UDim2.fromOffset(180, 180),
					Image = VB_OutfitCompose.thumb(resolved.t, resolved.id, 420),
				})
				local box2 = VB_UI.box(box, {
					Position = UDim2.fromOffset(196, 0),
					Size = UDim2.new(1, -206, 0, 0),
				})
				VB_UI.list(box2, 5)
				VB_UI.para(box2, v6, "number", { tx = tx, LayoutOrder = 1 })
				VB_UI.para(
					box2,
					UiParts.niceType(resolved.typeName)
						.. (creatorName and creatorName ~= "" and "  ·  by " .. creatorName or ""),
					"body",
					{ LayoutOrder = 2 }
				)
				local favoriteCount = tonumber(v4.FavoriteCount)
				local v8
				local button = VB_UI.button(box2, {
					name = "Favourite",
					text = "Favourite",
					icon = "star",
					size = UDim2.fromOffset(200, VB_UI.rowH()),
					props = { LayoutOrder = 3 },
				})
				local function drawFav()
					VB_UI.setButton(button, {
						text = favoriteCount and VB_UI.commas(favoriteCount) or v8 and "Favourited" or "Favourite",
						kind = v8 and "primary" or "normal",
					})
					button:SetAttribute(
						"AccessibleName",
						v8 and "Take out of your favourites" or "Add to your favourites"
					)
				end
				drawFav()
				task.spawn(function()
					local success, result = pcall(function()
						return AvatarEditorService:GetFavoriteAsync(resolved.id, itemType(resolved.t)) -- inferred equivalent call
					end)
					if success and button.Parent then
						v8 = result == true
						drawFav()
					end
				end)
				button.Activated:Connect(function()
					local v9 = not v8
					local promptSetFavoriteCompletedConnection
					promptSetFavoriteCompletedConnection = AvatarEditorService.PromptSetFavoriteCompleted:Connect(function(p2)
						promptSetFavoriteCompletedConnection:Disconnect()
						if p2 ~= Enum.AvatarPromptResult.Success then return end
						v8 = v9
						if favoriteCount then favoriteCount += v9 and 1 or -1 end
						if button.Parent then drawFav() end
					end)
					local v10 = pcall(function()
						AvatarEditorService:PromptSetFavorite(resolved.id, itemType(resolved.t), v9) -- inferred equivalent call
					end)
					if not v10 then
						promptSetFavoriteCompletedConnection:Disconnect()
						UiParts.toast("Roblox could not open the favourite window here.", true)
					end
				end)
				local v9 = tostring(v4.Description or ""):gsub("%s+", " ")
				if #v9 > 0 then
					VB_UI.para(box2, v9:sub(1, 240) .. (#v9 > 240 and "..." or ""), "caption", {
						LayoutOrder = 4,
					})
				end
				if v7 then VB_UI.para(scroll, v7, "body", { LayoutOrder = 2 }) end
				local box3 = VB_UI.box(scroll, { LayoutOrder = 3 })
				VB_UI.list(box3, 8)
				VB_UI.text(box3, "You may also like", "strong", { LayoutOrder = 1 })
				local para = VB_UI.para(box3, "Loading...", "body", { LayoutOrder = 2 })
				task.spawn(function()
					local v10 = recommended(resolved)
					if not box3.Parent then return end
					if #v10 == 0 then
						para.Text = "No recommendations."
						return
					end
					para:Destroy()
					UiParts.thumbs(box3, v10, function(path) ItemPage.open(path, data2) end, {
						LayoutOrder = 3,
						Size = UDim2.new(1, -8, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					})
				end)
			end,
		})
	end
end
return ItemPage