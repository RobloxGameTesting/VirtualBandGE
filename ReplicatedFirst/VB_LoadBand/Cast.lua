local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local LocalPlayer = Players.LocalPlayer

local v = {
	[Enum.AccessoryType.Hair] = 3.4, [Enum.AccessoryType.Hat] = 2.8, [Enum.AccessoryType.Face] = 1.8, [Enum.AccessoryType.Neck] = 1.6,
	[Enum.AccessoryType.Eyebrow] = 1.6, [Enum.AccessoryType.Eyelash] = 1.6,

	[Enum.AccessoryType.Back] = 6, [Enum.AccessoryType.Waist] = 4, [Enum.AccessoryType.Shoulder] = 3, [Enum.AccessoryType.Front] = 2.6,
}
local v2 = { [Enum.AccessoryType.Hair] = 3.4, [Enum.AccessoryType.Hat] = 2.8 }

local function shuffled(p) -- 1 equivalent call inferred from this helper
	local random = Random.new()
	random:Shuffle(p)
	return p
end
local function friends()
	local v3 = {}
	local v4 = {}
	local v5 = {}
	local set = { [LocalPlayer.UserId] = true }
	local function put(list, value, displayName) -- 3 equivalent calls inferred from this helper
		if type(value) == "number" and value > 0 and not set[value] then
			set[value] = true
			local v6 = #list + 1
			list[v6] = { value, displayName }
		end
	end
	local v6, v7
	task.spawn(function()
		local success, result = pcall(function() return LocalPlayer:GetFriendsOnlineAsync(50) end)
		v7 = success and result or {}
	end)
	task.spawn(function()
		local v8 = {}
		pcall(function()
			local friendsAsync = Players:GetFriendsAsync(LocalPlayer.UserId)
			for _ = 1, 2 do
				for _, item in ipairs(friendsAsync:GetCurrentPage()) do
					v8[#v8 + 1] = item
				end
				if friendsAsync.IsFinished then
					break
				end
				friendsAsync:AdvanceToNextPageAsync()
			end
		end)
		v6 = v8
	end)
	local startTime = os.clock()
	while not (v6 and v7) and os.clock() - startTime < 4 do
		task.wait()
	end
	local idSet = {}
	for _, v8 in ipairs(v6 or {}) do
		idSet[v8.Id] = true
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if idSet[player.UserId] then
			put(v3, player.UserId, player.DisplayName) -- inferred equivalent call
		end
	end
	for _, v8 in ipairs(v7 or {}) do
		put(v4, v8.VisitorId, v8.DisplayName or v8.UserName) -- inferred equivalent call
	end
	for _, v8 in ipairs(v6 or {}) do
		put(v5, v8.Id, v8.DisplayName ~= "" and v8.DisplayName or v8.Username) -- inferred equivalent call
	end
	local result = {}
	for _, v8 in ipairs({ v3, v4, v5 }) do
		for _, v9 in ipairs(shuffled(v8)) do -- inferred equivalent call
			result[#result + 1] = v9
		end
	end
	return result
end

local function plain(part)
	for _, surfaceAppearance in ipairs(part:GetChildren()) do
		if surfaceAppearance:IsA("SurfaceAppearance") and part:IsA("MeshPart") then
			local success, result = pcall(function() return surfaceAppearance.ColorMapContent.Uri end)
			if success and result and part.TextureID == "" then part.TextureID = result end
			if success then surfaceAppearance:Destroy() end
		end
	end
	local hue, saturation, value = part.Color:ToHSV()
	if value > 0.82 and saturation < 0.15 then
		part.Color = Color3.fromHSV(hue, saturation, 0.82)
	end
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
end
local function at(instance, childName, childName2) -- 11 equivalent calls inferred from this helper
	local child = instance:FindFirstChild(childName)
	local child2 = child and child:FindFirstChild(childName2)
	return child2 and child2.Position
end
local function stretch(instance, p)
	if not instance then return end
	instance.Size *= p
	for _, attachment in ipairs(instance:GetChildren()) do
		if attachment:IsA("Attachment") then attachment.Position *= p end
	end
end
local function fitBody(humanoidModelFromDescriptionAsync, instance): number
	for _, v3 in ipairs({
		"Left",
		"Right",
	}) do
		for _, v4 in ipairs({
			{ "UpperArm", "Shoulder", "Elbow" },
			{ "LowerArm", "Elbow", "Wrist" },
			{ "UpperLeg", "Hip", "Knee" },
			{
				"LowerLeg",
				"Knee",
				"Ankle",
			},
		}) do
			local v5 = v3 .. v4[1]
			local v6 = v3 .. v4[2] .. "RigAttachment"
			local v7 = v3 .. v4[3] .. "RigAttachment"
			local v8 = at(humanoidModelFromDescriptionAsync, v5, v6).Y - at(humanoidModelFromDescriptionAsync, v5, v7).Y -- inferred equivalent call
			local v9 = at(instance, v5, v6).Y - at(instance, v5, v7).Y -- inferred equivalent call
			local v10 = humanoidModelFromDescriptionAsync[v5]
			local x = math.min(1, 1.15 / math.max(v10.Size.X, v10.Size.Z))
			stretch(v10, Vector3.new(x, v9 / math.max(v8, 0.05), x))
		end
		for _, v4 in ipairs({ v3 .. "Hand", v3 .. "Foot" }) do
			local v5 = humanoidModelFromDescriptionAsync[v4]
			stretch(v5, Vector3.new(1, 1, 1) * math.min(1, 1.25 / math.max(v5.Size.X, v5.Size.Y, v5.Size.Z)))
		end
	end
	local function height(instance2, childName, childName2, childName3): number -- 2 equivalent calls inferred from this helper
		return math.abs(at(instance2, childName, childName2).Y - at(instance2, childName, childName3).Y) -- inferred equivalent call
	end
	local upperTorso = humanoidModelFromDescriptionAsync.UpperTorso
	local lowerTorso = humanoidModelFromDescriptionAsync.LowerTorso
	local x = math.abs(at(instance, "UpperTorso", "RightShoulderRigAttachment").X) -- inferred equivalent call
		/ math.max(math.abs(at(humanoidModelFromDescriptionAsync, "UpperTorso", "RightShoulderRigAttachment").X), 0.2) -- inferred equivalent call
	local v3 = height(instance, "UpperTorso", "WaistRigAttachment", "NeckRigAttachment") -- inferred equivalent call
		/ math.max(
			height(humanoidModelFromDescriptionAsync, "UpperTorso", "WaistRigAttachment", "NeckRigAttachment"), -- inferred equivalent call
			0.2
		)
	stretch(upperTorso, Vector3.new(x, v3, math.min(1, 1.15 / upperTorso.Size.Z)))
	local x2 = math.abs(at(instance, "LowerTorso", "RightHipRigAttachment").X) -- inferred equivalent call
		/ math.max(math.abs(at(humanoidModelFromDescriptionAsync, "LowerTorso", "RightHipRigAttachment").X), 0.2) -- inferred equivalent call
	stretch(lowerTorso, Vector3.new(x2, 1, math.min(1, 1.15 / lowerTorso.Size.Z)))
	for _, v4 in ipairs({
		"UpperTorso",
		"LowerTorso",
	}) do
		for _, child in ipairs(instance[v4]:GetChildren()) do
			local child2 = child.Name:find("RigAttachment")
				and humanoidModelFromDescriptionAsync[v4]:FindFirstChild(child.Name)
			if child2 then child2.Position = child.Position end
		end
	end
	local head = humanoidModelFromDescriptionAsync.Head
	local v4 = math.min(1.35, 1.35 / math.max(head.Size.X, head.Size.Y, head.Size.Z) * 1.1)
	if v4 < 1 then stretch(head, Vector3.new(1, 1, 1) * v4) end
	return math.min(v4, 1)
end
local function build(p, instance, p2)
	local humanoidDescriptionFromUserIdAsync = Players:GetHumanoidDescriptionFromUserIdAsync(p)
	humanoidDescriptionFromUserIdAsync.HeightScale = 1
	humanoidDescriptionFromUserIdAsync.WidthScale = 1
	humanoidDescriptionFromUserIdAsync.DepthScale = 1
	humanoidDescriptionFromUserIdAsync.HeadScale = 1
	humanoidDescriptionFromUserIdAsync.ProportionScale = 0
	humanoidDescriptionFromUserIdAsync.BodyTypeScale = 0

	local accessories = {}
	local v3 = false
	for _, accessory in ipairs(humanoidDescriptionFromUserIdAsync:GetAccessories(true)) do
		if not accessory.IsLayered and (p2 and v2 or v)[accessory.AccessoryType] then
			accessories[#accessories + 1] = accessory
		elseif accessory.IsLayered and accessory.AccessoryType == Enum.AccessoryType.Hair then
			accessories[#accessories + 1] = accessory
		end
		v3 = v3 or accessory.IsLayered and accessory.AccessoryType ~= Enum.AccessoryType.Hair
	end
	humanoidDescriptionFromUserIdAsync:SetAccessories(accessories, true)
	local shirt = instance:FindFirstChildOfClass("Shirt")
	local pants = instance:FindFirstChildOfClass("Pants")
	local humanoidModelFromDescriptionAsync = Players:CreateHumanoidModelFromDescriptionAsync(
		humanoidDescriptionFromUserIdAsync,
		Enum.HumanoidRigType.R15
	)
	if v3 then
		if humanoidDescriptionFromUserIdAsync.Shirt == 0 and shirt then
			local clone = shirt:Clone()
			clone.Parent = humanoidModelFromDescriptionAsync
		end
		if humanoidDescriptionFromUserIdAsync.Pants == 0 and pants then
			local clone = pants:Clone()
			clone.Parent = humanoidModelFromDescriptionAsync
		end
	end
	local v4 = fitBody(humanoidModelFromDescriptionAsync, instance)
	local extra = Instance.new("Model")
	extra.Name = "Extra"
	for _, accessory in ipairs(humanoidModelFromDescriptionAsync:GetChildren()) do
		if accessory:IsA("Accessory") then
			local handle = accessory:FindFirstChild("Handle")
			local attachment = handle and handle:FindFirstChildWhichIsA("Attachment")
			local v5 = (p2 and v2 or v)[accessory.AccessoryType]
			local wrapLayer = handle and handle:FindFirstChildWhichIsA("WrapLayer")
			if wrapLayer and v5 then
				for _, child in ipairs(handle:GetChildren()) do
					if child:IsA("JointInstance") or child:IsA("Constraint") then
						child:Destroy()
					end
				end
				plain(handle)
				handle:SetAttribute("On", humanoidModelFromDescriptionAsync.Head.CFrame:ToObjectSpace(handle.CFrame))
				handle:SetAttribute("Part", "Head")
			else
				if attachment and v5 and math.max(handle.Size.X, handle.Size.Y, handle.Size.Z) <= v5 then
					local v6, cframe, v7
					for _, v8 in ipairs({ "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm" }) do
						local child = humanoidModelFromDescriptionAsync[v8]:FindFirstChild(attachment.Name)
						if child then
							v6 = v8
							v7 = v8 == "Head" and v4 or 1
							cframe = child.CFrame
								* (CFrame.new(attachment.Position * v7) * attachment.CFrame.Rotation):Inverse()
							break
						end
					end

					if v6 then
						plain(handle)
						handle.Size *= v7
						for _, child in ipairs(handle:GetChildren()) do
							if child:IsA("SpecialMesh") then
								child.Scale *= v7
							elseif not (child:IsA("DataModelMesh") or child:IsA("SurfaceAppearance")) then
								child:Destroy()
							end
						end
						handle.Name = accessory.Name
						handle:SetAttribute("On", cframe)
						handle:SetAttribute("Part", v6)
						handle.Parent = extra
					end
				end
				accessory:Destroy()
			end
		end
	end
	for _, descendant in ipairs(humanoidModelFromDescriptionAsync:GetDescendants()) do
		if descendant:IsA("BasePart") then
			plain(descendant)
		elseif
			descendant:IsA("JointInstance")
			or descendant:IsA("Constraint")
			or descendant:IsA("LuaSourceContainer")
			or descendant:IsA("NoCollisionConstraint")
			or descendant:IsA("Animator")
			or descendant:IsA("HumanoidDescription")
			or descendant:IsA("ValueBase")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
			or descendant:IsA("Light")
			or descendant:IsA("Fire")
			or descendant:IsA("Smoke")
			or descendant:IsA("Sparkles")
			or descendant:IsA("LayerCollector")
		then
			descendant:Destroy()
		end
	end
	local humanoid = humanoidModelFromDescriptionAsync:FindFirstChildOfClass("Humanoid")
	local none = Enum.HumanoidDisplayDistanceType.None
	local alwaysOff = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.DisplayDistanceType = none
	humanoid.HealthDisplayType = alwaysOff
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	humanoid.EvaluateStateMachine = false
	extra.Parent = humanoidModelFromDescriptionAsync

	for _, part in ipairs(instance:GetChildren()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			for _, child in ipairs(part:GetChildren()) do
				if
					child.Name:find("RigAttachment")
					and not at(humanoidModelFromDescriptionAsync, part.Name, child.Name) -- inferred equivalent call
				then
					humanoidModelFromDescriptionAsync:Destroy()
					error("no " .. child.Name)
				end
			end
		end
	end
	return humanoidModelFromDescriptionAsync
end

local Cast = {}
function Cast.start(p, list, p2)
	local v3 = ({})
	local entries = {}
	local lead
	local v4 = 1
	local flag = false
	local v5 = #list - 1
	local function load(p3, who, p4)
		local success, result = pcall(build, p3, p.Lead, p2)
		if not success then
			warn("[VB Load] avatar left out: " .. tostring(result))
			return
		end
		if flag then
			result:Destroy()
			return
		end
		result:SetAttribute("Who", who)
		pcall(ContentProvider.PreloadAsync, ContentProvider, { result })
		if flag then
			result:Destroy()
		elseif p4 then
			lead = result
		else
			entries[#entries + 1] = result
		end
	end
	task.spawn(load, LocalPlayer.UserId, LocalPlayer.DisplayName, true)
	task.spawn(function()
		local success, result = pcall(friends)
		for i, v6 in ipairs(success and result or {}) do
			if math.min(7, v5 + 2) < i then
				break
			end
			v4 += 1
			task.spawn(function()
				load(v6[1], v6[2])
				v4 -= 1
			end)
		end
		v4 -= 1
	end)
	function v3.take(p3)
		local startTime = os.clock()
		local total = 0
		while
			(not lead or not (#entries >= v5) and v4 ~= 0)
			and not flag
			and total < p3
			and os.clock() - startTime < p3 * 2
		do
			total += math.min(task.wait(), 0.1)
		end
		flag = true
		local result = { Lead = lead }
		local count = 0
		for _, item in ipairs(list) do
			if item ~= "Lead" then
				count += 1
				result[item] = entries[count]
			end
		end
		for i = count + 1, #entries do
			entries[i]:Destroy()
		end
		return result
	end
	function v3.drop()
		flag = true
		if lead then lead:Destroy() end
		for _, v6 in ipairs(entries) do
			v6:Destroy()
		end
	end
	return v3
end
Cast.build = build
return Cast