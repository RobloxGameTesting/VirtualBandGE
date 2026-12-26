local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local VB_EconomyConfig = require(ReplicatedStorage:WaitForChild("VB_EconomyConfig"))
local ShopState = require(script.Parent.ShopState)

local v = {
	{ "guitar", "Guitars", "guitar", "SkinShopUI", "Skins" }, {
		"bass",
		"Basses",
		"bass",
		"SkinShopUI",
		"Skins",
	}, { "acoustic", "Acoustics", "guitar", "SkinShopUI", "Skins" },
	{ "sax", "More", "sax", "SkinShopUI", "Skins" }, {
		"sticks",
		"Drumsticks",
		"wand",
		"SkinShopUI",
		"Skins",
	}, { "drums", "Drums", "drums", "VB_DrumShopUI", "Drums" }, { "pedals", "Pedals", "pedal", "PedalShopUI", "Pedals" },
	{ "tags", "Nametags", "tag", "TagShopUI" }, { "mine", "My items", "star", "SkinShopUI", "Skins" },
}
local ShopUI = {}
local window, v2

function ShopUI.init(remotes)
	local sections = VB_EconomyConfig.Sections or {}
	local instrumentTypeSet = {}
	for _, v3 in ipairs(VB_SkinCatalog.list()) do
		instrumentTypeSet[v3.InstrumentType] = true
	end
	local entries = {}
	local v3 = {}
	for _, v4 in ipairs(v) do
		if
			(v4[5] == nil or sections[v4[5]] ~= false)
			and (v4[4] ~= "SkinShopUI" or v4[1] == "mine" or instrumentTypeSet[v4[1]])
		then
			entries[#entries + 1] = { v4[1], v4[2], v4[3] }
			v3[v4[1]] = v4
		end
	end

	local function build(win)
		local nav, v4 = win.nav(entries, function(expected) v2.show(expected) end)
		local stage = require(script.Parent.ShopStage)(win)
		local v5 = {
			win = win,
			stage = stage,
			remotes = remotes,
			open = function(expected, p) v2.show(expected, p) end,
			desync = function()
				if ShopUI.onDesync then ShopUI.onDesync() end
			end,
		}
		local v6 = "pc"
		win.onLayout(function(p) v6 = p end)
		function v5.width()
			return win.size.X
				- (v6 == "phone" and 20 or 32)
				- (v6 == "phone" and 76 or v6 == "tablet" and 150 or 190)
				- 12
		end
		local v7 = {}
		local lastValue
		v2 = { stage = stage }
		function v2.show(key, p)
			if not v3[key] then key = v3.guitar and "guitar" or entries[1][1] end
			local name = v3[key][4]
			local v8 = v7[name]
			if lastValue and lastValue ~= v8 then lastValue.hide() end
			if not v8 then
				local frame = VB_UI.new("Frame", v4, { Name = name, Size = UDim2.fromScale(1, 1), Visible = false })
				v8 = require(script.Parent[name]).build(frame, v5)
				v7[name] = v8
			end
			lastValue = v8
			nav(key)
			local nav2 = win.body.Nav
			local child = win.body.Nav:FindFirstChild("Nav_" .. key)
			local scale = win.root.UIScale.Scale
			local v9 = (child.AbsolutePosition.Y - nav2.AbsolutePosition.Y) / scale + nav2.CanvasPosition.Y
			if
				child.AbsolutePosition.Y < nav2.AbsolutePosition.Y
				or child.AbsolutePosition.Y + child.AbsoluteSize.Y > nav2.AbsolutePosition.Y + nav2.AbsoluteSize.Y
			then
				nav2.CanvasPosition = Vector2.new(0, math.max(0, v9 - 60))
			end
			v8.layout()
			v8.show(key, p)
		end
		function v2.refresh()
			if lastValue and win.isOpen() then lastValue.refresh() end
		end
		function v2.hide()
			if lastValue then lastValue.hide() end
			stage.clear()
		end
		win.onLayout(function()
			if lastValue and win.isOpen() then lastValue.layout() end
		end)
	end

	window = VB_UI.window({
		name = "VirtualBandShop", title = "Shop", icon = "shop", kind = "page", room = "shop", size = Vector2.new(1040, 820), keepOpen = true,
		coins = function() return ShopState.balance end, build = build,
		onClose = function()
			if v2 then v2.hide() end
		end,
	})
	VB_UI.room.onChange(function()
		if v2 and window.isOpen() then task.defer(v2.refresh) end
	end)
	ShopState.on("balance", function()
		window.setCoins(ShopState.balance)
		if v2 then v2.refresh() end
	end)
	for _, name in ipairs({ "inventory", "loaded", "pedals", "drums" }) do
		ShopState.on(name, function()
			if v2 then v2.refresh() end
		end)
	end
	GuiService.MenuOpened:Connect(function() window.close() end)
end

function ShopUI.open(expected, value)
	if not window then return end
	if expected == "skins" or expected == nil then
		local v3 = type(value) == "string" and VB_SkinCatalog.get(value)
		expected = v3 and v3.InstrumentType or "guitar"
	end
	local open = window.isOpen()
	if not open then window.open() end
	v2.show(expected, value)
	if not open and ShopUI.onOpen then ShopUI.onOpen() end
end
function ShopUI.close(p)
	if window then window.close(p) end
end
function ShopUI.isOpen()
	return window ~= nil and window.isOpen()
end
function ShopUI.toggle()
	if ShopUI.isOpen() then
		ShopUI.close()
	else
		ShopUI.open()
	end
end
return ShopUI