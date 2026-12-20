--!strict

local ResultScreen = {}
local screenGui: ScreenGui? = nil
local titleLabel: TextLabel? = nil
local detailLabel: TextLabel? = nil

function ResultScreen.Init(parent: PlayerGui)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BreakcoverResultScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 30
	gui.Enabled = false
	gui.Parent = parent

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(460, 180)
	panel.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	panel.BackgroundTransparency = 0.08
	panel.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = panel

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -32, 0, 72)
	title.Position = UDim2.fromOffset(16, 24)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextSize = 30
	title.Parent = panel

	local detail = Instance.new("TextLabel")
	detail.Size = UDim2.new(1, -32, 0, 48)
	detail.Position = UDim2.fromOffset(16, 104)
	detail.BackgroundTransparency = 1
	detail.Font = Enum.Font.GothamBold
	detail.TextColor3 = Color3.fromRGB(190, 198, 210)
	detail.TextSize = 16
	detail.TextWrapped = true
	detail.Parent = panel

	screenGui = gui
	titleLabel = title
	detailLabel = detail
end

function ResultScreen.Show(title: string, detail: string)
	if screenGui then
		screenGui.Enabled = true
	end
	if titleLabel then
		titleLabel.Text = title
	end
	if detailLabel then
		detailLabel.Text = detail
	end
end

function ResultScreen.Hide()
	if screenGui then
		screenGui.Enabled = false
	end
end

return ResultScreen
