local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local new = VB_UI.new
local text = VB_UI.text
local para = VB_UI.para
local button = VB_UI.button
local tag = VB_UI.sheet.tag
local fromOffset = UDim2.fromOffset
local LocalPlayer = Players.LocalPlayer

local v = { players = true, coins = true, skins = true, bans = true }

local function ago(value) -- 3 equivalent calls inferred from this helper
	local v2 = math.max(0, os.time() - (value or 0))
	if v2 < 60 then return v2 .. "s ago" end
	if v2 < 3600 then return v2 // 60 .. "m ago" end
	if v2 < 86400 then return v2 // 3600 .. "h ago" end
	return v2 // 86400 .. "d ago"
end
local function blank(text2): boolean -- 6 equivalent calls inferred from this helper
	return text2:match("^%s*$") ~= nil
end

return function(data)
	local init = data.init
	local call = data.call
	local isOwner = init.role == "Owner"
	local features = init.features or {}
	local maxBalance = init.maxBalance or 1000000000
	local currency = init.currency or "Greed Coins"
	local v2 = init.players or {}
	local v3 = init.log or {}
	local disabled = init.serverLocked == true
	local v4
	local flag = false
	local window
	local v5 = {}
	local valuesByKey = {}
	local callbacks = {}
	local v6 = "players"

	local function setStatus(p, ok) -- 18 equivalent calls inferred from this helper
		VB_UI.toast(p, ok == true and "good" or ok == false and "bad" or nil)
	end

	local function send(p, fn) -- 7 equivalent calls inferred from this helper
		if flag then
			setStatus("Still working on your last request.", false) -- inferred equivalent call
			return
		end
		flag = true
		task.spawn(function()
			local result = call(p)
			flag = false
			local message = result.message or result.ok and "Done." or "Request failed."
			local ok = result.ok == true
			setStatus(message, ok) -- inferred equivalent call
			if result.ok and result.balance and v5.balance then
				v5.balance.Text = VB_UI.commas(result.balance)
			end
			if fn then fn(result) end
		end)
	end
	local function confirm(title, text2, p, value, p2)
		if flag then
			setStatus("Still working on your last request.", false) -- inferred equivalent call
			return
		end
		VB_UI.dialog({
			title = title,
			text = text2,
			buttons = {
				{ "Cancel", "normal" },
				{
					p,
					value or "danger",
					function()
						p2.confirmed = true
						send(p2) -- inferred equivalent call
					end,
				},
			},
		})
	end
	local function target(p) -- 7 equivalent calls inferred from this helper
		if not v4 then
			setStatus("Select a player first.", false) -- inferred equivalent call
			return nil
		end
		if p and not v4.online then
			setStatus(v4.name .. " is offline. This needs a player who is in the server.", false) -- inferred equivalent call
			return nil
		end
		return v4
	end

	local v7 = {}
	local function heading(p, p2, layoutOrder) -- 6 equivalent calls inferred from this helper
		return text(p, p2, "heading", { LayoutOrder = layoutOrder })
	end
	local function row(p, layoutOrder, list)
		local frame = new("Frame", p, {
			Name = "Row",
			LayoutOrder = layoutOrder,
			Size = UDim2.new(1, -8, 0, VB_UI.rowH() + 2),
		})
		VB_UI.list(frame, 8, true)
		local v8 = {}
		for i, item in ipairs(list) do
			v8[i] = button(frame, {
				name = item[1],
				text = item[1],
				icon = item[2],
				kind = item[3],
				size = UDim2.new(1 / #list, (#list - 1) * -8 / #list, 1, 0),
				props = { LayoutOrder = i },
				on = item[4],
			})
			if item.need then v7[#v7 + 1] = { v8[i], item.need == "online" } end
		end
		return table.unpack(v8)
	end
	local function entry(p, order, accessibleName, text2)
		local input, v8 = VB_UI.input(p, {
			hint = accessibleName,
			text = text2,
			order = order,
			size = UDim2.new(1, -8, 0, VB_UI.rowH()),
		})
		input:SetAttribute("AccessibleName", accessibleName)
		return input, v8
	end
	local function note(p, layoutOrder, formatted) -- 7 equivalent calls inferred from this helper
		return para(p, formatted, "caption", { LayoutOrder = layoutOrder, Size = UDim2.new(1, -8, 0, 0) })
	end
	local function danger(p, layoutOrder, p2)
		new("Frame", p, { LayoutOrder = layoutOrder, Size = UDim2.new(1, -8, 0, 1), bg = "LineSoft" })
		text(p, p2, "heading", { LayoutOrder = layoutOrder, tx = "Bad" })
	end
	local count = 0
	local function loadProfile() -- 2 equivalent calls inferred from this helper
		count += 1
		local previousCount = count
		local previousValue = v4
		if not (previousValue and previousValue.online) then return end
		task.spawn(function()
			local result = call({ command = "profile", targetUserId = previousValue.userId })
			if previousCount ~= count or v4 ~= previousValue then return end
			if result.ok then
				local info = v5.info
				local userId = result.userId
				local role = result.role or "Player"
				local accountAge = result.accountAge or 0
				local membership = result.membership or "None"
				local v8 = if result.joinedAt then ago(result.joinedAt) or "?" else "?" -- inferred equivalent call
				info.Text = ("User ID %d · %s\nAccount age %d days · %s\nJoined this server %s · Chat %s"):format(
					userId,
					role,
					accountAge,
					membership,
					v8,
					result.muted and "MUTED" or "normal"
				)
				if result.balance then v5.balance.Text = VB_UI.commas(result.balance) end
				v5.banInfo.Text = "Online in this server."
			else
				v5.info.Text = result.message or "Could not load the profile."
			end
		end)
	end
	local function paintSelection()
		local displayName = v4 and (v4.displayName or v4.name) or "No player selected"
		local text2 = v4 and "@" .. v4.name .. (v4.online and "" or " · OFFLINE") or "Choose someone from the list."
		for _, head in ipairs(v5.heads) do
			local who = head.Who
			local line = head.Line
			who.Text = displayName
			line.Text = text2
			head.Avatar.Image = v4 and ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(v4.userId) or ""
		end
		if not v4 then
			local info = v5.info
			local balance = v5.balance
			local banInfo = v5.banInfo
			info.Text = ""
			balance.Text = "-"
			banInfo.Text = "Choose a player from the list, or look up a username."
		end
		for _, v8 in ipairs(v7) do
			VB_UI.setButton(v8[1], {
				disabled = v4 == nil or v8[2] and not v4.online or v8[3] ~= nil and not v8[3](),
			})
		end
		for k, row2 in pairs(v5.rows) do
			VB_UI.selectCard(row2, v4 ~= nil and v4.userId == k)
		end
	end
	local function choose(data2) -- 1 equivalent call inferred from this helper
		v4 = {
			userId = data2.userId,
			name = data2.name,
			displayName = data2.displayName,
			online = data2.online ~= false,
		}
		paintSelection()
		loadProfile() -- inferred equivalent call
	end
	local function drawRoster()
		VB_UI.clear(v5.list)
		v5.rows = {}
		local text2 = v5.search.Text:lower()
		local count2 = 0
		for i, v8 in ipairs(v2) do
			if text2 == "" or v8.name:lower():find(text2, 1, true) or v8.displayName:lower():find(text2, 1, true) then
				count2 += 1
				local card = VB_UI.card(v5.list, {
					name = v8.name,
					label = v8.displayName,
					size = UDim2.new(1, -8, 0, 54),
					on = function()
						choose(v8) -- inferred equivalent call
					end,
					props = { LayoutOrder = i },
				})
				new("ImageLabel", card, {
					Position = fromOffset(7, 7),
					Size = fromOffset(40, 40),
					bg = "Sunk",
					radius = "full",
					Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(v8.userId),
				})
				text(card, v8.displayName .. (v8.userId == LocalPlayer.UserId and " (you)" or ""), "strong", {
					Position = fromOffset(56, 7),
					Size = UDim2.new(1, -62, 0, 20),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				text(
					card,
					(v8.muted and "MUTED · " or "") .. (v8.role and v8.role .. " · " or "") .. "@" .. v8.name,
					"caption",
					{
						tx = v8.muted and "Bad" or "Muted",
						Position = fromOffset(56, 27),
						Size = UDim2.new(1, -62, 0, 20),
						TextTruncate = Enum.TextTruncate.AtEnd,
					}
				)
				VB_UI.selectCard(card, v4 ~= nil and v4.userId == v8.userId)
				v5.rows[v8.userId] = card
			end
		end
		if count2 == 0 then VB_UI.empty(v5.list, "users", "No players match") end
	end
	local function who(p)
		local frame = new("Frame", p, {
			Name = "Player",
			LayoutOrder = 0,
			Size = UDim2.new(1, -8, 0, 64),
			bg = "Raised",
			radius = 12,
		})
		local v8 = {
			Avatar = new("ImageLabel", frame, {
				Position = fromOffset(8, 8),
				Size = fromOffset(48, 48),
				bg = "Sunk",
				radius = "full",
			}),
		}
		v8.Who = text(frame, "", "heading", {
			Position = fromOffset(68, 9),
			Size = UDim2.new(1, -76, 0, 24),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		v8.Line = text(frame, "", "caption", {
			tx = "Muted",
			Position = fromOffset(68, 34),
			Size = UDim2.new(1, -76, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		v5.heads[#v5.heads + 1] = v8
		return frame
	end

	local screen, v8 = VB_UI.screen({ name = "VB_AdminSpectate", layer = 31 })
	screen.Enabled = false
	local frame = new("Frame", v8, {
		Name = "Spectate",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = fromOffset(360, 60),
		bg = "Surface",
		radius = 12,
		line = "Line",
		Active = true,
	})
	VB_UI.icon(frame, "eye", 22, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
	})
	local v9 = text(frame, "", "strong", {
		Position = fromOffset(46, 0),
		Size = UDim2.new(1, -160, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local v10
	local function stopSpectating(p)
		if not v10 then return end
		for _, connection in ipairs(v10.connections) do
			connection:Disconnect()
		end
		v10 = nil
		screen.Enabled = false
		local currentCamera = workspace.CurrentCamera
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if currentCamera and humanoid then currentCamera.CameraSubject = humanoid end
		if p then
			setStatus(p) -- inferred equivalent call
		end
	end
	local function aimCamera(player)
		local currentCamera = workspace.CurrentCamera
		local character = player.Character
		local humanoid = character
			and (character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5))
		if currentCamera and humanoid and v10 and v10.userId == player.UserId then
			currentCamera.CameraSubject = humanoid
		end
	end
	local function startSpectating(userId, name)
		stopSpectating()
		local playerByUserId = Players:GetPlayerByUserId(userId)
		if not playerByUserId then
			setStatus("That player left.", false) -- inferred equivalent call
			return
		end
		v10 = {
			userId = userId,
			connections = {
				playerByUserId.CharacterAdded:Connect(function()
					task.spawn(aimCamera, playerByUserId)
				end),
				Players.PlayerRemoving:Connect(function(player)
					if player == playerByUserId then
						stopSpectating("The player you were spectating left. You are back in your own view.")
					end
				end),
				LocalPlayer.CharacterAdded:Connect(function() stopSpectating() end),
			},
		}
		v9.Text = "Watching " .. (name or playerByUserId.Name)
		screen.Enabled = true
		task.spawn(aimCamera, playerByUserId)
	end
	button(frame, {
		text = "Stop",
		icon = "close",
		kind = "danger",
		size = fromOffset(100, 44),
		props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0) },
		on = function() stopSpectating("Stopped spectating. You are back in your own view.") end,
	})

	local v11 = {}
	local function simple(command, fn) -- 8 equivalent calls inferred from this helper
		return function()
			local v12 = target(true) -- inferred equivalent call
			if not v12 then return end
			send({ command = command, targetUserId = v12.userId }, function(p) -- inferred equivalent call
				if fn then fn(p) end
				if command == "mute" or command == "unmute" then
					count += 1
					local previousCount = count
					local previousValue = v4
					if previousValue then
						if not previousValue.online then return end
						task.spawn(function()
							local result = call({ command = "profile", targetUserId = previousValue.userId })
							if previousCount ~= count or v4 ~= previousValue then return end
							if result.ok then
								local info = v5.info
								local userId = result.userId
								local role = result.role or "Player"
								local accountAge = result.accountAge or 0
								local membership = result.membership or "None"
								local v13

								if result.joinedAt then
									v13 = ago(result.joinedAt) or "?" -- inferred equivalent call
								else
									v13 = "?"
								end

								info.Text = ("User ID %d · %s\nAccount age %d days · %s\nJoined this server %s · Chat %s"):format(
									userId,
									role,
									accountAge,
									membership,
									v13,
									result.muted and "MUTED" or "normal"
								)
								if result.balance then
									v5.balance.Text = VB_UI.commas(result.balance)
								end
								v5.banInfo.Text = "Online in this server."
							else
								v5.info.Text = result.message or "Could not load the profile."
							end
						end)
					end
				end
			end)
		end
	end
	function v11.players(p)
		who(p)
		v5.info = para(p, "", "body", { LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 0) })
		row(p, 2, {
			{
				"Spectate",
				"eye",
				nil,
				simple("spectate", function(data2) -- inferred equivalent call
					if data2.ok then
						window.close()
						startSpectating(data2.userId, data2.name)
					end
				end),
				need = "online",
			},
			{
				"Bring to me",
				"down",
				nil,
				simple("bring"), -- inferred equivalent call
				need = "online",
			},
			{
				"Go to player",
				"right",
				nil,
				simple("goto"), -- inferred equivalent call
				need = "online",
			},
		})
		row(p, 3, {
			{
				"Respawn",
				"refresh",
				nil,
				simple("respawn"), -- inferred equivalent call
				need = "online",
			},
			{
				"Take saxophone until respawn",
				"note",
				nil,
				simple("takesax"), -- inferred equivalent call
				need = "online",
			},
		})
		if features.mute then
			row(p, 4, {
				{
					"Mute chat",
					"mute",
					nil,
					simple("mute"), -- inferred equivalent call
					need = "online",
				},
				{
					"Unmute chat",
					"volume",
					nil,
					simple("unmute"), -- inferred equivalent call
					need = "online",
				},
			})
		end
		heading(p, "Send a warning", 5) -- inferred equivalent call

		local v12 = entry(p, 6, "Shown to the player as a warning")
		row(p, 7, {
			{
				"Send warning",
				"warn",
				nil,
				function()
					local v13 = target(true) -- inferred equivalent call
					if not v13 then return end
					if blank(v12.Text) then -- inferred equivalent call
						setStatus("Type the warning first.", false) -- inferred equivalent call

						return
					end
					send({ command = "warn", targetUserId = v13.userId, message = v12.Text }, function(result) -- inferred equivalent call
						if result.ok then v12.Text = "" end
					end)
				end, need = "online",
			},
		})
		danger(p, 8, "Kick from this server")
		local v13 = entry(p, 9, "Reason shown to the player (optional)")
		row(p, 10, {
			{
				"Kick player",
				"exit",
				"danger",
				function()
					local v14 = target(true) -- inferred equivalent call
					if not v14 then return end
					confirm(
						("Kick %s?"):format(v14.name),
						v13.Text ~= "" and "Reason: " .. v13.Text or "No reason given.",
						"Kick",
						"danger",
						{ command = "kick", targetUserId = v14.userId, reason = v13.Text }
					)
				end,
				need = "online",
			},
		})
	end

	function v11.coins(p)
		who(p)
		local frame2 = new("Frame", p, {
			LayoutOrder = 1,
			Size = UDim2.new(1, -8, 0, 64),
			bg = "Raised",
			radius = 12,
		})
		VB_UI.icon(frame2, "coin", 28, "Coin", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, 0),
		})
		v5.balance = text(frame2, "-", "number", {
			Name = "Balance",
			Position = fromOffset(54, 0),
			Size = UDim2.new(1, -220, 1, 0),
		})
		if not features.coins then
			note( -- inferred equivalent call
				p,
				2,
				"Greed Coins are switched off (VB_EconomyConfig.Enabled is false), so coin commands are unavailable."
			)

			return
		end
		local v12 = button(frame2, {
			text = "Check",
			icon = "refresh",
			size = fromOffset(120, 44),
			props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0) },
			on = simple("balance"), -- inferred equivalent call
		})
		v7[#v7 + 1] = { v12, true }
		heading(p, "Amount", 2) -- inferred equivalent call

		local v13 = entry(p, 3, "Whole number, for example 500", "100")
		local function change(command, p2, value, p3, value2) -- 3 equivalent calls inferred from this helper
			return function()
				local v14 = target(true) -- inferred equivalent call
				if not v14 then return end
				local amount = tonumber((v13.Text:gsub("[,%s]", "")))
				if not amount or amount ~= amount or amount % 1 ~= 0 then
					setStatus("Enter a whole number.", false) -- inferred equivalent call
					return
				end
				if amount < p2 or maxBalance < amount then
					setStatus(("The amount must be from %d to %s."):format(p2, VB_UI.commas(maxBalance)), false) -- inferred equivalent call
					return
				end
				confirm(
					value:gsub("%%n", VB_UI.commas(amount) .. " " .. currency):gsub("%%p", v14.name),
					"The change is saved to their data at once.",
					p3,
					value2,
					{ command = command, targetUserId = v14.userId, amount = amount }
				)
			end
		end
		row(p, 4, {
			{
				"Give coins",
				"plus",
				"primary",
				change("give", 1, "Give %n to %p?", "Give", "primary"), -- inferred equivalent call
				need = "online",
			},
		})
		note(p, 5, ("Works on players in this server. Maximum balance: %s."):format(VB_UI.commas(maxBalance))) -- inferred equivalent call
		if isOwner then
			danger(p, 6, "Take or set (Owner only)")
			row(p, 7, {
				{
					"Take coins",
					"minus",
					"danger",
					change("take", 1, "Take %n from %p?", "Take", "danger"), -- inferred equivalent call
					need = "online",
				},
				{
					"Set balance",
					"edit",
					"danger",
					change("set", 0, "Set the balance of %p to %n?", "Set", "danger"), -- inferred equivalent call
					need = "online",
				},
			})
		end
	end

	function v11.skins(p)
		local giftSkins = init.giftSkins or {}
		who(p)
		if not features.skins or #giftSkins == 0 then
			note( -- inferred equivalent call
				p,
				1,
				"Skin gifting is not available (VB_ShopServer > SkinGrants was not found, or the shop is switched off)."
			)

			return
		end
		local lastGiftSkin
		local v12 = row(p, 1, {
			{
				"Choose a skin or tag below",
				"gift",
				"primary",
				function()
					local v12 = target(true) -- inferred equivalent call
					if not v12 then return end
					if not lastGiftSkin then
						setStatus("Choose a skin first.", false) -- inferred equivalent call
						return
					end
					confirm(
						("Gift %s to %s?"):format(lastGiftSkin.name, v12.name),
						lastGiftSkin.kind == "nametag"
							and "The special tag is theirs for good; they can equip or remove it any time."
							or "The skin is theirs for good and a gift animation plays on their screen.",
						"Gift",
						"primary",
						{ command = "giftskin", targetUserId = v12.userId, skinId = lastGiftSkin.skinId }
					)
				end, need = "online",
			},
		})
		v7[#v7][3] = function(): boolean return lastGiftSkin ~= nil end
		local v13 = entry(p, 2, "Search skins (name, guitar, bass, tag...)")
		local box = VB_UI.box(p, { Name = "Skins", LayoutOrder = 3, Size = UDim2.new(1, -8, 0, 0) })
		VB_UI.list(box, 6)
		local cards = {}
		local function draw()
			VB_UI.clear(box)
			local parts = v13.Text:lower():split(" ")
			local count2 = 0
			cards = {}
			for i, giftSkin in ipairs(giftSkins) do
				local lower = (tostring(giftSkin.name) .. " " .. tostring(giftSkin.skinId) .. " " .. tostring(giftSkin.kind or "") .. " " .. tostring(giftSkin.rarity or "")):lower()
				local v14 = true
				for _, part in ipairs(parts) do
					v14 = v14 and lower:find(part, 1, true) ~= nil
				end
				if v14 then
					count2 += 1
					if count2 <= 40 then
						local card = VB_UI.card(box, {
							name = giftSkin.skinId,
							label = giftSkin.name,
							size = UDim2.new(1, 0, 0, 46),
							selected = lastGiftSkin == giftSkin,
							props = { LayoutOrder = i },
							on = function(p2)
								lastGiftSkin = giftSkin
								for _, v15 in ipairs(cards) do
									VB_UI.selectCard(v15, v15 == p2)
								end
								VB_UI.setButton(v12, {
									text = "Gift " .. giftSkin.name,
								})
								paintSelection()
							end,
						})
						text(card, giftSkin.name, "strong", {
							Position = fromOffset(14, 0),
							Size = UDim2.new(1, -180, 1, 0),
							TextTruncate = Enum.TextTruncate.AtEnd,
						})
						text(
							card,
							(giftSkin.kind or "") .. (giftSkin.rarity and " · " .. giftSkin.rarity or ""),
							"caption",
							{
								tx = "Muted",
								AnchorPoint = Vector2.new(1, 0),
								Position = UDim2.new(1, -14, 0, 0),
								Size = UDim2.new(0, 160, 1, 0),
								TextXAlignment = Enum.TextXAlignment.Right,
							}
						)
						cards[#cards + 1] = card
					end
				end
			end
			if count2 == 0 then
				VB_UI.empty(box, "search", "No skins match your search")
			elseif count2 > 40 then
				para(box, ("%d more. Type a word to find them."):format(count2 - 40), "body", {
					LayoutOrder = 9999,
				})
			end
		end
		v13:GetPropertyChangedSignal("Text"):Connect(draw)
		draw()
	end

	function v11.bans(p)
		who(p)
		v5.banInfo = para(p, "", "body", { LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 0) })
		heading(p, "Look up a username (also offline players)", 2) -- inferred equivalent call

		local frame2 = new("Frame", p, {
			LayoutOrder = 3,
			Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
		})
		local input = VB_UI.input(frame2, {
			hint = "Exact username",
			icon = "search",
			size = UDim2.new(1, -128, 1, 0),
		})
		button(frame2, {
			text = "Look up",
			size = UDim2.new(0, 120, 1, 0),
			props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
			on = function()
				send({ command = "lookup", username = input.Text }, function(data2) -- inferred equivalent call
					if not data2.ok then return end
					v4 = { userId = data2.userId, name = data2.name, displayName = data2.name, online = data2.online }
					paintSelection()
					local ban = data2.ban
					if ban then
						v5.banInfo.Text = ("Currently BANNED (%s): %s"):format(
							ban.expiresAt
								and ban.expiresAt > 0
								and "until " .. os.date("!%Y-%m-%d %H:%M UTC", ban.expiresAt)
								or "permanent",
							tostring(ban.reason)
						)
						return
					end

					if data2.online then
						loadProfile() -- inferred equivalent call
					end
					v5.banInfo.Text = (data2.online and "Online in this server. " or "Offline. ")
						.. (data2.banChecked and "Not banned." or "Ban status could not be checked.")
				end)
			end,
		})
		row(p, 4, {
			{
				"Unban user",
				"undo",
				nil,
				function()
					local v12 = target(false) -- inferred equivalent call
					if v12 then
						confirm(("Unban %s?"):format(v12.name), "User ID " .. v12.userId, "Unban", "primary", {
							command = "unban",
							targetUserId = v12.userId,
						})
					end
				end,
				need = "any",
			},
		})
		danger(p, 5, "Ban")
		local v12 = entry(p, 6, "Reason (required)")
		local duration = "day"
		local v13 = { hour = "1 hour", day = "1 day", week = "7 days", permanent = "permanently" }
		VB_UI.segment(p, {
			{ "hour", "1 hour" },
			{ "day", "1 day" },
			{ "week", "7 days" },
			{ "permanent", "Permanent" },
		}, function(p2) duration = p2 end, {
			LayoutOrder = 7,
			Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
		})(duration)
		row(p, 8, {
			{
				"Ban user",
				"lock",
				"danger",
				function()
					local v14 = target(false) -- inferred equivalent call
					if not v14 then return end
					if blank(v12.Text) then -- inferred equivalent call
						setStatus("A ban reason is required.", false) -- inferred equivalent call

						return
					end
					confirm(
						("Ban %s (%s)?"):format(v14.name, v14.userId),
						("Length: %s\nReason: %s"):format(v13[duration], v12.Text),
						"Ban",
						"danger",
						{ command = "ban", targetUserId = v14.userId, reason = v12.Text, duration = duration }
					)
				end, need = "any",
			},
		})
		note( -- inferred equivalent call
			p,
			9,
			"Bans are saved on the server and checked every time the user joins, in any server. Banning an online player removes them at once."
		)
	end

	local function paintLock()
		if not v5.lock then return end
		v5.lock.Text = disabled and "This server is LOCKED" or "This server is open"
		tag(v5.lock, "Tx", disabled and "Bad" or "Good")
		VB_UI.setButton(v5.lockBtn, { disabled = disabled })
		VB_UI.setButton(v5.unlockBtn, { disabled = not disabled })
	end
	function v11.server(player)
		heading(player, "Announcement", 1) -- inferred equivalent call
		local v12 = entry(player, 2, "Message to the players")
		local v13 = {
			{
				"To this server",
				"megaphone",
				nil,
				function()
					if blank(v12.Text) then -- inferred equivalent call
						setStatus("Type the announcement first.", false) -- inferred equivalent call

						return
					end
					send({ command = "announce", message = v12.Text }, function(result) -- inferred equivalent call
						if result.ok then v12.Text = "" end
					end)
				end,
			},
		}
		if isOwner then
			v13[2] = {
				"To ALL servers",
				"megaphone",
				"primary",
				function()
					if blank(v12.Text) then -- inferred equivalent call
						setStatus("Type the announcement first.", false) -- inferred equivalent call

						return
					end
					confirm("Announce to ALL servers?", v12.Text, "Send", "primary", {
						command = "announceall",
						message = v12.Text,
					})
				end,
			}
		end
		row(player, 3, v13)
		heading(player, "Poll (this server)", 4) -- inferred equivalent call

		local v14 = entry(player, 5, "Poll question")
		local v15 = {}
		for i = 1, 2 do
			local frame2 = new("Frame", player, {
				LayoutOrder = i + 5,
				Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
			})
			for j = 1, 2 do
				local v16 = (i - 1) * 2 + j
				v15[v16] = VB_UI.input(frame2, {
					hint = "Option " .. v16 .. (v16 > 2 and " (optional)" or ""),
					size = UDim2.new(0.5, -4, 1, 0),
					props = {
						Position = UDim2.new((j - 1) * 0.5, (j - 1) * 4, 0, 0),
					},
				})
			end
		end
		local duration = 60
		VB_UI.segment(player, {
			{ 30, "30 sec" },
			{ 60, "1 min" },
			{ 120, "2 min" },
			{ 300, "5 min" },
		}, function(p) duration = p end, {
			LayoutOrder = 8,
			Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
		})(duration)
		row(player, 9, {
			{
				"Start poll",
				"play",
				nil,
				function()
					if blank(v14.Text) then -- inferred equivalent call
						setStatus("Type the poll question first.", false) -- inferred equivalent call

						return
					end
					local texts = {}
					for i = 1, 4 do
						if not blank(v15[i].Text) then -- inferred equivalent call
							texts[#texts + 1] = v15[i].Text
						end
					end
					if #texts < 2 then
						setStatus("A poll needs at least two options.", false) -- inferred equivalent call
						return
					end
					send( -- inferred equivalent call
						{ command = "poll", question = v14.Text, options = texts, duration = duration },
						function(result)
							if result.ok then
								v14.Text = ""
								v15[1].Text = ""
								v15[2].Text = ""
								v15[3].Text = ""
								v15[4].Text = ""
							end
						end
					)
				end,
			},
			{
				"End poll",
				"stop",
				nil,
				function()
					send({ command = "endpoll" }) -- inferred equivalent call
				end,
			},
		})
		heading(player, "Lock", 10) -- inferred equivalent call

		v5.lock = text(player, "", "strong", { LayoutOrder = 11 })
		v5.lockBtn, v5.unlockBtn = row(player, 12, {
			{
				"Lock server",
				"lock",
				nil,
				function()
					confirm(
						"Lock this server?",
						"Non-admins who join are removed immediately. Players already inside stay.",
						"Lock",
						"danger",
						{ command = "lock" }
					)
				end,
			},
			{
				"Unlock server",
				"door",
				nil,
				function()
					confirm("Unlock this server?", "Everyone can join again.", "Unlock", "primary", {
						command = "unlock",
					})
				end,
			},
		})
		note( -- inferred equivalent call
			player,
			13,
			"Roblox can not hide a server from the join list, so a locked server removes every non-admin who joins."
		)

		paintLock()
		if not isOwner then return end
		danger(player, 14, "Shut down every server (Owner only)")
		local v16 = entry(player, 15, "Message before players are disconnected (optional)")
		row(player, 16, {
			{
				"Shut down all live servers",
				"power",
				"danger",
				function()
					confirm(
						"SHUT DOWN ALL LIVE SERVERS?",
						"Every player is warned, then disconnected after 15 seconds.",
						"Shut down",
						"danger",
						{ command = "shutdown", reason = v16.Text }
					)
				end,
			},
		})
		note( -- inferred equivalent call
			player,
			17,
			"A request is sent to all live servers through Roblox MessagingService. Each one warns its players, disconnects them after 15 seconds, saves their data and closes. It is best effort, and players can still start new servers."
		)
	end

	local v12 = "server"
	local entries
	local flag2 = false
	local v13 = game.JobId ~= "" and game.JobId:sub(1, 6) or "studio"
	local function drawLog()
		if not v5.log then return end
		VB_UI.clear(v5.log)
		local isAll = v12 == "all"
		local v14 = isAll and (entries or {}) or v3
		if #v14 == 0 then
			VB_UI.empty(
				v5.log,
				"clipboard",
				isAll and flag2 and "Loading..." or "No admin actions",
				isAll and "Nothing saved in the last 7 days." or "Nothing in this server yet."
			)
			return
		end
		for i = 1, math.min(#v14, 60) do
			local v15 = v14[i]
			local frame2 = new("Frame", v5.log, {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 54),
				bg = "Raised",
				radius = 9,
			})
			text(frame2, tostring(v15.command) .. ": " .. tostring(v15.target), "strong", {
				Position = fromOffset(12, 6),
				Size = UDim2.new(1, -24, 0, 22),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			local v16 = ("by %s · %s"):format(tostring(v15.admin), ago(v15.time)) -- inferred equivalent call
			if isAll and v15.server then
				v16 ..= " · server " .. tostring(v15.server) .. (v15.server == v13 and " (this one)" or "")
			end
			if v15.detail then v16 ..= " · " .. tostring(v15.detail) end
			text(frame2, v16, "caption", {
				tx = "Muted",
				Position = fromOffset(12, 28),
				Size = UDim2.new(1, -24, 0, 20),
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		end
		if #v14 > 60 then
			para(v5.log, ("%d older entries are not shown."):format(#v14 - 60), "caption", {
				LayoutOrder = 61,
			})
		end
	end
	local function loadFullLog() -- 2 equivalent calls inferred from this helper
		if flag2 then return end
		flag2 = true
		task.spawn(function()
			local result = call({ command = "fulllog" })
			flag2 = false
			if result.ok and type(result.entries) == "table" then
				entries = result.entries
			else
				setStatus(result.message or "Request failed.", false) -- inferred equivalent call
			end
			if v12 == "all" then drawLog() end
		end)
	end
	function v11.log(p)
		if isOwner then
			local frame2 = new("Frame", p, {
				LayoutOrder = 1,
				Size = UDim2.new(1, -8, 0, VB_UI.rowH()),
			})
			VB_UI.segment(frame2, {
				{ "server", "This server" },
				{ "all", "All servers" },
			}, function(p2)
				v12 = p2
				if p2 == "all" then
					loadFullLog() -- inferred equivalent call
				end
				drawLog()
			end, { Size = UDim2.new(1, -138, 1, 0) })(v12)
			button(frame2, {
				text = "Refresh",
				icon = "refresh",
				size = UDim2.new(0, 130, 1, 0),
				props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
				on = function()
					if v12 == "all" then
						loadFullLog() -- inferred equivalent call
					else
						drawLog()
					end
				end,
			})
		end
		v5.log = VB_UI.box(p, { LayoutOrder = 2, Size = UDim2.new(1, -8, 0, 0) })
		VB_UI.list(v5.log, 6)
		drawLog()
	end
	local function own(moduleScript) -- 3 equivalent calls inferred from this helper
		return function(page, key)
			task.spawn(function()
				local success, result = pcall(function()
					require(moduleScript)({
						page = page,
						status = setStatus,
						onShow = function(callback)
							callbacks[key] = callback
							if v6 == key and window.isOpen() then callback() end
						end,
					})
				end)
				if not success then
					warn("[VB Admin] the page " .. key .. " failed: " .. tostring(result))
				end
			end)
		end
	end
	local script2 = script
	local events = own(script2.Parent:WaitForChild("EventsTab")) -- inferred equivalent call
	local band = own(script.Parent:WaitForChild("BandTab")) -- inferred equivalent call
	v11.events = events
	v11.band = band
	v11.feedback = own(script.Parent:WaitForChild("FeedbackTab")) -- inferred equivalent call
	function v11.kit(p)
		note( -- inferred equivalent call
			p,
			1,
			"Every button, input, card and text style of the game's GUI kit (ReplicatedStorage > VB_UI) on one page, to look at and to test."
		)
		row(p, 2, {
			{
				"Open the GUI kit",
				"layers",
				"primary",
				function() VB_UI.gallery() end,
			},
		})
	end

	local v14 = {
		{ "players", "Players", "users" },
		{ "coins", "Coins", "coin" },
		{ "skins", "Skins", "gift" },
		{ "bans", "Bans", "lock" },
		{ "server", "Server", "wrench" },
		{ "log", "Log", "clipboard" },
		{ "feedback", "Feedback", "help" },
		{ "band", "Bot band", "drums" },
		{ "kit", "GUI kit", "layers" },
	}
	if isOwner then table.insert(v14, 4, { "events", "Events", "calendar" }) end
	local nav, frame2, frame3
	local function show(key)
		v6 = key
		nav(key)
		local v15 = if v[key] then (if VB_UI.device == "phone" then 232 else 280) else 0
		frame3.Visible = v15 > 0
		frame3.Size = UDim2.new(0, v15, 1, 0)
		local v16 = frame2
		local v17 = frame2
		local udim = fromOffset(v15 > 0 and v15 + 14 or 0, 0)
		local udim2 = UDim2.new(1, v15 > 0 and -v15 - 14 or 0, 1, 0)
		v16.Position = udim
		v17.Size = udim2
		for k, v18 in pairs(valuesByKey) do
			v18.Visible = k == key
		end
		if callbacks[key] then callbacks[key]() end
	end
	window = VB_UI.window({
		name = "VB_AdminPanel",
		title = "Admin",
		icon = "shield",
		size = Vector2.new(1100, 700),
		layer = "admin",
		build = function()
			local v15
			nav, v15 = window.nav(v14, show)
			frame3 = new("Frame", v15, { Name = "PlayerList" })
			v5.search = VB_UI.input(frame3, {
				hint = "Search players",
				icon = "search",
				live = function() drawRoster() end,
			})
			v5.list = VB_UI.scroll(frame3, {
				Name = "List",
				Position = fromOffset(0, VB_UI.rowH() + 8),
				Size = UDim2.new(1, 0, 1, -VB_UI.rowH() - 8),
				pad = { 3, 3 },
			}, 6)
			v5.rows = {}
			v5.heads = {}
			frame2 = new("Frame", v15, { Name = "Page" })
			for _, v16 in ipairs(v14) do
				valuesByKey[v16[1]] = VB_UI.scroll(
					frame2,
					{ Name = v16[1], Visible = false, pad = { 2, 2, 2, 10 } },
					10
				)
				v11[v16[1]](valuesByKey[v16[1]], v16[1])
			end
			paintSelection()
			window.onLayout(function() show(v6) end)
		end, onOpen = function()
			drawRoster()
			show(v6)
		end,
	})
	text(window.actions, (init.role or "Admin") .. " · " .. LocalPlayer.Name, "caption", {
		tx = "Muted",
		LayoutOrder = 1,
	})

	data.events.OnClientEvent:Connect(function(p, p2)
		if type(p2) ~= "table" then return end
		if p == "roster" then
			v2 = p2
			if not v5.list then return end
			if v4 and v4.online then
				local v15 = false
				for _, v16 in ipairs(v2) do
					v15 = v15 or v16.userId == v4.userId
				end
				if not v15 then
					v4.online = false
					if window.isOpen() then
						setStatus(v4.name .. " left the server. They are still selectable for bans.") -- inferred equivalent call
					end
					paintSelection()
				end
			end
			drawRoster()
		elseif p == "log" then
			v3 = p2
			drawLog()
		elseif p == "state" then
			disabled = p2.locked == true
			paintLock()
		end
	end)
	return window
end