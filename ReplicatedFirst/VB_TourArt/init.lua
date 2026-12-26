local VBTourArt = {}
local TweenService = game:GetService("TweenService")
local LocalPlayer = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local fromRGB = Color3.fromRGB
local fromScale = UDim2.fromScale
local fromOffset = UDim2.fromOffset
local color = fromRGB(255, 243, 213)
local color2 = fromRGB(255, 194, 93)
local rbxassetfontsfamiliesOswaldjson = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local rbxassetfontsfamiliesMontserratjson = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
function VBTourArt.reduced()
	return ReplicatedStorage:GetAttribute("VB_UIReducedMotion")
		or ReplicatedStorage:GetAttribute("VB_UIReactiveEnabled") == false
		or LocalPlayer:GetAttribute("VB_UIReducedMotion")
end
local function add(className, parent, items) -- 29 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
		instance.BackgroundTransparency = 1
	end
	for k, item in items do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
VBTourArt.add = add
local function label(parent, text, textSize, position, size, color3, zIndex, rbxassetfontsfamiliesMontserratjson2) -- 2 equivalent calls inferred from this helper
	return add("TextLabel", parent, { -- inferred equivalent call
		Text = text,
		FontFace = rbxassetfontsfamiliesMontserratjson2 or rbxassetfontsfamiliesOswaldjson,
		TextSize = textSize,
		Position = position,
		Size = size,
		TextColor3 = color3 or color,
		ZIndex = zIndex or 3,
	})
end
VBTourArt.label = label
function VBTourArt.go(instance, p, goal)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(VBTourArt.reduced() and 0 or p, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		goal
	)
	tween:Play()
	return tween
end
function VBTourArt.brand(parent)
	local parent2 = add("Frame", parent, { -- inferred equivalent call
		Name = "Wordmark",
		Size = fromOffset(510, 150),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 4,
		Rotation = -4,
	})
	local uiScale = add("UIScale", parent2, {}) -- inferred equivalent call
	for i = 1, 2 do
		local v = i == 1
		local parent3 = label( -- inferred equivalent call
			parent2,
			"VIRTUAL BAND",
			96,
			fromOffset(if v then 4 else 0, if v then 6 else 0),
			fromOffset(510, 108),
			v and fromRGB(50, 9, 8) or color,
			i
		)
		add("UIStroke", parent3, { -- inferred equivalent call
			Thickness = if v then 5 else 1.5,
			Color = v and fromRGB(10, 6, 6) or color,
		})
		if not v then
			add("UIGradient", parent3, { -- inferred equivalent call
				Rotation = 90,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.57, fromRGB(255, 247, 232)),
					ColorSequenceKeypoint.new(1, fromRGB(183, 145, 101)),
				}),
			})
		end
	end
	label( -- inferred equivalent call
		parent2,
		"G R E E D ' S   E D I T I O N",
		16,
		fromOffset(0, 114),
		fromOffset(510, 28),
		color2,
		4,
		rbxassetfontsfamiliesMontserratjson
	)
	for _, xOffset in { 17, 381 } do
		add("Frame", parent2, { -- inferred equivalent call
			Position = fromOffset(xOffset, 128),
			Size = fromOffset(112, 2),
			BackgroundColor3 = color2,
			BackgroundTransparency = 0.27,
			ZIndex = 4,
		})
	end
	return parent2, uiScale
end

VBTourArt.colors = {
	teal = fromRGB(67, 218, 206),
	gold = fromRGB(245, 193, 85),
	purple = fromRGB(219, 132, 251),
	red = fromRGB(246, 101, 107),
	navy = fromRGB(119, 168, 237),
	steel = fromRGB(196, 210, 221),
}
VBTourArt.doodles = setmetatable({}, {
	__index = function(): string return "119273198792799" end,
})
VBTourArt.serif = Font.fromEnum(Enum.Font.Bodoni)
function VBTourArt.image(parent, p, position, size, zIndex)
	local tourInk = Instance.new("ImageLabel")
	tourInk.Name = "TourInk"
	tourInk.BackgroundTransparency = 1
	tourInk.Position = position
	tourInk.Size = size
	tourInk.ZIndex = zIndex or 1
	tourInk.Image = "rbxassetid://" .. p
	tourInk:SetAttribute("ConcertDecoration", true)
	tourInk.Parent = parent
	return tourInk
end

function VBTourArt.surface(parent, color3, value)
	local parent2 = add("Frame", parent, { -- inferred equivalent call
		Name = "StageLight",
		Size = fromScale(1, 1),
		BackgroundTransparency = 0.08,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 0,
	})
	parent2:SetAttribute("ConcertDecoration", true)
	add("UICorner", parent2, { -- inferred equivalent call
		CornerRadius = UDim.new(0, value or 10),
	})
	add("UIGradient", parent2, { -- inferred equivalent call
		Rotation = 66,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fromRGB(42, 19, 14):Lerp(color3, 0.12)),
			ColorSequenceKeypoint.new(0.39, fromRGB(25, 17, 16)),
			ColorSequenceKeypoint.new(0.82, fromRGB(13, 11, 12)),
			ColorSequenceKeypoint.new(1, fromRGB(11, 11, 16):Lerp(color3, 0.085)),
		}),
	})
	add( -- inferred equivalent call
		"UICorner",
		add("ImageLabel", parent2, { -- inferred equivalent call
			Name = "Grain",
			Image = "rbxassetid://117279581158891",
			ImageRectOffset = Vector2.new(122, 379),
			ImageRectSize = Vector2.new(772, 92),
			ScaleType = Enum.ScaleType.Tile,
			TileSize = fromOffset(540, 118),
			ImageTransparency = 0.62,
			Size = fromScale(1, 1),
			ZIndex = 0,
		}),
		{
			CornerRadius = UDim.new(0, value or 10),
		}
	)
	local parent3 = add("Frame", parent2, { -- inferred equivalent call
		Name = "Binding",
		Position = fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		ZIndex = 0,
	})
	add("UICorner", parent3, { -- inferred equivalent call
		CornerRadius = UDim.new(0, math.max(2, (value or 10) - 3)),
	})
	add("UIStroke", parent3, { Color = fromRGB(222, 181, 113), Thickness = 1, Transparency = 0.64 }) -- inferred equivalent call
	local parent4 = add("Frame", parent2, { -- inferred equivalent call
		Name = "Highlight",
		BackgroundTransparency = 0.16,
		BackgroundColor3 = color3,
		Position = fromOffset(12, 0),
		Size = UDim2.new(1, -24, 0, 2),
	})
	add("UIGradient", parent4, { -- inferred equivalent call
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.23, 0.05),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	return parent2, parent4
end
function VBTourArt.plaque(p, key)
	local color3 = VBTourArt.colors[key]
	local surface = VBTourArt.surface(p, color3, 16)
	add("UIStroke", surface, { Color = color3, Thickness = 1, Transparency = 0.53 }) -- inferred equivalent call
	return surface
end

local object = setmetatable({}, { __mode = "k" })
function VBTourArt.trySkin(key, skin, preview)
	local v = object[key]
	if not v or v.skin.SkinId ~= skin.SkinId then
		object[key] = { skin = skin, preview = preview }
	end
end
function VBTourArt.scene(instance, key)
	local isShopBackdrop = instance.Name == "ShopBackdrop"
	local isTagShopBackdrop = instance.Name == "TagShopBackdrop"

	local color4 = fromRGB(215, 214, 214) or VBTourArt.colors[key]
	local frame = add("Frame", instance, { -- inferred equivalent call
		Name = "TourStage",
		BackgroundTransparency = 0,
		Size = fromScale(1, 1),
		BackgroundColor3 = fromRGB(252, 249, 246),
		ZIndex = 0,
	})
	frame:SetAttribute("ConcertDecoration", true)
	add("UIGradient", frame, { -- inferred equivalent call
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fromRGB(12, 11, 16)),
			ColorSequenceKeypoint.new(0.32, color4:Lerp(fromRGB(31, 31, 34), 0.42)),
			ColorSequenceKeypoint.new(0.57, color4),
			ColorSequenceKeypoint.new(0.75, fromRGB(45, 42, 47)),
			ColorSequenceKeypoint.new(0.83, fromRGB(9, 8, 12)),
			ColorSequenceKeypoint.new(1, fromRGB(3, 3, 6)),
		}),
	})
	local image = VBTourArt.image(frame, "77338311301986", fromScale(0, 0), fromScale(1, 1), 1)
	image.ScaleType = Enum.ScaleType.Crop
	image.ImageColor3 = fromRGB(242, 242, 242) or color4:Lerp(fromRGB(240, 237, 229), 0.63)
	local viewportFrame = add("ViewportFrame", frame, { -- inferred equivalent call
		Name = "Soundstage",
		Size = fromScale(1, 1),
		Ambient = fromRGB(85, 84, 88) or fromRGB(153, 141, 151),
		LightColor = fromRGB(255, 240, 215),
		LightDirection = Vector3.new(-0.45, -0.75, -1),
		ZIndex = 2,
	})
	local currentCamera = add("Camera", viewportFrame, { FieldOfView = 34 }) -- inferred equivalent call
	viewportFrame.CurrentCamera = currentCamera
	local worldModel = Instance.new("WorldModel", viewportFrame)
	local function part(worldModel2, vector3, cframe, color3) -- 6 equivalent calls inferred from this helper
		local part2 = Instance.new("Part")
		part2.Anchored = true
		part2.CanCollide = false
		part2.CastShadow = false
		part2.Size = vector3
		part2.CFrame = cframe
		part2.Color = color3
		part2.Parent = worldModel2
		return part2
	end
	local color3 = fromRGB(16, 15, 21)
	local function scenery()
		for _, v in {
			-1,
			1,
		} do
			for i = 0, 2 do
				local v2 = v * (i * 2.35 + 5.1)
				local y = i * 0.38 + -1.18
				part(worldModel, Vector3.new(2.3, 4.3, 1.9), CFrame.new(v2, y, -2), color3) -- inferred equivalent call
				for j = 0, 1 do
					local cframe = CFrame.new(v2, y + 1 - j * 2, -0.99) * CFrame.Angles(0, math.rad(90), 0)
					for k, z in { 1.84, 1.68, 0.66 } do
						local vector3 = Vector3.new(0.08, z, z)
						local cframe2 = cframe * CFrame.new(-0.05 * k, 0, 0)
						local color5 = k == 2 and color3 or fromRGB(58, 55, 59)
						local part_2 = part(worldModel, vector3, cframe2, color5) -- inferred equivalent call
						part_2.Shape = Enum.PartType.Cylinder
					end
				end
			end
			part(worldModel, Vector3.new(0.12, 17, 0.12), CFrame.new(v * 6.6, 2, -4), color3) -- inferred equivalent call
			part(worldModel, Vector3.new(0.12, 17, 0.12), CFrame.new(v * 7.3999999999999995, 2, -4), color3) -- inferred equivalent call
			for i = 0, 10 do
				part( -- inferred equivalent call
					worldModel,
					Vector3.new(1.36, 0.115, 0.1),
					CFrame.new(v * 7, i + -3, -4) * CFrame.Angles(0, 0, i % 2 == 0 and 0.91 or -0.91),
					color3
				)
			end
		end
		part(worldModel, Vector3.new(40, 0.38, 7), CFrame.new(0, -3.37, -1), color3) -- inferred equivalent call
	end
	for i = 1, 5 do
		add("UIGradient", add("Frame", frame, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = fromRGB(255, 254, 250),
			BackgroundTransparency = 0.86,
			Position = fromScale((i - 1) / 8, 0.22),
			Rotation = (i % 2 == 0 and 1 or -1) * (i * 13 % 26 + 15),
			Size = fromScale(0.128, 1.22),
		}), {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.48, 0.5),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
	end
	add("UIGradient", add("Frame", frame, { -- inferred equivalent call
		Size = fromScale(1, 0.35),
		Position = fromScale(0, 0.65),
		BackgroundTransparency = 0,
		BackgroundColor3 = fromRGB(6, 5, 8),
		ZIndex = 3,
	}), { Rotation = 90, Transparency = NumberSequence.new(1, 0) })
	add( -- inferred equivalent call
		"UIGradient",
		add("Frame", frame, { -- inferred equivalent call
			Size = fromScale(1, 1),
			BackgroundTransparency = 0,
			BackgroundColor3 = fromRGB(7, 5, 9),
			ZIndex = 4,
		}),
		{
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.08),
				NumberSequenceKeypoint.new(0.48, 0.62),
				NumberSequenceKeypoint.new(0.66, 1),
				NumberSequenceKeypoint.new(1, 0.38),
			}),
		}
	)
	local clone, preRenderConnection, flag
	local v = 0
	local clones = {}
	local v2, lastValue, v3
	local stageCopies, v4, v5, v6, instrumentType, transparenciesByDescendant
	local v7 = 0
	local total = 0
	local lastPreviewTag
	local total2 = 10
	local v8 = 0

	local preset, v9
	local v10 = {}
	local valuesByKey = {}
	local indices = {}
	local random = Random.new()
	local function clearFx() -- 2 equivalent calls inferred from this helper
		if v9 then v9:Destroy() end
		v9 = nil
		preset = nil
		table.clear(v10)
		table.clear(valuesByKey)
		table.clear(indices)
	end
	local function sample(list, p)
		for i = 2, #list do
			local item = list[i]
			if p <= item.Time then
				local item2 = list[i - 1]
				local v11 = (p - item2.Time) / (item.Time - item2.Time)
				if typeof(item2.Value) == "Color3" then return item2.Value:Lerp(item.Value, v11) end
				return item2.Value + (item.Value - item2.Value) * v11
			end
		end
		return list[#list].Value
	end
	local function sprite() -- 2 equivalent calls inferred from this helper
		return add("ImageLabel", v9, { -- inferred equivalent call
			Name = "StickSpark",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = false,
			ZIndex = 5,
		})
	end

	local function emit(data, pos, count)
		for _ = 1, count do
			local v11
			for _, v12 in v10 do
				if not v12.live then
					v11 = v12
					break
				end
			end

			if not v11 then
				if #v10 >= 60 then return end
				v11 = { pic = sprite() } -- inferred equivalent call
				table.insert(v10, v11)
			end
			local v12 = math.rad(random:NextNumber(-1, 1) * (data.spread or 35))
			local v13 = random:NextNumber(data.speed[1], data.speed[2]) * 0.64
			v11.velocity = Vector3.new(math.sin(v12) * v13, math.cos(v12) * v13, 0)
			v11.pos = pos
			v11.live = true
			v11.age = 0
			v11.life = random:NextNumber(data.life[1], data.life[2])
			v11.size = data.size.Keypoints
			v11.color = data.color.Keypoints
			v11.alpha = data.alpha and data.alpha.Keypoints
			v11.accel = data.accel or Vector3.new(0, 0, 0)
			v11.drag = data.drag or 0
			v11.spin = (data.spin or 0) * random:NextNumber(-1, 1)
			v11.pic.Image = data.tex
			v11.pic.Visible = true
		end
	end
	local function drawFx(dt, p)
		if not preset then return end
		if p or ReplicatedStorage:GetAttribute("VB_StickFxOff") or v6 ~= object[instance] then
			if v9 then v9.Visible = false end
			for _, v11 in v10 do
				v11.live = false
				v11.pic.Visible = false
			end
			return
		end
		if not v9 then
			v9 = add("Frame", frame, { -- inferred equivalent call
				Name = "StickEffects",
				BackgroundTransparency = 1,
				Size = fromScale(1, 1),
				ClipsDescendants = true,
				ZIndex = 5,
			})
			v9:SetAttribute("ConcertDecoration", true)
		end
		v9.Visible = true
		local absoluteSize = viewportFrame.AbsoluteSize
		local function project(pos) -- 2 equivalent calls inferred from this helper
			local pointToObjectSpace = currentCamera.CFrame:PointToObjectSpace(pos)
			local v11 = absoluteSize.Y / (math.max(0.1, -pointToObjectSpace.Z) * 0.611)
			return UDim2.new(0.5, pointToObjectSpace.X * v11, 0.5, -pointToObjectSpace.Y * v11), v11
		end
		for k, v11 in valuesByKey do
			if not v11.glow then
				v11.glow = sprite() -- inferred equivalent call
				v11.glow.Name = k .. "Tip"
				v11.glow.Visible = true
				v11.glow.Image = "rbxasset://textures/particles/forcefield_glow_main.dds"
				v11.glow.ImageColor3 = preset.light and preset.light[1] or preset.bursts[1].color.Keypoints[1].Value
			end
			local position, v12 = project(v11.pos) -- inferred equivalent call
			v11.glow.Position = position
			v11.glow.Size = fromOffset(v12 * 0.56, v12 * 0.56)
			v11.glow.ImageTransparency = 1 - v7 * 0.83
			if indices[k] ~= v11.index then
				if indices[k] and v7 > 0.88 then
					for _, burst in preset.bursts do
						emit(
							burst,
							v11.pos,
							math.max(
								1,
								math.floor(burst.count * (UserInputService.TouchEnabled and 0.48 or 0.85) + 0.5)
							)
						)
					end
				end
				indices[k] = v11.index
			end
			if preset.idle and not UserInputService.TouchEnabled then
				v11.untilNext = (v11.untilNext or 0) - dt
				if v11.untilNext <= 0 then
					emit(preset.idle, v11.pos, 1)
					v11.untilNext = 1 / (preset.idle.rate or 5)
				end
			end
		end
		for _, v11 in v10 do
			if v11.live then
				v11.age += dt
				local v12 = v11.age / v11.life
				if v12 >= 1 then
					v11.live = false
					v11.pic.Visible = false
				else
					v11.velocity = (v11.velocity + v11.accel * dt) * math.exp(-v11.drag * dt)
					v11.pos += v11.velocity * dt
					local position, v13 = project(v11.pos) -- inferred equivalent call
					local v14 = math.max(2, v13 * sample(v11.size, v12) * 1.48)
					v11.pic.Position = position
					v11.pic.Size = fromOffset(v14, v14)
					v11.pic.Rotation = v11.spin * v11.age
					v11.pic.ImageColor3 = sample(v11.color, v12)
					v11.pic.ImageTransparency = v11.alpha and sample(v11.alpha, v12) or v12 * v12
				end
			end
		end
	end

	local v11
	local function prepareSax(instance2)
		local body = instance2:FindFirstChild("Body")
		if
			not (
				body
				and body:FindFirstChild("VB_Frame")
				and body:FindFirstChild("RightHandTarget")
				and body:FindFirstChild("LeftHandTarget")
			)
		then
			return
		end
		local worldCFrame = body.VB_Frame.WorldCFrame
		local v12 = {
			pivot = worldCFrame:ToObjectSpace(instance2:GetPivot()), right = worldCFrame:PointToObjectSpace(body.RightHandTarget.WorldPosition),
			left = worldCFrame:PointToObjectSpace(body.LeftHandTarget.WorldPosition), keys = {},
		}
		for _, part2 in instance2:GetDescendants() do
			local VB_Key = part2:GetAttribute("VB_Key")
			if not (part2:IsA("BasePart") and VB_Key) then
				continue
			end
			local vectorToWorldSpace = body.CFrame:VectorToWorldSpace(
				part2:GetAttribute("VB_PressDir") or -Vector3.new(0, 0, 1)
			)
			local VB_PressPivot = part2:GetAttribute("VB_PressPivot")
			table.insert(v12.keys, {
				part = part2, base = worldCFrame:ToObjectSpace(part2.CFrame), dir = worldCFrame:VectorToObjectSpace(vectorToWorldSpace), phase = #v12.keys
					* 1.71,
				pivot = VB_PressPivot and worldCFrame:PointToObjectSpace(body.CFrame * VB_PressPivot), axis = VB_PressPivot
					and worldCFrame:VectorToObjectSpace(body.CFrame:VectorToWorldSpace(part2:GetAttribute("VB_PressAxis"))),
				angle = VB_PressPivot and math.rad(part2:GetAttribute("VB_PressAngle")),
			})
		end
		return v12
	end
	local function equip(p)
		clearFx() -- inferred equivalent call
		if p.skin.StickFx then
			preset = require(ReplicatedStorage.VB_Sticks).PRESETS[p.skin.StickFx]
		end
		if stageCopies then stageCopies:Destroy() end
		if v4 then v4:Destroy() end
		stageCopies, v4, v5 = p.preview.stageCopies(p.skin)
		instrumentType = p.skin.InstrumentType
		v6 = p
		total = 0
		transparenciesByDescendant = {}
		v11 = instrumentType == "sax" and stageCopies and prepareSax(stageCopies) or nil
		for _, v12 in { stageCopies, v4 } do
			if v4 then
				v12:ScaleTo(v12:GetScale() * 1.86 / 2.28)
				local radial = require(ReplicatedStorage.VB_Sticks).RADIAL or 1.45
				for _, part2 in v12:GetDescendants() do
					if part2:IsA("BasePart") then
						local function thickness(p2) -- 3 equivalent calls inferred from this helper
							return 1 + (radial - 1) * (1 - p2.X * p2.X)
						end
						local cframe = part2.CFrame
						part2.Size *= Vector3.new(
							thickness(cframe.RightVector), -- inferred equivalent call
							thickness(cframe.UpVector), -- inferred equivalent call
							thickness(cframe.LookVector) -- inferred equivalent call
						)
					end
				end
			end
			v12.Name = "StageInstrument_" .. p.skin.SkinId
			for _, descendant in v12:GetDescendants() do
				if descendant:IsA("BasePart") or descendant:IsA("Decal") then
					transparenciesByDescendant[descendant] = descendant.Transparency
				end
			end
			v12.Parent = clone
		end
	end
	local function updateShop(p, p2)
		local v12 = object[instance]
		if not v12 then return end
		local lastValue2 = v7
		if v6 ~= v12 then
			v7 = if p2 then 0 else math.max(0, v7 - p * 6)
			if v7 == 0 then
				equip(v12)
				lastValue2 = -1
			end
		end
		if v6 == v12 then v7 = if p2 then 1 else math.min(1, v7 + p * 4.6) end
		if lastValue2 ~= v7 and transparenciesByDescendant then
			local v13 = v7 * v7 * (3 - v7 * 2)
			for k, v14 in transparenciesByDescendant do
				k.Transparency = 1 - (1 - v14) * v13
			end
		end
		total += p
	end
	local function react(p, p2, p3)
		if p2 then
			lastValue = p
		elseif lastValue == p then
			lastValue = nil
		end
		if p3 then v3 = 1 end
	end

	local function setupPose(instance2)
		local head = clone:FindFirstChild("Head")
		if not head then return end
		local cframe = head.CFrame
		local v12 = cframe.Position - Vector3.new(0, 1, 0) * head.Size.Y * 0.45
		local pivot = instance2 and instance2:GetPivot()
		local valuesByKey2 = {}
		for _, accessory in clone:GetChildren() do
			if accessory:IsA("Accessory") then
				local handle = accessory:FindFirstChild("Handle")
				local attachment = handle and handle:FindFirstChildWhichIsA("Attachment")
				if attachment and head:FindFirstChild(attachment.Name) then
					for _, part2 in accessory:GetDescendants() do
						if part2:IsA("BasePart") then
							valuesByKey2[part2] = cframe:ToObjectSpace(part2.CFrame)
						end
					end
				end
			end
		end

		local cframe2 = CFrame.new(cframe.Position) * CFrame.Angles(0, 3.3015926535897933, 0)

		local newVector3 = Vector3.new
		local newCFrame = CFrame.new
		local angles = CFrame.Angles
		local function swing(vector, unit) -- 5 equivalent calls inferred from this helper
			local cross = vector:Cross(unit)
			return newCFrame(0, 0, 0, cross.X, cross.Y, cross.Z, 1 + vector:Dot(unit))
		end
		local upperTorso = clone:FindFirstChild("UpperTorso") or clone:FindFirstChild("Torso")
		local cframes = {}
		if upperTorso then cframes[upperTorso] = upperTorso.CFrame end
		for _, accessory in clone:GetChildren() do
			if accessory:IsA("Accessory") then
				local attachment = accessory:FindFirstChildWhichIsA("Attachment", true)
				if
					attachment
					and (
						attachment.Name:find("Shoulder")
						or attachment.Name:find("Body")
						or attachment.Name:find("Neck")
					)
				then
					for _, part2 in accessory:GetDescendants() do
						if part2:IsA("BasePart") and not valuesByKey2[part2] then
							cframes[part2] = part2.CFrame
						end
					end
				end
			end
		end
		local function arm(p, p2)
			local v13 = clone:FindFirstChild(p .. "UpperArm") or clone:FindFirstChild(p .. " Arm")
			if not v13 then return function() end end
			local child = clone:FindFirstChild(p .. "LowerArm")
			local child2 = clone:FindFirstChild(p .. "Hand")
			local child3 = v13:FindFirstChild(p .. "ShoulderRigAttachment")
			local worldPosition = child3 and child3.WorldPosition
				or v13.Position + Vector3.new(0, 1, 0) * v13.Size.Y * 0.36
			local v14 = v13.Size.Y * 0.89
			local v15 = child and child.Size.Y * 0.94 or 1
			local vector3 = newVector3(p2 * 0.74, -1, -0.35)
			local v16 = angles(0, 0, p2 * 0.31) * angles(math.rad(-90), 0, 0)
			local cframe3 = angles(math.rad(-90), 0, 0)
			return function(cframe4, p3, p4)
				local v17 = cframe4 * worldPosition
				local v18 = p3 * p4
				local v19 = v18 - v17
				local unit = v19.Unit
				if not (child and child2) then
					v13.CFrame = newCFrame(v17 + unit * v13.Size.Y * 0.46) * swing(-Vector3.new(0, 1, 0), unit) -- inferred equivalent call
					return v17 + unit * v13.Size.Y * 0.91
				else
					local clamped = math.clamp(v19.Magnitude - 0.12, math.abs(v14 - v15) + 0.04, v14 + v15 - 0.035)
					local v20 = (clamped * clamped + v14 * v14 - v15 * v15) / (clamped * 2)
					local vector = cframe4:VectorToWorldSpace(vector3:Lerp(newVector3(p2 * 0.38, -1, -0.68), v))
					local v21 = v17
						+ unit * v20
						+ (vector - unit * vector:Dot(unit)).Unit * math.sqrt(math.max(0, v14 * v14 - v20 * v20))
					local v22 = v17 + unit * clamped
					v13.CFrame = newCFrame((v17 + v21) * 0.5) * swing(-Vector3.new(0, 1, 0), (v21 - v17).Unit) -- inferred equivalent call
					child.CFrame = newCFrame((v21 + v22) * 0.5)
						* swing(Vector3.new(0, 0, 1), (v22 - v21).Unit) -- inferred equivalent call
						* cframe3
					child2.CFrame = newCFrame(v22 + unit * 0.12) * p3.Rotation * v16
					return child2.Position
				end
			end
		end
		local v13 = arm("Right", -1)
		local v14 = arm("Left", 1)

		local sin = math.sin
		local cos = math.cos
		local function follow(p) -- 26 equivalent calls inferred from this helper
			local v15 = 0
			local v16 = 0
			return function(p2, p3)
				if p3 == 0 then
					v15 = p2
					v16 = 0
				else
					local v17 = math.exp(-p * p3)
					local v18 = v15 - p2
					local v19 = v16 + p * v18
					v15 = p2 + (v18 + v19 * p3) * v17
					v16 = (v16 - p * v19 * p3) * v17
				end

				return v15
			end
		end

		local v15 = follow(12) -- inferred equivalent call
		local v16 = follow(11) -- inferred equivalent call
		local v17 = follow(10) -- inferred equivalent call
		local v18 = follow(9) -- inferred equivalent call
		local v19 = follow(11) -- inferred equivalent call
		local v20 = follow(19) -- inferred equivalent call
		local v21 = follow(14) -- inferred equivalent call

		local lastValue2
		local total3 = 2
		local total4 = 2
		local v22 = follow(11) -- inferred equivalent call
		local v23 = follow(10) -- inferred equivalent call
		local v24 = follow(10) -- inferred equivalent call

		local function ramp(p, p2, p3) -- 2 equivalent calls inferred from this helper
			local clamped = math.clamp((p - p2) / (p3 - p2), 0, 1)
			return clamped * clamped * (3 - clamped * 2)
		end
		local function cue(p, p2, p3, p4, p5) -- 19 equivalent calls inferred from this helper
			return ramp(p, p2, p3) * (1 - ramp(p, p4, p5)) -- inferred equivalent call
		end
		local v25 = follow(13) -- inferred equivalent call
		local v26 = follow(14) -- inferred equivalent call
		local v27 = follow(13) -- inferred equivalent call
		local v28 = follow(15) -- inferred equivalent call
		local v29 = follow(12) -- inferred equivalent call
		local v30 = follow(13) -- inferred equivalent call
		local v31 = follow(12) -- inferred equivalent call
		local v32 = follow(28) -- inferred equivalent call
		local v38 = follow(17) -- inferred equivalent call
		local v39 = follow(14) -- inferred equivalent call
		local v40 = follow(13) -- inferred equivalent call
		local v41 = follow(15) -- inferred equivalent call
		local v42 = follow(16) -- inferred equivalent call
		local v43 = follow(13) -- inferred equivalent call
		local v44 = follow(14) -- inferred equivalent call
		local v45 = follow(14) -- inferred equivalent call

		local v46 = {}
		local v47 = Vector3.new(-0.78, -0.46, 1.88)
		local v48 = Vector3.new(1.62, -0.21, 1.22)
		local function aimHands(cframe3, cframe4, lerped, lerped2, p) -- 1 equivalent call inferred from this helper
			local v49 = if p == 0 then 1 else 1 - math.exp(-p * (v * 24 + 22))
			v47 = v47:Lerp(lerped, v49)
			v48 = v48:Lerp(lerped2, v49)
			local v50 = v13(cframe3, cframe4, v47)
			local v51 = v14(cframe3, cframe4, v48)
			return v50 or cframe4 * v47, v51 or cframe4 * v48
		end

		local cframes2 = {}
		local v49 = {}
		if isShopBackdrop then
			local stageThrone = script:FindFirstChild("StageThrone")
			if stageThrone then
				local clone2 = stageThrone:Clone()

				clone2.Size *= 1.68 / clone2.Size.Y
				clone2.CFrame = newCFrame(0, -2.3400000000000003, -0.16)
					* angles(0, math.pi, 0)
					* stageThrone.CFrame.Rotation
				clone2.Transparency = 1
				clone2.Parent = clone
				table.insert(clones, clone2)
			end
			local lowerTorso = clone:FindFirstChild("LowerTorso")
			if lowerTorso then cframes2[lowerTorso] = lowerTorso.CFrame end
			for _, accessory in clone:GetChildren() do
				if accessory:IsA("Accessory") then
					local attachment = accessory:FindFirstChildWhichIsA("Attachment", true)
					if attachment and attachment.Name:find("Waist") then
						for _, part2 in accessory:GetDescendants() do
							if part2:IsA("BasePart") then cframes2[part2] = part2.CFrame end
						end
					end
				end
			end
			for _, v51 in {
				-1,
				1,
			} do
				local v52 = if v51 < 0 then "Right" else "Left"
				local v53 = clone:FindFirstChild(v52 .. "UpperLeg") or clone:FindFirstChild(v52 .. " Leg")
				local child = clone:FindFirstChild(v52 .. "LowerLeg")
				local child2 = clone:FindFirstChild(v52 .. "Foot")
				if v53 then
					local cframe3 = v53.CFrame
					local cframe4 = child and child.CFrame
					local cframe5 = child2 and child2.CFrame
					local child3 = v53:FindFirstChild(v52 .. "HipRigAttachment")
					local worldPosition = child3 and child3.WorldPosition
						or v53.Position + Vector3.new(0, 1, 0) * v53.Size.Y * 0.47
					table.insert(v49, function(alpha, p, p2)
						local v54 = p * worldPosition
						local unit = newVector3(0.36 * v51, 0, 1).Unit
						local cframe6 = angles(0, math.pi + 0.35 * v51, 0)
						if not (child and child2) then
							v53.CFrame = cframe3:Lerp(
								newCFrame(v54 + unit * 0.75 - newVector3(0, 0.4 + 0.1 * p2, 0))
									* cframe6
									* angles(1.07 - 0.09 * p2, 0, 0),
								alpha
							)
							return
						end
						local v55 = v53.Size.Y * 0.87
						local v56 = child.Size.Y * 0.84
						local vector3 = newVector3(v51 * 1.22, -2.98, 1.72)
						local v57 = 0.33 * (1 - p2)
						local v58 = vector3 - unit * 0.34 + newVector3(0, 0.09 + 0.13 * (1 - p2), 0)
						local unit2 = (v58 - v54).Unit
						local magnitude = math.clamp((v58 - v54).Magnitude, 0.2, v55 + v56 - 0.01)
						local v59 = (v55 * v55 + magnitude * magnitude - v56 * v56) / (magnitude * 2)
						local v60 = v54
							+ unit2 * v59
							+ (unit - unit2 * unit:Dot(unit2)).Unit * math.sqrt(math.max(0, v55 * v55 - v59 * v59))
						v53.CFrame = cframe3:Lerp(
							newCFrame((v54 + v60) * 0.5) * swing(-Vector3.new(0, 1, 0), (v60 - v54).Unit) * cframe6, -- inferred equivalent call
							alpha
						)
						child.CFrame = cframe4:Lerp(
							newCFrame((v60 + v58) * 0.5) * swing(-Vector3.new(0, 1, 0), (v58 - v60).Unit) * cframe6, -- inferred equivalent call
							alpha
						)
						child2.CFrame = cframe5:Lerp(
							newCFrame(vector3) * cframe6 * angles(-v57, 0, 0) * newCFrame(0, 0, 0.23),
							alpha
						)
					end)
				end
			end
		end

		local function motionPath(p, p2)
			local v50 = p2 > 0
			local v51 = (p + (v50 and 0.26 or 0)) % 0.52
			local v52 = v50 and cue(p, 2.44, 2.74, 3.46, 3.82) or cue(p, 2.7, 3.02, 3.76, 4.08) -- inferred equivalent call
			local v53 = v50 and cue(p, 4.55, 4.84, 5.55, 5.85) or cue(p, 4.28, 4.57, 4.8, 5.12) -- inferred equivalent call
			local v54 = v50
				and (Vector3.new(1.59, -0.44, 2.56)):Lerp(Vector3.new(0.56, -0.54, 2.68), v52)
					:Lerp(Vector3.new(2.05, -0.07, 2.48), v53)
				or (Vector3.new(-0.34, -0.86, 2.55)):Lerp(
					Vector3.new(-0.82, -0.51, 2.72),
					cue(p, 2.2, 2.49, 2.68, 3.01) -- inferred equivalent call
				)
					:Lerp(Vector3.new(-1.76, -0.98, 2.58), v52)
					:Lerp(Vector3.new(-1.97, 0.12, 2.54), v53)
			local v55 = cue(p, 0, 0.3, 8.04, 8.32) -- inferred equivalent call

			local v56 = (v50 and 0.75 or 0.92) + sin(p * 3.02 + p2) * 0.08 + 0.34 * v53
			local v57 = cue(v51, 0.1, 0.32, 0.355, 0.505) -- inferred equivalent call

			local v58 = cue(v51, 0, 0.075, 0.085, 0.22) -- inferred equivalent call
			local v59 = 0.3 * v58 + v57
			local v60 = 0.44 * v58 + cue(v51, 0.15, 0.36, 0.38, 0.52) -- inferred equivalent call
			local clamped = math.clamp((v54.X - p2 * 1.07) * 0.64, -0.72, 0.72)
			local v61 = math.sqrt(1 - clamped * clamped)
			local v62 = -0.43 + v56 * (1.14 * v60 + 0.12 * v59)
			local vector3 = newVector3(clamped * cos(v62), sin(v62), v61 * cos(v62))
			local vector3_2 = newVector3(clamped * 0.9089657496748851, -0.41687080242921076, v61 * 0.9089657496748851)
			local v63 = v54 - vector3_2 * 1.38 + newVector3(p2 * 0.06, 0.34 * v56, -0.14) * v59
			local vector3_3 = newVector3(p2 * 1.1, -0.21, 1.41)
			return
				vector3_3:Lerp(v63, v55),
				newVector3(-p2 * 0.25, 0.55, 0.795):Lerp(vector3, v55).Unit,
				v55 * (1 - v57),
				v53 * v55
		end
		local v50 = {
			Tile_shop = 1,
			Tile_outfits = 2,
			Tile_rewards = 3,
			Tile_admin = 2,
			Tile_sheets = 1,
			Tile_metronome = 3,
			Tile_settings = 2,
			Shop_skins = 1,
			Shop_pedals = 3,
			Shop_tags = 2,
		}
		local v51 = 1
		return function(p, p2, p3)
			if p3 then p2 = 0 end
			if isShopBackdrop then
				p = math.min(p, 1 / 30)
				updateShop(p, p3)
			end
			if isTagShopBackdrop then
				local previewTag = instance:GetAttribute("PreviewTag")
				if previewTag ~= lastPreviewTag then
					lastPreviewTag = previewTag
					total2 = 0
					v8 = 0
					for i = 1, #(previewTag or "") do
						v8 = (v8 + string.byte(previewTag, i)) % 3
					end
				end
				total2 += p
			end
			local v52 = not p3 and lastValue and lastValue.Parent and lastValue
			if v52 and lastValue2 ~= v52 then
				lastValue2 = v52
				v51 = v50[v52.Name] or 1
				total3 = 0
			elseif not v52 then
				lastValue2 = nil
			end
			if v3 and v3 > 0 then
				total4 = 0
				v3 = 0
			end
			total3 += p
			total4 += p
			local v53 = v52
				and (v52.AbsolutePosition.Y + v52.AbsoluteSize.Y * 0.5 - frame.AbsolutePosition.Y)
				/ math.max(1, frame.AbsoluteSize.Y)
				or 0.44
			local v54 = math.min(total3 / 0.94, 1) * math.pi
			local v55 = sin(v54) ^ 2
			local v56 = v51 == 1 and v55 or 0
			local v57 = v51 == 2 and v55 or 0
			local v58 = v51 == 3 and sin(v54 * 2) ^ 2 or 0
			local v59 = math.min(total4 / 0.48, 1) * math.pi
			local v60 = sin(v59) ^ 2

			local v61 = if isShopBackdrop or isTagShopBackdrop then 0 else math.min(total3, total4)
			local clamped = if p3 then 0 else math.clamp(((v61 + 1.25) % 7.8 - 5.7) / 1.9, 0, 1)
			local v62 = sin(math.pi * math.min(1, clamped * 3)) ^ 2
			local v63 = sin(math.pi * math.clamp((clamped - 0.22) / 0.78, 0, 1)) ^ 2
			local v64 = p2 * 2.55
			local v65 = sin(v64)
			local v66 = sin(v64 * 0.5)
			local v67 = if p3 then 0 else 1
			local v68 = v15((v52 and -0.71 or -0.19) + v63 * 0.48, p)
			local v69 = v16(v52 and (v53 - 0.28) * 0.63 or 0.025, p)
			local v70 = v17(v63 * 0.31 - v62 * 0.085 + 0.24 * v56 + 0.075 * v58 + v60 * 0.105, p)
			local v71 = v18(v63 * 0.115 - v62 * 0.13 - 0.16 * v57 + 0.07 * v56 - 0.05 * v58, p)
			local v72 = v19(v63 * -0.44 + v62 * 0.14 - 0.34 * v56 + 0.22 * v57 + 0.12 * v58, p)
			local v73 = v20(
				v63 * 0.19 * sin(18 * clamped)
					+ v55 * 0.24 * sin(v54 * 4)
					+ 0.2 * v58 * sin(v54 * 6)
					- sin(v59 * 2) * 0.32,
				p
			)
			local v74 = v21(v62 * 0.23 - v63 * 0.19 + 0.25 * v58 - 0.13 * v56 + 0.13 * v57 + v60 * 0.19, p)
			local v75 = 0
			local v76 = 0
			local v77 = 0
			local v78 = 0
			local v79 = 0
			local v80 = 0
			local v81, v82, v83, v84, v85, v86, v87
			local v88 = 0
			local v89 = 0
			local v90 = 0
			local v91 = 0
			local v92 = 0
			local v93 = 0
			local v94 = 0
			if isShopBackdrop then
				local isSticks = instrumentType == "sticks"
				local v95 = total % 13.8
				v87 = if p3 then 0 else total % 8.32
				local v96 = if p3 or isSticks or v11 then 0 else 1
				local v97 = if not p3 and isSticks then 1 else 0
				v88 = v31(isSticks and 1 or 0, p3 and 0 or p)
				v76 = v25(v96 * cue(v95, 0.08, 0.72, 1.42, 2.25), p) -- inferred equivalent call
				v77 = v26(v96 * cue(v95, 1.35, 2.08, 2.62, 3.42), p) -- inferred equivalent call
				v78 = v27(v96 * cue(v95, 2.45, 3.22, 4.13, 4.86), p) -- inferred equivalent call
				v79 = v28(v96 * cue(v95, 4.02, 5.18, 6.16, 7.28), p) -- inferred equivalent call
				local v98 = v29(v96 * cue(v95, 6.98, 7.68, 12.58, 13.58), p) -- inferred equivalent call
				local v99 = v30(v96 * cue(v95, 11.44, 12.26, 12.57, 13.46), p) -- inferred equivalent call
				local isBass = instrumentType == "bass"
				local v100 = v95 * (if isBass then 9.4 else 13.4)
				local v101 = sin(v100 + sin(v95 * 3.1) * 0.45) + sin(2 * v100 + 0.3) * 0.28
				v92 = v32(v98 * v101 * (isBass and 0.24 or 0.41), p)
				v93 = v38(v98 * (sin(v95 * 3.6) * 0.34 + sin(v95 * 8) * 0.115) - v99 * 0.36, p)
				local v102
				v81, v83, v89, v102 = motionPath(v87, -1)
				local v103
				v82, v84, v90, v103 = motionPath(v87, 1)
				v89 *= v97
				v90 *= v97
				v102 *= v97
				v103 *= v97
				v = v88
				v91 = (v82.X + v81.X) * 0.65 * v97
				v85 = cue((v87 + 0.19) % 1.04, 0, 0.18, 0.24, 0.55) -- inferred equivalent call
				v86 = cue((v87 + 0.4) % 0.52, 0, 0.12, 0.22, 0.49) -- inferred equivalent call
				v94 = v39(v98 * sin(v95 * 6.7) + (v90 + v89) * 0.48 - (v102 + v103) * 0.52, p)
				v80 = v40(v98 * 0.18 * sin(v95 * 3.28) + v91 * 0.19 + (v102 - v103) * 0.13 - v78 * 0.19 + v76 * 0.18, p)
				v68 = v76 * 0.67
					+ -0.18
					+ v77 * 0.4
					- v78 * 0.48
					- v79 * 0.2
					+ v98 * 0.16 * sin(v95 * 3.28)
					+ v91 * 0.36
					+ (v103 - v102) * 0.23
				v69 = v76 * 0.17
					+ 0.065
					+ v77 * 0.38
					+ v78 * 0.57
					+ v79 * 0.44
					+ v98 * 0.09
					- v99 * 0.31
					+ v88 * 0.12
					- (v102 + v103) * 0.26
				v71 = v76 * 0.105 - v78 * 0.13 + v98 * 0.15 * sin(v95 * 3.28 - 0.6) + v91 * 0.15 + (v89 - v90) * 0.035
				v70 = v76 * 0.4
					+ v77 * 0.16
					- v78 * 0.24
					- v79 * 0.31
					- (1 - v7) * 0.14
					+ v98 * 0.095 * sin(v95 * 4.9)
					+ v99 * 0.42
				v74 = v94 * 0.16 - v99 * 0.11 + v92 * 0.052
				if v11 then
					local v104 = if p3 then 0 else total
					local v105 = if p3 then 0 else cue(v104 % 9, 0, 0.95, 7.8, 9) -- inferred equivalent call
					v71 = sin(v104 * 2.1) * 0.12 * v105
					v80 = sin(v104 * 1.45) * 0.17 * v105
					v68 = -0.09 + sin(v104 * 1.45) * 0.09 * v105
					v69 = 0.07 + 0.14 * (1 - v105) + sin(v104 * 4.2) * 0.055 * v105
					v74 = 0.08 * v105 * sin(v104 * 4.2)
					v94 = 0
					v77 = 0
				end
			elseif isTagShopBackdrop then
				local v95 = not p3 and lastPreviewTag and not LocalPlayer:GetAttribute("VBReduceTagAnim")
				local v96 = v22(v95 and math.sin(math.pi * math.clamp(total2 / 1.65, 0, 1)) or 0, p)
				local v97 = v23(v95 and math.sin(math.pi * math.clamp((total2 - 1.2) / 0.96, 0, 1)) ^ 2 or 0, p)
				v75 = v24(v95 and math.sin(math.pi * math.clamp((total2 - 0.18) / 1.68, 0, 1)) ^ 2 or 0, p)
				v68 = v41(-0.22 + 0.22 * v96 + (v8 - 1) * 0.38 * v97 + 0.09 * v96 * math.sin(total2 * 7), p)
				v69 = v42(-0.56 * v96 + 0.145 * v97 * (v8 == 1 and math.sin(total2 * 14) or 1), p)
				v71 = v43((v8 == 2 and -1 or 1) * (0.1 * v96 - 0.13 * v97), p)
				v74 = 0.11 * v97
			end
			local cframe3 = newCFrame(
					Vector3.new(0, -0.64, 0)
						+ newVector3(
							v66 * 0.115 + v71,
							v65 * 0.055 - 0.07 * v74 - v94 * 0.087,
							v66 * 0.025 + v77 * 0.09
						)
				)
				* angles(
					v65 * 0.04 + 0.17 * v74 + v94 * 0.073,
					v66 * 0.075 + v71 * 0.65 + v80,
					v65 * 0.047 + v71 * 0.64 + (v90 - v89) * 0.023
				)
				* newCFrame(Vector3.new(-0, 0.64, -0))
			if isShopBackdrop then
				for _, v95 in clones do
					v95.Transparency = 1 - v88
				end
				local v95 = newCFrame(newVector3(v91 * 0.082, -0.37 - v94 * 0.075, -0.1) * v88)
					* angles(0, v91 * 0.07 * v88, (v89 - v90) * 0.025 * v88)
				for k, v96 in cframes2 do
					k.CFrame = v95 * v96
				end

				for k, v96 in v49 do
					v96(v88, v95, k == 1 and v85 or v86 * 0.58)
				end
				cframe3 = v95
					* cframe3
					* newCFrame(Vector3.new(0, -0.64, 0))
					* angles(v88 * 0.12, v91 * 0.16 * v88, (v89 - v90) * 0.018 * v88)
					* newCFrame(Vector3.new(-0, 0.64, -0))
			end
			for k, v95 in cframes do
				k.CFrame = cframe3 * v95
			end
			local v95 = cframe3
				* newCFrame(v12)
				* angles(v69 + v74 + sin(v64 * 2 - 0.6) * 0.073 * v67, v68 + v66 * 0.055, -v71 * 0.95 - v65 * 0.064)
				* newCFrame(-v12)
			head.CFrame = v95 * cframe2
			for k, v96 in valuesByKey2 do
				k.CFrame = head.CFrame * v96
			end
			if isTagShopBackdrop then
				local lerped = (Vector3.new(-1.39, -0.94, 0.82)):Lerp(
					Vector3.new(-1.88, 1.9, 1.48),
					v44(v75 * (v8 == 2 and 0.53 or 1), p)
				)
				local lerped2 = (Vector3.new(1.48, -0.94, 0.52)):Lerp(
					Vector3.new(1.84, 1.85, 1.38),
					v45(v75 * (v8 == 2 and 1 or v8 == 1 and 0.81 or 0.33), p)
				)
				aimHands(cframe3, cframe3, lerped, lerped2, p)
			elseif isShopBackdrop and v11 then
				local v96 = if p3 then 0 else total
				local v97 = if p3 then 1 else cue(v96 % 9, 0, 0.95, 7.8, 9) -- inferred equivalent call
				local cframe4 = head.CFrame
				local v98 = cframe4 * newVector3(0, -head.Size.Y * 0.26, -head.Size.Z * 0.54)
				local pos = v98 + cframe3:VectorToWorldSpace(Vector3.new(-0.12, -0.44, 0.14)) * (1 - v97)
				local unit = cframe3:VectorToWorldSpace(newVector3(
					sin(v96 * 2.1) * 0.08 + 0.24,
					0.93,
					-0.18 - sin(v96 * 4.2) * 0.06
				)).Unit
				local vectorToWorldSpace = cframe3:VectorToWorldSpace(Vector3.new(-1, 0, 0.5))
				local unit2 = (vectorToWorldSpace - unit * unit:Dot(vectorToWorldSpace)).Unit
				local cframe5 = CFrame.fromMatrix(pos, unit, unit2, unit:Cross(unit2))
				stageCopies:PivotTo(cframe5 * v11.pivot)
				for _, key2 in v11.keys do
					local v100 = if p3 then 0 else v97 * math.clamp(sin(v96 * 9 + key2.phase) + 0.5, 0, 1)
					key2.part.CFrame = key2.pivot
						and cframe5
						* newCFrame(key2.pivot)
						* CFrame.fromAxisAngle(key2.axis, key2.angle * v100)
						* newCFrame(-key2.pivot)
						* key2.base
						or cframe5 * newCFrame(key2.dir * (0.035 * v100)) * key2.base
				end
				local function grip(p4, p5)
					local v100 = if p3 then 0 else 0.026 * v97 * sin(v96 * 9 + p5)
					return cframe3:PointToObjectSpace(cframe5 * (p4 + newVector3(0, v100, 0)))
				end

				aimHands( -- inferred equivalent call
					cframe3,
					cframe3,
					cframe3:PointToObjectSpace(
						cframe5 * (v11.right + newVector3(0, p3 and 0 or 0.026 * v97 * sin(v96 * 9 + 0), 0))
					),
					cframe3:PointToObjectSpace(
						cframe5 * (v11.left + newVector3(0, p3 and 0 or 0.026 * v97 * sin(v96 * 9 + 2), 0))
					),
					0
				)
			elseif isShopBackdrop then
				local vector3 = newVector3(
					v65 * 0.03 - v76 * 0.54 + v78 * 0.11 - v77 * 0.12 - v79 * 0.2,
					v65 * 0.055 + v76 * 0.18 + v78 * 0.24 + v79 * 0.22 - (1 - v7) * 0.28,
					v79 * 0.37 + v78 * 0.11
				)
				local v96 = cframe3
					* newCFrame(Vector3.new(0.58, -0.36, 1.32) + vector3)
					* angles(v78 * -0.19 - v77 * 0.12, v76 * 0.25 - v78 * 0.1, v70 + v65 * 0.035)
					* newCFrame(Vector3.new(-0.58, 0.36, -1.32))
				local cframe4 = v96:Lerp(cframe3, v88)
				local v97 = sin(v64 * 2) * 0.06 + v92 + v78 * 0.1 * sin(total * 12)
				local vector3_2 = newVector3(
					-0.78 - v97 * 0.25 + v78 * 0.09 * sin(total * 15) + v78 * 0.15 - v79 * 0.34,
					v97 + -0.46 - v78 * 0.38 - v79 * 1.03,
					1.88 - v79 * 1.07
				)
				local vector3_3 = newVector3(
					v93 + 1.62 + v76 * 0.73 + v76 * 0.045 * sin(total * 18) - v77 * 0.49 + v78 * 0.17,
					v93 * 0.41 + -0.21 + v76 * 0.32 - v77 * 0.2,
					v93 * 0.17 + 1.22 + v76 * 0.1 - v79 * 0.25
				)
				local lerped = vector3_2:Lerp(cframe4:PointToObjectSpace(v81), v88)
				local lerped2 = vector3_3:Lerp(cframe4:PointToObjectSpace(v82), v88)
				local v98, v99 = aimHands(cframe3, cframe4, lerped, lerped2, p)
				if stageCopies and v4 then
					local function stick(instance3, position, vector, key2)
						local unit = vector:Cross(Vector3.new(1, 0, 0)).Unit
						local cframe5 = CFrame.fromMatrix(position, vector, unit)
						instance3:PivotTo(cframe5 * newCFrame(0.45, 0, 0) * angles(0, 0, v5 and math.pi or 0))
						if preset then
							local v100 = valuesByKey[key2] or {}
							v100.pos = position + vector * 1.38
							v100.index = math.floor((total + (key2 == "Left" and 0.26 or 0)) / 0.52)
							if v87 < 0.22 or v87 > 8.13 then indices[key2] = v100.index end
							valuesByKey[key2] = v100
						end
						local child = clone:FindFirstChild(key2 .. "Hand")
						if child then
							local v100 = angles(-0.53 * vector.Y, 0.46 * vector.X, key2 == "Right" and -0.18 or 0.18)
								* angles(math.rad(-90), 0, 0)
							v46[key2] = (v46[key2] or v100):Lerp(v100, p3 and 1 or 1 - math.exp(-p * 31))
							child.CFrame = child.CFrame:Lerp(newCFrame(position) * v46[key2], v88)
						end
					end
					stick(stageCopies, v98, v83, "Right")
					stick(v4, v99, v84, "Left")
				elseif stageCopies then
					stageCopies:PivotTo(
						v96
							* newCFrame(Vector3.new(0.58, -0.36, 1.32))
							* angles(0, -0.18, 0.4)
							* angles(math.pi * v79, 0, 0)
					)
				end
			elseif instance2 then
				local v96 = cframe3
					* newCFrame(Vector3.new(0.58, -0.36, 1.32) + newVector3(v65 * 0.03, v65 * 0.045 + v70 * 0.47, 0))
					* angles(0, v66 * 0.04, v70 + v65 * 0.048)
					* newCFrame(Vector3.new(-0.58, 0.36, -1.32))
				instance2:PivotTo(v96 * pivot)
				local v97 = sin(v64 * 2) * 0.115 + v73
				v13(cframe3, v96, newVector3(-0.78 - 0.16 * v97, -0.46 + v97, 1.88))
				local v98 = v66 * 0.105 + v72
				v14(cframe3, v96, newVector3(1.62 + v98, -0.21 + v98 * 0.41, 1.22 + v98 * 0.17))
			end
		end
	end

	local function standUp(clone2)
		local humanoidRootPart = clone2:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then return end
		local v12 = {}

		local v13 = {
			LeftShoulder = CFrame.Angles(0, 0, -0.13),
			RightShoulder = CFrame.Angles(0, 0, 0.13),
			LeftElbow = CFrame.Angles(0.22, 0, 0),
			RightElbow = CFrame.Angles(0.22, 0, 0),
		}
		local function link(key2, key3, cframe)
			v12[key2] = v12[key2] or {}
			v12[key3] = v12[key3] or {}
			table.insert(v12[key2], { key3, cframe })
			table.insert(v12[key3], { key2, cframe:Inverse() })
		end
		for _, descendant in clone2:GetDescendants() do
			if descendant:IsA("JointInstance") and descendant.Part0 and descendant.Part1 then
				link(
					descendant.Part0,
					descendant.Part1,
					descendant.C0 * (v13[descendant.Name] or CFrame.identity) * descendant.C1:Inverse()
				)
			elseif descendant:IsA("WeldConstraint") and descendant.Part0 and descendant.Part1 then
				link(descendant.Part0, descendant.Part1, descendant.Part0.CFrame:ToObjectSpace(descendant.Part1.CFrame))
			elseif
				(descendant:IsA("AnimationConstraint") or descendant:IsA("RigidConstraint"))
				and descendant.Attachment0
				and descendant.Attachment1
			then
				local parent = descendant.Attachment0.Parent
				local parent2 = descendant.Attachment1.Parent
				if parent and parent2 and parent:IsA("BasePart") and parent2:IsA("BasePart") then
					link(
						parent,
						parent2,
						descendant.Attachment0.CFrame
							* (v13[descendant.Name] or CFrame.identity)
							* descendant.Attachment1.CFrame:Inverse()
					)
				end
			end
		end
		local set = { [humanoidRootPart] = true }
		local v14 = { humanoidRootPart }
		while #v14 > 0 do
			local v15 = table.remove(v14, 1)
			for _, v16 in v12[v15] or {} do
				local v17 = v16[1]
				if not set[v17] and v17:IsDescendantOf(clone2) then
					set[v17] = true
					v17.CFrame = v15.CFrame * v16[2]
					table.insert(v14, v17)
				end
			end
		end
	end
	local function mount()
		local character = LocalPlayer.Character
		if not (character and character:FindFirstChild("HumanoidRootPart")) then return end
		local archivable = character.Archivable
		character.Archivable = true
		clone = character:Clone()
		character.Archivable = archivable
		if not clone then return end
		standUp(clone)
		for _, descendant in clone:GetDescendants() do
			if
				descendant.Name == "VB_SaxModel"
				or descendant:IsA("Accessory") and descendant.Name:lower():find("saber", 1, true)
				or descendant:IsA("LuaSourceContainer")
				or descendant:IsA("Tool")
				or descendant:IsA("Sound")
				or descendant:IsA("AudioPlayer")
				or descendant:IsA("BillboardGui")
				or descendant:IsA("ParticleEmitter")
				or descendant:IsA("Trail")
				or descendant:IsA("Beam")
			then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.LocalTransparencyModifier = 0
			end
		end
		clone:PivotTo(CFrame.new(0, -0.12, 0) * CFrame.Angles(0, 3.411592653589793, 0))
		clone.Parent = worldModel
		if isShopBackdrop or isTagShopBackdrop then
			v2 = setupPose(nil)
		elseif not key then
			local VB_SkinModels = ReplicatedStorage:FindFirstChild("VB_SkinModels")
			local greedson_Custom = VB_SkinModels
				and VB_SkinModels:FindFirstChild("Guitar")
				and VB_SkinModels.Guitar:FindFirstChild("Greedson_Custom")
			if greedson_Custom then
				local clone2 = greedson_Custom:Clone()
				for _, descendant in clone2:GetDescendants() do
					if descendant:IsA("LuaSourceContainer") then
						descendant:Destroy()
					elseif descendant:IsA("BasePart") then
						descendant.Anchored = true
					end
				end
				clone2:ScaleTo(clone2:GetScale() * 5.1 / clone2:GetExtentsSize().Z)
				local boundingBox = clone2:GetBoundingBox()
				clone2:PivotTo(
					CFrame.new(0.58, -0.36, 1.32)
						* CFrame.Angles(0, -0.18, -1.17)
						* CFrame.Angles(math.rad(90), math.pi, 0)
						* boundingBox:ToObjectSpace(clone2:GetPivot())
				)
				clone2.Parent = clone
				v2 = setupPose(clone2)
			else
				v2 = setupPose(nil)
			end
		end
	end
	local function stop()
		clearFx() -- inferred equivalent call
		v2 = nil
		lastValue = nil
		v3 = 0
		table.clear(clones)
		v = 0
		v6 = nil
		stageCopies = nil
		v4 = nil
		transparenciesByDescendant = nil
		v7 = 0
		total = 0
		lastPreviewTag = nil
		total2 = 10
		if preRenderConnection then
			preRenderConnection:Disconnect()
			preRenderConnection = nil
		end
		if clone then
			clone:Destroy()
			clone = nil
		end
	end
	local function start()
		stop()
		if key == "gold" or key == "teal" then return end
		if not flag and key then
			scenery()
			flag = true
		end
		mount()
		local total3 = 0
		local total4 = 0
		local function render(p)
			total3 += p
			if not clone and total3 < 8 then mount() end
			local absoluteSize = frame.AbsoluteSize
			local v12 = VBTourArt.reduced() or isTagShopBackdrop and LocalPlayer:GetAttribute("VBReduceTagAnim") == true
			if v2 then v2(p, total3, v12) end
			local v13 = not v12
				and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
				and math.clamp(UserInputService:GetMouseLocation().X / math.max(1, absoluteSize.X) - 0.5, -0.5, 0.5)
				or 0
			total4 += (v13 - total4) * (1 - (math.exp)(-p * 7))
			if isShopBackdrop then
				viewportFrame.Ambient = fromRGB(94, 91, 88):Lerp(fromRGB(149, 144, 136), v)
			end
			local z = (
					isShopBackdrop and math.max(17.6, 28 * absoluteSize.Y / math.max(absoluteSize.X, 1))
					or (if key then 16.4 else 14.8)
				)
				+ (if v12 then 0 else math.exp(-total3 * 5) * 2.8)
			local v14 = (isShopBackdrop and 0.222 or key and 0.235 or 0.17)
				* z
				* 0.611
				* absoluteSize.X
				/ math.max(1, absoluteSize.Y)
			currentCamera.CFrame = CFrame.Angles(
					v * -0.13,
					(v12 and 0 or total4 * 0.14 + math.sin(total3 * 0.76) * 0.035) - v * 0.4,
					0
				)
				* CFrame.new(-v14 - v * 0.33, isTagShopBackdrop and 0.49 or 0.05 - v * 0.22, z)
			if isShopBackdrop then drawFx(p, v12) end
			if isTagShopBackdrop and clone then
				local stageNametag = instance:FindFirstChild("StageNametag")
				local head = clone:FindFirstChild("Head")
				if stageNametag and head then
					local pointToObjectSpace = currentCamera.CFrame:PointToObjectSpace(
						head.Position + Vector3.new(0, 1.64, 0)
					)
					local v15 = absoluteSize.Y / (math.max(0.01, -pointToObjectSpace.Z) * 0.611)
					local offset = viewportFrame.AbsolutePosition - instance.AbsolutePosition
					stageNametag.Position = fromOffset(
						offset.X + absoluteSize.X * 0.5 + pointToObjectSpace.X * v15,
						math.max(20, offset.Y + absoluteSize.Y * 0.5 - pointToObjectSpace.Y * v15)
					)
				end
			end
		end
		render(0)
		if isShopBackdrop or isTagShopBackdrop or not (VBTourArt.reduced() and clone) then
			preRenderConnection = RunService.PreRender:Connect(function(dt)
				if not isShopBackdrop and not isTagShopBackdrop and VBTourArt.reduced() and clone then
					render(0)
					preRenderConnection:Disconnect()
					preRenderConnection = nil
					return
				end
				render(dt)
			end)
		end
	end
	instance.Destroying:Connect(stop)
	return start, stop, viewportFrame, frame, react
end
return VBTourArt