local function parsePath(item)
	local parts = string.split(item, "/")
	for i = #parts, 1, -1 do
		if parts[i] == "" then
			table.remove(parts, i)
		end
	end
	return parts
end

local function isManifestResolved(instancesByAlias, manifestSizeTarget): boolean -- 1 equivalent call inferred from this helper
	local count = 0
	for _ in pairs(instancesByAlias) do
		count += 1
	end

	assert(count <= manifestSizeTarget, count)
	return count == manifestSizeTarget
end

local function unbindNodeDescend(state, p)
	if state.instance == nil then
		return
	end

	state.instance = nil

	local connections = state.connections
	if connections then
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	if p and state.alias then
		p[state.alias] = nil
	end

	local children = state.children
	if children then
		for _, child in pairs(children) do
			unbindNodeDescend(child, p)
		end
	end
end

local AtomicBinding = {}
AtomicBinding.__index = AtomicBinding

function AtomicBinding.new(items, boundFn)
	local parsedManifest = {}
	local manifestSizeTarget = 1

	for k, item in pairs(items) do
		parsedManifest[k] = parsePath(item)
		manifestSizeTarget += 1
	end

	return setmetatable({
		_boundFn = boundFn,
		_parsedManifest = parsedManifest,
		_manifestSizeTarget = manifestSizeTarget,
		_dtorMap = {},

		_connections = {},

		_rootInstToRootNode = {},

		_rootInstToManifest = {},
	}, AtomicBinding)
end

function AtomicBinding:_startBoundFn(instance, instancesByAlias)
	local boundFn = self._boundFn
	local dtorMap = self._dtorMap

	local dtor = dtorMap[instance]
	if dtor then
		dtor()
		dtorMap[instance] = nil
	end

	local v = boundFn(instancesByAlias)
	if v then
		dtorMap[instance] = v
	end
end

function AtomicBinding:_stopBoundFn(key)
	local dtorMap = self._dtorMap

	local dtor = dtorMap[key]
	if dtor then
		dtor()
		dtorMap[key] = nil
	end
end

function AtomicBinding:bindRoot(instance)
	debug.profilebegin("AtomicBinding:BindRoot")

	local parsedManifest = self._parsedManifest
	local rootInstToRootNode = self._rootInstToRootNode
	local rootInstToManifest = self._rootInstToManifest
	local manifestSizeTarget = self._manifestSizeTarget

	assert(rootInstToManifest[instance] == nil)

	local instancesByAlias = {}
	rootInstToManifest[instance] = instancesByAlias

	debug.profilebegin("BuildTree")

	local v = {}
	v.alias = "root"
	v.instance = instance
	if next(parsedManifest) then
		v.children = {}
		v.connections = {}
	end

	rootInstToRootNode[instance] = v

	for k, list in pairs(parsedManifest) do
		local v2 = v

		for i, item in ipairs(list) do
			local v3 = i == #list
			local v4 = v2.children[item] or {}

			if v3 then
				if v4.alias ~= nil then
					error("Multiple aliases assigned to one instance")
				end

				v4.alias = k
			else
				v4.children = v4.children or {}
				v4.connections = v4.connections or {}
			end

			v2.children[item] = v4
			v2 = v4
		end
	end

	debug.profileend()

	local function processNode(data)
		local instance2 = assert(data.instance)

		local children = data.children
		local alias = data.alias
		local v2 = not children

		if alias then
			instancesByAlias[alias] = instance2
		end

		if not v2 then
			local function processAddChild(child) -- 2 equivalent calls inferred from this helper
				local name = child.Name
				local child2 = children[name]
				if not child2 or child2.instance ~= nil then
					return
				end

				child2.instance = child
				processNode(child2)
			end

			local function processDeleteChild(child)
				local name = child.Name
				local child2 = children[name]

				if not child2 then
					return
				end

				if child2.instance ~= child then
					return
				end

				self:_stopBoundFn(instance)
				unbindNodeDescend(child2, instancesByAlias)

				assert(child2.instance == nil)

				local child3 = instance2:FindFirstChild(name)
				if child3 then
					processAddChild(child3) -- inferred equivalent call
				end
			end

			for _, child in ipairs(instance2:GetChildren()) do
				processAddChild(child) -- inferred equivalent call
			end

			table.insert(data.connections, instance2.ChildAdded:Connect(processAddChild))
			table.insert(data.connections, instance2.ChildRemoved:Connect(processDeleteChild))
		end

		if v2 and isManifestResolved(instancesByAlias, manifestSizeTarget) then -- inferred equivalent call
			self:_startBoundFn(instance, instancesByAlias)
		end
	end

	debug.profilebegin("ResolveTree")
	processNode(v)
	debug.profileend()

	debug.profileend()
end

function AtomicBinding:unbindRoot(key)
	local rootInstToRootNode = self._rootInstToRootNode
	local rootInstToManifest = self._rootInstToManifest

	self:_stopBoundFn(key)

	local v = rootInstToRootNode[key]
	if v then
		unbindNodeDescend(v, assert(rootInstToManifest[key]))
		rootInstToRootNode[key] = nil
	end

	rootInstToManifest[key] = nil
end

function AtomicBinding:destroy()
	debug.profilebegin("AtomicBinding:destroy")

	for _, dtor in pairs(self._dtorMap) do
		dtor:destroy()
	end
	table.clear(self._dtorMap)

	for _, connection in ipairs(self._connections) do
		connection:Disconnect()
	end
	table.clear(self._connections)

	local rootInstToManifest = self._rootInstToManifest
	for k, v in pairs(self._rootInstToRootNode) do
		unbindNodeDescend(v, assert(rootInstToManifest[k]))
	end
	table.clear(self._rootInstToManifest)
	table.clear(self._rootInstToRootNode)

	debug.profileend()
end

return AtomicBinding