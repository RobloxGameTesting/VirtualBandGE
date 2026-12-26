local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local VB_DrumKits = require(ReplicatedStorage:WaitForChild("VB_DrumKits"))
local VB_DrumKitBuilder = require(ReplicatedStorage:WaitForChild("VB_DrumKitBuilder"))

local v = {
	NEAR = 120,
	FAR = 140,
	CHECK = 0.5,
	RETRY = 2,
	BATCH = 6,
}
local VBDrumKitView = {}
local bindableEvent = Instance.new("BindableEvent")
VBDrumKitView.changed = bindableEvent.Event

local v2 = {}
local v3 = {}
local v4 = {}
local VB_DrumKitLocal

function VBDrumKitView.get(key)
	local v5 = v2[key]
	return v5 and v5.handle or nil
end
function VBDrumKitView.resolve(slots, p, p2)
	local v5 = VBDrumKitView.get(slots)
	return v5 and VB_DrumKits.resolve(v5.slots, p, p2) or nil
end

local function hideOne(state, descendant)
	local v5
	if descendant:IsA("BasePart") or descendant:IsA("Decal") then
		v5 = "Transparency"
	elseif
		descendant:IsA("LayerCollector")
		or descendant:IsA("ParticleEmitter")
		or descendant:IsA("Light")
		or descendant:IsA("Trail")
		or descendant:IsA("Beam")
	then
		v5 = "Enabled"
	end
	if not v5 or state.hidden[descendant] then return end
	state.hidden[descendant] = { v5, descendant[v5] }
	if v5 == "Transparency" then
		descendant.Transparency = 1
	else
		descendant.Enabled = false
	end
end
local function showShared(state)
	if state.addConn then
		state.addConn:Disconnect()
		state.addConn = nil
	end
	for k, v5 in pairs(state.hidden or {}) do
		pcall(function() k[v5[1]] = v5[2] end)
	end
	state.hidden = nil
end
local function hideShared(state, p)
	showShared(state)
	state.hidden = {}
	local parent = state.seat.Parent
	local function take(descendant) -- 1 equivalent call inferred from this helper
		if descendant ~= state.seat and (p or not descendant:IsDescendantOf(parent)) then
			hideOne(state, descendant)
		end
	end
	for _, descendant in ipairs(state.model:GetDescendants()) do
		take(descendant) -- inferred equivalent call
	end
	state.addConn = state.model.DescendantAdded:Connect(take)
end

local function floorOf(model)
	local minValue = math.huge
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			local cframe = part.CFrame
			local size = part.Size
			minValue = math.min(
				minValue,
				cframe.Y
					- 0.5
					* (
						math.abs(cframe.RightVector.Y) * size.X
						+ math.abs(cframe.UpVector.Y) * size.Y
						+ math.abs(cframe.LookVector.Y) * size.Z
					)
			)
		end
	end
	return minValue
end
local function frameOf(state): CFrame
	state.floor = state.floor or floorOf(state.model)
	local seat = state.seat
	local vector3 = Vector3.new(seat.Position.X, state.floor, seat.Position.Z)
	return CFrame.lookAt(vector3, vector3 + seat.CFrame.LookVector * Vector3.new(1, 0, 1))
end
local function undraw(state)
	state.token = (state.token or 0) + 1
	state.drawing = nil
	if state.root then
		state.root:Destroy()
		state.root = nil
	end
	showShared(state)
	if state.handle then
		local handle = state.handle
		local handle2 = state.handle
		handle.root = nil
		handle2.models = {}
	end
end
local function draw(state) -- 1 equivalent call inferred from this helper
	local handle = state.handle
	state.token = (state.token or 0) + 1
	local token = state.token
	state.drawing = handle
	task.spawn(function()
		local VB_Kit = Instance.new("Model")
		local models = {}
		local v5 = false
		VB_Kit.Name = "VB_Kit"
		for i, child in ipairs(handle.kit.c) do
			local success, result = pcall(VB_DrumKitBuilder.component, child, handle.kit)
			if not success then
				warn("[VB drum kit] " .. tostring(child.m) .. ": " .. tostring(result))
			elseif result then
				result.Parent = VB_Kit
				models[child.u] = result
				v5 = v5 or VB_DrumKits.MODEL[child.m].cat == "throne"
			end
			if i % 6 == 0 then
				task.wait()
				if state.token ~= token then
					VB_Kit:Destroy()
					return
				end
			end
		end
		if state.token ~= token or not state.model:IsDescendantOf(workspace) then
			VB_Kit:Destroy()
			return
		end
		VB_Kit.WorldPivot = CFrame.new()
		VB_Kit:PivotTo(frameOf(state))
		if state.root then state.root:Destroy() end
		hideShared(state, v5)
		if not VB_DrumKitLocal then
			VB_DrumKitLocal = Instance.new("Folder")
			VB_DrumKitLocal.Name = "VB_DrumKitLocal"
			VB_DrumKitLocal.Parent = workspace
		end
		VB_Kit.Parent = VB_DrumKitLocal
		state.root = VB_Kit
		state.drawing = nil
		handle.root = VB_Kit
		handle.models = models
		bindableEvent:Fire(state.model)
	end)
end

local uidSet = {}
local function readGigs()
	table.clear(uidSet)
	local success, result = pcall(function()
		return HttpService:JSONDecode(workspace:GetAttribute("VB_RhythmGigs"))
	end)
	if not success or type(result) ~= "table" then return end
	for _, v5 in pairs(result) do
		local drums = type(v5) == "table" and type(v5.seats) == "table" and v5.seats.drums
		if type(drums) == "table" and drums.uid then uidSet[drums.uid] = true end
	end
end

local function ownerOf(p)
	local occupant = p.seat.Occupant
	local playerFromCharacter = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
	local VB_DrumKit = playerFromCharacter
		and occupant.Health > 0
		and not uidSet[playerFromCharacter.UserId]
		and playerFromCharacter:GetAttribute("VB_DrumKit")
	if type(VB_DrumKit) == "string" then return playerFromCharacter, VB_DrumKit end
	return nil
end

local update

local function kitFor(player, attr)
	local userId = player.UserId
	local v5 = v3[userId]
	if v5 and v5.attr == attr then return v5 end
	local ref = attr:match("^(.*):%d+$") or attr
	local v6 = VB_DrumKits.PRESET[ref:match("^preset:(.+)$") or ""]
	if v6 then
		v3[userId] = { attr = attr, ref = ref, kit = v6.kit, slots = VB_DrumKits.slots(v6.kit) }
		return v3[userId]
	end
	if os.clock() - (v4[userId] or -99) < 2 then return nil end
	v4[userId] = os.clock()
	task.spawn(function()
		local VB_DrumKitRemotes = ReplicatedStorage:WaitForChild("VB_DrumKitRemotes", 10)
		local requestPlayerKit = VB_DrumKitRemotes and VB_DrumKitRemotes:WaitForChild("RequestPlayerKit", 10)
		local success, result = pcall(function() return requestPlayerKit:InvokeServer(userId) end)
		if not success or type(result) ~= "table" or not (result.ok and result.ref) then return end
		local kit = VB_DrumKits.sanitize(result.kit)
		if not kit or player.Parent ~= Players then return end
		v3[userId] = {
			attr = result.ref .. ":" .. tostring(result.rev or 0),
			ref = result.ref,
			kit = kit,
			slots = VB_DrumKits.slots(kit),
		}
		v4[userId] = nil
		for _, v7 in pairs(table.clone(v2)) do
			update(v7)
		end
	end)
	return nil
end

local function near(data, player): boolean
	local currentCamera = workspace.CurrentCamera
	if player == Players.LocalPlayer or not currentCamera then return true end
	return (currentCamera.CFrame.Position - data.seat.Position).Magnitude < ((data.root or data.drawing) and 140 or 120)
end

function update(state)
	local occupant = state.seat.Occupant
	local playerFromCharacter = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
	local VB_DrumKit = playerFromCharacter
		and occupant.Health > 0
		and not uidSet[playerFromCharacter.UserId]
		and playerFromCharacter:GetAttribute("VB_DrumKit")
	local v5, v6

	if type(VB_DrumKit) == "string" then
		v5 = playerFromCharacter
		v6 = VB_DrumKit
	end

	local v7 = v5 and kitFor(v5, v6)
	if v5 and not v7 and state.handle and state.handle.owner == v5.UserId then return end
	local key = v7 and v5.UserId .. "|" .. v6 or nil
	if key ~= state.key then
		state.key = key
		if not v7 or not state.handle or state.handle.owner ~= v5.UserId then undraw(state) end
		state.handle = v7 and { owner = v5.UserId, ref = v7.ref, kit = v7.kit, slots = v7.slots, models = {} } or nil
		bindableEvent:Fire(state.model)
	end
	local handle = state.handle
	if not handle then return end

	local currentCamera = workspace.CurrentCamera
	if
		v5 == Players.LocalPlayer
		or not currentCamera
		or (currentCamera.CFrame.Position - state.seat.Position).Magnitude < ((state.root or state.drawing) and v.FAR or v.NEAR)
	then
		if not handle.root and state.drawing ~= handle then
			draw(state) -- inferred equivalent call
		end
	elseif state.root or state.drawing then
		undraw(state)
		bindableEvent:Fire(state.model)
	end
end

local function drop(state) -- 2 equivalent calls inferred from this helper
	if v2[state.model] ~= state then return end
	v2[state.model] = nil
	state.conn:Disconnect()
	undraw(state)
	state.handle = nil
	bindableEvent:Fire(state.model)
end
local function add(seat)
	if not seat:IsA("Seat") then return end
	local parent = seat.Parent
	local parent2 = parent and parent:IsA("Model") and parent.Name == "Throne" and parent.Parent
	if not (parent2 and parent2:IsA("Model")) then return end
	if v2[parent2] then
		if v2[parent2].seat == seat then return end
		drop(v2[parent2]) -- inferred equivalent call
	end
	local v5 = { model = parent2, seat = seat }
	v2[parent2] = v5
	v5.conn = seat:GetPropertyChangedSignal("Occupant"):Connect(function() update(v5) end)
	update(v5)
end

if RunService:IsClient() and RunService:IsRunning() then
	local function all() -- 1 equivalent call inferred from this helper
		for _, v5 in pairs(table.clone(v2)) do
			update(v5)
		end
	end
	local function watch(player) -- 1 equivalent call inferred from this helper
		player:GetAttributeChangedSignal("VB_DrumKit"):Connect(all)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		watch(player) -- inferred equivalent call
	end
	Players.PlayerRemoving:Connect(function(player)
		local userId = player.UserId
		local userId2 = player.UserId
		v3[userId] = nil
		v4[userId2] = nil
	end)
	workspace:GetAttributeChangedSignal("VB_RhythmGigs"):Connect(function()
		readGigs()
		all() -- inferred equivalent call
	end)
	readGigs()
	workspace.DescendantAdded:Connect(function(seat)
		if seat:IsA("Seat") then task.defer(add, seat) end
	end)
	for _, descendant in ipairs(workspace:GetDescendants()) do
		add(descendant)
	end
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, v5 in pairs(table.clone(v2)) do
				if v5.seat:IsDescendantOf(workspace) and v5.seat:IsDescendantOf(v5.model) then
					update(v5)
				else
					drop(v5) -- inferred equivalent call
				end
			end
		end
	end)
end

return VBDrumKitView