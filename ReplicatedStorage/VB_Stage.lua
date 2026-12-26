local VBStage = {}
VBStage.MODEL_NAME = "PrototypeStage"
VBStage.OUTPUT_PART = "StageOutput"
VBStage.EMITTER_NAME = "VB_StageEmitter"
VBStage.ROUTE_ATTR = "VB_StageInput"
VBStage.KIT_ATTR = "VB_StageKit"
VBStage.NOTICE_REMOTE = "VB_StageNotice"
VBStage.KIND_ATTR = "VB_StageKind"
VBStage.NEAR = 45
VBStage.FAR = 120
VBStage.INPUTS = {
	GuitarAmp = { label = "GUITAR AMP", accepts = { guitar = true, bass = true } },
	BassAmp = { label = "BASS AMP", accepts = { guitar = true, bass = true } },
	LeadGuitarInput = { label = "LEAD GUITAR", accepts = { guitar = true, bass = true } },
}
VBStage.INPUT_ORDER = { "GuitarAmp", "LeadGuitarInput", "BassAmp" }

function VBStage.accepts(key, key2): boolean
	local input = VBStage.INPUTS[key]
	return input ~= nil and input.accepts[key2] == true
end

local CollectionService = game:GetService("CollectionService")
VBStage.TAG = "VB_StageModel"
VBStage.STAGE_ATTR = "VB_StageName"

local v
local v2 = -math.huge
local function dropStages() -- 1 equivalent call inferred from this helper
	v = nil
end
CollectionService:GetInstanceAddedSignal(VBStage.TAG):Connect(dropStages)
CollectionService:GetInstanceRemovedSignal(VBStage.TAG):Connect(dropStages)
workspace.ChildAdded:Connect(function(child)
	if child.Name == VBStage.MODEL_NAME then
		dropStages() -- inferred equivalent call
	end
end)
function VBStage.stages()
	local now = os.clock()
	if v and now - v2 < 1 then
		local flag = true
		for _, v3 in ipairs(v) do
			if not v3.Parent then
				flag = false
				break
			end
		end

		if flag then return v end
	end
	local result = {}
	for _, model in ipairs(CollectionService:GetTagged(VBStage.TAG)) do
		if model:IsA("Model") and model:IsDescendantOf(workspace) then
			result[#result + 1] = model
		end
	end
	local child = workspace:FindFirstChild(VBStage.MODEL_NAME)
	if child and not table.find(result, child) then result[#result + 1] = child end
	v = result
	v2 = now
	return result
end

function VBStage.resolve(value)
	if typeof(value) == "Instance" then return value.Parent and value or nil end
	if type(value) == "string" then
		for _, v3 in ipairs(VBStage.stages()) do
			if v3.Name == value then return v3 end
		end
	end
	return nil
end

function VBStage.stageOfInstance(parent)
	local stages = VBStage.stages()
	local parent2 = parent
	while parent2 and parent2 ~= workspace do
		if table.find(stages, parent2) then return parent2 end
		parent2 = parent2.Parent
	end
	return nil
end

function VBStage.stageOf(instance)
	if not (instance and instance:GetAttribute(VBStage.ROUTE_ATTR)) then return nil end
	local attribute = instance:GetAttribute(VBStage.STAGE_ATTR)
	return attribute and VBStage.resolve(attribute) or VBStage.resolve(VBStage.MODEL_NAME)
end

local object = setmetatable({}, { __mode = "k" })
local function rawOutput(instance) -- 4 equivalent calls inferred from this helper
	if not instance then return nil end
	local v3 = object[instance]
	if v3 and v3.Parent and v3:IsDescendantOf(instance) then return v3 end
	local part = instance:FindFirstChild(VBStage.OUTPUT_PART, true)
	local v4 = part and part:IsA("BasePart") and part or nil
	object[instance] = v4
	return v4
end

local function boxOf(instance) -- 4 equivalent calls inferred from this helper
	local attribute = instance:GetAttribute(VBStage.HALL_MIN_ATTR)
	local attribute2 = instance:GetAttribute(VBStage.HALL_MAX_ATTR)
	if typeof(attribute) == "Vector3" and typeof(attribute2) == "Vector3" then
		return attribute, attribute2
	end
	return nil
end

local function distTo(instance, data)
	local attribute = instance:GetAttribute(VBStage.HALL_MIN_ATTR)
	local attribute2 = instance:GetAttribute(VBStage.HALL_MAX_ATTR)
	if typeof(attribute) ~= "Vector3" or typeof(attribute2) ~= "Vector3" then
		attribute = nil
		attribute2 = nil
	end

	if attribute then
		local x = math.max(attribute.X - data.X, 0, data.X - attribute2.X)
		local v3 = math.max(attribute.Y - 2 - data.Y, 0, data.Y - attribute2.Y)
		local v4 = math.max(attribute.Z - data.Z, 0, data.Z - attribute2.Z)
		return Vector3.new(x, v3, v4).Magnitude, true
	end

	local v3 = rawOutput(instance) -- inferred equivalent call
	if not v3 then return math.huge, false end
	return math.max(0, (data - v3.Position).Magnitude - VBStage.FAR), false
end

VBStage.EAR_CAM_MAX = 25
local function here()
	local currentCamera = workspace.CurrentCamera
	local position = currentCamera and currentCamera.CFrame.Position or Vector3.new(0, 0, 0)
	local localPlayer = game:GetService("Players").LocalPlayer
	local head = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("Head")
	if
		head
		and (
			game:GetService("ReplicatedStorage"):GetAttribute("VB_UIRoomOpen")
			or currentCamera
			and currentCamera.CameraType ~= Enum.CameraType.Scriptable
			and (position - head.Position).Magnitude <= VBStage.EAR_CAM_MAX
		)
	then
		return head.Position
	end
	return position
end
VBStage.listenerPosition = here

function VBStage.nearest(data)
	data = data or here()
	local v3
	local lastValue = math.huge
	local v4 = math.huge
	for _, v5 in ipairs(VBStage.stages()) do
		local v6 = rawOutput(v5) -- inferred equivalent call
		if v6 then
			local v7 = distTo(v5, data)
			local magnitude = (data - v6.Position).Magnitude
			if v7 < lastValue or v7 == lastValue and magnitude < v4 then
				v3 = v5
				lastValue = v7
				v4 = magnitude
			end
		end
	end
	return v3
end

local function pick(p, data) -- 4 equivalent calls inferred from this helper
	if p ~= nil then return VBStage.resolve(p) end
	return VBStage.nearest(data)
end

function VBStage.outputPart(part)
	return rawOutput(pick(part)) -- inferred equivalent call
end

function VBStage.emitter(p)
	local outputPart = VBStage.outputPart(p)
	local attachment = outputPart and outputPart:FindFirstChild(VBStage.EMITTER_NAME)
	return attachment and attachment:IsA("Attachment") and attachment or nil
end

function VBStage.isEmitter(attachment): boolean
	if not attachment or not attachment:IsA("Attachment") or attachment.Name ~= VBStage.EMITTER_NAME then
		return false
	end
	local parent = attachment.Parent
	return parent ~= nil and parent.Name == VBStage.OUTPUT_PART and VBStage.stageOfInstance(parent) ~= nil
end

function VBStage.routeOf(p)
	local stage = VBStage.stageOf(p)
	return stage and rawOutput(stage) or nil -- inferred equivalent call
end

VBStage.HALL_MIN_ATTR = "VB_HallMin"
VBStage.HALL_MAX_ATTR = "VB_HallMax"
VBStage.HALL_FADE = 5

function VBStage.hallBox(p)
	local v3 = pick(p) -- inferred equivalent call
	if not v3 then return nil end
	return boxOf(v3)
end

function VBStage.hallDistance(data, p)
	if p ~= nil then
		local resolved = VBStage.resolve(p)
		return if not (resolved and boxOf(resolved)) then nil else distTo(resolved, data) -- inferred equivalent call
	else
		local v3
		for _, v4 in ipairs(VBStage.stages()) do
			if boxOf(v4) then -- inferred equivalent call
				local v5 = distTo(v4, data)
				if not v3 or v5 < v3 then v3 = v5 end
			end
		end
		return v3
	end
end

function VBStage.inHall(p, value, p2): nil | boolean
	local hallDistance = VBStage.hallDistance(p, p2)
	if hallDistance == nil then return nil end
	return hallDistance <= (value or 0)
end

function VBStage.hallClamp(data, value, value2, p)
	local v3 = pick(p, data) -- inferred equivalent call
	local attribute, attribute2
	if v3 then
		attribute = v3:GetAttribute(VBStage.HALL_MIN_ATTR)
		attribute2 = v3:GetAttribute(VBStage.HALL_MAX_ATTR)

		if typeof(attribute) ~= "Vector3" or typeof(attribute2) ~= "Vector3" then
			attribute = nil
			attribute2 = nil
		end
	end

	if not attribute then return data end
	value = value or 2.5
	return Vector3.new(
		math.clamp(data.X, attribute.X + value, attribute2.X - value),
		math.clamp(data.Y, attribute.Y + (value2 or 1.2), attribute2.Y - value * 0.6),
		math.clamp(data.Z, attribute.Z + value, attribute2.Z - value)
	)
end

VBStage.MUFFLE_RANGE = 28
VBStage.MUFFLE_GAIN = 0.75

function VBStage.zoneOf(data)
	for _, v3 in ipairs(VBStage.stages()) do
		local attribute = v3:GetAttribute(VBStage.HALL_MIN_ATTR)
		local attribute2 = v3:GetAttribute(VBStage.HALL_MAX_ATTR)

		if typeof(attribute) ~= "Vector3" or typeof(attribute2) ~= "Vector3" then
			attribute = nil
			attribute2 = nil
		end

		if
			attribute
			and data.X >= attribute.X
			and data.X <= attribute2.X
			and data.Z >= attribute.Z
			and data.Z <= attribute2.Z
			and data.Y >= attribute.Y - 2
			and data.Y <= attribute2.Y
		then
			return v3
		end
	end
	return nil
end

VBStage.DOOR_TAG = "VB_RoomDoor"
VBStage.LEAK = {
	OPEN_RANGE = 34,
	OPEN_GAIN = 0.45,
	CLOSED_RANGE = 20,
	CLOSED_GAIN = 0.12,
	CLOSED_SILENT = true,
	WALL_RANGE = 22,
	WALL_GAIN = 0.12,
}

local object2 = setmetatable({}, { __mode = "k" })
function VBStage.doorOf(instance)
	local v3 = object2[instance]
	if v3 ~= nil then return v3 or nil end
	local attribute = boxOf(instance) -- inferred equivalent call

	local found = false
	if attribute then
		for _, v4 in ipairs(CollectionService:GetTagged(VBStage.DOOR_TAG)) do
			local boxMin = v4:GetAttribute("BoxMin")
			if typeof(boxMin) == "Vector3" and (boxMin - attribute).Magnitude < 1 then
				found = v4
				break
			end
		end
	end

	object2[instance] = found
	return found or nil
end
CollectionService:GetInstanceAddedSignal(VBStage.DOOR_TAG):Connect(function() table.clear(object2) end)

function VBStage.leak(instance, data)
	local leak = VBStage.LEAK
	local door = VBStage.doorOf(instance)
	if door and door.Parent then
		local soundPoint = door:FindFirstChild("SoundPoint")
		local position = soundPoint and soundPoint:IsA("BasePart") and soundPoint.Position or door:GetPivot().Position
		local open = door:GetAttribute("Open") == true

		if not open and VBStage.LEAK.CLOSED_SILENT then return 0, false end
		local clamped = math.clamp(
			1 - (data - position).Magnitude / (open and leak.OPEN_RANGE or leak.CLOSED_RANGE),
			0,
			1
		)
		return clamped * clamped * (open and leak.OPEN_GAIN or leak.CLOSED_GAIN), open
	end
	local clamped = math.clamp(1 - distTo(instance, data) / leak.WALL_RANGE, 0, 1)
	return clamped * clamped * leak.WALL_GAIN, false
end

function VBStage.audible(p): number
	local v3 = pick(p) -- inferred equivalent call
	if not v3 then
		return 1
	elseif not boxOf(v3) then -- inferred equivalent call
		return 1
	end
	local v4 = here()
	if distTo(v3, v4) <= 0 then return 1 end
	local zone = VBStage.zoneOf(v4)
	if zone and zone ~= v3 then return 0 end

	if v3:GetAttribute("VB_OpenAir") then
		local v5 = distTo(v3, v4)
		for _, v6 in ipairs(VBStage.stages()) do
			if v6 ~= v3 and v6:GetAttribute("VB_OpenAir") and distTo(v6, v4) < v5 then return 0 end
		end
		return 1
	end
	return if VBStage.leak(v3, v4) > 0.001 then 1 else 0
end

return VBStage