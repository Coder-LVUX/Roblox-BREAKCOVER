--!strict
-- HUD-03: Hiện độ bền chắn đang dùng khi núp; <= 25% hiện cảnh báo "Sắp vỡ"

local CoverHealth = {}
local CoverConfig = require(game:GetService("ReplicatedStorage").Shared.Config.CoverConfig)

local container: Frame? = nil
local fillBar: Frame? = nil
local statusLabel: TextLabel? = nil

function CoverHealth.Init(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "CoverHealth"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.fromScale(0.5, 0.78)
	frame.Size = UDim2.fromOffset(220, 34)
	frame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	frame.BackgroundTransparency = 0.25
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Name = "StatusLabel"
	label.Size = UDim2.new(1, -12, 0, 18)
	label.Position = UDim2.fromOffset(6, 2)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.Text = "Vật chắn: 100%"
	label.Parent = frame

	local bgBar = Instance.new("Frame")
	bgBar.Name = "BarBackground"
	bgBar.Size = UDim2.new(1, -12, 0, 8)
	bgBar.Position = UDim2.new(0, 6, 1, -12)
	bgBar.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
	bgBar.BorderSizePixel = 0
	bgBar.Parent = frame

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(100, 181, 246)
	fill.BorderSizePixel = 0
	fill.Parent = bgBar

	container = frame
	fillBar = fill
	statusLabel = label
end

function CoverHealth.Update(inCover: boolean, hp: number, maxHp: number)
	if not container or not fillBar or not statusLabel then
		return
	end
	if not inCover or maxHp <= 0 then
		container.Visible = false
		return
	end

	container.Visible = true
	local ratio = math.clamp(hp / maxHp, 0, 1)
	local pct = math.floor(ratio * 100 + 0.5)
	fillBar.Size = UDim2.fromScale(ratio, 1)

	if ratio <= CoverConfig.DamageThresholds[3] then
		fillBar.BackgroundColor3 = Color3.fromRGB(235, 77, 75)
		statusLabel.TextColor3 = Color3.fromRGB(255, 118, 117)
		statusLabel.Text = string.format("⚠ Sắp vỡ (%d%%)", pct)
	else
		fillBar.BackgroundColor3 = Color3.fromRGB(100, 181, 246)
		statusLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
		statusLabel.Text = string.format("Độ bền chắn: %d%%", pct)
	end
end

return CoverHealth
