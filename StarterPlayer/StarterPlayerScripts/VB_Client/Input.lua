local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local GuiService = game:GetService("GuiService")

local State = require(script.Parent.State)
local Play = require(script.Parent.Play)
local Audio = require(script.Parent.Audio)
local Settings = require(script.Parent.Settings)
local Theme = require(script.Parent.Theme)
local VB_Shared = require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Shared"))

local KeyCode = Enum.KeyCode
local player = State.player

local Input = {}

function Input.start(data)
	local keyMap = Play.keyMap
	local boundKeys = Play.boundKeys
	local exitGuitar

	local function onKey(_, state, input)
		local keyCode = input.KeyCode
		local isBegin = state == Enum.UserInputState.Begin
		if State.hook("strumKey", keyCode, isBegin) then return Enum.ContextActionResult.Sink end
		if keyCode == KeyCode.Space then
			Play.setHeld("mute", isBegin)
		elseif keyCode == KeyCode.LeftAlt or keyCode == KeyCode.RightAlt then
			Play.setHeld("harm", isBegin)
		elseif keyCode == KeyCode.LeftControl or keyCode == KeyCode.RightControl then
			Play.setHeld("vib", isBegin)
		elseif keyCode == KeyCode.CapsLock then
			if isBegin then Play.toggleOctave() end
		elseif keyCode == KeyCode.Backspace then
			if isBegin then exitGuitar() end
		elseif not keyMap[keyCode] or not State.strum or State.phin then
			if isBegin and keyMap[keyCode] then
				local v = UserInputService:IsKeyDown(KeyCode.LeftShift)
					or UserInputService:IsKeyDown(KeyCode.RightShift)
				local banjoKeyMap = State.banjo and Play.banjoKeyMap or State.phin and Play.phinKeyMap or keyMap
				local banjoKey = banjoKeyMap[keyCode]
				local v2 = State.instrument == "guitar"
					and not State.phin
					and State.guitarStrings == 7
					and UserInputService:IsKeyDown(KeyCode.RightShift)
					and Play.lowBKeyMap[keyCode]
				local v3 = v2 or banjoKey and banjoKey[v]
				if v3 then Play.strike(v3[1], v3[2] + State.fretShift, "k" .. keyCode.Value) end
			elseif not isBegin and keyMap[keyCode] then
				Play.release("k" .. keyCode.Value)
			end
		end
		return Enum.ContextActionResult.Sink
	end

	local controls
	local v = false
	local function findControls() -- 1 equivalent call inferred from this helper
		if controls then return controls end
		pcall(function()
			local playerScripts = player:FindFirstChild("PlayerScripts")
			local playerModule = playerScripts and playerScripts:FindFirstChild("PlayerModule")
			if playerModule then controls = require(playerModule):GetControls() end
		end)
		return controls
	end
	local function setControls(touchControlsEnabled)
		pcall(function() GuiService.TouchControlsEnabled = touchControlsEnabled end)
		local controls2 = findControls() -- inferred equivalent call

		if controls2 then
			pcall(function()
				if touchControlsEnabled then
					controls2:Enable()
				else
					controls2:Disable()
				end
			end)
		end
		v = not touchControlsEnabled
	end

	local coreGuiEnabled = true
	local enabled = true
	local function setChat(chat)
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, chat and coreGuiEnabled)
		end)
		pcall(function()
			local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
			if chatInputBarConfiguration then
				chatInputBarConfiguration.Enabled = chat and enabled
			end
		end)
	end

	local function setActive(active)
		if State.active == active then
			if not active then setControls(true) end
			return
		end
		State.active = active
		if not active then
			State.phin = false
			State.banjo = false
			State.acoustic = false
			Audio.releaseAll()
			State.hook("strumOff")
		end
		setControls(not active)
		data.gui.Enabled = active
		if active then
			pcall(function() coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat) end)
			pcall(function()
				local chatInputBarConfiguration = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
				if chatInputBarConfiguration then enabled = chatInputBarConfiguration.Enabled end
			end)
		end
		setChat(not active)

		require(game:GetService("ReplicatedStorage"):WaitForChild("VB_Hotbar")).set(not active)
		if active then
			data.setUiHidden(false)
			ContextActionService:BindActionAtPriority(
				"VB_Keys",
				onKey,
				false,
				Enum.ContextActionPriority.High.Value,
				table.unpack(boundKeys)
			)
		else
			ContextActionService:UnbindAction("VB_Keys")
			State.clickOn = false
			local held = State.held
			local held2 = State.held
			local held3 = State.held
			held.mute = false
			held2.harm = false
			held3.vib = false
			Audio.setVibrato(false)
			data.closeWindows(nil)
			Settings.flush()
		end
		data.refreshUI()
	end

	function exitGuitar()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid:UnequipTools() end
		setActive(false)
	end
	data.exitBtn.Activated:Connect(exitGuitar)
	UserInputService.WindowFocusReleased:Connect(Audio.releaseAll)

	local object = setmetatable({}, { __mode = "k" })

	local function hook(tool)
		if not (tool:IsA("Tool") and tool:GetAttribute("VB_Guitar")) or object[tool] then return end
		object[tool] = true
		local function equipped()
			State.instrument = tool:GetAttribute("VB_Instrument") or "guitar"
			State.guitarStrings = if tool:GetAttribute("VB_GuitarStrings") == 7 then 7 else 6
			State.banjo = State.instrument == "guitar" and tool:GetAttribute("VB_Banjo") == true
			State.phin = State.banjo
				or State.instrument == "guitar"
				and (tool:GetAttribute("VB_Phin") == true or tool:GetAttribute("VB_SkinId") == VB_Shared.PHIN_SKIN_ID)
			State.acoustic = State.instrument == "guitar"
				and (
					tool:GetAttribute("VB_Acoustic") == true
					or tool:GetAttribute("VB_SkinId") == VB_Shared.ACOUSTIC_SKIN_ID
				)
			State.skinId = Theme.fromTool(tool, State.instrument)
			State.rawSkinId = tool:GetAttribute("VB_SkinId")
			Audio.prepare(State.instrument)
			setActive(true)
			data.refreshUI()
		end
		tool.Equipped:Connect(equipped)
		local flag = false
		local function refreshMaterial() -- 1 equivalent call inferred from this helper
			if flag then return end
			flag = true
			task.delay(0.05, function()
				flag = false
				if player.Character and tool.Parent == player.Character then
					local skinId = Theme.fromTool(tool, State.instrument)
					if skinId ~= State.skinId then
						State.skinId = skinId
						data.refreshUI()
					end
				end
			end)
		end
		local function watchMaterial(descendant)
			if descendant:IsA("BasePart") then
				descendant:GetPropertyChangedSignal("Color"):Connect(refreshMaterial)
				if descendant:IsA("MeshPart") then
					descendant:GetPropertyChangedSignal("MeshId"):Connect(refreshMaterial)
					descendant:GetPropertyChangedSignal("TextureID"):Connect(refreshMaterial)
				end
			elseif descendant:IsA("SurfaceAppearance") then
				descendant:GetPropertyChangedSignal("ColorMapContent"):Connect(refreshMaterial)
			end
		end
		for _, descendant in ipairs(tool:GetDescendants()) do
			watchMaterial(descendant)
		end
		tool.DescendantAdded:Connect(function(descendant)
			watchMaterial(descendant)
			refreshMaterial() -- inferred equivalent call
		end)
		tool.DescendantRemoving:Connect(refreshMaterial)

		tool:GetAttributeChangedSignal("VB_SkinId"):Connect(function()
			if player.Character and tool.Parent == player.Character then equipped() end
		end)
		tool.Unequipped:Connect(function() setActive(false) end)
		if player.Character and tool.Parent == player.Character then equipped() end
	end

	local function watchBackpack(backpack)
		for _, child in ipairs(backpack:GetChildren()) do
			hook(child)
		end
		backpack.ChildAdded:Connect(hook)
	end
	for _, backpack in ipairs(player:GetChildren()) do
		if backpack:IsA("Backpack") then watchBackpack(backpack) end
	end
	player.ChildAdded:Connect(function(backpack)
		if backpack:IsA("Backpack") then watchBackpack(backpack) end
	end)

	local function onCharacter(character)
		setActive(false)
		for _, child in ipairs(character:GetChildren()) do
			hook(child)
		end
		character.ChildAdded:Connect(hook)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.Died:Connect(function() setActive(false) end)
	end
	player.CharacterAdded:Connect(onCharacter)
	player.CharacterRemoving:Connect(function()
		setActive(false)
		setControls(true)
	end)
	if player.Character then task.spawn(onCharacter, player.Character) end

	local function holdingInstrument(): boolean
		local character = player.Character
		if not character then return false end
		for _, tool in ipairs(character:GetChildren()) do
			if tool:IsA("Tool") and tool:GetAttribute("VB_Guitar") then return true end
		end
		return false
	end
	task.spawn(function()
		while true do
			task.wait(0.5)
			if State.active and not holdingInstrument() then
				setActive(false)
			elseif not State.active and v then
				setControls(true)
			elseif State.active and not v then
				setControls(false)
			end
		end
	end)
end

return Input