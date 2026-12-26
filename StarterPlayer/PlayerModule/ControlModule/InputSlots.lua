local CommonUtils = require(script.Parent.Parent:WaitForChild("CommonUtils"))
local flagUtil = CommonUtils.get("FlagUtil")
local StarterPlayer = game:GetService("StarterPlayer")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local InputReplication = require(script.Parent:WaitForChild("InputReplication"))
local AvatarAbilitiesInterface = require(script.Parent:WaitForChild("AvatarAbilitiesInterface"))
local v = AvatarAbilitiesInterface.get(Players.LocalPlayer)
local v2 = flagUtil.getUserFlag("UserPlayerScriptsPlayerControlState2")
	or flagUtil.getUserFlag("UserPlayerScriptsPlayerControlState2GA")
local userFlag = flagUtil.getUserFlag("UserAbilitiesUserInterfaceB")
local userFlag2 = flagUtil.getUserFlag("UserPSUseBindToAnimation")
local v3

if userFlag then
	v3 = "ControlState"
else
	v3 = "PlayerControlState"
end

local InputSlots = {}
InputSlots.__index = InputSlots

local slotMap = {}
local abilitiesInOverflow = {}
local valuesByKey = {}
local count = 0
local children = ({})
local v4 = ({})
local children2 = ({})
local bindableEvent = Instance.new("BindableEvent")
local overflowScrollIndex = 0
local bindableEvent2 = Instance.new("BindableEvent")

local function shallow_equal(items, clone): boolean -- 2 equivalent calls inferred from this helper
	if items == clone then
		return true
	end
	for k, item in items do
		if clone[k] ~= item then
			return false
		end
	end
	for k, _ in clone do
		if items[k] == nil then
			return false
		end
	end
	return true
end

local function findInSparseTable(items, value) -- 3 equivalent calls inferred from this helper
	for k, item in items do
		if item == value then
			return k
		end
	end
	return nil
end

local v5 = { "ButtonAssetId", "ButtonPressedAssetId", "ButtonInvalidAssetId" }

local function updateAbilityActionMetadata()
	for i = 1, 11 do
		local v6 = children[i]
		if v6 then
			local v7 = slotMap[i]
			local enabled = v7 ~= nil and v7 ~= ""
			local displayName = if enabled then v7 else ""

			if enabled then
				local abilityDisplayName = v:GetAbilityDisplayName(v7)
				if type(abilityDisplayName) == "string" and abilityDisplayName ~= "" then
					displayName = abilityDisplayName
				end
			end
			local v8

			if enabled then v8 = v:GetAbilityConfig(v7) end

			local function updateAction(instance)
				instance.Enabled = enabled
				instance.DisplayName = displayName

				for _, attributeName in v5 do
					local v9

					if v8 then v9 = v8[attributeName] end
					instance:SetAttribute(attributeName, if type(v9) == "string" then v9 else "")
				end
			end

			updateAction(v6)
			local v9 = v4[i]
			if v9 and v9 ~= v6 then
				updateAction(v9)
			end
		end
	end
end

function InputSlots.GetNumAbilitySlots(): number
	return 11
end

function InputSlots.GetNumOverflowSlots(): number
	return 3
end

function InputSlots.getOverflowScrollIndex()
	return overflowScrollIndex
end

function InputSlots.setOverflowScrollIndex(overflowScrollIndex2)
	local v6 = overflowScrollIndex
	overflowScrollIndex = math.max(0, math.min(#abilitiesInOverflow - 3, overflowScrollIndex2))
	if overflowScrollIndex ~= v6 then
		bindableEvent2:Fire()
	end
end

function InputSlots.getScrollIndexChangedEvent()
	return bindableEvent2.Event
end

function InputSlots.setupSlotActions(instance, p, object)
	local function getAbilityAction(heldAbility)
		if not heldAbility then
			return nil
		end
		local inputContexts

		if not v2 or p then
			inputContexts = instance:FindFirstChild("InputContexts")
		else
			inputContexts = script.Parent.Parent:FindFirstChild("InputContexts")
		end
		if not inputContexts then
			return nil
		end
		local characterContext = inputContexts:FindFirstChild("CharacterContext")
		if not characterContext then
			return nil
		end

		local child = characterContext:FindFirstChild(heldAbility .. "Action")
		return child
	end

	if not v2 then
		if userFlag2 then
			RunService:BindToAnimation(function(_)
				if v:isEnabled() then
					InputReplication.FireCustomInputs(instance)
					InputReplication.SendInputToCCLCharacter(instance)
				end
			end, Enum.StepFrequency.Hz60)
		else
			RunService:BindToSimulation(function(_)
				if v:isEnabled() then
					InputReplication.FireCustomInputs(instance)
					InputReplication.SendInputToCCLCharacter(instance)
				end
			end, Enum.StepFrequency.Hz60)
		end
	end

	local v6 = {}

	local function updateSlotMap()
		local clone = table.clone(slotMap)
		local clone2 = table.clone(abilitiesInOverflow)
		local abilities = v:GetAbilities()

		local count2 = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then 7 else 11

		for k, v7 in slotMap do
			if not findInSparseTable(abilities, v7) or count2 < k then -- inferred equivalent call
				slotMap[k] = nil
			end
		end

		abilitiesInOverflow = {}

		local abilities2 = {}

		for _, ability in abilities do
			if not findInSparseTable(slotMap, ability) then -- inferred equivalent call
				table.insert(abilities2, ability)
			end
		end

		local abilitySlotConflictFifo = StarterPlayer:FindFirstChild("AbilitySlotConflictFifo")
		local value = abilitySlotConflictFifo ~= nil
			and abilitySlotConflictFifo:IsA("BoolValue")
			and abilitySlotConflictFifo.Value

		for _, v7 in abilities2 do
			local abilityConfig = v:GetAbilityConfig(v7)
			if abilityConfig then
				local slot = tonumber(abilityConfig.Slot)
				if slot > 0 then
					local v8 = slotMap[slot]
					local v9 = not findInSparseTable(clone, v7) and not table.find(clone2, v7) -- inferred equivalent call
					if slot <= count2 and not v8 then
						slotMap[slot] = v7
					elseif slot <= count2 and value and v9 then
						table.insert(abilitiesInOverflow, v8)
						slotMap[slot] = v7
					else
						table.insert(abilitiesInOverflow, v7)
					end
				end
			end
		end

		for _, v7 in abilities2 do
			local abilityConfig = v:GetAbilityConfig(v7)
			if abilityConfig then
				local slot = tonumber(abilityConfig.Slot)
				if slot == 0 then
					local v8 = v6[v7]
					if v8 then
						if v8 <= count2 and not slotMap[v8] then
							slotMap[v8] = v7
						else
							table.insert(abilitiesInOverflow, v7)
						end
					else
						local found = -1
						for i = 1, count2 do
							if not slotMap[i] then
								found = i
								break
							end
						end
						if found ~= -1 then
							slotMap[found] = v7
							v6[v7] = found
						else
							table.insert(abilitiesInOverflow, v7)
						end
					end
				end
			end
		end

		local set = {}
		for _, v7 in abilitiesInOverflow do
			set[v7] = true
			if valuesByKey[v7] == nil then
				count += 1
				valuesByKey[v7] = count
			end
		end
		for k in valuesByKey do
			if not set[k] then
				valuesByKey[k] = nil
			end
		end
		table.sort(abilitiesInOverflow, function(a, b): boolean
			return valuesByKey[a] < valuesByKey[b]
		end)

		local v7 = not shallow_equal(abilitiesInOverflow, clone2) -- inferred equivalent call
		if v7 then
			InputSlots.setOverflowScrollIndex(#abilitiesInOverflow - 3)
		else
			InputSlots.setOverflowScrollIndex(InputSlots.getOverflowScrollIndex())
		end

		if not shallow_equal(slotMap, clone) or v7 then -- inferred equivalent call
			updateAbilityActionMetadata()
			bindableEvent:Fire()
		end
	end

	v:GetAbilitiesChangedSignal():Connect(updateSlotMap)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updateSlotMap)
	updateSlotMap()

	local connections = {}
	local function watchAbilityDisplayNames()
		for _, ability in v:GetAbilities() do
			if not connections[ability] then
				connections[ability] = v:GetAbilityDisplayNameChangedSignal(ability)
					:Connect(updateAbilityActionMetadata)
			end
		end
	end

	v:GetAbilitiesChangedSignal():Connect(function()
		watchAbilityDisplayNames()
		updateAbilityActionMetadata()
	end)
	watchAbilityDisplayNames()

	local function UpdateAbilityInPCS(player, heldAbility, oldState)
		local character = player.Character
		if not character then
			return
		end
		local v7
		if userFlag then
			v7 = character:FindFirstChildOfClass(v3)
		else
			v7 = character:FindFirstChild(v3)
		end
		if not v7 then
			return
		end
		v7:UpdateFields({
			[heldAbility] = oldState,
		})
	end

	local v7 = {}
	local v8 = {}
	local function resolveHeldAbility(p2, i, p3, oldState) -- 2 equivalent calls inferred from this helper
		if oldState then
			p2[i] = p3
			return p3
		end
		local v9 = p2[i]
		p2[i] = nil
		return if v9 ~= nil then v9 else p3
	end

	local connections2 = {}
	local count2 = 0
	local function resolveAndWireActions()
		count2 += 1
		local previousCount = count2

		for _, connection in connections2 do
			connection:Disconnect()
		end
		table.clear(connections2)
		local v9

		if not v2 or p then
			v9 = instance:WaitForChild("InputContexts", math.huge)
		else
			v9 = script.Parent.Parent:WaitForChild("InputContexts", math.huge)
		end
		local characterContext = v9:WaitForChild("CharacterContext")
		if previousCount ~= count2 then
			return
		end

		local inputContexts = script.Parent.Parent:FindFirstChild("InputContexts")
		local characterContext2 = inputContexts and inputContexts:FindFirstChild("CharacterContext")

		for i = 1, 11 do
			local child = characterContext:WaitForChild("AbilityAction" .. tostring(i))
			if previousCount ~= count2 then
				return
			end
			children[i] = child
			local v10

			if characterContext2 then
				v10 = characterContext2:FindFirstChild("AbilityAction" .. tostring(i))
			end

			v4[i] = v10

			table.insert(
				connections2,
				child.StateChanged:Connect(function(oldState)
					local heldAbility = resolveHeldAbility(v7, i, slotMap[i], oldState) -- inferred equivalent call
					if v2 then
						if heldAbility ~= nil and heldAbility ~= "" then
							UpdateAbilityInPCS(instance, heldAbility, oldState)
						end
					else
						local abilityAction = getAbilityAction(heldAbility)
						if abilityAction then
							local scriptableBinding = abilityAction:FindFirstChild("ScriptableBinding")
							if scriptableBinding then
								scriptableBinding:Fire(oldState)
							end
						end
					end
				end)
			)
		end

		updateAbilityActionMetadata()

		if v2 then
			for i = 1, 3 do
				local child = characterContext:WaitForChild("OverflowAction" .. tostring(i))
				if previousCount ~= count2 then
					return
				end
				children2[i] = child
				table.insert(
					connections2,
					child.StateChanged:Connect(function(oldState)
						local heldAbility = resolveHeldAbility( -- inferred equivalent call
							v8,
							i,
							abilitiesInOverflow[i + overflowScrollIndex],
							oldState
						)

						if heldAbility ~= nil and heldAbility ~= "" then
							UpdateAbilityInPCS(instance, heldAbility, oldState)
						end
					end)
				)
			end
		end

		bindableEvent:Fire()
	end

	task.spawn(resolveAndWireActions)

	if object then
		object:subscribe("SERVER_AUTHORITY_CHANGED"):Connect(function(p2)
			if p2 == p then
				return
			end
			p = p2
			task.spawn(resolveAndWireActions)
		end)
	end
end

function InputSlots.GetSlotMapChangedSignal()
	return bindableEvent.Event
end

function InputSlots.GetSlotMap()
	return slotMap
end

function InputSlots.GetAbilitiesInOverflow()
	return abilitiesInOverflow
end

function InputSlots.GetActionInSlot(key)
	return children[key]
end

function InputSlots.GetOverflowAction(key)
	return children2[key]
end

return InputSlots