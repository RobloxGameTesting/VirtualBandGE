local CollectionService = game:GetService("CollectionService")

local VB_Piano = require(script.Parent:WaitForChild("VB_Piano"))

local VBBandLayout = {}
VBBandLayout.STAGE_ATTR = "VB_BandStage"

local v = { lead = 0, rhythm1 = -1.6, rhythm2 = 1.6, bass = 0.56, keys = -1.04 }

local function pivot(model) -- 11 equivalent calls inferred from this helper
	if not model then return nil end
	return model:IsA("Model") and model:GetPivot() or model.CFrame
end

local function flat(p) -- 5 equivalent calls inferred from this helper
	local vector3 = Vector3.new(p.X, 0, p.Z)
	if vector3.Magnitude < 0.01 then return nil end
	return vector3.Unit
end

local function find(instance, childName) -- 7 equivalent calls inferred from this helper
	return instance:FindFirstChild(childName, true)
end

local function floorAt(data, options)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = options or {}
	local raycastResult = workspace:Raycast(
		Vector3.new(data.X, data.Y + 6, data.Z),
		Vector3.new(0, -40, 0),
		raycastParams
	)
	return raycastResult and raycastResult.Position.Y or data.Y - 2.5
end

function VBBandLayout.frame(instance, options)
	if not instance then return nil end
	local v2 = find(instance, "GuitarAmp") -- inferred equivalent call
	local v3 = find(instance, "BassAmp") -- inferred equivalent call
	local v4 = find(instance, "LeadGuitarInput") -- inferred equivalent call
	local kit = find(instance, "StageDrumKit") -- inferred equivalent call

	local seat = kit and kit:FindFirstChildWhichIsA("Seat", true)
	local v5 = find(instance, "StageOutput") -- inferred equivalent call

	local found, seat2
	for _, v6 in ipairs(CollectionService:GetTagged(VB_Piano.TAG)) do
		if v6:IsDescendantOf(instance) then
			seat2 = v6:FindFirstChildWhichIsA("Seat", true)
			if seat2 then
				found = v6
				break
			end
		end
	end

	local forward = v2 and flat(pivot(v2).LookVector) -- inferred equivalent call
		or v4 and flat(pivot(v4).LookVector) -- inferred equivalent call
		or v3 and flat(pivot(v3).LookVector) -- inferred equivalent call
		or seat and flat(seat.CFrame.LookVector) -- inferred equivalent call
		or v5 and seat and flat(v5.Position - seat.Position) -- inferred equivalent call
		or Vector3.new(0, 0, 1)
	local cross = (-forward):Cross(Vector3.new(0, 1, 0))

	local v6
	if v4 then
		v6 = pivot(v4).Position -- inferred equivalent call
	elseif v2 and v3 then
		v6 = (pivot(v2).Position + pivot(v3).Position) / 2 -- inferred equivalent call
	elseif v5 then
		v6 = v5.Position
	else
		v6 = pivot(instance:FindFirstChildWhichIsA("BasePart", true) or instance).Position -- inferred equivalent call
	end

	local halfW = 25
	local v7 = find(instance, "StageSpeakerLeft") -- inferred equivalent call

	local v8 = find(instance, "StageSpeakerRight") -- inferred equivalent call
	if v7 and v8 then
		halfW = math.max(8, (pivot(v7).Position - pivot(v8).Position).Magnitude / 2) -- inferred equivalent call
	end
	local position = v5 and v5.Position or v6

	local function front(model) -- 3 equivalent calls inferred from this helper
		return pivot(model).Position + forward * 3.5 -- inferred equivalent call
	end
	local v9 = v4 and front(v4) or v6 -- inferred equivalent call
	local v10 = v2 and front(v2) or v6 - cross * 10 -- inferred equivalent call
	local v11 = v3 and front(v3) or v6 + cross * 18 -- inferred equivalent call

	local vector = v10 - v9
	local v12 = v9 - cross * vector:Dot(cross) + forward * vector:Dot(forward)

	local v13 = {}
	local vector3s = {}
	local floorY = floorAt(v9, options)

	local function place(key, p)
		for _, v14 in ipairs({
			0,
			3.5,
			-3.5,
			7,
			-7,
			10.5,
			-10.5,
			14,
			-14,
			18,
			-18,
		}) do
			local v15 = p + cross * v14
			local v16 = floorAt(v15, options)
			local v17 = math.abs(v16 - floorY) <= 2.5
			for _, v18 in ipairs(v13) do
				if Vector3.new(v15.X - v18.X, 0, v15.Z - v18.Z).Magnitude < 3.4 then
					v17 = false
					break
				end
			end

			if v17 then
				v13[#v13 + 1] = v15
				vector3s[key] = Vector3.new(v15.X, v16, v15.Z)
				return
			end
		end
		vector3s[key] = Vector3.new(p.X, floorY, p.Z)
	end
	place("lead", v9)
	place("rhythm1", v10)
	place("bass", v11)
	place("rhythm2", v12)

	local VB_BandSpots = instance:GetAttribute("VB_BandSpots")
	if type(VB_BandSpots) == "string" and v4 then
		local position2 = pivot(v4).Position -- inferred equivalent call
		for k, v14, v15 in VB_BandSpots:gmatch("(%w+):(%-?[%d%.]+),(%-?[%d%.]+)") do
			local v16 = tonumber(v14)
			local v17 = tonumber(v15)

			if not (v16 and v17) then
				continue
			end

			local v18 = position2 + forward * v16 + cross * v17
			vector3s[k] = Vector3.new(v18.X, floorAt(v18, options), v18.Z)
		end
	end

	local vector3 = Vector3.new(v6.X, floorY, v6.Z)
	return {
		stage = instance, forward = forward, right = cross, centre = vector3, floorY = floorY,
		spots = vector3s,
		kitSeat = seat,
		kit = kit,
		piano = found,
		pianoSeat = seat2,
		halfW = halfW, emitterCentre = position,
		wideFrom = vector3 + forward * 46 + Vector3.new(0, 11, 0),
		wideAt = vector3 + Vector3.new(0, 8, 0),
	}
end

function VBBandLayout.emitterPos(data, key)
	local v2 = v[key] or 0
	local v3 = data.emitterCentre + data.right * (v2 * data.halfW)
	local stage = data.stage
	local VB_HallMin = stage and stage:GetAttribute("VB_HallMin")
	local VB_HallMax = stage and stage:GetAttribute("VB_HallMax")
	if typeof(VB_HallMin) == "Vector3" and typeof(VB_HallMax) == "Vector3" then
		local function clampAxis(value, p, p2) -- 2 equivalent calls inferred from this helper
			if p2 - p <= 6 then return (p + p2) / 2 end
			return math.clamp(value, p + 3, p2 - 3)
		end
		v3 = Vector3.new(
			clampAxis(v3.X, VB_HallMin.X, VB_HallMax.X), -- inferred equivalent call
			math.clamp(v3.Y, VB_HallMin.Y + 1, VB_HallMax.Y - 1),
			clampAxis(v3.Z, VB_HallMin.Z, VB_HallMax.Z) -- inferred equivalent call
		)
	end
	return v3
end

function VBBandLayout.stageNear(actual)
	return require(script.Parent:WaitForChild("VB_Stage")).nearest(actual)
end

return VBBandLayout