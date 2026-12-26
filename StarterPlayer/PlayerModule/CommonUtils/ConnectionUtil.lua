local ConnectionUtil = ({})
ConnectionUtil.__index = ConnectionUtil

function ConnectionUtil.new()
	local self = setmetatable({}, ConnectionUtil)

	self._connections = {}

	return self
end

function ConnectionUtil:trackConnection(key, connection)
	if self._connections[key] then
		self._connections[key]()
	end

	self._connections[key] = function()
		connection:Disconnect()
	end
end

function ConnectionUtil:trackBoundFunction(key, p)
	if self._connections[key] then
		self._connections[key]()
	end
	self._connections[key] = p
end

function ConnectionUtil:disconnect(key)
	if self._connections[key] then
		self._connections[key]()
		self._connections[key] = nil
	end
end

function ConnectionUtil:disconnectAll()
	for _, connection in pairs(self._connections) do
		connection()
	end
	self._connections = {}
end

return ConnectionUtil