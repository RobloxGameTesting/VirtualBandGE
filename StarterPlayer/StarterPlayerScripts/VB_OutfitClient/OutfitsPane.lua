local VB_UI = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_UI"))
local OutfitState = require(script.Parent.OutfitState)
local UiParts = require(script.Parent.UiParts)
local fromOffset = UDim2.fromOffset

local OutfitsPane = {}
OutfitsPane.__index = OutfitsPane

local v = {
	{ id = "new", label = "Newest" },
	{ id = "old", label = "Oldest" },
	{ id = "az", label = "A-Z" },
}
function OutfitsPane.new(p, options)
	local object = setmetatable({
		cb = options or {},
		sortIndex = 1,
		folder = "\0all",
	}, OutfitsPane)
	local rowH = VB_UI.rowH()
	object.root = VB_UI.new("Frame", p, {
		Name = "OutfitsPane",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	local frame = VB_UI.new("Frame", object.root, { Name = "Bar", Size = UDim2.new(1, 0, 0, rowH) })
	object.counter = VB_UI.text(frame, "", "body", {
		tx = "Muted",
		Size = UDim2.new(1, -470, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local frame2 = VB_UI.new("Frame", frame, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = fromOffset(0, rowH),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	VB_UI.list(frame2, 8, true)
	VB_UI.button(frame2, {
		text = "Use a code",
		icon = "download",
		size = fromOffset(144, rowH),
		props = { LayoutOrder = 1 },
		on = function() object.cb.onImport() end,
	})
	VB_UI.button(frame2, {
		text = "Roblox outfits",
		icon = "user",
		size = fromOffset(168, rowH),
		props = { LayoutOrder = 2 },
		on = function() object.cb.onRoblox() end,
	})
	VB_UI.button(frame2, {
		name = "Sort",
		text = v[1].label,
		icon = "down",
		size = fromOffset(120, rowH),
		props = { LayoutOrder = 3 },
		on = function(p2)
			local v2 = {}
			for i, v3 in ipairs(v) do
				v2[i] = {
					v3.label,
					i == object.sortIndex and "check" or nil,
					nil,
					function()
						object.sortIndex = i
						VB_UI.setButton(p2, { text = v3.label })
						object:render()
					end,
				}
			end
			VB_UI.menu(p2, v2)
		end,
	})
	object.list = UiParts.grid(object.root, { min = 150, foot = 52 }, { Name = "List" })
	OutfitState.on("outfits", function() object:render() end)
	object:render()
	return object
end

function OutfitsPane:status(p, p2, p3, p4)
	if self.note then
		self.note:Destroy()
		self.note = nil
	end
	if not p then return end
	self.note = VB_UI.empty(self.root, p, p2, p3)
	self.note.Position = fromOffset(0, VB_UI.rowH() + 10)
	if p4 then
		VB_UI.button(self.note, {
			text = "Try again",
			icon = "refresh",
			props = { LayoutOrder = 5 },
			on = function() OutfitState.loadData() end,
		})
	end
end

function OutfitsPane:folders()
	local folders = {}
	local folderSet = {}
	for _, outfit in ipairs(OutfitState.outfits) do
		if outfit.folder and not folderSet[outfit.folder] then
			folderSet[outfit.folder] = true
			folders[#folders + 1] = outfit.folder
		end
	end
	table.sort(folders, function(a, b): boolean return a:lower() < b:lower() end)
	return folders
end

function OutfitsPane:renderFolders(list)
	local tabs = self.root:FindFirstChild("Tabs")
	if tabs then tabs:Destroy() end
	local v2 = VB_UI.rowH() + 10
	if #list > 0 then
		if self.folder ~= "\0all" and self.folder ~= "\0none" and not table.find(list, self.folder) then
			self.folder = "\0all"
		end
		local v3 = { { "\0all", "All" } }
		for _, item in ipairs(list) do
			v3[#v3 + 1] = { item, item }
		end
		v3[#v3 + 1] = { "\0none", "No folder" }
		local tabs2 = VB_UI.tabs(self.root, v3, function(folder)
			self.folder = folder
			self:render()
		end, {
			Position = fromOffset(0, v2 - 4),
		})
		tabs2(self.folder, true)
		v2 += 52
	else
		self.folder = "\0all"
	end
	local list2 = self.list
	local list3 = self.list
	list2.Position, list3.Size = fromOffset(0, v2), UDim2.new(1, 0, 1, -v2)
end

function OutfitsPane:render()
	VB_UI.clear(self.list)
	self.counter.Text = OutfitState.loaded
		and ("%d of %d saved"):format(#OutfitState.outfits, OutfitState.maxOutfits)
		or ""
	self:renderFolders(OutfitState.loaded and self:folders() or {})
	if OutfitState.loading and not OutfitState.loaded then
		self:status("clock", "Loading your outfits...")
		return
	end
	if not OutfitState.loaded then
		self:status("warn", "Could not load your outfits", OutfitState.loadError or "They have not loaded yet.", true)
		return
	end
	if #OutfitState.outfits == 0 then
		self:status("bookmark", "No saved outfits yet", "Try some items on, then press Save.")
		return
	end
	local outfits = {}
	for _, outfit in ipairs(OutfitState.outfits) do
		if self.folder == "\0all" or self.folder == "\0none" and not outfit.folder or outfit.folder == self.folder then
			outfits[#outfits + 1] = outfit
		end
	end
	local id = v[self.sortIndex].id
	table.sort(outfits, function(a, b): boolean
		if id == "az" then return a.name:lower() < b.name:lower() end
		local v2 = if id == "old" then a.created or 0 else math.max(a.updated or 0, a.created or 0)
		local v3 = if id == "old" then b.created or 0 else math.max(b.updated or 0, b.created or 0)
		if v2 == v3 then return a.name:lower() < b.name:lower() end
		if id == "old" then return v2 < v3 end
		return v3 < v2
	end)
	if #outfits == 0 then
		self:status("bookmark", "No outfits in this folder")
		return
	end
	self:status()
	for i, v2 in ipairs(outfits) do
		local items = type(v2.items) == "table" and v2.items or {}
		local card, v3 = UiParts.card(self.list, {
			name = v2.id,
			title = v2.name,
			sub = ("%d item%s%s"):format(#items, #items == 1 and "" or "s", v2.folder and " · " .. v2.folder or ""),
			order = i,
			on = function() self.cb.onMore(v2) end,
		})
		UiParts.mosaic(v3, items, { Size = UDim2.fromScale(1, 1) })
		if OutfitState.worn and OutfitState.worn.outfitId == v2.id then
			VB_UI.selectCard(card, true)
			VB_UI.badge(card, "WORN", "good", "check", { Position = fromOffset(10, 10) })
		end
	end
end

function OutfitsPane:show()
	self.root.Visible = true
end
function OutfitsPane:hide()
	self.root.Visible = false
end

return OutfitsPane