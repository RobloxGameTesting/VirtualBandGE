local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AvatarEditorService = game:GetService("AvatarEditorService")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local Window = require(ReplicatedStorage.VB_UI:WaitForChild("Window"))
local VB_OutfitConfig = require(ReplicatedStorage:WaitForChild("VB_OutfitConfig"))
local VB_OutfitCompose = require(ReplicatedStorage:WaitForChild("VB_OutfitCompose"))
local VB_OutfitBody = require(ReplicatedStorage:WaitForChild("VB_OutfitBody"))
local OutfitState = require(script.Parent.OutfitState)
local UiParts = require(script.Parent.UiParts)
local PreviewPane = require(script.Parent.PreviewPane)
local CatalogPane = require(script.Parent.CatalogPane)
local OutfitsPane = require(script.Parent.OutfitsPane)
local CharacterPane = require(script.Parent.CharacterPane)
local CartPane = require(script.Parent.CartPane)
local ItemPage = require(script.Parent.ItemPage)
local DiscoverPane = require(script.Parent.DiscoverPane)
local fromOffset = UDim2.fromOffset

local v = {
	featured = "sparkle",
	clothing = "shirt",
	hair = "wand",
	faces = "eye",
	makeup = "palette",
	accessories = "crown",
	animations = "play",
	limiteds = "star",
}
local v2 = { hair = true, faces = true, makeup = true }

local entries = {}
for _, tab in ipairs(VB_OutfitConfig.Tabs) do
	local v3 = #entries + 1
	entries[v3] = { tab.id, tab.label, v[tab.id] or "shirt", tab = tab }
end
for _, v3 in ipairs({
	{ "character", "Body", "user" },
	{ "outfits", "My outfits", "bookmark" },
	{ "discover", "Discover", "users" },
	{ "cart", "Cart", "cart" },
}) do
	entries[#entries + 1] = v3
end
local v3 = {}
for i, v4 in ipairs(entries) do
	v3[v4[1]] = i
end

local function parseLink(value)
	local match = tostring(value or ""):match("^%s*(.-)%s*$")
	if #match == 0 or #match > 200 then return nil end
	local match2 = match:match("/bundles/(%d+)")
	if match2 then return "bundle", tonumber(match2) end
	local v4 = match:match("/catalog/(%d+)") or match:match("/library/(%d+)") or match:match("[?&]id=(%d+)")
	if v4 then return "asset", tonumber(v4) end
	if match:match("^%d+$") then return "any", tonumber(match) end
	return nil
end

local OutfitUI = {}
function OutfitUI.build()
	local window, nav, frame, previewPane
	local v4 = {}
	local v5 = entries[1][1]
	local scroll, text, button, button2
	local select, renderStrip, loadOutfit

	local flag = false
	local function guarded(fn) -- 7 equivalent calls inferred from this helper
		if flag then
			UiParts.toast("One moment, still working...", false)
			return
		end
		flag = true
		task.spawn(function()
			local success, err = pcall(fn)
			flag = false
			if not success then
				warn("[VB Outfits] " .. tostring(err))
				UiParts.toast("Something went wrong. Try again.", true)
			end
		end)
	end

	local function findOutfit(editingId) -- 1 equivalent call inferred from this helper
		for _, outfit in ipairs(OutfitState.outfits) do
			if outfit.id == editingId then return outfit end
		end
	end

	local function addInfo(resolved): boolean
		local v6, v7 = OutfitState.addItem(resolved)
		if not v6 then
			UiParts.toast(UiParts.messageFor(v7), true)
			return false
		end
		if resolved.saleKnown and not resolved.forSale then
			UiParts.toast(resolved.name .. " is off sale: it only shows on your avatar if you own it.", false)
		end
		return true
	end

	local v6 = {}
	local function pick(p)
		local v7 = p.t .. ":" .. p.id
		if OutfitState.hasItem(p.t, p.id) then
			OutfitState.removeItem(p.t, p.id)
			return
		end
		if v6[v7] then return end
		v6[v7] = true
		task.spawn(function()
			local resolved, v8 = VB_OutfitCompose.resolve({ t = p.t, id = p.id })
			v6[v7] = nil
			if not resolved then
				UiParts.toast(UiParts.messageFor(v8), true)
				return
			end
			addInfo(resolved)
		end)
	end

	local function doWear(p, value): boolean
		local result = OutfitState.call("RequestOutfitWear", p)
		if not result.ok then
			UiParts.toast(result.message, true)
			return false
		end
		local v7 = value or "Outfit worn. Your instrument was put away."
		if type(result.skipped) == "table" and #result.skipped > 0 then
			local v8 = {}
			for i = 1, math.min(3, #result.skipped) do
				v8[i] = tostring(result.skipped[i])
			end
			v7 = ("%d item(s) could not be worn (%s%s). The rest is on."):format(
				#result.skipped,
				table.concat(v8, ", "),
				#result.skipped > 3 and ", ..." or ""
			)
		end
		if result.saved == false then v7 ..= " It could not be remembered for next time." end
		UiParts.toast(v7, false)
		return true
	end

	local function openCreator(p)
		if not entries[v3[v5]].tab then select(entries[1][1]) end
		v4.catalog:showCreator(p)
	end
	local function buyOne(p)
		local result = OutfitState.call("RequestOutfitBuy", p.t, p.id)
		if result.ok then
			UiParts.toast("Finish in the Roblox window.", false)
		else
			UiParts.toast(result.message, true)
		end
	end
	local function showInfo(path)
		ItemPage.open(path, { pick = pick, buy = buyOne, showCreator = openCreator })
	end
	local function showInfoSoon(p)
		task.spawn(showInfo, p)
	end

	local function bodyToSave()
		local success, result = pcall(function() return PreviewPane.getBase() end)
		return VB_OutfitBody.full(success and result or nil, OutfitState.body)
	end

	local function ask(title, text2, input, p, fn, fn2, p2)
		local buttons = { { "Cancel", "normal" } }
		if p2 then buttons[2] = p2 end
		buttons[#buttons + 1] = {
			p,
			"primary",
			function(p3, callback)
				local result = fn(p3)
				if not result.ok then
					callback(result.message or "That did not work. Try again.")
					return false
				end
				fn2(result)
			end,
		}
		VB_UI.dialog({ title = title, text = text2, input = input, hint = "Name", buttons = buttons, width = 460 })
	end

	local function promptSave()
		if #OutfitState.items == 0 and VB_OutfitBody.isEmpty(OutfitState.body) then
			UiParts.toast("Try some items on or edit your character first.", true)
		elseif OutfitState.loaded then
			local v7

			if OutfitState.editingId then
				v7 = findOutfit(OutfitState.editingId) or nil -- inferred equivalent call
			end
			local function save(p, p2) -- 1 equivalent call inferred from this helper
				return OutfitState.call(
					"RequestOutfitSave",
					p,
					OutfitState.entries(),
					OutfitState.base,
					p2,
					bodyToSave()
				)
			end
			local v8 = v7 and {
				"Update",
				"normal",
				function(_, callback)
					local result = save(nil, v7.id) -- inferred equivalent call
					if not result.ok then
						callback(result.message)
						return false
					end
					if result.id then OutfitState.editingId = result.id end
					UiParts.toast("Outfit updated.", false)
				end,
			}
			ask(
				"Save outfit",
				v7
					and ("You are editing \"%s\". Update changes it, or save a copy under the name below."):format(v7.name)
					or ("Give this outfit a name (up to %d characters)."):format(VB_OutfitConfig.NameMaxLength),
				("Outfit %d"):format(#OutfitState.outfits + 1),
				v7 and "Save as new" or "Save",
				function(p) return save(p, nil) end,
				function(p)
					if p.id then OutfitState.editingId = p.id end
					UiParts.toast("Outfit saved.", false)
				end,
				v8
			)
		else
			UiParts.toast("Your outfits are still loading. Try again in a moment.", true)
		end
	end
	local function promptRename(player)
		ask(
			"Rename outfit",
			("Choose a new name (up to %d characters)."):format(VB_OutfitConfig.NameMaxLength),
			player.name,
			"Rename",
			function(p) return OutfitState.call("RequestOutfitRename", player.id, p) end,
			function() UiParts.toast("Renamed.", false) end
		)
	end
	local function promptDelete(player)
		VB_UI.dialog({
			title = "Delete outfit?",
			text = ("\"%s\" will be removed for good. A share code for it stops working."):format(player.name),
			buttons = {
				{ "Cancel", "normal" },
				{
					"Delete",
					"danger",
					function(_, callback)
						local result = OutfitState.call("RequestOutfitDelete", player.id)
						if not result.ok then
							callback(result.message)
							return false
						end
						UiParts.toast("Outfit deleted.", false)
					end,
				},
			},
		})
	end
	local function promptShare(player)
		local result = OutfitState.call("RequestOutfitShare", player.id)
		if not result.ok then
			UiParts.toast(result.message, true)
			return
		end
		VB_UI.dialog({
			title = "Share \"" .. player.name .. "\"",
			text = "Anyone can import this outfit in this game with the code below. You can stop sharing at any time.",
			input = result.code,
			width = 560,
			buttons = {
				{
					"Stop sharing",
					"danger",
					function(_, callback)
						local result2 = OutfitState.call("RequestOutfitRevoke", result.code)
						if not result2.ok then
							callback(result2.message)
							return false
						end
						UiParts.toast("Sharing stopped. That code no longer works.", false)
					end,
				},
				{
					"Post to Discover",
					"normal",
					function(_, callback)
						local result2 = OutfitState.call("RequestOutfitDiscoverPost", player.id)
						if not result2.ok then
							callback(result2.message)
							return false
						end
						UiParts.toast("Posted. Everyone can find it in Discover. Stop sharing takes it down.", false)
					end,
				},
				{ "Done", "primary" },
			},
		})
	end

	local function promptFolder(data)
		local folders = {}
		local folderSet = {}
		for _, outfit in ipairs(OutfitState.outfits) do
			if outfit.folder and not folderSet[outfit.folder] then
				folderSet[outfit.folder] = true
				folders[#folders + 1] = outfit.folder
			end
		end
		local v7 = data.folder and {
			"No folder",
			"normal",
			function(_, callback)
				local result = OutfitState.call("RequestOutfitFolder", data.id, "")
				if not result.ok then
					callback(result.message)
					return false
				end
				UiParts.toast("Taken out of its folder.", false)
			end,
		}
		ask(
			"Folder for \"" .. data.name .. "\"",
			#folders > 0 and "Your folders: " .. table.concat(folders, ", ") .. ". Type one of them, or a new name."
				or "Type a folder name (for example Stage, Casual).",
			data.folder or "",
			"Move",
			function(p) return OutfitState.call("RequestOutfitFolder", data.id, p) end,
			function() UiParts.toast("Moved to the folder.", false) end,
			v7
		)
	end

	local function buyAllOutfit(data)
		local result = OutfitState.call("RequestOutfitBuyAll", data.id)
		if result.ok then
			local count = result.count or 0
			local v7 = {}
			if (result.owned or 0) > 0 then v7[#v7 + 1] = result.owned .. " already owned" end
			if (result.skipped or 0) > 0 then
				v7[#v7 + 1] = result.skipped .. " free / not for sale"
			end
			local v8 = #v7 > 0 and " (" .. table.concat(v7, ", ") .. ")" or ""
			UiParts.toast(
				("Finish the purchase in the Roblox window: %d item%s%s."):format(count, count == 1 and "" or "s", v8),
				false
			)
		else
			UiParts.toast(result.message, true)
		end
	end

	local function wearSaved(data) -- 1 equivalent call inferred from this helper
		guarded(function() -- inferred equivalent call
			if doWear({ outfitId = data.id }, ("Wearing \"%s\". Your instrument was put away."):format(data.name)) then
				loadOutfit(data, true)
			end
		end)
	end

	local function outfitPage(data)
		local items = type(data.items) == "table" and data.items or {}
		VB_UI.dialog({
			title = data.name,
			width = 640,
			buttons = {
				{ "Close", "normal" },
				{ "Buy all", "normal", function() buyAllOutfit(data) end },
				{ "Try on", "normal", function()
						guarded(function() loadOutfit(data, false) end) -- inferred equivalent call
					end },
				{ "Wear", "primary", function()
						wearSaved(data) -- inferred equivalent call
					end },
			}, build = function(p)
				VB_UI.list(p, 8)
				local v7 = ("%d item%s · %s"):format(
					#items,
					#items == 1 and "" or "s",
					data.base == "blank" and "empty body" or "your avatar"
				)
				if data.folder then v7 ..= " · folder " .. data.folder end
				if data.code then v7 ..= " · shared (" .. data.code .. ")" end
				VB_UI.para(p, v7, "body", { LayoutOrder = 1 })
				UiParts.thumbs(p, items, showInfo, {
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, VB_UI.device == "phone" and 74 or 154),
				})
				local para = VB_UI.para(p, "Working out the price...", "strong", { LayoutOrder = 3 })
				local para2 = VB_UI.para(p, " ", "caption", { LayoutOrder = 4 })
				local box = VB_UI.box(p, { LayoutOrder = 5 })
				VB_UI.list(box, 8, true, { Wraps = true })
				for i, v8 in ipairs({
					{ "Rename", "edit", promptRename },
					{ "Share", "share", promptShare },
					{ "Folder", "tag", promptFolder },
					{ "Delete", "trash", promptDelete, "danger" },
				}) do
					VB_UI.button(box, {
						text = v8[1],
						icon = v8[2],
						kind = v8[4],
						size = fromOffset(124, VB_UI.rowH()),
						props = { LayoutOrder = i },
						on = function() v8[3](data) end,
					})
				end
				task.spawn(function()
					local values = {}
					local count = #items
					for i, item in ipairs(items) do
						task.spawn(function()
							values[i] = VB_OutfitCompose.resolve(item) or false
							count -= 1
						end)
					end
					local startTime = os.clock()
					while count > 0 and os.clock() - startTime < 20 do
						task.wait(0.1)
					end
					local v8 = {}
					local result = OutfitState.call("RequestOutfitOwnedList", items)
					if result.ok and type(result.owned) == "table" then v8 = result.owned end
					if not para.Parent then return end
					local total = 0
					local count2 = 0
					local count3 = 0
					local count4 = 0
					for i, item in ipairs(items) do
						local v9 = values[i]
						if v8[item.t .. ":" .. item.id] then
							count3 += 1
						elseif v9 and v9.forSale and not v9.limited and type(v9.price) == "number" then
							total += v9.price
							count2 += 1
						else
							count4 += 1
						end
					end
					if count2 == 0 then
						para.Text = count3 == #items and "You own the whole look." or "Nothing here can be bought."
					else
						para.Text = ("R$ %d to own the look (%d item%s)"):format(
							total,
							count2,
							count2 == 1 and "" or "s"
						)
					end
					VB_UI.sheet.tag(para, "Tx", count2 == 0 and count3 == #items and "Good" or "Text")
					local v9 = {}
					if count3 > 0 then v9[#v9 + 1] = count3 .. " owned" end
					if count4 > 0 then v9[#v9 + 1] = count4 .. " limited / off sale" end
					if not result.ok then v9[#v9 + 1] = "could not check what you own" end
					para2.Text = (#v9 > 0 and table.concat(v9, " · ") .. ". " or "")
						.. "Tap a picture for that item's page."
				end)
			end,
		})
	end

	local function robloxOutfits()
		UiParts.toast("Asking Roblox...", false)
		local promptAllowInventoryReadAccessCompleted = false
		local v7
		local promptAllowInventoryReadAccessCompletedConnection = AvatarEditorService.PromptAllowInventoryReadAccessCompleted:Connect(function(p)
			promptAllowInventoryReadAccessCompleted = true
			v7 = p
		end)
		local v8 = pcall(function() AvatarEditorService:PromptAllowInventoryReadAccess() end)
		if not v8 then
			promptAllowInventoryReadAccessCompletedConnection:Disconnect()
			UiParts.toast("Roblox could not open its window here.", true)
			return
		end
		local startTime = os.clock()
		while not promptAllowInventoryReadAccessCompleted and os.clock() - startTime < 60 do
			task.wait(0.2)
		end
		promptAllowInventoryReadAccessCompletedConnection:Disconnect()
		if v7 ~= Enum.AvatarPromptResult.Success then
			if promptAllowInventoryReadAccessCompleted then
				UiParts.toast("Roblox outfits need your OK in the Roblox window.", false)
			end
		else
			local v9 = {}
			local success, result = pcall(function()
				local outfitsAsync = AvatarEditorService:GetOutfitsAsync(
					Enum.OutfitSource.Created,
					Enum.OutfitType.Avatar
				)
				for _ = 1, 3 do
					for _, item in ipairs(outfitsAsync:GetCurrentPage()) do
						if type(item) == "table" and type(item.Id) == "number" and #v9 < 60 then
							v9[#v9 + 1] = { id = item.Id, name = tostring(item.Name or "Outfit") }
						end
					end
					if outfitsAsync.IsFinished or #v9 >= 60 then
						break
					end
					outfitsAsync:AdvanceToNextPageAsync()
				end
			end)
			if not success then
				warn("[VB Outfits] Roblox outfits: " .. tostring(result))
				UiParts.toast("Could not get your Roblox outfits. Try again later.", true)
				return
			end
			if #v9 == 0 then
				UiParts.toast("You have no outfits saved on Roblox yet.", false)
				return
			end
			local function tryOn(p) -- 1 equivalent call inferred from this helper
				guarded(function() -- inferred equivalent call
					UiParts.toast("Loading \"" .. p.name .. "\"...", false)
					local success2, result2 = pcall(function()
						return AvatarEditorService:GetOutfitDetailsAsync(p.id)
					end)
					if not success2 or type(result2) ~= "table" then
						UiParts.toast("Could not open that outfit.", true)
						return
					end
					local v10 = {}
					for _, v11 in ipairs(type(result2.Assets) == "table" and result2.Assets or {}) do
						local id = type(v11) == "table" and (v11.Id or v11.AssetId)
						if type(id) == "number" then v10[#v10 + 1] = { t = "asset", id = id } end
					end
					local entries2, v11 = OutfitState.resolveEntries(v10)
					OutfitState.setItems(entries2, "mine", nil)
					UiParts.toast(
						("Tried on \"%s\": %d item%s%s."):format(
							p.name,
							#entries2,
							#entries2 == 1 and "" or "s",
							v11 > 0 and " (" .. v11 .. " body parts or unknown items left out)" or ""
						),
						false
					)
				end)
			end
			VB_UI.dialog({
				title = "Your Roblox outfits",
				text = "Pick one to try it on here (on your own avatar). Press Save to keep it in this game.",
				width = 680,
				buttons = {
					{ "Close", "normal" },
				},
				build = function(p)
					local grid = UiParts.grid(p, { min = 128, foot = 52, width = 640 }, {
						Size = UDim2.new(1, 0, 0, VB_UI.device == "phone" and 190 or 380),
					})
					for i, v10 in ipairs(v9) do
						local _, v11 = UiParts.card(grid, {
							name = "R_" .. v10.id,
							title = v10.name,
							order = i,
							on = function()
								VB_UI.closeDialog()
								tryOn(v10) -- inferred equivalent call
							end,
						})
						VB_UI.new("ImageLabel", v11, {
							Size = UDim2.fromScale(1, 1),
							Image = ("rbxthumb://type=Outfit&id=%d&w=150&h=150"):format(v10.id),
							ScaleType = Enum.ScaleType.Fit,
						})
					end
				end,
			})
		end
	end

	function loadOutfit(data, p)
		local entries2, v7 = OutfitState.resolveEntries(data.items)
		OutfitState.setItems(entries2, data.base, data.id)
		OutfitState.setBody(data.body)
		if p then return end
		if v7 > 0 then
			UiParts.toast(("%d item(s) of this outfit are no longer available."):format(v7), true)
		else
			UiParts.toast(("Loaded \"%s\" into the preview."):format(data.name), false)
		end
	end

	local function saveToRoblox(list, p)
		if #OutfitState.items > 0 and #list == 0 then
			UiParts.toast("You do not own any item in the cart yet. Buy or GET them first (or press CHECK).", true)
			return
		end
		local function buildDesc()
			local base = PreviewPane.getBase()
			local v7 = OutfitState.base == "blank" and VB_OutfitCompose.blank(base) or base
			return VB_OutfitBody.applyCopy(VB_OutfitCompose.build(v7, list), OutfitState.body)
		end
		local function run(p2)
			local success, result = pcall(buildDesc)
			if not (success and result) then
				UiParts.toast("Could not build the avatar. Try again.", true)
				return
			end
			local flag2 = false
			local v7
			local promptSaveAvatarCompleted = p2 == "avatar" and AvatarEditorService.PromptSaveAvatarCompleted
				or AvatarEditorService.PromptCreateOutfitCompleted
			local connection = promptSaveAvatarCompleted:Connect(function(p3)
				flag2 = true
				v7 = p3
			end)
			local success2, result2 = pcall(function()
				if p2 == "avatar" then
					AvatarEditorService:PromptSaveAvatar(result, Enum.HumanoidRigType.R15)
					return
				end
				AvatarEditorService:PromptCreateOutfit(result, Enum.HumanoidRigType.R15)
			end)
			if not success2 then
				connection:Disconnect()
				warn("[VB Outfits] save to Roblox: " .. tostring(result2))
				UiParts.toast("Roblox could not open the save window here.", true)
			else
				local startTime = os.clock()
				while not flag2 and os.clock() - startTime < 120 do
					task.wait(0.2)
				end
				connection:Disconnect()
				if v7 == Enum.AvatarPromptResult.Success then
					UiParts.toast(
						p2 == "avatar" and "Saved to your Roblox avatar."
							or "Saved as an outfit on your Roblox account.",
						false
					)
				elseif v7 == Enum.AvatarPromptResult.PermissionDenied then
					UiParts.toast("Not saved: you said no in the Roblox window.", false)
				elseif flag2 then
					UiParts.toast("Roblox could not save it. Try again later.", true)
				end
			end
		end
		local text2 = ("%d owned item%s go in, on %s."):format(
			#list,
			#list == 1 and "" or "s",
			OutfitState.base == "blank" and "an empty body" or "your avatar"
		)
		if p > 0 then
			text2 ..= (" %d item%s you do not own %s left out (Roblox only saves what you own)."):format(
				p,
				p == 1 and "" or "s",
				p == 1 and "is" or "are"
			)
		end
		text2 ..= " Roblox asks you to confirm."
		VB_UI.dialog({
			title = "Save to Roblox",
			text = text2,
			width = 560,
			buttons = {
				{ "Cancel", "normal" }, { "Save as outfit", "normal", function() run("outfit") end }, {
					"Wear on my avatar",
					"primary",
					function() run("avatar") end,
				},
			},
		})
	end

	local function openPosted(data)
		VB_UI.dialog({
			title = data.name,
			width = 600,
			text = (data.mine and "Posted by you" or "Posted by " .. data.ownerName)
				.. " · "
				.. #data.items
				.. " items · "
				.. (data.base == "blank" and "empty body" or "on your avatar"),
			buttons = {
				{ "Close", "normal" },
				{
					"Save to my outfits",
					"normal",
					function(_, callback)
						local result = OutfitState.call("RequestOutfitImport", data.code)
						if not result.ok then
							callback(result.message)
							return false
						end
						UiParts.toast("Saved to your outfits.", false)
					end,
				},
				{
					"Try on",
					"primary",
					function()
						guarded(function() -- inferred equivalent call
							local entries2, v7 = OutfitState.resolveEntries(data.items)
							OutfitState.setItems(entries2, data.base, nil)
							UiParts.toast(
								("Trying on \"%s\"%s."):format(
									data.name,
									v7 > 0 and " (" .. v7 .. " items no longer available)" or ""
								),
								v7 > 0
							)
						end)
					end,
				},
			}, build = function(p)
				VB_UI.list(p, 8)
				UiParts.thumbs(p, data.items, showInfo, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 154),
				})
				VB_UI.para(
					p,
					"Tap a picture for that item's page. Items you do not own show only in this game.",
					"caption",
					{ LayoutOrder = 2 }
				)
			end,
		})
	end

	local function addByLink(value, callback)
		local v7, id = parseLink(value)
		if not v7 then
			callback("Paste a Roblox catalog link or an item number.")
			return false
		end
		guarded(function() -- inferred equivalent call
			UiParts.toast("Looking the item up...", false)
			local resolved, v8

			if v7 == "any" then
				resolved, v8 = VB_OutfitCompose.resolve({ t = "asset", id = id })
				if not resolved then
					resolved, v8 = VB_OutfitCompose.resolve({ t = "bundle", id = id })
				end
			else
				resolved, v8 = VB_OutfitCompose.resolve({ t = v7, id = id })
			end
			if not resolved then
				UiParts.toast(UiParts.messageFor(v8), true)
			elseif addInfo(resolved) then
				UiParts.toast(("Added %s to the try-on list."):format(resolved.name), false)
			end
		end)
	end
	local function promptLink()
		VB_UI.dialog({
			title = "Add an item by link",
			text = "Paste an item link from the Roblox catalog, or its number.",
			input = "",
			hint = "Item link or ID",
			buttons = {
				{ "Cancel", "normal" },
				{ "Add", "primary", addByLink },
			},
		})
	end
	local function promptCode()
		VB_UI.dialog({
			title = "Use a share code",
			text = "Type the code of an outfit someone shared with you.",
			input = "",
			hint = "Share code",
			buttons = {
				{ "Cancel", "normal" },
				{
					"Import",
					"primary",
					function(value, callback)
						local result = OutfitState.call("RequestOutfitImport", string.sub(tostring(value or ""), 1, 64))
						if not result.ok then
							callback(result.message)
							return false
						end
						local id = result.id
						local v7

						if id then
							local id2 = result.id

							for _, id3 in ipairs(OutfitState.outfits) do
								if id3.id == id2 then
									v7 = id3
									break
								end
							end
						else
							v7 = id
						end
						UiParts.toast(
							("Imported \"%s\". Open it to try it on."):format(v7 and v7.name or "Outfit"),
							false
						)
					end,
				},
			},
		})
	end

	local v7 = {
		catalog = function()
			return CatalogPane.new(frame, { onPick = pick, onInfo = showInfoSoon })
		end,
		character = function()
			return CharacterPane.build(frame, {
				getBody = function() return OutfitState.body end, setBody = function(body)
					OutfitState.setBody(body)
				end,
				getApplied = function() return OutfitState.bodyApplied end, getBaseDescription = function()
					return PreviewPane.getBase()
				end,
				onPickBundle = pick, onInfoBundle = showInfoSoon,
				apply = function(body)
					local result = OutfitState.call("RequestOutfitWear", {
						items = OutfitState.entries(),
						base = OutfitState.base,
						body = body,
					})
					if not result.ok then return false, result.message end
					UiParts.toast(
						body and "Body applied. Your instrument was put away." or "Back to your own body.",
						false
					)
					return true
				end,
			})
		end,
		outfits = function()
			return OutfitsPane.new(frame, {
				onMore = outfitPage,
				onImport = promptCode,
				onRoblox = function() task.spawn(robloxOutfits) end,
			})
		end,
		discover = function() return DiscoverPane.new(frame, { onOpen = openPosted }) end,
		cart = function()
			return CartPane.new(frame, {
				onRemove = function(p) OutfitState.removeItem(p.t, p.id) end, onBuyOne = buyOne,
				onBuyAll = function()
					if #OutfitState.items == 0 then
						UiParts.toast("The cart is empty.", true)
						return
					end
					local result = OutfitState.call("RequestOutfitBuyList", OutfitState.entries())
					if not result.ok then
						UiParts.toast(result.message, true)
						return
					end
					local count = result.count or 0
					UiParts.toast(
						("Finish the purchase in the Roblox window: %d item%s."):format(count, count == 1 and "" or "s"),
						false
					)
				end,
				onSave = function(p, p2) task.spawn(saveToRoblox, p, p2) end,
				onOwnedChanged = function() renderStrip() end,
			})
		end,
	}
	function select(key)
		v5 = key
		nav(key)
		local tab = entries[v3[key]].tab
		local v8 = if tab then "catalog" else key

		if not v4[v8] then v4[v8] = v7[v8]() end
		for k, v9 in pairs(v4) do
			if k ~= v8 then v9:hide() end
		end
		if tab and v4.catalog.tab ~= tab or tab and v4.catalog.creator then
			v4.catalog:setTab(tab)
		end
		v4[v8]:show()
		previewPane:setZoom(v2[key] and "face" or "full")
	end

	local function wear()
		if #OutfitState.items == 0 and VB_OutfitBody.isEmpty(OutfitState.body) then
			UiParts.toast("Try something on first, then press Wear.", true)
			return
		end
		guarded(function() -- inferred equivalent call
			doWear({ items = OutfitState.entries(), base = OutfitState.base, body = OutfitState.body })
		end)
	end
	local function moreMenu(p)
		local isFace = previewPane.zoom == "face"
		VB_UI.menu(p, {
			{ "Add item by link", "plus", nil, promptLink },
			{
				isFace and "Show whole avatar" or "Look at the face",
				"eye",
				nil,
				function() previewPane:setZoom(isFace and "full" or "face") end,
			},
			{
				OutfitState.base == "mine" and "Use an empty body" or "Use my own avatar",
				"user",
				nil,
				function()
					OutfitState.setBase(OutfitState.base == "mine" and "blank" or "mine")
					UiParts.toast(
						OutfitState.base == "mine" and "Items are tried on your own avatar."
							or "Items are tried on an empty body.",
						false
					)
				end,
			},
			{
				"Take everything off",
				"close",
				nil,
				function() OutfitState.clear() end,
			},
			{
				"Back to my avatar",
				"undo",
				nil,
				function()
					guarded(function() -- inferred equivalent call
						if doWear({ off = true }, "Back to your own avatar.") then
							OutfitState.setItems({}, "mine", nil)
							OutfitState.setBody(nil)
						end
					end)
				end,
			},
		})
	end
	function renderStrip()
		if not scroll then return end
		VB_UI.clear(scroll)
		text.Visible = #OutfitState.items == 0
		for i, item in ipairs(OutfitState.items) do
			local card = VB_UI.card(scroll, {
				name = "Thumb",
				label = "Take off " .. tostring(item.name),
				size = fromOffset(48, 48),
				on = function() OutfitState.removeItem(item.t, item.id) end,
				props = { LayoutOrder = i },
			})
			UiParts.picture(card, item.t, item.id, {
				Size = UDim2.new(1, -6, 1, -6),
				Position = fromOffset(3, 3),
			})
			local function corner(p, p2, x, y)
				local frame2 = VB_UI.new("Frame", card, {
					AnchorPoint = Vector2.new(x, y),
					Position = UDim2.fromScale(x, y),
					Size = fromOffset(18, 18),
					bg = "Sunk",
					radius = 6,
				})
				VB_UI.icon(frame2, p, 14, p2, { Position = fromOffset(2, 2) })
			end
			corner("close", "Text", 1, 0)
			if v4.cart and v4.cart:isOwned(item) == true then corner("check", "Good", 0, 1) end
		end
		window.body.Nav.Nav_cart.Label.Text = #OutfitState.items > 0 and "Cart (" .. #OutfitState.items .. ")" or "Cart"
	end

	local flag2 = false
	local flag3 = false
	local function draw() -- 2 equivalent calls inferred from this helper
		if not (window.isOpen() and previewPane) then
			flag3 = true
			return
		end
		flag2 = true
		flag3 = false
		previewPane:show(OutfitState.base, OutfitState.items, OutfitState.body)
	end
	local function build()
		local v8
		nav, v8 = window.nav(entries, function(p) select(p) end)
		frame = VB_UI.new("Frame", v8, { Name = "Page" })
		local frame2 = VB_UI.new("Frame", v8, {
			Name = "OwnPreview",
			bg = "Sunk",
			radius = 12,
			ClipsDescendants = true,
		})
		previewPane = PreviewPane.new(frame2)
		previewPane:dragOn(window.root.Scrim)
		local frame3 = VB_UI.new("Frame", v8, { Name = "TryOn", bg = "Raised", radius = 12 })
		scroll = VB_UI.scroll(frame3, { Name = "Items", ScrollBarThickness = 0 }, 6, true)
		text = VB_UI.text(frame3, "Tap items to try them on", "body", {
			tx = "Muted",
			Position = fromOffset(14, 0),
			Size = UDim2.new(1, -340, 1, 0),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		button2 = VB_UI.button(frame3, {
			name = "Save",
			text = "Save",
			icon = "save",
			size = fromOffset(104, 46),
			on = promptSave,
		})
		button = VB_UI.button(frame3, {
			name = "Wear",
			text = "Wear",
			icon = "shirt",
			kind = "primary",
			size = fromOffset(130, 46),
			on = wear,
		})
		local iconButton = VB_UI.iconButton(frame3, "more", "More", moreMenu, { name = "More" })
		window.onLayout(function(p)
			local isPhone = p == "phone"
			local isRoom = p ~= "phone" and VB_UI.room.mode() == "room"
			local v9 = if isPhone then 20 else 32
			local v10 = if isPhone then 76 elseif p == "tablet" then 150 else 190
			local v11 = window.size.X - v9 - v10 - 12
			local v12 = if isRoom then 0 elseif isPhone then 176 else 250
			local v13 = if isPhone then 0 else 74
			frame2.Visible = not isRoom
			frame2.Size = UDim2.new(0, v12, 1, isPhone and -102 or -v13)
			local v14 = frame
			local v15 = frame
			local udim = fromOffset(v12 > 0 and v12 + 12 or 0, 0)
			local udim2 = UDim2.new(1, v12 > 0 and -v12 - 12 or 0, 1, -v13)
			v14.Position = udim
			v15.Size = udim2
			local vector2 = Vector2.new(0, 1)
			local udim3 = UDim2.fromScale(0, 1)
			local size = isPhone and fromOffset(v12, 96) or UDim2.new(1, 0, 0, 64)
			frame3.AnchorPoint = vector2
			frame3.Position = udim3
			frame3.Size = size
			frame3.BackgroundTransparency = if isPhone then 1 else 0
			scroll.Visible = not isPhone
			local v16 = scroll
			local v17 = scroll
			v16.Position, v17.Size = fromOffset(8, 8), UDim2.new(1, -316, 0, 48)
			text.TextTransparency = if isPhone then 1 else 0
			if isPhone then
				local v18 = button
				local v19 = button
				v18.Position, v19.Size = fromOffset(0, 0), UDim2.new(1, 0, 0, 46)
				local v20 = button2
				local v21 = button2
				v20.Position, v21.Size = fromOffset(0, 50), UDim2.new(1, -52, 0, 46)
				iconButton.Position = UDim2.new(1, -44, 0, 51)
			else
				local v18 = button2
				local v19 = button2
				v18.Position, v19.Size = UDim2.new(1, -298, 0, 9), fromOffset(104, 46)
				local v20 = button
				local v21 = button
				v20.Position, v21.Size = UDim2.new(1, -186, 0, 9), fromOffset(126, 46)
				iconButton.Position = UDim2.new(1, -52, 0, 10)
			end
			UiParts.setWidth(v11 - (v12 > 0 and v12 + 12 or 0))
			if v4.catalog then v4.catalog:layout() end
			if window.isOpen() then previewPane:place(isRoom) end
		end)
		renderStrip()
		select(v5)
	end
	window = VB_UI.window({
		name = "VB_Outfits", title = "Avatar studio", icon = "shirt", room = "outfits",
		size = Vector2.new(1080, 700), keepOpen = true, build = build,
		canClose = function(): boolean
			if Window.dialogFrame then
				VB_UI.closeDialog()
				return false
			end
			return true
		end,
		onOpen = function()
			if not (OutfitState.loaded or OutfitState.loading) then OutfitState.loadData() end
			previewPane:place(VB_UI.device ~= "phone" and VB_UI.room.mode() == "room")
			if not flag2 or flag3 then
				draw() -- inferred equivalent call
			end
			select(v5)
		end,
		onClose = function()
			VB_UI.closeMenu()
			VB_UI.closeDialog()
		end,
	})

	OutfitState.on("items", function()
		renderStrip()
		if v4.catalog then v4.catalog:refreshMarks() end
		draw() -- inferred equivalent call
	end)
	OutfitState.on("body", draw)

	local flag4 = false
	OutfitState.on("outfits", function()
		if flag4 or not OutfitState.loaded then return end
		flag4 = true
		local worn = OutfitState.worn
		if worn and #OutfitState.items == 0 and type(worn.items) == "table" and #worn.items > 0 then
			task.spawn(function()
				local entries2 = OutfitState.resolveEntries(worn.items)
				if #OutfitState.items == 0 and #entries2 > 0 then
					OutfitState.setItems(entries2, worn.base, worn.outfitId)
				end
			end)
		end
	end)

	game:GetService("MarketplaceService").PromptBulkPurchaseFinished:Connect(function()
		OutfitState.call("RequestOutfitBulkDone")
	end)

	OutfitState.on("purchase", function(data)
		if type(data) ~= "table" then return end
		if data.bulk then
			if data.owned then
				UiParts.toast(
					("Purchase complete: %d of %d items are yours."):format(data.bought or 0, data.total or 0),
					false
				)
			elseif data.cancelled then
				UiParts.toast("Purchase cancelled. Nothing was charged.", false)
			else
				UiParts.toast("Roblox has not confirmed the purchase yet. Check again in a moment.", true)
			end
			if data.owned and v4.catalog then v4.catalog:refreshMarks() end
			return
		end
		if data.owned then
			UiParts.toast("Purchase complete. The item is yours and can be worn.", false)
		elseif data.cancelled then
			UiParts.toast("Purchase cancelled. Nothing was charged.", false)
		elseif data.unconfirmed then
			UiParts.toast("Roblox has not confirmed the purchase yet. Check again in a moment.", true)
		end
		if data.owned and v4.catalog then v4.catalog:refreshMarks() end
	end)
	task.spawn(function()
		local remotes = OutfitState.remotes()
		local outfitUpdate = remotes and remotes:WaitForChild("OutfitUpdate", 10)
		if outfitUpdate then
			outfitUpdate.OnClientEvent:Connect(function(p, p2) OutfitState.fire(p, p2) end)
		end
	end)

	UserInputService.InputBegan:Connect(function(input)
		if not window.isOpen() then return end
		local v8 = if input.KeyCode == Enum.KeyCode.ButtonR1 then 1 else input.KeyCode == Enum.KeyCode.ButtonL1 and -1
		if v8 then select(entries[(v3[v5] - 1 + v8) % #entries + 1][1]) end
	end)
	return window
end

return OutfitUI