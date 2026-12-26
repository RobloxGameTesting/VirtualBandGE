local PhinTones = {}

PhinTones.SkinId = "guitar_phin"
PhinTones.Default = "PhinClean"

PhinTones.List = {
	{ Id = "PhinClean", Name = "PHIN CLEAN", Effect = nil },
	{
		Id = "PhinChorus",
		Name = "PHIN CHORUS",
		Effect = { Class = "ChorusSoundEffect", Depth = 0.45, Mix = 0.5, Rate = 0.8 },
	},
}

local v = {}
for _, item in ipairs(PhinTones.List) do
	v[item.Id] = item
end

function PhinTones.get(key)
	return v[key]
end

function PhinTones.isPhinTone(key): boolean
	return v[key] ~= nil
end

function PhinTones.isAllowed(p, key)
	local v2 = v[key] ~= nil
	if p == PhinTones.SkinId then
		return v2
	end
	return not v2
end

function PhinTones.visibleFor(p, list)
	if p == PhinTones.SkinId then
		local ids = {}
		for _, item in ipairs(PhinTones.List) do
			table.insert(ids, item.Id)
		end
		return ids
	else
		local result = {}
		for _, item in ipairs(list) do
			if not v[item] then
				table.insert(result, item)
			end
		end
		return result
	end
end

function PhinTones.coerce(p, p2)
	if PhinTones.isAllowed(p, p2) then
		return p2
	end
	if p == PhinTones.SkinId then
		return PhinTones.Default
	end
	return nil
end

return PhinTones