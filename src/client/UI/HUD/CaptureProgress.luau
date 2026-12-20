--!strict

export type CaptureState = "Locked" | "Neutral" | "Capturing" | "Contested" | "Captured"

local THEME = {
	PanelBg = Color3.fromRGB(22, 25, 30),
	BarBg = Color3.fromRGB(40, 45, 54),
	Border = Color3.fromRGB(64, 70, 80),
	TextPrimary = Color3.fromRGB(238, 240, 244),
	TextMuted = Color3.fromRGB(154, 162, 174),
	AmberFill = Color3.fromRGB(217, 119, 6),
	GreenFill = Color3.fromRGB(22, 163, 74),
	RedFill = Color3.fromRGB(185, 28, 28),
}

local CaptureProgress = {}
CaptureProgress.__index = CaptureProgress

export type CaptureProgressInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_container: Frame?,
		_titleLabel: TextLabel?,
		_percentLabel: TextLabel?,
		_fillBar: Frame?,
	},
	CaptureProgress
))

local function createCorner(parent: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function createStroke(parent: GuiObject, color: Color3, thickness: number)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Parent = parent
end

function CaptureProgress.new(): CaptureProgressInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_container = nil :: Frame?,
		_titleLabel = nil :: TextLabel?,
		_percentLabel = nil :: TextLabel?,
		_fillBar = nil :: Frame?,
	}, CaptureProgress)

	return self
end

function CaptureProgress:Init(playerGui: PlayerGui)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverCaptureProgress"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	local container = Instance.new("Frame")
	container.Name = "CaptureContainer"
	container.AnchorPoint = Vector2.new(0.5, 0)
	container.Position = UDim2.new(0.5, 0, 0, 74)
	container.Size = UDim2.fromOffset(300, 44)
	container.BackgroundColor3 = THEME.PanelBg
	container.BackgroundTransparency = 0.12
	container.BorderSizePixel = 0
	container.Visible = false
	container.Parent = screenGui
	createCorner(container, 6)
	createStroke(container, THEME.Border, 1)
	self._container = container

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Position = UDim2.fromOffset(12, 4)
	titleLabel.Size = UDim2.new(0.7, -12, 0, 18)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Text = "VÙNG CHIẾM ĐIỂM"
	titleLabel.TextColor3 = THEME.TextPrimary
	titleLabel.TextSize = 12
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = container
	self._titleLabel = titleLabel

	local percentLabel = Instance.new("TextLabel")
	percentLabel.AnchorPoint = Vector2.new(1, 0)
	percentLabel.Position = UDim2.new(1, -12, 0, 4)
	percentLabel.Size = UDim2.new(0.3, 0, 0, 18)
	percentLabel.BackgroundTransparency = 1
	percentLabel.Font = Enum.Font.GothamBlack
	percentLabel.Text = "0%"
	percentLabel.TextColor3 = THEME.AmberFill
	percentLabel.TextSize = 12
	percentLabel.TextXAlignment = Enum.TextXAlignment.Right
	percentLabel.Parent = container
	self._percentLabel = percentLabel

	local barBg = Instance.new("Frame")
	barBg.Position = UDim2.fromOffset(12, 26)
	barBg.Size = UDim2.new(1, -24, 0, 8)
	barBg.BackgroundColor3 = THEME.BarBg
	barBg.BorderSizePixel = 0
	barBg.Parent = container
	createCorner(barBg, 3)

	local fillBar = Instance.new("Frame")
	fillBar.Size = UDim2.fromScale(0, 1)
	fillBar.BackgroundColor3 = THEME.AmberFill
	fillBar.BorderSizePixel = 0
	fillBar.Parent = barBg
	createCorner(fillBar, 3)
	self._fillBar = fillBar
end

function CaptureProgress:Update(progress: number, state: CaptureState, isAllyCapturing: boolean?)
	if not self._container or not self._fillBar or not self._titleLabel or not self._percentLabel then
		return
	end

	if state == "Locked" then
		self._container.Visible = false
		return
	end

	self._container.Visible = true
	local clamped = math.clamp(progress, 0, 1)
	self._fillBar.Size = UDim2.fromScale(clamped, 1)
	self._percentLabel.Text = string.format("%d%%", math.round(clamped * 100))

	if state == "Contested" then
		self._titleLabel.Text = "ĐANG TRANH CHẤP"
		self._fillBar.BackgroundColor3 = THEME.AmberFill
		self._percentLabel.TextColor3 = THEME.AmberFill
	elseif state == "Captured" or state == "Capturing" then
		local ally = if isAllyCapturing == nil then true else isAllyCapturing
		self._titleLabel.Text = if ally then "PHE TA ĐANG CHIẾM" else "ĐỐI PHƯƠNG ĐANG CHIẾM"
		local color = if ally then THEME.GreenFill else THEME.RedFill
		self._fillBar.BackgroundColor3 = color
		self._percentLabel.TextColor3 = color
	else
		self._titleLabel.Text = "VÙNG CHIẾM ĐIỂM ĐANG MỞ"
		self._fillBar.BackgroundColor3 = THEME.TextMuted
		self._percentLabel.TextColor3 = THEME.TextMuted
	end
end

function CaptureProgress:Destroy()
	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return CaptureProgress
