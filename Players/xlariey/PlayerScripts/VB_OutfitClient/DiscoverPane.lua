local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local OutfitState = require(script.Parent.OutfitState)
local UiParts = require(script.Parent.UiParts)

local DiscoverPane = {}
DiscoverPane.__index = DiscoverPane

function DiscoverPane.new(p, options)
	local object = setmetatable({
		cb = options or {},
		busy = false,
	}, DiscoverPane)
	local rowH = VB_UI.rowH()
	object.root = VB_UI.new("Frame", p, {
		Name = "DiscoverPane",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	VB_UI.text(object.root, "Outfits players posted. Share one of yours to post it here.", "body", {
		tx = "Muted",
		Size = UDim2.new(1, -130, 0, rowH),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	VB_UI.button(object.root, {
		text = "Refresh",
		icon = "refresh",
		size = UDim2.fromOffset(120, rowH),
		props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0) },
		on = function() object:refresh() end,
	})
	object.list = UiParts.grid(object.root, { min = 140, foot = 52 }, {
		Name = "List",
		Position = UDim2.fromOffset(0, rowH + 10),
		Size = UDim2.new(1, 0, 1, -rowH - 10),
	})
	return object
end

function DiscoverPane:status(p, p2, p3)
	if self.note then
		self.note:Destroy()
		self.note = nil
	end
	if p then
		self.note = VB_UI.empty(self.root, p, p2, p3)
		self.note.Position = UDim2.fromOffset(0, VB_UI.rowH() + 10)
	end
end

local function ago(t) -- 1 equivalent call inferred from this helper
	local v = math.max(0, os.time() - (t or 0))
	if v < 3600 then return math.max(1, v // 60) .. " min ago" end
	if v < 86400 then return v // 3600 .. " h ago" end
	return v // 86400 .. " d ago"
end

function DiscoverPane:draw(list)
	VB_UI.clear(self.list)
	if #list == 0 then
		self:status("users", "Nothing posted yet", "Be the first: share an outfit, then post it to Discover.")
		return
	end
	self:status()
	for i, item in ipairs(list) do
		local card, v = UiParts.card(self.list, {
			name = "D_" .. item.code,
			title = item.name,
			sub = (item.mine and "by you" or "by " .. item.ownerName) .. " · " .. ago(item.t), -- inferred equivalent call
			order = i,
			on = function()
				if self.cb.onOpen then self.cb.onOpen(item) end
			end,
		})
		UiParts.mosaic(v, item.items, { Size = UDim2.fromScale(1, 1) })
		if item.mine then
			VB_UI.badge(card, "YOURS", "accent", "user", { Position = UDim2.fromOffset(10, 10) })
		end
	end
end

function DiscoverPane:refresh()
	if self.busy then return end
	self.busy = true
	VB_UI.clear(self.list)
	self:status("clock", "Loading...")
	task.spawn(function()
		local result
		for _ = 1, 3 do
			result = OutfitState.call("RequestOutfitDiscoverList")
			if result.ok or result.code ~= "TOO_FAST" then
				break
			end
			task.wait(1.5)
		end
		self.busy = false
		if not result.ok then
			self:status("warn", "Could not load", result.message or "Press Refresh to try again.")
			return
		end
		self.loadedAt = os.clock()
		self:draw(type(result.list) == "table" and result.list or {})
	end)
end

function DiscoverPane:show()
	self.root.Visible = true
	if not self.loadedAt or os.clock() - self.loadedAt > 60 then self:refresh() end
end
function DiscoverPane:hide()
	self.root.Visible = false
end

return DiscoverPane