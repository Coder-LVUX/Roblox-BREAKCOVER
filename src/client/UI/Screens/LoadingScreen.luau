--!strict

local LoadingScreen = {}
local screenGui: ScreenGui? = nil
local statusLabel: TextLabel? = nil

function LoadingScreen.Init(parent: PlayerGui)
	local gui = Instance.new("ScreenGui")
	gui.Name = "BreakcoverLoadingScreen"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20
	gui.Parent = parent

	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	backdrop.BackgroundTransparency = 0.2
	backdrop.Parent = gui

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromOffset(560, 80)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = Color3.fromRGB(245, 245, 245)
	label.TextSize = 28
	label.TextWrapped = true
	label.Parent = backdrop

	screenGui = gui
	statusLabel = label
end

function LoadingScreen.Show(text: string)
	if screenGui then
		screenGui.Enabled = true
	end
	if statusLabel then
		statusLabel.Text = text
	end
end

function LoadingScreen.Hide()
	if screenGui then
		screenGui.Enabled = false
	end
end

return LoadingScreen
