local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_OutfitConfig = require(ReplicatedStorage:WaitForChild("VB_OutfitConfig"))
local VB_OutfitCompose = require(ReplicatedStorage:WaitForChild("VB_OutfitCompose"))
local VB_OutfitBody = require(ReplicatedStorage:WaitForChild("VB_OutfitBody"))

local OutfitState = {}

OutfitState.items = {}
OutfitState.base = "mine"
OutfitState.outfits = {}
OutfitState.codes = {}
OutfitState.worn = nil
OutfitState.maxOutfits = VB_OutfitConfig.MaxOutfits
OutfitState.loaded = false
OutfitState.loading = false
OutfitState.loadError = nil
OutfitState.editingId = nil
OutfitState.body = nil
OutfitState.bodyApplied = nil
local flag = false
OutfitState.bodyIds = {}

local function noteBody(list) -- 2 equivalent calls inferred from this helper
	for _, item in ipairs(list) do
		if item.kind == "body" then OutfitState.bodyIds[item.id] = true end
	end
end

local v = {}
function OutfitState.on(key, fn)
	local v2 = v[key]
	if not v2 then
		v2 = {}
		v[key] = v2
	end
	v2[#v2 + 1] = fn
end
local function fire(key, ...)
	for _, callback in ipairs(v[key] or {}) do
		task.spawn(callback, ...)
	end
end
OutfitState.fire = fire

local VB_OutfitRemotes
function OutfitState.remotes()
	if not VB_OutfitRemotes then
		VB_OutfitRemotes = ReplicatedStorage:WaitForChild("VB_OutfitRemotes", 15)
	end
	return VB_OutfitRemotes
end

function OutfitState.applySnapshot(data)
	if type(data) ~= "table" then return end
	OutfitState.outfits = type(data.outfits) == "table" and data.outfits or {}
	OutfitState.codes = type(data.codes) == "table" and data.codes or {}
	OutfitState.worn = type(data.worn) == "table" and data.worn or nil
	OutfitState.maxOutfits = tonumber(data.maxOutfits) or VB_OutfitConfig.MaxOutfits
	OutfitState.loaded = true
	OutfitState.loadError = nil
	OutfitState.bodyApplied = VB_OutfitBody.clean(OutfitState.worn and OutfitState.worn.body)
	if not flag then
		flag = true
		if OutfitState.body == nil and OutfitState.bodyApplied then
			OutfitState.setBody(OutfitState.bodyApplied)
		end
	end

	if OutfitState.editingId then
		local flag2 = false
		for _, outfit in ipairs(OutfitState.outfits) do
			if outfit.id == OutfitState.editingId then flag2 = true end
		end
		if not flag2 then OutfitState.editingId = nil end
	end
	fire("outfits")
end

function OutfitState.call(childName, ...)
	local remotes = OutfitState.remotes()
	local child = remotes and remotes:FindFirstChild(childName)
	if not child then
		return { ok = false, code = "NO_SERVER", message = "The outfit server is not available." }
	end
	local v2 = table.pack(...)
	local success, result = pcall(function() return child:InvokeServer(table.unpack(v2, 1, v2.n)) end)
	if not success or type(result) ~= "table" then
		return { ok = false, code = "NETWORK", message = "Could not reach the server. Try again." }
	end
	if result.snapshot then OutfitState.applySnapshot(result.snapshot) end
	return result
end

function OutfitState.loadData()
	if OutfitState.loading then return end
	OutfitState.loading = true
	OutfitState.loadError = nil
	fire("outfits")
	task.spawn(function()
		local result
		for i = 1, 4 do
			result = OutfitState.call("RequestOutfitData")
			if result.ok then
				break
			end
			if i >= 4 then
				continue
			end
			task.wait(if result.code == "TOO_FAST" then 1.2 else 2.5)
		end
		OutfitState.loading = false
		if not result.ok then
			OutfitState.loadError = result.message or "Could not load your outfits."
		end
		fire("outfits")
	end)
end

function OutfitState.hasItem(p, p2)
	return VB_OutfitCompose.has(OutfitState.items, p, p2)
end

function OutfitState.addItem(entry)
	local items, v2 = VB_OutfitCompose.add(OutfitState.items, entry)
	if not items then return false, v2 end
	OutfitState.items = items
	noteBody({ entry }) -- inferred equivalent call
	fire("items")
	return true
end

function OutfitState.removeItem(index, p)
	OutfitState.items = VB_OutfitCompose.remove(OutfitState.items, index, p)
	fire("items")
end

function OutfitState.setItems(items, p, editingId)
	OutfitState.items = items
	noteBody(items) -- inferred equivalent call

	OutfitState.base = p == "blank" and "blank" or "mine"
	OutfitState.editingId = editingId
	fire("items")
end

function OutfitState.clear()
	OutfitState.items = {}
	OutfitState.editingId = nil
	fire("items")
end

function OutfitState.setBase(base)
	OutfitState.base = base == "blank" and "blank" or "mine"
	fire("items")
end

function OutfitState.setBody(body)
	OutfitState.body = VB_OutfitBody.clean(body)
	fire("body")
end

function OutfitState.hasBodyBundle(): boolean
	for _, item in ipairs(OutfitState.items) do
		if item.kind == "body" then return true end
	end
	return false
end

local function wornBodyEntries()
	local result = {}
	if OutfitState.worn and type(OutfitState.worn.items) == "table" then
		for _, item in ipairs(OutfitState.worn.items) do
			if item.t == "bundle" and OutfitState.bodyIds[item.id] then
				result[#result + 1] = { t = "bundle", id = item.id, parts = item.parts }
			end
		end
	end
	return result
end

function OutfitState.bodyBundleDirty(): boolean
	local function key(id, parts) -- 2 equivalent calls inferred from this helper
		return id .. ":" .. (parts and table.concat(parts, ",") or "all")
	end
	local set = {}
	local set2 = {}
	for _, item in ipairs(OutfitState.items) do
		if item.kind == "body" then
			set[key(item.id, item.parts)] = true -- inferred equivalent call
		end
	end
	for _, entry in ipairs(wornBodyEntries()) do
		set2[key(entry.id, entry.parts)] = true -- inferred equivalent call
	end
	for k in pairs(set) do
		if not set2[k] then return true end
	end
	for k in pairs(set2) do
		if not set[k] then return true end
	end
	return false
end

function OutfitState.bodyBundle()
	for _, item in ipairs(OutfitState.items) do
		if item.kind == "body" then return item end
	end
end

function OutfitState.setBodyParts(bodyParts)
	for i, item in ipairs(OutfitState.items) do
		if item.kind == "body" then
			local clone = table.clone(OutfitState.items)
			clone[i] = VB_OutfitCompose.withParts(item, bodyParts)
			OutfitState.items = clone
			fire("items")
			break
		end
	end
end

function OutfitState.removeBodyBundles()
	local items = {}
	for _, item in ipairs(OutfitState.items) do
		if item.kind ~= "body" then items[#items + 1] = item end
	end
	if #items ~= #OutfitState.items then
		OutfitState.items = items
		fire("items")
	end
end

function OutfitState.cancelBodyBundles()
	OutfitState.removeBodyBundles()
	local v2 = wornBodyEntries()
	if #v2 == 0 then return end
	local entries = OutfitState.resolveEntries(v2)
	for _, entry in ipairs(entries) do
		OutfitState.addItem(entry)
	end
end

function OutfitState.entries()
	local result = {}
	for _, item in ipairs(OutfitState.items) do
		result[#result + 1] = VB_OutfitCompose.entryOf(item)
	end
	return result
end

function OutfitState.resolveEntries(list)
	local v2 = {}
	local count = #list
	for i, item in ipairs(list) do
		task.spawn(function()
			local resolved = VB_OutfitCompose.resolve(item)
			v2[i] = resolved or false
			count -= 1
		end)
	end
	local v3 = os.clock() + 30
	while count > 0 and os.clock() < v3 do
		task.wait(0.1)
	end
	local v4 = {}
	local count2 = 0
	for i = 1, #list do
		local v5 = v2[i]
		local v6 = v5 and VB_OutfitCompose.add(v4, v5)
		if v6 then
			v4 = v6
		else
			count2 += 1
		end
	end
	return v4, count2
end

return OutfitState