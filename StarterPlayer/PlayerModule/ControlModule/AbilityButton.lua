local Players = game:GetService("Players")
local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local userFlag = flagUtil.getUserFlag("UserAbilitiesUserInterfaceD")
local AvatarAbilitiesInterface = require(script.Parent:WaitForChild("AvatarAbilitiesInterface"))
local v = AvatarAbilitiesInterface.get(Players.LocalPlayer)

local AbilityButton = {}

function AbilityButton.create(data, p, data2, parent, p2, p3, p4)
	local buttonAssetId = "rbxassetid://136780077406114"
	local buttonPressedAssetId = "rbxassetid://76895455502876"
	local buttonInvalidAssetId
	local v2 = false
	local lastValue = false
	if data2.ButtonAssetId then
		buttonAssetId = data2.ButtonAssetId
	end
	if data2.ButtonPressedAssetId then
		buttonPressedAssetId = data2.ButtonPressedAssetId
	end
	if data2.ButtonInvalidAssetId then
		buttonInvalidAssetId = data2.ButtonInvalidAssetId
	end

	local imageButton = Instance.new("ImageButton")
	imageButton.Name = p .. "Button"
	imageButton.Visible = false
	imageButton.BackgroundTransparency = 1
	imageButton.Image = buttonAssetId
	imageButton.Parent = data.parentUIFrame

	for _, inputBinding in parent:GetChildren() do
		if string.find(inputBinding.Name, "Touch") and inputBinding:IsA("InputBinding") then
			inputBinding.UIButton = imageButton
			break
		end
	end

	local function ResizeButton()
		local v3 = math.min(data.parentUIFrame.AbsoluteSize.x, data.parentUIFrame.AbsoluteSize.y)
		local small = v3 <= 500 and p2.small or p2.large

		local v4 = small[1]
		local v5 = small[2]
		local v6 = small[3]

		local v7 = -v5 - v4

		imageButton.Size = UDim2.fromOffset(v4, v4)

		if p3 then
			imageButton.Position = UDim2.new(1, v7, 0, v6)
		else
			local v8 = -v6 - v4
			imageButton.Position = UDim2.new(1, v7, 1, v8)
		end
	end

	ResizeButton()

	local connections = {}
	table.insert(connections, data.parentUIFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(ResizeButton))

	local function UpdateButtonState()
		if imageButton.Parent == nil then
			return
		end
		if userFlag then
			local abilityUIState = v:GetAbilityUIState(p)
			local v3 = v2 or lastValue
			local v4 = abilityUIState == 0
			imageButton.Visible = data.enabled and parent.Enabled and (p4 or not v4)

			if imageButton.Visible then
				if abilityUIState == 1 or v4 then
					if buttonInvalidAssetId then
						imageButton.Image = buttonInvalidAssetId
						imageButton.ImageTransparency = 0
					else
						imageButton.Image = buttonAssetId
						imageButton.ImageTransparency = 0.6
					end
				else
					if abilityUIState == 3 or v3 then
						imageButton.Image = buttonPressedAssetId
					else
						imageButton.Image = buttonAssetId
					end

					imageButton.ImageTransparency = 0
				end
			end
		else
			local abilityValid = v:GetAbilityValid(p)
			local abilityActive = v:GetAbilityActive(p)
			local v3 = v2 or lastValue
			imageButton.Visible = data.enabled and parent.Enabled

			if imageButton.Visible then
				if abilityActive or v3 and abilityValid then
					imageButton.Image = buttonPressedAssetId
					imageButton.ImageTransparency = 0
				elseif abilityValid then
					imageButton.Image = buttonAssetId
					imageButton.ImageTransparency = 0
				elseif buttonInvalidAssetId then
					imageButton.Image = buttonInvalidAssetId
					imageButton.ImageTransparency = 0
				else
					imageButton.Image = buttonAssetId
					imageButton.ImageTransparency = 0.6
				end
			end
		end
	end
	UpdateButtonState()

	local function FireSelectionActivation(p5) -- 1 equivalent call inferred from this helper
		local selectionActivateBinding = parent:FindFirstChild("SelectionActivateBinding")
		if not selectionActivateBinding then
			selectionActivateBinding = Instance.new("InputBinding")
			selectionActivateBinding.Name = "SelectionActivateBinding"
			selectionActivateBinding.Type = Enum.InputBindingType.Scriptable
			selectionActivateBinding.Parent = parent
		end
		selectionActivateBinding:Fire(p5)
	end

	imageButton.MouseButton1Down:Connect(function()
		v2 = true
		UpdateButtonState()
	end)

	imageButton.MouseButton1Up:Connect(function()
		v2 = false
		UpdateButtonState()
	end)

	imageButton.MouseLeave:Connect(function()
		v2 = false
		UpdateButtonState()
	end)

	if userFlag then
		table.insert(
			connections,
			v:GetAbilityUIStateChangedSignal(p):Connect(UpdateButtonState)
		)
	else
		table.insert(
			connections,
			v:GetAbilityActiveChangedSignal(p):Connect(UpdateButtonState)
		)

		table.insert(
			connections,
			v:GetAbilityValidChangedSignal(p):Connect(UpdateButtonState)
		)
	end

	table.insert(connections, data.enabledChangedEvent.Event:Connect(UpdateButtonState))
	table.insert(connections, parent:GetPropertyChangedSignal("Enabled"):Connect(UpdateButtonState))

	imageButton.Destroying:Connect(function()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end)

	local v3 = {
		instance = imageButton,
	}

	function v3:Destroy()
		imageButton:Destroy()
	end

	function v3.SetSelectionPressed(_, p5)
		if lastValue == p5 then
			return
		end
		lastValue = p5
		FireSelectionActivation(p5) -- inferred equivalent call

		UpdateButtonState()
	end

	return v3
end

return AbilityButton