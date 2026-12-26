local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VB_Concert = require(ReplicatedStorage:WaitForChild("VB_Concert"))
local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))

local Overlay = {}

local v = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local v2

if v then
	v2 = 270
else
	v2 = 360
end

local v3

if v then
	v3 = 108
else
	v3 = 132
end

local v4 = v2 - 16
local v5 = v3 - 24 - 8

local v6 = {
	wood = Color3.fromRGB(58, 40, 30),
	fret = Color3.fromRGB(150, 150, 160),
	string = Color3.fromRGB(205, 205, 215),
	guitar = Color3.fromRGB(255, 190, 60),
	bass = Color3.fromRGB(90, 200, 255),
	muted = Color3.fromRGB(150, 150, 165),
	drumBase = Color3.fromRGB(58, 58, 70),
	cymbalBase = Color3.fromRGB(105, 92, 52),
	drumHit = Color3.fromRGB(255, 235, 140),
	keyWhite = Color3.fromRGB(236, 236, 230), keyBlack = Color3.fromRGB(24, 24, 28), keyHit = Color3.fromRGB(255, 160, 60),
}

local v7 = {
	Cowbell = { 0.05, 0.7, 0.16 }, CrashLeft = { 0.13, 0.25, 0.34, true }, HiHat = { 0.22, 0.66, 0.3, true },
	Splash = { 0.3, 0.14, 0.18, true }, Snare = { 0.37, 0.6, 0.3 }, Tom1 = { 0.44, 0.3, 0.24 }, Tom2 = {
		0.55,
		0.3,
		0.24,
	},
	Kick = { 0.5, 0.8, 0.36 }, Tom3 = { 0.64, 0.6, 0.3 }, CrashRight = { 0.72, 0.2, 0.3, true },
	Ride = { 0.85, 0.42, 0.34, true }, China = { 0.94, 0.76, 0.24, true },
}

local function round(frame, cornerRadius) -- 4 equivalent calls inferred from this helper
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = cornerRadius
	uiCorner.Parent = frame
	return uiCorner
end

function Overlay.create(parent)
	local v8 = {}

	local concertOverlay = Instance.new("CanvasGroup")
	concertOverlay.Name = "ConcertOverlay"
	concertOverlay.AnchorPoint = Vector2.new(0.5, 1)
	concertOverlay.Position = UDim2.new(0.5, 0, 1, -14)
	concertOverlay.Size = UDim2.fromOffset(v2, v3)
	concertOverlay:AddTag("BgSurface")
	concertOverlay.BackgroundTransparency = 0.12
	concertOverlay.BorderSizePixel = 0
	concertOverlay.GroupTransparency = 1
	concertOverlay.Visible = false
	concertOverlay.Active = false
	concertOverlay.Parent = parent
	VB_UI.corner(concertOverlay, VB_UI.config.RADIUS.card)
	VB_UI.line(concertOverlay, "LineSoft")

	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Position = UDim2.fromOffset(10, 2)
	textLabel.Size = UDim2.new(1, -20, 0, 22)
	VB_UI.style(textLabel, "caption")
	textLabel:AddTag("TxText")
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextTruncate = Enum.TextTruncate.AtEnd
	textLabel.Text = ""
	textLabel.Parent = concertOverlay

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromOffset(8, 24)
	frame.Size = UDim2.fromOffset(v4, v5)
	frame.Parent = concertOverlay

	local frame2 = Instance.new("Frame")
	frame2.BackgroundColor3 = v6.wood
	frame2.BorderSizePixel = 0
	frame2.Size = UDim2.fromScale(1, 1)
	frame2.Visible = false
	frame2.Parent = frame
	round(frame2, UDim.new(0, 6)) -- inferred equivalent call
	for i = 1, 12 do
		local frame3 = Instance.new("Frame")
		frame3.BackgroundColor3 = v6.fret
		frame3.BorderSizePixel = 0
		frame3.BackgroundTransparency = 0.35
		frame3.Position = UDim2.new(i / 13, 0, 0, 0)
		frame3.Size = UDim2.new(0, 1, 1, 0)
		frame3.Parent = frame2
	end
	local v9 = ({})
	local v10 = ({})
	for i = 1, 6 do
		local frame3 = Instance.new("Frame")
		frame3.BackgroundColor3 = v6.string
		frame3.BorderSizePixel = 0
		frame3.BackgroundTransparency = 0.25
		frame3.AnchorPoint = Vector2.new(0, 0.5)
		frame3.Parent = frame2
		v9[i] = frame3
		v10[i] = {}
		for j = 0, 12 do
			local frame4 = Instance.new("Frame")
			frame4.AnchorPoint = Vector2.new(0.5, 0.5)
			frame4.BackgroundColor3 = v6.guitar
			frame4.BorderSizePixel = 0
			frame4.BackgroundTransparency = 1
			frame4.Visible = false
			frame4.ZIndex = 3
			frame4.Parent = frame2
			round(frame4, UDim.new(1, 0)) -- inferred equivalent call
			local uiStroke = Instance.new("UIStroke")
			uiStroke.Thickness = 2
			uiStroke.Color = Color3.new(1, 1, 1)
			uiStroke.Enabled = false
			uiStroke.Parent = frame4
			v10[i][j] = { frame = frame4, ring = uiStroke }
		end
	end
	local function layoutNeck(p)
		local v11 = v5 / p
		local v12 = math.floor(math.min(v11 * 0.78, v4 / 13 * 0.8))
		for i = 1, 6 do
			local visible = i <= p
			v9[i].Visible = visible
			v9[i].Position = UDim2.new(0, 0, 0, v11 * (i - 0.5))
			v9[i].Size = UDim2.new(1, 0, 0, math.max(1, math.floor(1 + (i - 1) * (p == 4 and 0.9 or 0.45))))
			for j = 0, 12 do
				local v13 = v10[i][j]
				v13.frame.Position = UDim2.new((j + 0.5) / 13, 0, 0, v11 * (i - 0.5))
				v13.frame.Size = UDim2.fromOffset(v12, v12)
				if not visible then v13.frame.Visible = false end
			end
		end
	end

	local frame3 = Instance.new("Frame")
	frame3.BackgroundTransparency = 1
	frame3.Size = UDim2.fromScale(1, 1)
	frame3.Visible = false
	frame3.Parent = frame
	local valuesByKey = {}
	for k, v11 in pairs(v7) do
		local v12 = v11[3] * v5
		local frame4 = Instance.new("Frame")
		frame4.AnchorPoint = Vector2.new(0.5, 0.5)
		frame4.Position = UDim2.new(v11[1], 0, v11[2], 0)
		frame4.Size = UDim2.fromOffset(v12, v12)
		frame4.BackgroundColor3 = v11[4] and v6.cymbalBase or v6.drumBase
		frame4.BorderSizePixel = 0
		frame4.Parent = frame3
		round(frame4, UDim.new(1, 0)) -- inferred equivalent call
		local uiStroke = Instance.new("UIStroke")
		uiStroke.Thickness = 1
		uiStroke.Color = Color3.fromRGB(150, 150, 165)
		uiStroke.Transparency = 0.4
		uiStroke.Parent = frame4
		valuesByKey[k] = { frame = frame4, base = frame4.BackgroundColor3 }
	end

	local frame4 = Instance.new("Frame")
	frame4.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
	frame4.BorderSizePixel = 0
	frame4.Size = UDim2.fromScale(1, 1)
	frame4.Visible = false
	frame4.Parent = frame
	round(frame4, UDim.new(0, 6)) -- inferred equivalent call
	local valuesByKey2 = {}

	local count = 0
	for i = VB_Piano.FIRST_KEY, VB_Piano.LAST_KEY do
		if not VB_Piano.isBlack(i) then count += 1 end
	end
	local count2 = 0
	for i = VB_Piano.FIRST_KEY, VB_Piano.LAST_KEY do
		if not VB_Piano.isBlack(i) then
			local frame5 = Instance.new("Frame")
			frame5.BackgroundColor3 = v6.keyWhite
			frame5.BorderSizePixel = 0
			frame5.Position = UDim2.new(count2 / count, 1, 0, 2)
			frame5.Size = UDim2.new(1 / count, -1, 1, -4)
			frame5.ZIndex = 2
			frame5.Parent = frame4
			valuesByKey2[i] = { frame = frame5, base = v6.keyWhite }
			count2 += 1
		end
	end
	local count3 = 0
	for i = VB_Piano.FIRST_KEY, VB_Piano.LAST_KEY do
		if VB_Piano.isBlack(i) then
			local frame5 = Instance.new("Frame")
			frame5.BackgroundColor3 = v6.keyBlack
			frame5.BorderSizePixel = 0
			frame5.AnchorPoint = Vector2.new(0.5, 0)
			frame5.Position = UDim2.new(count3 / count, 0, 0, 2)
			frame5.Size = UDim2.new(0.6 / count, 0, 0.6, 0)
			frame5.ZIndex = 3
			frame5.Parent = frame4
			valuesByKey2[i] = { frame = frame5, base = v6.keyBlack }
		else
			count3 += 1
		end
	end

	local v11 = {}
	local v12
	local v13 = 6
	local v14 = "guitar"
	local count4 = 0

	function v8.show(_, _, p, text)
		table.clear(v11)

		for i = 1, 6 do
			for j = 0, 12 do
				v10[i][j].frame.Visible = false
			end
		end

		for _, v15 in pairs(valuesByKey) do
			v15.frame.BackgroundColor3 = v15.base
		end
		for _, v15 in pairs(valuesByKey2) do
			v15.frame.BackgroundColor3 = v15.base
		end
		textLabel.Text = text or ""
		v14 = p
		frame4.Visible = false
		if p == "piano" then
			v12 = "keys"
			frame2.Visible = false
			frame3.Visible = false
			frame4.Visible = true
		elseif p == "drum" then
			v12 = "kit"
			frame2.Visible = false
			frame3.Visible = true
		else
			v12 = "neck"
			v13 = if p == "bass" then 4 else 6
			layoutNeck(v13)
			frame2.Visible = true
			frame3.Visible = false
		end
		count4 += 1
		concertOverlay.Visible = true
		TweenService:Create(concertOverlay, TweenInfo.new(0.25), { GroupTransparency = 0 }):Play()
	end
	function v8.hide(_)
		if not concertOverlay.Visible then return end
		count4 += 1
		local previousCount = count4
		v12 = nil
		local tween = TweenService:Create(concertOverlay, TweenInfo.new(0.25), { GroupTransparency = 1 })
		tween.Completed:Connect(function()
			if count4 == previousCount then concertOverlay.Visible = false end
		end)
		tween:Play()
	end

	function v8.note(_, p)
		if v12 ~= "neck" then return end
		local decodeNote, fret, _, muted, harmonic = VB_Concert.decodeNote(p)
		if decodeNote < 1 or v13 < decodeNote then return end
		fret = math.min(fret, 12)
		v11["f" .. decodeNote .. ":" .. fret] = {
			kind = "fret",
			row = decodeNote,
			fret = fret,
			t0 = os.clock() + 0.1,
			muted = muted,
			harmonic = harmonic,
		}
	end

	function v8.drum(_, key)
		if v12 ~= "kit" then return end
		local pad = VB_Drums.PADS[key]
		local piece = pad and valuesByKey[pad.part]
		if not piece then return end
		v11["d" .. pad.part] = { kind = "drum", piece = piece, t0 = os.clock() + 0.1 }
	end

	function v8.key(_, key)
		if v12 ~= "keys" then return end
		local piece = valuesByKey2[key]
		if not piece then return end
		v11["k" .. key] = { kind = "key", piece = piece, t0 = os.clock() + 0.1 }
	end

	function v8.update(_)
		if v12 == nil and next(v11) == nil then return end
		local now = os.clock()
		for k, v15 in pairs(v11) do
			local v16 = now - v15.t0
			if v15.kind == "fret" then
				local v17 = v10[v15.row][v15.fret]
				if not (v16 < 0) then
					if v16 >= 0.9 then
						v17.frame.Visible = false
						v11[k] = nil
					else
						v17.frame.Visible = true
						v17.frame.BackgroundColor3 = v15.muted and v6.muted or v14 == "bass" and v6.bass or v6.guitar
						v17.frame.BackgroundTransparency = 0.05 + 0.95 * (v16 / 0.9) ^ 2
						v17.ring.Enabled = v15.harmonic == true
					end
				end
			elseif v15.kind == "key" then
				if not (v16 < 0) then
					if v16 >= 0.55 then
						v15.piece.frame.BackgroundColor3 = v15.piece.base
						v11[k] = nil
					else
						v15.piece.frame.BackgroundColor3 = v6.keyHit:Lerp(v15.piece.base, (v16 / 0.55) ^ 2)
					end
				end
			elseif not (v16 < 0) then
				if v16 >= 0.28 then
					v15.piece.frame.BackgroundColor3 = v15.piece.base
					v11[k] = nil
				else
					v15.piece.frame.BackgroundColor3 = v6.drumHit:Lerp(v15.piece.base, v16 / 0.28)
				end
			end
		end
	end

	function v8.destroy(_)
		count4 += 1
		table.clear(v11)
		concertOverlay:Destroy()
	end

	return v8
end

return Overlay