local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local State = require(script.Parent.State)
local VB_Shared = require(ReplicatedStorage:WaitForChild("VB_Shared"))
local Audio = require(script.Parent.Audio)
local Play = require(script.Parent.Play)
local UiKit = require(script.Parent.UiKit)
local VB_SheetsBus = require(ReplicatedStorage:WaitForChild("VB_SheetsBus"))

local Bend = {}

local v = {
	[Enum.KeyCode.Up] = 2,
	[Enum.KeyCode.Right] = 1,
	[Enum.KeyCode.Down] = 1.5,
	[Enum.KeyCode.Left] = 0.5,
}

local values = {}
local v2 = 0
local lastTime = -1
local v3
local v4 = {}
Bend.mode = false

local function maxBend(): number -- 3 equivalent calls inferred from this helper
	return if State.instrument == "bass" then 1 else 3
end

local function noteHeld(): boolean
	for k in pairs(Play.holding or {}) do
		local v5 = type(k) == "string" and tonumber(k:match("^k(%d+)$"))
		if not v5 then return true end
		local success, result = pcall(function()
			return UserInputService:IsKeyDown(Enum.KeyCode:FromValue(v5))
		end)
		if success and result then return true end
		Play.holding[k] = nil
	end
	return false
end
local v5
local function whammyOwnsWheel() -- 1 equivalent call inferred from this helper
	if not v5 then
		local success, whammy = pcall(require, script.Parent:FindFirstChild("Whammy"))
		v5 = success and whammy or false
	end
	return v5 and v5.enabled and v5.enabled() or false
end

local function onKeys(_, state, input)
	values[input.KeyCode] = state == Enum.UserInputState.Begin or nil
	return Enum.ContextActionResult.Sink
end
local function onWheel(_, state, input)
	if not (Bend.mode or noteHeld()) then
		return Enum.ContextActionResult.Pass
	elseif whammyOwnsWheel() then -- inferred equivalent call
		return Enum.ContextActionResult.Pass
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local VB_CommunitySheets = playerGui and playerGui:FindFirstChild("VB_CommunitySheets")
	if VB_CommunitySheets and VB_CommunitySheets.Enabled then
		return Enum.ContextActionResult.Pass
	end
	if state == Enum.UserInputState.Change then
		v2 = math.clamp(v2 + input.Position.Z * 0.25, 0, maxBend()) -- inferred equivalent call
		lastTime = os.clock()
	end
	return Enum.ContextActionResult.Sink
end
local lastValue = false
local function bind(active)
	if lastValue == active then return end
	lastValue = active
	if active then
		ContextActionService:BindActionAtPriority(
			"VB_BendKeys",
			onKeys,
			false,
			Enum.ContextActionPriority.High.Value + 2,
			Enum.KeyCode.Up,
			Enum.KeyCode.Right,
			Enum.KeyCode.Down,
			Enum.KeyCode.Left
		)
		ContextActionService:BindActionAtPriority(
			"VB_BendWheel",
			onWheel,
			false,
			Enum.ContextActionPriority.High.Value + 2,
			Enum.UserInputType.MouseWheel
		)
	else
		ContextActionService:UnbindAction("VB_BendKeys")
		ContextActionService:UnbindAction("VB_BendWheel")
		values = {}
		v2 = 0
	end
end

function Bend.keyTouch(input, uiRow, fret)
	if not (Bend.mode and UiKit.isTap(input.UserInputType)) then return end
	local row = uiRow
	if State.instrument == "bass" and not State.phin then
		row = VB_Shared.BASS.rowFromUi(State.bassStrings or 4, uiRow)
		if not row then return end
	end
	v3 = { input = input, startY = input.Position.Y, row = row, uiRow = uiRow, fret = fret, semis = 0 }
end

function Bend.blocks(): boolean
	if not (Bend.mode and v3) then return false end
	local userInputState = v3.input.UserInputState
	if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
		v3 = nil
		return false
	end
	return true
end
local function isSlideInput(input)
	if not v3 then return false end
	if input == v3.input then return true end
	local isMouseButton1 = v3.input.UserInputType == Enum.UserInputType.MouseButton1
	return isMouseButton1
		and (
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.MouseButton1
		)
end
UserInputService.InputChanged:Connect(function(input)
	local v6

	if v3 then
		v6 = input == v3.input
			or v3.input.UserInputType == Enum.UserInputType.MouseButton1
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
	else
		v6 = false
	end

	if v6 then
		local semis = math.clamp((v3.startY - input.Position.Y) / 42, 0, maxBend()) -- inferred equivalent call
		local v7 = math.floor(semis * 2 + 0.5) / 2
		if math.abs(semis - v7) < 0.18 then semis = v7 end
		v3.semis = semis
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local v6

	if v3 then
		v6 = input == v3.input
			or v3.input.UserInputType == Enum.UserInputType.MouseButton1
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
	else
		v6 = false
	end

	if v6 and input.UserInputType ~= Enum.UserInputType.MouseMovement then
		v3 = nil
	end
	for k, v7 in pairs(v4) do
		if UiKit.ownsEnd(v7, input) then v4[k] = nil end
	end
end)

function Bend.build(parent)
	local button = UiKit.button({
		parent = parent,
		name = "BendMode",
		text = "BEND",
		pos = UDim2.fromOffset(0, 192),
		size = UDim2.fromOffset(84, 58),
		z = 2,
	})
	button.btn.Activated:Connect(function()
		Bend.mode = not Bend.mode
		button.setOn(Bend.mode)
	end)
	button.setOn(false)
	local v6 = {}
	local function holdButton(name, text, xOffset, amount)
		local button2 = UiKit.button({
			parent = parent,
			name = name,
			text = text,
			pos = UDim2.fromOffset(xOffset, 256),
			size = UDim2.fromOffset(40, 48),
			z = 2,
		})
		button2.btn.InputBegan:Connect(function(input)
			if not (UiKit.isTap(input.UserInputType) and UiKit.isFreshTap(input)) then return end
			v4[amount] = UiKit.ownerKey(input)
		end)
		local v7 = #v6 + 1
		v6[v7] = { b = button2, amount = amount, shown = nil }
	end
	holdButton("BendHalf", "½", 0, 1)
	holdButton("BendWhole", "1", 44, 2)
	RunService.Heartbeat:Connect(function()
		for _, v7 in ipairs(v6) do
			local shown = v4[v7.amount] ~= nil
			if v7.shown ~= shown then
				v7.shown = shown
				v7.b.setOn(shown)
			end
		end
	end)
end

local v6 = {}
local v7 = 0
local v8
function Bend.addNeck(board, strings, cells)
	if board and strings and cells then
		v6[#v6 + 1] = { board = board, strings = strings, cells = cells, segs = {} }
	end
end
local function seg(p, key) -- 2 equivalent calls inferred from this helper
	local v9 = p.segs[key]
	if not v9 then
		v9 = Instance.new("Frame")
		v9.Name = "BentString" .. key
		v9.BorderSizePixel = 0
		v9.AnchorPoint = Vector2.new(0.5, 0.5)
		v9.Parent = p.board
		p.segs[key] = v9
	end
	return v9
end
local function unbend() -- 2 equivalent calls inferred from this helper
	if not v8 then return end
	v8.s.frame.BackgroundTransparency = 0
	for _, seg2 in ipairs(v8.n.segs) do
		seg2.Visible = false
	end
	v8 = nil
end
local function drawBend(uiRow, fret, p)
	local v9, str, v10
	for _, v11 in ipairs(v6) do
		local layerCollector = v11.board:FindFirstAncestorWhichIsA("LayerCollector")
		local v12 = v11.cells[uiRow] and v11.cells[uiRow][fret - State.fretShift]
		if v12 and v11.strings[uiRow] and v11.board.Visible and (not layerCollector or layerCollector.Enabled) then
			v9 = v11
			str = v11.strings[uiRow]
			v10 = v12
		end
	end
	if v8 and (v8.n ~= v9 or v8.s ~= str) then
		unbend() -- inferred equivalent call
	end
	if not v9 or p < 0.02 then
		unbend() -- inferred equivalent call
		return
	end
	local absolutePosition = v9.board.AbsolutePosition
	local absoluteSize = v9.board.AbsoluteSize
	local btn = v10.btn or v10.glow.Parent
	if absoluteSize.X < 1 or absoluteSize.Y < 1 or not btn then return end
	v8 = { n = v9, s = str }
	local x = absoluteSize.X
	local y = absoluteSize.Y
	local v11 = btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2 - absolutePosition.X
	local v12 = str.frame.Position.Y.Scale * y
	local v13 = (v12 < y / 2 and 1 or -1) * btn.AbsoluteSize.Y * 0.9 * p / 2
	local backgroundColor3 = str.frame.BackgroundColor3
	local offset = str.frame.Size.Y.Offset
	local zIndex = str.frame.ZIndex
	local function place(p2, p3, p4, p5, p6)
		local dx = p5 - p3
		local dy = p6 - p4
		p2.Size = UDim2.new(math.sqrt(dx * dx + dy * dy) / x, 2, 0, offset)
		p2.Position = UDim2.fromScale((p3 + p5) / 2 / x, (p4 + p6) / 2 / y)
		p2.Rotation = math.deg(math.atan2(dy, dx))
		p2.BackgroundColor3 = backgroundColor3
		p2.ZIndex = zIndex
		p2.Visible = true
	end
	str.frame.BackgroundTransparency = 1
	place(seg(v9, 1), 0, v12, v11, v12 + v13) -- inferred equivalent call
	place(seg(v9, 2), v11, v12 + v13, x, v12) -- inferred equivalent call
end

local v9 = {}
local VB_Bend = ReplicatedStorage:WaitForChild("VB_Bend", 20)
if VB_Bend then
	VB_Bend.OnClientEvent:Connect(function(value, value2, value3)
		if
			typeof(value) ~= "number"
			or typeof(value2) ~= "number"
			or typeof(value3) ~= "number"
			or value == Players.LocalPlayer.UserId
		then
			return
		end
		local owner = value .. "_"
		local v10 = math.clamp(value3, 0, 30) / 10
		Audio.setStringBend(owner, value2, v10)
		v9[value .. "|" .. value2] = v10 > 0 and { owner = owner, row = value2, at = os.clock() } or nil
	end)
end

local lastRow
local v10 = 0
local v11 = 0
local v12 = 0
local lastRow2
local function send(p, p2) -- 5 equivalent calls inferred from this helper
	local v13 = (math.floor)(p2 * 10 + 0.5)
	if VB_Bend then VB_Bend:FireServer(p, v13) end
	if VB_SheetsBus.bend then VB_SheetsBus.bend(p, v13) end
end
local v13 = 0
local noteAt = 0
RunService.Heartbeat:Connect(function(_)
	local now = os.clock()
	for k, v14 in pairs(v9) do
		if now - v14.at > 1.5 then
			Audio.setStringBend(v14.owner, v14.row, 0)
			v9[k] = nil
		end
	end

	local active = State.active == true
	bind(active)
	local v14 = 0
	if active then
		local total = 0
		for k in pairs(values) do
			total += v[k] or 0
		end
		v14 = total
		for k in pairs(v4) do
			v14 = math.max(v14, k)
		end
		if Play.noteAt ~= noteAt then
			noteAt = Play.noteAt
			if Play.noteAt - lastTime > 0.12 then v2 = 0 end
		end
		if now - lastTime > 0.35 and not noteHeld() then v2 = math.max(0, v2 - 0.25) end
		v14 = math.max(v14, v2)
		if v3 then v14 = math.max(v14, v3.semis) end
		v14 = math.min(v14, maxBend()) -- inferred equivalent call
	else
		v3 = nil
		v4 = {}
	end
	local row = v3 and v3.row or Play.lastRow or 1
	if lastRow2 and lastRow2 ~= row then
		Audio.setStringBend("me", lastRow2, 0)
		if v10 > 0 then
			send(lastRow2, 0) -- inferred equivalent call
		end
	end
	lastRow2 = row
	if v14 > 0 or v13 > 0 then Audio.setStringBend("me", row, v14) end
	v13 = v14
	v7 = Audio.stringBendNow and Audio.stringBendNow("me", row) or v14
	local uiRow = v3 and v3.uiRow or Play.lastUiRow
	local fret = v3 and v3.fret or Play.lastFret
	if uiRow and fret and (v7 >= 0.02 or v8) then drawBend(uiRow, fret, v7) end
	if v14 == 0 and v10 == 0 and v12 == 0 then return end

	if math.abs(v14 - v10) >= 0.05 and now - v11 >= 0.05 or v14 > 0 and lastRow ~= row then
		lastRow = row
		v10 = v14
		v11 = now
		send(row, v14) -- inferred equivalent call

		v12 = if v14 == 0 then 2 else 0
	elseif v14 == 0 and v10 ~= 0 then
		v10 = 0
		v11 = now
		v12 = 2
		send(row, 0) -- inferred equivalent call
	elseif v14 == 0 and v12 > 0 and now - v11 >= 0.1 then
		v12 -= 1
		v11 = now
		send(row, 0) -- inferred equivalent call
	elseif v14 > 0 and now - v11 >= 0.4 then
		v11 = now
		send(row, v14) -- inferred equivalent call
	end
end)

return Bend