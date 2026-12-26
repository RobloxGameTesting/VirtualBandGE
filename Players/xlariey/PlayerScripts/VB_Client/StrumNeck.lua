local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_NeckArtwork = require(ReplicatedStorage:WaitForChild("VB_NeckArtwork"))

local StrumNeck = {}
local v = {
	NUT = 0.05,
	FRETS = 12,
	SHAKE = { 1.2, 4 },
	SPEED = 20,
	FADE = 8,
	MUTED = 0.3,
}
local v2 = { guitar = { 6, 5, 4, 3, 2.5, 2 }, bass = { 9, 7.5, 6, 5, 4, 3 } }

local function fretX(p) -- 3 equivalent calls inferred from this helper
	return v.NUT + (1 - v.NUT) * (1 - 2 ^ (-p / 12)) / 0.5
end
local function grey(p): Color3 -- 3 equivalent calls inferred from this helper
	return Color3.new(p, p, p)
end
local function shine(parent, rotation, p, p2, time, p3)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = rotation
	uiGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, grey(p)),
		ColorSequenceKeypoint.new(time, grey(p2)),
		ColorSequenceKeypoint.new(1, grey(p3)),
	})
	uiGradient.Parent = parent
end
local function fade(frame, ...)
	local numberSequenceKeypoints = {}
	for i, v3 in ipairs({ ... }) do
		numberSequenceKeypoints[i] = NumberSequenceKeypoint.new(v3[1], v3[2])
	end
	local uiGradient = Instance.new("UIGradient")
	local numberSequence = NumberSequence.new(numberSequenceKeypoints)
	uiGradient.Rotation = 90
	uiGradient.Transparency = numberSequence
	uiGradient.Parent = frame
end

function StrumNeck:new(p)
	local span = p and p.span or 1
	local zIndex = self.ZIndex
	local v3 = ({})
	local entries = {}
	local v4 = "guitar"
	local v5
	self.BackgroundColor3 = grey(1) -- inferred equivalent call
	self.BackgroundTransparency = 0
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Rotation = 90
	uiGradient.Parent = self

	local frames = {}
	local frames2 = {}
	for i = 0, v.FRETS do
		frames[i] = VB_UI.new("Frame", self, {
			Name = "Fret" .. i,
			AnchorPoint = Vector2.new(i == v.FRETS and 1 or 0.5, 0),
			Position = UDim2.fromScale(fretX(i), 0), -- inferred equivalent call
			Size = UDim2.new(0, i == 0 and 7 or 3, 1, 0),
			BackgroundTransparency = 0,
			ZIndex = zIndex + 1,
		})
		shine(frames[i], 0, 0.5, 1, 0.4, 0.35)
	end
	for _, v6 in ipairs({ { 3, 0.5 }, { 5, 0.5 }, { 7, 0.5 }, { 9, 0.5 }, { 12, 0.32 }, { 12, 0.68 } }) do
		frames2[#frames2 + 1] = VB_UI.new("Frame", self, {
			Name = "Dot",
			AnchorPoint = Vector2.one / 2,
			Position = UDim2.fromScale((fretX(v6[1] - 1) + fretX(v6[1])) / 2, v6[2]), -- inferred equivalent call
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 0.35,
			radius = "full",
			ZIndex = zIndex + 1,
		})
	end
	local frame2 = VB_UI.new("Frame", self, {
		Name = "Round",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = grey(0), -- inferred equivalent call
		BackgroundTransparency = 0,
		radius = self.UICorner.CornerRadius.Offset,
		ZIndex = zIndex + 2,
	})
	fade(frame2, { 0, 0.55 }, { 0.22, 1 }, { 0.78, 1 }, { 1, 0.5 })
	local frame3 = VB_UI.new("Frame", self, {
		Name = "Sweep",
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromScale(1, 0.3),
		BackgroundTransparency = 1,
		ZIndex = zIndex + 3,
	})
	fade(frame3, { 0, 1 }, { 0.5, 0 }, { 1, 1 })
	local icon = VB_UI.icon(self, "down", 26, "Text", {
		Name = "Arrow",
		AnchorPoint = Vector2.new(1, 0.5),
		ZIndex = zIndex + 6,
		ImageTransparency = 1,
	})

	local function colourOf(p2) -- 3 equivalent calls inferred from this helper
		if v4 == "bass" then return v5.stringBass end
		return #entries - 3 < p2 and v5.stringPlain or v5.stringWound
	end

	local v6 = 0
	local heartbeatConnection
	local function still() -- 2 equivalent calls inferred from this helper
		if heartbeatConnection then heartbeatConnection:Disconnect() end
		heartbeatConnection = nil
		v6 = 0
	end
	local function frame(dt)
		for _, v7 in ipairs(entries) do
			if v7.amp then
				v7.t += dt
				local v8 = math.exp(-v7.t * v.FADE)
				if v8 < 0.04 then
					v8 = 0
					v7.amp = nil
					v6 -= 1
				end
				v7.box.Position = UDim2.new(0, 0, v7.y, math.sin(v7.t * v.SPEED * 6.283) * (v7.amp or 0) * v8)
			end
		end
		if v6 <= 0 then
			still() -- inferred equivalent call
		end
	end

	function v3.paint(data)
		v5 = data
		uiGradient.Color = ColorSequence.new(data.woodTop, data.woodBottom)
		for k, v7 in pairs(frames) do
			v7.BackgroundColor3 = k == 0 and data.nut or data.fret
		end
		local v7 = VB_NeckArtwork.paint(self, data.neckModel, data.inlay)
		for _, v8 in ipairs(frames2) do
			v8.BackgroundColor3 = data.inlay
			v8.Visible = not v7
		end
		frame3.BackgroundColor3 = data.keyGlow
		for i, v8 in ipairs(entries) do
			v8.line.BackgroundColor3 = colourOf(i) -- inferred equivalent call
		end
	end
	function v3.set(count, key)
		v4 = key
		if #entries ~= count then
			still() -- inferred equivalent call

			for _, v7 in ipairs(entries) do
				v7.box:Destroy()
			end
			table.clear(entries)
			for i = 1, count do
				local v7 = {
					y = (i - 0.5) / count * span,
				}
				v7.box = VB_UI.new("Frame", self, {
					Name = "String" .. i,
					Position = UDim2.fromScale(0, v7.y),
					Size = UDim2.fromScale(1, 0),
					ZIndex = zIndex + 4,
				})
				v7.shade = VB_UI.new("Frame", v7.box, {
					Name = "Shade",
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.fromOffset(0, 4),
					BackgroundColor3 = grey(0), -- inferred equivalent call
					BackgroundTransparency = 0.65,
					ZIndex = zIndex + 4,
				})
				v7.line = VB_UI.new("Frame", v7.box, {
					Name = "Line",
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 0,
					ZIndex = zIndex + 5,
				})
				shine(v7.line, 90, 0.85, 1, 0.35, 0.45)
				entries[i] = v7
			end
		end
		local guitar = v2[key] or v2.guitar
		for i, v7 in ipairs(entries) do
			local v8 = guitar[i] or guitar[#guitar]
			local line = v7.line
			local shade = v7.shade
			line.Size, shade.Size = UDim2.new(1, 0, 0, v8), UDim2.new(1, 0, 0, v8)
		end
		if v5 then v3.paint(v5) end
	end

	function v3.pluck(key, p2, value, p3)
		local v7 = entries[key]
		if not (v7 and v5) then return end
		value = math.clamp(value or 0.6, 0, 1) * (p3 and v.MUTED or 1)
		if v7.tween then v7.tween:Cancel() end
		v7.line.BackgroundColor3 = colourOf(key):Lerp(v5.keyGlow, p3 and 0.5 or 1) -- inferred equivalent call
		v7.tween = TweenService:Create(v7.line, TweenInfo.new(0.2 + 0.4 * value), {
			BackgroundColor3 = colourOf(key), -- inferred equivalent call
		})
		v7.tween:Play()
		frame3.Position, frame3.BackgroundTransparency = UDim2.fromScale(0, v7.y), 0.85 - 0.45 * value
		TweenService:Create(frame3, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		VB_UI.setIcon(icon, p2 and p2 < 0 and "up" or "down")
		icon.Position, icon.ImageTransparency = UDim2.new(1, -12, v7.y, 0), 0.7 - 0.6 * value
		TweenService:Create(icon, TweenInfo.new(0.35), { ImageTransparency = 1 }):Play()
		if VB_UI.motion.reduced() then return end
		if not v7.amp then v6 += 1 end
		v7.amp = v.SHAKE[1] + (v.SHAKE[2] - v.SHAKE[1]) * value
		v7.t = 0
		if not heartbeatConnection then
			heartbeatConnection = RunService.Heartbeat:Connect(frame)
		end
	end
	return v3
end

return StrumNeck