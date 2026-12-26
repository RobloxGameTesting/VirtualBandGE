local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local VB_Limited = require(ReplicatedStorage:WaitForChild("VB_Limited"))
local VB_DrumShop = require(ReplicatedStorage:WaitForChild("VB_DrumShop"))

local ShopState = {
	loaded = false,
	balance = 0,
	owned = {},
	equipped = {},
	unavailable = {},
	nextRewardAt = nil,
	serverOffset = 0,
	fetchedAt = 0,
}

local v = {}

function ShopState.on(key, fn)
	local v2 = v[key]
	if not v2 then
		v2 = {}
		v[key] = v2
	end
	v2[#v2 + 1] = fn
	return function()
		local index = table.find(v2, fn)
		if index then table.remove(v2, index) end
	end
end

local function fire(key, ...)
	local v2 = v[key]
	if not v2 then return end
	for _, callback in ipairs(table.clone(v2)) do
		task.spawn(callback, ...)
	end
end

function ShopState.serverNow()
	return os.time() + ShopState.serverOffset
end

function ShopState.setBalance(balance, value, value2, value3)
	ShopState.balance = balance
	if type(value3) == "number" then ShopState.nextRewardAt = os.clock() + value3 end
	fire("balance", balance, value or 0, value2 or "sync")
end

function ShopState.applyInventory(p)
	if type(p) ~= "table" then return end
	local set = {}
	for _, v2 in ipairs(p.owned or {}) do
		set[v2] = true
	end
	ShopState.owned = set
	ShopState.ownedList = table.clone(p.owned or {})
	local equipped = p.equipped or {}
	ShopState.equipped = {
		guitar = equipped.guitar,
		bass = equipped.bass,
		acoustic = equipped.acoustic,
		sticks = equipped.sticks,
	}
	fire("inventory")
end

function ShopState.markOwned(key)
	if ShopState.owned[key] then return end
	ShopState.owned[key] = true
	fire("inventory")
end

function ShopState.setEquipped(key, p)
	if ShopState.equipped[key] == p then return end
	ShopState.equipped[key] = p
	fire("inventory")
end

ShopState.pedalsLoaded = false
ShopState.pedals = { owned = {}, pass = false, trials = {}, used = {} }
ShopState.robux = {}

function ShopState.applyPedals(data)
	if type(data) ~= "table" then return end
	local set = {}
	for _, v2 in ipairs(data.owned or {}) do
		set[v2] = true
	end
	local v2 = {}
	if ShopState.pedalsLoaded then
		for k in pairs(set) do
			if not (ShopState.pedals.owned[k] or ShopState.pedals.pass) then v2[#v2 + 1] = k end
		end
	end
	local v3 = ShopState.pedalsLoaded and data.pass == true and not ShopState.pedals.pass
	ShopState.pedals = { owned = set, pass = data.pass == true, trials = data.trials or {}, used = data.used or {} }
	if type(data.serverTime) == "number" then
		ShopState.serverOffset = data.serverTime - os.time()
	end
	ShopState.pedalsLoaded = true
	fire("pedals", v2, v3)
end

function ShopState.pedalStatus(key): string
	local pedals = ShopState.pedals
	if pedals.pass or pedals.owned[key] then return "owned" end
	local v2 = pedals.trials[key] or 0
	if ShopState.serverNow() < v2 then return "trial" end
	return "buy"
end

function ShopState.trialLeft(key): number
	return math.max(0, (ShopState.pedals.trials[key] or 0) - ShopState.serverNow())
end

local drums = VB_DrumShop.set({})
ShopState.drumIds = {}
ShopState.drums = drums
function ShopState.applyDrums(drumIds)
	if type(drumIds) ~= "table" then return end
	local v2 = ShopState
	local v3 = ShopState
	local drums2 = VB_DrumShop.set(drumIds)
	v2.drumIds = drumIds
	v3.drums = drums2
	fire("drums")
end

local flag = false
function ShopState.buyDrums(list, p)
	if flag then return false, "One moment..." end
	flag = true
	local ids = {}
	for i, item in ipairs(list) do
		ids[i] = item.id
	end
	local success, result = pcall(function()
		return ReplicatedStorage.VB_ShopRemotes.RequestDrumPurchase:InvokeServer(ids, p)
	end)
	flag = false
	if not success or type(result) ~= "table" then
		return false, "No answer from the server. Look at your coins before you try again."
	end
	if type(result.balance) == "number" then
		if result.balance ~= ShopState.balance then
			ShopState.setBalance(result.balance, 0, "sync")
		end
		ShopState.applyDrums(result.drums)
	end
	return result.ok == true or result.code == "OWNED", result.message
end

function ShopState.applyFull(data)
	if type(data.robux) == "table" then ShopState.robux = data.robux end
	if type(data.pedals) == "table" then ShopState.applyPedals(data.pedals) end
	ShopState.applyDrums(data.drums)
	ShopState.unavailable = data.unavailable or {}
	ShopState.serverOffset = (data.serverTime or os.time()) - os.time()
	ShopState.fetchedAt = os.clock()
	ShopState.applyInventory({ owned = data.owned, equipped = data.equipped })
	ShopState.setBalance(data.balance or 0, 0, "sync", data.nextRewardIn)
	ShopState.loaded = true
	fire("loaded")
end

function ShopState.owns(data): boolean
	return data.IsDefault == true or ShopState.owned[data.SkinId] == true
end

function ShopState.isEquipped(data)
	if data.InstrumentType == "sax" then return ShopState.owns(data) end

	if data.InstrumentType == "acoustic" then
		if ShopState.owned[data.SkinId] ~= true then return false end
		local acoustic = ShopState.equipped.acoustic
		if acoustic ~= nil and ShopState.owned[acoustic] then return acoustic == data.SkinId end
		if ShopState.owned.guitar_gd_acoustic then return data.SkinId == "guitar_gd_acoustic" end
		for _, v2 in ipairs(ShopState.ownedList or {}) do
			local v3 = VB_SkinCatalog.get(v2)
			if v3 and v3.InstrumentType == "acoustic" then return v2 == data.SkinId end
		end
		return false
	else
		local v2 = ShopState.equipped[data.InstrumentType]
		if v2 == nil then return data.IsDefault == true end
		return v2 == data.SkinId
	end
end

function ShopState.modelExists(data): boolean
	if data.UseBuiltInModel then return true end
	return VB_SkinCatalog.findModel(data) ~= nil
end

function ShopState.status(data)
	if data.PreviewOnly then return "unavailable", "PREVIEW" end
	if ShopState.isEquipped(data) and ShopState.owns(data) then return "equipped" end
	if ShopState.owns(data) then
		if not ShopState.modelExists(data) then return "unavailable", "MODEL_MISSING" end
		return "owned"
	elseif VB_Limited.coins(data) then
		return if ShopState.modelExists(data) then "buy" else "unavailable", "MODEL_MISSING"
	else
		if data.Exclusive then return "unavailable", "EXCLUSIVE" end
		local v2 = ShopState.unavailable[data.SkinId]
		if v2 then return "unavailable", v2 end
		if not ShopState.modelExists(data) then return "unavailable", "MODEL_MISSING" end
		if VB_SkinCatalog.inSaleWindow(data, ShopState.serverNow()) == false then
			return "unavailable", "WINDOW"
		end
		return "buy"
	end
end
return ShopState