local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VB_UI = require(ReplicatedStorage:WaitForChild("VB_UI"))
local ShopNotifications = {}

local v = { success = "good", error = "bad" }
local v2 = {}
local flag = false
function ShopNotifications.toast(text, key, text2)
	if #v2 >= 3 then table.remove(v2, 1) end
	v2[#v2 + 1] = { text, v[key], text2 }
	if flag then return end
	flag = true
	task.spawn(function()
		while #v2 > 0 do
			local v3 = table.remove(v2, 1)
			VB_UI.toast(v3[1], v3[2], v3[3])
			task.wait(1.4)
		end
		flag = false
	end)
end

local frame
function ShopNotifications.init(p)
	frame = VB_UI.new("Frame", p, {
		Name = "Floaters",
		Size = UDim2.fromScale(1, 1),
		Active = false,
		ZIndex = 50,
	})
end
function ShopNotifications.floatText(data, p, textColor)
	if not (frame and data.Parent) then return end
	local v3 = data.AbsolutePosition - frame.AbsolutePosition + Vector2.new(8, data.AbsoluteSize.Y)
	local text = VB_UI.text(frame, p, "strong", {
		Name = "Floater",
		tx = "Coin",
		Position = UDim2.fromOffset(v3.X, v3.Y),
		TextStrokeTransparency = 0.5,
	})
	if textColor then text.TextColor3 = textColor end
	if VB_UI.motion.reduced() then
		task.delay(1.4, text.Destroy, text)
		return
	end
	VB_UI.motion.to(text, 1.4, {
		Position = UDim2.fromOffset(v3.X, v3.Y + 30),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}, Enum.EasingStyle.Quad)
	task.delay(1.45, text.Destroy, text)
end
return ShopNotifications