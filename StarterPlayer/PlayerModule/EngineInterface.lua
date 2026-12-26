local Players = game:GetService("Players")

local Types = require(script.Parent.Types)

local EngineInterface = ({})

function EngineInterface.update(p)
	local engineInterface = p.engineInterface

	local localPlayer = Players.LocalPlayer
	local character = if localPlayer then localPlayer.Character else nil
	local humanoid

	if character then humanoid = character:FindFirstChildOfClass("Humanoid") end

	if
		localPlayer ~= engineInterface.player
		or character ~= engineInterface.character
		or humanoid ~= engineInterface.humanoid
	then
		engineInterface.player = localPlayer
		engineInterface.character = character
		engineInterface.humanoid = humanoid
		engineInterface.characterChanged = true
	end
end

function EngineInterface.cleanDirty(p)
	local engineInterface = p.engineInterface
	engineInterface.characterChanged = false
end

return EngineInterface