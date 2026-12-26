local InputContexts = script.Parent.Parent:WaitForChild("InputContexts")
local VehicleContext = InputContexts:WaitForChild("VehicleContext")
local ThrottleAction = VehicleContext:WaitForChild("ThrottleAction")
local SteerAction = VehicleContext:WaitForChild("SteerAction")

local VehicleController = {}
VehicleController.__index = VehicleController

function VehicleController.new()
	local self = setmetatable({}, VehicleController)

	self.enabled = false
	self.vehicleSeat = nil

	return self
end

function VehicleController:Enable(enabled: boolean, vehicleSeat)
	if enabled == self.enabled and vehicleSeat == self.vehicleSeat then
		return
	end

	self.enabled = enabled

	if enabled then
		if not vehicleSeat then
			return
		end

		self.vehicleSeat = vehicleSeat
		VehicleContext.Enabled = true
	else
		VehicleContext.Enabled = false
		self.vehicleSeat = nil
	end
end

function VehicleController:Update(total: Vector3, flag: boolean)
	if not self.vehicleSeat then
		return total, false
	end

	if flag then
		local state = ThrottleAction:GetState()
		local state2 = SteerAction:GetState()

		total += Vector3.new(state2, 0, -state)

		self.vehicleSeat.ThrottleFloat = -total.Z
		self.vehicleSeat.SteerFloat = total.X

		return total, true
	end

	local vectorToObjectSpace = self.vehicleSeat.Occupant.RootPart.CFrame:VectorToObjectSpace(total)

	self.vehicleSeat.ThrottleFloat = self:ComputeThrottle(vectorToObjectSpace)
	self.vehicleSeat.SteerFloat = self:ComputeSteer(vectorToObjectSpace)

	return Vector3.new(0, 0, 0), true
end

function VehicleController:ComputeThrottle(vectorToObjectSpace)
	if vectorToObjectSpace ~= Vector3.new(0, 0, 0) then
		return -vectorToObjectSpace.Z
	end
	return 0
end

function VehicleController:ComputeSteer(vectorToObjectSpace)
	if vectorToObjectSpace ~= Vector3.new(0, 0, 0) then
		return -math.atan2(-vectorToObjectSpace.x, -vectorToObjectSpace.z) * (180 / math.pi)
	end
	return 0
end

return VehicleController