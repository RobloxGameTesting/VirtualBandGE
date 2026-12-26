local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_DrumShop = require(ReplicatedStorage:WaitForChild("VB_DrumShop"))
local VB_EconomyConfig = require(ReplicatedStorage:WaitForChild("VB_EconomyConfig"))
local Window = require(ReplicatedStorage:WaitForChild("VB_UI"):WaitForChild("Window"))
local ShopState = require(script.Parent.Parent:WaitForChild("VB_ShopClient"):WaitForChild("ShopState"))
local Ui = require(script.Parent.Ui)
local kit = Ui.kit
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

local Locks = { wallet = ShopState }
local v = {
	kit = "Ready kit",
	colour = "Colours",
	finish = "Finish",
	two = "Two colours",
	head = "Head art",
	part = "Part",
}

function Locks.of(p)
	if not VB_EconomyConfig.Enabled then return {}, 0 end
	return VB_DrumShop.locked(ShopState.drums, p)
end
function Locks.item(thing)
	return VB_EconomyConfig.Enabled and VB_DrumShop.lock(ShopState.drums, thing) or nil
end

local entries = {}
local function drawTag(data) -- 2 equivalent calls inferred from this helper
	local item = Locks.item(data.thing)
	data.frame.Visible = item ~= nil
	if item then data.label.Text = kit.commas(item.price) end
end
function Locks.tag(p, thing, options)
	local frame = kit.new("Frame", p, {
		Name = "Lock",
		Position = fromOffset(3, 3),
		Size = fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		bg = "Back",
		radius = "full",
		pad = { 6, 0 },
		ZIndex = 5,
	})
	kit.list(frame, 3, true)
	kit.icon(frame, "lock", 12, "Coin", { LayoutOrder = 1, ZIndex = 5 })
	local text = kit.text(frame, "", "caption", { LayoutOrder = 2, tx = "Coin", ZIndex = 5 })
	for k, v2 in pairs(options or {}) do
		frame[k] = v2
	end
	local v2 = { frame = frame, label = text, thing = thing }
	entries[#entries + 1] = v2
	drawTag(v2) -- inferred equivalent call

	return frame
end
ShopState.on("drums", function()
	for i = #entries, 1, -1 do
		if entries[i].frame:IsDescendantOf(game) then
			drawTag(entries[i]) -- inferred equivalent call
		else
			table.remove(entries, i)
		end
	end
end)

function Locks.ask(p, data)
	local v2, v3 = Locks.of(p)
	if #v2 == 0 then
		data.after()
		return
	end
	if not ShopState.loaded then
		Ui.toast("Your coins are still loading. Try again in a moment.", true)
		return
	end
	local v4 = v3 - ShopState.balance
	local dialog
	local function mine(): boolean -- 1 equivalent call inferred from this helper
		return dialog ~= nil and Window.dialogFrame == dialog
	end
	local buttons = { { "Cancel", "ghost" } }
	if data.other then buttons[2] = { data.other[1], "secondary", data.other[2] } end
	buttons[#buttons + 1] = {
		#v2 == 1 and data.buy:gsub(" all", "") or data.buy,
		"primary",
		function(_, callback)
			if v3 > ShopState.balance then
				callback(("You need %s more Greed Coins."):format(kit.commas(v3 - ShopState.balance)))
				return false
			end
			local buyDrums, v5 = ShopState.buyDrums(v2, v3)
			if not buyDrums then
				callback(v5)
				return false
			end
			Ui.toast("Purchased!")
			task.defer(function() Locks.ask(p, data) end)
		end,
	}
	dialog = kit.dialog({
		title = #v2 == 1 and "One thing here is locked" or ("%d things here are locked"):format(#v2), width = 560,
		text = ("Total: %s Greed Coins. You have %s%s."):format(
			kit.commas(v3),
			kit.commas(ShopState.balance),
			v4 > 0 and ", you need " .. kit.commas(v4) .. " more" or ""
		),
		build = function(p2)
			local v5 = kit.rowH() + 4
			local scroll = kit.scroll(p2, {
				Name = "Locked",
				Size = UDim2.new(1, 0, 0, math.min(#v2, kit.device == "phone" and 3 or 7) * (v5 + 4)),
			}, 4)
			for i, v6 in ipairs(v2) do
				local frame = kit.new("Frame", scroll, {
					Name = "Row",
					Size = UDim2.new(1, -8, 0, v5),
					LayoutOrder = i,
					bg = "Raised",
					radius = 9,
				})
				kit.icon(frame, "lock", 16, "Muted", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 10, 0.5, 0),
				})
				kit.text(frame, v6.name, "strong", {
					Position = fromOffset(34, 3),
					Size = UDim2.new(1, -170, 0, 20),
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
				kit.text(
					frame,
					v6.kind == "kit" and "Ready kit, with everything it uses" or v[v6.kind] .. "  ·  " .. v6.rarity,
					"caption",
					{
						Position = fromOffset(34, 23),
						Size = UDim2.new(1, -170, 0, 16),
						tx = "Muted",
						TextTruncate = Enum.TextTruncate.AtEnd,
					}
				)
				kit.button(frame, {
					name = "Buy_" .. v6.id,
					text = kit.commas(v6.price),
					icon = "coin",
					size = fromOffset(118, v5 - 6),
					disabled = v6.price > ShopState.balance,
					props = {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -5, 0.5, 0),
					},
					on = function()
						task.spawn(function()
							local buyDrums, v7 = ShopState.buyDrums({ v6 }, v6.price)
							Ui.toast(buyDrums and v6.name .. " is yours!" or v7, not buyDrums)
							if mine() then -- inferred equivalent call
								Ui.closeDialog()
								Locks.ask(p, data)
							end
						end)
					end,
				})
			end
		end, buttons = buttons,
	})
end
return Locks