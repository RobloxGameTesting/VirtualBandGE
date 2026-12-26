local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_ReactiveUI = require(ReplicatedStorage:WaitForChild("VB_ReactiveUI"))
local SkinPreview = require(script.Parent.SkinPreview)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local BrowseCards = {}

local v = {}
local connection
function BrowseCards.later(fn)
	v[#v + 1] = fn
	connection = connection or RunService.Heartbeat:Connect(function()
		local startTime = os.clock()
		while #v > 0 and os.clock() - startTime < 0.005 do
			local success, result = pcall(table.remove(v, 1))
			if success then
				continue
			end
			warn("[VB Shop] picture: " .. tostring(result))
		end
		if #v == 0 then
			connection:Disconnect()
			connection = nil
		end
	end)
end

function BrowseCards.picture(instance)
	local lastSkinId, skinId, v2, still
	local function clear() -- 1 equivalent call inferred from this helper
		if still then
			still:destroy()
			still = nil
		end
		if v2 then
			v2:Destroy()
			v2 = nil
		end
	end
	instance.Destroying:Connect(clear)
	return function(data, p)
		if skinId == data.SkinId then return end
		skinId = data.SkinId
		BrowseCards.later(function()
			if skinId ~= data.SkinId or lastSkinId == skinId or not instance.Parent then return end
			lastSkinId = skinId
			clear() -- inferred equivalent call

			if data.Thumbnail then
				v2 = VB_UI.new("ImageLabel", instance, {
					Size = fromScale(1, 1),
					Image = data.Thumbnail,
					ScaleType = Enum.ScaleType.Fit,
				})
			else
				v2 = VB_UI.new("ViewportFrame", instance, { Size = fromScale(1, 1) })
				still = SkinPreview.still(v2, data, data.InstrumentType ~= "sticks" and p or nil)
			end
		end)
	end
end

function BrowseCards:fit(p, p2, yOffset)
	local v2 = math.max(1, math.floor((p + 10) / (p2 + 10)))
	local udim = fromOffset(10, 10)
	local udim2 = fromOffset(math.floor((p - (v2 - 1) * 10) / v2), yOffset)
	self.CellPadding = udim
	self.CellSize = udim2
end

local class = {}
class.__index = class
BrowseCards.CARD = { phone = 138, tablet = 176, pc = 184 }
function BrowseCards.itemCard(p, name, on)
	local card = VB_UI.card(p, { name = name, on = on, label = name })
	card.ClipsDescendants = true
	local self = setmetatable({ frame = card }, class)
	self.pic = VB_UI.new("Frame", card, {
		Name = "Picture",
		Position = fromOffset(1, 1),
		bg = "Sunk",
		radius = 11,
		ClipsDescendants = true,
	})
	self.title = VB_UI.text(card, "", "strong", { Name = "Title", TextTruncate = Enum.TextTruncate.AtEnd })
	self.sub = VB_UI.text(card, "", "caption", { Name = "Sub", tx = "Muted", TextTruncate = Enum.TextTruncate.AtEnd })
	self.price = VB_UI.new("Frame", card, { Name = "Price" })
	VB_UI.list(self.price, 5, true)
	self.coin = VB_UI.icon(self.price, "coin", 18, "Coin", { LayoutOrder = 1 })
	self.priceText = VB_UI.text(self.price, "", "strong", { LayoutOrder = 2 })
	self.robux = VB_UI.text(self.price, "", "caption", { LayoutOrder = 3, tx = "Muted" })
	self.badges = VB_UI.new("Frame", card, {
		Name = "Badges",
		Position = fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 24),
		ZIndex = 4,
	})
	VB_UI.list(self.badges, 4, true)
	self.key = ""
	self:layout()
	return self
end
function class:layout()
	local device = VB_UI.device
	local v2 = BrowseCards.CARD[device]
	local isPhone = device == "phone"
	local v3 = if isPhone then 80 else v2 - 78
	self.pic.Size = UDim2.new(1, -2, 0, v3)
	local title = self.title
	local title2 = self.title
	local udim = fromOffset(12, v3 + (isPhone and 6 or 8))
	local udim2 = UDim2.new(1, -24, 0, 20)
	title.Position = udim
	title2.Size = udim2
	local sub = self.sub
	local sub2 = self.sub
	sub.Position, sub2.Size = fromOffset(12, v3 + 27), UDim2.new(1, -24, 0, 18)
	self.sub.Visible = not isPhone
	local price = self.price
	local price2 = self.price
	local udim3 = fromOffset(12, v3 + (isPhone and 28 or 46))
	local udim4 = UDim2.new(1, -24, 0, 24)
	price.Position = udim3
	price2.Size = udim4
end

function class:update(data)
	local title = self.title
	local sub = self.sub
	title.Text, sub.Text = data.title, data.sub or ""
	local priceText = self.priceText
	local coin = self.coin
	priceText.Text, coin.Visible = data.price, data.coin == true
	self.robux.Text = data.robux or ""
	VB_UI.tag(self.priceText, "Tx", data.dim and "Muted" or "Text")
	local key = VB_UI.device .. (data.limited and "L" or "") .. (data.badge and data.badge[1] or "")
	self.badges.Position = data.price == "" and self.price.Position - fromOffset(2, -3) or fromOffset(8, 8)
	if key ~= self.key then
		self.key = key
		VB_UI.clear(self.badges)
		if data.badge then
			VB_UI.badge(self.badges, data.badge[1], data.badge[2], data.badge[3], {
				LayoutOrder = 1,
			})
		end
		if data.limited and (not data.badge or VB_UI.device ~= "phone") then
			VB_UI.badge(self.badges, "Limited", "Limited", "star", { LayoutOrder = 2 })
		end
	end
	self.frame:SetAttribute(
		"AccessibleName",
		data.title .. (data.price ~= "" and ", " .. data.price or "") .. (data.badge and ", " .. data.badge[1] or "")
	)
end
BrowseCards.BADGE = { equipped = { "Equipped", "accent", "check" }, owned = { "Owned", "good", "check" } }

BrowseCards.TILE = { w = 112, h = 98 }
function BrowseCards.finishTile(p, data, callback)
	local card = VB_UI.card(p, {
		name = data.SkinId,
		on = function() callback(data) end,
		label = data.FinishName or data.DisplayName,
	})
	local frame = VB_UI.new("Frame", card, {
		Name = "Picture",
		Position = fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -30),
		bg = "Sunk",
		radius = 9,
		ClipsDescendants = true,
	})
	VB_UI.text(card, data.FinishName or data.DisplayName, "caption", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -4),
		Size = UDim2.new(1, -12, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	BrowseCards.picture(frame)(data, { zoom = 2 })
	local frame2 = VB_UI.new("Frame", card, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -7, 0, 7),
		Size = fromOffset(22, 22),
		bg = "GoodBack",
		radius = "full",
		Visible = false,
		ZIndex = 4,
	})
	local icon = VB_UI.icon(frame2, "check", 14, "Good", {
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		ZIndex = 5,
	})
	local v2 = { frame = card }
	function v2.select(p2)
		VB_UI.selectCard(card, p2)
	end
	function v2.mark(p2)
		frame2.Visible = p2 ~= nil
		VB_UI.tag(frame2, "Bg", p2 == "equipped" and "Accent" or "GoodBack")
		VB_UI.tag(icon, "Ic", p2 == "equipped" and "OnAccent" or "Good")
		card:SetAttribute("AccessibleName", (data.FinishName or data.DisplayName) .. (p2 and ", " .. p2 or ""))
	end
	return v2
end

function BrowseCards.chip(p, accessibleName, onActivated, layoutOrder)
	local textButton = VB_UI.new("TextButton", p, {
		Name = "Chip_" .. accessibleName,
		Size = fromOffset(0, VB_UI.device == "pc" and 36 or 44),
		AutomaticSize = Enum.AutomaticSize.X,
		bg = "Raised",
		radius = "full",
		line = "LineSoft",
		LayoutOrder = layoutOrder,
		pad = { 14, 0 },
	})
	VB_UI.list(textButton, 6, true)
	local icon = VB_UI.icon(textButton, "check", 16, "Accent", { LayoutOrder = 1, Visible = false })
	VB_UI.text(textButton, accessibleName, "strong", { Name = "Label", LayoutOrder = 2 })
	textButton:SetAttribute("AccessibleName", accessibleName)
	local v2 = false
	VB_ReactiveUI.bind(textButton, function(_, p2)
		if not v2 then VB_UI.tag(textButton, "Bg", p2 and "RaisedHi" or "Raised") end
	end)
	textButton.Activated:Connect(onActivated)
	return textButton, function(visible)
		v2 = visible
		icon.Visible = visible
		VB_UI.tag(textButton, "Bg", visible and "AccentSoft" or "Raised")
		VB_UI.tag(textButton.UIStroke, "Ln", visible and "Accent" or "LineSoft")
		textButton:SetAttribute("Selected", visible or nil)
	end
end

function BrowseCards.strip(p, p2, p3, p4, list)
	local frame = VB_UI.new("Frame", p, {
		Name = "Strip",
		Size = UDim2.new(1, 0, 0, 68),
		bg = "Raised",
		radius = 12,
		line = "LineSoft",
	})
	VB_UI.icon(frame, p2, 26, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 16, 0.5, 0),
	})
	local v2 = if list then 150 else 0
	local frame2 = VB_UI.new("Frame", frame, {
		Position = fromOffset(56, 0),
		Size = UDim2.new(1, -72 - v2, 1, 0),
	})
	VB_UI.list(frame2, 1, false, { VerticalAlignment = Enum.VerticalAlignment.Center })
	local text = VB_UI.text(frame2, p3, "strong", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local para = VB_UI.para(frame2, p4, "caption", { LayoutOrder = 2 })
	local v3 = list
		and VB_UI.button(frame, {
			name = "StripButton",
			text = list[1],
			kind = list[3] or "normal",
			on = list[2],
			size = fromOffset(136, 44),
			props = { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0) },
		})
	return frame, text, para, v3
end

function BrowseCards.itemPage(p, p2, p3)
	local v2 = {}
	local frame = VB_UI.new("Frame", p, {
		Name = "ItemPage",
		Size = fromScale(1, 1),
		Visible = false,
	})
	v2.frame = frame
	VB_UI.iconButton(frame, "back", "Back", p3, { name = "BackButton" })
	local text = VB_UI.text(frame, "", "title", {
		Name = "ItemName",
		Position = fromOffset(56, 0),
		Size = UDim2.new(1, -56, 0, 28),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local text2 = VB_UI.text(frame, "", "caption", {
		Name = "ItemSub",
		Position = fromOffset(56, 27),
		Size = UDim2.new(1, -56, 0, 18),
		tx = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local frame2 = VB_UI.new("Frame", frame, { Name = "Holder", bg = "Sunk", radius = 12, ClipsDescendants = true })
	v2.holder = frame2
	local scroll = VB_UI.scroll(frame, {
		Name = "Info",
		pad = { 2, 2, 12, 10 },
	}, 12)
	v2.info = scroll
	local box = VB_UI.box(scroll, { Name = "Badges", LayoutOrder = 1 })
	VB_UI.list(box, 6, true, { Wraps = true })
	local frame3 = VB_UI.new("Frame", frame, { Name = "Foot", AnchorPoint = Vector2.new(0, 1) })
	local text3 = VB_UI.text(frame3, "", "body", {
		Name = "Balance",
		Size = UDim2.new(1, 0, 0, 22),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local frame4 = VB_UI.new("Frame", frame3, {
		Name = "Actions",
		AnchorPoint = Vector2.new(0, 1),
		Position = fromScale(0, 1),
	})
	v2.actions = frame4
	v2.rows = 1
	local lastText
	function v2.setHead(text4, text5, list)
		text.Text = text4
		text2.Text = text5
		local text6 = ""
		for _, item in ipairs(list) do
			text6 ..= item[1] .. "|"
		end
		if text6 ~= lastText then
			lastText = text6
			VB_UI.clear(box)
			for i, item in ipairs(list) do
				VB_UI.badge(box, item[1], item[2], item[3], { LayoutOrder = i })
			end
		end
	end

	function v2.say(text4, value)
		text3.Text = text4
		VB_UI.tag(text3, "Tx", value or "Muted")
	end

	local v3
	function v2.fit()
		if v2.rows .. (text3.Text ~= "" and "t" or "") ~= v3 then v2.layout() end
	end
	function v2.layout()
		local width = p2.width()
		local isPhone = VB_UI.device == "phone"
		local v4 = p2.stage.inRoom()
		local rowH = VB_UI.rowH() + 6
		local v5 = if text3.Text ~= "" then 26 else 0
		local v6 = math.max(0, v2.rows * (rowH + 8) - 8) + v5
		v3 = v2.rows .. (v5 > 0 and "t" or "")
		local v7 = if isPhone then 48 else 56
		local v8 = if v4 then 0 else math.floor(width * (isPhone and 0.44 or 0.5)) + 14
		frame2.Visible = not v4
		frame2.Position, frame2.Size = fromOffset(0, v7), UDim2.new(0, v8 - 14, 1, -v7)
		scroll.Position, scroll.Size = fromOffset(v8, v7), UDim2.new(1, -v8, 1, -v7 - v6 - 8)
		frame3.Position, frame3.Size = UDim2.new(0, v8, 1, 0), UDim2.new(1, -v8, 0, v6)
		frame4.Size = UDim2.new(1, 0, 0, v6 - v5)
		local infoWidth = width - v8
		v2.rowH = rowH
		v2.infoWidth = infoWidth
	end
	return v2
end

function BrowseCards.facts(p, list)
	VB_UI.clear(p)
	for i, item in ipairs(list) do
		local frame = VB_UI.new("Frame", p, { LayoutOrder = i })
		VB_UI.text(frame, item[1], "caption", { Size = UDim2.new(1, 0, 0, 18), tx = "Muted" })
		VB_UI.text(frame, item[2], "strong", {
			Position = fromOffset(0, 18),
			Size = UDim2.new(1, 0, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end
end

function BrowseCards.popup(data)
	local screen, root = VB_UI.screen({ name = data.name, layer = 58 })
	screen.Enabled = false
	if data.scrim ~= false then
		VB_UI.new("TextButton", root, {
			Name = "Scrim",
			AnchorPoint = Vector2.one / 2,
			Position = fromScale(0.5, 0.5),
			Size = fromScale(3, 3),
			bg = "Scrim",
			BackgroundTransparency = 0.4,
			Selectable = false,
		})
	end
	local frame = VB_UI.new("Frame", root, {
		Name = "Card",
		AnchorPoint = Vector2.one / 2,
		Position = fromScale(0.5, 0.5),
		Size = fromOffset(data.width or 420, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		bg = "Surface",
		radius = 16,
		line = "Line",
		pad = { 18, 14 },
		Active = true,
		ZIndex = 2,
	})
	VB_UI.shadow(frame, 10, 30, 0.4)
	local uiScale = VB_UI.new("UIScale", frame, {})
	VB_UI.list(frame, 10)
	local frame2 = VB_UI.new("Frame", frame, {
		Name = "Head",
		Size = UDim2.new(1, 0, 0, 44),
		LayoutOrder = 1,
	})
	VB_UI.icon(frame2, data.icon, 24, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = fromScale(0, 0.5),
	})
	local text = VB_UI.text(frame2, data.title, "heading", {
		Position = fromOffset(34, 0),
		Size = UDim2.new(1, -84, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local v2 = { gui = screen, root = root, card = frame, title = text }
	VB_UI.iconButton(frame2, "close", "Close", function()
		v2.show(false)
		if v2.closed then v2.closed() end
	end, {
		props = { AnchorPoint = Vector2.new(1, 0.5), Position = fromScale(1, 0.5) },
	})
	v2.body = VB_UI.box(frame, { Name = "Body", LayoutOrder = 2 })
	VB_UI.list(v2.body, 10)
	function v2.isOpen()
		return screen.Enabled
	end
	function v2.show(enabled)
		if enabled == screen.Enabled then return end
		screen.Enabled = enabled
		if enabled then
			uiScale.Scale = 0.92
			VB_UI.motion.to(uiScale, 0.22, { Scale = 1 })
		end
	end
	return v2
end

function BrowseCards.duration(ms): string
	ms = math.max(0, math.floor(ms))
	local v2 = ms // 86400
	local v3 = ms % 86400 // 3600
	local v4 = ms % 3600 // 60
	if v2 > 0 then return ("%dd %dh"):format(v2, v3) end
	if v3 > 0 then return ("%dh %dm"):format(v3, v4) end
	return ("%dm"):format(math.max(v4, 1))
end
return BrowseCards