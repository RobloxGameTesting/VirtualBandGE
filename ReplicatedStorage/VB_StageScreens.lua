local VBStageScreens = {}

local color = Color3.new(1, 1, 1)
local color2 = Color3.new(0, 0, 0)

local _ = { PPS = 28, MIN_HOLD = 6, IDLE_EVERY = 20, LOWER_THIRD_EVERY = 90, LOWER_THIRD_FOR = 8, LOWER_THIRD_NEW = 10 }

VBStageScreens.PROGRAMS = {
	"spectrum",
	"radial",
	"wave",
	"grid",
	"tunnel",
	"stars",
	"logo",
	"meter",
	"eq",
	"pulse",
	"burst",
	"matrix",
	"plasma",
	"rain",
}
local v = {
	wall = {
		"spectrum",
		"radial",
		"eq",
		"wave",
		"grid",
		"burst",
		"tunnel",
		"plasma",
		"stars",
		"matrix",
		"logo",
		"pulse",
		"rain",
	},
	wing = { "radial", "wave", "pulse", "tunnel", "stars", "plasma", "spectrum", "burst", "grid", "eq", "meter" },
	banner = { "meter", "stars", "rain", "tunnel", "matrix", "wave", "pulse", "logo" },
	desk = { "meter", "spectrum", "matrix", "wave", "eq", "radial" },
}
local v2 = { wall = 1, wing = 7, banner = 49, desk = 343 }
local v3 = { desk = 90 }

local function new(className, items, parent) -- 26 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	for k, item in pairs(items) do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end
local function round(parent, value) -- 14 equivalent calls inferred from this helper
	new("UICorner", { -- inferred equivalent call
		CornerRadius = UDim.new(value or 0.5, 0),
	}, parent)
end
local function box(parent, items) -- 43 equivalent calls inferred from this helper
	items.BorderSizePixel = 0
	if items.BackgroundColor3 == nil then items.BackgroundColor3 = color end
	return new("Frame", items, parent) -- inferred equivalent call
end

local function layerFrame(root) -- 2 equivalent calls inferred from this helper
	return box(root, { -- inferred equivalent call
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 2,
	})
end
local function sizeOf(p, p2) -- 6 equivalent calls inferred from this helper
	local absoluteSize = p.AbsoluteSize
	if absoluteSize.X > 1 then return absoluteSize.X, absoluteSize.Y end
	return p2.px.X, p2.px.Y
end

local function seg(p, p2, p3, p4, p5, p6, p7, yOffset)
	local v4 = p2 * p6
	local v5 = p3 * p7
	local v6 = p4 * p6
	local v7 = p5 * p7
	local dx = v6 - v4
	local dy = v7 - v5
	p.Position = UDim2.fromOffset((v4 + v6) / 2, (v5 + v7) / 2)
	p.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1.5, yOffset)
	p.Rotation = math.deg(math.atan2(dy, dx))
end

function VBStageScreens.band(p, p2, data)
	local a = data.A
	local v4 = math.sin(data.t * (3 + p2 * 0.37) + p2) * 0.5 + 0.5
	if data.idle then return v4 * 0.12 + 0.05 end
	local v5 = a.kick * (1 - p) ^ 2 + a.bass * 0.6 * (1 - p)
	local v6 = a.hat * p ^ 1.5 + a.snare * 0.5 * (1 - math.abs(p - 0.5) * 2)
	return math.clamp(0.05 + 0.55 * data.energy * v4 + 0.6 * v5 + 0.4 * v6 + 0.3 * a.note * v4, 0, 1)
end

local v4 = {}

function v4.spectrum(parent, p)
	local count = if p.role == "wall" then 40 elseif p.role == "banner" then 10 else 16
	if p.lite then count = math.ceil(count / 2) end
	local v5 = {}
	local v6 = {}
	local v7 = {}
	local v8 = {}
	local v9 = {}
	for i = 1, count do
		local v10 = (i - 0.5) / count
		local parent2 = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(v10, 0.5),
			Size = UDim2.fromScale(0.72 / count, 0.04),
			ZIndex = 3,
		})
		round(parent2, 0.3) -- inferred equivalent call

		v5[i] = { parent2, new("UIGradient", { Rotation = 90 }, parent2) } -- inferred equivalent call
		v6[i] = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.72 / count, 0.014),
			ZIndex = 3,
		})
		v7[i] = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.72 / count, 0.014),
			ZIndex = 3,
		})
		v8[i] = 0
		v9[i] = 0
	end
	return {
		update = function(data)
			local colorSequence = ColorSequence.new({
				ColorSequenceKeypoint.new(0, data.c3),
				ColorSequenceKeypoint.new(0.5, data.c1:Lerp(color, 0.2)),
				ColorSequenceKeypoint.new(1, data.c3),
			})
			for i = 1, count do
				local v10 = (i - 0.5) / count
				v8[i] = math.max(VBStageScreens.band(math.abs(v10 - 0.5) * 2, i, data), v8[i] - data.dt * 1.8)
				v9[i] = math.max(v8[i], v9[i] - data.dt * 0.35)
				local v11 = 0.04 + 0.84 * v8[i]
				v5[i][1].Size = UDim2.fromScale(0.72 / count, v11)
				v5[i][2].Color = colorSequence
				local v12 = 0.03 + 0.42 * v9[i]
				v6[i].Position = UDim2.fromScale(v10, 0.5 - v12)
				v7[i].Position = UDim2.fromScale(v10, 0.5 + v12)
				v6[i].BackgroundColor3 = data.c2:Lerp(color, 0.5)
				v7[i].BackgroundColor3 = v6[i].BackgroundColor3
			end
		end,
	}
end

function v4.radial(parent, p)
	local count = if p.role == "wall" then 56 else 36
	if p.lite then count = math.ceil(count / 2) end
	local parent2 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.96, 0.96),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	new("UIAspectRatioConstraint", { AspectRatio = 1 }, parent2) -- inferred equivalent call
	local parent3 = box(parent2, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.3, 0.3),
		ZIndex = 3,
	})
	round(parent3) -- inferred equivalent call

	local uiGradient = new("UIGradient", {}, parent3) -- inferred equivalent call
	local parent4 = box(parent2, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.4, 0.4),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	round(parent4) -- inferred equivalent call

	local uiStroke = new("UIStroke", { Thickness = 3, Color = color }, parent4) -- inferred equivalent call
	local v5 = {}
	local v6 = {}
	for i = 1, count do
		v5[i] = box(parent2, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.022, 0.05),
			ZIndex = 3,
		})
		round(v5[i]) -- inferred equivalent call
		v6[i] = 0
	end
	local rotation = 0
	return {
		update = function(data)
			local a = data.A
			rotation = (rotation + data.dt * (6 + 30 * data.energy)) % 360
			parent2.Rotation = rotation
			local v7 = 0.21 + 0.04 * a.kick
			parent3.Size = UDim2.fromScale(v7 * 1.7, v7 * 1.7)
			uiGradient.Color = ColorSequence.new(data.c1:Lerp(color, 0.3 * a.kick), data.c2)
			uiGradient.Rotation = data.t * 90 % 360
			parent4.Size = UDim2.fromScale(v7 * 2 + 0.02, v7 * 2 + 0.02)
			uiStroke.Color = data.c3:Lerp(color, 0.4)
			uiStroke.Transparency = 0.6 - 0.5 * a.kick
			for i = 1, count do
				local v8 = (i - 1) / count
				v6[i] = math.max(VBStageScreens.band(math.abs(v8 * 2 - 1), i, data), v6[i] - data.dt * 2)
				local v9 = 0.04 + 0.24 * v6[i]
				local v10 = v8 * (2 * math.pi) - math.pi / 2
				local v11 = v7 + 0.02 + v9 / 2
				local v12 = v5[i]
				v12.Position = UDim2.fromScale(0.5 + v11 * math.cos(v10), 0.5 + v11 * math.sin(v10))
				v12.Size = UDim2.fromScale(0.022, v9)
				v12.Rotation = math.deg(v10) + 90
				v12.BackgroundColor3 = data.led(i):Lerp(color, 0.15)
			end
		end,
	}
end

function v4.wave(parent, data)
	local count = if data.role == "wall" then 48 else 26
	if data.lite then count = math.ceil(count / 2) end
	local isBanner = data.role == "banner"
	local v5 = {}
	for i = 1, 3 do
		local v6 = {}
		for j = 1, count do
			v6[j] = box(parent, { -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = i + 3,
				BackgroundTransparency = (i - 1) * 0.2,
			})
		end
		v5[i] = v6
	end
	local v6 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = isBanner and UDim2.fromScale(0.012, 1) or UDim2.fromScale(1, 0.012),
		BackgroundTransparency = 0.6,
		ZIndex = 3,
	})
	return {
		update = function(data2)
			local a = data2.A
			local v7, v8 = sizeOf(parent, data) -- inferred equivalent call
			v6.BackgroundColor3 = data2.c2
			local v9 = { data2.c1:Lerp(color, 0.25), data2.c2, data2.c3 }
			for i = 1, 3 do
				local v10 = (0.09 + 0.3 * data2.energy + 0.18 * a.kick + (data2.idle and 0.05 or 0))
					* (1 - (i - 1) * 0.22)
				local v11 = i * 0.8 + 1.5 + 2.5 * a.hat
				local v12 = data2.t * (i * 0.9 + 1.6) + i * 1.3
				local function y(p) -- 1 equivalent call inferred from this helper
					local v13 = math.sin(math.pi * p) ^ 0.6
					return 0.5
						+ v10
						* v13
						* (
							math.sin(p * v11 * (2 * math.pi) + v12) * 0.7
							+ math.sin(p * v11 * 5.3 + v12 * 1.7 + a.snare * 3) * 0.3
						)
				end
				local v13 = (i == 1 and 9 or 6) * (data.px.Y / 350) + 4 * a.kick
				local v14 = 0.5
					+ v10
					* 0
					* (
						math.sin(0 * v11 * (2 * math.pi) + v12) * 0.7
						+ math.sin(0 * v11 * 5.3 + v12 * 1.7 + a.snare * 3) * 0.3
					)

				for j = 1, count do
					local v15 = j / count
					local v16 = y(v15) -- inferred equivalent call

					local v17 = v5[i][j]
					if isBanner then
						seg(v17, v14, (j - 1) / count, v16, v15, v7, v8, v13)
					else
						seg(v17, (j - 1) / count, v14, v15, v16, v7, v8, v13)
					end
					v17.BackgroundColor3 = v9[i]
					v14 = v16
				end
			end
		end,
	}
end

function v4.grid(parent, p)
	local parent2 = box(parent, { Size = UDim2.fromScale(1, 0.58), ZIndex = 2 }) -- inferred equivalent call
	local uiGradient = new("UIGradient", { Rotation = 90 }, parent2) -- inferred equivalent call
	local parent3 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.58),
		Size = UDim2.fromScale(0.5, 0.46),
		ZIndex = 3,
	})
	new("UIAspectRatioConstraint", { AspectRatio = 1 }, parent3) -- inferred equivalent call
	round(parent3) -- inferred equivalent call

	local uiGradient2 = new("UIGradient", { Rotation = 90 }, parent3) -- inferred equivalent call
	local v5 = {}
	for i = 1, 5 do
		v5[i] = box(parent3, { -- inferred equivalent call
			Size = UDim2.fromScale(1.02, 0.03),
			Position = UDim2.fromScale(-0.01, 0.5),
			ZIndex = 4,
		})
	end
	box(parent, { -- inferred equivalent call
		Position = UDim2.fromScale(0, 0.58),
		Size = UDim2.fromScale(1, 0.42000000000000004),
		BackgroundColor3 = Color3.fromRGB(10, 6, 20),
		ZIndex = 3,
	})
	local v6 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.58),
		Size = UDim2.new(1, 0, 0, 3),
		ZIndex = 6,
	})
	local v7 = {}
	local v8 = {}
	local count = if p.lite then 9 else 15
	local count2 = if p.lite then 6 else 10
	for i = 1, count do
		v7[i] = box(parent, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5 }) -- inferred equivalent call
	end

	for i = 1, count2 do
		v8[i] = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.new(1, 0, 0, 2),
			ZIndex = 5,
		})
	end
	local v9 = 0
	return {
		update = function(data)
			local a = data.A
			local v10, v11 = sizeOf(parent, p) -- inferred equivalent call
			v9 = (v9 + data.dt * (0.25 + 0.9 * data.energy + 1.2 * a.kick)) % 1
			uiGradient.Color = ColorSequence.new(Color3.fromRGB(8, 4, 22), data.c1:Lerp(color2, 0.25))
			local lerped = Color3.fromRGB(255, 220, 90):Lerp(data.c3, 0.25)
			uiGradient2.Color = ColorSequence.new(lerped, Color3.fromRGB(255, 60, 140):Lerp(data.c1, 0.3))
			local v12 = 0.44 + 0.04 * a.kick
			parent3.Size = UDim2.fromScale(v12, v12)
			local lerped2 = data.c1:Lerp(color2, 0.25)
			for i, v13 in ipairs(v5) do
				local v14 = 0.55 + ((i - 1) / #v5 + v9 * 0.2) % 1 * 0.45
				v13.Position = UDim2.fromScale(-0.01, v14)
				v13.Size = UDim2.fromScale(1.02, 0.015 + 0.05 * (v14 - 0.55))
				v13.BackgroundColor3 = lerped2
			end
			local lerped3 = data.c2:Lerp(color, 0.2 + 0.5 * a.kick)
			v6.BackgroundColor3 = data.c3:Lerp(color, 0.4)
			for i, v13 in ipairs(v7) do
				local v14 = 0.5 + (i - (count + 1) / 2) * (2.4 / count)
				seg(v13, 0.5, 0.58, v14, 1.02, v10, v11, 2)
				v13.BackgroundColor3 = lerped3
				v13.BackgroundTransparency = 0.25
			end
			for i, v13 in ipairs(v8) do
				local v14 = ((i - 1) / count2 + v9) % 1
				local v15 = 0.58 + 0.42000000000000004 * v14 ^ 2.2
				v13.Position = UDim2.fromScale(0, v15)
				v13.BackgroundColor3 = lerped3
				v13.BackgroundTransparency = 0.85 - 0.75 * v14
			end
		end,
	}
end

function v4.tunnel(parent, p)
	local count = if p.lite then 6 else 10
	local v5 = {}
	for i = 1, count do
		local parent2 = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 3,
		})
		round(parent2, 0.14) -- inferred equivalent call

		v5[i] = { parent2, new("UIStroke", { Thickness = 2, Color = color }, parent2) } -- inferred equivalent call
	end
	local v6 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.06, 0.06),
		ZIndex = 3,
	})
	round(v6) -- inferred equivalent call

	local v7 = 0
	return {
		update = function(data)
			local a = data.A
			v7 = (v7 + data.dt * (0.14 + 0.5 * data.energy + 0.9 * a.kick)) % 1
			v6.BackgroundColor3 = data.c1:Lerp(color, 0.5)
			v6.BackgroundTransparency = 0.5 - 0.4 * a.kick
			local v8 = { data.c1, data.c2, data.c3 }
			for i, v9 in ipairs(v5) do
				local v10 = ((i - 1) / count + v7) % 1
				local v11 = 0.04 + 1.6 * v10 ^ 2.2
				v9[1].Size = UDim2.fromScale(v11, v11)
				v9[1].Rotation = math.sin(data.t * 0.6) * 10 * (1 - v10) + (i % 2 == 0 and 4 or -4) * data.energy
				v9[2].Thickness = 1 + 12 * v10 * v10
				v9[2].Color = v8[i % 3 + 1]:Lerp(color, 0.5 * a.kick)
				v9[2].Transparency = 0.85 * (1 - v10) ^ 3
			end
		end,
	}
end

function v4.stars(parent, data)
	local count = if data.role == "wall" then 70 else 36
	if data.lite then count = math.ceil(count / 2) end
	local random = Random.new(1234 + (data.slot or 0))
	local v5 = {}
	local function reset(p, p2) -- 2 equivalent calls inferred from this helper
		local v6 = random:NextNumber() * (2 * math.pi)
		local v7 = 0.05 + random:NextNumber() * 0.95
		local v8 = math.cos(v6) * v7
		local v9 = math.sin(v6) * v7
		local v10 = p2 and 1 or 0.1 + random:NextNumber() * 0.9
		p.x = v8
		p.y = v9
		p.z = v10
	end
	for i = 1, count do
		local v6 = {
			fr = box(parent, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }), -- inferred equivalent call
		}
		round(v6.fr) -- inferred equivalent call
		reset(v6, false) -- inferred equivalent call

		v5[i] = v6
	end
	return {
		update = function(data2)
			local a = data2.A
			local v6, v7 = sizeOf(parent, data) -- inferred equivalent call
			local v8 = 0.18 + 1.1 * data2.energy + 0.9 * a.kick
			local v9 = data2.energy * 26 + a.kick * 14
			for i, v10 in ipairs(v5) do
				v10.z -= data2.dt * v8
				local v11 = 0.5 + v10.x * 0.12 / math.max(v10.z, 0.02) * (v7 / v6)
				local v12 = 0.5 + v10.y * 0.12 / math.max(v10.z, 0.02)
				if v10.z < 0.03 or v11 < -0.1 or v11 > 1.1 or v12 < -0.1 or v12 > 1.1 then
					reset(v10, true) -- inferred equivalent call
				end
				local v13 = 1 - v10.z
				local v14 = 1.5 + 4 * v13
				v10.fr.Position = UDim2.fromScale(v11, v12)
				v10.fr.Size = UDim2.fromOffset(v14 + v9 * v13 * v13, v14)
				v10.fr.Rotation = math.deg(math.atan2(v10.y, v10.x * (v7 / v6)))
				v10.fr.BackgroundColor3 = data2.led(i):Lerp(color, 0.5)
				v10.fr.BackgroundTransparency = 0.8 * v10.z
			end
		end,
	}
end

function v4.logo(parent, data)
	local isBanner = data.role == "banner"
	local text = if isBanner then "VIRTUAL\nBAND" else "VIRTUAL BAND"
	local udim = isBanner and UDim2.fromScale(0.92, 0.42) or UDim2.fromScale(0.86, 0.42)
	local udim2 = UDim2.fromScale(0.5, if isBanner then 0.42 else 0.44)
	local function t(textColor, textTransparency, zIndex)
		return new("TextLabel", { -- inferred equivalent call
			BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = textColor,
			TextTransparency = textTransparency, AnchorPoint = Vector2.new(0.5, 0.5), Position = udim2, Size = udim, ZIndex = zIndex,
		}, parent)
	end
	local v5 = t(Color3.fromRGB(255, 40, 90), 0.3, 3)
	local v6 = t(Color3.fromRGB(40, 220, 255), 0.3, 3)
	local v7 = t(color, 0, 4)
	local v8 = {}
	for i = 1, 3 do
		v8[i] = box(parent, { -- inferred equivalent call
			Size = UDim2.fromScale(1, 0.025),
			BackgroundColor3 = color2,
			ZIndex = 5,
			Visible = false,
		})
	end
	local parent2 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, isBanner and 0.08 or 0.15),
		BackgroundColor3 = color2,
		BackgroundTransparency = 0.35,
		ZIndex = 5,
	})

	local v9 = data.px.Y * (if isBanner then 0.08 else 0.15)
	local textLabel = new("TextLabel", { -- inferred equivalent call
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = false, TextWrapped = false, TextSize = math.max(8, math.floor(v9 * 0.62)),
		TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
		ZIndex = 6,
		Text = "LIVE  ·  VIRTUAL BAND  ·  GRAB AN INSTRUMENT  ·  PLUG IN  ·  PLAY  ·  ",
	}, parent2)
	local v10 = data.px.X
	local random = Random.new(77 + (data.slot or 0))
	return {
		update = function(data2)
			local a = data2.A
			local v11 = 0.004 + 0.02 * a.snare + 0.012 * a.kick
			local v12 = random:NextNumber() < 0.04 + 0.3 * a.snare and (random:NextNumber() - 0.5) * 0.03 or 0
			v5.Position = udim2 + UDim2.fromScale(-v11 + v12, 0)
			v6.Position = udim2 + UDim2.fromScale(v11 + v12, 0)
			v7.Position = udim2 + UDim2.fromScale(v12 * 0.5, 0)
			v7.TextColor3 = color:Lerp(data2.c1, math.sin(data2.t * 2) * 0.2 + 0.2)
			for _, v13 in ipairs(v8) do
				v13.Visible = a.snare > 0.5 and random:NextNumber() < 0.5
				if v13.Visible then
					v13.Position = UDim2.fromScale(0, 0.2 + random:NextNumber() * 0.5)
				end
			end
			local v13 = sizeOf(parent, data) -- inferred equivalent call
			v10 -= data2.dt * v9 * 2.2
			if v10 < -textLabel.TextBounds.X then v10 = v13 end
			textLabel.Position = UDim2.fromOffset(v10, 0)
			parent2.BackgroundColor3 = data2.c1:Lerp(color2, 0.7)
		end,
	}
end

function v4.meter(parent, p)
	local count = if p.role == "banner" then 2 else 4
	local count2 = if p.role == "banner" then 22 else 14
	local v5 = {}
	local v6 = {}
	local v7 = {}
	for i = 1, count do
		v5[i] = {}
		v6[i] = 0
		v7[i] = 0
		for j = 1, count2 do
			local parent2 = box(parent, { -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 1), ZIndex = 3,
				Position = UDim2.fromScale((i - 0.5) / count, 0.96 - (j - 1) / count2 * 0.92), Size = UDim2.fromScale(0.8 / count, 0.92 / count2 * 0.72),
			})
			round(parent2, 0.25) -- inferred equivalent call

			v5[i][j] = parent2
		end
	end
	return {
		update = function(data)
			for i = 1, count do
				local v8 = count > 1 and (i - 1) / (count - 1) or 0
				v6[i] = math.max(VBStageScreens.band(v8, i * 3, data), v6[i] - data.dt * 1.4)
				v7[i] = math.max(v6[i], v7[i] - data.dt * 0.3)
				local v9 = math.floor(v6[i] * count2 + 0.5)
				local clamped = math.clamp(math.floor(v7[i] * count2 + 0.5), 1, count2)
				for j, v10 in ipairs(v5[i]) do
					local v11 = (j - 1) / (count2 - 1)
					local color3 = v11 > 0.85 and Color3.fromRGB(255, 70, 70)
						or v11 > 0.65 and data.c3:Lerp(color, 0.3)
						or data.c1:Lerp(data.c2, v11 / 0.65)
					v10.BackgroundColor3 = color3
					v10.BackgroundTransparency = if j <= v9 or j == clamped then 0 else 0.86
				end
			end
		end,
	}
end

function v4.eq(parent, p)
	local count = if p.role == "wall" then 32 elseif p.role == "banner" then 8 else 14
	if p.lite then count = math.ceil(count / 2) end

	local v5 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.74),
		Size = UDim2.new(1, 0, 0, 3),
		ZIndex = 5,
	})
	local v6 = {}
	local v7 = {}
	local v8 = {}
	local v9 = {}
	local v10 = {}
	local v11 = 0.8 / count
	for i = 1, count do
		local v12 = (i - 0.5) / count
		v6[i] = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(v12, 0.74),
			Size = UDim2.fromScale(v11, 0.02),
			ZIndex = 3,
		})
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.25) }, v6[i]) -- inferred equivalent call
		v7[i] = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(v12, 0.74),
			Size = UDim2.fromScale(v11, 0.01),
			ZIndex = 3,
		})
		new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.55, 1) }, v7[i]) -- inferred equivalent call
		v8[i] = box(parent, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromScale(v11, 0.016),
			ZIndex = 4,
		})
		v9[i] = 0
		v10[i] = 0
	end
	return {
		update = function(data)
			v5.BackgroundColor3 = data.c3:Lerp(color, 0.5)
			for i = 1, count do
				local v12 = (i - 0.5) / count
				v9[i] = math.max(VBStageScreens.band(v12, i, data), v9[i] - data.dt * 1.6)
				v10[i] = math.max(v9[i], v10[i] - data.dt * 0.3)
				local v13 = 0.02 + 0.66 * v9[i]
				local lerped = data.c1:Lerp(data.c2, v12):Lerp(color, 0.1 + 0.3 * data.A.kick)
				v6[i].Size = UDim2.fromScale(v11, v13)
				v6[i].BackgroundColor3 = lerped
				v7[i].Size = UDim2.fromScale(v11, v13 * 0.34)
				v7[i].BackgroundColor3 = lerped
				v8[i].Position = UDim2.fromScale(v12, 0.72 - 0.66 * v10[i] - 0.012)
				v8[i].BackgroundColor3 = data.c3:Lerp(color, 0.6)
			end
		end,
	}
end

function v4.pulse(parent, p)
	local count = if p.lite then 5 else 8
	local parent2 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }, parent2) -- inferred equivalent call
	local parent3 = box(parent2, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.2, 0.2),
		ZIndex = 4,
	})
	round(parent3) -- inferred equivalent call

	local uiGradient = new("UIGradient", { -- inferred equivalent call
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.6),
		}),
	}, parent3)
	local valuesByKey = {}
	local v5 = 1
	for i = 1, count do
		local parent4 = box(parent2, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 3,
		})
		round(parent4) -- inferred equivalent call

		valuesByKey[i] = {
			f = parent4,
			st = new("UIStroke", { Thickness = 4, Color = color }, parent4), -- inferred equivalent call
			age = 99,
			col = 1,
		}
	end
	local kick = 0
	local total = 0
	return {
		update = function(data)
			local a = data.A
			total += data.dt
			local v6 = a.kick > 0.55 and kick <= 0.55
			kick = a.kick
			local v7 = if data.idle then 1.4 else 1.1 - 0.6 * data.energy
			if v6 and total > 0.12 or v7 < total then
				total = 0
				local v8 = valuesByKey[v5]
				local col = v5 % 3 + 1
				local big = if v6 then 1 else 0.6
				v8.age = 0
				v8.col = col
				v8.big = big
				v5 = v5 % count + 1
			end
			local v8 = { data.c1, data.c2, data.c3 }
			local _, v9 = sizeOf(parent, p) -- inferred equivalent call
			for _, v10 in ipairs(valuesByKey) do
				v10.age += data.dt
				local v11 = v10.age / 1.3
				v10.f.Visible = v11 < 1
				if v11 < 1 then
					local v12 = 0.18 + 2.2 * (1 - (1 - v11) ^ 2)
					v10.f.Size = UDim2.fromScale(v12, v12)
					v10.st.Thickness = math.max(1, 0.035 * v9 * (1 - v11) * v10.big)
					v10.st.Color = v8[v10.col]:Lerp(color, 0.3 * (1 - v11))
					v10.st.Transparency = v11 ^ 1.5
				end
			end
			local v10 = 0.16 + 0.12 * a.kick + 0.05 * data.energy
			parent3.Size = UDim2.fromScale(v10, v10)
			parent3.BackgroundColor3 = data.c1:Lerp(color, 0.4 * a.kick)
			uiGradient.Rotation = data.t * 60 % 360
		end,
	}
end

function v4.burst(parent, p)
	local count = if p.role == "wall" then 28 else 18
	if p.lite then count = math.ceil(count / 2) end
	local parent2 = box(parent, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width }, parent2) -- inferred equivalent call
	local v5 = {}
	local v6 = {}
	for i = 1, count do
		local parent3 = box(parent2, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }) -- inferred equivalent call
		new("UIGradient", { -- inferred equivalent call
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.6, 0.35),
				NumberSequenceKeypoint.new(1, 0.1),
			}),
		}, parent3)
		v5[i] = parent3
		v6[i] = 0
	end
	local v7 = box(parent2, { -- inferred equivalent call
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.1, 0.1),
		ZIndex = 4,
	})
	round(v7) -- inferred equivalent call

	local total = 0
	return {
		update = function(data)
			local a = data.A
			total += data.dt * (0.15 + 0.6 * data.energy)
			for i, v8 in ipairs(v5) do
				local v9 = (i - 1) / count
				v6[i] = math.max(VBStageScreens.band(math.abs(v9 * 2 - 1), i, data), v6[i] - data.dt * 1.5)
				local v10 = 0.26 + 0.6 * v6[i]
				local v11 = v9 * (2 * math.pi) + total
				local v12 = 0.05 + v10 / 2
				v8.Position = UDim2.fromScale(0.5 + v12 * math.cos(v11), 0.5 + v12 * math.sin(v11))
				v8.Size = UDim2.fromScale(0.9 / count + 0.01, v10)
				v8.Rotation = math.deg(v11) + 90
				v8.BackgroundColor3 = (i % 2 == 0 and data.c1 or data.c2):Lerp(color, 0.25 * a.kick)
			end
			local v8 = 0.08 + 0.06 * a.kick
			v7.Size = UDim2.fromScale(v8, v8)
			v7.BackgroundColor3 = data.c3:Lerp(color, 0.6)
		end,
	}
end

function v4.matrix(parent, data)
	local count, count2
	if data.role == "wall" then
		count = 32
		count2 = 10
	elseif data.role == "banner" then
		count = 6
		count2 = 20
	else
		count = 14
		count2 = 9
	end
	if data.lite then
		count = math.ceil(count / 2)
		count2 = math.ceil(count2 * 0.7)
	end
	local v5 = {}
	local v6 = {}
	local v7 = math.max(2, math.floor(math.min(data.px.X * 0.92 / count, data.px.Y * 0.9 / count2) * 0.62))
	for i = 1, count do
		v5[i] = {}
		v6[i] = 0
		for j = 1, count2 do
			local v8 = box(parent, { -- inferred equivalent call
				AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3,
				Position = UDim2.fromScale(0.04 + (i - 0.5) * 0.92 / count, 0.95 - (j - 0.5) * 0.9 / count2), Size = UDim2.fromOffset(v7, v7),
			})
			round(v8) -- inferred equivalent call

			v5[i][j] = v8
		end
	end
	return {
		update = function(data2)
			for i = 1, count do
				v6[i] = math.max(VBStageScreens.band((i - 0.5) / count, i, data2), v6[i] - data2.dt * 1.5)
				local v8 = math.floor(v6[i] * count2 + 0.5)
				for j, v9 in ipairs(v5[i]) do
					local v10 = (j - 1) / math.max(count2 - 1, 1)
					v9.BackgroundColor3 = v10 < 0.5 and data2.c1:Lerp(data2.c2, v10 * 2)
						or data2.c2:Lerp(data2.c3:Lerp(color, 0.3), (v10 - 0.5) * 2)
					v9.BackgroundTransparency = if j <= v8 then 0 else 0.88
				end
			end
		end,
	}
end

function v4.plasma(parent, p)
	local count = if p.lite then 4 else 7
	local v5 = {}
	for i = 1, count do
		local parent2 = box(parent, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }) -- inferred equivalent call
		new("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }, parent2) -- inferred equivalent call
		round(parent2) -- inferred equivalent call

		local uiGradient = new("UIGradient", { -- inferred equivalent call
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.95),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(1, 0.95),
			}),
		}, parent2)
		v5[i] = { f = parent2, g = uiGradient, sx = i * 0.07 + 0.13, sy = i * 0.05 + 0.17, ph = i * 1.7 }
	end
	return {
		update = function(data)
			local a = data.A
			local v6 = 0.25 + 0.6 * data.energy
			local v7 = { data.c1, data.c2, data.c3 }
			for i, v8 in ipairs(v5) do
				local v9 = data.t * v6 + v8.ph
				v8.f.Position = UDim2.fromScale(
					math.sin(v9 * v8.sx * 4) * 0.42 + 0.5,
					math.cos(v9 * v8.sy * 4) * 0.32 + 0.5
				)
				local v10 = math.sin(v9 * 0.7) * 0.35 + 0.75 + 0.35 * a.kick
				v8.f.Size = UDim2.fromScale(v10, v10)
				v8.f.BackgroundColor3 = v7[i % 3 + 1]:Lerp(color, 0.2 * a.snare)
				v8.g.Rotation = (data.t * 40 + i * 50) % 360
			end
		end,
	}
end

function v4.rain(parent, data)
	local count = if data.role == "wall" then 60 else 28
	if data.lite then count = math.ceil(count / 2) end
	local random = Random.new(4321 + (data.slot or 0))
	local v5 = {}
	for i = 1, count do
		local parent2 = box(parent, { AnchorPoint = Vector2.new(0.5, 1), ZIndex = 3 }) -- inferred equivalent call
		new("UIGradient", { -- inferred equivalent call
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.85, 0.3),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}, parent2)
		v5[i] = {
			f = parent2,
			x = random:NextNumber(),
			y = random:NextNumber() * 1.3,
			v = 0.6 + random:NextNumber() * 0.8,
		}
	end
	return {
		update = function(data2)
			local a = data2.A
			local _, v6 = sizeOf(parent, data) -- inferred equivalent call
			local v7 = 0.25 + 1.4 * data2.energy + 0.8 * a.kick
			for i, v8 in ipairs(v5) do
				v8.y += data2.dt * v7 * v8.v
				if v8.y > 1.35 then
					v8.y = -0.05
					v8.x = random:NextNumber()
					v8.v = 0.6 + random:NextNumber() * 0.8
				end
				local v9 = 0.08 + 0.35 * v7 * v8.v * 0.4
				v8.f.Position = UDim2.fromScale(v8.x, v8.y)
				v8.f.Size = UDim2.new(0, math.max(2, v6 * 0.008), v9, 0)
				v8.f.BackgroundColor3 = data2.led(i):Lerp(color, 0.35)
			end
		end,
	}
end

function VBStageScreens.build(instance, role, slot, lite)
	local screen = instance:FindFirstChild("Screen")
	if not screen then return nil end
	screen:ClearAllChildren()
	if screen:IsA("SurfaceGui") then
		screen.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		screen.PixelsPerStud = (v3[role] or 28) * (lite and 0.6 or 1)
	end
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Global
	local root = box(screen, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color2, ClipsDescendants = true }) -- inferred equivalent call
	local bg = box(root, { Size = UDim2.fromScale(1, 1), ZIndex = 1 }) -- inferred equivalent call
	local bgG = new("UIGradient", {}, bg) -- inferred equivalent call
	local parent = box(root, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color2, ZIndex = 8 }) -- inferred equivalent call
	new("UIGradient", { -- inferred equivalent call
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.22, 1),
			NumberSequenceKeypoint.new(0.78, 1), NumberSequenceKeypoint.new(1, 0.35),
		}),
	}, parent)
	local flash = box(root, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 9 }) -- inferred equivalent call
	local master = box(root, { -- inferred equivalent call
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color2,
		BackgroundTransparency = 1,
		ZIndex = 12,
	})
	local v5 = {
		part = instance, role = role, slot = slot or 1, lite = lite, gui = screen, root = root, bg = bg, bgG = bgG, flash = flash, master = master,
		layers = {}, progs = {},
		prog = nil,
		progAt = -math.huge,
		cut = 0,
		ltUntil = 0,
		lastNames = "",
	}
	v5.px = Vector2.new(instance.Size.X, instance.Size.Y) * (screen:IsA("SurfaceGui") and screen.PixelsPerStud or 28)
	if role == "wall" then
		local lt = box(root, { -- inferred equivalent call
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1.2, 0),
			Size = UDim2.fromScale(0.62, 0.15),
			BackgroundColor3 = color2,
			BackgroundTransparency = 0.3,
			ZIndex = 10,
		})
		local ltAcc = box(lt, { Size = UDim2.fromScale(0.012, 1), ZIndex = 11 }) -- inferred equivalent call
		new("TextLabel", { -- inferred equivalent call
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = Color3.fromRGB(200, 196, 214), Text = "NOW PLAYING",
			TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromScale(0.04, 0.08), Size = UDim2.fromScale(0.5, 0.32),
			ZIndex = 11,
		}, lt)
		local ltNames = new("TextLabel", { -- inferred equivalent call
			BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = color, Text = "",
			TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromScale(0.04, 0.42), Size = UDim2.fromScale(0.92, 0.5),
			ZIndex = 11,
		}, lt)
		v5.lt = lt
		v5.ltAcc = ltAcc
		v5.ltNames = ltNames
		v5.ltY = 1.2
	end
	return v5
end

function VBStageScreens.buildNext(data): boolean
	for _, v5 in ipairs(v[data.role] or v.wall) do
		if not data.progs[v5] and v4[v5] then
			local v6 = layerFrame(data.root) -- inferred equivalent call
			data.layers[v5] = v6
			data.progs[v5] = v4[v5](v6, data)
			return true
		end
	end
	return false
end

local function choose(state, data)
	local wall = v[state.role] or v.wall
	if data.pinned and data.pinned ~= "auto" and v4[data.pinned] then return data.pinned end
	local v5
	if data.idle then
		v5 = math.floor(data.t / 20 + (v2[state.role] or 1) * 0.37) % #wall + 1
	else
		v5 = math.floor((data.roll or 1) / (v2[state.role] or 1)) % #wall + 1
	end
	if state.role == "desk" then v5 = (v5 + state.slot) % #wall + 1 end
	local v6 = wall[v5]
	if state.role ~= "wall" and v6 == data.wallProg then v6 = wall[v5 % #wall + 1] end
	return v6
end

function VBStageScreens:update(state)
	local prog = choose(self, state)
	local v5 = state.pinned and state.pinned ~= "auto"
	if prog ~= self.prog and (v5 or state.now - self.progAt >= 6 or not self.prog) then
		if self.prog and self.layers[self.prog] then self.layers[self.prog].Visible = false end
		if not self.progs[prog] then
			local v6 = layerFrame(self.root) -- inferred equivalent call
			self.layers[prog] = v6
			self.progs[prog] = v4[prog](v6, self)
		end
		self.layers[prog].Visible = true
		local now = state.now
		local cut = if self.prog then 1 else 0
		self.prog = prog
		self.progAt = now
		self.cut = cut
	end
	if self.role == "wall" then state.wallProg = self.prog end

	self.bg.Visible = self.prog ~= "grid"
	self.bgG.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, state.c1),
		ColorSequenceKeypoint.new(0.5, state.c2),
		ColorSequenceKeypoint.new(1, state.c3),
	})
	self.bgG.Rotation = state.t * (state.idle and 10 or 30) % 360
	self.bgG.Offset = Vector2.new(math.sin(state.t * 0.7) * 0.3, math.cos(state.t * 0.5) * 0.2)
	self.bg.BackgroundTransparency = (1 - math.clamp(state.energy + (state.idle and 0.3 or 0), 0, 1)) * 0.25 + 0.45
	self.progs[self.prog].update(state)

	self.cut = math.max(0, self.cut - state.dt * 4)
	self.flash.BackgroundColor3 = color:Lerp(state.c1, 0.3)
	self.flash.BackgroundTransparency = 1 - math.max(math.clamp(state.A.crash, 0, 1) * 0.45, 0.85 * self.cut)
	self.master.BackgroundTransparency = math.clamp(state.dim or 1, 0, 1)

	if self.lt then
		local names = state.names or ""
		if names ~= self.lastNames then
			self.lastNames = names
			if names ~= "" then self.ltUntil = state.now + 10 end
		end
		local v6 = names ~= "" and (state.now < self.ltUntil or state.t % 90 < 8)
		self.ltY += ((v6 and 0.94 or 1.2) - self.ltY) * math.min(1, state.dt * 6)
		self.lt.Position = UDim2.new(0.03, 0, self.ltY, 0)
		self.lt.Visible = self.ltY < 1.18
		self.ltNames.Text = names
		self.ltAcc.BackgroundColor3 = state.c1:Lerp(color, 0.2)
	end
end

return VBStageScreens