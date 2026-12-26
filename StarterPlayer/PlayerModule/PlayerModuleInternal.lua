local RunService = game:GetService("RunService")

local CommonUtils = require(script.Parent:WaitForChild("CommonUtils"))
local Types = require(script.Parent.Types)

local characterUtil = CommonUtils.get("CharacterUtil")
local connectionUtil = CommonUtils.get("ConnectionUtil")
local eventBus = CommonUtils.get("EventBus")
local flagUtil = CommonUtils.get("FlagUtil")

local userFlag = flagUtil.getUserFlag("UserPlayerModuleEngineAPI")

local parentModule = require(script.Parent)
local CameraModule = require(script.Parent:WaitForChild("CameraModule"))
local ControlModule = require(script.Parent:WaitForChild("ControlModule"))
local EngineInterface = require(script.Parent:WaitForChild("EngineInterface"))
local InputSampler = require(script.Parent:WaitForChild("InputSampler"))
local ServerAuthority = require(script.Parent:WaitForChild("ServerAuthority"))

local _ = {
	BIND_TO_SIMULATION = "BIND_TO_SIMULATION",
	RENDERSTEPPED_INPUT = "PLAYERMODULE_RENDERSTEPPED_INPUT",
	RENDERSTEPPED_CAMERA = "PLAYERMODULE_RENDERSTEPPED_CAMERA",
	ONLOCALPLAYER = "ONLOCALPLAYER",
}

local PlayerModuleInternal = ({})
PlayerModuleInternal.__index = PlayerModuleInternal

function PlayerModuleInternal.new()
	local self = setmetatable({
		data = {
			playerModule = parentModule,
			controlModule = {
				isJumping = false,
				moveVector = Vector2.new(),
				worldMoveVector = Vector3.new(),
				actions = {},
				enabled = true,
			},
			engineInterface = {
				player = nil,
				character = nil,
				humanoid = nil,
				characterChanged = false,
			},
			connectionUtil = connectionUtil.new(),
			eventBus = eventBus.new(),
			isServerAuthority = false,
		},
		inputSampler = InputSampler.new(),
	}, PlayerModuleInternal)

	return self
end

function PlayerModuleInternal:start()
	self.data.connectionUtil:trackConnection(
		"ONLOCALPLAYER",
		characterUtil.onLocalPlayer(function(player)
			if userFlag then
				EngineInterface.update(self.data)
				ServerAuthority.initialize(self.data)
				ControlModule:initialize(self.data)

				RunService:BindToRenderStep(
					"PLAYERMODULE_RENDERSTEPPED_INPUT",
					Enum.RenderPriority.Input.Value,
					function(dt)
						EngineInterface.update(self.data)
						ControlModule:Update(self.data, dt)
					end
				)

				RunService:BindToRenderStep(
					"PLAYERMODULE_RENDERSTEPPED_CAMERA",
					Enum.RenderPriority.Camera.Value,
					function(dt)
						CameraModule:Update(self.data, dt)
						self.inputSampler:Update(self.data)
						EngineInterface.cleanDirty(self.data)
					end
				)
			else
				self.data.engineInterface.player = player

				ServerAuthority.initialize(self.data)
				ControlModule:initialize(self.data)

				RunService:BindToRenderStep(
					"PLAYERMODULE_RENDERSTEPPED_INPUT",
					Enum.RenderPriority.Input.Value,
					function(dt)
						self.data.engineInterface.character = characterUtil.getCharacter()
						if not self.data.engineInterface.character then
							return
						end

						ControlModule:Update(self.data, dt)
					end
				)
				self.data.connectionUtil:trackBoundFunction("PLAYERMODULE_RENDERSTEPPED_INPUT", function()
					RunService:UnbindFromRenderStep("PLAYERMODULE_RENDERSTEPPED_INPUT")
				end)

				RunService:BindToRenderStep(
					"PLAYERMODULE_RENDERSTEPPED_CAMERA",
					Enum.RenderPriority.Camera.Value,
					function(dt)
						CameraModule:Update(self.data, dt)
						self.inputSampler:Update(self.data)
					end
				)
				self.data.connectionUtil:trackBoundFunction("PLAYERMODULE_RENDERSTEPPED_CAMERA", function()
					RunService:UnbindFromRenderStep("PLAYERMODULE_RENDERSTEPPED_CAMERA")
				end)
			end
		end)
	)
end

if not userFlag then
	function PlayerModuleInternal:stop()
		self.data.connectionUtil:disconnectAll()
	end
end

return PlayerModuleInternal