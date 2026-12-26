local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local UiKit = require(script.Parent.UiKit)

local isTap = UiKit.isTap
local Whammy = {}

Whammy.WIDTH = 84

Whammy.MODES = {
	{ "+2 OCT", 24 }, { "+1 OCT", 12 }, { "+5TH", 7 }, { "+4TH", 5 }, { "+2ND", 2 }, { "-2ND", -2 },
	{ "-4TH", -5 }, { "-5TH", -7 }, { "-1 OCT", -12 }, { "-2 OCT", -24 }, { "DIVE", -36 },
}
function Whammy.modeAt(value)
	local clamped = math.clamp(math.floor((value or 0) * (#Whammy.MODES - 1) + 0.5) + 1, 1, #Whammy.MODES)
	return Whammy.MODES[clamped], clamped
end

local pedalsById = {}
for _, pedal in ipairs(State.PEDALS) do
	if pedal.id == "whammy" or pedal.id == "wah" then pedalsById[pedal.id] = pedal end
end
local v = { "whammy", "wah" }

local v2 = {}
for _, id in ipairs(v) do
	v2[id] = { id = id, def = pedalsById[id], pos = 0, sentAt = 0, sent = -1, movedAt = 0 }
end
if v2.wah.def then v2.wah.pos = v2.wah.def.params[1].v end

local v3 = 0
local v4 = 0
local v5 = 0
local v6 = 0
local lastValue = false
local whammyLever

local function active(key) -- 9 equivalent calls inferred from this helper
	return pedalsById[key] ~= nil and State.active and Audio.pedalActive(key)
end

function Whammy.enabled()
	return active("whammy") or active("wah") -- inferred equivalent call
end

function Whammy.panelWidth()
	local v7 = if active("whammy") then 1 else 0 -- inferred equivalent call
	local v8 = v7 + (if active("wah") then 1 else 0) -- inferred equivalent call
	if v8 == 0 then return 0 end
	return v8 * Whammy.WIDTH + (v8 - 1) * 6
end

local function knob(key, key2) -- 3 equivalent calls inferred from this helper
	local v7 = pedalsById[key]
	return v7 and v7.params[key2]
end
local function whammyMode() -- 1 equivalent call inferred from this helper
	local v7 = knob("whammy", 1) -- inferred equivalent call
	return Whammy.modeAt(v7 and v7.v or 0.1)
end
local function whammyGlide() -- 1 equivalent call inferred from this helper
	local v7 = knob("whammy", 2) -- inferred equivalent call
	return v7 and math.max(0, State.pv(v7)) or 0.05
end
local function whammyWheel() -- 1 equivalent call inferred from this helper
	local v7 = knob("whammy", 3) -- inferred equivalent call
	return v7 and State.pv(v7) or 1.3
end

local function communityOpen() -- 1 equivalent call inferred from this helper
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local VB_CommunitySheets = playerGui and playerGui:FindFirstChild("VB_CommunitySheets")
	return VB_CommunitySheets ~= nil and VB_CommunitySheets.Enabled
end

local function over(wah): boolean
	if not (wah.frame and wah.frame.Visible) then return false end
	local v7 = UserInputService:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset()
	local absolutePosition = wah.frame.AbsolutePosition
	local absoluteSize = wah.frame.AbsoluteSize
	return v7.X >= absolutePosition.X
		and v7.X <= absolutePosition.X + absoluteSize.X
		and v7.Y >= absolutePosition.Y
		and v7.Y <= absolutePosition.Y + absoluteSize.Y
end

local function wheel(state, z) -- 2 equivalent calls inferred from this helper
	local v7 = z * 0.08 * (state.id == "whammy" and whammyWheel() / 1.3 or 1) -- inferred equivalent call
	state.pos = math.clamp(state.pos + v7, 0, 1)
	state.movedAt = os.clock()
end
local function onWheel(_, state, input)
	if communityOpen() then -- inferred equivalent call
		return Enum.ContextActionResult.Pass
	elseif state == Enum.UserInputState.Change then
		local v7
		if active("wah") and (over(v2.wah) or not active("whammy")) then -- inferred equivalent call
			v7 = v2.wah
		else
			v7 = v2.whammy
		end
		wheel(v7, input.Position.Z) -- inferred equivalent call
	end
	return Enum.ContextActionResult.Sink
end

local function bind(p) -- 1 equivalent call inferred from this helper
	if lastValue == p then return end
	lastValue = p
	if p then
		ContextActionService:BindActionAtPriority(
			"VB_WhammyWheel",
			onWheel,
			false,
			Enum.ContextActionPriority.High.Value + 1,
			Enum.UserInputType.MouseWheel
		)
	else
		ContextActionService:UnbindAction("VB_WhammyWheel")
	end
end

local color = Color3.fromRGB(96, 98, 104)
local color2 = Color3.fromRGB(38, 39, 43)
local color3 = Color3.fromRGB(26, 26, 28)
local function box(parent, name, size, position, backgroundColor, zIndex, vector2) -- 7 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Size = size
	frame.Position = position
	frame.AnchorPoint = vector2 or Vector2.zero
	frame.BackgroundColor3 = backgroundColor
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	frame.Parent = parent
	return frame
end
local function text(parent, name, size, position, textSize, textColor, zIndex, vector2) -- 4 equivalent calls inferred from this helper
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = size
	textLabel.Position = position
	textLabel.AnchorPoint = vector2 or Vector2.zero
	textLabel.Font = Enum.Font.GothamBlack
	textLabel.TextSize = textSize
	textLabel.TextColor3 = textColor
	textLabel.Text = name
	textLabel.ZIndex = zIndex
	textLabel.Parent = parent
	return textLabel
end

local function buildTreadle(state, whammyLever2, yOffset)
	local def = state.def
	local v8 = box( -- inferred equivalent call
		whammyLever2,
		if state.id == "wah" then "WahTreadle" else "WhammyTreadle",
		UDim2.fromOffset(Whammy.WIDTH, yOffset),
		UDim2.new(),
		Color3.new(1, 1, 1),
		4
	)
	v8.Active = true
	local uiCorner = Instance.new("UICorner", v8)
	uiCorner.CornerRadius = UDim.new(0, 12)
	local uiGradient = Instance.new("UIGradient")
	uiGradient.Color = ColorSequence.new(color, color2)
	uiGradient.Rotation = 90
	uiGradient.Parent = v8
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = Color3.fromRGB(14, 14, 16)
	uiStroke.Thickness = 2
	uiStroke.Parent = v8

	text( -- inferred equivalent call
		v8,
		def.name,
		UDim2.new(1, -8, 0, 14),
		UDim2.new(0.5, 0, 0, 5),
		12,
		def.color:Lerp(Color3.new(1, 1, 1), 0.35),
		6,
		Vector2.new(0.5, 0)
	)
	local frame = box( -- inferred equivalent call
		v8,
		"Readout",
		UDim2.new(1, -14, 0, 15),
		UDim2.new(0.5, 0, 0, 20),
		Color3.fromRGB(16, 6, 6),
		5,
		Vector2.new(0.5, 0)
	)
	local uiCorner_2 = Instance.new("UICorner", frame)
	uiCorner_2.CornerRadius = UDim.new(0, 4)
	state.readout = text(frame, "", UDim2.fromScale(1, 1), UDim2.new(), 11, Color3.fromRGB(255, 70, 50), 6) -- inferred equivalent call
	state.readout.Font = Enum.Font.Code

	local well = box( -- inferred equivalent call
		v8,
		"Well",
		UDim2.new(1, -16, 1, -70),
		UDim2.new(0.5, 0, 0, 50),
		Color3.fromRGB(12, 12, 14),
		5,
		Vector2.new(0.5, 0)
	)
	local uiCorner_3 = Instance.new("UICorner", well)
	uiCorner_3.CornerRadius = UDim.new(0, 8)
	local v9 = box(well, "Plate", UDim2.new(1, -6, 1, -6), UDim2.fromOffset(3, 3), Color3.new(1, 1, 1), 6) -- inferred equivalent call
	local uiCorner_4 = Instance.new("UICorner", v9)
	uiCorner_4.CornerRadius = UDim.new(0, 7)
	local uiGradient2 = Instance.new("UIGradient")
	uiGradient2.Rotation = 90
	uiGradient2.Parent = v9
	state.plateGrad = uiGradient2
	local parent = box(v9, "Grip", UDim2.new(1, -14, 1, -16), UDim2.fromOffset(7, 8), color3, 7) -- inferred equivalent call
	local uiCorner_5 = Instance.new("UICorner", parent)
	uiCorner_5.CornerRadius = UDim.new(0, 5)
	for i = 1, 9 do
		local frame2 = box( -- inferred equivalent call
			parent,
			"Rib",
			UDim2.new(1, -8, 0, 2),
			UDim2.new(0.5, 0, i / 10, 0),
			Color3.fromRGB(58, 58, 62),
			8,
			Vector2.new(0.5, 0.5)
		)
		frame2.BackgroundTransparency = 0.2
	end

	state.marker = box( -- inferred equivalent call
		well,
		"Foot",
		UDim2.new(1, 4, 0, 4),
		UDim2.new(0.5, 0, 0.5, 0),
		Color3.fromRGB(255, 196, 80),
		9,
		Vector2.new(0.5, 0.5)
	)
	local uiCorner_6 = Instance.new("UICorner", state.marker)
	uiCorner_6.CornerRadius = UDim.new(0, 2)
	text( -- inferred equivalent call
		v8,
		"TOE",
		UDim2.new(1, 0, 0, 10),
		UDim2.new(0.5, 0, 0, 42),
		9,
		Color3.fromRGB(190, 190, 196),
		6,
		Vector2.new(0.5, 0.5)
	)
	text( -- inferred equivalent call
		v8,
		"HEEL",
		UDim2.new(1, 0, 0, 12),
		UDim2.new(0.5, 0, 1, -10),
		9,
		Color3.fromRGB(190, 190, 196),
		6,
		Vector2.new(0.5, 0.5)
	)
	state.frame = v8
	state.well = well
	state.plate = v9

	local function posAt(y) -- 2 equivalent calls inferred from this helper
		local y2 = well.AbsolutePosition.Y
		local y3 = well.AbsoluteSize.Y
		if y3 <= 0 then return state.pos end
		return math.clamp((y2 + y3 - y) / y3, 0, 1)
	end
	v8.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			wheel(state, input.Position.Z) -- inferred equivalent call
		end
	end)
	v8.InputBegan:Connect(function(input)
		if not isTap(input.UserInputType) then return end
		if state.dragOwner ~= nil and UiKit.ownerAlive(state.dragOwner) then return end
		state.dragOwner = UiKit.ownerKey(input)
		state.pos = posAt(input.Position.Y) -- inferred equivalent call
		state.movedAt = os.clock()
	end)
	UserInputService.InputChanged:Connect(function(input)
		if state.dragOwner == nil or not UiKit.ownsMove(state.dragOwner, input) then return end
		state.pos = posAt(input.Position.Y) -- inferred equivalent call
		state.movedAt = os.clock()
	end)
	UserInputService.InputEnded:Connect(function(input)
		if UiKit.ownsEnd(state.dragOwner, input) then state.dragOwner = nil end
	end)
end

function Whammy.build(parent, yOffset, yOffset2)
	whammyLever = Instance.new("Frame")
	whammyLever.Name = "WhammyLever"
	whammyLever.BackgroundTransparency = 1
	whammyLever.Position = UDim2.new(1, -Whammy.WIDTH, 0, yOffset)
	whammyLever.Size = UDim2.fromOffset(Whammy.WIDTH, yOffset2)
	whammyLever.Visible = false
	whammyLever.ZIndex = 4
	whammyLever.Parent = parent
	for _, v7 in ipairs(v) do
		if v2[v7].def then buildTreadle(v2[v7], whammyLever, yOffset2) end
	end
	return whammyLever
end

local VB_Whammy = ReplicatedStorage:WaitForChild("VB_Whammy")
local VB_Wah = ReplicatedStorage:WaitForChild("VB_Wah")
local function sendWhammy(p) -- 2 equivalent calls inferred from this helper
	VB_Whammy:FireServer(math.clamp(math.floor(p * 10 + 0.5), -360, 360))
end

local function paint(data, visible, text2)
	if not data.frame then return end
	data.frame.Visible = visible
	if not visible then return end
	data.marker.Position = UDim2.new(0.5, 0, 1 - data.pos, 0)

	local color4 = data.def.color
	local lerped = color4:Lerp(Color3.new(1, 1, 1), 0.25)
	local lerped2 = color4:Lerp(Color3.new(0, 0, 0), 0.55)
	data.plateGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, data.pos > 0.5 and lerped or lerped2),
		ColorSequenceKeypoint.new(0.5, color4),
		ColorSequenceKeypoint.new(1, data.pos > 0.5 and lerped2 or lerped),
	})
	data.plateGrad.Offset = Vector2.new(0, (0.5 - data.pos) * 0.3)
	data.readout.Text = text2
end

RunService.Heartbeat:Connect(function(dt)
	local visible = active("whammy") -- inferred equivalent call
	local visible2 = active("wah") -- inferred equivalent call
	local visible3 = visible or visible2
	bind(visible3) -- inferred equivalent call

	if whammyLever then
		whammyLever.Visible = visible3
		local panelWidth = Whammy.panelWidth()
		if panelWidth > 0 then
			whammyLever.Size = UDim2.fromOffset(panelWidth, whammyLever.Size.Y.Offset)
			whammyLever.Position = UDim2.new(1, -panelWidth, 0, whammyLever.Position.Y.Offset)
			local total = 0
			for _, v7 in ipairs(v) do
				local v8 = v2[v7]
				if v8.frame and active(v7) then -- inferred equivalent call
					v8.frame.Position = UDim2.fromOffset(total, 0)
					total += Whammy.WIDTH + 6
				end
			end
		end
	end

	local v7 = whammyMode() -- inferred equivalent call
	local v8 = visible and v2.whammy.pos * v7[2] or 0

	local v9 = whammyGlide() -- inferred equivalent call
	if v9 <= 0.001 then
		v3 = v8
	else
		v3 += (v8 - v3) * (1 - math.exp(-dt / v9))
	end
	if math.abs(v3 - v8) < 0.01 then v3 = v8 end
	Audio.setBend(Players.LocalPlayer.UserId, v3)
	paint(v2.whammy, visible, visible and v7[1] .. (math.abs(v3) >= 0.05 and string.format(" %+.1f", v3) or "") or "")
	local now = os.clock()
	if math.abs(v3 - v4) >= 0.05 and now - v5 >= 0.05 then
		v4 = v3
		v5 = now
		sendWhammy(v3) -- inferred equivalent call
	elseif v3 == 0 and v4 ~= 0 then
		v4 = 0
		v5 = now
		v6 = 2
		VB_Whammy:FireServer(0)
	elseif v3 == 0 and v6 > 0 and now - v5 >= 0.1 then
		v6 -= 1
		v5 = now
		VB_Whammy:FireServer(0)
	elseif v3 ~= 0 and now - v5 >= 0.4 then
		v5 = now
		sendWhammy(v3) -- inferred equivalent call
	end

	local wah = v2.wah
	if wah.def then
		local param = wah.def.params[1]
		if wah.dragOwner == nil and now - wah.movedAt > 0.6 and math.abs(param.v - wah.pos) > 0.001 then
			wah.pos = param.v
		end
		if visible2 and math.abs(param.v - wah.pos) > 0.001 then
			param.v = wah.pos
			Audio.setParam(wah.def, param)
			if param.ui then
				param.ui.knob.Rotation = -135 + 270 * param.v
			end
			wah.dirty = true
		end
		local sent = math.floor(wah.pos * 100 + 0.5)
		if visible2 and sent ~= wah.sent and now - wah.sentAt >= 0.05 then
			wah.sent = sent
			wah.sentAt = now
			VB_Wah:FireServer(sent)
		end
		if wah.dirty and wah.dragOwner == nil and now - wah.movedAt > 0.6 then
			wah.dirty = false
			local success, pedalBoard = pcall(require, script.Parent.PedalBoard)
			if success and param.ui then
				pedalBoard.setKnob(wah.def, param, param.ui, param.v)
			else
				State.pedalsDirty = true
				State.changed()
			end
			VB_Wah:FireServer(sent)
		end
		paint(wah, visible2, wah.pos < 0.2 and "HEEL" or wah.pos > 0.8 and "TOE" or sent .. "%")
	end

	local parent = whammyLever and whammyLever.Parent
	if parent then
		for _, frame in ipairs(parent:GetChildren()) do
			if
				(
					frame.Name == "BassNeck"
					or frame.Name == "GuitarNeck"
					or frame.Name == "PhinNeck"
					or frame.Name == "BanjoNeck"
				)
				and frame:IsA("Frame")
			then
				local udim = UDim2.new(1, -92 - (visible3 and Whammy.panelWidth() + 8 or 0), 0, frame.Size.Y.Offset)
				if frame.Size ~= udim then frame.Size = udim end
			end
		end
	end
end)

return Whammy