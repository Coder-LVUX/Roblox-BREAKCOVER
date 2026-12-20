--!strict
-- HUD-01: Hai ô lượt trượt và số giây còn lại đến lần hồi gần nhất (ẩn đồng hồ khi đầy lượt)

local SlideIndicator = {}
local SlideConfig = require(game:GetService("ReplicatedStorage").Shared.Config.SlideConfig)

local slots: { Frame } = {}
local timerLabel: TextLabel? = nil

function SlideIndicator.Init(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "SlideIndicator"
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.Position = UDim2.new(0, 276, 1, -24)
	frame.Size = UDim2.fromOffset(130, 44)
	frame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	frame.BackgroundTransparency = 0.25
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	for i = 1, SlideConfig.MaximumCharges do
		local slot = Instance.new("Frame")
		slot.Name = "Slot" .. tostring(i)
		slot.Size = UDim2.fromOffset(28, 28)
		slot.Position = UDim2.fromOffset(8 + (i - 1) * 34, 8)
		slot.BackgroundColor3 = Color3.fromRGB(66, 165, 245)
		slot.BorderSizePixel = 0
		slot.Parent = frame

		local slotCorner = Instance.new("UICorner")
		slotCorner.CornerRadius = UDim.new(0, 4)
		slotCorner.Parent = slot

		table.insert(slots, slot)
	end

	local label = Instance.new("TextLabel")
	label.Name = "RechargeTimer"
	label.Size = UDim2.fromOffset(48, 28)
	label.Position = UDim2.fromOffset(78, 8)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = Color3.fromRGB(220, 225, 235)
	label.Text = ""
	label.Visible = false
	label.Parent = frame

	timerLabel = label
end

function SlideIndicator.Update(charges: number, maxCharges: number, rechargeRemaining: number?)
	for i, slot in ipairs(slots) do
		if i <= charges then
			slot.BackgroundColor3 = Color3.fromRGB(66, 165, 245)
		else
			slot.BackgroundColor3 = Color3.fromRGB(55, 58, 68)
		end
	end

	if timerLabel then
		if charges >= maxCharges or not rechargeRemaining or rechargeRemaining <= 0 then
			timerLabel.Visible = false
		else
			timerLabel.Visible = true
			timerLabel.Text = string.format("%.1fs", rechargeRemaining)
		end
	end
end

return SlideIndicator
