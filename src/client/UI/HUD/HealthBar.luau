--!strict
-- HUD-01: Góc dưới trái hiện HP dạng số và thanh máu

local HealthBar = {}
local PlayerConfig = require(game:GetService("ReplicatedStorage").Shared.Config.PlayerConfig)

local fillBar: Frame? = nil
local hpLabel: TextLabel? = nil

function HealthBar.Init(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "HealthBar"
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.Position = UDim2.new(0, 24, 1, -24)
	frame.Size = UDim2.fromOffset(240, 44)
	frame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	frame.BackgroundTransparency = 0.25
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "HPLabel"
	label.Size = UDim2.new(1, -16, 0, 22)
	label.Position = UDim2.fromOffset(8, 2)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.TextColor3 = Color3.fromRGB(245, 245, 245)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = string.format("%d / %d HP", PlayerConfig.MaximumHealth, PlayerConfig.MaximumHealth)
	label.Parent = frame

	local bgBar = Instance.new("Frame")
	bgBar.Name = "BarBackground"
	bgBar.Size = UDim2.new(1, -16, 0, 10)
	bgBar.Position = UDim2.new(0, 8, 1, -16)
	bgBar.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
	bgBar.BorderSizePixel = 0
	bgBar.Parent = frame

	local bgCorner = Instance.new("UICorner")
	bgCorner.CornerRadius = UDim.new(0, 4)
	bgCorner.Parent = bgBar

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(76, 209, 118)
	fill.BorderSizePixel = 0
	fill.Parent = bgBar

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 4)
	fillCorner.Parent = fill

	fillBar = fill
	hpLabel = label
end

function HealthBar.Update(hp: number, maxHp: number)
	if not fillBar or not hpLabel then
		return
	end
	local clamped = math.clamp(hp, 0, maxHp)
	local ratio = if maxHp > 0 then clamped / maxHp else 0
	fillBar.Size = UDim2.fromScale(ratio, 1)
	hpLabel.Text = string.format("%d / %d HP", math.floor(clamped), math.floor(maxHp))

	if ratio <= 0.25 then
		fillBar.BackgroundColor3 = Color3.fromRGB(235, 77, 75)
	elseif ratio <= 0.5 then
		fillBar.BackgroundColor3 = Color3.fromRGB(240, 147, 43)
	else
		fillBar.BackgroundColor3 = Color3.fromRGB(76, 209, 118)
	end
end

return HealthBar
