local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local ShopState = require(script.Parent.ShopState)
local GreedCoinsHud = require(script.Parent.GreedCoinsHud)

local LocalPlayer = Players.LocalPlayer
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

local v = { { "play", "Play" }, { "yours", "Make it yours" }, { "community", "Community" }, { "more", "More" } }
local v2 = {
	rhythm = { "play", "note", "Play a song on stage", big = true, kind = "primary" },
	rewards = { "play", "gift", "Coins for playing every day", big = true },
	travel = { "play", "travel", "Stages, shop and rooms" },
	metronome = { "play", "timer", "Keep the beat" },
	shop = { "yours", "shop", "Skins, pedals, nametags", big = true },
	drumkits = { "yours", "drums", "Build your own kit", big = true },
	outfits = { "yours", "shirt", "Dress your avatar" },
	band = { "community", "users", "Play with friends, earn more" },
	feedback = { "more", "edit", "Report a bug or share an idea" },
	sheets = { "community", "sheets", "Learn songs, share your own" },
	settings = { "more", "settings", "Speed, sound, accessibility" },
	tutorial = { "more", "help", "Learn a song, get coins" },
	admin = { "more", "shield", "Only you see this", order = 99 },
}
local v3 = { rewards = { "%d ready", "gift" }, shop = { "New", "sparkle" } }

local HudMenu = { active = false }
local valuesByKey = {}
local valuesByKey2 = {}
local v4

function HudMenu.setBadge(key, p)
	p = tonumber(p) or 0
	valuesByKey2[key] = p > 0 and p or nil
	if v4 then v4.renderBadges() end
end

function HudMenu.isActive()
	return HudMenu.active
end

function HudMenu.whenReady(value)
	local v5 = os.clock() + (value or 15)
	while not HudMenu.active and os.clock() < v5 do
		task.wait(0.2)
	end
	return HudMenu.active
end

function HudMenu.register(data)
	if type(data) ~= "table" or type(data.id) ~= "string" or type(data.onClick) ~= "function" then
		return false
	end
	valuesByKey[data.id] = {
		id = data.id,
		label = tostring(data.label or data.id),
		order = tonumber(data.order) or 50,
		onClick = data.onClick,
		visible = data.visible ~= false,
	}
	if v4 then v4.render() end
	return HudMenu.active
end

function HudMenu.setVisible(key, visible)
	local v5 = valuesByKey[key]
	if not v5 then return end
	visible = visible ~= false
	if v5.visible == visible then return end
	v5.visible = visible
	if v4 then v4.render() end
end

function HudMenu.close()
	if v4 then v4.close() end
end
function HudMenu.isOpen()
	return v4 ~= nil and v4.isOpen()
end

local function buildPage(data)
	local VB_TourArt = require(game.ReplicatedFirst:WaitForChild("VB_TourArt"))
	local page = {}
	local function roomOn(): boolean -- 4 equivalent calls inferred from this helper
		return VB_UI.room ~= nil and VB_UI.room.mode() == "room"
	end

	local frame = VB_UI.new("Frame", data.body, {
		Name = "Stage",
		Size = fromScale(1, 1),
		ClipsDescendants = true,
		ZIndex = 0,
	})
	local scene, v5, _, _, v6 = VB_TourArt.scene(frame)
	local brand, v7 = VB_TourArt.brand(frame)
	local lastValue = false
	function page.stage(p)
		local visible = not p and data.isOpen() and not roomOn() -- inferred equivalent call
		frame.Visible = visible
		if visible == lastValue then return end
		lastValue = visible
		if visible then
			scene()
		else
			v5()
		end
	end
	local frame2 = VB_UI.new("Frame", data.body, {
		Name = "Back",
		bg = "Surface",
		BackgroundTransparency = 0.12,
		Visible = false,
	})
	data.head:AddTag("BgSurface")

	local scroll = VB_UI.scroll(data.body, {
		Name = "Entries",
		ZIndex = 2,
		pad = { 6, 4, 12, 10 },
	}, 14)

	local frame3 = VB_UI.new("Frame", data.body, {
		Name = "Profile",
		Size = fromOffset(320, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		bg = "Surface",
		BackgroundTransparency = 0.08,
		radius = 12,
		line = "LineSoft",
		pad = 14,
		ZIndex = 3,
	})
	VB_UI.list(frame3, 12)
	local box = VB_UI.box(frame3, {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 56),
		AutomaticSize = Enum.AutomaticSize.None,
	})
	VB_UI.new("ImageLabel", box, {
		Name = "Picture",
		Size = fromOffset(56, 56),
		bg = "Raised",
		BackgroundTransparency = 0,
		radius = "full",
		Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(LocalPlayer.UserId),
	})
	VB_UI.text(box, LocalPlayer.DisplayName, "heading", {
		Position = fromOffset(68, 6),
		Size = UDim2.new(1, -68, 0, 22),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	VB_UI.text(box, "@" .. LocalPlayer.Name, "caption", {
		Position = fromOffset(68, 30),
		Size = UDim2.new(1, -68, 0, 18),
		tx = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local box2 = VB_UI.box(frame3, { LayoutOrder = 2 })
	VB_UI.list(box2, 6)
	local function fact(p, layoutOrder, value)
		local frame4 = VB_UI.new("Frame", box2, { Size = UDim2.new(1, 0, 0, 22), LayoutOrder = layoutOrder })
		VB_UI.icon(frame4, p, 18, value or "Muted", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = fromScale(0, 0.5),
		})
		return
			VB_UI.text(frame4, "", "body", {
				Position = fromOffset(28, 0),
				Size = UDim2.new(1, -28, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			frame4
	end
	local v8, v9 = fact("coin", 1, "Coin")
	local v10 = fact("heart", 2)
	local v11 = fact("users", 3)
	function page.refresh()
		local reward = GreedCoinsHud.nextReward()
		v8.Text, v9.Visible = reward ~= "" and "Next " .. reward or "", reward ~= ""
		local VB_Likes = tonumber(LocalPlayer:GetAttribute("VB_Likes")) or 0
		v10.Text = ("%s like%s"):format(VB_UI.commas(VB_Likes), VB_Likes == 1 and "" or "s")
		v11.Text = ("%d of %d players here"):format(#Players:GetPlayers(), Players.MaxPlayers)
	end

	local valuesByKey3 = {}
	local v12 = "pc"
	local v13 = 480
	local function makeTile(frame4, e, info, i)
		local button = VB_UI.button(frame4, {
			name = "Tile_" .. e.id, text = e.label, icon = info[2], iconSize = if info.big then 30 else 24, align = Enum.HorizontalAlignment.Left,
			style = "heading",
			kind = info.kind, radius = 12, props = { LayoutOrder = i }, on = function()
				HudMenu.close()
				task.defer(e.onClick)
			end,
		})
		local content = button.Face.Content
		content.UIListLayout.Padding = UDim.new(0, 12)
		local frame5 = VB_UI.new("Frame", content, {
			Name = "Words",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.XY,
			ZIndex = 4,
		})
		VB_UI.list(frame5, 0)
		content.Label.Parent = frame5
		local text = VB_UI.text(frame5, info[3] or "", "caption", {
			Name = "Note",
			LayoutOrder = 3,
			ZIndex = 4,
			tx = info.kind == "primary" and "OnAccent" or "Muted",
		})

		button.MouseEnter:Connect(function() v6(button, true, false) end)
		button.MouseLeave:Connect(function() v6(button, false, false) end)
		button.SelectionGained:Connect(function() v6(button, true, false) end)
		button.SelectionLost:Connect(function() v6(button, false, false) end)
		button.MouseButton1Down:Connect(function() v6(button, true, true) end)
		valuesByKey3[e.id] = { b = button, big = info.big, note = text, face = button.Face }
	end
	local v14 = {}
	local function layout()
		local isPhone = v12 == "phone"
		for _, list in ipairs(v14) do
			local v15 = #list
			local v16 = v13 - 18
			local total = 0
			local v17 = 0
			local b
			for i, item in ipairs(list) do
				local v18 = valuesByKey3[item]
				local v19 = if isPhone then 52 elseif v18.big then 80 else 58
				local v20 = v17 == 0 and i == v15
				local b2 = v18.b
				local b3 = v18.b
				local udim = fromOffset(v17, total)
				local udim2 = fromOffset(v20 and v16 or math.floor((v16 - 10) / 2), v19)
				b2.Position = udim
				b3.Size = udim2
				v18.note.Visible = not isPhone
				if v17 > 0 then
					local v21 = math.max(v19, b.Size.Y.Offset)
					local b4 = v18.b
					b.Size, b4.Size = fromOffset(b.Size.X.Offset, v21), fromOffset(v18.b.Size.X.Offset, v21)
					v17 = 0
					total += v21 + 8
				elseif v20 then
					total += v19 + 8
				else
					v17 = math.floor((v16 + 10) / 2)
					b = v18.b
				end
			end
			list.box.Size = UDim2.new(1, 0, 0, total - 8)
		end
	end
	function page.renderBadges()
		for k, v15 in pairs(valuesByKey3) do
			local notice = v15.face:FindFirstChild("Notice")
			if notice then notice:Destroy() end
			if valuesByKey2[k] then
				local shop = v3[k] or v3.shop
				VB_UI.badge(v15.face, shop[1]:format(valuesByKey2[k]), "accent", shop[2], {
					Name = "Notice",
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -10, 0, v12 == "phone" and 10 or 10),
					ZIndex = 5,
				})
			end
		end
	end
	function page.render()
		for _, guiObject in ipairs(scroll:GetChildren()) do
			if guiObject:IsA("GuiObject") and guiObject ~= frame3 then guiObject:Destroy() end
		end
		table.clear(valuesByKey3)
		table.clear(v14)
		for i, v15 in ipairs(v) do
			local v16 = {}
			for _, v17 in pairs(valuesByKey) do
				local info = v2[v17.id]
				if not info then info = { "more", VB_UI.hasIcon(v17.id) and v17.id or "more" } end
				if v17.visible and info[1] == v15[1] then
					v16[#v16 + 1] = { e = v17, info = info }
				end
			end
			if #v16 > 0 then
				table.sort(v16, function(a, b): boolean
					if (a.info.big == true) ~= (b.info.big == true) then
						return a.info.big == true
					end
					local order = a.info.order or a.e.order
					local order2 = b.info.order or b.e.order
					if order ~= order2 then return order < order2 end
					return a.e.id < b.e.id
				end)
				local box3 = VB_UI.box(scroll, { Name = "Group_" .. v15[1], LayoutOrder = i })
				VB_UI.list(box3, 6)
				VB_UI.text(box3, v15[2], "strong", { LayoutOrder = 1, tx = "Muted" })
				local frame4 = VB_UI.new("Frame", box3, { Name = "Tiles", LayoutOrder = 2 })
				local ids = { box = frame4 }
				for j, v17 in ipairs(v16) do
					makeTile(frame4, v17.e, v17.info, j)
					ids[j] = v17.e.id
				end
				v14[#v14 + 1] = ids
			end
		end
		layout()
		page.renderBadges()
	end
	local v15
	local function place(p, p2, p3)
		v15 = { roomOn(), p, p2, p3 } -- inferred equivalent call
		local v16 = p2 < 700 or p3 < 520
		local v17 = roomOn() -- inferred equivalent call
		v12 = v16 and "phone" or p
		frame3.Parent = v16 and scroll or v17 and data.root or data.body
		frame3.LayoutOrder = 99
		local head = data.head
		local backgroundTransparency = if v16 and v17 then 0 else 1
		frame2.Visible = v16 and v17
		head.BackgroundTransparency = backgroundTransparency
		if v17 and not v16 then
			v13 = data.size.X - 28
			scroll.Position, scroll.Size = fromOffset(18, 8), UDim2.new(0, v13, 1, -8)
			local vector2 = Vector2.new(0, 1)
			local udim = UDim2.new(0, 24, 1, -24)
			local udim2 = fromOffset(280, 0)
			frame3.AnchorPoint = vector2
			frame3.Position = udim
			frame3.Size = udim2
		else
			local frame4 = data.frame
			local frame5 = data.frame
			local frame6 = data.frame
			frame4.AnchorPoint, frame5.Position, frame6.Size = Vector2.zero, UDim2.new(), fromScale(1, 1)
			data.frame.UICorner.CornerRadius = UDim.new()
			data.frame.BackgroundTransparency = if v17 then 1 else 0
			v13 = p2 < 560 and p2 - 8
				or v16 and math.floor(math.max(300, p2 * 0.6))
				or p == "tablet" and math.floor(p2 * 0.52)
				or math.floor(math.clamp(p2 * 0.4, 460, 600))
			local udim = fromOffset(if v16 then 4 else 24, if v16 then 2 else 12)
			local udim2 = UDim2.new(0, v13, 1, if v16 then -2 else -12)
			scroll.Position = udim
			scroll.Size = udim2
			local vector2 = Vector2.new(1, 0)
			local udim3 = UDim2.new(1, -24, 0, 24)
			local udim4 = v16 and UDim2.new(1, 0, 0, 0) or fromOffset(300, 0)
			frame3.AnchorPoint = vector2
			frame3.Position = udim3
			frame3.Size = udim4
			frame2.Size = UDim2.new(0, v13 + 6, 1, 0)
			if v17 then VB_UI.room.aim((v13 + p2) / p2 - 1) end
			v7.Scale = math.min((p2 - v13) * 0.62 / 510, p3 * 0.16 / 150)
			brand.Position = UDim2.new(0, v13 + (p2 - v13) * 0.5, 0.86, 0)
			brand.Visible = p2 >= 560
		end
		page.stage()
		layout()
		page.renderBadges()
	end
	data.onLayout(place)
	function page.sync()
		if v15[1] ~= roomOn() then -- inferred equivalent call
			place(v15[2], v15[3], v15[4])
		end
	end
	page.render()
	return page
end

function HudMenu.build(_, parent)
	if v4 then return v4 end
	local v5
	local count = 0
	local window = VB_UI.window({
		name = "VB_HudMenu", title = "Menu", icon = "menu", kind = "page", room = "hub", flush = true, size = Vector2.new(740, 760),
		coins = function() return ShopState.balance end,
		build = function(data) v5 = buildPage(data) end,
		onOpen = function()
			count += 1
			local previousCount = count
			v5.refresh()
			v5.stage()
			task.spawn(function()
				while previousCount == count do
					task.wait(1)
					if previousCount == count then
						v5.refresh()
						v5.sync()
					end
				end
			end)
		end,
		onClose = function()
			count += 1
			v5.stage(true)
		end,
	})
	ShopState.on("balance", function() window.setCoins(ShopState.balance) end)
	ShopState.on("loaded", function() window.setCoins(ShopState.balance) end)
	GuiService.MenuOpened:Connect(function() window.close() end)

	local textButton = VB_UI.new("TextButton", nil, {
		Name = "MenuButton",
		LayoutOrder = 8,
		Size = fromOffset(48, 44),
	})
	local frame = VB_UI.new("Frame", textButton, {
		Name = "Badge",
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.new(1, -7, 0, 5),
		Size = fromOffset(20, 20),
		bg = "Bad",
		radius = "full",
		Visible = false,
		ZIndex = 9,
	})
	VB_UI.text(frame, "!", "strong", {
		Size = fromScale(1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		tx = "OnAccent",
		ZIndex = 9,
	})
	textButton.Activated:Connect(function() window.toggle() end)
	textButton.Parent = parent

	v4 = { button = textButton, open = window.open, close = function() window.close() end, isOpen = window.isOpen }
	function v4.render()
		if v5 then v5.render() end
	end
	function v4.renderBadges()
		frame.Visible = next(valuesByKey2) ~= nil
		if v5 then v5.renderBadges() end
	end
	v4.renderBadges()
	HudMenu.active = true

	HudMenu.register({
		id = "travel",
		label = "Travel",
		order = 5,
		visible = false,
		onClick = function()
			if VB_SheetsBus.openTravel then VB_SheetsBus.openTravel() end
		end,
	})
	HudMenu.register({
		id = "tutorial",
		label = "First steps guide",
		order = 95,
		onClick = function()
			local VB_TutorialStart = ReplicatedStorage:FindFirstChild("VB_TutorialStart")
			if VB_TutorialStart then VB_TutorialStart:Fire() end
		end,
	})
	for k, label in { band = "Band", feedback = "Feedback" } do
		HudMenu.register({
			id = k,
			label = label,
			order = 20,
			onClick = function() ReplicatedStorage.VB_OpenPage:Fire(k) end,
		})
	end
	HudMenu.register({
		id = "rhythm",
		label = "Rhythm mode",
		order = 1,
		visible = LocalPlayer:GetAttribute("VB_RhythmAllowed") == true,
		onClick = function()
			if VB_SheetsBus.openRhythm and VB_SheetsBus.openRhythm() then return end
			local rhythmButton = parent:FindFirstChild("RhythmButton")
			if rhythmButton and rhythmButton.Visible then
				VB_UI.toast("You are at a stage: press Rhythm at the top of the screen.")
			elseif VB_SheetsBus.travelTo then
				VB_UI.toast("Rhythm mode starts at a stage.")
				VB_SheetsBus.travelTo("hall")
			end
		end,
	})
	LocalPlayer:GetAttributeChangedSignal("VB_RhythmAllowed")
		:Connect(function()
			HudMenu.setVisible("rhythm", LocalPlayer:GetAttribute("VB_RhythmAllowed") == true)
		end)
	return v4
end

return HudMenu