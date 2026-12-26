local AvatarEditorService = game:GetService("AvatarEditorService")

local CatalogSearch = {}
CatalogSearch.__index = CatalogSearch

local lastTime = 0
local function throttle() -- 1 equivalent call inferred from this helper
	local v = 0.35 - (os.clock() - lastTime)
	if v > 0 then task.wait(v) end
	lastTime = os.clock()
end

local function nameOf(itemType) -- 1 equivalent call inferred from this helper
	return itemType ~= nil and tostring(itemType):match("([%w_]+)$") or nil
end

local function enumList(p, options)
	local result = {}
	for _, v in ipairs(options or {}) do
		local success, result2 = pcall(function() return p[v] end)
		if success and result2 then result[#result + 1] = result2 end
	end
	return result
end

local function makeParams(filter, opts)
	local assetTypes = enumList(Enum.AvatarAssetType, filter.assets)
	local bundleTypes = enumList(Enum.BundleType, filter.bundles)
	if #assetTypes == 0 and #bundleTypes == 0 then return nil end
	local catalogSearchParams = CatalogSearchParams.new()
	pcall(function()
		local keywords = {}
		if filter.keyword and filter.keyword ~= "" then keywords[#keywords + 1] = filter.keyword end
		if opts.keyword and opts.keyword ~= "" then keywords[#keywords + 1] = opts.keyword end
		if #keywords > 0 then catalogSearchParams.SearchKeyword = table.concat(keywords, " ") end
		if #assetTypes > 0 then catalogSearchParams.AssetTypes = assetTypes end
		if #bundleTypes > 0 then catalogSearchParams.BundleTypes = bundleTypes end
		catalogSearchParams.SortType = Enum.CatalogSortType[opts.sort or filter.sort or "Relevance"]
		catalogSearchParams.IncludeOffSale = filter.offSale == true
		if opts.freeOnly then
			catalogSearchParams.MinPrice = 0
			catalogSearchParams.MaxPrice = 0
		end
		local creator = opts.creator or filter.creator
		if creator and creator ~= "" then catalogSearchParams.CreatorName = creator end
		if filter.sales then
			catalogSearchParams.SalesTypeFilter = Enum.SalesTypeFilter[filter.sales]
		end
		if filter.category then
			catalogSearchParams.CategoryFilter = Enum.CatalogCategoryFilter[filter.category]
		end
		catalogSearchParams.Limit = 30
	end)
	return catalogSearchParams
end

local function normalize(data)
	local v = nameOf(data.ItemType) -- inferred equivalent call
	local v2

	if v == "Bundle" then
		v2 = "bundle"
	elseif v == "Asset" then
		v2 = "asset"
	end
	if not v2 or type(data.Id) ~= "number" then return nil end
	local limited = false
	if type(data.ItemRestrictions) == "table" then
		for _, itemRestriction in pairs(data.ItemRestrictions) do
			local v3 = tostring(itemRestriction)
			if v3:find("Limited") or v3:find("Collectible") then limited = true end
		end
	end
	return {
		t = v2, id = data.Id, name = tostring(data.Name or "Item"),
		price = type(data.Price) == "number" and data.Price or nil,
		limited = limited, creator = data.CreatorName and tostring(data.CreatorName) or nil,
	}
end

function CatalogSearch.new(filter, options)
	return setmetatable(
		{
			filter = filter,
			opts = options or {},
			items = {},
			seen = {},
			finished = false,
			busy = false,
			failed = nil,
			pages = nil,
		},
		CatalogSearch
	)
end

function CatalogSearch:more()
	if self.finished or self.busy then return end
	self.busy = true
	self.failed = nil
	local success = false
	local result
	for i = 1, 3 do
		throttle() -- inferred equivalent call

		success, result = pcall(function()
			if self.pages then
				self.pages:AdvanceToNextPageAsync()
			else
				local params = makeParams(self.filter, self.opts)
				if not params then error("nothing to search for") end
				self.pages = AvatarEditorService:SearchCatalogAsync(params)
			end
		end)
		if success then
			break
		end
		if i < 3 then task.wait(i * 1.5) end
	end
	if success then
		local success2, result2 = pcall(function() return self.pages:GetCurrentPage() end)
		if success2 and type(result2) == "table" then
			for _, v in ipairs(result2) do
				local v2 = normalize(v)
				if v2 and (not self.opts.freeOnly or v2.price == 0) then
					local v3 = v2.t .. ":" .. v2.id
					if not self.seen[v3] then
						self.seen[v3] = true
						self.items[#self.items + 1] = v2
					end
				end
			end
		end
		local success3, result3 = pcall(function() return self.pages.IsFinished end)
		if success3 and result3 then self.finished = true end
	else
		self.failed = tostring(result)
		if self.pages == nil and tostring(result):find("nothing to search") then
			self.finished = true
		end
	end
	self.busy = false
end

return CatalogSearch