local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local VB_NametagStyles = require(ReplicatedStorage:WaitForChild("VB_NametagStyles"))
local SkinPreview = require(script.Parent.SkinPreview)
local motion = VB_UI.motion
local fromOffset = UDim2.fromOffset
local fromScale = UDim2.fromScale

return function(data)
	local v = {}
	local v2
	local v3, v4
	local v5 = false
	local v6
	local v7 = false
	local v8 = false
	local v9 = 0
	local flag = false

	local frame = VB_UI.new("Frame", data.root, { Name = "ShopStage", Active = true, Visible = false })
	local text = VB_UI.text(frame, "Drag to turn", "caption", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = fromOffset(120, 20),
		TextXAlignment = Enum.TextXAlignment.Center,
		tx = "Muted",
		ZIndex = 6,
	})
	local viewportFrame = VB_UI.new("ViewportFrame", frame, {
		Name = "Item",
		Size = fromScale(1, 1),
		Visible = false,
		ZIndex = 2,
	})
	local scene = SkinPreview.newScene(viewportFrame)
	local frame2 = VB_UI.new("Frame", frame, { Name = "Pedal", Size = fromScale(1, 1), ZIndex = 2 })
	local frame3 = VB_UI.new("Frame", frame, {
		Name = "View",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = fromOffset(236, 46),
		ZIndex = 7,
	})
	local segment = VB_UI.segment(frame3, {
		{ "item", "Instrument" },
		{ "me", "On me" },
	}, function(p)
		v5 = p == "me"
		v.draw()
	end, { Size = fromScale(1, 1) })
	segment("item")

	function v.inRoom()
		return data.isOpen() and VB_UI.device ~= "phone" and VB_UI.room.mode() ~= nil
	end
	local function solidRoom() -- 3 equivalent calls inferred from this helper
		return v.inRoom() and VB_UI.room.mode() == "room"
	end

	local v10 = {}
	local lastValue
	local function avatar(name)
		local v11 = v10[name]
		if not v11 then
			v2 = v2 or require(game.ReplicatedFirst:WaitForChild("VB_TourArt"))
			local frame4 = VB_UI.new("Frame", frame, {
				Name = name,
				Position = fromScale(-0.17, 0),
				Size = fromScale(1, 1),
				ZIndex = 1,
			})
			local scene2, stop, v12, v13 = v2.scene(frame4)
			v13.BackgroundTransparency = 1
			for _, guiObject in ipairs(v13:GetChildren()) do
				if guiObject:IsA("GuiObject") and guiObject ~= v12 then
					guiObject.Visible = false
				end
			end
			v11 = { box = frame4, start = scene2, stop = stop }
			v10[name] = v11
		end
		return v11
	end
	local function fitAvatar()
		local shopBackdrop = v10.ShopBackdrop
		local v11 = frame.AbsoluteSize / data.root.UIScale.Scale
		local v12 = if VB_UI.device == "phone" then 1.5 else 1
		if shopBackdrop then
			local box = shopBackdrop.box
			local box2 = shopBackdrop.box
			local udim = fromOffset(v11.Y * 1.6 * v12, v11.Y * v12)
			local udim2 = fromOffset(v11.X * 0.5 - v11.Y * 1.6 * v12 * 0.722, -v11.Y * 0.44 * (v12 - 1))
			box.Size = udim
			box2.Position = udim2
		end
	end
	local function show(name) -- 1 equivalent call inferred from this helper
		if lastValue and lastValue ~= name then
			v10[lastValue].stop()
			v10[lastValue].box.Visible = false
		end
		if name and lastValue ~= name then
			local v11 = avatar(name)
			v11.box.Visible = true
			fitAvatar()
			lastValue = name
			v11.start()
		end
		lastValue = name
	end

	local item, copy, skinId
	local function dropBody() -- 3 equivalent calls inferred from this helper
		if copy then
			VB_UI.room.item(nil)
			copy = nil
		end
		skinId = nil
	end
	local function turn()
		local absoluteSize = frame.AbsoluteSize
		local v11 = absoluteSize.Y > absoluteSize.X
		local cframe = CFrame.Angles(
			0,
			0,
			math.rad(v3 == "skin" and v4 and v4.InstrumentType == "sticks" and 0 or v11 and 62 or 24)
		)
		if v8 then
			if copy and item then
				copy:PivotTo(item * CFrame.new(0.3, 0, 0) * CFrame.Angles(0, v9, 0) * cframe)
			end
		elseif scene.model then
			scene.model:PivotTo(CFrame.Angles(0, v9, 0) * cframe)
		end
	end
	local function spin(p): boolean
		if not (data.isOpen() and frame.Visible) or v3 ~= "skin" or v5 then return true end
		if v8 ~= solidRoom() then -- inferred equivalent call
			task.defer(v.place, v6)
			return true
		end
		if flag or motion.reduced() then return true end
		v9 += math.rad(14) * p
		turn()
		return false
	end

	local frame4, v11, uiScale
	local function drawTag(tag)
		local box = avatar("TagShopBackdrop").box
		if not frame4 then
			frame4 = VB_UI.new("Frame", box, {
				Name = "StageNametag",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = fromOffset(260, 44),
				ZIndex = 8,
			})
		end
		if frame4:GetAttribute("Tag") == (tag and tag.Id) then return end
		frame4:SetAttribute("Tag", tag and tag.Id or nil)
		box:SetAttribute("PreviewTag", tag and tag.Id or nil)
		frame4:ClearAllChildren()
		v11 = nil
		if tag then
			local frame5 = VB_UI.new("Frame", frame4, {
				AnchorPoint = Vector2.one / 2,
				Position = fromScale(0.5, 0.5),
				Size = fromOffset(10, 40),
			})
			uiScale = VB_UI.new("UIScale", frame5, {})
			v11 = VB_NametagStyles.build(frame5, tag, { size = 30, height = 40 })
			frame5.Size = fromOffset(math.ceil(v11.width) + 4, 40)
			uiScale.Scale = math.min(1, frame.AbsoluteSize.X * 0.9 / math.max(1, v11.width))
		end
	end
	function v.tickTag(tag)
		if v11 and v11.animated and frame.Visible then VB_NametagStyles.apply(v11, tag) end
	end

	function v.draw()
		local v12 = v.inRoom()
		local visible = data.isOpen() and v3 ~= nil and (v12 or v6 ~= nil)
		frame.Visible = visible
		if not visible then
			show(nil) -- inferred equivalent call
			dropBody() -- inferred equivalent call
			scene:clear()
			return
		end
		local isSkin = v3 == "skin"
		local v13 = v5 and not (isSkin and v4.Facing)
		frame3.Visible = isSkin and not v4.Facing
		frame2.Visible = v3 == "pedal"
		show(isSkin and v13 and "ShopBackdrop" or v3 == "tag" and "TagShopBackdrop" or nil)
		if isSkin and v13 then v2.trySkin(v10.ShopBackdrop.box, v4, SkinPreview) end
		if v3 == "tag" then drawTag(v4) end
		local v14 = isSkin and not v13

		local v15 = solidRoom() -- inferred equivalent call
		viewportFrame.Visible = v14 and not v15
		text.Visible = v14 and not flag and VB_UI.device ~= "phone"
		if not (v14 and v15) then
			dropBody() -- inferred equivalent call
		end
		if not v14 or v15 then scene:clear() end
		if not v14 then return end
		if v15 then
			if skinId ~= v4.SkinId then
				dropBody() -- inferred equivalent call

				skinId = v4.SkinId
				copy = SkinPreview.copy(v4, 3.2)
				item = VB_UI.room.item(copy)
				if not item then
					copy = nil
					skinId = nil
				end
			end
		elseif scene.skinId ~= v4.SkinId then
			scene:show(v4, false)
		end
		if not v15 then
			scene.zoom = if frame.AbsoluteSize.Y > frame.AbsoluteSize.X then 1.3 else 1.1
			scene:frame()
		end
		turn()
		if not flag then motion.follow(v, spin) end
	end

	function v.place(parent)
		v6 = parent
		v7, v8 = v.inRoom(), solidRoom() -- inferred equivalent call
		if v7 then
			local v12 = data.root.AbsoluteSize.X / data.root.UIScale.Scale - data.size.X - 24
			local root = data.root
			local udim = fromOffset(16, 16)
			local udim2 = UDim2.new(0, v12 - 32, 1, -32)
			frame.Parent = root
			frame.Position = udim
			frame.Size = udim2
			frame3.Position, text.Position = UDim2.new(0.5, 0, 1, -8), UDim2.new(0.5, 0, 1, -62)
		elseif parent then
			local udim = UDim2.new()
			local udim2 = fromScale(1, 1)
			frame.Parent = parent
			frame.Position = udim
			frame.Size = udim2
			frame3.Position, text.Position = UDim2.new(0.5, 0, 1, -8), UDim2.new(0.5, 0, 1, -58)
		end
		v.draw()
	end

	function v.skin(p)
		if v3 == "skin" and v4 == p then return end
		if v3 ~= "skin" or v4.InstrumentType ~= p.InstrumentType then
			v9 = math.rad(-18)
			flag = false
		end
		v3 = "skin"
		v4 = p
		v.draw()
	end
	function v.pedal(p, callback)
		if v3 == "pedal" and v4 == p then return end
		v3 = "pedal"
		v4 = p
		VB_UI.clear(frame2)
		callback(frame2, p)
		v.draw()
	end
	function v.tag(tag)
		if v3 == "tag" and v4 == tag then return end
		v3 = "tag"
		v4 = tag
		v.draw()
	end
	function v.clear()
		v3 = nil
		v4 = nil
		v.draw()
	end
	function v.close()
		v.draw()
	end

	frame.InputBegan:Connect(function(input)
		if
			v3 ~= "skin"
			or v5
			or input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local x = input.Position.X
		local v12 = v9
		flag = true
		text.Visible = false
		local inputEndedConnection
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input2)
			if
				input2 == input
				or input.UserInputType == Enum.UserInputType.MouseButton1
				and input2.UserInputType == Enum.UserInputType.MouseMovement
			then
				v9 = v12 + (input2.Position.X - x) * 0.011
				turn()
			end
		end)
		inputEndedConnection = UserInputService.InputEnded:Connect(function(input2)
			if input2 == input then
				inputChangedConnection:Disconnect()
				inputEndedConnection:Disconnect()
			end
		end)
	end)
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if frame.Visible then
			fitAvatar()
			turn()
		end
	end)
	return v
end