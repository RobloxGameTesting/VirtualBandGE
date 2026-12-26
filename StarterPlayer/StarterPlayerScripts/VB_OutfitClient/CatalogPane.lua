local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_OutfitConfig = require(ReplicatedStorage:WaitForChild("VB_OutfitConfig"))
local CatalogSearch = require(script.Parent.CatalogSearch)
local OutfitState = require(script.Parent.OutfitState)
local UiParts = require(script.Parent.UiParts)
local fromOffset = UDim2.fromOffset

local CatalogPane = {}
CatalogPane.__index = CatalogPane

local function priceText(data): (string, string) -- 1 equivalent call inferred from this helper
	if data.limited then return "Limited", "Muted" end
	if data.price == nil then return "", "Muted" end
	if data.price == 0 then return "Free", "Good" end
	return "R$ " .. tostring(data.price), "Text"
end

function CatalogPane.new(p, options)
	local object = setmetatable({}, CatalogPane)
	object.cb = options or {}
	object.tab = VB_OutfitConfig.Tabs[1]
	object.filter = object.tab.filters[1]
	object.keyword = ""
	object.sortIndex = 1
	object.freeOnly = false
	object.token = 0
	object.typeToken = 0
	object.rendered = 0
	object.fills = 0
	object.cards = {}
	object.started = false
	object.root = VB_UI.new("Frame", p, {
		Name = "CatalogPane",
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	})
	object.top = VB_UI.new("Frame", object.root, { Name = "Top", Size = UDim2.new(1, 0, 0, 0) })

	local function live(keyword)
		object.typeToken += 1
		local typeToken = object.typeToken
		keyword = keyword:sub(1, 60)
		task.delay(0.7, function()
			if typeToken == object.typeToken and keyword ~= object.keyword then
				object.keyword = keyword
				object:run()
			end
		end)
	end
	object.box, object.boxHolder = VB_UI.input(object.top, {
		hint = "Search the catalog",
		icon = "search",
		live = live,
		on = function(keyword, fn)
			keyword = keyword:sub(1, 60)
			if fn and keyword ~= object.keyword then
				object.typeToken += 1
				object.keyword = keyword
				object:run()
			end
		end,
	})
	local rowH = VB_UI.rowH()
	local frame = VB_UI.new("Frame", object.top, {
		Name = "Right",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = fromOffset(0, rowH),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	VB_UI.list(frame, 8, true)
	object.filterBtn = VB_UI.button(frame, {
		name = "Filter",
		icon = "down",
		size = fromOffset(150, rowH),
		props = { LayoutOrder = 1 },
		on = function(p2)
			local v = {}
			for i, filter in ipairs(object.tab.filters) do
				v[i] = {
					filter.label,
					filter == object.filter and "check" or nil,
					nil,
					function() object:setFilter(filter) end,
				}
			end
			VB_UI.menu(p2, v)
		end,
	})
	object.freeBtn = VB_UI.button(frame, {
		name = "FreeOnly",
		text = "Free",
		size = fromOffset(72, rowH),
		props = { LayoutOrder = 2 },
		on = function(instance)
			object.freeOnly = not object.freeOnly
			VB_UI.setButton(instance, {
				kind = object.freeOnly and "primary" or "normal",
			})
			instance:SetAttribute("AccessibleName", object.freeOnly and "Show all prices" or "Show only free items")
			object:run()
		end,
	})
	object.sortBtn = VB_UI.iconButton(frame, "sliders", "Sort", function(p2)
		local v = {}
		for i, sort in ipairs(VB_OutfitConfig.Sorts) do
			v[i] = {
				sort.label,
				i == object.sortIndex and "check" or nil,
				nil,
				function()
					object.sortIndex = i
					object:run()
				end,
			}
		end
		VB_UI.menu(p2, v)
	end, {
		px = math.max(rowH, 44),
		props = { LayoutOrder = 3 },
	})

	object.grid = UiParts.grid(object.root, { min = 128, foot = 52, inset = object.cb.inset }, { Name = "Grid" })
	object.grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		local v = object.grid.AbsoluteCanvasSize.Y - object.grid.AbsoluteSize.Y
		if v > 0 and object.grid.CanvasPosition.Y > v - 260 then
			task.spawn(object.loadMore, object, object.token)
		end
	end)
	object:layout()
	return object
end

function CatalogPane:layout()
	local rowH = VB_UI.rowH()
	local filters = self.tab.filters
	local isPhone = VB_UI.device == "phone"
	local v = #filters > 1 and not self.creator
	self.filterBtn.Visible = isPhone and v
	VB_UI.setButton(self.filterBtn, { text = self.filter.label })
	local v2 = math.max(rowH, 44) + 80 + (self.filterBtn.Visible and 158 or 0) + 8
	self.boxHolder.Size = UDim2.new(1, -v2, 0, rowH)
	for _, childName in ipairs({ "Tabs", "Note", "Creator" }) do
		local child = self.top:FindFirstChild(childName)
		if child then child:Destroy() end
	end
	local v3 = rowH + 8
	if self.creator then
		VB_UI.button(self.top, {
			name = "Creator",
			text = "By " .. self.creator,
			icon = "close",
			kind = "primary",
			size = fromOffset(260, rowH),
			props = { Position = fromOffset(0, v3) },
			on = function() self:clearCreator() end,
		})
		v3 += rowH + 8
	elseif v and not isPhone then
		local v4 = {}
		for i, filter in ipairs(filters) do
			v4[i] = { filter.id, filter.label }
		end
		local tabs = VB_UI.tabs(self.top, v4, function(id)
			for _, filter in ipairs(filters) do
				if filter.id == id then self:setFilter(filter) end
			end
		end, { Position = fromOffset(0, v3) })
		tabs(self.filter.id, true)
		v3 += math.max(44, rowH) + 10
	end
	if self.tab.note and not self.creator then
		VB_UI.text(self.top, self.tab.note, "caption", {
			Name = "Note",
			tx = "Muted",
			Position = fromOffset(2, v3 - 2),
			Size = UDim2.new(1, -4, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		v3 += 22
	end
	self.top.Size = UDim2.new(1, 0, 0, v3)
	local grid = self.grid
	local grid2 = self.grid
	grid.Position, grid2.Size = fromOffset(0, v3), UDim2.new(1, 0, 1, -v3)
end
function CatalogPane:setFilter(filter)
	if self.filter == filter then return end
	self.filter = filter
	VB_UI.setButton(self.filterBtn, { text = filter.label })
	self:run()
end

function CatalogPane:setStatus(p, p2, value, p3)
	if self.note then
		self.note:Destroy()
		self.note = nil
	end
	if not p then return end
	self.note = VB_UI.empty(self.root, p, p2, value)
	self.note.Position = self.grid.Position
	if p3 then
		VB_UI.button(self.note, {
			text = "Try again",
			icon = "refresh",
			props = { LayoutOrder = 5 },
			on = function() self:run() end,
		})
	end
end

function CatalogPane:mark(key)
	local card = self.cards[key]
	local item = OutfitState.hasItem(card.item.t, card.item.id)
	VB_UI.selectCard(card.card, item)
	card.check.Visible = item
end
function CatalogPane:refreshMarks()
	for k in pairs(self.cards) do
		self:mark(k)
	end
end

function CatalogPane:addCard(data)
	local name = data.t .. ":" .. data.id
	local sub, subTx = priceText(data) -- inferred equivalent call

	local card, v = UiParts.card(self.grid, {
		name = name,
		title = data.name,
		sub = sub,
		subTx = subTx,
		order = self.rendered + 1,
		on = function()
			if self.cb.onPick then self.cb.onPick(data) end
		end,
	})
	self.rendered += 1
	UiParts.picture(v, data.t, data.id, { Size = UDim2.fromScale(1, 1) })
	local badge = VB_UI.badge(card, "ON", "accent", "check", {
		Position = fromOffset(10, 10),
		Visible = false,
	})
	local px = if VB_UI.device == "pc" then 34 else 44
	VB_UI.iconButton(card, "info", "About " .. tostring(data.name), function()
		if self.cb.onInfo then self.cb.onInfo(data) end
	end, {
		name = "Info",
		kind = "quiet",
		px = px,
		iconSize = 20,
		props = { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6) },
	})
	self.cards[name] = { card = card, check = badge, item = data }
	self:mark(name)
end

function CatalogPane:run()
	self.token += 1
	local token = self.token
	VB_UI.clear(self.grid)
	self.cards = {}
	self.grid.CanvasPosition = Vector2.zero
	self.rendered = 0
	self.shown = 0
	self.fills = 0
	self:setStatus("clock", "Loading...")

	self.search = CatalogSearch.new(self.filter, {
		keyword = self.keyword,
		sort = self.sortIndex > 1 and VB_OutfitConfig.Sorts[self.sortIndex].id or nil,
		freeOnly = self.freeOnly,
		creator = self.creator,
	})
	task.spawn(self.loadMore, self, token)
end

function CatalogPane:loadMore(token)
	local search = self.search
	if not search or token ~= self.token or search.busy or search.finished then return end
	search:more()
	if token ~= self.token then return end
	for i = self.shown + 1, #search.items do
		self:addCard(search.items[i])
	end
	self.shown = #search.items

	if search.failed and self.shown == 0 then
		self:setStatus("warn", "Could not load the catalog", "Check your connection and try again.", true)
		return
	end
	if search.failed then
		self:setStatus()
		UiParts.toast("Could not load more items. Scroll again to retry.", true)
		return
	end
	if self.shown == 0 and search.finished then
		self:setStatus("search", "Nothing found", "Try another word or filter.")
		return
	end
	self:setStatus()

	task.wait(0.1)
	if
		token == self.token
		and not search.finished
		and self.fills < 4
		and self.grid.AbsoluteCanvasSize.Y <= self.grid.AbsoluteSize.Y + 40
	then
		self.fills += 1
		self:loadMore(token)
	end
end

local filter = {
	id = "creator",
	label = "Creator",
	assets = {
		"Hat", "HairAccessory", "FaceAccessory", "NeckAccessory", "ShoulderAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory",
		"Shirt", "Pants", "TShirt", "ShirtAccessory", "PantsAccessory", "JacketAccessory", "SweaterAccessory", "ShortsAccessory", "TShirtAccessory",
		"DressSkirtAccessory",
		"LeftShoeAccessory", "RightShoeAccessory", "Face", "FaceMakeup", "LipMakeup", "EyeMakeup", "EyebrowAccessory", "EyelashAccessory", "EmoteAnimation",
	},
}
function CatalogPane:showCreator(p)
	self.creator = tostring(p):sub(1, 50)
	self.savedFilter = self.savedFilter or self.filter
	self.filter = filter
	self:layout()
	self.started = true
	self:run()
end
function CatalogPane:clearCreator()
	if not self.creator then return end
	self.creator = nil
	self.filter = self.savedFilter or self.tab.filters[1]
	self.savedFilter = nil
	self:layout()
	self:run()
end

function CatalogPane:setTab(tab)
	self.creator = nil
	self.savedFilter = nil
	self.tab = tab
	self.filter = tab.filters[1]
	self:layout()
	if self.started then self:run() end
end

function CatalogPane:show()
	self.root.Visible = true
	if not self.started then
		self.started = true
		self:run()
	end
end

function CatalogPane:hide()
	self.root.Visible = false
end

return CatalogPane