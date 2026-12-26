local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_OutfitConfig = require(ReplicatedStorage:WaitForChild("VB_OutfitConfig"))
local VB_OutfitCompose = require(ReplicatedStorage:WaitForChild("VB_OutfitCompose"))
local new = VB_UI.new

local UiParts = {}

local v = {
	UNKNOWN_ITEM = "That item was not found.",
	UNSUPPORTED = "That kind of item can not be worn here.",
	LOOKUP_FAILED = "Roblox could not be reached. Try again in a moment.",
	BAD_ITEM = "That item is not valid.",
	TOO_MANY_ITEMS = ("An outfit can hold up to %d items."):format(VB_OutfitConfig.MaxItemsPerOutfit),
	TOO_MANY_ACCESSORIES = ("An avatar can wear up to %d accessories."):format(VB_OutfitConfig.MaxAccessories),
	NOT_ON_SALE = "This item is not on sale right now.",
}
function UiParts.messageFor(key)
	return v[key] or "Something went wrong."
end
function UiParts.toast(cx, level)
	VB_UI.toast(tostring(cx or ""), level and "bad" or nil)
end
function UiParts.niceType(value)
	return (tostring(value or "Item"):gsub("(%l)(%u)", "%1 %2"))
end

function UiParts.picture(card, t, id, options)
	local v2 = {
		Name = "Picture",
		bg = "Sunk",
		radius = 9,
		Image = VB_OutfitCompose.thumb(t, id, 150),
		ScaleType = Enum.ScaleType.Fit,
	}
	for k, v3 in pairs(options or {}) do
		v2[k] = v3
	end
	return new("ImageLabel", card, v2)
end

function UiParts.mosaic(p, list, options)
	local v2 = { Name = "Pictures", bg = "Sunk", radius = 9, ClipsDescendants = true }
	for k, v3 in pairs(options or {}) do
		v2[k] = v3
	end
	local frame = new("Frame", p, v2)
	new("UIGridLayout", frame, {
		CellPadding = UDim2.fromOffset(2, 2),
		CellSize = UDim2.new(0.5, -1, 0.5, -1),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for i = 1, math.min(4, #list) do
		new("ImageLabel", frame, {
			Image = VB_OutfitCompose.thumb(list[i].t, list[i].id, 150),
			ScaleType = Enum.ScaleType.Fit,
			LayoutOrder = i,
		})
	end
	return frame
end

function UiParts.thumbs(p, list, callback, p2)
	local v2 = p2.AutomaticSize and VB_UI.box(p, p2) or VB_UI.scroll(p, p2)
	new("UIGridLayout", v2, {
		CellPadding = UDim2.fromOffset(8, 8),
		CellSize = UDim2.fromOffset(72, 72),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for i, item in ipairs(list) do
		local card = VB_UI.card(v2, {
			label = item.name or "Item",
			on = function() task.spawn(callback, item) end,
			props = { LayoutOrder = i },
		})
		UiParts.picture(card, item.t, item.id, {
			Size = UDim2.new(1, -8, 1, -8),
			Position = UDim2.fromOffset(4, 4),
		})
	end
	return v2
end

local v2 = 600
local fits = {}
function UiParts.setWidth(width)
	v2 = width
	for i = #fits, 1, -1 do
		if fits[i]() == false then table.remove(fits, i) end
	end
end

function UiParts.grid(p, data, p2)
	local scroll = VB_UI.scroll(p, p2)
	VB_UI.pad(scroll, { 2, 2, 8, 8 })
	local uiGridLayout = new("UIGridLayout", scroll, {
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local function fit()
		if not scroll:IsDescendantOf(game) then return false end
		local v3 = (data.width or v2) - (data.inset or 0) - 18
		local v4 = VB_UI.device == "phone" and math.min(data.min, 104) or data.min
		local v5 = math.max(2, (v3 + 10) // (v4 + 10))
		local v6 = (v3 - (v5 - 1) * 10) // v5
		uiGridLayout.CellSize = UDim2.fromOffset(v6, v6 + data.foot)
	end
	fits[#fits + 1] = fit
	fit()
	return scroll
end

function UiParts.card(p, data)
	local card = VB_UI.card(p, {
		name = data.name,
		label = data.title,
		on = data.on,
		props = {
			LayoutOrder = data.order or 0,
		},
	})
	local foot = data.foot or 52
	local frame = new("Frame", card, {
		Name = "Area",
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -foot - 4),
	})
	local text = VB_UI.text(card, data.title, "caption", {
		Name = "Title",
		Position = UDim2.new(0, 9, 1, -foot + 5),
		Size = UDim2.new(1, -16, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	text.FontFace = VB_UI.font("body", "Bold")
	VB_UI.text(card, data.sub or "", "caption", {
		Name = "Sub",
		tx = data.subTx or "Muted",
		Position = UDim2.new(0, 9, 1, -foot + 25),
		Size = UDim2.new(1, -16, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	return card, frame
end

function UiParts.choices(p, list, callback, callback2, p2)
	local box = VB_UI.box(p, p2)
	VB_UI.list(box, 8, true, { Wraps = true })
	local result = {}
	for i, item in ipairs(list) do
		result[item[1]] = VB_UI.button(box, {
			text = item[2],
			size = UDim2.fromOffset(utf8.len(item[2]) * 9 + 34, VB_UI.rowH()),
			props = { LayoutOrder = i },
			on = function() callback2(item[1]) end,
		})
	end
	local function show()
		for k, v3 in pairs(result) do
			VB_UI.setButton(v3, {
				kind = callback(k) and "primary" or "normal",
			})
		end
	end
	show()
	return show, box, result
end

return UiParts