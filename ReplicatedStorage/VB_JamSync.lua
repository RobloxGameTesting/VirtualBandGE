local Players = game:GetService("Players")

local VBJamSync = {}

VBJamSync.CFG = {
	MIN = 0.06,
	MAX = 0.45,
	DEFAULT = 0.12,
	MARGIN = 0.02,
	SAMPLES = 32,
	MIN_SAMPLES = 6,
	ACTIVE = 12,
	FALL = 0.05,
	LAG_MAX = 0.45,
	LEAD_ACTIVE = 8,
	LEAD_RANGE = 80,
}
local cfg = VBJamSync.CFG

VBJamSync.sync = false
VBJamSync.drumming = false

local valuesByKey = {}
local v = cfg.DEFAULT
local v2 = 0
local lastTime = os.clock()
local v3 = {}

local function update()
	local now = os.clock()
	local v4 = math.max(0, now - lastTime)
	lastTime = now
	local maxValue = 0
	local v5 = 0
	local v6 = false
	for _, v7 in pairs(valuesByKey) do
		if now - v7.last <= cfg.ACTIVE then
			v6 = true
			maxValue = math.max(maxValue, v7.n >= cfg.MIN_SAMPLES and v7.p + cfg.MARGIN or cfg.DEFAULT)
			if v7.lagAt and now - v7.lagAt <= cfg.ACTIVE then v5 = math.max(v5, v7.lag) end
		end
	end
	local v7 = v6 and math.clamp(maxValue, cfg.MIN, cfg.MAX) or cfg.DEFAULT
	v5 = math.clamp(v5, 0, cfg.LAG_MAX)
	v = v <= v7 and v7 or math.max(v7, v - cfg.FALL * v4)
	v2 = v2 <= v5 and v5 or math.max(v5, v2 - cfg.FALL * v4)
end

function VBJamSync.observe(value, value2, lag, p)
	if typeof(value) ~= "number" then return end
	local v4 = valuesByKey[value]
	if not v4 then
		v4 = { d = {}, n = 0, p = cfg.DEFAULT, last = 0, lag = 0 }
		valuesByKey[value] = v4
	end
	local now = os.clock()
	v4.n += 1
	v4.d[(v4.n - 1) % cfg.SAMPLES + 1] = math.clamp(value2 or 0, 0, 1)
	local clone = table.clone(v4.d)
	table.sort(clone)
	v4.p = clone[math.max(1, math.ceil(#clone * 0.9))]
	v4.last = now
	if lag and lag > 0 then
		v4.lag = lag
		v4.lagAt = now
	end
	if p == "drums" then v4.drumAt = now end
end

local v4
local v5 = -1
function VBJamSync.leader()
	local now = os.clock()
	if now - v5 < 0.5 then return v4 end
	v5 = now
	v4 = nil
	local localPlayer = Players.LocalPlayer
	local humanoidRootPart = localPlayer
		and localPlayer.Character
		and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return nil end
	local v6 = cfg.LEAD_RANGE
	for userId, v7 in pairs(valuesByKey) do
		if v7.drumAt and now - v7.drumAt <= cfg.LEAD_ACTIVE and userId ~= localPlayer.UserId then
			local playerByUserId = Players:GetPlayerByUserId(userId)
			local humanoidRootPart2 = playerByUserId
				and playerByUserId.Character
				and playerByUserId.Character:FindFirstChild("HumanoidRootPart")
			local magnitude = humanoidRootPart2 and (humanoidRootPart2.Position - humanoidRootPart.Position).Magnitude
			if magnitude and magnitude <= v6 then
				v6 = magnitude
				v4 = playerByUserId
			end
		end
	end
	return v4
end

function VBJamSync.myLag(): number
	if not VBJamSync.sync or VBJamSync.drumming or not VBJamSync.leader() then return 0 end
	update()
	return math.floor(math.min(v, cfg.LAG_MAX) * 1000 + 0.5) / 1000
end

function VBJamSync.playAt(userId, value, value2, p)
	if typeof(value) ~= "number" or value ~= value then return workspace:GetServerTimeNow() end
	value2 = typeof(value2) == "number" and value2 == value2 and math.clamp(value2, 0, cfg.LAG_MAX) or 0
	VBJamSync.observe(userId, workspace:GetServerTimeNow() - value, value2, p)
	update()
	local v6 = value - value2 + v + v2
	if VBJamSync.sync and not VBJamSync.drumming then
		local leader = VBJamSync.leader()
		if leader and leader.UserId == userId then v6 = value + v end
	end
	return v6
end

function VBJamSync.now()
	update()
	return v, v2
end

function VBJamSync.setSync(sync)
	VBJamSync.sync = sync == true
	for _, callback in ipairs(v3) do
		task.spawn(callback)
	end
end
function VBJamSync.onChanged(p)
	v3[#v3 + 1] = p
end

Players.PlayerRemoving:Connect(function(player) valuesByKey[player.UserId] = nil end)

return VBJamSync