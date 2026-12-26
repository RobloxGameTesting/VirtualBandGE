local CommonUtils = ({})
CommonUtils._mocks = {}

function CommonUtils.mock(key, p)
	CommonUtils._mocks[key] = p
end

function CommonUtils.get(childName: string)
	if CommonUtils._mocks[childName] then
		return require(CommonUtils._mocks[childName])
	end

	if script:FindFirstChild(childName) then
		return require(script:FindFirstChild(childName))
	end

	assert(false, "Util does not exist: " .. childName)
end

return CommonUtils