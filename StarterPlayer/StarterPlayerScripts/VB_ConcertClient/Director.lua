local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))
local VB_Concert = require(ReplicatedStorage:WaitForChild("VB_Concert"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))

local Director = {}

local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))
local VB_Lights = require(ReplicatedStorage:WaitForChild("VB_Lights"))
local Lighting = game:GetService("Lighting")
local function playerOf(userId) -- 3 equivalent calls inferred from this helper
	if type(userId) == "number" and userId < 0 then
		return VB_SheetsBus.bandPerformers and VB_SheetsBus.bandPerformers[userId] or nil
	end
	return Players:GetPlayerByUserId(userId)
end
Director.playerOf = playerOf

local v = {
	START_WIDE = 5,
	WIDE_BETWEEN = 3,
	MIN_SHOT_HOLD = 3.2,
	SHOT_LEN_MIN = 3.2, SHOT_LEN_MAX = 5,
	MAX_FEATURE = 15,
	END_GAP = 2.2,
	SWITCH_FACTOR = 1.7,

	START_GAP = 2,
	ACTIVE_WINDOW = 6,
	REPEAT_WAIT = 5,
	MIN_FEATURE_FAIR = 6,
	BASIC_FEATURE_MAX = 9,
	IDLE_SHOT_LEN = 7.5,
	WINDOW = 4,
	RUN_GAP = 1.5,

	SOLO_RATE = 3, SOLO_SUSTAIN = 2.5,
	SOLO_RUSH = 7,
	SOLO_LONG_SUSTAIN = 6, SOLO_LONG_RATE = 1.5,
	DRUM_RUSH = 8,
	DRUM_RATE = 4,
	DRUM_QUIET_RATE = 2.5,

	WIDE_IN = 1.5, CUT_BLEND = 1, WIDE_OUT = 1.7,
	DECIDE_EVERY = 0.2,

	ENERGY_FULL = 9,
	HOT_SHOT_LEN_MIN = 1.8, HOT_SHOT_LEN_MAX = 3,
	HOT_MIN_HOLD = 1.4,
	HOT_WIDE_BETWEEN = 1.2, HOT_IDLE_SHOT_LEN = 3.5,
	ACCENT_CUT_AFTER = 0.7,
	HARD_CUT_CHANCE = 0.7,
	MOVE_AMOUNT = 0.28,
	HANDHELD = 0.006,
	PUNCH_FOV = 0.07,
	SHAKE = 0.02,
	DUTCH_CHANCE = 0.3, DUTCH_MAX = 0.14,
}

local random = Random.new()

local function lerp(p, p2, p3) -- 17 equivalent calls inferred from this helper
	return p + (p2 - p) * p3
end

local valuesByKey = {}
local v2
local flag = false
local total = 0

local function now() -- 1 equivalent call inferred from this helper
	return total
end

function Director.feed(key, p, key2)
	if not flag then return end
	local v3, part
	if p == VB_Concert.CODE_NOTE then
		local decodeNote, _, v4 = VB_Concert.decodeNote(key2)
		if decodeNote < 1 then return end
		v3 = v4 and "bass" or "guitar"
	elseif p == VB_Concert.CODE_DRUM then
		v3 = "drum"
		local pad = VB_Drums.PADS[key2]
		if pad and pad.cymbal then part = pad.part end
	elseif p == VB_Concert.CODE_PIANO then
		v3 = "piano"
	else
		return
	end
	local v4 = valuesByKey[key]
	if not v4 then
		v4 = { times = {}, kind = v3 }
		valuesByKey[key] = v4
	end
	v4.kind = v3

	v3 = now() -- inferred equivalent call
	if not v4.last or v3 - v4.last > 1.5 then v4.runStart = v3 end
	v4.last = v3
	v4.times[#v4.times + 1] = v3
	if part then v4.lastCymbal = part end

	local bandTimes = v2 and v2.bandTimes
	if bandTimes then
		if v3 - (v2.bandLast or -math.huge) > 1.5 then v2.accentAt = v3 end
		v2.bandLast = v3
		bandTimes[#bandTimes + 1] = v3
		if part == "CrashLeft" or part == "CrashRight" or part == "China" or part == "Splash" then
			v2.accentAt = v3
			v2.punch = 1
			v2.shake = math.max(v2.shake or 0, 1)
		elseif p == VB_Concert.CODE_DRUM and key2 <= 3 then
			v2.shake = math.max(v2.shake or 0, key2 == 1 and 0.25 or 0.35)
		end
	end
end

local function stats(data, p)
	local times = data.times
	while times[1] and times[1] < p - 4 do
		table.remove(times, 1)
	end
	local count = 0
	local count2 = 0
	for i = #times, 1, -1 do
		local v3 = p - times[i]
		if v3 > 3 then
			break
		end
		count += 1
		if v3 <= 1 then count2 += 1 end
	end
	local v3 = data.last and p - data.last or math.huge
	local v4 = v3 < 1.5 and data.runStart and data.last - data.runStart or 0
	return count / 3, count2, v4, v3
end

local function scoreOf(userId, data, p, p2)
	local v3, v4, v5, v6 = stats(data, p)
	if v6 > 2.2 then return 0 end
	if data.kind == "drum" then
		local v7 = v4 >= 8 or v3 >= 4 or v3 >= 2.5 and not p2
		return v7 and v3 * 0.75 + v4 * 0.1 or 0
	end
	local v7 = v3 >= 3 and v5 >= 2.5 or v4 >= 7 or v5 >= 6 and v3 >= 1.5
	if not v7 then return 0 end
	local v8 = playerOf(userId) -- inferred equivalent call

	local isLeadGuitarInput = v8 and v8:GetAttribute(VB_Stage.ROUTE_ATTR) == "LeadGuitarInput"
	return v3 * (math.min(v5, 10) / 10 + 1) * (isLeadGuitarInput and 1.2 or 1)
end

local function findKit(instance)
	local stageDrumKit = instance:FindFirstChild("StageDrumKit", true)
	if stageDrumKit and stageDrumKit:IsA("Model") then return stageDrumKit end
	for _, model in ipairs(instance:GetDescendants()) do
		if model:IsA("Model") and model:GetAttribute(VB_Stage.KIT_ATTR) then return model end
	end
	return nil
end

local v3
local v4 = -math.huge

local v5 = {
	idle = { wide = true, orbit = true, sideview = true, highview = true, overhead = true, crowd = true, duo = true },
	string = { medium = true, neck = true, instrument = true, profile = true, hero = true, face = true, orbitP = true },
	piano = { keys = true, hands = true, medium = true, profile = true, hero = true, face = true, orbitP = true },
	drum = { overhead = true, kitHigh = true, drummer = true, face = true },
}
local function roomSkips(p, key, key2) -- 3 equivalent calls inferred from this helper
	return p ~= nil and p.small and not v5[key][key2]
end

local function stageInfo()
	if v3 and v3.stage.Parent and v3.out.Parent and total - v4 < 1 then return v3 end
	v3 = nil
	local localPlayer = Players.LocalPlayer
	local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
	local nearest = VB_Stage.nearest(humanoidRootPart and humanoidRootPart.Position)
	local outputPart = VB_Stage.outputPart(nearest)
	if not (nearest and outputPart) then return nil end
	local cframe, size = nearest:GetBoundingBox()
	local kit = findKit(nearest)

	local unit = Vector3.new(0, 0, 1)
	if kit then
		local v6 = (outputPart.Position - kit:GetPivot().Position) * Vector3.new(1, 0, 1)
		if v6.Magnitude > 1 then unit = v6.Unit end
	end

	local desk = VB_Lights.desk("hall")
	local console = desk and desk:FindFirstChild("Console")
	local position = console
		and (console.Position - cframe.Position).Magnitude < 90
		and (console.Position - outputPart.Position):Dot(unit) > 5
		and console.Position
		or nil

	local hallBox, v6 = VB_Stage.hallBox(nearest)
	local small = hallBox ~= nil and math.max(v6.X - hallBox.X, v6.Z - hallBox.Z) < 60
	v3 = {
		stage = nearest, center = cframe.Position, size = size, aud = unit, kit = kit, out = outputPart, kitC = kit
			and kit:GetBoundingBox().Position
			or nil,
		floorY = cframe.Position.Y - size.Y / 2, foh = position, small = small,
	}
	v4 = total
	return v3
end

local function sideVec(vector) -- 30 equivalent calls inferred from this helper
	return vector:Cross(Vector3.new(0, 1, 0)).Unit
end

local function parts(userId)
	local plr = playerOf(userId) -- inferred equivalent call
	local character = plr and plr.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local head = character and character:FindFirstChild("Head")
	if not (humanoidRootPart and head) then return nil end
	local foundTool
	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then
			foundTool = tool
			break
		end
	end

	return {
		plr = plr, char = character, root = humanoidRootPart, head = head,
		hand = character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm"),
		handle = foundTool and foundTool:FindFirstChild("Handle"),
	}
end

local function available(p, kind): boolean
	local v6 = parts(p)
	if not v6 then return false end
	local v7 = stageInfo()
	if v7 and (v6.root.Position - v7.center).Magnitude > 95 then return false end
	if VB_Stage.inHall(v6.root.Position, 3, v7 and v7.stage) == false then return false end
	if kind == "piano" then
		local humanoid = v6.char:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		return seatPart ~= nil
			and seatPart.Parent ~= nil
			and seatPart.Parent:FindFirstChild("Keys") ~= nil
			and (not v7 or VB_Stage.stageOfInstance(seatPart) == v7.stage)
	elseif kind == "drum" then
		local humanoid = v6.char:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		local parent = seatPart and seatPart:IsA("Seat") and seatPart.Parent
		local parent2 = parent and parent.Parent
		return parent2 ~= nil
			and parent2:GetAttribute(VB_Stage.KIT_ATTR) == true
			and (not v7 or VB_Stage.stageOfInstance(parent2) == v7.stage)
	else
		if type(v6.plr) == "table" and v6.plr.isBot then
			return not v7 or v6.plr.stage == v7.stage
		end
		return v6.plr:GetAttribute(VB_Stage.ROUTE_ATTR) ~= nil and (not v7 or VB_Stage.stageOf(v6.plr) == v7.stage)
	end
end

local v6 = {}
local v7 = -math.huge
local function activeList()
	if total - v7 < 0.5 then return v6 end
	v7 = total
	local result = {}
	for k, v8 in pairs(valuesByKey) do
		if select(4, stats(v8, total)) <= 6 and available(k, v8.kind) then
			result[#result + 1] = { uid = k, kind = v8.kind }
		end
	end
	v6 = result
	return result
end

local v8 = {}

local function aim(at, lookAt, p, p2)
	return CFrame.lookAt(at, lookAt, p2 or Vector3.new(0, 1, 0)), p, lookAt
end

local function facing(p, p2) -- 9 equivalent calls inferred from this helper
	local unit = p.root.CFrame.LookVector * Vector3.new(1, 0, 1)
	if unit.Magnitude <= 0.1 then return p2.aud end
	unit = unit.Unit

	if unit:Dot(p2.aud) < 0.25 then return p2.aud end
	return unit
end

function v8.wide(shot, data, _)
	local v9 = sideVec(data.aud) * ((shot.offX or 0) * 6) -- inferred equivalent call
	local v10 = data.center
		+ data.aud * math.min(math.max(data.size.Z * 0.5, 12) + 34, 38)
		+ Vector3.new(0, 14 + (shot.offY or 0) * 4, 0)
		+ v9
	return aim(v10, data.center + Vector3.new(0, 4, 0), 60)
end

function v8.orbit(data, data2, p)
	local clamped = math.clamp((p - data.t0) / math.max(data.len or 6, 1), 0, 1)
	local v9 = clamped * clamped * (3 - clamped * 2)
	local v10 = lerp(data.orbitFrom or -0.6, data.orbitTo or 0.6, v9) -- inferred equivalent call
	local vectorToWorldSpace = CFrame.Angles(0, v10, 0):VectorToWorldSpace(data2.aud)
	local v11 = math.min(math.max(data2.size.Z * 0.5, 12) + 32, 38)
	local v12 = data2.center + vectorToWorldSpace * v11 + Vector3.new(0, 11 + (data.offY or 0) * 3, 0)
	return aim(v12, data2.center + Vector3.new(0, 4, 0), 56)
end

function v8.overhead(data, data2, p)
	if not data2.kit then return nil end
	local kitC = data2.kitC or data2.kit:GetBoundingBox().Position
	local clamped = math.clamp((p - (data.t0 or 0)) / math.max(data.len or 5, 1), 0, 1)
	local v9 = (clamped - 0.5) * 0.8 * (data.dirSign or 1)
	local vectorToWorldSpace = CFrame.Angles(0, v9, 0):VectorToWorldSpace(data2.aud)

	return aim(
		kitC + vectorToWorldSpace * 2.5 + Vector3.new(0, data2.small and 10.5 or 17, 0),
		kitC + Vector3.new(0, 1, 0),
		data2.small and 64 or 55,
		-vectorToWorldSpace
	)
end

local function pieceFocus(part)
	if part:IsA("BasePart") then return part.Position end
	local part2 = part:FindFirstChild("Plate") or part:FindFirstChild("Hi Hat")
	if not part2 then
		for _, model in ipairs(part:GetChildren()) do
			if model:IsA("Model") and not model.Name:lower():find("stand") then
				part2 = model
				break
			end
		end
	end

	part2 = part2 or part
	return part2:IsA("BasePart") and part2.Position or part2:GetBoundingBox().Position
end

local function kitPiece(p, partName) -- 2 equivalent calls inferred from this helper
	return p.kit:FindFirstChild(partName) or p.kit:FindFirstChild(partName, true)
end

function v8.kitHigh(p, data, _)
	if not data.kit then return nil end
	local kitC = data.kitC or data.kit:GetBoundingBox().Position
	return aim(
		kitC
			+ data.aud * (data.small and 8 or 11)
			+ sideVec(data.aud) * (2 * p.side) -- inferred equivalent call
			+ Vector3.new(0, data.small and 9 or 13, 0),
		kitC + Vector3.new(0, 1, 0),
		data.small and 62 or 55
	)
end

function v8.kitSide(p, data, _)
	if not data.kit then return nil end
	local kitC = data.kitC or data.kit:GetBoundingBox().Position
	return aim(
		kitC + sideVec(data.aud) * (13 * p.side) + data.aud * 3 + Vector3.new(0, 4.5, 0), -- inferred equivalent call
		kitC + Vector3.new(0, 1.5, 0),
		55
	)
end

function v8.hihat(p, p2, _)
	if not p2.kit then return nil end

	local v9 = kitPiece(p2, "HiHat") -- inferred equivalent call
	if not v9 then return nil end
	local v10 = pieceFocus(v9)
	return aim(
		v10 + p2.aud * 4.5 + sideVec(p2.aud) * (2.5 * p.side) + Vector3.new(0, 2.5, 0), -- inferred equivalent call
		v10 + Vector3.new(0, -0.5, 0),
		40
	)
end

function v8.sideview(data, data2, _)
	local v9 = if math.sin(data.phase or 0) >= 0 then 1 else -1
	local v10 = data2.aud * ((data.offX or 0) * 3)
	local v11 = data2.center
		+ sideVec(data2.aud) * (v9 * math.min(data2.size.X * 0.5 + 26, 26)) -- inferred equivalent call
		+ data2.aud * 20
		+ Vector3.new(0, 9 + (data.offY or 0) * 2, 0)
		+ v10
	return aim(v11, data2.center + Vector3.new(0, 4, 0), 58)
end

function v8.highview(p, data, _)
	local v9 = sideVec(data.aud) * ((p.offX or 0) * 5) -- inferred equivalent call
	return aim(
		data.center + data.aud * math.min(math.max(data.size.Z * 0.5, 12) + 22, 36) + Vector3.new(0, 22, 0) + v9,
		data.center + Vector3.new(0, 2, 0),
		62
	)
end

function v8.profile(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p2) -- inferred equivalent call

	local position = v9.head.Position
	return aim(
		position + sideVec(v10) * (7 * p.side) + v10 * 2 + Vector3.new(0, 0.3, 0), -- inferred equivalent call
		position + Vector3.new(0, -1, 0),
		45
	)
end

function v8.hero(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p2) -- inferred equivalent call

	local position = v9.root.Position
	return aim(
		position + v10 * 8 + sideVec(v10) * (2 * p.side) + Vector3.new(0, -1.5, 0), -- inferred equivalent call
		position + Vector3.new(0, 1.8, 0),
		50
	)
end

function v8.medium(shot, p, _)
	local v9 = parts(shot.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p) -- inferred equivalent call

	local v11 = sideVec(v10) * (3.2 * shot.side) -- inferred equivalent call
	local position = v9.head.Position
	return aim(position + v10 * 9 + v11 + Vector3.new(0, 1.2, 0), position + Vector3.new(0, -0.8, 0), 48)
end

function v8.neck(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local position = (v9.hand or v9.handle or v9.root).Position

	local v10 = facing(v9, p2) -- inferred equivalent call
	return aim(position + v10 * 3.6 + sideVec(v10) * (1.1 * p.side) + Vector3.new(0, 0.7, 0), position, 38) -- inferred equivalent call
end

function v8.instrument(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local position = (v9.handle or v9.root).Position

	local v10 = facing(v9, p2) -- inferred equivalent call
	return aim(position + v10 * 5.5 + sideVec(v10) * (1.8 * p.side) + Vector3.new(0, 0.3, 0), position, 45) -- inferred equivalent call
end

function v8.over(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p2) -- inferred equivalent call

	local position = v9.head.Position
	return aim(
		position - v10 * 4.2 + sideVec(v10) * (1.7 * p.side) + Vector3.new(0, 1.3, 0), -- inferred equivalent call
		position + v10 * 22 + Vector3.new(0, -0.5, 0),
		64
	)
end

function v8:amp(p, _)
	local v9 = parts(self.uid)
	if not v9 then return nil end
	local attribute = v9.plr:GetAttribute(VB_Stage.ROUTE_ATTR)
	if not attribute then return nil end

	if self.ampRoute ~= attribute or not self.ampPos then
		local child = p.stage:FindFirstChild(attribute, true)
		if not child then return nil end
		local position = child:GetBoundingBox().Position
		self.ampRoute = attribute
		self.ampPos = position
	end
	local ampPos = self.ampPos
	local position = v9.root.Position
	local magnitude = (ampPos - position).Magnitude
	if magnitude < 1 then return nil end
	local v10 = (position + ampPos) / 2 + Vector3.new(0, 2.5, 0)
	local v11 = (ampPos - position) * Vector3.new(1, 0, 1)
	local vector = v11.Magnitude > 0.1 and v11.Unit:Cross(Vector3.new(0, 1, 0)) or sideVec(p.aud) -- inferred equivalent call
	if vector:Dot(p.aud) < 0 then vector = -vector end
	local unit = (vector + p.aud * 0.35).Unit
	return aim(v10 + unit * (magnitude * 0.8 + 11) + Vector3.new(0, 2, 0), v10, 52)
end

function v8.kit(p, data, _)
	if not data.kit then return nil end
	local kitC = data.kitC or data.kit:GetBoundingBox().Position
	return aim(
		kitC + data.aud * 15 + sideVec(data.aud) * (4 * p.side) + Vector3.new(0, 7.5, 0), -- inferred equivalent call
		kitC + Vector3.new(0, 1, 0),
		55
	)
end

function v8.cymbal(p, p2, _)
	if not p2.kit then return nil end
	local v9 = kitPiece(p2, p.partName or "Ride") -- inferred equivalent call
	if not v9 then return nil end
	local v10 = pieceFocus(v9)
	return aim(v10 + p2.aud * 5.5 + sideVec(p2.aud) * (3 * p.side) + Vector3.new(0, 1.2, 0), v10, 42) -- inferred equivalent call
end

function v8.drumBack(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local position = v9.head.Position
	return aim(
		position - p2.aud * 4.5 + sideVec(p2.aud) * (2 * p.side) + Vector3.new(0, 2.6, 0), -- inferred equivalent call
		position + p2.aud * 24 + Vector3.new(0, -1, 0),
		66
	)
end

function v8.drummer(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local position = v9.head.Position
	return aim(
		position + p2.aud * 5 + sideVec(p2.aud) * (6 * p.side) + Vector3.new(0, 3.2, 0), -- inferred equivalent call
		position + Vector3.new(0, -1, 0),
		48
	)
end

local function keyboardOf(p) -- 2 equivalent calls inferred from this helper
	local humanoid = p.char:FindFirstChildOfClass("Humanoid")
	local seatPart = humanoid and humanoid.SeatPart
	local parent = seatPart and seatPart.Parent
	return parent and parent:FindFirstChild("Keys") and parent or nil
end
function v8.keys(data, _, p)
	local v9 = parts(data.uid)
	if not v9 then return nil end
	local v10 = keyboardOf(v9) -- inferred equivalent call
	if not v10 then return nil end
	local pivot = v10:GetPivot()
	local v11 = math.sin((p - (data.t0 or 0)) * 0.2) * 0.6
	return aim(
		(pivot * CFrame.new(1.6 * data.side + v11, 6.4, 3.4)).Position,
		(pivot * CFrame.new(0, 3.5, -1.1)).Position,
		46
	)
end
function v8.hands(p, _, p2)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = keyboardOf(v9) -- inferred equivalent call
	if not v10 then return nil end
	local pivot = v10:GetPivot()
	local v11 = math.sin((p2 - (p.t0 or 0)) * 0.25) * 1.2
	return aim(
		(pivot * CFrame.new(v11, 8.2, -0.2)).Position,
		(pivot * CFrame.new(v11 * 0.6, 3.2, -0.7)).Position,
		50,
		-pivot.LookVector
	)
end

local function shotU(p, p2) -- 8 equivalent calls inferred from this helper
	local clamped = math.clamp((p2 - (p.t0 or 0)) / math.max(p.len or 6, 1), 0, 1)
	return clamped * clamped * (3 - clamped * 2)
end
local function lipOf(data) -- 10 equivalent calls inferred from this helper
	return data.out.Position
end
local function atY(p, y): Vector3 -- 10 equivalent calls inferred from this helper
	return Vector3.new(p.X, y, p.Z)
end

function v8.crane(p, data, p2)
	local v9 = shotU(p, p2) -- inferred equivalent call
	local v10 = sideVec(data.aud) * ((p.offX or 0) * 8) -- inferred equivalent call
	local v11 = atY(lipOf(data) + data.aud * 30 + v10, data.floorY + 6) -- inferred equivalent call
	local v12 = atY(lipOf(data) + data.aud * 15 + v10 * 0.4, data.floorY + 19) -- inferred equivalent call
	if (p.dirSign or 1) < 0 then v12, v11 = v11, v12 end
	return aim(v11:Lerp(v12, v9), data.center + Vector3.new(0, 5, 0), 58)
end

function v8.crowd(data, data2, p)
	local v9 = sideVec(data2.aud) * (math.sin((p - (data.t0 or 0)) * 0.3) * 0.8) -- inferred equivalent call
	local v10 = atY( -- inferred equivalent call
		lipOf(data2) + data2.aud * (20 + (data.offY or 0) * 6) + sideVec(data2.aud) * ((data.offX or 0) * 11) + v9, -- inferred equivalent call
		data2.floorY + 5.4
	)
	return aim(v10, data2.center + Vector3.new(0, 6, 0), 60)
end

function v8.foh(p, data, p2)
	if not data.foh then return nil end
	local v9 = shotU(p, p2) -- inferred equivalent call

	local v10 = data.foh
		+ data.aud * 3.4
		+ sideVec(data.aud) * (lerp(-1.5, 1.5, v9) * (p.dirSign or 1)) -- inferred equivalent call
		+ Vector3.new(0, 2.4, 0)
	return aim(v10, data.center + Vector3.new(0, 1.5, 0), 50)
end

function v8.rig(p, data, p2)
	local v9 = shotU(p, p2) -- inferred equivalent call
	local unit = sideVec(data.aud) -- inferred equivalent call
	local v10 = math.min(data.size.X * 0.4, 18)
	local v11 = lerp(-v10, v10, v9) * (p.dirSign or 1) -- inferred equivalent call
	return aim(
		atY(lipOf(data) + data.aud * 3 + unit * v11, data.floorY + 21), -- inferred equivalent call
		data.center + unit * (v11 * 0.3) + Vector3.new(0, 1, 0),
		62
	)
end

function v8.reverse(p, data, _)
	local v9 = (data.kitC or data.center) - data.aud * 5
	local v10 = v9 + sideVec(data.aud) * ((p.offX or 0) * 7) + Vector3.new(0, 9 + (p.offY or 0) * 2, 0) -- inferred equivalent call
	return aim(v10, atY(lipOf(data) + data.aud * 26, data.floorY + 4), 72) -- inferred equivalent call
end

function v8.pit(p, data, _)
	local v9 = atY(lipOf(data) + data.aud * 4 + sideVec(data.aud) * ((p.offX or 0) * 9), data.floorY + 2.4) -- inferred equivalent call
	return aim(v9, data.center + Vector3.new(0, 9, 0) - data.aud * 3, 74)
end

function v8.steadicam(p, data, p2)
	local v9 = shotU(p, p2) -- inferred equivalent call
	local unit = sideVec(data.aud) -- inferred equivalent call
	local v10 = math.min(data.size.X * 0.45, 20)
	local v11 = lerp(-v10, v10, v9) * (p.dirSign or 1) -- inferred equivalent call
	return aim(
		atY(lipOf(data) + data.aud * 7 + unit * v11, data.floorY + 6.5), -- inferred equivalent call
		data.center + unit * (v11 * 0.5) + Vector3.new(0, 4, 0),
		52
	)
end

function v8.duo(p, p2, p3)
	local v9 = p.pair and parts(p.pair[1])
	local v10 = p.pair and parts(p.pair[2])
	if not (v9 and v10) then return nil end
	local position = v9.head.Position
	local position2 = v10.head.Position
	local midpoint = (position + position2) / 2
	local magnitude = (position2 - position).Magnitude
	local v11 = shotU(p, p3) -- inferred equivalent call

	local unit = sideVec(p2.aud) -- inferred equivalent call
	return aim(
		midpoint
			+ p2.aud * (magnitude * 0.85 + 7)
			+ unit * (lerp(-2, 2, v11) * (p.dirSign or 1)) -- inferred equivalent call
			+ Vector3.new(0, 1.5, 0),
		midpoint + Vector3.new(0, -1, 0),
		50
	)
end

function v8.lowDolly(p, data, p2)
	local v9 = shotU(p, p2) -- inferred equivalent call
	local unit = sideVec(data.aud) -- inferred equivalent call
	local v10 = math.min(data.size.X * 0.42, 18)
	local v11 = lerp(-v10, v10, v9) * (p.dirSign or 1) -- inferred equivalent call
	return aim(
		atY(lipOf(data) + data.aud * 4.5 + unit * v11, data.floorY + 3.2), -- inferred equivalent call
		data.center + unit * (v11 * 0.4) + Vector3.new(0, 5, 0),
		64
	)
end

function v8.drone(p, data, p2)
	local v9 = shotU(p, p2) -- inferred equivalent call
	local v10 = sideVec(data.aud) * ((p.offX or 0) * 6) -- inferred equivalent call
	local v11 = atY(lipOf(data) + data.aud * 40 + v10, data.floorY + 20) -- inferred equivalent call
	local v12 = atY(lipOf(data) + data.aud * 13 + v10 * 0.3, data.floorY + 11) -- inferred equivalent call
	return aim(v11:Lerp(v12, v9), data.center + Vector3.new(0, 3, 0), 60)
end

function v8.face(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p2) -- inferred equivalent call

	local position = v9.head.Position
	return aim(position + v10 * 3.4 + sideVec(v10) * (0.9 * p.side) + Vector3.new(0, 0.25, 0), position, 32) -- inferred equivalent call
end

function v8.orbitP(p, p2, p3)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p2) -- inferred equivalent call
	local v11 = lerp(-0.95, 0.95, shotU(p, p3)) * (p.dirSign or 1) -- inferred equivalent call
	local vectorToWorldSpace = CFrame.Angles(0, v11, 0):VectorToWorldSpace(v10)
	local position = v9.head.Position
	return aim(position + vectorToWorldSpace * 7.5 + Vector3.new(0, 0.6, 0), position + Vector3.new(0, -1, 0), 46)
end

function v8.silhouette(p, p2, _)
	local v9 = parts(p.uid)
	if not v9 then return nil end
	local v10 = facing(v9, p2) -- inferred equivalent call

	local position = v9.root.Position
	return aim(
		position - v10 * 5 + sideVec(v10) * (1.4 * p.side) + Vector3.new(0, -0.6, 0), -- inferred equivalent call
		v9.head.Position + v10 * 12 + Vector3.new(0, 7, 0),
		70
	)
end

local v9 = {
	crane = true,
	foh = true,
	rig = true,
	steadicam = true,
	duo = true,
	lowDolly = true,
	drone = true,
	orbitP = true,
}

local v10 = {
	{ "wide", 1, 0.35 }, { "orbit", 1, 0.5 }, { "sideview", 0.6, 0.35 }, { "highview", 0.5, 0.3 }, {
		"overhead",
		0.5,
		0.55,
	},
	{ "crane", 0.8, 1 }, { "crowd", 0.9, 0.8 }, { "foh", 0.8, 0.45 }, { "rig", 0.35, 1 }, { "reverse", 0.25, 1.2 }, {
		"pit",
		0.3,
		1,
	},
	{ "steadicam", 0.7, 0.7 },

	{ "duo", 0.55, 0.6 }, { "lowDolly", 0.45, 0.8 }, { "drone", 0.4, 0.75 },
}
local v11 = { duo = true }
local v12 = {
	string = {
		{ "medium", 0.22 }, { "neck", 0.2 }, { "instrument", 0.12 }, { "amp", 0.16 }, { "profile", 0.14 }, {
			"hero",
			0.14,
		}, { "over", 0.12 },
		{ "face", 0.09 }, { "orbitP", 0.13 }, { "silhouette", 0.09 },
	}, piano = {
		{ "keys", 0.3 },
		{ "hands", 0.22 },
		{ "medium", 0.18 },
		{ "profile", 0.15 },
		{ "hero", 0.15 },
		{ "face", 0.1 },
		{ "orbitP", 0.12 },
	},
	drum = {
		{ "overhead", 0.3 }, { "kitHigh", 0.13 }, { "kitSide", 0.13 }, { "kit", 0.1 }, { "cymbal", 0.12 }, {
			"hihat",
			0.1,
		}, { "drummer", 0.08 }, { "drumBack", 0.1 },
		{ "face", 0.06 }, { "silhouette", 0.07 },
	},
}
local v13 = {
	overhead = true,
	kitHigh = true,
	kitSide = true,
	kit = true,
	cymbal = true,
	hihat = true,
	drumBack = true,
}

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true
local raycastParams2 = RaycastParams.new()
raycastParams2.FilterType = Enum.RaycastFilterType.Exclude
raycastParams2.RespectCanCollide = true
local v14 = -math.huge
local lastUid

local function avoidClip(p, origin, p2)
	if not origin then return p end

	local v15 = v3 ~= nil and v3.small == true
	local uid = v15 and v2 and v2.shot and v2.shot.uid or nil
	if total - v14 > 0.5 or uid ~= lastUid then
		v14 = total
		lastUid = uid
		local filterDescendantsInstances = {}
		if v15 then
			local v16 = uid and parts(uid)
			if v16 then filterDescendantsInstances[1] = v16.char end
			local character = Players.LocalPlayer.Character
			if character then
				filterDescendantsInstances[#filterDescendantsInstances + 1] = character
			end
		else
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Character then
					filterDescendantsInstances[#filterDescendantsInstances + 1] = player.Character
				end
			end
			local VB_BandBots = workspace:FindFirstChild("VB_BandBots")
			if VB_BandBots then
				filterDescendantsInstances[#filterDescendantsInstances + 1] = VB_BandBots
			end
		end
		raycastParams2.FilterDescendantsInstances = filterDescendantsInstances

		local clone = table.clone(filterDescendantsInstances)
		local v16 = v3
		if v16 and v16.kit then clone[#clone + 1] = v16.kit end
		raycastParams.FilterDescendantsInstances = clone
	end
	local position = p.Position
	local v16 = position - origin
	local magnitude = v16.Magnitude
	if magnitude < 3 then return p end
	local raycastResult = workspace:Raycast(
		origin,
		v16.Unit * (magnitude + 0.8),
		p2 and raycastParams or raycastParams2
	)
	if not raycastResult then return p end
	local v17 = math.max(raycastResult.Distance - 0.9, 2.5)
	if magnitude <= v17 then return p end
	if v15 and raycastResult.Distance - 0.9 < 2.5 and v2 then v2.blockedAt = total end
	return CFrame.new(origin + v16.Unit * v17) * (p - p.Position)
end

local function reaim(p, from, lookAt)
	if lookAt then
		local v15 = lookAt - from
		if v15.Magnitude > 0.5 and math.abs(v15.Unit.Y) < 0.93 then
			return CFrame.lookAt(from, lookAt, Vector3.new(0, 1, 0))
		end
	end
	return CFrame.new(from) * (p - p.Position)
end

local function keepInHall(p, lookAt) -- 3 equivalent calls inferred from this helper
	local position = p.Position
	local hallClamp = VB_Stage.hallClamp(position, 2.5, nil, v3 and v3.stage)
	if hallClamp == position then return p end
	return reaim(p, hallClamp, lookAt)
end

local from, v15

local function smooth(p)
	return p * p * (3 - 2 * p)
end

local v16 = {
	neck = true,
	instrument = true,
	hihat = true,
	cymbal = true,
	profile = true,
	hands = true,
	drummer = true,
	medium = true,
	keys = true,
	face = true,
}
local v17 = { "push", "pull", "truck", "crane", "arc", "zoom" }
local v18 = { crowd = true, pit = true, steadicam = true, foh = true, lowDolly = true }

local function setShot(shot, blendDur)
	shot.t0 = total
	shot.phase = random:NextNumber(0, 2 * math.pi)
	local energy = v2.energy or 0
	v2.shot = shot
	v2.shotSince = total
	v2.shotLen = lerp(random:NextNumber(3.2, 5), random:NextNumber(1.8, 3), energy) -- inferred equivalent call
	shot.len = (shot.uid and v2.shotLen or 7.5 + -4 * energy) + (blendDur or 0)
	shot.move = v17[random:NextInteger(1, #v17)]
	shot.dirSign = if random:NextInteger(0, 1) == 0 then -1 else 1
	shot.amt = 0.28 * random:NextNumber(0.6, 1.2) * (1 + energy * 0.5)
	shot.offX, shot.offY = random:NextNumber(-1, 1), random:NextNumber(-1, 1)
	shot.fovMul = random:NextNumber(0.9, 1.08)
	if shot.name == "orbit" then
		local number = random:NextNumber(0.3, 0.75)
		shot.orbitFrom, shot.orbitTo = -number * shot.dirSign, number * shot.dirSign
		local amt = shot.amt * 0.5
		shot.move = "push"
		shot.amt = amt
	end
	if v9[shot.name] then
		shot.move = nil
		shot.fovMul = 1
	end
	shot.roll = 0
	if v16[shot.name] and energy > 0.55 and random:NextNumber() < 0.3 then
		shot.roll = shot.dirSign * random:NextNumber(0.5, 1) * 0.14
	end
	local v19 = v2
	local fromFov = v15
	v2.from = from
	v19.fromFov = fromFov
	local v20 = v2
	v2.blend = 0
	v20.blendDur = blendDur
	local v21 = v2
	v2.track = nil
	v21.trackFov = nil

	if v11[shot.name] then
		local v22 = activeList()
		if shot.name == "duo" and #v22 >= 2 then
			local integer = random:NextInteger(1, #v22)
			local v23 = (integer + random:NextInteger(0, #v22 - 2)) % #v22 + 1
			shot.pair = { v22[integer].uid, v22[v23].uid }
		end
	end
end

local function pickShotName(kind, p, p2, p3)
	if p2 then
		return if kind == "drum" then "overhead" elseif kind == "piano" then "keys" else "medium"
	else
		local v19 = if kind == "drum" then "drum" elseif kind == "piano" then "piano" else "string"
		local v20 = v12[v19]
		local v21 = not (p3 and p3.kit)
		local total2 = 0
		for _, v22 in ipairs(v20) do
			if v22[1] ~= p and not (v21 and v13[v22[1]]) and not roomSkips(p3, v19, v22[1]) then -- inferred equivalent call
				total2 += v22[2]
			end
		end
		local v22 = random:NextNumber() * total2
		local total3 = 0
		for _, v23 in ipairs(v20) do
			if v23[1] ~= p and not (v21 and v13[v23[1]]) and not roomSkips(p3, v19, v23[1]) then -- inferred equivalent call
				total3 += v23[2]
				if v22 <= total3 then return v23[1] end
			end
		end

		return if kind == "drum" then "overhead" else "medium"
	end
end

local function pickIdleName(p)
	local v19 = stageInfo()
	local energy = v2 and v2.energy or 0
	local v20 = {}
	local total2 = 0
	local v21 = #activeList() >= 2
	for _, v22 in ipairs(v10) do
		local v23 = v22[1]
		local v24 = v23 ~= p
			and (v23 ~= "overhead" or not not (v19 and v19.kit))
			and (v23 ~= "foh" or not not (v19 and v19.foh))
			and not (v11[v23] and not v21)
			and not roomSkips(v19, "idle", v23) -- inferred equivalent call
		if v24 then
			local v25 = lerp(v22[2], v22[3], energy) -- inferred equivalent call
			v20[#v20 + 1] = { v23, v25 }
			total2 += v25
		end
	end
	local v22 = random:NextNumber() * total2
	for _, v23 in ipairs(v20) do
		v22 -= v23[2]
		if v22 <= 0 then return v23[1] end
	end
	return "wide"
end

local function applyMove(p, p2, lookAt, shot)
	if not (lookAt and shot.move) then return p, p2 end
	local clamped = math.clamp((total - shot.t0) / math.max(shot.len or 5, 0.5), 0, 1)
	local v19 = clamped * clamped * (3 - clamped * 2)
	local v20 = v19 - 0.5
	local v21 = v20 * shot.dirSign
	local amt = shot.amt or 0
	local v22 = p.Position
	local v23 = v22 - lookAt
	local magnitude = v23.Magnitude
	if magnitude < 0.5 then return p, p2 end
	p2 *= shot.fovMul or 1
	local move = shot.move
	if move == "push" then
		v22 = lookAt + v23 * (1 - amt * v20 * 1.2)
	elseif move == "pull" then
		v22 = lookAt + v23 * (1 + amt * v20 * 1.2)
	elseif move == "truck" then
		v22 += p.RightVector * (magnitude * amt * v21 * 0.9)
	elseif move == "crane" then
		v22 += Vector3.new(0, 1, 0) * (magnitude * amt * v21 * 0.6)
	elseif move == "arc" then
		v22 = lookAt + CFrame.Angles(0, amt * v21 * 1.6, 0):VectorToWorldSpace(v23)
	elseif move == "zoom" then
		p2 *= 1 - amt * v20 * 0.7
	end

	return reaim(p, v22, lookAt), p2
end

local function makeShot(name, uid, kind, side) -- 3 equivalent calls inferred from this helper
	local v19 = valuesByKey[uid]
	return { name = name, uid = uid, kind = kind, side = side, partName = v19 and v19.lastCymbal }
end

local function beginFeature(uid, kind, p, p2)
	local v19 = v2
	local v20 = v2
	v2.mode = "feature"
	v19.uid = uid
	v20.kind = kind
	v2.featureSince = total
	v2.done[uid] = true
	v2.side = if random:NextInteger(0, 1) == 0 then -1 else 1
	local name = pickShotName(kind, nil, (v2.energy or 0) < 0.5, p)
	setShot(makeShot(name, uid, kind, v2.side), if p2 then 0 else lerp(1.5, 0.6, v2.energy or 0)) -- inferred equivalent call
end

local function endFeature(p)
	local v19 = valuesByKey[v2.uid]
	if v19 then
		v19.lastEnd = total
		v19.featuredTotal = (v19.featuredTotal or 0) + (total - v2.featureSince)
	end
	local v20 = v2
	local v21 = v2
	v20.lastUid, v21.lastEnd = v2.uid, total
	local v22 = v2
	local v23 = v2
	v2.mode = "wide"
	v22.uid = nil
	v23.kind = nil
	local energy = v2.energy or 0
	v2.nextFeatureAt = total + (p or lerp(3, 1.2, energy)) -- inferred equivalent call

	setShot({ name = pickIdleName(nil) }, lerp(1.7, 0.7, energy)) -- inferred equivalent call
end

local function pickCandidate(p)
	local v19 = total
	local v20 = false
	for k, v21 in pairs(valuesByKey) do
		if v21.kind ~= "drum" and scoreOf(k, v21, v19, false) > 0 then v20 = true end
	end
	for k in pairs(v2.done) do
		local v21 = valuesByKey[k]
		if not (v21 and available(k, v21.kind)) then v2.done[k] = nil end
	end
	local v21 = {}
	local flag2 = false
	for k, v22 in pairs(valuesByKey) do
		if k ~= p and available(k, v22.kind) then
			local v23 = select(4, stats(v22, v19))
			if v23 <= 2 then
				v21[#v21 + 1] = k
			elseif v23 <= 6 and not v2.done[k] then
				flag2 = true
			end
		end
	end
	local function best(list)
		local v22, v23, kind, v24
		for _, item in ipairs(list) do
			local v25 = valuesByKey[item]
			local v26 = scoreOf(item, v25, v19, v20)
			local v27 = math.min(v19 - (v25.lastEnd or v19 - 60), 40)
			local v28 = (1 + v26) * (v27 / 20 + 1) / (1 + (v25.featuredTotal or 0) / 30)
			if not v23 or v23 < v28 then
				v22 = item
				v23 = v28
				kind = v25.kind
				v24 = v26
			end
		end
		return v22, v23, kind, v24
	end
	local v22 = {}
	for _, v23 in ipairs(v21) do
		if not v2.done[v23] then v22[#v22 + 1] = v23 end
	end
	if #v22 > 0 then return best(v22) end
	if p or #v21 == 0 then return nil end
	if flag2 and v19 < v2.lastEnd + 5 then return nil end

	table.clear(v2.done)
	local v23 = {}
	for _, v24 in ipairs(v21) do
		if v24 ~= v2.lastUid or #v21 == 1 then v23[#v23 + 1] = v24 end
	end
	return best(v23)
end

function Director.start(from2, fromFov)
	from2 = keepInHall(from2) -- inferred equivalent call
	table.clear(valuesByKey)
	flag = true
	total = 0
	v14 = -math.huge
	v3 = nil
	v4 = -math.huge
	from = from2
	v15 = fromFov
	v2 = {
		mode = "wide",
		shot = { name = "wide", t0 = 0, phase = 0 }, shotSince = 0, shotLen = 0,
		from = from2, fromFov = fromFov, blend = 0, blendDur = 1.6, nextFeatureAt = 5, decideAt = 0, side = 1,

		done = {}, lastUid = nil, lastEnd = -math.huge,
		bandTimes = {},
		energy = 0,
		punch = 0,
		shake = 0,
		accentAt = nil,
		accentSeen = nil,
	}
	v7 = -math.huge

	local depthOfFieldEffect = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")

	local UserInputService = game:GetService("UserInputService")
	if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
		depthOfFieldEffect = nil
	end
	if depthOfFieldEffect then
		v2.dof = depthOfFieldEffect
		v2.dofSaved = {
			depthOfFieldEffect.Enabled,
			depthOfFieldEffect.FocusDistance,
			depthOfFieldEffect.InFocusRadius,
			depthOfFieldEffect.FarIntensity,
			depthOfFieldEffect.NearIntensity,
		}
	end
end

function Director.stop()
	flag = false
	if v2 and v2.dof and v2.dofSaved then
		local dof = v2.dof
		local dofSaved = v2.dofSaved
		local enabled = dofSaved[1]
		local focusDistance = dofSaved[2]
		local inFocusRadius = dofSaved[3]
		local farIntensity = dofSaved[4]
		local nearIntensity = dofSaved[5]
		dof.Enabled = enabled
		dof.FocusDistance = focusDistance
		dof.InFocusRadius = inFocusRadius
		dof.FarIntensity = farIntensity
		dof.NearIntensity = nearIntensity
	end
	v2 = nil
	from = nil
	v15 = nil
	table.clear(valuesByKey)
end

function Director.featured()
	if not v2 then return nil end
	if v2.mode == "feature" and v2.uid then return v2.uid, v2.kind end
	return nil
end

function Director.listenerCFrame(): nil | CFrame
	local v19 = stageInfo()
	if not v19 then return nil end
	local position = v19.out.Position
	return CFrame.lookAt(position + v19.aud * 18, position)
end

function Director.caption()
	if not v2 then return "" end
	if v2.mode ~= "feature" then return "STAGE" end
	local v19 = playerOf(v2.uid) -- inferred equivalent call
	local displayName = v19 and v19.DisplayName or "?"
	local attribute = v19 and v19:GetAttribute(VB_Stage.ROUTE_ATTR)
	local v20 = attribute and VB_Stage.INPUTS[attribute]
	local v21

	if v2.kind == "drum" then
		v21 = "DRUMS"
	elseif v2.kind == "piano" then
		v21 = "KEYS"
	else
		v21 = string.upper(v2.kind) .. (v20 and " via " .. v20.label or "")
	end
	return v21 .. "  ·  " .. displayName
end

function Director.step(dt)
	if not v2 then return nil end
	total += dt
	local v19 = stageInfo()
	if not v19 then return nil end

	local bandTimes = v2.bandTimes
	while bandTimes[1] and bandTimes[1] < total - 2 do
		table.remove(bandTimes, 1)
	end
	local clamped = math.clamp(#bandTimes / 2 / 9, 0, 1)
	v2.energy += (clamped - v2.energy) * (1 - math.exp(-dt * (v2.energy < clamped and 2.5 or 0.6)))
	local energy = v2.energy

	local v20 = false
	if v2.accentAt and v2.accentAt ~= v2.accentSeen then
		v2.accentSeen = v2.accentAt
		v20 = total - v2.accentAt < 0.15
	end

	if total >= v2.decideAt or v20 then
		v2.decideAt = total + 0.2
		local v21 = v20 and random:NextNumber() < 0.7
		if v2.mode == "wide" then
			local v22, v23
			local v24 = lerp(3, 1.2, energy) -- inferred equivalent call

			if v24 <= total - v2.shotSince and total >= v2.nextFeatureAt then
				local v25, _, v26 = pickCandidate(nil)
				v22 = v25
				v23 = v26
			end
			if v22 then
				beginFeature(v22, v23, v19, v21)
			elseif total - v2.shotSince >= lerp(7.5, 3.5, energy) or v20 and v24 <= total - v2.shotSince then -- inferred equivalent call
				setShot({ name = pickIdleName(v2.shot.name) }, if v21 then 0 elseif v20 then 0.35 else 1)
			end
		else
			local v22 = valuesByKey[v2.uid]
			local v23 = total - v2.shotSince
			local v24 = total - v2.featureSince
			if not (v22 and available(v2.uid, v2.kind)) then
				endFeature()
			elseif lerp(3.2, 1.4, energy) * (v20 and 0.7 or 1) <= v23 then -- inferred equivalent call
				local v25 = select(4, stats(v22, total))
				local v26 = scoreOf(v2.uid, v22, total, true)
				local v27 = if v26 > 0 then 15 else 9
				local v28, _, _, v29 = pickCandidate(v2.uid)
				if v25 > 2.2 or v27 <= v24 then
					endFeature()
				elseif v28 and v24 >= 6 and (v26 <= 0 or v26 * 1.7 < v29) then
					endFeature(math.max(lerp(3, 1.2, energy) - 0.5, 0.8)) -- inferred equivalent call
				elseif v2.shotLen <= v23 or v20 then
					local name = pickShotName(v2.kind, v2.shot.name, false, v19)
					if name == v2.shot.name then v2.side = -v2.side end
					if v20 or random:NextNumber() < 0.5 then v2.side = -v2.side end

					setShot(
						makeShot(name, v2.uid, v2.kind, v2.side), -- inferred equivalent call
						if v21 then 0 elseif v20 then 0.35 else lerp(1, 0.55, energy) -- inferred equivalent call
					)
				end
			end
		end
	end

	local wide = v8[v2.shot.name] or v8.wide
	local track, v21, v22 = wide(v2.shot, v19, total)
	if not track then
		if v2.shot.uid then track, v21, v22 = v8.medium(v2.shot, v19, total) end
		if not track then track, v21, v22 = v8.wide(v2.shot, v19, total) end
	end
	if not track then
		track = from
		v21 = v15
	end
	local trackFov
	track, trackFov = applyMove(track, v21, v22, v2.shot)
	local v23 = v13[v2.shot.name] == true or v2.shot.name == "drummer" or v2.shot.name == "reverse"
	track = keepInHall(track, v22) -- inferred equivalent call
	track = avoidClip(track, v22, v23)
	track = keepInHall(track, v22) -- inferred equivalent call

	if v2.blockedAt == total and total - v2.shotSince > 0.3 and total - (v2.blockSwapAt or -10) > 1 then
		v2.blockSwapAt = total
		if v2.mode == "feature" and v2.uid then
			v2.side = -v2.side
			setShot(makeShot(pickShotName(v2.kind, v2.shot.name, false, v19), v2.uid, v2.kind, v2.side), 0.35) -- inferred equivalent call
		else
			setShot({ name = pickIdleName(v2.shot.name) }, 0.35)
		end
	end
	local v24 = track.Position - v19.center
	local v25 = math.max(v19.size.X, v19.size.Z) + 70
	if v25 < v24.Magnitude then track = reaim(track, v19.center + v24.Unit * v25, v22) end
	if v2.shot.roll and v2.shot.roll ~= 0 then track *= CFrame.Angles(0, 0, v2.shot.roll) end

	if v2.track then
		local v26 = v2.trackPos - track.Position
		local trackVel = v2.trackVel
		local v27 = math.exp(-7 * dt)
		v2.trackVel = (trackVel - (trackVel + v26 * 7) * (7 * dt)) * v27
		v2.trackPos = track.Position + (v26 + (trackVel + v26 * 7) * dt) * v27
		v2.trackRot = v2.trackRot:Lerp(track - track.Position, 1 - math.exp(-dt * 6))
		v2.track = CFrame.new(v2.trackPos) * v2.trackRot
		v2.trackFov += (trackFov - v2.trackFov) * (1 - math.exp(-dt * 6))
	else
		local v26 = v2
		v2.track = track
		v26.trackFov = trackFov
		local v27 = v2
		local v28 = v2
		local v29 = v2
		local position = track.Position
		local trackRot = track - track.Position
		v27.trackPos = position
		v28.trackVel = Vector3.new(0, 0, 0)
		v29.trackRot = trackRot
	end

	if v2.blend == 0 and v2.from == nil then
		local v26 = v2
		local v27 = v2
		v26.from, v27.fromFov = v2.track, v2.trackFov
	end

	v2.blend = math.min(1, v2.blend + dt / math.max(v2.blendDur, 0.01))
	local blend = v2.blend
	local v26 = blend * blend * blend * (blend * (blend * 6 - 15) + 10)
	from = (v2.from or v2.track):Lerp(v2.track, v26)
	v15 = (v2.fromFov or v2.trackFov) + (v2.trackFov - (v2.fromFov or v2.trackFov)) * v26

	v2.punch *= math.exp(-dt * 5)
	v2.shake *= math.exp(-dt * 7)
	local v27 = if v16[v2.shot.name] then 3 elseif v2.shot.uid or v18[v2.shot.name] then 2 else 1
	local v28 = 0.006 * v27 * (0.6 + energy)
	local v29 = 0.02 * v2.shake
	local x = total * 0.6
	local x2 = total * 9
	local v30 = math.noise(x, 1.3) * v28 + math.noise(x2, 7.1) * v29
	local v31 = math.noise(x, 4.7) * v28 + math.noise(x2, 2.9) * v29
	local v32 = math.noise(x, 8.2) * v28 * 0.5 + math.noise(x2, 5.5) * v29 * 0.5

	local dof = v2.dof
	if dof and dof.Parent then
		local isOver = v16[v2.shot.name] or v2.shot.name == "over" or v2.shot.name == "drumBack"
		local magnitude = v22 and (v22 - from.Position).Magnitude or 30
		dof.Enabled = true
		dof.FocusDistance += (magnitude - dof.FocusDistance) * (1 - math.exp(-dt * 4))
		dof.InFocusRadius = if isOver then 3 else 18
		dof.FarIntensity = if isOver then 0.45 else 0.12
		dof.NearIntensity = 0
	end
	return from * CFrame.Angles(v30, v31, v32), v15 * (1 - 0.07 * v2.punch)
end

return Director