local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local OutfitState = require(script.Parent.OutfitState)
local UiParts = require(script.Parent.UiParts)
local fromOffset = UDim2.fromOffset

local CartPane = {}
CartPane.__index = CartPane

local function keyOf(p) -- 6 equivalent calls inferred from this helper
	return p.t .. ":" .. p.id
end

function CartPane.statusOf(data, p): string
	if p == true then return "owned" end
	if data.limited then return "limited" end
	if data.saleKnown and not data.forSale then return "offsale" end
	if type(data.price) == "number" then return if data.price == 0 then "free" else "buy" end
	return "unknown"
end

function CartPane.new(p, options)
	local object = setmetatable({}, CartPane)
	object.cb = options or {}
	object.owned = {}
	object.token = 0
	object.checking = false
	local rowH = VB_UI.rowH()
	local v = if VB_UI.device == "phone" then 100 else 118
	local frame = VB_UI.new("Frame", p, {
		Name = "CartPane",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	object.root = frame
	object.summary = VB_UI.text(frame, "", "body", {
		tx = "Muted",
		Size = UDim2.new(1, -140, 0, rowH),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	VB_UI.button(frame, {
		text = "Check again",
		icon = "refresh",
		size = fromOffset(146, rowH),
		props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
		on = function() object:checkOwned(true) end,
	})
	object.list = VB_UI.scroll(frame, {
		Name = "List",
		Position = fromOffset(0, rowH + 8),
		Size = UDim2.new(1, 0, 1, -rowH - v - 18),
		pad = { 2, 2 },
	}, 6)
	object.empty = VB_UI.empty(frame, "cart", "The cart is empty", "Try items on: they show up here with their prices.")
	object.empty.Position = fromOffset(0, rowH + 8)

	local frame2 = VB_UI.new("Frame", frame, {
		Name = "Foot",
		bg = "Raised",
		radius = 12,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, v),
		pad = { 14, 10 },
	})
	object.total = VB_UI.text(frame2, "", "heading", {
		Name = "Total",
		Size = UDim2.new(1, 0, 0, 24),
	})
	object.note = VB_UI.para(frame2, "", "caption", {
		Name = "Note",
		Position = fromOffset(0, 24),
		Size = UDim2.new(1, -350, 1, -24),
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local frame3 = VB_UI.new("Frame", frame2, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = fromOffset(338, rowH + 4),
	})
	VB_UI.list(frame3, 8, true)
	object.saveBtn = VB_UI.button(frame3, {
		name = "SaveToRoblox",
		text = "Save to Roblox",
		size = UDim2.new(0.5, -4, 1, 0),
		props = { LayoutOrder = 1 },
		on = function()
			local v2 = {}
			local count = 0
			for _, item in ipairs(OutfitState.items) do
				if object.owned[keyOf(item)] == true then -- inferred equivalent call
					v2[#v2 + 1] = item
				else
					count += 1
				end
			end
			object.cb.onSave(v2, count)
		end,
	})
	object.buyAllBtn = VB_UI.button(frame3, {
		name = "BuyAll",
		text = "Buy all",
		icon = "cart",
		kind = "primary",
		size = UDim2.new(0.5, -4, 1, 0),
		props = { LayoutOrder = 2 },
		on = function() object.cb.onBuyAll() end,
	})

	OutfitState.on("items", function()
		object:render()
		if object.root.Visible then object:checkOwned(false) end
	end)
	OutfitState.on("purchase", function(p2)
		if type(p2) == "table" and p2.owned then object:checkOwned(true) end
	end)
	object:render()
	return object
end

function CartPane:checkOwned(player)
	local entries = OutfitState.entries()
	local flag = false
	for _, item in ipairs(OutfitState.items) do
		if player or self.owned[keyOf(item)] == nil then -- inferred equivalent call
			flag = true
		end
	end
	if not flag or #entries == 0 then return end
	self.token += 1
	local token = self.token
	self.checking = true
	self:render()
	task.spawn(function()
		local result
		for _ = 1, 3 do
			result = OutfitState.call("RequestOutfitOwnedList", entries)
			if result.ok or result.code ~= "TOO_FAST" then
				break
			end
			task.wait(1.6)
		end
		if token ~= self.token then return end
		self.checking = false
		if result.ok and type(result.owned) == "table" then
			for k, v in pairs(result.owned) do
				if type(k) == "string" and type(v) == "boolean" then self.owned[k] = v end
			end
		end
		self:render()
		if self.cb.onOwnedChanged then self.cb.onOwnedChanged() end
	end)
end

function CartPane.isOwned(player, p)
	return player.owned[keyOf(p)] -- inferred equivalent call
end

local v = {
	owned = { "OWNED", "good", "check" }, free = { "FREE", "info", "gift" }, limited = { "LIMITED", "muted", "star" },
	offsale = { "OFF SALE", "muted", "lock" }, unknown = { "PRICE NOT SHOWN", "muted", "help" },
}
function CartPane:addRow(data, i)
	local v2 = self.owned[keyOf(data)] -- inferred equivalent call
	local status = CartPane.statusOf(data, v2)
	local frame = VB_UI.new("Frame", self.list, {
		Name = keyOf(data), -- inferred equivalent call
		Size = UDim2.new(1, -8, 0, 64),
		LayoutOrder = i,
		bg = "Raised",
		radius = 12,
	})
	UiParts.picture(frame, data.t, data.id, {
		Position = fromOffset(8, 8),
		Size = fromOffset(48, 48),
	})
	local frame2 = VB_UI.new("Frame", frame, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	VB_UI.list(frame2, 8, true, { HorizontalAlignment = Enum.HorizontalAlignment.Right })
	if status == "buy" then
		VB_UI.text(frame2, "R$ " .. data.price, "strong", { Name = "Price", LayoutOrder = 1 })
	else
		VB_UI.badge(frame2, v[status][1], v[status][2], v[status][3], { LayoutOrder = 1 })
	end
	if status == "buy" or status == "free" then
		VB_UI.button(frame2, {
			name = "Buy",
			text = status == "free" and "Get" or "Buy",
			size = fromOffset(76, 44),
			props = { LayoutOrder = 2 },
			on = function() self.cb.onBuyOne(data) end,
		})
	end
	VB_UI.iconButton(frame2, "close", "Take off " .. tostring(data.name), function()
		self.cb.onRemove(data)
	end, {
		name = "Remove",
		kind = "quiet",
		props = { LayoutOrder = 3 },
	})
	VB_UI.text(frame, data.name, "strong", {
		Position = fromOffset(68, 10),
		Size = UDim2.new(1, -330, 0, 22),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	VB_UI.text(
		frame,
		UiParts.niceType(data.typeName) .. (v2 == nil and self.checking and " · checking..." or ""),
		"caption",
		{
			tx = "Muted",
			Position = fromOffset(68, 32),
			Size = UDim2.new(1, -330, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
	)
end

function CartPane:render()
	VB_UI.clear(self.list)
	local items = OutfitState.items
	self.empty.Visible = #items == 0
	local total = 0
	local count = 0
	local count2 = 0
	local count3 = 0
	local count4 = 0
	for i, item in ipairs(items) do
		self:addRow(item, i)
		local status = CartPane.statusOf(item, self.owned[keyOf(item)]) -- inferred equivalent call
		if status == "owned" then
			count2 += 1
		elseif status == "buy" then
			count += 1
			total += item.price
		elseif status == "free" then
			count3 += 1
		else
			count4 += 1
		end
	end
	self.summary.Text = #items == 0 and "" or ("%d item%s · %d owned · %d to buy%s%s"):format(
		#items,
		#items == 1 and "" or "s",
		count2,
		count,
		count3 > 0 and " · " .. count3 .. " free" or "",
		self.checking and " · checking..." or ""
	)
	self.total.Text = count > 0 and ("Total to buy: R$ %d"):format(total) or "Nothing to buy"
	local note = self.note
	local v2 = count4 > 0 and count4 .. " can not be bought here (Limited / off sale). " or ""
	note.Text = v2
		.. "Paid in Robux in Roblox's own window, never in Greed Coins. Save to Roblox only keeps owned items."
	VB_UI.setButton(self.buyAllBtn, {
		text = count > 0 and "Buy all  R$" .. total or "Buy all",
		disabled = count == 0,
	})
	VB_UI.setButton(self.saveBtn, {
		disabled = count2 == 0 and #items > 0,
	})
end

function CartPane:show()
	self.root.Visible = true
	self:render()
	self:checkOwned(false)
end
function CartPane:hide()
	self.root.Visible = false
end

return CartPane