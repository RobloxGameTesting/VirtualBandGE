local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))
local VB_LimitedSales = ReplicatedStorage:WaitForChild("VB_LimitedSales")
local VBLimited = { folder = VB_LimitedSales }

function VBLimited.baseId(p)
	return p.LimitedSale and (p.LimitedSale.Of or p.SkinId)
end
function VBLimited.def(p)
	local baseId = VBLimited.baseId(p)
	return baseId and VB_SkinCatalog.get(baseId).LimitedSale or nil
end
local function node(node2) -- 2 equivalent calls inferred from this helper
	local baseId = VBLimited.baseId(node2)
	return baseId and VB_LimitedSales:FindFirstChild(baseId)
end
function VBLimited.secondsLeft(seconds): number
	local v = node(seconds) -- inferred equivalent call
	return math.max(0, (v and v:GetAttribute("Ends") or 0) - workspace:GetServerTimeNow())
end
function VBLimited.on(p): boolean
	local def = VBLimited.def(p)
	return def ~= nil and (def.Always == true or VBLimited.secondsLeft(p) > 0)
end
function VBLimited.free(p)
	return VBLimited.on(p) and VBLimited.def(p).Free == true
end
function VBLimited.limited(p)
	return VBLimited.on(p) and not VBLimited.def(p).Free and not VBLimited.def(p).Always
end
function VBLimited.endText(p, callback)
	local secondsLeft = VBLimited.secondsLeft(p)
	if secondsLeft > 94608000 then return "no end date" end
	return "ends in " .. callback(secondsLeft)
end
function VBLimited.sold(p)
	local v = node(p) -- inferred equivalent call
	return v and v:GetAttribute("Sold") or 0
end
function VBLimited.left(p)
	local cap = VBLimited.def(p).Cap
	return cap and math.max(0, cap - VBLimited.sold(p))
end
function VBLimited.coins(p)
	return VBLimited.on(p) and VBLimited.def(p).Coins or nil
end
function VBLimited.robux(p)
	return VBLimited.on(p) and VBLimited.def(p).Robux or nil
end
function VBLimited.serialName(p)
	return "VB_Serial_" .. VBLimited.baseId(p)
end
function VBLimited.serial(instance, p)
	return p.LimitedSale and instance:GetAttribute(VBLimited.serialName(p)) or nil
end
function VBLimited.skins(p)
	return VBLimited.def(p).AllFinishes and VB_SkinCatalog.finishesOf(p.ModelGroup) or { p }
end
function VBLimited.changed(onAttributeChanged)
	local function watch(child) -- 2 equivalent calls inferred from this helper
		child.AttributeChanged:Connect(onAttributeChanged)
	end
	for _, child in ipairs(VB_LimitedSales:GetChildren()) do
		watch(child) -- inferred equivalent call
	end
	VB_LimitedSales.ChildAdded:Connect(function(child)
		watch(child) -- inferred equivalent call
		onAttributeChanged()
	end)
end
return VBLimited