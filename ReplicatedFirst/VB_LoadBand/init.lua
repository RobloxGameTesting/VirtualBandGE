local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local v = {
	AT = Vector3.new(0, 7000, 0),
	VOLUME = 0.55,
	MIX = {
		drums = 0.62,
		lead = 0.8,
		rhythm = 0.45,
		bass = 0.62,
		keys = 0.55,
		clean = 0.4,
	},
	CAST_WAIT = 7,
	SCENE_WAIT = 12,
	FIRST_SOUNDS = 9,
	SOUND_WAIT = 8,
	LATE = 0.25,
	VOICES = 6,
	TIP_SECONDS = 9,
	SOLO_CUT = 6.5,
}

local v2 = {
	wide = { Vector3.new(0, 7.4, 14.2), Vector3.new(0, 2.5, -1.6), 52 },
	keys = { Vector3.new(-8.6, 6.4, 8.4), Vector3.new(-7.6, 2.9, 0.2), 46 },
	left = { Vector3.new(2.6, 5.6, 12.4), Vector3.new(-4.6, 2.7, 0.4), 44 },
	right = { Vector3.new(-2.6, 5.6, 12.4), Vector3.new(5, 2.7, 0.4), 44 },
	drums = { Vector3.new(0.6, 7.6, 1), Vector3.new(0.2, 3.9, -6), 46 },
	player = { Vector3.new(-0.9, 5, 10.6), Vector3.new(-3, 2.8, 2.6), 42 },
	solo = {
		list = {
			{ Vector3.new(-0.6, 4.4, 9.6), Vector3.new(-2.9, 2.9, 3), 40 },
			{ Vector3.new(0.4, 4.2, 6.4), Vector3.new(-2.6, 2.9, 3), 44 },
			{ Vector3.new(-3.4, 2.4, 9.4), Vector3.new(-2.8, 3.2, 2.6), 44 },
			{ Vector3.new(1.6, 5.6, 12), Vector3.new(-2.2, 2.8, 0.6), 44 },
		},
	},
}
local v3 = {
	"Open TRAVEL to jump to any stage, the Drum House, the Piano Hall or a practice room.",
	"Practice rooms sit in Rehearsal Alley. Use the prompts at a door to claim the room and lock it.",
	"Drums: hold Shift for an accent and Ctrl for a ghost note.",
	"Drums on a phone: the middle of a pad is loud, its edge is soft.",
	"Piano: SPACE is the sustain pedal, LEFT and RIGHT transpose.",
	"Zoom all the way in while you play to see through your character's eyes.",
	"MENU > Metronome keeps time for you alone, or for everybody in the band.",
	"MENU > Sheets has songs other players recorded. You can record your own.",
	"Quests change every day and pay Greed Coins. Playing any instrument counts.",
	"Jam near another musician: there is a daily quest for playing together.",
	"Greed Music, the shop, sells skins, pedals and name tags.",
	"Walk onto your pedalboard, or click a pedal, to switch it.",
}

local fromHex = Color3.fromHex
local color = fromHex("14110F")
local color2 = fromHex("161210")
local color3 = fromHex("2B2420")
local color4 = fromHex("3A312B")
local color5 = fromHex("4A4038")
local color6 = fromHex("F4EDE2")
local color7 = fromHex("B9AB9A")
local color8 = fromHex("E0A340")
local color9 = fromHex("1A1208")

local rbxassetfontsfamiliesOswaldjson = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local rbxassetfontsfamiliesBuilderSansjson = Font.new(
	"rbxasset://fonts/families/BuilderSans.json",
	Enum.FontWeight.Medium
)
local rbxassetfontsfamiliesBuilderSansjson2 = Font.new(
	"rbxasset://fonts/families/BuilderSans.json",
	Enum.FontWeight.Bold
)
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale
local newVector2 = Vector2.new

local function reduced() -- 6 equivalent calls inferred from this helper
	return GuiService.ReducedMotionEnabled
		or ReplicatedStorage:GetAttribute("VB_UIReducedMotion") == true
		or LocalPlayer:GetAttribute("VB_UIReducedMotion") == true
end
local function layoutTest() -- 2 equivalent calls inferred from this helper
	local match, v4, v5 = tostring(ReplicatedStorage:GetAttribute("VB_LayoutTest") or ""):match("^(%d+),(%d+),?(%a*)")
	if match then return newVector2(tonumber(match), tonumber(v4)), v5 == "touch" end
	return nil, UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end
local function add(className, parent, p)
	local instance = Instance.new(className)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
		if not p.BackgroundColor3 then instance.BackgroundTransparency = 1 end
	end
	for k, v4 in pairs(p) do
		instance[k] = v4
	end
	instance.Parent = parent
	return instance
end
local function text(parent, text2, fontFace, textSize, textColor, items)
	local result = add("TextLabel", parent, {
		Text = text2,
		FontFace = fontFace,
		TextSize = textSize,
		TextColor3 = textColor,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	for k, item in pairs(items) do
		result[k] = item
	end
	return result
end
local function round(parent, offset) -- 4 equivalent calls inferred from this helper
	return add("UICorner", parent, { CornerRadius = UDim.new(0, offset) })
end
local function go(instance, p, goal, back) -- 19 equivalent calls inferred from this helper
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(reduced() and 0 or p, back or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), -- inferred equivalent call
		goal
	)
	tween:Play()
	return tween
end

local function buildScreen(own)
	local back = add("ScreenGui", nil, {
		Name = "VB_Loading",
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		DisplayOrder = 1000,
	})
	local front = add("ScreenGui", nil, {
		Name = "VB_LoadingFront",
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
		DisplayOrder = 1001,
	})
	for _, v4 in ipairs({ back, front }) do
		v4:SetAttribute("VB_OwnStyle", true)
		own(v4)
	end
	local screen = { back = back, front = front }

	screen.wall = add("TextButton", back, {
		Name = "Wall",
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		Size = fromScale(1, 1),
	})
	screen.cover = add("Frame", back, { Name = "Cover", Size = fromScale(1, 1), BackgroundColor3 = color, ZIndex = 2 })
	screen.photo = add("ImageLabel", screen.cover, {
		Name = "Photo",
		Size = fromScale(1, 1),
		Image = "rbxassetid://77338311301986",
		ImageColor3 = Color3.new(0.36, 0.34, 0.32),
		ScaleType = Enum.ScaleType.Crop,
	})

	local parent = add("Frame", back, {
		Name = "Shade",
		AnchorPoint = newVector2(0, 1),
		Position = fromScale(0, 1),
		Size = fromScale(1, 0.5),
		BackgroundColor3 = color,
		ZIndex = 3,
	})
	add("UIGradient", parent, {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.55, 0.5),
			NumberSequenceKeypoint.new(1, 0.08),
		}),
	})
	local parent2 = add("Frame", back, {
		Name = "ShadeTop",
		Size = fromScale(1, 0.24),
		BackgroundColor3 = color,
		ZIndex = 3,
	})
	add("UIGradient", parent2, { Rotation = 90, Transparency = NumberSequence.new(0.2, 1) })

	local root = add("Frame", front, {
		Name = "Root",
		AnchorPoint = newVector2(0.5, 0.5),
		Position = fromScale(0.5, 0.5),
		Size = fromScale(1, 1),
	})
	local v4 = add("UIPadding", root, {})

	local v5 = text(root, "VIRTUAL BAND", rbxassetfontsfamiliesOswaldjson, 40, color6, {
		Name = "Title",
		Size = UDim2.new(0.6, 0, 0, 46),
	})
	local v6 = text(root, "Greed's Edition", rbxassetfontsfamiliesBuilderSansjson2, 18, color8, {
		Name = "Edition",
		Position = fromOffset(1, 46),
		Size = UDim2.new(0.6, 0, 0, 22),
	})
	local v7 = text(root, "", rbxassetfontsfamiliesBuilderSansjson2, 18, color6, {
		Name = "Song",
		AnchorPoint = newVector2(1, 0),
		Position = fromScale(1, 0),
		Size = UDim2.new(0.5, 0, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTransparency = 1,
	})
	local v8 = text(root, "", rbxassetfontsfamiliesBuilderSansjson, 16, color7, {
		Name = "Composer",
		AnchorPoint = newVector2(1, 0),
		Position = UDim2.new(1, 0, 0, 24),
		Size = UDim2.new(0.5, 0, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTransparency = 1,
	})

	local parent3 = add("Frame", root, {
		Name = "Foot",
		AnchorPoint = newVector2(0.5, 1),
		Position = fromScale(0.5, 1),
		Size = fromOffset(640, 150),
	})

	local v9 = add("Frame", parent3, {
		Name = "TipNote",
		AnchorPoint = newVector2(0.5, 0),
		Position = fromScale(0.5, 0),
		Size = fromOffset(520, 74),
		BackgroundColor3 = color6,
		Rotation = -1.2,
	})
	round(v9, 3) -- inferred equivalent call

	add("UIGradient", v9, {
		Rotation = 80,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.88, 0.85, 0.8)),
	})
	for _, xScale in ipairs({ 0, 1 }) do
		add("Frame", v9, {
			Name = "Tape",
			AnchorPoint = newVector2(0.5, 0.5),
			Position = UDim2.new(xScale, xScale == 0 and 16 or -16, 0, 1),
			Size = fromOffset(54, 15),
			BackgroundColor3 = color8,
			BackgroundTransparency = 0.3,
			Rotation = if xScale == 0 then -24 else 21,
			ZIndex = 2,
		})
	end
	local v10 = text(v9, "TIP", rbxassetfontsfamiliesOswaldjson, 22, fromHex("A3570F"), {
		Name = "Head",
		Position = fromOffset(20, 0),
		Size = UDim2.new(0, 34, 1, 0),
	})
	local v11 = text(v9, "", rbxassetfontsfamiliesBuilderSansjson, 18, color9, {
		Name = "Tip",
		Position = fromOffset(66, 0),
		Size = UDim2.new(1, -84, 1, 0),
		TextWrapped = true,
	})

	local parent4 = add("Frame", parent3, {
		Name = "Row",
		AnchorPoint = newVector2(0, 1),
		Position = fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 48),
	})
	local parent5 = add("Frame", parent4, {
		Name = "Level",
		Position = fromOffset(0, 2),
		Size = fromOffset(24, 20),
	})
	local v12 = {}
	for i = 1, 4 do
		v12[i] = add("Frame", parent5, {
			AnchorPoint = newVector2(0, 1),
			Position = UDim2.new(0, (i - 1) * 6, 1, 0),
			Size = UDim2.new(0, 4, 0.25, 0),
			BackgroundColor3 = color8,
		})
	end
	local v13 = text(parent4, "Tuning up", rbxassetfontsfamiliesBuilderSansjson2, 18, color6, {
		Name = "LoadingStatus",
		Position = fromOffset(34, 0),
		Size = UDim2.new(1, -290, 0, 24),
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local v14 = text(parent4, "", rbxassetfontsfamiliesBuilderSansjson, 16, color7, {
		Name = "Count",
		AnchorPoint = newVector2(1, 0),
		Position = UDim2.new(1, -144, 0, 0),
		Size = fromOffset(130, 24),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local parent6 = add("CanvasGroup", parent4, {
		Name = "ProgressTrack",
		AnchorPoint = newVector2(0, 1),
		Position = fromScale(0, 1),
		Size = UDim2.new(1, -144, 0, 14),
		BackgroundColor3 = color2,
	})
	round(parent6, 4) -- inferred equivalent call

	local v15 = add("Frame", parent6, { Name = "ProgressFill", Size = fromScale(0, 1), BackgroundColor3 = color8 })
	local v16 = 0
	for i = 1, 12 do
		local v17 = (1 - 2 ^ (-i / 12)) * 2
		if i < 12 then
			add("Frame", parent6, {
				Position = UDim2.new(v17, -1, 0, 0),
				Size = UDim2.new(0, 2, 1, 0),
				BackgroundColor3 = color5,
				ZIndex = 2,
			})
		end
		if i == 3 or i == 5 or i == 7 or i == 9 then
			round( -- inferred equivalent call
				add("Frame", parent6, {
					AnchorPoint = newVector2(0.5, 0.5),
					Position = fromScale((v17 + v16) / 2, 0.5),
					Size = fromOffset(6, 6),
					BackgroundColor3 = color6,
					BackgroundTransparency = 0.25,
					ZIndex = 2,
				}),
				3
			)
		end

		v16 = v17
	end
	local v17 = add("TextButton", parent4, {
		Name = "Skip",
		Text = "Skip",
		FontFace = rbxassetfontsfamiliesBuilderSansjson2,
		TextSize = 18,
		TextColor3 = color6,
		AutoButtonColor = false,
		AnchorPoint = newVector2(1, 1),
		Position = fromScale(1, 1),
		Size = fromOffset(128, 48),
		BackgroundColor3 = color3,
		Visible = false,
	})
	v17:SetAttribute("AccessibleName", "Skip loading")
	round(v17, 9) -- inferred equivalent call

	add("UIStroke", v17, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = color5 })
	local v18 = add("UIScale", v17, {})
	local function paint(p) -- 3 equivalent calls inferred from this helper
		v17.BackgroundColor3 = screen.main and (p and color8:Lerp(color6, 0.25) or color8) or p and color4 or color3
	end
	own(v17.MouseEnter:Connect(function()
		paint(true) -- inferred equivalent call
	end))
	own(v17.MouseLeave:Connect(function()
		paint(false) -- inferred equivalent call
		go(v18, 0.12, { Scale = 1 }) -- inferred equivalent call
	end))
	own(v17.MouseButton1Down:Connect(function()
		go(v18, 0.06, { Scale = 0.94 }) -- inferred equivalent call
	end))
	own(v17.MouseButton1Up:Connect(function()
		go(v18, 0.12, { Scale = 1 }) -- inferred equivalent call
	end))

	local function fit()
		local v19 = layoutTest() -- inferred equivalent call
		local v20 = v19 or front.AbsoluteSize
		if v20.X < 1 then return end
		root.Size = v19 and fromOffset(v19.X, v19.Y) or fromScale(1, 1)
		local v21 = v20.Y < 520 or v20.X < 700
		local v22 = if v21 then 20 else 40
		local udim = UDim.new(0, v22)
		local udim2 = UDim.new(0, v22)
		local udim3 = UDim.new(0, if v21 then 48 else 58)
		local udim4 = UDim.new(0, if v21 then 14 else 34)
		v4.PaddingLeft = udim
		v4.PaddingRight = udim2
		v4.PaddingTop = udim3
		v4.PaddingBottom = udim4
		local v23 = math.min(v20.X - v22 * 2, if v21 then 560 else 680)
		local v24 = if v21 then 58 else 74
		parent3.Size = fromOffset(v23, v24 + 48 + (v21 and 10 or 18))
		v9.Size = fromOffset(math.min(v23 - 12, v21 and 500 or 560), v24)
		local textSize = if v21 then 16 else 18
		local textSize2 = if v21 then 20 else 22
		v11.TextSize = textSize
		v10.TextSize = textSize2
		local textSize3 = if v21 then 26 else 44
		local udim5 = UDim2.new(0.6, 0, 0, textSize3 * 1.1)
		v5.TextSize = textSize3
		v5.Size = udim5
		local textSize4 = if v21 then 14 else 18
		local udim6 = fromOffset(1, textSize3 * 1.1)
		v6.TextSize = textSize4
		v6.Position = udim6
		local textSize5 = if v21 then 16 else 18
		local textSize6 = if v21 then 14 else 16
		v7.TextSize = textSize5
		v8.TextSize = textSize6
		v14.Visible = v23 > 420
		v13.Size = UDim2.new(1, v23 > 420 and -290 or -180, 0, 24)
	end
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	back.Parent = playerGui
	front.Parent = playerGui
	fit()
	own(front:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	own(ReplicatedStorage:GetAttributeChangedSignal("VB_LayoutTest"):Connect(fit))

	local entries = {}
	local v19 = 0
	for max in ipairs(v3) do
		table.insert(entries, math.random(1, max), max)
	end
	function screen.nextTip()
		v19 = v19 % #entries + 1
		local text2 = v3[entries[v19]]
		if reduced() or v11.Text == "" then -- inferred equivalent call
			v11.Text = text2
		else
			go(v9, 0.12, { Rotation = 1.4 }) -- inferred equivalent call
			go(v11, 0.12, { TextTransparency = 1 }) -- inferred equivalent call
			task.delay(0.13, function()
				v11.Text = text2
				go(v9, 0.4, { Rotation = -1.2 }, Enum.EasingStyle.Back) -- inferred equivalent call
				go(v11, 0.2, { TextTransparency = 0 }) -- inferred equivalent call
			end)
		end
	end

	screen.nextTip()
	function screen.bar(xScale)
		go(v15, 0.3, { Size = fromScale(xScale, 1) }) -- inferred equivalent call
	end
	function screen.line(text2, text3)
		if text2 then v13.Text = text2 end
		if text3 then v14.Text = text3 end
	end
	function screen.levels(p, p2)
		for i, v20 in ipairs(v12) do
			v20.Size = UDim2.new(
				0,
				4,
				p
					and math.clamp(
						0.2 + p * (math.abs(math.cos(math.pi * p2 * (i % 2 == 0 and 1 or 2) + i)) * 0.45 + 0.35),
						0.15,
						1
					)
					or math.sin(p2 * 3 + i) * 0.25 + 0.3,
				0
			)
		end
	end

	local v20 = {}
	function screen.people(items)
		for _, item in pairs(items) do
			v20[item.Head] = text(
				back,
				item:GetAttribute("Who") or "",
				rbxassetfontsfamiliesBuilderSansjson2,
				16,
				color6,
				{
					Name = "Who",
					AnchorPoint = newVector2(0.5, 1),
					Size = fromOffset(180, 22),
					TextXAlignment = Enum.TextXAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextStrokeColor3 = color,
					TextStrokeTransparency = 0.35,
					Visible = false,
				}
			)
		end
	end
	function screen.place(cframe, p)
		local absoluteSize = back.AbsoluteSize
		local v21 = absoluteSize.Y / 2 / math.tan(math.rad(p / 2))
		for k, v22 in pairs(v20) do
			local pointToObjectSpace = cframe:PointToObjectSpace(k.Position + Vector3.new(0, 1.4, 0))
			local v23 = absoluteSize.X / 2 - pointToObjectSpace.X / pointToObjectSpace.Z * v21
			local v24 = absoluteSize.Y / 2 + pointToObjectSpace.Y / pointToObjectSpace.Z * v21
			v22.Visible = pointToObjectSpace.Z < -1
				and v23 > 0
				and v23 < absoluteSize.X
				and v24 > 24
				and v24 < absoluteSize.Y * 0.7
			v22.Position = fromOffset(v23, v24)
		end
	end
	function screen.playing(data)
		v7.Text, v8.Text = data.title, data.composer .. ", " .. data.year
		go(v7, 0.8, { TextTransparency = 0 }) -- inferred equivalent call
		go(v8, 0.8, { TextTransparency = 0 }) -- inferred equivalent call
	end
	function screen.button(p, main)
		screen.main = main
		v17.Visible = true
		v17.Text = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and p .. "  (A)" or p
		v17.TextColor3 = main and color9 or color6
		paint(false) -- inferred equivalent call

		if main and not reduced() then -- inferred equivalent call
			v18.Scale = 1.08
			go(v18, 0.5, { Scale = 1 }, Enum.EasingStyle.Back) -- inferred equivalent call
		end
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = v17
		end
	end
	screen.skip = v17
	screen.root = root
	return screen
end

local function buildSound(VB_LoadSong, p, own)
	local group = add("SoundGroup", SoundService, { Name = "VB_LoadBand", Volume = v.VOLUME })
	own(group)
	add("CompressorSoundEffect", group, {
		Threshold = -9.5,
		Ratio = 40,
		Attack = 0.01,
		Release = 0.1,
		GainMakeup = 0,
		Priority = 1,
	})
	local parent = add("SoundGroup", group, { Name = "Room", Volume = 1 })
	add("ReverbSoundEffect", parent, { DecayTime = 1.3, WetLevel = -15, DryLevel = 0, Density = 1, Diffusion = 1 })
	local parent2 = add("Folder", group, { Name = "Notes" })
	local v4 = {}
	local v5 = {}
	local function sample(key, p2, first)
		local v6 = v4[key]
		if not v6 then
			v6 = {
				add("Sound", parent2, {
					SoundId = "rbxassetid://" .. string.format("%d", key),
					SoundGroup = p2 and parent or group,
					Volume = 0,
				}),
				first = first,
			}
			v4[key] = v6
			v5[#v5 + 1] = v6
		end
		v6.first = math.min(v6.first, first)
		return v6
	end
	local v6 = {}
	local function near(items, key)
		local v7 = v6[items] or {}
		v6[items] = v7
		if not v7[key] then
			local v8
			for k in pairs(items) do
				if type(k) == "number" and (not v8 or math.abs(k - key) < math.abs(v8 - key)) then
					v8 = k
				end
			end
			v7[key] = v8
		end
		return v7[key]
	end

	local entries = {}
	local sounds = VB_LoadSong.sounds
	local mix = v.MIX
	if p.drums then
		for _, drum in ipairs(VB_LoadSong.drums) do
			local drum2 = sounds.drums[drum[2]]
			entries[#entries + 1] = {
				drum[1],
				sample(drum2[1], false, drum[1]),
				1,
				mix.drums * drum2[2] * math.min(1.4, (drum[3] / 90) ^ 1.5),
				drum2[3],
				0.15,
				drum[2]:find("HiHat") and "hat" or nil,
			}
		end
	end
	for _, v7 in ipairs({
		"lead",
		"rhythm",
		"bass",
	}) do
		if p[v7] then
			for _, v8 in ipairs(VB_LoadSong[v7]) do
				local sound = sounds[v8[4]]
				local v9 = (v8[4] == "clean" and mix.clean or mix[v7]) * sound.gain * (v8[3] / 90) / math.sqrt(#v8[5])
				for _, v10 in ipairs(v8[5]) do
					local v11 = near(sound, v10[3])
					entries[#entries + 1] = {
						v8[1],
						sample(sound[v11], v7 ~= "bass", v8[1]),
						2 ^ ((v10[3] - v11) / 12),
						v9,
						v8[2],
						0.07,
						nil,
						v8[6] or 0,
						if v7 == "lead" and #v8[5] == 1 and v8[2] > 0.4 then 0.22 else 0,
					}
				end
			end
		end
	end
	if p.keys then
		local keys = sounds.keys
		for _, key in ipairs(VB_LoadSong.keys) do
			local clamped = math.clamp(key[3] / 127, 0.05, 1)
			local v7 = 1
			local v8 = 9
			for i, layer in ipairs(keys.layers) do
				if math.abs(layer - clamped) < v8 then
					v7 = i
					v8 = math.abs(layer - clamped)
				end
			end
			local v9 = mix.keys * keys.gain * math.min(1.5, (clamped / keys.layers[v7]) ^ 1.7) / math.sqrt(#key[5])
			for _, v10 in ipairs(key[5]) do
				local v11 = near(keys, v10)
				entries[#entries + 1] = {
					key[1],
					sample(keys[v11][v7], true, key[1]),
					2 ^ ((v10 - v11) / 12),
					v9 * (keys.noteGain[v11] or 1),
					key[2],
					0.35,
				}
			end
		end
	end
	table.sort(entries, function(a, b): boolean return a[1] < b[1] end)
	table.sort(v5, function(a, b): boolean return a.first < b.first end)
	local sound = { group = group, played = 0, late = 0, missing = 0, count = #entries, samples = #v5 }
	local v7 = {}
	local index = 1
	function sound.load(p2)
		local v8 = {}
		for _, v9 in ipairs(v5) do
			if v9.first <= p2 and not v9.asked then
				v9.asked = true
				v8[#v8 + 1] = v9[1]
			end
		end
		if #v8 > 0 then pcall(ContentProvider.PreloadAsync, ContentProvider, v8) end
	end
	local function voice(list)
		for _, item in ipairs(list) do
			if not item.IsPlaying then return item end
		end
		if #list < v.VOICES then
			local clone = list[1]:Clone()
			clone.Volume = 0
			clone.Parent = parent2
			list[#list + 1] = clone
			return clone
		else
			local v8 = table.remove(list, 1)
			list[#list + 1] = v8
			return v8
		end
	end
	function sound.step(dt)
		for k, v8 in pairs(v7) do
			local v9 = dt - v8[1]
			if v8[6] then
				local v10 = dt - v8[5]
				local clamped = math.clamp(v10 / 0.2, 0, 1)
				k.PlaybackSpeed = v8[6]
					* 2 ^ ((v8[7] * (clamped * clamped * (3 - clamped * 2) - 1) + v8[8] * math.clamp((v10 - 0.25) / 0.3, 0, 1) * math.sin(v10 * 34)) / 12)
			end
			if v9 > 0 then
				if v8[2] <= v9 then
					k:Stop()
					v7[k] = nil
				else
					k.Volume = v8[3] * (1 - v9 / v8[2])
				end
			end
		end
		while entries[index] and entries[index][1] <= dt do
			local v8 = entries[index]
			index += 1
			if dt - v8[1] > v.LATE then
				sound.late += 1
			elseif not v8[2][1].IsLoaded then
				sound.missing += 1
			else
				if v8[7] then
					for _, v9 in pairs(v7) do
						if v9[4] == v8[7] and dt < v9[1] then
							v9[1] = dt
							v9[2] = 0.05
						end
					end
				end
				local v9 = voice(v8[2])
				local v10 = (v8[8] or 0) ~= 0 or (v8[9] or 0) ~= 0
				v9.PlaybackSpeed, v9.Volume = v8[3] * 2 ^ (-(v8[8] or 0) / 12), v8[4]
				v9.TimePosition = 0
				v9:Play()
				v7[v9] = { v8[1] + v8[5], v8[6], v8[4], v8[7], v8[1], v10 and v8[3] or nil, v8[8] or 0, v8[9] or 0 }
				sound.played += 1
			end
		end
	end
	function sound.fade(duration)
		TweenService:Create(group, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Volume = 0,
		})
			:Play()
	end
	return sound
end

local function hold(Lighting2, propertyName, data, list)
	local v4 = Lighting2[propertyName]
	local function same(value): boolean
		if typeof(value) == "Color3" then
			return math.abs(value.R - data.R) + math.abs(value.G - data.G) + math.abs(value.B - data.B) < 0.01
		end
		return value == data or type(value) == "number" and math.abs(value - data) < 0.001
	end
	Lighting2[propertyName] = data
	local connection = Lighting2:GetPropertyChangedSignal(propertyName):Connect(function()
		if not same(Lighting2[propertyName]) then
			v4 = Lighting2[propertyName]
			Lighting2[propertyName] = data
		end
	end)
	list[#list + 1] = function()
		connection:Disconnect()
		Lighting2[propertyName] = v4
	end
end
local v4 = {
	Enum.PlayerActions.CharacterForward,
	Enum.PlayerActions.CharacterBackward,
	Enum.PlayerActions.CharacterLeft,
	Enum.PlayerActions.CharacterRight,
	Enum.PlayerActions.CharacterJump,
	Enum.KeyCode.Thumbstick1,
}
local v5 = { VirtualBand = true, VB_DrumsGui = true, VB_PianoUI = true, VB_SaxUI = true, VB_LoopHud = true }
local function enterRoom(list)
	hold(Lighting, "Brightness", 0, list)
	hold(Lighting, "Ambient", Color3.fromRGB(58, 46, 40), list)
	hold(Lighting, "OutdoorAmbient", Color3.fromRGB(58, 46, 40), list)
	hold(Lighting, "ExposureCompensation", 0.1, list)
	local v6 = table.pack(SoundService:GetListener())
	SoundService:SetListener(Enum.ListenerType.CFrame, CFrame.new(v.AT))
	list[#list + 1] = function() SoundService:SetListener(table.unpack(v6, 1, v6.n)) end

	local playerGui = LocalPlayer.PlayerGui
	local screenGuiSet = {}
	local connections = {}
	local function watch(screenGui)
		if not screenGui:IsA("ScreenGui") or screenGui.Name:find("^VB_Loading") then return end
		local function off() -- 1 equivalent call inferred from this helper
			if screenGui.Enabled then
				screenGuiSet[screenGui] = true
				screenGui.Enabled = false
			end
		end

		off() -- inferred equivalent call
		connections[#connections + 1] = screenGui:GetPropertyChangedSignal("Enabled"):Connect(off)
	end
	for _, child in ipairs(playerGui:GetChildren()) do
		watch(child)
	end
	connections[#connections + 1] = playerGui.ChildAdded:Connect(watch)
	list[#list + 1] = function()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end

		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local v7 = character
			and (character:FindFirstChildOfClass("Tool") ~= nil or humanoid and humanoid.SeatPart ~= nil)
		for k in pairs(screenGuiSet) do
			if k.Parent and (v7 or not v5[k.Name]) then k.Enabled = true end
		end
	end
end

local function buildRoom(VB_LoadSong, p, list)
	local VB_LoadSet = ReplicatedFirst:WaitForChild("VB_LoadSet", 15)
	if not VB_LoadSet then return nil end
	local parts = VB_LoadSet:GetAttribute("Parts") or 0
	local startTime = os.clock()
	local function here()
		local count = 0
		for _, part in ipairs(VB_LoadSet:GetDescendants()) do
			if part:IsA("BasePart") then count += 1 end
		end
		return count
	end
	while here() < parts and os.clock() - startTime < 15 do
		task.wait(0.1)
	end
	local clone = VB_LoadSet:Clone()
	if not VB_LoadSong.xmas and clone:FindFirstChild("Xmas") then clone.Xmas:Destroy() end
	local v6 = p and { "Drums", "Lead", "Bass", "Keys" } or { "Drums", "Lead", "Bass", "Keys", "Rhythm" }
	if p then
		clone.Band.Rhythm:Destroy()
		clone.Gear.Rhythm:Destroy()
		for _, name in ipairs({
			"GWorkbench",
			"Pegboard",
			"ToolChest",
			"RoadCase",
			"RoadCaseTall",
			"CageLamp",
			"Diffuser",
		}) do
			for _, child in ipairs(clone.Room:GetChildren()) do
				if child.Name == name then child:Destroy() end
			end
		end
		for _, descendant in ipairs(clone:GetDescendants()) do
			if descendant:IsA("Light") then
				descendant.Shadows = false
			elseif descendant:IsA("BasePart") then
				descendant.CastShadow = false
				local v7 = descendant:IsDescendantOf(clone.Drums)
					and (
						math.max(descendant.Size.X, descendant.Size.Y, descendant.Size.Z) < 0.32
						and not descendant.Name:find("Main_")
						and not descendant.Name:find("Cymbal")
						or descendant.Name:find("Pedal_Double_Link_[LR]")
						or descendant.Name == "LowerCymbal"
					)
				if descendant:IsDescendantOf(clone.Gear) then
					for _, v8 in ipairs({
						"Frets",
						"Tuners",
						"Hardware",
						"Poles",
						"Logo",
						"Label",
						"Trim",
						"Knobs",
						"Switch",
						"Stripe",
						"Plate",
						"Strings",
						"Inlay",
						"Bridge",
					}) do
						v7 = v7 or descendant.Name:find(v8)
					end
				end
				if v7 then descendant:Destroy() end
			end
		end
	end
	clone:PivotTo(CFrame.new(v.AT))
	list[#list + 1] = function() clone:Destroy() end
	local v7
	pcall(function() v7 = require(script:WaitForChild("Cast", 5)).start(VB_LoadSet.Band, v6, p) end)
	if v7 then list[#list + 1] = v7.drop end
	return clone, v6, v7
end
local function seat(instance, items)
	for k, item in pairs(items) do
		instance.Band[k]:Destroy()
		item.Name = k
		item.Parent = instance.Band
	end
	local santaHat = instance:FindFirstChild("Xmas") and instance.Xmas:FindFirstChild("SantaHat")
	if not santaHat then return end
	for _, childName in ipairs({
		"Keys",
		"Rhythm",
	}) do
		local child = not items[childName] and instance.Band:FindFirstChild(childName)
		if child then
			local clone = santaHat:Clone()
			clone.Parent = child.Extra
		end
	end
	santaHat:Destroy()
end

local VBLoadBand = {}
local v6

function VBLoadBand.open(options)
	if v6 then return v6 end
	options = options or {}
	local v7 = { closed = false, songTime = 0 }
	v6 = v7
	local v8 = {}
	local entries = {}
	local function own(p) -- 3 equivalent calls inferred from this helper
		v8[#v8 + 1] = p
		return p
	end
	local maxValue = 0
	local flag = false
	local flag2 = false
	local flag3 = false
	local bindableEvent = Instance.new("BindableEvent")
	local screen = buildScreen(own)
	local _, v9 = layoutTest() -- inferred equivalent call

	local function clean()
		if v7.closed then return end
		v7.closed = true
		v6 = nil
		pcall(function() RunService:UnbindFromRenderStep("VB_LoadBand") end)
		pcall(function()
			ContextActionService:UnbindAction("VB_LoadStill")
			ContextActionService:UnbindAction("VB_LoadSkip")
		end)
		for i = #entries, 1, -1 do
			local success, result = pcall(entries[i])
			if not success then warn("[VB Load] " .. tostring(result)) end
		end
		for _, connection in ipairs(v8) do
			pcall(function()
				if typeof(connection) == "RBXScriptConnection" then
					connection:Disconnect()
				else
					connection:Destroy()
				end
			end)
		end
		bindableEvent:Fire()
		bindableEvent:Destroy()
	end

	task.spawn(function()
		while not v7.closed do
			pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.Backpack, false)
			task.wait(0.2)
		end
	end)
	local fn
	function v7.close(p)
		if flag3 or v7.closed then return end
		flag3 = true
		task.delay(3, clean)
		pcall(function()
			if v7.sound then v7.sound.fade(0.8) end
			if not reduced() then -- inferred equivalent call
				for _, descendant in ipairs(screen.front:GetDescendants()) do
					if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
						go(descendant, 0.25, { TextTransparency = 1, BackgroundTransparency = 1 }) -- inferred equivalent call
					elseif descendant:IsA("CanvasGroup") then
						go(descendant, 0.25, { GroupTransparency = 1 }) -- inferred equivalent call
					elseif descendant:IsA("Frame") then
						go(descendant, 0.25, { BackgroundTransparency = 1 }) -- inferred equivalent call
					elseif descendant:IsA("UIStroke") then
						go(descendant, 0.25, { Transparency = 1 }) -- inferred equivalent call
					end
				end
			end

			screen.photo.Visible = false
			go(screen.cover, 0.4, { BackgroundTransparency = 0 }) -- inferred equivalent call
			task.wait(if reduced() then 0 else 0.45) -- inferred equivalent call
			if fn then fn() end
			for _, child in ipairs(screen.back:GetChildren()) do
				if child.Name:find("^Shade") then child:Destroy() end
			end
			task.wait(0.1)
			go(screen.cover, 0.45, { BackgroundTransparency = 1 }) -- inferred equivalent call
			task.wait(0.5)
		end)
		clean()
		if options.onClosed then task.spawn(options.onClosed, p == true) end
	end
	local v10 = add("Sound", SoundService, { SoundId = "rbxassetid://112113362022191", Volume = 0.35 })
	local function enter()
		if not flag or flag3 then return end
		if LocalPlayer:GetAttribute("VB_UISoundOff") ~= true then
			v10.Ended:Once(function() v10:Destroy() end)
			v10:Play()
		end
		v7.close(not flag2)
	end
	own(screen.skip.Activated:Connect(enter)) -- inferred equivalent call

	own(UserInputService.InputBegan:Connect(function(input) -- inferred equivalent call
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local position = input.Position
		local absolutePosition = screen.skip.AbsolutePosition
		local absoluteSize = screen.skip.AbsoluteSize
		if
			screen.skip.Visible
			and position.X >= absolutePosition.X
			and position.Y >= absolutePosition.Y
			and position.X <= absolutePosition.X + absoluteSize.X
			and position.Y <= absolutePosition.Y + absoluteSize.Y
		then
			enter()
		end
	end))
	function v7.progress(value, p, value2)
		maxValue = math.max(maxValue, math.clamp(value or 0, 0, 1))
		v7.value = maxValue
		screen.bar(maxValue)
		if not flag2 then screen.line(p, value2 or "") end
	end
	function v7.allowSkip()
		if flag or flag3 then return end
		flag = true
		screen.button("Skip")
		ContextActionService:BindActionAtPriority("VB_LoadSkip", function(_, state)
			if state == Enum.UserInputState.Begin then enter() end
			return Enum.ContextActionResult.Sink
		end, false, 3100, Enum.KeyCode.ButtonA, Enum.KeyCode.Return)
	end
	function v7.ready()
		if flag2 or flag3 then return end
		v7.progress(1)
		v7.allowSkip()
		flag2 = true
		screen.line(v7.playing and "Ready. Stay for the song or step in" or "Ready", "")
		screen.button("Play", true)
		if not v7.playing then
			task.spawn(function()
				local startTime = os.clock()
				while
					not v7.playing
					and not v7.over
					and not v7.noBand
					and os.clock() - startTime < v.SCENE_WAIT + v.SOUND_WAIT
				do
					task.wait(0.1)
				end
				if v7.playing then
					screen.line("Ready. Stay for the song or step in", "")
					return
				end
				task.wait(1.2)
				v7.close()
			end)
		end
	end
	function v7.wait()
		if not v7.closed then bindableEvent.Event:Wait() end
	end

	v7.progress(0, options.stage or "Tuning up", "")
	if options.skip then v7.allowSkip() end
	task.delay(options.maxSeconds or 240, function() v7.close() end)
	task.spawn(function()
		while not v7.closed do
			task.wait(v.TIP_SECONDS)
			if not (flag3 or v7.closed) then screen.nextTip() end
		end
	end)

	ContextActionService:BindActionAtPriority(
		"VB_LoadStill",
		function() return Enum.ContextActionResult.Sink end,
		false,
		3050,
		table.unpack(v4)
	)
	local startTime = os.clock()
	own(RunService.PreRender:Connect(function() -- inferred equivalent call
		if v7.playing then
			screen.levels(v7.rig and v7.rig.energy(v7.songTime) or 0.7, v7.songTime * v7.song.bpm / 60)
		else
			screen.levels(nil, os.clock() - startTime)
		end
	end))

	task.spawn(function()
		local success, result = pcall(function()
			local VB_LoadSong = require(ReplicatedFirst:WaitForChild("VB_LoadSong", 15))
			local VB_LoadRig = require(ReplicatedFirst:WaitForChild("VB_LoadRig", 15))
			local room, v11, v12 = buildRoom(VB_LoadSong, v9, entries)
			if not room or flag3 then return end
			local sound = buildSound(
				VB_LoadSong,
				{ drums = true, lead = true, bass = true, keys = true, rhythm = not v9 },
				own
			)
			v7.sound = sound
			v7.song = VB_LoadSong
			v7.set = room

			local flag4 = false
			local flag5 = false
			task.spawn(function()
				pcall(ContentProvider.PreloadAsync, ContentProvider, { room })
				flag4 = true
			end)
			task.spawn(function()
				sound.load(v.FIRST_SOUNDS)
				flag5 = true
				sound.load(math.huge)
			end)
			local startTime2 = os.clock()
			while not flag4 and os.clock() - startTime2 < v.SCENE_WAIT and not flag3 do
				task.wait()
			end
			local people = v12 and not flag3 and v12.take(v.CAST_WAIT) or {}
			if flag3 then return end
			local success, result = pcall(seat, room, people)
			if not success then warn("[VB Load] " .. tostring(result)) end
			v7.people = people
			screen.people(people)
			v7.sceneSeconds = os.clock() - startTime
			room.Parent = workspace
			local VB_LoadRig2 = VB_LoadRig.new(VB_LoadSong, room, v11)
			v7.rig = VB_LoadRig2
			enterRoom(entries)

			local cframe = CFrame.new(v.AT)
			local total = 0
			local total2 = 0
			local v13
			local lastValue, v14, v15
			local v16 = { from = v2.keys[1], at = v2.keys[2], fov = v2.keys[3] }
			local function back() -- 3 equivalent calls inferred from this helper
				if not v15 then return end
				local v17 = v15
				v15 = nil
				if (v17.cam.CFrame.Position - v.AT).Magnitude < 60 then
					local cam = v17.cam
					local cam2 = v17.cam
					cam.CFrame, cam2.Focus = v17.cf, v17.focus
				end
				v17.cam.FieldOfView = v17.fov
			end
			local beatLight = room.Room:FindFirstChild("BeatLight", true)
			local v17 = {}
			local lastValue2
			for _, v18 in ipairs(room:FindFirstChild("Xmas") and room.Xmas:GetChildren() or {}) do
				if v18.Name:find("^Bulb") then
					v17[#v17 + 1] = {
						v18,
						v18.Color,
						v18.Color:Lerp(Color3.new(0.1, 0.09, 0.08), 0.7),
						if v18.Name == "BulbA" then 0 else 1,
					}
				end
			end
			local function draw(p)
				back() -- inferred equivalent call
				local v18 = reduced() -- inferred equivalent call

				p = math.min(p, 0.1)
				total2 += p
				if not v13 and (flag5 or total2 > v.SOUND_WAIT) and total2 > 0.6 then
					v13 = total2 + 0.4
				end
				if v13 and total2 >= v13 then
					if not (v7.playing or v7.over) then
						v7.playing = true
						screen.playing(VB_LoadSong)
					end
					if not v7.over then
						total += p
						sound.step(total)
					end
					if total >= VB_LoadSong.seconds and not v7.over then
						v7.over = true
						v7.playing = false
						if flag2 then task.spawn(v7.close) end
					end
				end
				v7.songTime = total
				VB_LoadRig2.step(math.min(total, VB_LoadSong.seconds), total2, v18)
				if beatLight then
					beatLight.Brightness = 0.2
						+ (
							v7.playing
							and not v18
							and 0.35
							* VB_LoadRig2.energy(total)
							* math.max(0, math.cos(2 * math.pi * VB_LoadRig2.beat(total))) ^ 3
							or 0
						)
				end
				local v19 = if v18
					then -1
					else math.floor(VB_LoadRig2.beat(v7.playing and total or total2 * 0.4) / 2) % 2
				if v19 ~= lastValue2 then
					lastValue2 = v19
					for _, v20 in ipairs(v17) do
						v20[1].Color = (v19 == -1 or v20[4] == v19) and v20[2] or v20[3]
					end
				end

				local section = VB_LoadSong.sections[math.max(1, VB_LoadRig2.find(VB_LoadSong.sections, total))]
				local v20 = v2[v18 and "wide" or section and section[3] or "wide"] or v2.wide
				if v20.list then
					v20 = v20.list[math.floor((total - section[1]) / v.SOLO_CUT) % #v20.list + 1]
				end
				if v20 ~= lastValue then
					v14 = lastValue and not v18 and { v16.from, v16.at, v16.fov, 0 } or nil
					lastValue = v20
				end
				local v21 = 1
				if v14 then
					v14[4] = math.min(1, v14[4] + p / 2.6)
					local v22 = v14[4]
					v21 = v22 * v22 * (3 - v22 * 2)
				end
				local v22 = v14 or { v20[1], v20[2], v20[3] }
				local lerped = v22[1]:Lerp(v20[1], v21)
				local lerped2 = v22[2]:Lerp(v20[2], v21)
				local fov = v22[3] + (v20[3] - v22[3]) * v21
				v16.from = lerped
				v16.at = lerped2
				v16.fov = fov
				if v21 >= 1 then v14 = nil end
				local vector3

				if v18 then
					vector3 = Vector3.new(0, 0, 0)
				else
					vector3 = Vector3.new(math.sin(total2 * 0.21) * 0.7, math.sin(total2 * 0.17) * 0.22, 0)
				end
				local currentCamera = workspace.CurrentCamera
				if not currentCamera or v7.closed then return end
				local viewportSize = currentCamera.ViewportSize
				local fieldOfView = if viewportSize.X < viewportSize.Y
					then 78
					else v16.fov + (viewportSize.X / math.max(viewportSize.Y, 1) < 1.5 and 8 or 0)
				local cframe2 = cframe * CFrame.lookAt(v16.from + vector3, v16.at)
				v15 = {
					cam = currentCamera,
					cf = currentCamera.CFrame,
					focus = currentCamera.Focus,
					fov = currentCamera.FieldOfView,
				}
				local focus = cframe2 * CFrame.new(0, 0, -10)
				currentCamera.CFrame = cframe2
				currentCamera.Focus = focus
				currentCamera.FieldOfView = fieldOfView
				screen.place(cframe2, fieldOfView)
			end
			local connections = {}
			fn = function()
				fn = nil
				for _, connection in ipairs(connections) do
					connection:Disconnect()
				end
				back() -- inferred equivalent call

				for i = #entries, 1, -1 do
					pcall(entries[i])
				end
				table.clear(entries)
			end
			entries[#entries + 1] = function()
				for _, connection in ipairs(connections) do
					connection:Disconnect()
				end
				back() -- inferred equivalent call
			end
			local flag6 = false
			connections[1] = RunService.PreRender:Connect(function(dt)
				if flag6 then return end
				local success2, result2 = pcall(draw, dt)
				if not success2 then
					flag6 = true
					warn("[VB Load] " .. tostring(result2))
					v7.playing = false
					local photo = screen.photo
					local cover = screen.cover
					local photo2 = screen.photo
					photo.Visible = true
					cover.BackgroundTransparency = 0
					photo2.ImageTransparency = 0
					sound.fade(0.5)
					if fn then fn() end
					v7.noBand = true
					if flag2 then task.spawn(v7.close) end
				end
			end)
			connections[2] = RunService.PreAnimation:Connect(back)
			connections[3] = RunService.Heartbeat:Connect(back)
			task.wait(0.25)
			if flag3 then return end
			go(screen.cover, 0.9, { BackgroundTransparency = 1 }) -- inferred equivalent call
			go(screen.photo, 0.9, { ImageTransparency = 1 }) -- inferred equivalent call
		end)
		if not success then warn("[VB Load] no band: " .. tostring(result)) end
		if not (success and v7.rig) then v7.noBand = true end
	end)
	return v7
end
function VBLoadBand.current()
	return v6
end

return VBLoadBand