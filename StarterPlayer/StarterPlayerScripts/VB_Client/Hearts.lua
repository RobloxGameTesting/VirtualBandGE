local TweenService = game:GetService("TweenService")

local Hearts = {}

Hearts.LOOK = {
	pink = Color3.fromRGB(235, 70, 130),
	light = Color3.fromRGB(255, 160, 205),
	violet = Color3.fromRGB(170, 110, 255),
	hearts = {
		Color3.fromRGB(255, 95, 150), Color3.fromRGB(255, 140, 190), Color3.fromRGB(190, 120, 255),
		Color3.fromRGB(255, 200, 225), Color3.fromRGB(255, 70, 110),
	},
}
local look = Hearts.LOOK

function Hearts.shortName(value, p)
	local v = utf8.len(value)
	if v and p < v then return value:sub(1, utf8.offset(value, p) - 1) .. "…" end
	return value
end

function Hearts.float(parent, p, p2, count)
	local absolutePosition = parent.AbsolutePosition
	for _ = 1, count do
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Text = "♥"
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextSize = math.random(14, 28)
		textLabel.TextColor3 = look.hearts[math.random(#look.hearts)]
		textLabel.TextTransparency = 1
		textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		textLabel.Size = UDim2.fromOffset(30, 30)
		textLabel.ZIndex = 200
		local v = p.X - absolutePosition.X + (math.random() - 0.5) * p2
		local v2 = p.Y - absolutePosition.Y
		textLabel.Position = UDim2.fromOffset(v, v2)
		textLabel.Rotation = math.random(-25, 25)
		textLabel.Parent = parent
		local v3 = math.random() * 0.35
		local v4 = 1.1 + math.random() * 0.8
		TweenService:Create(
			textLabel,
			TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, v3),
			{ TextTransparency = 0 }
		)
			:Play()
		TweenService:Create(
			textLabel,
			TweenInfo.new(v4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, v3),
			{
				Position = UDim2.fromOffset(v + math.random(-30, 30), v2 - math.random(50, 120)),
				Rotation = textLabel.Rotation + math.random(-40, 40),
			}
		)
			:Play()
		task.delay(v3 + v4 * 0.5, function()
			if textLabel.Parent then
				TweenService:Create(textLabel, TweenInfo.new(v4 * 0.5), { TextTransparency = 1 }):Play()
			end
		end)
		task.delay(v3 + v4 + 0.1, function() textLabel:Destroy() end)
	end
end

return Hearts