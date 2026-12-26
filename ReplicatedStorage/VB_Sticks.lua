local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local VB_SkinCatalog = require(ReplicatedStorage:WaitForChild("VB_SkinCatalog"))

local VBSticks = {}

VBSticks.RADIAL = 1.45
VBSticks.MIN_GAP = 0.045

VBSticks.BIG_GAP = 0.4

local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

function VBSticks.skinOf(p)
	local v2 = VB_SkinCatalog.get(p)
	if v2 and v2.InstrumentType == "sticks" then return v2 end
	return VB_SkinCatalog.defaultFor("sticks")
end

function VBSticks.build(p, length)
	local skin = VBSticks.skinOf(p)
	local v2 = skin and VB_SkinCatalog.findModel(skin)
	if not v2 then return nil end
	local VB_StickSkin = v2:Clone()
	local descendants = {}
	for _, descendant in ipairs(VB_StickSkin:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendants[#descendants + 1] = descendant
			VB_SkinCatalog.paintPart(descendant, skin.Paint)
		elseif
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("JointInstance")
			or descendant:IsA("WeldConstraint")
		then
			descendant:Destroy()
		end
	end
	if #descendants == 0 then
		VB_StickSkin:Destroy()
		return nil
	end

	local cframe, size = VB_StickSkin:GetBoundingBox()
	local v3 = {
		{ cframe.RightVector, size.X },
		{ cframe.UpVector, size.Y },
		{ cframe.LookVector, size.Z },
	}
	table.sort(v3, function(a, b): boolean return a[2] > b[2] end)
	local v4 = v3[1][1]
	local v5 = v3[1][2]
	local tip = VB_StickSkin:FindFirstChild("Tip", true) or VB_StickSkin:FindFirstChild("Blade", true)
	if tip and (tip.Position - cframe.Position):Dot(v4) > 0 then v4 = -v4 end

	local unit = (v3[2][1] - v4 * v3[2][1]:Dot(v4)).Unit
	local cframe2 = CFrame.fromMatrix(cframe.Position, unit, v4, unit:Cross(v4))

	local v6 = length / v5
	local x = v6 * VBSticks.RADIAL
	local vector3 = Vector3.new(x, v6, x)
	local stickRoot = Instance.new("Part")
	stickRoot.Name = "StickRoot"
	stickRoot.Size = Vector3.new(0.05, 0.05, 0.05)
	stickRoot.Transparency = 1
	stickRoot.CanCollide = false
	stickRoot.CanTouch = false
	stickRoot.CanQuery = false
	stickRoot.CastShadow = false
	stickRoot.Massless = true
	stickRoot.CFrame = CFrame.new()
	for _, part in ipairs(descendants) do
		local objectSpace = cframe2:ToObjectSpace(part.CFrame)
		local rotation = objectSpace.Rotation
		local function fac(p2): number -- 3 equivalent calls inferred from this helper
			local vectorToWorldSpace = rotation:VectorToWorldSpace(p2)
			return math.sqrt(
				(vectorToWorldSpace.X * vector3.X) ^ 2
					+ (vectorToWorldSpace.Y * vector3.Y) ^ 2
					+ (vectorToWorldSpace.Z * vector3.Z) ^ 2
			)
		end

		part.Size = Vector3.new(
			part.Size.X * fac(Vector3.new(1, 0, 0)), -- inferred equivalent call
			part.Size.Y * fac(Vector3.new(0, 1, 0)), -- inferred equivalent call
			part.Size.Z * fac(Vector3.new(0, 0, 1)) -- inferred equivalent call
		)
		part.CFrame = CFrame.new(objectSpace.Position * vector3) * rotation
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = stickRoot
		weldConstraint.Part1 = part
		weldConstraint.Parent = part
	end
	stickRoot.Parent = VB_StickSkin
	VB_StickSkin.PrimaryPart = stickRoot
	VB_StickSkin.Name = "VB_StickSkin"
	local tip2 = Instance.new("Attachment")
	tip2.Name = "Tip"
	tip2.Position = Vector3.new(0, -length / 2, 0)
	tip2.Parent = stickRoot
	return { model = VB_StickSkin, root = stickRoot, length = length, tipAtt = tip2, skin = skin }
end

local _ = {
	glow = "rbxasset://textures/particles/forcefield_glow_main.dds",
	bolt = "rbxassetid://118189901145201",
	bubble = "rbxassetid://134817457660408",
	coin = "rbxassetid://110192336918074",
	flake = "rbxassetid://89526299738244",
	flame = "rbxassetid://113630382586123",
	petal = "rbxassetid://72107273630365",
	puff = "rbxassetid://130916563132492",
	ring = "rbxassetid://132115379233445",
	shard = "rbxassetid://136129373154037",
	demon = "rbxassetid://96511680585003",
	slash = "rbxassetid://132708414224547",
	star = "rbxassetid://122442459773163",
	trail = "rbxassetid://126886642305027",
}

local function C(...): ColorSequence
	local v2 = { ... }
	if #v2 == 1 then return ColorSequence.new(v2[1]) end
	local colorSequenceKeypoints = {}
	for i, color in ipairs(v2) do
		colorSequenceKeypoints[i] = ColorSequenceKeypoint.new((i - 1) / (#v2 - 1), color)
	end
	return ColorSequence.new(colorSequenceKeypoints)
end
local function N(...): NumberSequence
	local v2 = { ... }
	if #v2 == 1 then return NumberSequence.new(v2[1]) end
	local numberSequenceKeypoints = {}
	for i, value in ipairs(v2) do
		numberSequenceKeypoints[i] = NumberSequenceKeypoint.new((i - 1) / (#v2 - 1), value)
	end
	return NumberSequence.new(numberSequenceKeypoints)
end
local fromRGB = Color3.fromRGB
local color = C(
	fromRGB(255, 60, 60),
	fromRGB(255, 170, 40),
	fromRGB(255, 240, 60),
	fromRGB(70, 230, 90),
	fromRGB(60, 200, 255),
	fromRGB(90, 90, 255),
	fromRGB(220, 70, 255)
)

local VelocityParallel = Enum.ParticleOrientation.VelocityParallel
local VelocityPerpendicular = Enum.ParticleOrientation.VelocityPerpendicular
local FacingCameraWorldUp = Enum.ParticleOrientation.FacingCameraWorldUp
local newVector3 = Vector3.new

local function ring(p, p2, value, value2)
	return {
		tex = "rbxassetid://132115379233445", color = C(p), size = N(p2 * 0.15, p2 * 0.75, p2), alpha = N(value2 or 0.1, 0.45, 1), life = {
			value or 0.3,
			value or 0.3,
		}, speed = { 0.05, 0.05 },
		orient = VelocityPerpendicular,
		light = 1,
		count = 1,
		one = true,
	}
end

local function flash(p, p2)
	return {
		tex = "rbxassetid://122442459773163",
		color = C(p),
		size = N(p2 * 0.5, p2, 0),
		alpha = N(0, 0.2, 1),
		life = { 0.13, 0.17 },
		speed = { 0, 0 },
		light = 1,
		count = 1,
		one = true,
	}
end

VBSticks.PRESETS = {
	fire = {
		bursts = {
			{
				tex = "rbxassetid://113630382586123", color = C(
					fromRGB(255, 235, 150),
					fromRGB(255, 125, 25),
					fromRGB(170, 30, 8)
				), size = N(0.45, 1.05, 0.25), alpha = N(0.2, 0.35, 1), life = { 0.28, 0.5 }, speed = { 1.5, 4 }, spread = 35, accel = Vector3.new(0, 8, 0),
				light = 0.5,
				orient = FacingCameraWorldUp, rot = { -18, 18 },
				count = 6,
			}, {
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(255, 220, 110), fromRGB(255, 80, 0)),
				size = N(0.2, 0.12, 0),
				life = { 0.5, 1 },
				speed = { 6, 12 },
				spread = 60,
				accel = Vector3.new(0, -9, 0),
				drag = 1.5,
				light = 1,
				count = 10,
			}, ring(fromRGB(255, 120, 30), 2.4, 0.28),
		},
		big = {
			{
				tex = "rbxassetid://113630382586123", color = C(
					fromRGB(255, 245, 190),
					fromRGB(255, 130, 25),
					fromRGB(160, 25, 5)
				), size = N(0.9, 1.9, 0.5), alpha = N(0.25, 0.45, 1), life = { 0.4, 0.65 }, speed = { 4, 9 }, spread = 14, accel = Vector3.new(0, 5, 0),
				light = 0.45,
				orient = FacingCameraWorldUp, rot = { -12, 12 },
				count = 5,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(60, 40, 34)),
				size = N(0.8, 2.4),
				alpha = N(0.6, 1),
				life = { 0.7, 1.1 },
				speed = { 2, 4 },
				spread = 30,
				accel = Vector3.new(0, 3, 0),
				lightInfluence = 1,
				count = 3,
			},
		}, idle = {
			tex = "rbxassetid://113630382586123", color = C(fromRGB(255, 200, 90), fromRGB(255, 80, 10)), size = N(0.22, 0.3, 0.05), alpha = N(0.25, 1),
			life = { 0.25, 0.4 }, speed = { 0.4, 1 }, spread = 20, accel = Vector3.new(0, 3, 0), light = 0.9,
			orient = FacingCameraWorldUp, rot = { -15, 15 },
			rate = 8,
		}, trail = { C(fromRGB(255, 210, 90), fromRGB(255, 60, 0)), 0.16 }, light = { fromRGB(255, 140, 40), 3 },
	},
	lightning = {
		bursts = {
			{
				tex = "rbxassetid://118189901145201",
				color = C(fromRGB(255, 255, 255), fromRGB(120, 200, 255)),
				size = N(0.7, 1.3),
				alpha = N(0, 0.1, 1),
				life = { 0.07, 0.15 },
				speed = { 5, 9 },
				spread = 80,
				orient = VelocityParallel,
				light = 1,
				count = 5,
			}, {
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(220, 245, 255), fromRGB(90, 170, 255)),
				size = N(0.22, 0),
				life = { 0.2, 0.4 },
				speed = { 8, 14 },
				spread = 85,
				accel = Vector3.new(0, -20, 0),
				light = 1,
				count = 7,
			}, ring(fromRGB(130, 205, 255), 2.6, 0.2), flash(fromRGB(215, 240, 255), 2),
		},
		big = {
			{
				tex = "rbxassetid://118189901145201", color = C(fromRGB(235, 248, 255), fromRGB(120, 190, 255)), size = N(7, 7.6), alpha = N(0, 0.15, 0.05, 1),
				life = { 0.16, 0.24 }, speed = { 0.05, 0.05 }, lift = 3.9,
				orient = FacingCameraWorldUp, rot = { -6, 6 },
				light = 1,
				count = 2,
				one = true,
			}, ring(fromRGB(170, 225, 255), 5, 0.35),
		}, idle = {
			tex = "rbxassetid://118189901145201",
			color = C(fromRGB(160, 225, 255)),
			size = N(0.3, 0.45),
			alpha = N(0.1, 1),
			life = { 0.06, 0.12 },
			speed = { 1, 2 },
			spread = 180,
			orient = VelocityParallel,
			light = 1,
			rate = 7,
		}, trail = { C(fromRGB(230, 248, 255), fromRGB(70, 150, 255)), 0.1 }, light = { fromRGB(140, 210, 255), 5 },
	},
	frost = {
		bursts = {
			{
				tex = "rbxassetid://136129373154037",
				color = C(fromRGB(235, 250, 255), fromRGB(150, 215, 255)),
				size = N(0.36, 0.28, 0),
				alpha = N(0.05, 0.2, 1),
				life = { 0.4, 0.65 },
				speed = { 6, 11 },
				spread = 60,
				accel = Vector3.new(0, -22, 0),
				light = 0.4,
				spin = 320,
				count = 6,
			}, {
				tex = "rbxassetid://89526299738244",
				color = C(fromRGB(255, 255, 255), fromRGB(180, 230, 255)),
				size = N(0.1, 0.38, 0.3),
				alpha = N(0, 0.2, 1),
				life = { 0.8, 1.4 },
				speed = { 2, 5 },
				spread = 80,
				drag = 3,
				accel = Vector3.new(0, -1.5, 0),
				light = 0.35,
				spin = 90,
				count = 5,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(215, 242, 255)),
				size = N(0.4, 1.7),
				alpha = N(0.55, 1),
				life = { 0.5, 0.9 },
				speed = { 0.5, 1.5 },
				spread = 85,
				light = 0.1,
				count = 2,
			}, ring(fromRGB(190, 235, 255), 2.4, 0.4),
		},
		big = {
			{
				tex = "rbxassetid://89526299738244",
				color = C(fromRGB(255, 255, 255), fromRGB(170, 225, 255)),
				size = N(0.2, 0.9, 0.7),
				alpha = N(0, 0.15, 1),
				life = { 1.2, 1.9 },
				speed = { 4, 8 },
				spread = 90,
				drag = 2.5,
				accel = Vector3.new(0, -1.2, 0),
				light = 0.35,
				spin = 120,
				count = 8,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(225, 245, 255)),
				size = N(1, 4),
				alpha = N(0.7, 1),
				life = { 0.8, 1.2 },
				speed = { 2, 4 },
				spread = 90,
				light = 0.1,
				count = 3,
			},
		},
		idle = {
			tex = "rbxassetid://89526299738244",
			color = C(fromRGB(220, 244, 255)),
			size = N(0, 0.16, 0),
			life = { 0.7, 1.1 },
			speed = { 0.2, 0.5 },
			spread = 180,
			accel = Vector3.new(0, -0.8, 0),
			light = 0.7,
			spin = 60,
			rate = 5,
		},
		trail = { C(fromRGB(240, 252, 255), fromRGB(140, 205, 255)), 0.16 },
		light = { fromRGB(170, 225, 255), 2.5 },
	},
	saber = {
		bursts = {
			ring(fromRGB(60, 240, 255), 2.8, 0.24, 0), ring(fromRGB(255, 60, 220), 1.7, 0.34, 0),
			{
				tex = "rbxassetid://132708414224547",
				color = C(fromRGB(210, 255, 255), fromRGB(40, 220, 255)),
				size = N(0.8, 1.7),
				alpha = N(0, 0.3, 1),
				life = { 0.14, 0.18 },
				speed = { 0.05, 0.05 },
				light = 1,
				count = 1,
				one = true,
			}, {
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(210, 255, 255), fromRGB(60, 240, 255)),
				size = N(0.24, 0),
				life = { 0.2, 0.4 },
				speed = { 7, 12 },
				spread = 80,
				light = 1,
				count = 7,
			},
		},
		big = {
			ring(fromRGB(60, 240, 255), 6, 0.5, 0),
			ring(fromRGB(255, 60, 220), 4.4, 0.6, 0),
			ring(fromRGB(150, 110, 255), 3, 0.7, 0),
		},
		trail = { C(fromRGB(160, 255, 255), fromRGB(0, 190, 255)), 0.2 },
		light = { fromRGB(60, 240, 255), 4 },
	},
	prism = {
		bursts = {
			flash(fromRGB(255, 255, 255), 2.2),
			{
				tex = "rbxassetid://136129373154037",
				color = color,
				size = N(0.34, 0.26, 0),
				alpha = N(0, 0.1, 1),
				life = { 0.5, 0.8 },
				speed = { 5, 10 },
				spread = 75,
				drag = 1.5,
				accel = Vector3.new(0, -7, 0),
				light = 0.8,
				spin = 260,
				count = 9,
				hues = true,
			}, ring(fromRGB(255, 90, 90), 1.5, 0.3), ring(fromRGB(110, 255, 140), 2.1, 0.33), ring(fromRGB(110, 150, 255), 2.7, 0.36),
		},
		big = {
			{
				tex = "rbxassetid://122442459773163",
				color = color,
				size = N(0.5, 1.3, 0),
				alpha = N(0, 0.1, 1),
				life = { 0.6, 1 },
				speed = { 6, 11 },
				spread = 90,
				drag = 3,
				light = 1,
				spin = 120,
				count = 12,
				hues = true,
			}, {
				tex = "rbxassetid://122442459773163",
				color = color,
				size = N(1.5, 6, 0),
				alpha = N(0, 0.35, 1),
				life = { 0.4, 0.4 },
				speed = { 0, 0 },
				light = 1,
				spin = 60,
				count = 1,
				one = true,
			},
		},
		trail = { color, 0.24 },
		light = { fromRGB(255, 255, 255), 3 },
	},
	galaxy = {
		bursts = {
			{
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(255, 255, 255), fromRGB(190, 130, 255)),
				size = N(0.1, 0.42, 0),
				life = { 0.6, 1.1 },
				speed = { 2, 5 },
				spread = 90,
				drag = 3,
				light = 1,
				spin = 60,
				count = 10,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(110, 60, 235), fromRGB(255, 90, 205)),
				size = N(0.5, 1.8),
				alpha = N(0.45, 1),
				life = { 0.6, 1 },
				speed = { 0.5, 1.2 },
				spread = 90,
				light = 0.8,
				spin = 60,
				count = 3,
			}, ring(fromRGB(180, 120, 255), 2.3, 0.45),
		},
		big = {
			flash(fromRGB(245, 225, 255), 3.4),
			{
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(90, 80, 255), fromRGB(220, 70, 255), fromRGB(255, 110, 180)),
				size = N(1.2, 4.4),
				alpha = N(0.4, 0.6, 1),
				life = { 0.9, 1.4 },
				speed = { 1, 3 },
				spread = 90,
				light = 0.8,
				spin = 80,
				count = 5,
			}, {
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(255, 255, 255), fromRGB(150, 190, 255)),
				size = N(0.2, 0.7, 0),
				life = { 1, 1.8 },
				speed = { 5, 10 },
				spread = 90,
				drag = 3.5,
				light = 1,
				spin = 40,
				count = 14,
			},
		},
		idle = {
			tex = "rbxassetid://122442459773163",
			color = C(fromRGB(225, 200, 255)),
			size = N(0, 0.2, 0),
			life = { 0.5, 0.9 },
			speed = { 0.2, 0.6 },
			spread = 180,
			light = 1,
			rate = 6,
		},
		trail = { C(fromRGB(255, 170, 240), fromRGB(90, 60, 255)), 0.22 },
		light = { fromRGB(170, 110, 255), 3 },
	},
	gold = {
		bursts = {
			{
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(255, 240, 150), fromRGB(255, 170, 30)),
				size = N(0.12, 0.32, 0),
				life = { 0.5, 0.9 },
				speed = { 4, 9 },
				spread = 70,
				accel = Vector3.new(0, -12, 0),
				light = 1,
				spin = 120,
				count = 11,
			}, {
				tex = "rbxassetid://110192336918074",
				color = C(fromRGB(255, 205, 70)),
				size = N(0.3),
				alpha = N(0, 0, 0, 1),
				life = { 0.6, 0.9 },
				speed = { 7, 11 },
				spread = 30,
				accel = Vector3.new(0, -26, 0),
				light = 0.25,
				spin = 260,
				count = 2,
			}, ring(fromRGB(255, 205, 90), 2.2, 0.3), flash(fromRGB(255, 225, 130), 1.4),
		},
		big = {
			{
				tex = "rbxassetid://110192336918074",
				color = C(fromRGB(255, 210, 80)),
				size = N(0.48),
				alpha = N(0, 0, 0, 1),
				life = { 1, 1.5 },
				speed = { 12, 18 },
				spread = 28,
				accel = Vector3.new(0, -28, 0),
				light = 0.25,
				spin = 320,
				count = 11,
			}, ring(fromRGB(255, 215, 110), 4.6, 0.45),
		},
		idle = {
			tex = "rbxassetid://122442459773163",
			color = C(fromRGB(255, 225, 120)),
			size = N(0, 0.2, 0),
			life = { 0.4, 0.8 },
			speed = { 0.1, 0.4 },
			spread = 180,
			light = 1,
			rate = 5,
		},
		trail = { C(fromRGB(255, 235, 150), fromRGB(255, 160, 20)), 0.16 },
		light = { fromRGB(255, 200, 80), 2.5 },
	},
	shadow = {
		bursts = {
			{
				tex = "rbxassetid://132708414224547",
				color = C(fromRGB(255, 90, 90), fromRGB(190, 0, 10)),
				size = N(1, 2.1),
				alpha = N(0, 0.25, 1),
				life = { 0.16, 0.22 },
				speed = { 0.05, 0.05 },
				light = 0.9,
				count = 1,
				one = true,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(18, 8, 16)),
				size = N(0.5, 1.8),
				alpha = N(0.2, 1),
				life = { 0.5, 0.9 },
				speed = { 1, 2 },
				spread = 90,
				accel = Vector3.new(0, 1.5, 0),
				lightInfluence = 1,
				count = 4,
			}, {
				tex = "rbxassetid://122442459773163",
				color = C(fromRGB(255, 90, 70), fromRGB(160, 0, 0)),
				size = N(0.2, 0.12, 0),
				life = { 0.4, 0.8 },
				speed = { 5, 9 },
				spread = 75,
				accel = Vector3.new(0, 3, 0),
				drag = 2,
				light = 1,
				count = 8,
			},
		},
		big = {
			{
				tex = "rbxassetid://96511680585003",
				color = C(fromRGB(255, 60, 50), fromRGB(130, 0, 10)),
				size = N(0.6, 2.4, 3),
				alpha = N(0.6, 0.1, 0.35, 1),
				life = { 0.7, 0.7 },
				speed = { 3.5, 3.5 },
				drag = 1,
				lift = 0.6,
				orient = FacingCameraWorldUp,
				rot = { 0, 0 },
				light = 0.7,
				count = 1,
				one = true,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(14, 4, 12)),
				size = N(1.2, 3.6),
				alpha = N(0.25, 1),
				life = { 0.7, 1.1 },
				speed = { 2, 4 },
				spread = 90,
				lightInfluence = 1,
				count = 4,
			}, ring(fromRGB(255, 30, 40), 4.4, 0.4),
		},
		idle = {
			tex = "rbxassetid://130916563132492",
			color = C(fromRGB(24, 8, 18)),
			size = N(0.16, 0.5),
			alpha = N(0.45, 1),
			life = { 0.4, 0.7 },
			speed = { 0.3, 0.6 },
			spread = 180,
			accel = Vector3.new(0, 1.5, 0),
			lightInfluence = 1,
			rate = 6,
		},
		trail = { C(fromRGB(255, 60, 60), fromRGB(60, 0, 10)), 0.22 },
		light = { fromRGB(255, 40, 40), 2.5 },
	},
	sakura = {
		bursts = {
			{
				tex = "rbxassetid://72107273630365",
				color = C(fromRGB(255, 235, 243), fromRGB(255, 180, 212)),
				size = N(0.2, 0.34, 0.26),
				alpha = N(0, 0, 0.1, 1),
				life = { 1, 1.7 },
				speed = { 3, 6 },
				spread = 75,
				drag = 2.4,
				accel = Vector3.new(0.7, -2.4, 0.3),
				light = 0.15,
				spin = 200,
				count = 8,
			}, ring(fromRGB(255, 165, 205), 2.2, 0.4), flash(fromRGB(255, 205, 228), 1.2),
		},
		big = {
			{
				tex = "rbxassetid://72107273630365",
				color = C(fromRGB(255, 240, 246), fromRGB(255, 165, 205)),
				size = N(0.3, 0.5, 0.38),
				alpha = N(0, 0, 0.1, 1),
				life = { 1.5, 2.4 },
				speed = { 7, 13 },
				spread = 80,
				drag = 2.2,
				accel = Vector3.new(1.2, -2.2, 0.5),
				light = 0.15,
				spin = 260,
				count = 18,
			}, {
				tex = "rbxassetid://132708414224547",
				color = C(fromRGB(255, 235, 245), fromRGB(255, 130, 190)),
				size = N(1.6, 3.6),
				alpha = N(0, 0.3, 1),
				life = { 0.24, 0.24 },
				speed = { 0.05, 0.05 },
				light = 0.8,
				count = 1,
				one = true,
			},
		},
		idle = {
			tex = "rbxassetid://72107273630365",
			color = C(fromRGB(255, 215, 232)),
			size = N(0, 0.17, 0.12),
			alpha = N(0, 0.1, 1),
			life = { 0.9, 1.3 },
			speed = { 0.2, 0.5 },
			spread = 180,
			accel = Vector3.new(0.3, -0.7, 0),
			light = 0.15,
			spin = 120,
			rate = 3,
		},
		trail = { C(fromRGB(255, 225, 238), fromRGB(255, 120, 180)), 0.2 },
		light = { fromRGB(255, 150, 200), 2 },
	},
	toxic = {
		bursts = {
			{
				tex = "rbxassetid://134817457660408",
				color = C(fromRGB(185, 255, 120), fromRGB(110, 255, 60)),
				size = N(0.12, 0.42, 0.5),
				alpha = N(0, 0.05, 0.1, 1),
				life = { 0.7, 1.2 },
				speed = { 2, 5 },
				spread = 60,
				drag = 1.5,
				accel = Vector3.new(0, 3.5, 0),
				light = 0.7,
				count = 7,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(130, 235, 60), fromRGB(60, 150, 40)),
				size = N(0.5, 1.6),
				alpha = N(0.5, 1),
				life = { 0.6, 0.9 },
				speed = { 0.5, 1.2 },
				spread = 90,
				light = 0.5,
				spin = 60,
				count = 3,
			}, ring(fromRGB(150, 255, 80), 2.2, 0.35),
		},
		big = {
			{
				tex = "rbxassetid://134817457660408",
				color = C(fromRGB(200, 255, 140), fromRGB(110, 255, 60)),
				size = N(0.3, 1, 1.15),
				alpha = N(0, 0.05, 0.1, 1),
				life = { 1, 1.7 },
				speed = { 4, 8 },
				spread = 60,
				drag = 1.6,
				accel = Vector3.new(0, 3, 0),
				light = 0.7,
				count = 10,
			}, {
				tex = "rbxassetid://130916563132492",
				color = C(fromRGB(140, 240, 60), fromRGB(50, 130, 40)),
				size = N(1.4, 4.2),
				alpha = N(0.5, 1),
				life = { 0.9, 1.4 },
				speed = { 2, 4 },
				spread = 90,
				light = 0.5,
				spin = 60,
				count = 4,
			},
		},
		idle = {
			tex = "rbxassetid://134817457660408",
			color = C(fromRGB(170, 255, 100)),
			size = N(0.05, 0.2),
			alpha = N(0.1, 0.1, 1),
			life = { 0.5, 0.8 },
			speed = { 0.4, 0.9 },
			spread = 40,
			accel = Vector3.new(0, 2, 0),
			light = 0.7,
			rate = 5,
		},
		trail = { C(fromRGB(190, 255, 110), fromRGB(60, 170, 30)), 0.18 },
		light = { fromRGB(140, 255, 70), 2.5 },
	},
}

local function emitter(data, parent)
	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = data.tex
	particleEmitter.Color = data.color
	particleEmitter.Size = data.size
	particleEmitter.Transparency = data.alpha or N(0, 1)
	particleEmitter.Lifetime = NumberRange.new(data.life[1], data.life[2])
	particleEmitter.Speed = NumberRange.new(data.speed[1], data.speed[2])
	particleEmitter.SpreadAngle = Vector2.new(data.spread or 0, data.spread or 0)
	particleEmitter.Acceleration = data.accel or Vector3.new(0, 0, 0)
	particleEmitter.Drag = data.drag or 0
	particleEmitter.LightEmission = data.light or 0
	particleEmitter.Brightness = if (data.light or 0) >= 0.45 then 0.6 else 1
	particleEmitter.LightInfluence = data.lightInfluence or 0
	particleEmitter.Rotation = data.rot and NumberRange.new(data.rot[1], data.rot[2]) or NumberRange.new(0, 360)
	particleEmitter.ZOffset = if data.orient == VelocityPerpendicular then 0.2 else 0
	particleEmitter.RotSpeed = NumberRange.new(-(data.spin or 0), data.spin or 0)
	if data.orient then particleEmitter.Orientation = data.orient end
	if data.squash then particleEmitter.Squash = data.squash end
	particleEmitter.EmissionDirection = Enum.NormalId.Top
	particleEmitter.Rate = data.rate or 0
	particleEmitter.Enabled = data.rate ~= nil
	particleEmitter.LockedToPart = false
	particleEmitter.Parent = parent
	return particleEmitter
end

local function fxOff(): boolean -- 3 equivalent calls inferred from this helper
	return ReplicatedStorage:GetAttribute("VB_StickFxOff") == true
		or ReplicatedStorage:GetAttribute("VB_KitFxOff") == true
end

local class = {}
class.__index = class

function VBSticks.fx(instance, key, options)
	local v2 = key and VBSticks.PRESETS[key]
	if not (v2 and instance) then return nil end
	options = options or {}
	local object = setmetatable(
		{ bursts = {}, big = {}, last = 0, lastBig = 0, mult = if v then 0.5 else 1, tip = instance },
		class
	)

	local attachmentsByLift = {}
	local function add(list, data)
		local lift = data.lift or 0.06
		if not attachmentsByLift[lift] then
			attachmentsByLift[lift] = Instance.new("Attachment")
			attachmentsByLift[lift].Name = "Hit"
			attachmentsByLift[lift].Parent = instance.Parent
		end
		if data.hues then
			for i = 0, 4 do
				local clone = table.clone(data)
				clone.color, clone.count = C(Color3.fromHSV(i / 5, 0.75, 1)), data.count / 5
				local v3 = #list + 1
				list[v3] = { e = emitter(clone, attachmentsByLift[lift]), count = clone.count }
			end
		else
			local v3 = #list + 1
			list[v3] = { e = emitter(data, attachmentsByLift[lift]), count = data.count, one = data.one }
		end
	end
	for _, burst in ipairs(v2.bursts) do
		add(object.bursts, burst)
	end
	for _, v3 in ipairs(v2.big or {}) do
		add(object.big, v3)
	end
	object.points = attachmentsByLift
	if v2.trail and not v then
		local color2, lifetime = table.unpack(v2.trail)
		local trailUp = Instance.new("Attachment")
		trailUp.Name = "TrailUp"
		trailUp.Position = instance.Position * 0.35
		trailUp.Parent = instance.Parent
		local trail = Instance.new("Trail")
		trail.Attachment0 = trailUp
		trail.Attachment1 = instance
		trail.Color = color2
		local stretch = Enum.TextureMode.Stretch
		trail.Texture = "rbxassetid://126886642305027"
		trail.TextureMode = stretch
		trail.Lifetime = lifetime
		trail.LightEmission = 0.9
		trail.LightInfluence = 0
		trail.MinLength = 0.12
		trail.Transparency = N(0.35, 1)
		trail.WidthScale = N(1, 0.5)
		trail.Parent = instance.Parent
		trail.Enabled = not fxOff() -- inferred equivalent call

		object.trail = trail
	end
	if v2.idle and not v then object.idle = emitter(v2.idle, instance) end
	if v2.light and not v then
		local pointLight = Instance.new("PointLight")
		pointLight.Color = v2.light[1]
		pointLight.Range = 7
		pointLight.Brightness = 0
		pointLight.Shadows = false
		pointLight.Enabled = false
		pointLight.Parent = instance
		local lightMax = v2.light[2]
		object.light = pointLight
		object.lightMax = lightMax
	end
	return object
end

function class:hit(value)
	local v2 = fxOff() -- inferred equivalent call
	if self.trail then self.trail.Enabled = not v2 end
	if self.idle then self.idle.Enabled = not v2 end
	if v2 then return end
	local now = os.clock()
	if now - self.last < VBSticks.MIN_GAP then return end
	self.last = now
	value = value or 1
	if not self.tip.Parent then return end
	local worldPosition = self.tip.WorldPosition
	local cframe = CFrame.Angles(0, math.random() * 6.28, 0)
	for y, point in pairs(self.points) do
		point.WorldCFrame = CFrame.new(worldPosition + Vector3.new(0, y, 0)) * cframe
	end
	local function emit(list, p)
		for _, item in ipairs(list) do
			if item.e.Parent then
				item.e:Emit(
					item.one and item.count or math.max(1, math.floor(item.count * p * self.mult + math.random()))
				)
			end
		end
	end
	emit(self.bursts, value)
	if value >= 1.5 and now - self.lastBig >= VBSticks.BIG_GAP then
		self.lastBig = now
		emit(self.big, 1)
	end
	local light = self.light
	if light and light.Parent then
		if self.tween then self.tween:Cancel() end
		light.Enabled = true
		light.Brightness = self.lightMax * math.min(value, 1.5)
		self.tween = TweenService:Create(light, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Brightness = 0,
		})
		self.tween:Play()
	end
end

function class:setIdle(idle)
	if self.idle and self.idle.Parent then
		self.idle.Enabled = idle and not fxOff() -- inferred equivalent call
	end
end

return VBSticks