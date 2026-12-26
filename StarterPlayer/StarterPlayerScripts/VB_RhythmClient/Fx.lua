local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local VB_RhythmShared = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_RhythmShared"))
local CFG = VB_RhythmShared.CFG

local Fx = {}
local function v()
	return {}
end
local v2
local v3 = {}
local random = Random.new()
local color = Color3.new(1, 1, 1)
local color2 = Color3.fromHex("FF4D57")
local color3 = Color3.fromHex("9A96A6")
local color4 = Color3.fromHex("FFC23C")

local function new(className, items, parent) -- 29 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function ease(p) -- 6 equivalent calls inferred from this helper
	return 1 - (1 - p) * (1 - p)
end

local v4 = {}
local v5 = {}
local function buildSounds()
	for k, v6 in pairs(CFG.SFX or {}) do
		v4[k] = {}
		for i = 1, 3 do
			v4[k][i] = new( -- inferred equivalent call
				"Sound",
				{ Name = "VB_RhythmSfx_" .. k, SoundId = "rbxassetid://" .. v6.id, Volume = v6.vol },
				SoundService
			)
		end
		v5[k] = 1
	end
end
local function play(key)
	if v().sfx == false then return end
	local v6 = CFG.SFX[key]
	local v7 = v4[key]
	if not (v6 and v7) then return end
	local v8 = v5[key]
	v5[key] = v8 % #v7 + 1
	local v9 = v7[v8]
	v9.Volume, v9.PlaybackSpeed = v6.vol, v6.speed
	v9.TimePosition = 0
	v9:Play()
	if v6.len and v6.len > 0 then
		local v10 = {}
		v9:SetAttribute("tok", tostring(v10))
		task.delay(v6.len, function()
			if v9:GetAttribute("tok") ~= tostring(v10) then return end
			TweenService:Create(v9, TweenInfo.new(0.05), { Volume = 0 }):Play()
			task.delay(0.06, function()
				if v9:GetAttribute("tok") == tostring(v10) then v9:Stop() end
			end)
		end)
	end
end
Fx.play = play

function Fx.init(p)
	v = p or v
	buildSounds()
end

local function pool(count, fn) -- 2 equivalent calls inferred from this helper
	local result = { i = 0 }
	for i = 1, count do
		result[i] = fn()
	end
	return result
end
local function take(p) -- 6 equivalent calls inferred from this helper
	p.i = p.i % #p + 1
	return p[p.i]
end
local function run(key, dur, fn) -- 4 equivalent calls inferred from this helper
	v3[key] = { t0 = os.clock(), dur = dur, fn = fn }
	fn(key, 0)
	key.Visible = true
end

function Fx.attach(parent, data)
	Fx.clear()
	v2 = { rwf = parent, base = parent.Position, g = data, shakeAmp = 0, shakeT0 = 0, shakeDur = 0 }
	local x = data.pick.X
	v2.rings = pool(12, function()
		local parent2 = new( -- inferred equivalent call
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 60,
			},
			parent
		)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent2) -- inferred equivalent call
		local st = new("UIStroke", { Thickness = 3, Color = color }, parent2) -- inferred equivalent call
		return { f = parent2, st = st }
	end)
	v2.cores = pool(6, function()
		local parent2 = new( -- inferred equivalent call
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 61,
			},
			parent
		)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent2) -- inferred equivalent call
		return parent2
	end)

	local v6 = v2
	local v7 = if data.phone then 48 else 96
	v6.sparks = pool(v7, function() -- inferred equivalent call
		local parent2 = new("Frame", { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(6, 6),
			Visible = false,
			ZIndex = 62,
		}, parent)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent2) -- inferred equivalent call
		return parent2
	end)
	v2.ghosts = pool(10, function()
		if CFG.PICK_FILL ~= "" then
			return new( -- inferred equivalent call
				"ImageLabel",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = CFG.PICK_FILL,
					Visible = false,
					ZIndex = 59,
				},
				parent
			)
		end
		local parent2 = new( -- inferred equivalent call
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = 59,
			},
			parent
		)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent2) -- inferred equivalent call
		return parent2
	end)
	v2.flashes = {}
	for i = 1, data.lanes do
		local parent2 = new("Frame", { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = color, Visible = false, ZIndex = 9,
			Position = UDim2.fromOffset(data.x(i), data.y), Size = UDim2.fromOffset(data.laneW * 0.96, 34),
		}, parent)
		new("UIGradient", { -- inferred equivalent call
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, parent2)
		v2.flashes[i] = parent2
	end
	v2.comboText = new("TextLabel", { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Text = "", TextColor3 = color4,
		FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold), TextSize = if data.phone
			then 34
			else 46,
		Position = UDim2.fromOffset(parent.Size.X.Offset / 2, data.y * 0.42), Size = UDim2.fromOffset(360, 60),
		Visible = false,
		ZIndex = 85,
	}, parent)
	new("UIStroke", { Thickness = 3, Color = Color3.new(0, 0, 0), Transparency = 0.25 }, v2.comboText) -- inferred equivalent call
	v2.pw = x

	local offset = parent.Size.X.Offset
	v2.driveLine = new("Frame", { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = color4, Visible = false, ZIndex = 8,
		Position = UDim2.fromOffset(offset / 2, data.y), Size = UDim2.fromOffset(data.laneW * data.lanes * 1.04, 46),
	}, parent)
	new("UIGradient", { -- inferred equivalent call
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, v2.driveLine)
	v2.shock = new("Frame", { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 63,
		Position = UDim2.fromOffset(offset / 2, data.y),
	}, parent)
	new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, v2.shock) -- inferred equivalent call
	v2.shockStroke = new("UIStroke", { Thickness = 6, Color = color4 }, v2.shock) -- inferred equivalent call
	v2.driveText = new("TextLabel", { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Text = "GREED DRIVE!", TextColor3 = color4,
		FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold), TextSize = if data.phone
			then 44
			else 60,
		Position = UDim2.fromOffset(offset / 2, data.y * 0.3), Size = UDim2.fromOffset(500, 80),
		Visible = false,
		ZIndex = 86,
	}, parent)
	new("UIStroke", { Thickness = 4, Color = Color3.fromHex("4A2A00"), Transparency = 0.1 }, v2.driveText) -- inferred equivalent call
	v2.readyText = new("TextLabel", { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Text = "", TextColor3 = color4,
		FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold), TextSize = if data.phone
			then 22
			else 28,
		Position = UDim2.fromOffset(offset / 2, data.y * 0.16), Size = UDim2.fromOffset(500, 40),
		Visible = false,
		ZIndex = 86,
	}, parent)
	new("UIStroke", { Thickness = 3, Color = Color3.new(0, 0, 0), Transparency = 0.3 }, v2.readyText) -- inferred equivalent call
	v2.railX = { (offset - data.laneW * data.lanes) / 2, (offset + data.laneW * data.lanes) / 2 }

	v2.bolts = pool(10, function()
		return new("Frame", { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			BackgroundColor3 = Color3.fromHex("FFF3B0"),
			Visible = false,
			ZIndex = 64,
		}, parent)
	end)
	local v8 = v2
	local v9 = if data.phone then 14 else 26
	v8.coins = pool(v9, function() -- inferred equivalent call
		local parent2 = new( -- inferred equivalent call
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				BackgroundColor3 = color4,
				Visible = false,
				ZIndex = 65,
			},
			parent
		)
		new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent2) -- inferred equivalent call
		new("UIStroke", { Thickness = 2, Color = Color3.fromHex("B07800") }, parent2) -- inferred equivalent call
		new("TextLabel", { -- inferred equivalent call
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "G", TextScaled = true, TextColor3 = Color3.fromHex("8A5A00"),
			FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold),
			ZIndex = 66,
		}, parent2)
		return parent2
	end)
	local v10 = v2
	v2.nextBolt = 0
	v10.nextCoin = 0
	local v11 = v2
	v2.driveUntil = 0
	v11.nextSpark = 0
end

local function flash(key, color5, dur, p) -- 2 equivalent calls inferred from this helper
	local flash2 = v2.flashes[key]
	if not flash2 then return end
	flash2.BackgroundColor3 = color5
	run(flash2, dur, function(p2, p3) p2.BackgroundTransparency = 1 - p * (1 - p3) end) -- inferred equivalent call
end
local function ring(xOffset, y, color5, p, p2, dur, thickness)
	local v6 = take(v2.rings) -- inferred equivalent call
	local st = v6.st
	local st2 = v6.st
	st.Color = color5
	st2.Thickness = thickness
	v6.f.Position = UDim2.fromOffset(xOffset, y)
	local f = v6.f
	v3[f] = {
		t0 = os.clock(),
		dur = dur,
		fn = function(p3, p4)
			local transparency = ease(p4) -- inferred equivalent call
			local v7 = p + (p2 - p) * transparency
			p3.Size = UDim2.fromOffset(v7, v7 * 0.62)
			v6.st.Transparency = transparency
		end,
	}
	local transparency = 0

	local v7 = p + (p2 - p) * transparency
	f.Size = UDim2.fromOffset(v7, v7 * 0.62)
	v6.st.Transparency = transparency
	f.Visible = true
end
local function sparks(p, y, p2, count, p3)
	for _ = 1, count do
		local v6 = take(v2.sparks) -- inferred equivalent call
		local v7 = math.rad(random:NextNumber(-165, -15))
		local v8 = random:NextNumber(0.55, 1) * p3
		local v9 = math.cos(v7) * v8
		local v10 = math.sin(v7) * v8
		local number = random:NextNumber(4, 7)
		v6.BackgroundColor3 = p2:Lerp(color, random:NextNumber(0, 0.5))
		run(v6, 0.38, function(p4, p5) -- inferred equivalent call
			local v11 = p5 * 0.38
			p4.Position = UDim2.fromOffset(p + v9 * v11, y + v10 * v11 + 700 * v11 * v11)
			p4.Size = UDim2.fromOffset(number * (1 - p5 * 0.6), number * (1 - p5 * 0.6))
			p4.BackgroundTransparency = p5 * p5
		end)
	end
end
local function shake(p, shakeDur)
	if v().calm then return end
	local v6 = v2
	local v7 = v2
	local v8 = v2
	local v9 = v2
	v6.shakeAmp, v7.shakeT0 = math.max(p, v9.shakeAmp), os.clock()
	v8.shakeDur = shakeDur
end

function Fx.hit(key, p, data)
	if not v2 then return end
	local g = v2.g
	local v6 = g.colors[key] or color
	local v7 = v6
	if os.clock() < v2.driveUntil then v7 = v7:Lerp(color4, 0.6) end
	local v8 = g.x(key)
	local y = g.y
	local isPERFECT = p == "PERFECT"
	local calm = v().calm
	local pw = v2.pw
	ring(
		v8,
		y,
		isPERFECT and color or v7,
		pw * 0.7,
		pw * (isPERFECT and 2.1 or 1.7),
		if isPERFECT then 0.32 else 0.26,
		if isPERFECT then 4 else 3
	)

	if isPERFECT and not calm and CFG.HIT_CORE then
		local v9 = take(v2.cores) -- inferred equivalent call
		v9.Position = UDim2.fromOffset(v8, y)
		v3[v9] = {
			t0 = os.clock(),
			dur = 0.16,
			fn = function(p2, p3)
				local v10 = pw * (0.5 + 0.7 * ease(p3)) -- inferred equivalent call
				p2.Size = UDim2.fromOffset(v10, v10 * 0.62)
				p2.BackgroundTransparency = 0.15 + 0.85 * p3
			end,
		}
		local v10 = pw * (0.5 + 0.7 * 0)

		v9.Size = UDim2.fromOffset(v10, v10 * 0.62)
		v9.BackgroundTransparency = 0.15
		v9.Visible = true
	end

	sparks(v8, y, v7, (calm and 1 or isPERFECT and 4 or 2) // (g.phone and 2 or 1) + 1, if isPERFECT then 300 else 230)
	local image = take(v2.ghosts) -- inferred equivalent call
	local x = data and data.x or v8
	local y2 = data and data.y or y
	local w = data and data.w or g.pick.X
	local h = data and data.h or g.pick.Y * 0.62
	image.Position = UDim2.fromOffset(x, y2)
	if image:IsA("ImageLabel") then
		image.ImageColor3 = v6
	else
		image.BackgroundColor3 = v6
	end

	v3[image] = {
		t0 = os.clock(),
		dur = 0.12,
		fn = function(image2, p2)
			local v9 = 1 + 0.2 * ease(p2) -- inferred equivalent call
			image2.Size = UDim2.fromOffset(w * v9, h * v9)
			if image2:IsA("ImageLabel") then
				image2.ImageTransparency = 0.1 + 0.9 * p2
			else
				image2.BackgroundTransparency = 0.1 + 0.9 * p2
			end
		end,
	}
	local v9 = 1 + 0.2 * 0

	image.Size = UDim2.fromOffset(w * v9, h * v9)
	if image:IsA("ImageLabel") then
		image.ImageTransparency = 0.1
	else
		image.BackgroundTransparency = 0.1
	end

	image.Visible = true

	if isPERFECT then play("perfect") end
end

function Fx.miss(p)
	if not v2 then return end
	flash(p, color2, 0.28, 0.7) -- inferred equivalent call

	play("miss")
end

function Fx.wrong(p)
	if not v2 then return end
	ring(v2.g.x(p), v2.g.y, color3, v2.pw * 0.5, v2.pw * 1.1, 0.2, 2)
	flash(p, color3, 0.14, 0.35) -- inferred equivalent call
	play("wrong")
end

function Fx.combo(p)
	if not v2 then return end
	local comboText = v2.comboText
	comboText.Text = p .. " COMBO!"
	v3[comboText] = {
		t0 = os.clock(),
		dur = 0.8,
		fn = function(p2, p3)
			local v6 = p3 < 0.15 and 0.6 + 0.6 * ease(p3 / 0.15) or 1.2 - math.min(1, (p3 - 0.15) / 0.2) * 0.2 -- inferred equivalent call
			p2.TextSize = (v2.g.phone and 34 or 46) * v6
			p2.TextTransparency = math.clamp((p3 - 0.6) / 0.4, 0, 1)
		end,
	}
	local v6 = 0.6 + 0.6 * 0 or 1.3499999999999999

	comboText.TextSize = (v2.g.phone and 34 or 46) * v6
	comboText.TextTransparency = 0
	comboText.Visible = true

	play("combo")
end

function Fx.drive(value)
	if not v2 then return end
	local g = v2.g
	local calm = v().calm
	v2.driveUntil = os.clock() + (value or 4)
	local v6 = v2.g.laneW * v2.g.lanes
	v2.shock.Visible = true
	local shock = v2.shock
	v3[shock] = {
		t0 = os.clock(),
		dur = 0.5,
		fn = function(p, p2)
			local transparency = ease(p2) -- inferred equivalent call
			p.Size = UDim2.fromOffset(v6 * (0.3 + 1.1 * transparency), v6 * (0.3 + 1.1 * transparency) * 0.35)
			v2.shockStroke.Transparency = transparency
			v2.shockStroke.Thickness = 8 - 6 * transparency
		end,
	}
	local transparency = 0

	shock.Size = UDim2.fromOffset(v6 * (0.3 + 1.1 * transparency), v6 * (0.3 + 1.1 * transparency) * 0.35)
	v2.shockStroke.Transparency = transparency
	v2.shockStroke.Thickness = 8 - 6 * transparency
	shock.Visible = true

	local driveText = v2.driveText
	v3[driveText] = {
		t0 = os.clock(),
		dur = 1.1,
		fn = function(p, p2)
			local v7 = p2 < 0.12 and 0.5 + 0.8 * ease(p2 / 0.12) or 1.3 - math.min(1, (p2 - 0.12) / 0.2) * 0.3 -- inferred equivalent call
			p.TextSize = (g.phone and 44 or 60) * v7
			p.TextTransparency = math.clamp((p2 - 0.7) / 0.3, 0, 1)
		end,
	}
	local v7 = 0.5 + 0.8 * 0 or 1.48

	driveText.TextSize = (g.phone and 44 or 60) * v7
	driveText.TextTransparency = 0
	driveText.Visible = true

	for i = 1, g.lanes do
		sparks(g.x(i), g.y, color4, if calm then 2 else 6, 420)
	end

	play("drive")
	play("chordLow")
	play("chordFifth")
	play("chordOct")
	for i = 0, 5 do
		task.delay(i * 0.07 + 0.08, function()
			if v2 and os.clock() < v2.driveUntil then play("coin" .. i % 3 + 1) end
		end)
	end

	v2.readyText.Visible = false
	v3[v2.readyText] = nil
end

function Fx.driveReady(p)
	if not v2 then return end
	v2.readyText.Text = p and "GREED DRIVE READY · TAP THE BOX" or "GREED DRIVE READY · SPACE"
	local readyText = v2.readyText
	v3[readyText] = {
		t0 = os.clock(),
		dur = 2.2,
		fn = function(p2, p3)
			p2.TextTransparency = p3 < 0.85 and (math.sin(p3 * 30) + 1) * 0.15 / 2 or (p3 - 0.85) / 0.15
		end,
	}
	readyText.TextTransparency = 0.075
	readyText.Visible = true

	play("ready")
end

function Fx.step()
	if not v2 then return end
	local now = os.clock()

	if now < v2.driveUntil then
		v2.driveLine.Visible = true
		local v6 = v2.driveUntil - now
		v2.driveLine.BackgroundTransparency = math.sin(now * 12) * 0.2 * 0.5
			+ 0.25
			+ (v6 < 0.6 and (0.6 - v6) / 0.6 * 0.6 or 0)
		if v2.nextSpark <= now and not v().calm then
			v2.nextSpark = now + (v2.g.phone and 0.2 or 0.12)
			for _, v7 in ipairs(v2.railX) do
				sparks(v7, v2.g.y, color4, 1, 380)
			end
		end

		if CFG.DRIVE_RAIN and v2.nextBolt <= now and not v().calm then
			v2.nextBolt = now + random:NextNumber(0.18, 0.4)
			local v7 = v2.railX[random:NextInteger(1, 2)]
			local v8 = v2.g.y
			local v9 = v7
			for _ = 1, 4 do
				local v10 = v8 - random:NextNumber(40, 80)
				local v11 = v7 + random:NextNumber(-14, 14)
				local v12 = take(v2.bolts) -- inferred equivalent call
				local v13 = v11 - v9
				local dx = v10 - v8
				v12.Position = UDim2.fromOffset((v9 + v11) / 2, (v8 + v10) / 2)
				v12.Size = UDim2.fromOffset(3, math.sqrt(v13 * v13 + dx * dx))
				v12.Rotation = math.deg(math.atan2(-v13, dx))
				run( -- inferred equivalent call
					v12,
					0.12,
					function(p, backgroundTransparency)
						p.BackgroundTransparency = backgroundTransparency
					end
				)
				v9 = v11
				v8 = v10
			end
		end

		if CFG.DRIVE_RAIN and v2.nextCoin <= now and not v().calm then
			v2.nextCoin = now + (v2.g.phone and 0.12 or 0.07)
			local v7 = take(v2.coins) -- inferred equivalent call
			local number = random:NextNumber(v2.railX[1], v2.railX[2])
			local number2 = random:NextNumber(14, 24)
			local number3 = random:NextNumber(6, 12)
			local number4 = random:NextNumber(-40, 40)
			run(v7, 0.9, function(p, p2) -- inferred equivalent call
				p.Position = UDim2.fromOffset(number + number4 * p2, -20 + (v2.g.y + 40) * p2)
				p.Size = UDim2.fromOffset(number2 * math.abs(math.cos(p2 * number3)), number2)
				p.BackgroundTransparency = p2 > 0.8 and (p2 - 0.8) * 5 or 0
			end)
		end
		v2.wasDriving = true
	elseif v2.wasDriving then
		v2.wasDriving = false
		v2.driveLine.Visible = false
		play("driveEnd")
	end
	for k, v6 in pairs(v3) do
		local v7 = (now - v6.t0) / v6.dur
		if v7 >= 1 then
			k.Visible = false
			v3[k] = nil
		else
			v6.fn(k, v7)
		end
	end
	if v2.shakeAmp > 0 then
		local v6 = (now - v2.shakeT0) / v2.shakeDur
		if v6 >= 1 then
			v2.shakeAmp = 0
			v2.rwf.Position = v2.base
		else
			local v7 = v2.shakeAmp * (1 - v6)
			v2.rwf.Position = v2.base + UDim2.fromOffset(random:NextNumber(-v7, v7), random:NextNumber(-v7, v7) * 0.5)
		end
	end
end

function Fx.clear()
	for k in pairs(v3) do
		k.Visible = false
	end
	table.clear(v3)
	if v2 then
		v2.driveUntil = 0
		v2.wasDriving = false
		v2.driveLine.Visible = false
	end
	if v2 and v2.rwf.Parent then v2.rwf.Position = v2.base end
	v2 = nil
end

return Fx