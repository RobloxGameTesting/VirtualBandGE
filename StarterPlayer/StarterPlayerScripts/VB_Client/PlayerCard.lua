local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local Remote = require(script.Parent.Remote)
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local PedalBoard = require(script.Parent.PedalBoard)
local Hearts = require(script.Parent.Hearts)
local VB_Like = ReplicatedStorage:WaitForChild("VB_Like")
local CollectionService = game:GetService("CollectionService")
local VB_PushConfig = require(ReplicatedStorage:WaitForChild("VB_PushConfig"))

local PEDALS = State.PEDALS
local player = State.player

local PlayerCard = {}

function PlayerCard.start()
	local screen, v, v2 = VB_UI.screen({ name = "VirtualBandPeople", layer = "play" })
	local frame = VB_UI.new("Frame", screen, {
		Name = "Hearts",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 200,
	})

	local v3 = {}

	local fromOffset = UDim2.fromOffset
	local frame2 = VB_UI.new("Frame", v, {
		Name = "PlayerCard",
		bg = "Surface",
		radius = 16,
		line = "Line",
		pad = 14,
		AutomaticSize = Enum.AutomaticSize.XY,
		Visible = false,
		Active = true,
		ZIndex = 50,
	})
	VB_UI.shadow(frame2, 6, 18, 0.5)
	local list = VB_UI.list(frame2, 14)
	local function group(layoutOrder)
		local frame3 = VB_UI.new("Frame", frame2, {
			Name = "Group" .. layoutOrder,
			Size = fromOffset(270, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = layoutOrder,
		})
		VB_UI.list(frame3, 8)
		return frame3
	end
	local v4 = group(1)
	local v5 = group(2)
	local function line(p, layoutOrder) -- 2 equivalent calls inferred from this helper
		return VB_UI.new("Frame", p, { Size = UDim2.new(1, 0, 0, 44), LayoutOrder = layoutOrder })
	end

	local frame3 = VB_UI.new("Frame", v4, {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 64),
		LayoutOrder = 1,
	})
	v3.avatar = VB_UI.new("ImageLabel", frame3, {
		Name = "Avatar",
		Size = fromOffset(56, 56),
		bg = "Sunk",
		radius = "full",
	})
	v3.nameLbl = VB_UI.text(frame3, "", "heading", {
		Name = "PlayerName",
		Position = fromOffset(66, 0),
		Size = UDim2.new(1, -110, 0, 24),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	v3.userLbl = VB_UI.text(frame3, "", "caption", {
		Name = "UserName",
		tx = "Muted",
		Position = fromOffset(66, 23),
		Size = UDim2.new(1, -110, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	VB_UI.icon(frame3, "heart", 16, "Muted", { Position = fromOffset(66, 45) })
	v3.likesLbl = VB_UI.text(frame3, "", "caption", {
		Name = "Likes",
		tx = "Muted",
		Position = fromOffset(87, 43),
		Size = UDim2.new(1, -87, 0, 20),
	})
	v3.bandLbl = VB_UI.text(frame3, "", "caption", {
		Name = "Band",
		tx = "Muted",
		Position = fromOffset(66, 62),
		Size = UDim2.new(1, -66, 0, 18),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Visible = false,
	})
	v3.cardClose = VB_UI.iconButton(frame3, "close", "Close", nil, {
		name = "Close",
		kind = "quiet",
		props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 6, 0, -6) },
	})
	local v6 = line(v4, 2) -- inferred equivalent call

	VB_UI.icon(v6, "volume", 20, "Muted", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
	})
	VB_UI.text(v6, "Volume for you", "body", {
		Position = fromOffset(28, 0),
		Size = UDim2.new(0, 110, 1, 0),
	})
	v3.volMinusBtn = VB_UI.iconButton(v6, "minus", "Quieter", nil, {
		props = { Position = UDim2.new(1, -136, 0, 0) },
	})
	v3.volPct = VB_UI.text(v6, "", "strong", {
		Name = "Volume",
		Position = UDim2.new(1, -92, 0, 0),
		Size = UDim2.new(0, 48, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	v3.volPlusBtn = VB_UI.iconButton(v6, "plus", "Louder", nil, {
		props = { Position = UDim2.new(1, -44, 0, 0) },
	})
	v3.likeBtn = VB_UI.button(v4, {
		name = "Like",
		text = "Like",
		icon = "heart",
		kind = "primary",
		size = UDim2.new(1, 0, 0, 46),
		props = { LayoutOrder = 3 },
	})
	local v7 = line(v5, 1) -- inferred equivalent call

	v3.pedalToggle = VB_UI.button(v7, {
		name = "Pedals",
		text = "Pedals on",
		size = UDim2.new(0.5, -4, 1, 0),
	})
	v3.pedalCopy = VB_UI.button(v7, {
		name = "CopyPedals",
		text = "Copy pedals",
		icon = "copy",
		size = UDim2.new(0.5, -4, 1, 0),
		props = { Position = UDim2.new(0.5, 4, 0, 0) },
	})

	v3.setBox = VB_UI.scroll(v5, {
		Name = "PedalSettings",
		Size = UDim2.new(1, 0, 0, 48),
		LayoutOrder = 2,
	})
	v3.setText = VB_UI.para(v3.setBox, "", "caption", { Size = UDim2.new(1, -10, 0, 0) })
	local v8 = {
		dist = "Dist",
		chorus = "Chorus",
		flange = "Flange",
		trem = "Trem",
		delay = "Delay",
		reverb = "Reverb",
	}

	v3.pushBtn = VB_UI.button(v5, {
		name = "Push",
		text = "Push",
		icon = "hand",
		size = UDim2.new(1, 0, 0, 44),
		props = { LayoutOrder = 3, Visible = false },
	})
	v3.pushSide = VB_UI.para(v5, "", "caption", {
		Name = "PushNote",
		LayoutOrder = 4,
		Visible = false,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	v3.kickBtn = VB_UI.button(v5, {
		name = "Kick",
		text = "Kick out of room",
		icon = "door",
		kind = "danger",
		size = UDim2.new(1, 0, 0, 44),
		props = { LayoutOrder = 5, Visible = false },
	})
	local function put(instance, text, kind, p)
		local v9 = text .. "|" .. (kind or "") .. "|" .. tostring(p == true)
		if instance:GetAttribute("Shown") ~= v9 then
			instance:SetAttribute("Shown", v9)
			VB_UI.setButton(instance, { text = text, kind = kind, disabled = p == true })
		end
	end

	local v9, connection
	local nowsByUserId = {}

	local v10 = Vector2.zero
	local function fitOnScreen()
		local scale = v.UIScale.Scale
		local v11 = v.AbsoluteSize / scale
		local v12 = frame2.AbsoluteSize / scale
		frame2.Position = fromOffset(
			math.clamp(v10.X + 18, 8, math.max(8, v11.X - v12.X - 8)),
			math.clamp(v10.Y - v12.Y / 2, 8, math.max(8, v11.Y - v12.Y - 8))
		)
	end
	frame2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if frame2.Visible then fitOnScreen() end
	end)
	v2(function(p)
		list.FillDirection = p == "phone" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
		if frame2.Visible then fitOnScreen() end
	end)

	local function myDoor()
		for _, v11 in ipairs(CollectionService:GetTagged("VB_RoomDoor")) do
			if v11:GetAttribute("Owner") == player.UserId then return v11 end
		end
	end
	local function insideRoom(instance, player2): boolean
		local boxMin = instance:GetAttribute("BoxMin")
		local boxMax = instance:GetAttribute("BoxMax")
		local character = player2.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not (boxMin and boxMax and humanoidRootPart) then return false end
		local position = humanoidRootPart.Position
		return position.X > boxMin.X - 0.5
			and position.X < boxMax.X + 0.5
			and position.Z > boxMin.Z - 0.5
			and position.Z < boxMax.Z + 0.5
			and position.Y > boxMin.Y - 3
			and position.Y < boxMax.Y + 0.5
	end
	local function kickState(player2): nil | string
		local v11 = myDoor()
		if not v11 then return nil end
		local kicked = v11:GetAttribute("Kicked")
		if kicked and kicked ~= "" and string.find(kicked, "," .. player2.UserId .. ",", 1, true) then
			return "allow"
		end
		if insideRoom(v11, player2) then return "kick" end
		return nil
	end
	local function refreshKick() -- 5 equivalent calls inferred from this helper
		local v11 = v9 and kickState(v9)
		v3.kickBtn.Visible = v11 ~= nil
		if v11 then
			put(
				v3.kickBtn,
				v11 == "allow" and "Let back in" or "Kick out of room",
				v11 == "allow" and "normal" or "danger"
			)
		end
	end

	local v11
	local v12 = 0
	local function pushable(player2): boolean -- 1 equivalent call inferred from this helper
		local humanoid = player2.Character and player2.Character:FindFirstChildOfClass("Humanoid")
		if humanoid == nil or humanoid.Health <= 0 then return false end
		if player:GetAttribute("VB_PushUnlimited") then return true end
		return VB_PushConfig.seatKind(humanoid.SeatPart) ~= nil
	end
	local function clockText(p): string -- 2 equivalent calls inferred from this helper
		p = math.max(0, math.ceil(p))
		return string.format("%d:%02d", p // 60, p % 60)
	end
	local function everyText() -- 1 equivalent call inferred from this helper
		local v13 = math.max(1, math.floor(VB_PushConfig.FREE_COOLDOWN / 60 + 0.5))
		if v13 % 60 == 0 then
			local v14 = v13 // 60
			return "every " .. v14 .. (v14 == 1 and " hour" or " hours")
		end
		return "every " .. v13 .. " min"
	end

	local function pushLabel()
		if player:GetAttribute("VB_PushUnlimited") then
			return "Push · free", "Unlimited for admins"
		end
		local serverTimeNow = workspace:GetServerTimeNow()
		local VB_PushFreeAt = player:GetAttribute("VB_PushFreeAt") or 0
		local VB_PushCredits = player:GetAttribute("VB_PushCredits") or 0
		if VB_PushFreeAt <= serverTimeNow then
			return "Push · free", "One free push " .. everyText() -- inferred equivalent call
		end
		local v13 = "Free again in " .. clockText(VB_PushFreeAt - serverTimeNow) -- inferred equivalent call
		if VB_PushCredits > 0 then return "Paid push ready", v13 end
		if VB_PushConfig.productsReady() then
			local VB_PushStep = math.clamp(player:GetAttribute("VB_PushStep") or 1, 1, #VB_PushConfig.PRICES)
			return "Buy push · R$" .. VB_PushConfig.PRICES[VB_PushStep], v13
		end
		return "Wait " .. clockText(VB_PushFreeAt - serverTimeNow), nil -- inferred equivalent call
	end
	local function refreshPush()
		local v13 = v9
		local visible = v13 ~= nil
			and v13 ~= player
			and pushable(v13) -- inferred equivalent call
			and ReplicatedStorage:FindFirstChild("VB_PushRequest") ~= nil
			and player:GetAttribute("VB_PushStep") ~= nil
			and ReplicatedStorage:GetAttribute(VB_PushConfig.OFF_ATTR) ~= true
		if visible then
			local v14, v15
			if v11 and os.clock() < v12 then
				v14 = v11
			else
				v14, v15 = pushLabel()
			end
			put(v3.pushBtn, v14)
			v3.pushSide.Text = v15 or ""
			v3.pushSide.Visible = v15 ~= nil
		else
			v3.pushSide.Visible = false
		end
		v3.pushBtn.Visible = visible
	end

	local function refreshCard()
		local v13 = v9
		if not v13 then return end
		local remoteFor = Remote.remoteFor(v13.UserId)
		v3.volPct.Text = math.floor(remoteFor.vol * 100 + 0.5) .. "%"
		local VB_BandName = v13:GetAttribute("VB_BandName")
		v3.bandLbl.Text = VB_BandName and "Band: " .. VB_BandName or ""
		v3.bandLbl.Visible = VB_BandName ~= nil
		v3.bandLbl.Parent.Size = UDim2.new(1, 0, 0, VB_BandName and 82 or 64)
		refreshKick() -- inferred equivalent call

		refreshPush()
		put(v3.pedalToggle, remoteFor.off and "Pedals off" or "Pedals on")
		VB_UI.setButton(v3.pedalToggle, {
			icon = remoteFor.off and "mute" or "check",
		})
		put(v3.pedalCopy, "Copy pedals")
		local values = {}
		for _, pedal in ipairs(PEDALS) do
			if remoteFor.using[pedal.id] then
				local v14 = { v8[pedal.id] or pedal.name }
				for i, param in ipairs(pedal.params) do
					local v15 = remoteFor.knobs[pedal.id] and remoteFor.knobs[pedal.id][i]
					if v15 then
						v14[#v14 + 1] = param.label .. " " .. math.floor(v15 * 100 + 0.5) .. "%"
					end
				end
				values[#values + 1] = table.concat(v14, "   ")
			end
		end
		v3.setText.Text = #values > 0 and table.concat(values, "\n") or "No pedals on"
		v3.likesLbl.Text = VB_UI.commas(v13:GetAttribute("VB_Likes") or 0) .. " likes"
		local v14 = nowsByUserId[v13.UserId]
		local v15 = v14 ~= nil and os.clock() - v14 < VB_Shared.LIKE_COOLDOWN
		put(v3.likeBtn, v15 and "Liked" or "Like", "primary", v15)
	end

	local function closeCard() -- 4 equivalent calls inferred from this helper
		local v13 = v9 and Remote.remote[v9.UserId]
		if v13 then v13.onChange = nil end
		if connection then
			connection:Disconnect()
			connection = nil
		end
		v9 = nil
		v11 = nil
		frame2.Visible = false
	end

	local function openCard(playerFromCharacter, pos)
		closeCard() -- inferred equivalent call
		v9 = playerFromCharacter
		local remoteFor = Remote.remoteFor(playerFromCharacter.UserId)
		remoteFor.onChange = refreshCard
		connection = playerFromCharacter:GetAttributeChangedSignal("VB_Likes"):Connect(refreshCard)
		v3.nameLbl.Text = playerFromCharacter.DisplayName
		v3.userLbl.Text = "@" .. playerFromCharacter.Name
		v3.avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. playerFromCharacter.UserId .. "&w=150&h=150"
		refreshPush()
		refreshKick() -- inferred equivalent call

		v10 = (Vector2.new(pos.X, pos.Y) - v.AbsolutePosition) / v.UIScale.Scale
		frame2.Visible = true
		refreshCard()
		fitOnScreen()
	end

	v3.cardClose.Activated:Connect(closeCard)
	Players.PlayerRemoving:Connect(function(player2)
		if v9 == player2 then
			closeCard() -- inferred equivalent call
		end
	end)

	local function changeVolume(p) -- 2 equivalent calls inferred from this helper
		if not v9 then return end
		local remoteFor = Remote.remoteFor(v9.UserId)
		remoteFor.vol = math.clamp(math.floor((remoteFor.vol + p) * 10 + 0.5) / 10, 0, 2)
		Remote.applyRemoteVolume(remoteFor)
		refreshCard()
	end
	v3.volMinusBtn.Activated:Connect(function()
		changeVolume(-0.1) -- inferred equivalent call
	end)
	v3.volPlusBtn.Activated:Connect(function()
		changeVolume(0.1) -- inferred equivalent call
	end)

	v3.kickBtn.Activated:Connect(function()
		if not v9 then return end
		local v13 = kickState(v9)
		local VB_RoomKick = ReplicatedStorage:FindFirstChild("VB_RoomKick")
		if not (v13 and VB_RoomKick) then
			refreshKick() -- inferred equivalent call
			return
		end
		VB_RoomKick:FireServer(v9.UserId, v13)
		task.delay(0.7, function()
			if v9 then
				refreshKick() -- inferred equivalent call
			end
		end)
	end)

	local activated = false
	v3.pushBtn.Activated:Connect(function()
		local previousValue = v9
		local VB_PushRequest = ReplicatedStorage:FindFirstChild("VB_PushRequest")
		if not (previousValue and VB_PushRequest) or activated then return end
		activated = true
		local success, result = pcall(function()
			return VB_PushRequest:InvokeServer(previousValue.UserId)
		end)
		activated = false
		if not success or type(result) ~= "table" then
			result = { ok = false, message = "Could not push. Try again." }
		end
		if result.code == "OK" then
			closeCard() -- inferred equivalent call
		elseif type(result.message) == "string" then
			v11, v12 = result.message, os.clock() + 3
			if v9 == previousValue then refreshPush() end
			task.delay(3.1, function()
				if v9 == previousValue then refreshPush() end
			end)
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.25)
			if v9 and frame2.Visible then refreshPush() end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.5)
			if v9 and frame2.Visible then
				refreshKick() -- inferred equivalent call
			end
		end
	end)

	v3.pedalToggle.Activated:Connect(function()
		if not v9 then return end
		local remoteFor = Remote.remoteFor(v9.UserId)
		remoteFor.off = not remoteFor.off
		Remote.applyRemotePedals(remoteFor)
	end)

	v3.pedalCopy.Activated:Connect(function()
		if not v9 then return end
		local remoteFor = Remote.remoteFor(v9.UserId)
		for _, pedal in ipairs(PEDALS) do
			State.pedalOn[pedal.id] = remoteFor.using[pedal.id] == true
			for i, param in ipairs(pedal.params) do
				local v13 = remoteFor.knobs[pedal.id] and remoteFor.knobs[pedal.id][i]
				if v13 and param.ui then PedalBoard.setKnob(pedal, param, param.ui, v13) end
			end
		end
		PedalBoard.setOrder(remoteFor.order)
		Audio.applyPedals()
		State.hook("refreshUI")
		put(v3.pedalCopy, "Copied")
		task.delay(1.2, function()
			if v9 then refreshCard() end
		end)
	end)

	v3.likeBtn.Activated:Connect(function()
		if not v9 then return end
		local userId = v9.UserId
		local v13 = nowsByUserId[userId]
		if v13 and os.clock() - v13 < VB_Shared.LIKE_COOLDOWN then return end
		nowsByUserId[userId] = os.clock()
		VB_Like:FireServer(userId)
		Hearts.float(
			frame,
			v3.likeBtn.AbsolutePosition + v3.likeBtn.AbsoluteSize / 2,
			v3.likeBtn.AbsoluteSize.X * 0.8,
			8
		)
		refreshCard()
		task.delay(VB_Shared.LIKE_COOLDOWN + 0.1, function()
			if v9 and v9.UserId == userId then refreshCard() end
		end)
	end)

	local v13
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		local userInputType = input.UserInputType
		if userInputType == Enum.UserInputType.MouseButton1 or userInputType == Enum.UserInputType.Touch then
			v13 = { pos = input.Position, at = os.clock(), kind = userInputType }
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local v14 = v13
		if not v14 or input.UserInputType ~= v14.kind then return end
		v13 = nil
		if (input.Position - v14.pos).Magnitude > 10 or os.clock() - v14.at > 0.5 then return end
		local currentCamera = workspace.CurrentCamera
		if not currentCamera then return end
		local screenPointToRay = currentCamera:ScreenPointToRay(v14.pos.X, v14.pos.Y)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { player.Character }
		local raycastResult = workspace:Raycast(
			screenPointToRay.Origin,
			screenPointToRay.Direction * 300,
			raycastParams
		)
		local instance = raycastResult and raycastResult.Instance
		while instance and instance ~= workspace do
			local playerFromCharacter = instance:IsA("Model") and Players:GetPlayerFromCharacter(instance)
			if playerFromCharacter and playerFromCharacter ~= player then
				openCard(playerFromCharacter, v14.pos)
				return
			end
			instance = instance.Parent
		end

		closeCard() -- inferred equivalent call
	end)
end

return PlayerCard