local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))

local KitState = {
	kits = {},
	default = nil,
	active = nil,
	loaded = false,
	kit = nil,
	id = nil,
	rev = nil,
	name = "",
	sel = nil,
	undo = {},
	redo = {},
	session = 0,
}

local v = {}
function KitState.on(key, fn)
	v[key] = v[key] or {}
	table.insert(v[key], fn)
end
local function fire(key, ...)
	for _, v2 in ipairs(v[key] or {}) do
		v2(...)
	end
end

local function call(childName, ...)
	local VB_DrumKitRemotes = ReplicatedStorage:WaitForChild("VB_DrumKitRemotes", 10)
	local child = VB_DrumKitRemotes and VB_DrumKitRemotes:FindFirstChild(childName)
	if not child then
		return { ok = false, code = "NO_DATA", message = "Saved kits are not available right now." }
	end
	local v2 = table.pack(...)
	local success, result = pcall(function() return child:InvokeServer(table.unpack(v2, 1, v2.n)) end)
	if not success or type(result) ~= "table" then
		return { ok = false, code = "ERROR", message = "No answer from the server. Try again." }
	end
	return result
end
local function take(data) -- 2 equivalent calls inferred from this helper
	if type(data) ~= "table" or type(data.kits) ~= "table" then return end
	local v2 = KitState
	local v3 = KitState
	local v4 = KitState
	local v5 = KitState
	local v6 = KitState
	local kits = data.kits
	local default = data.default
	local active = data.active
	local readOnly = data.readOnly
	v2.kits = kits
	v3.default = default
	v4.active = active
	v5.readOnly = readOnly
	v6.loaded = true
	fire("kits")
end
function KitState.saved(id)
	for _, kit in ipairs(KitState.kits) do
		if kit.id == id then return kit end
	end
end
function KitState.fetch()
	local result = call("RequestKits")
	if result.ok then
		take(result) -- inferred equivalent call
	end
	return result
end
local function simple(childName)
	return function(...)
		local v2 = call(childName, ...)
		local snapshot = v2.snapshot

		if type(snapshot) == "table" then
			if type(snapshot.kits) ~= "table" then return v2 end
			local kits = snapshot.kits
			local default = snapshot.default
			local active = snapshot.active
			local readOnly = snapshot.readOnly
			KitState.kits = kits
			KitState.default = default
			KitState.active = active
			KitState.readOnly = readOnly
			KitState.loaded = true
			fire("kits")
		end

		return v2
	end
end

local v2 = "RenameKit"

local function rename(...)
	local v3 = call(v2, ...)
	local snapshot = v3.snapshot

	if type(snapshot) == "table" then
		if type(snapshot.kits) ~= "table" then return v3 end
		local kits = snapshot.kits
		local default = snapshot.default
		local active = snapshot.active
		local readOnly = snapshot.readOnly
		KitState.kits = kits
		KitState.default = default
		KitState.active = active
		KitState.readOnly = readOnly
		KitState.loaded = true
		fire("kits")
	end

	return v3
end

local v3 = "DuplicateKit"

local function duplicate(...)
	local v4 = call(v3, ...)
	local snapshot = v4.snapshot

	if type(snapshot) == "table" then
		if type(snapshot.kits) ~= "table" then return v4 end
		local kits = snapshot.kits
		local default = snapshot.default
		local active = snapshot.active
		local readOnly = snapshot.readOnly
		KitState.kits = kits
		KitState.default = default
		KitState.active = active
		KitState.readOnly = readOnly
		KitState.loaded = true
		fire("kits")
	end

	return v4
end

local v4 = "DeleteKit"

local function delete(...)
	local v5 = call(v4, ...)
	local snapshot = v5.snapshot

	if type(snapshot) == "table" then
		if type(snapshot.kits) ~= "table" then return v5 end
		local kits = snapshot.kits
		local default = snapshot.default
		local active = snapshot.active
		local readOnly = snapshot.readOnly
		KitState.kits = kits
		KitState.default = default
		KitState.active = active
		KitState.readOnly = readOnly
		KitState.loaded = true
		fire("kits")
	end

	return v5
end

local v5 = "SetDefaultKit"

local function setDefault(...)
	local v6 = call(v5, ...)
	local snapshot = v6.snapshot

	if type(snapshot) == "table" then
		if type(snapshot.kits) ~= "table" then return v6 end
		local kits = snapshot.kits
		local default = snapshot.default
		local active = snapshot.active
		local readOnly = snapshot.readOnly
		KitState.kits = kits
		KitState.default = default
		KitState.active = active
		KitState.readOnly = readOnly
		KitState.loaded = true
		fire("kits")
	end

	return v6
end
KitState.rename = rename
KitState.duplicate = duplicate
KitState.delete = delete
KitState.setDefault = setDefault
function KitState.use(p)
	local result = call("UseKit", p)
	if result.ok then
		KitState.active = result.active
		fire("kits")
	end
	return result
end

local function text() -- 3 equivalent calls inferred from this helper
	return HttpService:JSONEncode(KitState.kit)
end
local v6, v7
local function same(kit, items): boolean
	if type(kit) ~= "table" or type(items) ~= "table" then return kit == items end
	for k, item in pairs(kit) do
		if not same(item, items[k]) then return false end
	end
	for k in pairs(items) do
		if kit[k] == nil then return false end
	end
	return true
end
function KitState.isDirty(): boolean
	return KitState.kit ~= nil and (v6 == nil or not same(KitState.kit, HttpService:JSONDecode(v6)))
end
function KitState.find(sel)
	for i, v8 in ipairs(KitState.kit and KitState.kit.c or {}) do
		if v8.u == sel then return v8, i end
	end
end
function KitState.selected()
	return KitState.sel and KitState.find(KitState.sel)
end
function KitState.select(sel)
	if KitState.sel == sel then return end
	KitState.sel = sel
	fire("select")
end

function KitState.open(p, name, id, rev)
	KitState.session += 1
	p = (p.v or 1) < VB_DrumKits.VERSION and VB_DrumKits.sanitize(p) or p
	KitState.kit = VB_DrumKits.fillKeys(VB_DrumKits.copy(p))
	KitState.name = name
	KitState.id = id
	KitState.rev = rev
	KitState.undo = {}
	KitState.redo = {}
	KitState.sel = nil
	KitState.held = nil
	v7 = text() -- inferred equivalent call
	v6 = id and v7 or nil
	fire("kit")
	fire("select")
	fire("history")
end
function KitState.shut()
	KitState.session += 1
	KitState.kit = nil
	KitState.id = nil
	KitState.rev = nil
	KitState.sel = nil
	KitState.held = nil
end
function KitState.untouched(): boolean
	return KitState.id == nil and #KitState.undo == 0
end

function KitState.begin()
	if not KitState.held then
		KitState.held = text() -- inferred equivalent call
	end
end
function KitState.touched(p)
	fire("kit", p)
end
function KitState.commit()
	local held = KitState.held
	KitState.held = nil
	if not held or same(KitState.kit, HttpService:JSONDecode(held)) then return end
	table.insert(KitState.undo, held)
	if #KitState.undo > 50 then table.remove(KitState.undo, 1) end
	KitState.redo = {}
	fire("kit")
	fire("history")
end
function KitState.edit(callback)
	KitState.commit()
	KitState.begin()
	callback(KitState.kit)
	KitState.commit()
end
local function step(list, list2)
	if KitState.held then KitState.commit() end
	local v8 = table.remove(list)
	if not v8 then return end
	table.insert(list2, text())
	KitState.kit = HttpService:JSONDecode(v8)
	if KitState.sel and not KitState.find(KitState.sel) then KitState.sel = nil end
	fire("kit")
	fire("select")
	fire("history")
end
function KitState.goBack()
	step(KitState.undo, KitState.redo)
end
function KitState.goForward()
	step(KitState.redo, KitState.undo)
end
function KitState.resetKit()
	KitState.edit(function() KitState.kit = HttpService:JSONDecode(v7) end)
	KitState.select(nil)
	fire("select")
end

function KitState.save(p, p2, p3)
	if KitState.held then KitState.commit() end
	local v8, code = VB_DrumKits.sanitize(KitState.kit)
	if not v8 then
		return { ok = false, code = code, message = "A part of this kit is out of range (" .. tostring(code) .. ")." }
	end
	local v9 = text() -- inferred equivalent call
	local session = KitState.session
	local id = not p2 and KitState.id or nil
	local result = call("SaveKit", id, p, v8, id and (p3 or KitState.rev) or nil)
	take(result.snapshot) -- inferred equivalent call
	result.stale = session ~= KitState.session
	if result.ok and not result.stale then
		KitState.id, KitState.rev = result.id, result.rev
		local saved = KitState.saved(result.id)
		KitState.name = saved and saved.name or p or KitState.name
		v6 = v9
		fire("history")
	end
	return result
end

return KitState