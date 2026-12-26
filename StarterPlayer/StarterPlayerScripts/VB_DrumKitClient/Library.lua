local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumKitBuilder = require(ReplicatedStorage:WaitForChild("VB_DrumKitBuilder"))
local KitState = require(script.Parent.KitState)
local Ui = require(script.Parent.Ui)
local Thumbs = require(script.Parent.Thumbs)
local Locks = require(script.Parent.Locks)

local Library = {}

local v = {
	{ -2.9, -4.4 },
	{ 2.9, -4.7 },
	{ -4.4, -3.5 },
	{ 4.4, -3.4 },
	{ 0, -5.3 },
	{ 5.9, -4 },
	{ -5.9, -3.2 },
	{ 6.6, -1.6 },
	{ -6.8, -1 },
	{ 1.4, -6.3 },
	{ -1.4, -6.3 },
}
local v2 = {
	kick = {
		{ 0.2, -3.4 },
		{ -1.8, -3.7 },
		{ 1.8, -3.7 },
		{ -5, -4 },
		{ 5, -4 },
	}, snare = { { -2.1, -1.2 }, { -4.2, 0.6 }, { 4.2, 0.9 }, { -5.6, -0.8 } },
	tom = {
		{ -1, -3.7 },
		{ 1.2, -3.7 },
		{ -3, -3.3 },
		{ 3.2, -3.1 },
		{ -4.6, -2.6 },
		{ 0.1, -5 },
	}, floortom = { { 2.7, -0.9 }, { 4.9, 0.8 }, { -4.6, 0.8 }, { 5, -1.9 } },
	hihat = {
		{ -4.6, -1.4 },
		{ 3.7, -2.6 },
		{ -6, -0.6 },
	}, ride = { { 4.3, -1.5 }, { 3.5, -3.2 }, { -4.6, -3 } },
	percussion = { { 1.65, -2.3 }, { -0.9, -3 }, { -3, -3 }, { 3.2, -2.4 }, { 4.4, -0.4 }, { -3.6, -0.2 } },
	pedal = {
		{ 0.23, -2.05 },
		{ -1.4, -2.4 },
		{ 1.4, -2.4 },
		{ -4.6, -0.6 },
	}, stand = {
		{ 0, -4.6 },
		{ -5, -3 },
		{ 5, -3 },
	}, throne = { { 0, 0 } },
}
local v3 = { tom = 14, snare = 4, floortom = 2, crash = 10, ride = 9, splash = 10, china = 14, fx = 10 }

function Library.freeSpot(node, key)
	local v4 = VB_DrumKits.MODEL[key]
	local size = VB_DrumKitBuilder.size({ m = key, s = 1, d = 1 })
	local function free(p, p2): boolean
		for _, child in ipairs(node.c) do
			if VB_DrumKits.MODEL[child.m] and math.abs(child.p[2] - v4.y) < 1.3 then
				local v5 = (size + VB_DrumKitBuilder.size(child)) * 0.72
				if (child.p[1] - p) ^ 2 + (child.p[3] - p2) ^ 2 < v5 * v5 then return false end
			end
		end
		return true
	end
	for _, v5 in ipairs(v2[v4.cat] or v) do
		if free(v5[1], v5[2]) then return v5[1], v5[2] end
	end
	for i = 4, 9 do
		for j = 0, 18 do
			local v5 = (j % 2 == 0 and 1 or -1) * math.ceil(j / 2) * 0.33
			local v6 = math.floor(math.sin(v5) * i * 10) / 10
			local v7 = math.floor(-math.cos(v5) * i * 10) / 10
			if v7 < 6 and free(v6, v7) then return v6, v7 end
		end
	end
	return 0, -5
end

function Library.add(id)
	local v4 = VB_DrumKits.MODEL[id]
	if v4.cat == "throne" then
		for _, child in ipairs(KitState.kit.c) do
			if VB_DrumKits.MODEL[child.m] and VB_DrumKits.MODEL[child.m].cat == "throne" then
				KitState.edit(function() child.m = id end)
				KitState.select(child.u)
				return
			end
		end
	end
	if #KitState.kit.c >= VB_DrumKits.MAX_PARTS then
		Ui.toast(("A kit holds up to %d parts."):format(VB_DrumKits.MAX_PARTS), true)
		return
	end
	local u
	KitState.edit(function(node)
		local freeSpot, v5 = Library.freeSpot(node, id)
		local part = VB_DrumKits.newPart(node, id, freeSpot, v5)
		part.r[1] = v3[v4.cat] or 0
		for _, child in ipairs(node.c) do
			local cat = VB_DrumKits.MODEL[child.m] and VB_DrumKits.MODEL[child.m].cat
			if VB_DrumKits.DRUMS[v4.cat] and (cat == "tom" or cat == "floortom" or cat == "kick") and not part.sc then
				for _, v6 in ipairs({ "sc", "s2", "tm", "f", "rc", "nt", "lc" }) do
					part[v6] = child[v6]
				end
			end
			if child.hw and not part.hw and v4.cat ~= "throne" then part.hw = child.hw end
		end
		u = part.u
		node.c[#node.c + 1] = part
		VB_DrumKits.fillKeys(node)
	end)
	KitState.select(u)
	local item = Locks.item("p:" .. id)
	Ui.toast(
		item and ("Trying %s. It costs %s Greed Coins to keep."):format(v4.name, Ui.kit.commas(item.price))
			or v4.name .. " added"
	)
end

function Library.build(p)
	local frame = Ui.frame(p, { Size = UDim2.new(1, 0, 0, 24) })
	Ui.text(frame, "Parts", "strong", "Text", { Size = UDim2.fromScale(0.5, 1) })
	local text = Ui.text(frame, "", "caption", "Accent", {
		Size = UDim2.fromScale(0.5, 1),
		Position = UDim2.fromScale(0.5, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local v4 = if Ui.touch then 44 else 38
	local scroll = Ui.scroll(p, {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 0, v4 + 6),
	}, true)
	Ui.list(scroll, 4, true, { VerticalAlignment = Enum.VerticalAlignment.Top })
	local scroll2 = Ui.scroll(p, {
		Position = UDim2.fromOffset(0, 38 + v4),
		Size = UDim2.new(1, 0, 1, -(38 + v4)),
	})
	Ui.list(scroll2, 6)
	Ui.pad(scroll2, 0, 0, 8, 10)
	for i, cat in ipairs(VB_DrumKits.CATS) do
		local heading = Ui.heading(scroll2, cat[2], i * 2)
		local frame2 = Ui.frame(scroll2, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = i * 2 + 1,
		})
		Ui.new("UIGridLayout", frame2, {
			CellSize = UDim2.new(0.5, -3, 0, 98),
			CellPadding = UDim2.fromOffset(6, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		for _, model in ipairs(VB_DrumKits.MODELS) do
			if model.cat == cat[1] then
				local v5 = model
				local card = Ui.card(frame2, "Add " .. model.name, function() Library.add(v5.id) end, {
					LayoutOrder = model.order,
				})
				local viewportFrame = Ui.new("ViewportFrame", card, {
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.new(1, -8, 1, -28),
				})
				Thumbs.model(viewportFrame, model.id)
				Locks.tag(card, "p:" .. model.id)
				Ui.text(card, model.name, "caption", "Text", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 3, 1, -4),
					Size = UDim2.new(1, -6, 0, 18),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			end
		end
		Ui.button(scroll, Ui.words(cat[2]), "secondary", UDim2.fromOffset(#cat[2] * 9 + 26, v4), function()
			scroll2.CanvasPosition = Vector2.new(
				0,
				heading.AbsolutePosition.Y - scroll2.AbsolutePosition.Y + scroll2.CanvasPosition.Y
			)
		end, { LayoutOrder = i })
	end
	local function show() -- 2 equivalent calls inferred from this helper
		local v5 = KitState.kit and #KitState.kit.c or 0
		text.Text = ("%d / %d"):format(v5, VB_DrumKits.MAX_PARTS)
		text.TextColor3 = VB_DrumKits.MAX_PARTS <= v5 and Ui.C.live or Ui.C.amber
	end
	KitState.on("kit", function(p2)
		if not p2 then
			show() -- inferred equivalent call
		end
	end)
	show() -- inferred equivalent call
end

return Library