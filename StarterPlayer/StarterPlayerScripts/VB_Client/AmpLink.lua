local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local State = require(script.Parent.State)
local VB_Stage = require(ReplicatedStorage:WaitForChild("VB_Stage"))

local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local LocalPlayer = Players.LocalPlayer
local AmpLink = {}

if State.autoPlug == nil then State.autoPlug = false end

local VB_StageAmp
local v = {}
local lastTime = -math.huge
local v2
local valuesByKey = {}

local v3 = 0
local fn
local nowsByPrompt = {}

local function getRemote() -- 1 equivalent call inferred from this helper
	if not VB_StageAmp then VB_StageAmp = ReplicatedStorage:FindFirstChild("VB_StageAmp") end
	return VB_StageAmp
end

local function notify(text) -- 6 equivalent calls inferred from this helper
	pcall(function()
		StarterGui:SetCore("SendNotification", { Title = "Amps", Text = text, Duration = 7 })
	end)
end

local function heldInstrument()
	local character = LocalPlayer.Character
	if not character then return nil end
	for _, tool in ipairs(character:GetChildren()) do
		if tool:IsA("Tool") and (tool:GetAttribute("VB_Guitar") or tool:GetAttribute("VB_Sax")) then
			return tool
		end
	end
	return nil
end

local function rootPos() -- 3 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	return humanoidRootPart and humanoidRootPart.Position or nil
end

local function makeLabel(state)
	local VB_AmpHint = Instance.new("BillboardGui")
	VB_AmpHint.Name = "VB_AmpHint"
	VB_AmpHint.Adornee = state.part
	VB_AmpHint.Size = UDim2.fromOffset(196, 48)
	VB_AmpHint.StudsOffsetWorldSpace = Vector3.new(0, state.top - state.part.Position.Y + 1.6, 0)
	VB_AmpHint.MaxDistance = 70
	VB_AmpHint.AlwaysOnTop = false
	VB_AmpHint.LightInfluence = 0
	VB_AmpHint.ResetOnSpawn = false
	VB_AmpHint.Enabled = false
	VB_UI.sheet.link(VB_AmpHint)
	local frame = VB_UI.new("Frame", VB_AmpHint, {
		Size = UDim2.fromScale(1, 1),
		bg = "Surface",
		BackgroundTransparency = 0.08,
		radius = 12,
		line = "Line",
	})
	VB_UI.icon(frame, "bolt", 22, "Accent", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
	})
	VB_UI.text(frame, "Plug in here", "strong", {
		Position = UDim2.fromOffset(42, 5),
		Size = UDim2.new(1, -50, 0, 20),
	})
	VB_UI.text(frame, state.label .. ", stage speakers", "caption", {
		Position = UDim2.fromOffset(42, 24),
		Size = UDim2.new(1, -50, 0, 18),
		tx = "Muted",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	VB_AmpHint.Parent = LocalPlayer:WaitForChild("PlayerGui")
	state.bill = VB_AmpHint
end

local RunService = game:GetService("RunService")
local lastValue
local v4

local function makeFollow()
	local VB_AmpPlugButton = Instance.new("ScreenGui")
	VB_AmpPlugButton.Name = "VB_AmpPlugButton"
	VB_AmpPlugButton.ResetOnSpawn = false
	VB_AmpPlugButton.IgnoreGuiInset = true
	VB_AmpPlugButton.DisplayOrder = 4
	VB_AmpPlugButton:SetAttribute("VB_OwnStyle", true)
	VB_UI.sheet.link(VB_AmpPlugButton)
	local button = VB_UI.button(VB_AmpPlugButton, {
		name = "Plug",
		kind = "primary",
		icon = "bolt",
		text = "Plug in",
		size = UDim2.fromOffset(196, 52),
		props = { AnchorPoint = Vector2.new(0.5, 1), Visible = false },
	})
	button.Activated:Connect(function()
		if lastValue and fn then fn(lastValue) end
	end)
	VB_AmpPlugButton.Parent = LocalPlayer:WaitForChild("PlayerGui")
	v4 = button
	RunService.RenderStepped:Connect(function()
		local v5 = lastValue
		if not (v5 and v5.part.Parent) then
			if button.Visible then button.Visible = false end
			return
		end
		local currentCamera = workspace.CurrentCamera
		local viewportPoint, onScreen = currentCamera:WorldToViewportPoint(Vector3.new(
			v5.part.Position.X,
			v5.top + 1.6,
			v5.part.Position.Z
		))
		button.Visible = onScreen and viewportPoint.Z > 0
		button.Position = UDim2.fromOffset(viewportPoint.X, viewportPoint.Y)
	end)
end

local function scan()
	lastTime = os.clock()
	local valuesByKey2 = {}
	for _, v5 in ipairs(v) do
		valuesByKey2[v5.prompt] = v5
	end
	local v5 = {}
	for _, v6 in ipairs(VB_Stage.stages()) do
		for _, childName in ipairs(VB_Stage.INPUT_ORDER) do
			local model = v6:FindFirstChild(childName, true)
			local connectPrompt = model and model:FindFirstChild("ConnectPrompt", true)
			if
				connectPrompt
				and connectPrompt:IsA("ProximityPrompt")
				and connectPrompt.Parent
				and connectPrompt.Parent:IsA("BasePart")
			then
				local v7 = valuesByKey2[connectPrompt]
				if v7 then
					valuesByKey2[connectPrompt] = nil
				else
					local top = connectPrompt.Parent.Position.Y + connectPrompt.Parent.Size.Y / 2
					if model:IsA("Model") then
						local cframe, size = model:GetBoundingBox()
						top = cframe.Position.Y + size.Y / 2
					end
					v7 = {
						prompt = connectPrompt,
						model = model,
						part = connectPrompt.Parent,
						label = VB_Stage.INPUTS[childName].label,
						top = top,
					}
					makeLabel(v7)
				end
				v5[#v5 + 1] = v7
			end
		end
	end
	for _, v6 in pairs(valuesByKey2) do
		if v6.bill then v6.bill:Destroy() end
	end
	v = v5
end

local function isFree(p): boolean -- 3 equivalent calls inferred from this helper
	local occupantUserId = p.model:GetAttribute("OccupantUserId")
	return (occupantUserId == nil or occupantUserId == 0) and p.prompt.Parent ~= nil
end

local function reach(p) -- 4 equivalent calls inferred from this helper
	return p.prompt.MaxActivationDistance + 1.5
end

local function nearestFree(p)
	local v5
	local v6 = math.huge
	for _, v7 in ipairs(v) do
		if v7.part.Parent and isFree(v7) then -- inferred equivalent call
			local magnitude = (v7.part.Position - p).Magnitude
			if magnitude < v6 then
				v5 = v7
				v6 = magnitude
			end
		end
	end
	return v5, v6
end

local function pluggedLabel() -- 3 equivalent calls inferred from this helper
	local attribute = LocalPlayer:GetAttribute(VB_Stage.ROUTE_ATTR)
	if not attribute then return nil end
	local input = VB_Stage.INPUTS[attribute]
	return input and input.label or "AMP"
end

local function ask(p, prompt): boolean -- 4 equivalent calls inferred from this helper
	local remote = getRemote() -- inferred equivalent call
	if not remote then
		notify("The amps are not ready yet. Try again in a moment.") -- inferred equivalent call
		return false
	end
	remote:FireServer(p, prompt)
	return true
end

local v5 = {}
local v6 = {}
local function setChip(text, p, value)
	for _, v7 in ipairs(v5) do
		if v7.setAmp then
			v7.setAmp(text, p, value)
		else
			local caption = v7.btn:FindFirstChild("Caption")
			if caption then caption.Text = text end
			v7.setValue(p)
			v7.setOn(value)
		end
	end
end

local function refreshSetting() -- 1 equivalent call inferred from this helper
	for _, v7 in ipairs(v6) do
		v7()
	end
end

local function update()
	if os.clock() - lastTime > 5 then scan() end
	local v7 = heldInstrument()
	local v8 = rootPos() -- inferred equivalent call
	local v9 = pluggedLabel() -- inferred equivalent call

	local v10
	local v11 = math.huge
	if v8 then v10, v11 = nearestFree(v8) end

	local v12 = v7 ~= nil and v9 == nil and not v2 and v10 and v11 <= 16 and v10 or nil
	if v12 and not v4 then makeFollow() end
	if v12 ~= lastValue then
		lastValue = v12
		if v12 and v4 then
			VB_UI.setButton(v4, {
				text = "Plug in: " .. v12.label,
			})
		end
	end
	for _, v13 in ipairs(v) do
		if v13.bill then
			v13.bill.Enabled = v7 ~= nil and v9 == nil and isFree(v13) and v13 ~= lastValue -- inferred equivalent call
		end
	end

	if v2 and (v9 or os.clock() > v2.untilT) then v2 = nil end
	if v9 and os.clock() < v3 then
		setChip("AMP · tap again", "UNPLUG?", true)
	elseif v9 then
		setChip("AMP · " .. v9, "ON ✓", true)
	elseif v2 then
		setChip("AMP", "…", true)
	elseif v10 and v11 <= reach(v10) then -- inferred equivalent call
		setChip("AMP · " .. v10.label, "PLUG IN", true)
	else
		setChip("AMP", "OFF", false)
	end

	if not (v7 and v8) then return end

	if not State.ampTipSeen and v9 == nil and v10 and v11 <= 28 then
		State.ampTipSeen = true
		State.changed()
		notify("Amps make your guitar / bass play through the stage speakers. Stand next to one and tap AMP on your instrument screen.") -- inferred equivalent call
	end

	for k in pairs(valuesByKey) do
		local v13 = k.Parent and (k.Parent.Position - v8).Magnitude <= k.MaxActivationDistance + 4
		if not v13 then valuesByKey[k] = nil end
	end
	if State.autoPlug and v9 == nil and not v2 and v10 and v11 <= reach(v10) and not valuesByKey[v10.prompt] then -- inferred equivalent call
		local v13 = nowsByPrompt[v10.prompt]
		if not v13 or os.clock() - v13 > 6 then
			nowsByPrompt[v10.prompt] = os.clock()
			if ask("plug", v10.prompt) then -- inferred equivalent call
				v2 = { prompt = v10.prompt, untilT = os.clock() + 2 }
			end
		end
	end
end

local function currentPrompt()
	local attribute = LocalPlayer:GetAttribute(VB_Stage.ROUTE_ATTR)
	if not attribute then return nil end
	local attribute2 = LocalPlayer:GetAttribute(VB_Stage.STAGE_ATTR)
	for _, v7 in ipairs(v) do
		local stageOfInstance = VB_Stage.stageOfInstance(v7.model)
		if
			v7.model.Name == attribute
			and (attribute2 == nil or stageOfInstance and stageOfInstance.Name == attribute2)
		then
			return v7.prompt
		end
	end
	return nil
end

local function onChipTap()
	local v7 = rootPos() -- inferred equivalent call

	if pluggedLabel() then -- inferred equivalent call
		if os.clock() >= v3 then
			v3 = os.clock() + 3
			update()
			return
		end
		v3 = 0
		local v8 = currentPrompt()
		if v8 then valuesByKey[v8] = true end
		ask("unplug") -- inferred equivalent call

		return
	end
	if v2 then return end
	local v8, v9
	if v7 then v8, v9 = nearestFree(v7) end
	if v8 and v9 <= reach(v8) then -- inferred equivalent call
		if ask("plug", v8.prompt) then -- inferred equivalent call
			v2 = { prompt = v8.prompt, untilT = os.clock() + 2 }
		end
		update()
	elseif heldInstrument() then
		notify("No free amp here. Walk up to an amp on a stage or in a practice room (look for the PLUG IN sign), then click the sign or tap AMP.") -- inferred equivalent call
	end
end

fn = function(lastValue2)
	if v2 or pluggedLabel() or not isFree(lastValue2) then -- inferred equivalent call
		return
	elseif not heldInstrument() then
		notify("Hold your guitar or bass first.") -- inferred equivalent call
		return
	end

	local v7 = rootPos() -- inferred equivalent call
	if not v7 then return end
	if (lastValue2.part.Position - v7).Magnitude > reach(lastValue2) then -- inferred equivalent call
		notify("Walk up to the " .. lastValue2.label .. " first, then click the sign again.") -- inferred equivalent call
		return
	end
	if ask("plug", lastValue2.prompt) then -- inferred equivalent call
		v2 = { prompt = lastValue2.prompt, untilT = os.clock() + 2 }
	end
	update()
end

local flag = false
local function start() -- 2 equivalent calls inferred from this helper
	if flag then return end
	flag = true
	task.spawn(function()
		while true do
			local success, result = pcall(update)
			if not success then warn("[VB AmpLink] " .. tostring(result)) end
			task.wait(0.25)
		end
	end)
end

function AmpLink.bindChip(p)
	table.insert(v5, p)
	p.btn.Activated:Connect(onChipTap)
	start() -- inferred equivalent call
end

function AmpLink.setAutoPlug(autoPlug)
	State.autoPlug = autoPlug
	refreshSetting() -- inferred equivalent call

	State.changed()
	if autoPlug then
		notify("AUTO-PLUG is ON: walk up to a free amp with your guitar / bass and it plugs in.") -- inferred equivalent call
	end
end
function AmpLink.bindSetting(key)
	table.insert(v6, key)
	State.hooks.ampSetting = refreshSetting
	start() -- inferred equivalent call
end

return AmpLink