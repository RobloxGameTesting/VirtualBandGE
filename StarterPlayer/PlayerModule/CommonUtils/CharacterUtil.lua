local Players = game:GetService("Players")

local parentModule = require(script.Parent)
local connectionUtil = parentModule.get("ConnectionUtil")

local _ = {
	LOCAL_PLAYER = "LOCAL_PLAYER",
	ON_LOCAL_PLAYER = "ON_LOCAL_PLAYER",
	CHARACTER_ADDED = "CHARACTER_ADDED",
	ON_CHARACTER = "ON_CHARACTER",
	CHARACTER_CHILD_ADDED = "CHARACTER_CHILD_ADDED",
}

local CharacterUtil = ({})

CharacterUtil._connectionUtil = connectionUtil.new()
CharacterUtil._boundEvents = {}

function CharacterUtil.getLocalPlayer()
	return Players.LocalPlayer
end

function CharacterUtil.onLocalPlayer(onEvent)
	local localPlayer = CharacterUtil.getLocalPlayer()
	if localPlayer then
		onEvent(localPlayer)
	end

	CharacterUtil._connectionUtil:trackConnection(
		"LOCAL_PLAYER",
		Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
			local localPlayer2 = CharacterUtil.getLocalPlayer()
			assert(localPlayer2)
			CharacterUtil._getOrCreateBoundEvent("LOCAL_PLAYER"):Fire(localPlayer2)
		end)
	)

	local boundEvent = CharacterUtil._getOrCreateBoundEvent("LOCAL_PLAYER")
	return boundEvent.Event:Connect(onEvent)
end

function CharacterUtil.getCharacter()
	local localPlayer = CharacterUtil.getLocalPlayer()
	if not localPlayer then
		return nil
	end
	return localPlayer.Character
end

function CharacterUtil.onCharacter(onEvent)
	CharacterUtil._connectionUtil:trackConnection(
		"ON_LOCAL_PLAYER",
		CharacterUtil.onLocalPlayer(function(p)
			local character = CharacterUtil.getCharacter()
			if character then
				onEvent(character)
			end

			CharacterUtil._connectionUtil:trackConnection(
				"CHARACTER_ADDED",
				p.CharacterAdded:Connect(function(character2)
					assert(character2)
					CharacterUtil._getOrCreateBoundEvent("CHARACTER_ADDED"):Fire(character2)
				end)
			)
		end)
	)

	local boundEvent = CharacterUtil._getOrCreateBoundEvent("CHARACTER_ADDED")
	return boundEvent.Event:Connect(onEvent)
end

function CharacterUtil.getChild(childName: string, className: string)
	local character = CharacterUtil.getCharacter()
	if not character then
		return nil
	end
	local child = character:FindFirstChild(childName)
	if child and child:IsA(className) then
		return child
	end
	return nil
end

function CharacterUtil.onChild(name: string, className: string, onEvent)
	CharacterUtil._connectionUtil:trackConnection(
		"ON_CHARACTER",
		CharacterUtil.onCharacter(function(instance)
			local child = CharacterUtil.getChild(name, className)
			if child then
				onEvent(child)
			end

			CharacterUtil._connectionUtil:trackConnection(
				"CHARACTER_CHILD_ADDED",
				instance.ChildAdded:Connect(function(child2)
					if child2.Name == name and child2:IsA(className) then
						CharacterUtil._getOrCreateBoundEvent("CHARACTER_CHILD_ADDED" .. name .. className)
							:Fire(child2)
					end
				end)
			)
		end)
	)

	local boundEvent = CharacterUtil._getOrCreateBoundEvent("CHARACTER_CHILD_ADDED" .. name .. className)
	return boundEvent.Event:Connect(onEvent)
end

function CharacterUtil._getOrCreateBoundEvent(key: string)
	if not CharacterUtil._boundEvents[key] then
		CharacterUtil._boundEvents[key] = Instance.new("BindableEvent")
	end
	return CharacterUtil._boundEvents[key]
end

return CharacterUtil