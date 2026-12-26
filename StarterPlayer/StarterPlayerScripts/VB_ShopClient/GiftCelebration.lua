local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local ShopState = require(script.Parent.ShopState)
local ShopNotifications = require(script.Parent.ShopNotifications)
local SkinPreview = require(script.Parent.SkinPreview)
local BrowseCards = require(script.Parent.BrowseCards)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

local GiftCelebration = {}

local v = { "Accent", "Text", "Coin" }
local v2
local idSet = {}
local v3 = {}
local flag = false

local function confetti(root)
	if VB_UI.motion.reduced() then return end
	local random = Random.new()
	for i = 1, 26 do
		local frame = VB_UI.new("Frame", root, {
			AnchorPoint = Vector2.one / 2,
			Position = fromScale(0.5, 0.5),
			Size = fromOffset(random:NextInteger(5, 8), random:NextInteger(9, 14)),
			bg = v[i % 3 + 1],
			Rotation = random:NextInteger(0, 359),
			ZIndex = 1,
		})
		local angle = random:NextNumber(0, 2 * math.pi)
		local number = random:NextNumber(230, 400)
		VB_UI.motion.to(frame, random:NextNumber(0.9, 1.3), {
			Position = UDim2.new(0.5, math.cos(angle) * number, 0.5, math.sin(angle) * number * 0.7 + 90),
			Rotation = random:NextInteger(-400, 400),
			BackgroundTransparency = 1,
		})
		task.delay(1.4, frame.Destroy, frame)
	end
end

local function play(data)
	local v4 = VB_SkinCatalog.get(data.skinId)
	if not v4 then return end
	local isGift = data.kind == "gift"
	local popup = BrowseCards.popup({
		name = "VirtualBandGift",
		title = isGift and "You received a gift" or "Exclusive skin unlocked",
		icon = "gift",
		scrim = false,
		width = 400,
	})
	local isPhone = VB_UI.device == "phone"
	VB_UI.para(
		popup.body,
		not isGift and "This skin was reserved for you."
			or type(data.from) == "string" and data.from ~= "" and "A gift from " .. data.from .. "."
			or "A special gift for you.",
		"body",
		{ LayoutOrder = 1 }
	)
	local viewportFrame = VB_UI.new("ViewportFrame", popup.body, {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, isPhone and 110 or 150),
		bg = "Sunk",
		radius = 12,
	})
	local scene = SkinPreview.newScene(viewportFrame)
	viewportFrame.BackgroundTransparency = 0
	scene.zoom = 1.6
	scene:show(v4, false)
	if not VB_UI.motion.reduced() then scene:setRotating(true) end
	local box = VB_UI.box(popup.body, { LayoutOrder = 3 })
	VB_UI.list(box, 10, true, { Wraps = true })
	VB_UI.text(box, v4.DisplayName, "heading", { LayoutOrder = 1 })
	VB_UI.badge(box, v4.Rarity or "Skin", v4.Rarity, "star", { LayoutOrder = 2 })

	local bindableEvent = Instance.new("BindableEvent")
	local flag2 = false
	local flag3 = false
	local function close() -- 1 equivalent call inferred from this helper
		if flag2 then return end
		flag2 = true
		popup.show(false)
		scene:destroy()
		popup.gui:Destroy()
		bindableEvent:Fire()
	end
	popup.closed = close
	local frame = VB_UI.new("Frame", popup.body, { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 50) })
	local button
	VB_UI.button(frame, { text = "Later", size = UDim2.new(0.4, -5, 1, 0), on = close })
	button = VB_UI.button(frame, {
		text = "Equip now",
		icon = "check",
		kind = "primary",
		size = UDim2.new(0.6, -5, 1, 0),
		props = { AnchorPoint = Vector2.new(1, 0), Position = fromScale(1, 0) },
		on = function()
			if flag3 or flag2 then return end
			flag3 = true
			VB_UI.setButton(button, { text = "One moment...", disabled = true })
			local success, result = pcall(function() return v2:InvokeServer(v4.SkinId) end)
			flag3 = false
			if flag2 then return end
			if success and type(result) == "table" and result.ok then
				ShopState.setEquipped(v4.InstrumentType, v4.SkinId)
				ShopNotifications.toast(v4.DisplayName .. " equipped.", "success", "equip")
				close() -- inferred equivalent call
			else
				VB_UI.setButton(button, { text = "Equip now", disabled = false })
				ShopNotifications.toast(
					tostring(success and type(result) == "table" and result.message or "Could not equip this skin."),
					"error"
				)
			end
		end,
	})
	popup.show(true)
	require(ReplicatedStorage.VB_UISound).play("reward")
	confetti(popup.root)
	task.delay(45, close)
	bindableEvent.Event:Wait()
	bindableEvent:Destroy()
end

local function pump()
	flag = true
	while #v3 > 0 do
		local success, result = pcall(play, table.remove(v3, 1))
		if not success then warn("[VB Shop] gift card failed: " .. tostring(result)) end
	end
	flag = false
end

function GiftCelebration.init(p)
	v2 = p
end

function GiftCelebration.show(p)
	if type(p) ~= "table" or type(p.id) ~= "number" or type(p.skinId) ~= "string" then return end
	if idSet[p.id] then return end
	idSet[p.id] = true
	v3[#v3 + 1] = p
	if not flag then task.spawn(pump) end
end
return GiftCelebration