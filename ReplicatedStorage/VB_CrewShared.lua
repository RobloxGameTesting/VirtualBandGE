local BAND = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_RewardsConfig")).BAND
local VBCrewShared = { CFG = BAND }
function VBCrewShared.cleanName(value)
	if type(value) ~= "string" or #value > 120 or not utf8.len(value) then
		return nil, "That name does not work."
	end
	value = value:match("^%s*(.-)%s*$")
	local v = utf8.len(value)
	if v < BAND.NAME_MIN or BAND.NAME_MAX < v then
		return nil, ("Use %d to %d characters."):format(BAND.NAME_MIN, BAND.NAME_MAX)
	end
	if value:find("[%c<>]") then return nil, "That name does not work." end
	return value
end

function VBCrewShared.find(node, id)
	if type(node) ~= "table" or node.gone then return nil end
	for i, member in ipairs(node.members) do
		if member.id == id then return member, i end
	end
	return nil
end

function VBCrewShared.new(name, p, name2, p2)
	return {
		name = name,
		leader = p,
		members = {
			{ id = p, name = name2, joined = p2 },
		},
		xp = 0,
		created = p2,
	}
end

function VBCrewShared.add(p, id, name, joined)
	if type(p) ~= "table" or p.gone then return nil, "GONE" end
	if VBCrewShared.find(p, id) then return p end
	if #p.members >= BAND.MAX_MEMBERS then return nil, "FULL" end
	table.insert(p.members, { id = id, name = name, joined = joined })
	return p
end

function VBCrewShared:remove(path)
	local _, v = VBCrewShared.find(self, path)
	if not v then return nil, "NOT_MEMBER" end
	table.remove(self.members, v)
	if #self.members == 0 then return { gone = true } end
	if self.leader == path then
		local v2 = self.members[1]
		for _, member in ipairs(self.members) do
			if member.joined < v2.joined then v2 = member end
		end
		self.leader = v2.id
	end
	return self
end

function VBCrewShared.level(value)
	local v = 1
	local v2 = math.max(0, math.floor(value or 0))
	while v * BAND.XP_STEP <= v2 do
		v2 -= v * BAND.XP_STEP
		v += 1
	end
	return v, v2, v * BAND.XP_STEP
end

function VBCrewShared.grant(p, p2)
	local bonus = p.day == p2 and p.bonus or 0
	local clamped = math.clamp(BAND.DAILY_CAP - bonus, 0, BAND.PER_MINUTE)
	return clamped, bonus + clamped
end

return VBCrewShared