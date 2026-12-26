local FlagUtil = {}

function FlagUtil.getUserFlag(flag)
	local success, result = pcall(function()
		return UserSettings():IsUserFeatureEnabled(flag)
	end)
	return success and result
end

return FlagUtil