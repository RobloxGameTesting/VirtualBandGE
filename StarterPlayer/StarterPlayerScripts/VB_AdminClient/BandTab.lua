return function(state)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local SoundService = game:GetService("SoundService")
	local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
	local _fromOffset = UDim2.fromOffset

	local page = state.page
	local status = state.status
	local VB_BandControl = ReplicatedStorage:WaitForChild("VB_BandControl", 15)
	local VB_BandSongs = ReplicatedStorage:WaitForChild("VB_BandSongs", 15)
	local VB_BandLayout = require(ReplicatedStorage:WaitForChild("VB_BandLayout"))
	if not (VB_BandControl and VB_BandSongs) then
		warn("[VB Band] the BAND page needs VB_BandControl and VB_BandSongs")
		return
	end

	local count = 0
	local function section(p, children)
		count += 1
		local box = VB_UI.box(page, { LayoutOrder = count, Size = UDim2.new(1, -8, 0, 0) })
		VB_UI.list(box, 6)
		if p then VB_UI.text(box, p, "heading", { LayoutOrder = 1 }) end
		if children then VB_UI.para(box, children, "caption", { LayoutOrder = 2 }) end
		return box
	end

	local HttpService = game:GetService("HttpService")
	local function bandsNow()
		local VB_Bands = workspace:GetAttribute("VB_Bands")
		local success, result = pcall(function()
			return type(VB_Bands) == "string" and HttpService:JSONDecode(VB_Bands) or {}
		end)
		return success and type(result) == "table" and result or {}
	end
	local function nice(value) -- 1 equivalent call inferred from this helper
		return if value == "PrototypeStage"
			then "Main Stage"
			else value:gsub("^Stage_", ""):gsub("PracticeRoom", "Practice Room ")
	end
	local v = section()
	local para = VB_UI.para(v, "", "strong", { LayoutOrder = 1 })
	VB_UI.para(
		v,
		"Every button works on the band of the stage nearest to you (the hall, or the practice room you stand in).",
		"caption",
		{ LayoutOrder = 2 }
	)
	local function refresh()
		local v2 = {}
		for k, v3 in pairs(bandsNow()) do
			v2[#v2 + 1] = nice(k) .. ": " .. tostring(v3.song):gsub("_", " ") -- inferred equivalent call
		end
		table.sort(v2)
		para.Text = #v2 > 0 and "Playing now\n" .. table.concat(v2, "\n") or "No band is playing"
		VB_UI.sheet.tag(para, "Tx", #v2 > 0 and "Good" or "Muted")
	end
	refresh()
	workspace:GetAttributeChangedSignal("VB_Bands"):Connect(refresh)

	local renderSteppedConnection, fieldOfView, v2
	local v3 = 0
	local v4 = 0
	local v5
	local function shotList()
		local result = { false }
		local VB_BandBots = workspace:FindFirstChild("VB_BandBots")
		for _, v6 in ipairs(VB_BandBots and VB_BandBots:GetChildren() or {}) do
			if v5 and v6:GetAttribute("VB_BandStage") == v5.Name then
				result[#result + 1] = v6
				result[#result + 1] = false
			end
		end
		return result
	end
	local function stopCam()
		if not renderSteppedConnection then return end
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
		local currentCamera = workspace.CurrentCamera
		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera.FieldOfView = fieldOfView or 70
		SoundService:SetListener(Enum.ListenerType.Camera)
		if v2 then VB_UI.setButton(v2, { kind = "normal" }) end
	end
	local function startCam()
		local humanoidRootPart = game:GetService("Players").LocalPlayer.Character
			and game:GetService("Players").LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local v6 = humanoidRootPart and VB_BandLayout.stageNear(humanoidRootPart.Position)
		if not (v6 and bandsNow()[v6.Name]) then
			status("Start a song first: the camera films the band of the stage nearest to you.", false)
			return
		end
		v5 = v6
		local frame = VB_BandLayout.frame(v6, {})
		local wideFrom = frame.wideFrom
		local wideAt = frame.wideAt
		local currentCamera = workspace.CurrentCamera
		fieldOfView = currentCamera.FieldOfView
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.FieldOfView = 50

		SoundService:SetListener(Enum.ListenerType.CFrame, CFrame.lookAt(wideFrom, wideAt))
		v4 = 0
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			local now = os.clock()
			local v7 = shotList()
			if now - v4 >= 5 then
				v4 = now
				v3 = v3 % #v7 + 1
			end
			local v8 = v7[v3]
			local head = v8 and v8.Parent and v8:FindFirstChild("Head")
			local cframe
			if head then
				local v9 = head.Position - Vector3.new(0, 1.4, 0)
				cframe = CFrame.lookAt(v9 + frame.right * -1.5 + frame.forward * 9 + Vector3.new(0, 0.8, 0), v9)
			else
				cframe = CFrame.lookAt(wideFrom, wideAt)
			end
			currentCamera.CFrame = currentCamera.CFrame:Lerp(cframe, 1 - math.exp(-dt * 2.5))
		end)
		if v2 then VB_UI.setButton(v2, { kind = "primary" }) end
		status("Camera on. Close the panel to watch; press TikTok cam again to stop.", true)
	end
	workspace:GetAttributeChangedSignal("VB_Bands"):Connect(function()
		if renderSteppedConnection and not (v5 and bandsNow()[v5.Name]) then stopCam() end
	end)

	local frame = VB_UI.new("Frame", v, {
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, VB_UI.rowH() + 2),
	})
	VB_UI.list(frame, 8, true)
	local function action(layoutOrder, text, icon, kind, fn)
		return VB_UI.button(frame, {
			text = text,
			icon = icon,
			kind = kind,
			size = UDim2.new(0.25, -6, 1, 0),
			props = { LayoutOrder = layoutOrder },
			on = fn,
		})
	end
	action(1, "Start setlist", "play", "primary", function()
		VB_BandControl:FireServer("setlist")
		status("Setlist starting on the stage nearest to you.", true)
	end)
	action(2, "Skip", "next", nil, function() VB_BandControl:FireServer("skip") end)
	action(3, "Stop", "stop", "danger", function()
		VB_BandControl:FireServer("stop")
		status("The band nearest to you stopped.", true)
	end)
	v2 = action(4, "TikTok cam", "camera", nil, function()
		if renderSteppedConnection then
			stopCam()
		else
			startCam()
		end
	end)
	VB_UI.button(v, {
		text = "Stop every band (all stages)",
		icon = "stop",
		kind = "danger",
		size = UDim2.new(1, 0, 0, VB_UI.rowH()),
		props = { LayoutOrder = 4 },
		on = function()
			VB_BandControl:FireServer("stopall")
			status("Every band stopped.", true)
		end,
	})
	local v6 = section("Songs", "Tap one to play it on the stage nearest to you.")
	local box = VB_UI.box(v6, { LayoutOrder = 3 })
	VB_UI.list(box, 6)
	local function drawSongs()
		VB_UI.clear(box)
		local names = {}
		for _, moduleScript in ipairs(VB_BandSongs:GetChildren()) do
			if moduleScript:IsA("ModuleScript") then names[#names + 1] = moduleScript.Name end
		end
		table.sort(names)
		for i, name in ipairs(names) do
			local text = name:gsub("_", " ")
			VB_UI.button(box, {
				name = name,
				text = text,
				icon = "play",
				align = Enum.HorizontalAlignment.Left,
				size = UDim2.new(1, 0, 0, VB_UI.rowH()),
				props = { LayoutOrder = i },
				on = function()
					VB_BandControl:FireServer("play", name)
					status("Starting " .. text .. " on the stage nearest to you.", true)
				end,
			})
		end
		if #names == 0 then
			VB_UI.para(
				box,
				"No songs yet. Put the song modules made by band_convert.py into ReplicatedStorage > VB_BandSongs.",
				"body"
			)
		end
	end
	drawSongs()
	VB_BandSongs.ChildAdded:Connect(drawSongs)
	VB_BandSongs.ChildRemoved:Connect(drawSongs)

	local v7 = section(
		"Band members",
		"A part that is off has no bot and no sound, in every song, until you switch it on again."
	)
	for i, v8 in ipairs({
		{ "lead", "Lead guitar" },
		{ "rhythm1", "Rhythm L guitar" },
		{ "rhythm2", "Rhythm R guitar" },
		{ "bass", "Bass" },
		{ "drums", "Drums" },
		{
			"keys",
			"Keys",
		},
	}) do
		local v9 = "VB_BandOff_" .. v8[1]
		local v10 = VB_UI.toggle(v7, {
			label = v8[2],
			order = i + 2,
			get = function(): boolean return workspace:GetAttribute(v9) ~= true end,
			set = function(value)
				VB_BandControl:FireServer("part", v8[1], not value)
				status(v8[2] .. (value and ": put back." or ": removed."), true)
			end,
		})
		workspace:GetAttributeChangedSignal(v9):Connect(function() v10() end)
	end

	local v8 = section("Mixer")
	for i, v9 in ipairs({
		{ "master", "Master" },
		{ "lead", "Lead" },
		{ "rhythm1", "Rhythm L" },
		{ "rhythm2", "Rhythm R" },
		{ "bass", "Bass" },
		{ "drums", "Drums" },
		{
			"keys",
			"Keys",
		},
	}) do
		local v10 = "VB_BandMix_" .. v9[1]
		local stepper = VB_UI.stepper(v8, {
			label = v9[2], order = i + 2, min = 0, max = 2, step = 0.1, fmt = function(p): string
				return ("%d%%"):format(p * 100 + 0.5)
			end,
			get = function() return workspace:GetAttribute(v10) or 1 end, set = function(value)
				VB_BandControl:FireServer("mix", v9[1], value)
			end,
		})
		workspace:GetAttributeChangedSignal(v10):Connect(function() stepper() end)
	end

	local success, result = pcall(function()
		local playerScripts = game:GetService("Players").LocalPlayer:WaitForChild("PlayerScripts")
		local State = require(playerScripts:WaitForChild("VB_Client", 15):WaitForChild("State", 15))
		local pedals = State.PEDALS
		local VB_Drums = require(ReplicatedStorage:WaitForChild("VB_Drums"))
		local VB_Piano = require(ReplicatedStorage:WaitForChild("VB_Piano"))

		local v9 = {
			{ key = "lead", name = "Lead guitar", inst = "guitar" },
			{ key = "rhythm1", name = "Rhythm L guitar", inst = "guitar" },
			{ key = "rhythm2", name = "Rhythm R guitar", inst = "guitar" },
			{ key = "bass", name = "Bass", inst = "bass" },
			{ key = "drums", name = "Drums", inst = "drums" },
			{ key = "keys", name = "Keys (piano)", inst = "keys" },
		}
		local v10 = {
			guitar = {
				1,
				2,
				3,
				4,
				5,
				11,
				9,
				8,
				10,
			},
			bass = { 1, 2 },
			drums = {},
			keys = {},
		}

		for i in ipairs(VB_Drums.KIT_ORDER) do
			table.insert(v10.drums, i)
		end
		for _, tone in ipairs(VB_Piano.TONES) do
			table.insert(v10.keys, VB_Piano.toneNumber(tone.id))
		end
		local function nameOfTone(inst, key) -- 2 equivalent calls inferred from this helper
			if inst == "drums" then
				local kit = VB_Drums.KITS[VB_Drums.KIT_ORDER[key] or ""]
				return kit and kit.name or "Kit " .. tostring(key)
			end
			if inst == "keys" then return VB_Piano.tone(VB_Piano.toneFromNumber(key)).name end
			return State.TONES[key]
		end
		local v11 = { guitar = "As recorded", bass = "As recorded", drums = "Default kit", keys = "Default sound" }

		local v12 = section(
			"Band sound",
			"Tap a bot to open it. \"As recorded\" keeps the tones the song was made with. Drums pick a kit and keys a piano sound (no pedals for those two)."
		)

		local function parsePedals(value)
			local pedals2 = { on = {}, k = {} }
			local parts = (type)(value) == "string" and value:split(";") or {}
			for i, pedal in ipairs(pedals) do
				local parts2 = parts[i] and parts[i]:split(",") or {}
				pedals2.on[pedal.id] = parts2[1] == "1"
				pedals2.k[pedal.id] = {}
				for j, param in ipairs(pedal.params) do
					pedals2.k[pedal.id][j] = math.clamp(tonumber(parts2[j + 1]) or param.v, 0, 1)
				end
			end
			return pedals2
		end
		local function pedalText(p)
			local values = {}
			for i, pedal in ipairs(pedals) do
				local values2 = { p.on[pedal.id] and "1" or "0" }
				for j in ipairs(pedal.params) do
					values2[#values2 + 1] = string.format("%.2f", p.k[pedal.id][j])
				end
				values[i] = table.concat(values2, ",")
			end
			return table.concat(values, ";")
		end
		local function countOn(p) -- 2 equivalent calls inferred from this helper
			local count2 = 0
			for _, pedal in ipairs(pedals) do
				if p.on[pedal.id] then count2 += 1 end
			end
			return count2
		end

		for i, v13 in ipairs(v9) do
			local key = v13.key
			local v14 = "VB_BandTone_" .. key
			local v15 = "VB_BandPedals_" .. key
			local isGuitar = v13.inst == "guitar" or v13.inst == "bass"
			local visible = false
			local lastTime = -10
			local v16 = parsePedals(workspace:GetAttribute(v15))
			local box2 = VB_UI.box(v12, { Name = v13.name, LayoutOrder = i + 2 })
			VB_UI.list(box2, 6)
			local rebuild
			local button = VB_UI.button(box2, {
				text = v13.name,
				icon = "right",
				align = Enum.HorizontalAlignment.Left,
				size = UDim2.new(1, 0, 0, VB_UI.rowH() + 2),
				props = { LayoutOrder = 1 },
				on = function()
					visible = not visible
					rebuild()
				end,
			})
			local box3 = VB_UI.box(box2, { LayoutOrder = 2, pad = { 16, 0, 0, 8 } })
			VB_UI.list(box3, 6)

			local function currentTone() -- 2 equivalent calls inferred from this helper
				local attribute = workspace:GetAttribute(v14)
				return type(attribute) == "number" and attribute or nil
			end
			local function toneName(p) -- 2 equivalent calls inferred from this helper
				return p and nameOfTone(v13.inst, p) or v11[v13.inst] -- inferred equivalent call
			end
			local function send(p) -- 3 equivalent calls inferred from this helper
				if not p and os.clock() - lastTime < 0.15 then return end
				lastTime = os.clock()
				VB_BandControl:FireServer("pedals", key, pedalText(v16))
			end

			function rebuild()
				VB_UI.setButton(button, {
					text = v13.name
						.. ": "
						.. toneName(currentTone()) -- inferred equivalent call
						.. (isGuitar and " · " .. countOn(v16) .. " pedals on" or ""), -- inferred equivalent call
					icon = visible and "down" or "right",
				})
				VB_UI.clear(box3)
				box3.Visible = visible
				if not visible then return end
				local v17 = currentTone() -- inferred equivalent call

				VB_UI.button(box3, {
					text = "Sound: " .. toneName(v17), -- inferred equivalent call
					icon = "down",
					size = UDim2.new(1, 0, 0, VB_UI.rowH()),
					props = { LayoutOrder = 1 },
					on = function(p)
						local v18 = {}
						local function add(p2, p3)
							v18[#v18 + 1] = {
								p3,
								(p2 == 0 and v17 == nil or p2 == v17) and "check" or nil,
								nil,
								function()
									VB_BandControl:FireServer("tone", key, p2)
									status(v13.name .. ": " .. (p2 == 0 and "back to the default" or p3) .. ".", true)
								end,
							}
						end
						add(0, v11[v13.inst])
						for _, v19 in ipairs(v10[v13.inst]) do
							add(v19, nameOfTone(v13.inst, v19)) -- inferred equivalent call
						end
						VB_UI.menu(p, v18)
					end,
				})
				if not isGuitar then return end
				local v18 = 2
				for _, pedal in ipairs(pedals) do
					if pedal.id ~= "whammy" then
						VB_UI.toggle(box3, {
							label = pedal.name,
							order = v18,
							get = function(): boolean return v16.on[pedal.id] == true end,
							set = function(value)
								if value and countOn(v16) >= 6 then -- inferred equivalent call
									status("Only " .. 6 .. " pedals can be on at once. Switch one off first.", false)
									return
								end
								v16.on[pedal.id] = value
								send(true) -- inferred equivalent call

								task.defer(rebuild)
							end,
						})
						v18 += 1
						for j, v19 in ipairs(v16.on[pedal.id] and pedal.params or {}) do
							local v20 = v19.cap and math.clamp((v19.cap - v19.min) / (v19.max - v19.min), 0.01, 1) or 1
							local v21 = j
							local v22 = j
							VB_UI.slider(box3, {
								label = pedal.name .. ": " .. v19.label, order = v18, min = 0, max = 1, step = 0.05, fmt = function(p): string
									return ("%d%%"):format(p * 100 + 0.5)
								end,
								get = function(): number
									return math.clamp(v16.k[pedal.id][v21] / v20, 0, 1)
								end, set = function(value)
									v16.k[pedal.id][v22] = value * v20
									send(false) -- inferred equivalent call
								end, commit = function()
									send(true) -- inferred equivalent call
								end,
							})
							v18 += 1
						end
					end
				end
				VB_UI.button(box3, {
					text = "Reset this bot",
					icon = "undo",
					kind = "danger",
					size = UDim2.new(1, 0, 0, VB_UI.rowH()),
					props = { LayoutOrder = v18 },
					on = function()
						VB_BandControl:FireServer("soundreset", key)
						v16 = parsePedals(nil)
						lastTime = os.clock()
						status(v13.name .. ": tone and pedals reset.", true)
						task.defer(rebuild)
					end,
				})
			end
			workspace:GetAttributeChangedSignal(v14):Connect(function() rebuild() end)
			workspace:GetAttributeChangedSignal(v15):Connect(function()
				if os.clock() - lastTime < 1 then return end
				v16 = parsePedals(workspace:GetAttribute(v15))
				rebuild()
			end)
			rebuild()
		end
	end)
	if not success then
		warn("[VB Band] the band sound section could not be built: " .. tostring(result))
	end
end