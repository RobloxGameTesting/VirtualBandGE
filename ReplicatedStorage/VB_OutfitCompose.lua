local MarketplaceService = game:GetService("MarketplaceService")
local AssetService = game:GetService("AssetService")

local VB_OutfitConfig = require(script.Parent:WaitForChild("VB_OutfitConfig"))

local VBOutfitCompose = {}

local v = { Shirt = "Shirt", Pants = "Pants", TShirt = "GraphicTShirt", Face = "Face" }

local v2 = {
	Hat = { "Hat", false }, HairAccessory = { "Hair", false }, FaceAccessory = { "Face", false }, NeckAccessory = {
		"Neck",
		false,
	},
	ShoulderAccessory = { "Shoulder", false }, FrontAccessory = { "Front", false }, BackAccessory = { "Back", false }, WaistAccessory = {
		"Waist",
		false,
	},
	TShirtAccessory = { "TShirt", true }, ShirtAccessory = { "Shirt", true }, PantsAccessory = { "Pants", true }, JacketAccessory = {
		"Jacket",
		true,
	},
	SweaterAccessory = { "Sweater", true }, ShortsAccessory = { "Shorts", true }, LeftShoeAccessory = {
		"LeftShoe",
		true,
	},
	RightShoeAccessory = { "RightShoe", true }, DressSkirtAccessory = { "DressSkirt", true },
	EyebrowAccessory = { "Eyebrow", false }, EyelashAccessory = { "Eyelash", false },
}

local v3 = { FaceMakeup = "Face", LipMakeup = "Lip", EyeMakeup = "Eye" }
local v4 = { Face = 1, Eye = 2, Lip = 3 }

local v5 = {
	TShirt = 1,
	Shirt = 2,
	Pants = 3,
	Shorts = 4,
	Sweater = 5,
	DressSkirt = 6,
	LeftShoe = 7,
	RightShoe = 7,
	Jacket = 8,
}

local v6 = { Hat = 3, Hair = 2, Shoulder = 2 }

local v7 = {
	Head = "Head",
	DynamicHead = "Head",
	Torso = "Torso",
	LeftArm = "LeftArm",
	RightArm = "RightArm",
	LeftLeg = "LeftLeg",
	RightLeg = "RightLeg",
}

local v8 = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }
local set = {}
for _, v9 in ipairs(v8) do
	set[v9] = true
end
VBOutfitCompose.BODY_PARTS = v8

local v9 = {
	IdleAnimation = true,
	WalkAnimation = true,
	RunAnimation = true,
	JumpAnimation = true,
	FallAnimation = true,
	ClimbAnimation = true,
	SwimAnimation = true,
	MoodAnimation = true,
}

local names = {}
for _, enumItem in ipairs(Enum.AssetType:GetEnumItems()) do
	names[enumItem.Value] = enumItem.Name
end

local function enumName(p) -- 2 equivalent calls inferred from this helper
	return (tostring(p):match("([%w_]+)$"))
end

local function validParts(parts): boolean
	if type(parts) ~= "table" or #parts < 1 or #parts > #v8 then return false end
	local set2 = {}
	local count = 0
	for k, item in pairs(parts) do
		count += 1
		if type(k) ~= "number" or not set[item] or set2[item] then return false end
		set2[item] = true
	end
	return count == #parts
end

function VBOutfitCompose.validEntry(data)
	return type(data) == "table"
		and (data.t == "asset" or data.t == "bundle")
		and type(data.id) == "number"
		and data.id == math.floor(data.id)
		and data.id > 0
		and data.id < 4503599627370496
		and (data.parts == nil or data.t == "bundle" and validParts(data.parts))
end

function VBOutfitCompose.cleanEntry(data)
	local v10 = { t = data.t, id = data.id }
	if data.parts ~= nil then
		local partSet = {}
		local parts = {}
		for _, part in ipairs(data.parts) do
			partSet[part] = true
		end
		for _, v11 in ipairs(v8) do
			if partSet[v11] then parts[#parts + 1] = v11 end
		end
		v10.parts = parts
	end
	return v10
end

function VBOutfitCompose.withParts(p, list)
	if p.kind ~= "body" then return p end
	local clone = table.clone(p)
	clone.parts = nil
	if type(list) ~= "table" then return clone end
	local set2 = {}
	local parts = {}
	local count = 0
	for _, item in ipairs(list) do
		set2[item] = true
	end
	for _, v10 in ipairs(v8) do
		if p.fields[v10] then
			count += 1
			if set2[v10] then parts[#parts + 1] = v10 end
		end
	end
	if #parts == 0 or count <= #parts then return clone end
	clone.parts = parts
	return clone
end

function VBOutfitCompose.thumb(p, p2, value): string
	value = value or 150
	return ("rbxthumb://type=%s&id=%d&w=%d&h=%d"):format(
		p == "bundle" and "BundleThumbnail" or "Asset",
		p2,
		value,
		value
	)
end

local function lookup(fn)
	local v10
	for i = 1, 3 do
		local success, err = pcall(fn)
		if success then return true, err end
		v10 = tostring(err)
		if
			v10:find("404")
			or v10:find("400")
			or v10:lower():find("not found")
			or v10:lower():find("does not exist")
			or v10:lower():find("invalid")
		then
			return false, v10, true
		end
		if i < 3 then task.wait(i * 0.6) end
	end
	return false, v10, false
end

local v10 = {}

local function resolveAsset(id)
	local v11, v12, v13 = lookup(function()
		return MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.Asset)
	end)
	if not v11 then
		local v14 = if v13 then "UNKNOWN_ITEM" else "LOOKUP_FAILED"
		return nil, v14, not v13
	else
		local v14 = names[v12.AssetTypeId]
		local v15 = {
			t = "asset",
			id = id, name = tostring(v12.Name or "Item"), typeName = v14 or "Unknown",
			price = type(v12.PriceInRobux) == "number" and v12.PriceInRobux or nil,
			forSale = v12.IsForSale == true or v12.IsPublicDomain == true,
			saleKnown = true,
			limited = v12.IsLimited == true
				or v12.IsLimitedUnique == true
				or type(v12.CollectiblesItemDetails) == "table" and v12.CollectiblesItemDetails.IsLimited == true,
		}
		if v[v14] then
			local field = v[v14]
			v15.kind = "classic"
			v15.field = field
			v15.assetId = id
			v15.slot = v14 == "Face" and "face" or "classic:" .. v15.field
			v15.cap = 1
			return v15
		elseif v3[v14] then
			local makeupName = v3[v14]
			v15.kind = "makeup"
			v15.makeupName = makeupName
			v15.assetId = id
			v15.slot = "makeup:" .. v3[v14]
			v15.cap = 1
			return v15
		elseif v14 == "EmoteAnimation" then
			v15.kind = "emote"
			v15.assetId = id
			v15.slot = "emotes"
			v15.cap = 8
			return v15
		else
			if v2[v14] then
				local v16 = v2[v14]
				local accName = v16[1]
				local layered = v16[2]
				v15.kind = "accessory"
				v15.accName = accName
				v15.layered = layered
				v15.assetId = id
				v15.accType = Enum.AccessoryType[v16[1]]
				v15.slot = "acc:" .. v16[1]
				v15.cap = if v16[2] then 1 else v6[v16[1]] or 1
				return v15
			end
			return nil, "UNSUPPORTED"
		end
	end
end

local function resolveBundle(id)
	local v11, v12, v13 = lookup(function() return AssetService:GetBundleDetailsAsync(id) end)
	if not v11 then
		local v14 = if v13 then "UNKNOWN_ITEM" else "LOOKUP_FAILED"
		return nil, v14, not v13
	else
		local v14 = enumName(v12.BundleType) -- inferred equivalent call
		local v15 = {
			t = "bundle",
			id = id, name = tostring(v12.Name or "Bundle"), typeName = v14 or "Bundle",
			price = type(v12.UserBasePriceInRobux) == "number" and v12.UserBasePriceInRobux or nil, forSale = true, saleKnown = false, limited = false,
			fields = {},
			cap = 1,
		}
		for _, v16 in ipairs(v12.Items or {}) do
			if v16.Type == "Asset" then
				local v17 = enumName(v16.AssetType) -- inferred equivalent call
				if v14 == "DynamicHead" then
					if v17 == "DynamicHead" then v15.fields.Head = v16.Id end
					if v17 == "MoodAnimation" then v15.fields.MoodAnimation = v16.Id end
				elseif v14 == "BodyParts" then
					local v18 = v7[v17]
					if v18 then v15.fields[v18] = v16.Id end
				elseif v9[v17] then
					v15.fields[v17] = v16.Id
				end
			end
		end
		if v14 == "DynamicHead" and v15.fields.Head then
			v15.kind = "head"
			v15.slot = "face"
		elseif v14 == "AvatarAnimations" or v14 == "Animations" then
			if not (v15.fields.IdleAnimation or v15.fields.WalkAnimation or v15.fields.RunAnimation) then
				return nil, "UNSUPPORTED"
			end
			v15.kind = "anims"
			v15.slot = "anims"
		elseif v14 == "BodyParts" then
			if next(v15.fields) == nil then return nil, "UNSUPPORTED" end
			v15.kind = "body"
			v15.slot = "body"
		else
			return nil, "UNSUPPORTED"
		end

		local success, result = pcall(function()
			return MarketplaceService:GetProductInfoAsync(id, Enum.InfoType.Bundle)
		end)
		if success and type(result) == "table" then
			if type(result.IsForSale) == "boolean" then
				v15.forSale = result.IsForSale
				v15.saleKnown = true
			end
			if type(result.PriceInRobux) == "number" then v15.price = result.PriceInRobux end
		end
		return v15
	end
end

function VBOutfitCompose.resolve(data)
	if not VBOutfitCompose.validEntry(data) then return nil, "BAD_ITEM" end
	local v11 = data.t .. ":" .. data.id
	local v12 = v10[v11]
	if v12 and os.clock() - v12.at < VB_OutfitConfig.ResolveCacheSeconds then
		if v12.info then return VBOutfitCompose.withParts(v12.info, data.parts) end
		return nil, v12.err
	else
		local info, err, v13

		if data.t == "asset" then
			info, err, v13 = resolveAsset(data.id)
		else
			info, err, v13 = resolveBundle(data.id)
		end
		if info then
			v10[v11] = { at = os.clock(), info = info }
			return VBOutfitCompose.withParts(info, data.parts)
		end
		if not v13 then v10[v11] = { at = os.clock(), err = err } end
		return nil, err
	end
end

function VBOutfitCompose.entryOf(data)
	local v11 = { t = data.t, id = data.id }
	if data.parts then v11.parts = table.clone(data.parts) end
	return v11
end

local function isAccessory(p): boolean -- 2 equivalent calls inferred from this helper
	return p.kind == "accessory"
end

function VBOutfitCompose.add(list, data)
	local result = {}
	for _, item in ipairs(list) do
		if item.t ~= data.t or item.id ~= data.id then result[#result + 1] = item end
	end
	local entries = {}
	for i, v11 in ipairs(result) do
		if v11.slot == data.slot then entries[#entries + 1] = i end
	end
	while #entries >= (data.cap or 1) do
		table.remove(result, entries[1])
		table.remove(entries, 1)
		for i = 1, #entries do
			entries[i] -= 1
		end
	end
	if #result + 1 > VB_OutfitConfig.MaxItemsPerOutfit then
		return nil, "TOO_MANY_ITEMS"
	elseif isAccessory(data) then -- inferred equivalent call
		local count = 0

		for _, v11 in ipairs(result) do
			if isAccessory(v11) then -- inferred equivalent call
				count += 1
			end
		end
		if count + 1 > VB_OutfitConfig.MaxAccessories then return nil, "TOO_MANY_ACCESSORIES" end
	end
	result[#result + 1] = data
	return result
end

function VBOutfitCompose.remove(list, p, id)
	local result = {}
	for _, item in ipairs(list) do
		if item.t ~= p or item.id ~= id then result[#result + 1] = item end
	end
	return result
end

function VBOutfitCompose.has(list, p, id): boolean
	for _, item in ipairs(list) do
		if item.t == p and item.id == id then return true end
	end
	return false
end

function VBOutfitCompose.build(instance, list)
	local clone = instance:Clone()
	local accTypeSet = {}
	local v11 = {}
	for _, item in ipairs(list) do
		if item.kind == "classic" then
			clone[item.field] = item.assetId
		elseif item.kind == "head" or item.kind == "anims" or item.kind == "body" then
			local partSet
			if item.kind == "body" and item.parts then
				partSet = {}
				for _, part in ipairs(item.parts) do
					partSet[part] = true
				end
			end
			for k, field in pairs(item.fields) do
				if not partSet or partSet[k] then clone[k] = field end
			end
		elseif item.kind == "makeup" then
			local makeupType = Enum.MakeupType[item.makeupName]
			for _, makeupDescription in ipairs(clone:GetChildren()) do
				if makeupDescription:IsA("MakeupDescription") and makeupDescription.MakeupType == makeupType then
					makeupDescription:Destroy()
				end
			end
			local makeupDescription = Instance.new("MakeupDescription")
			local assetId = item.assetId
			local order = v4[item.makeupName] or 1
			makeupDescription.AssetId = assetId
			makeupDescription.MakeupType = makeupType
			makeupDescription.Order = order
			makeupDescription.Parent = clone
		elseif item.kind == "emote" then
			local v12 = pcall(function()
				local emotes = clone:GetEmotes() or {}
				local name = item.name
				emotes[name] = { item.assetId }
				clone:SetEmotes(emotes)
				local equippedEmotes = clone:GetEquippedEmotes() or {}
				local slotSet = {}
				local flag = false
				for _, equippedEmote in ipairs(equippedEmotes) do
					slotSet[equippedEmote.Slot] = true
					if equippedEmote.Name == name then flag = true end
				end
				if not flag then
					local found
					for i = 1, 8 do
						if not slotSet[i] then
							found = i
							break
						end
					end

					if not found then
						found = 1
						for i = #equippedEmotes, 1, -1 do
							if equippedEmotes[i].Slot == 1 then table.remove(equippedEmotes, i) end
						end
					end
					local v12 = #equippedEmotes + 1
					equippedEmotes[v12] = { Slot = found, Name = name }
					clone:SetEquippedEmotes(equippedEmotes)
				end
			end)
			if not v12 then warn("[VB Outfits] could not add emote " .. tostring(item.id)) end
		elseif item.kind == "accessory" then
			accTypeSet[item.accType] = true
			v11[#v11 + 1] = {
				AssetId = item.assetId, AccessoryType = item.accType, IsLayered = item.layered,
				Order = if item.layered then v5[item.accName] or 1 else nil,
			}
		end
	end
	local v12 = {}
	for _, accessory in ipairs(clone:GetAccessories(true)) do
		if not accTypeSet[accessory.AccessoryType] then v12[#v12 + 1] = accessory end
	end
	for _, v13 in ipairs(v11) do
		v12[#v12 + 1] = v13
	end
	while #v12 > VB_OutfitConfig.MaxAccessories do
		table.remove(v12, 1)
	end
	clone:SetAccessories(v12, true)
	return clone
end

function VBOutfitCompose.blank(instance)
	local clone = instance:Clone()
	clone:SetAccessories({}, true)
	clone.Shirt = 0
	clone.Pants = 0
	clone.GraphicTShirt = 0
	clone.Face = 0
	clone.Head = 0
	for k in pairs(v9) do
		clone[k] = 0
	end
	for _, makeupDescription in ipairs(clone:GetChildren()) do
		if makeupDescription:IsA("MakeupDescription") then makeupDescription:Destroy() end
	end
	return clone
end

return VBOutfitCompose