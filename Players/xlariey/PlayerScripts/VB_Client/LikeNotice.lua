local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local Hearts = require(script.Parent.Hearts)
local VB_LikeNotice = ReplicatedStorage:WaitForChild("VB_LikeNotice")

local LikeNotice = {}
function LikeNotice.start()
	local screen, v = VB_UI.screen({ name = "VirtualBandNotices", layer = 20 })
	local frame = VB_UI.new("Frame", screen, {
		Name = "Hearts",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 200,
	})
	local box = VB_UI.box(v, { Name = "Likes", Position = UDim2.fromOffset(0, 12) })
	VB_UI.list(box, 6, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	local v2 = 0

	VB_LikeNotice.OnClientEvent:Connect(function(_, value)
		if typeof(value) ~= "string" or v2 >= 4 then return end
		v2 += 1
		local frame2 = VB_UI.new("Frame", box, {
			Name = "Like",
			Size = UDim2.fromOffset(0, 46),
			AutomaticSize = Enum.AutomaticSize.X,
		})
		local frame3 = VB_UI.new("Frame", frame2, {
			Name = "Pill",
			Position = UDim2.fromOffset(0, -80),
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			bg = "Raised",
			radius = "full",
			line = "Line",
			pad = { 18, 0 },
		})
		VB_UI.list(frame3, 8, true)
		VB_UI.icon(frame3, "heart", 20, "Accent", { LayoutOrder = 1 })
		VB_UI.text(frame3, Hearts.shortName(value, 20) .. " liked your playing", "strong", { LayoutOrder = 2 })
		VB_UI.motion.to(frame3, 0.3, { Position = UDim2.fromOffset(0, 0) })
		if not VB_UI.motion.reduced() then
			task.delay(0.35, function()
				if frame3.Parent then
					Hearts.float(frame, frame3.AbsolutePosition + frame3.AbsoluteSize / 2, frame3.AbsoluteSize.X, 6)
				end
			end)
		end
		task.delay(3.5, function()
			VB_UI.motion.to(
				frame3,
				0.2,
				{ Position = UDim2.fromOffset(0, -110) },
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.In
			)
			task.wait(0.22)
			frame2:Destroy()
			v2 -= 1
		end)
	end)
end

return LikeNotice