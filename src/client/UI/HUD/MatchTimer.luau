--!strict
-- HUD-04: Giữa mép trên hiện tỷ số, thời gian còn lại và trạng thái vùng chiếm từ giây 60

local MatchTimer = {}
local MatchConfig = require(game:GetService("ReplicatedStorage").Shared.Config.MatchConfig)

local scoreLabel: TextLabel? = nil
local timerLabel: TextLabel? = nil
local captureFrame: Frame? = nil
local captureLabel: TextLabel? = nil
local captureFill: Frame? = nil

function MatchTimer.Init(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "MatchTimer"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 16)
	frame.Size = UDim2.fromOffset(260, 44)
	frame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	frame.BackgroundTransparency = 0.25
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local sLabel = Instance.new("TextLabel")
	sLabel.Name = "ScoreLabel"
	sLabel.Size = UDim2.fromOffset(260, 20)
	sLabel.Position = UDim2.fromOffset(0, 2)
	sLabel.BackgroundTransparency = 1
	sLabel.Font = Enum.Font.GothamBold
	sLabel.TextSize = 13
	sLabel.TextColor3 = Color3.fromRGB(190, 198, 210)
	sLabel.Text = "A: 0   •   B: 0"
	sLabel.Parent = frame

	local tLabel = Instance.new("TextLabel")
	tLabel.Name = "TimerLabel"
	tLabel.Size = UDim2.fromOffset(260, 24)
	tLabel.Position = UDim2.fromOffset(0, 18)
	tLabel.BackgroundTransparency = 1
	tLabel.Font = Enum.Font.GothamBlack
	tLabel.TextSize = 20
	tLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	local minutes = math.floor(MatchConfig.RoundDuration / 60)
	local seconds = MatchConfig.RoundDuration % 60
	tLabel.Text = string.format("%02d:%02d", minutes, seconds)
	tLabel.Parent = frame

	local cFrame = Instance.new("Frame")
	cFrame.Name = "CaptureStatus"
	cFrame.AnchorPoint = Vector2.new(0.5, 0)
	cFrame.Position = UDim2.new(0.5, 0, 0, 66)
	cFrame.Size = UDim2.fromOffset(220, 28)
	cFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	cFrame.BackgroundTransparency = 0.25
	cFrame.BorderSizePixel = 0
	cFrame.Visible = false
	cFrame.Parent = parent

	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 6)
	cCorner.Parent = cFrame

	local cLabel = Instance.new("TextLabel")
	cLabel.Name = "CaptureLabel"
	cLabel.Size = UDim2.new(1, -12, 0, 16)
	cLabel.Position = UDim2.fromOffset(6, 2)
	cLabel.BackgroundTransparency = 1
	cLabel.Font = Enum.Font.GothamBold
	cLabel.TextSize = 12
	cLabel.TextColor3 = Color3.fromRGB(255, 213, 79)
	cLabel.Text = "VÙNG CHIẾM ĐANG MỞ"
	cLabel.Parent = cFrame

	local cBg = Instance.new("Frame")
	cBg.Size = UDim2.new(1, -12, 0, 5)
	cBg.Position = UDim2.new(0, 6, 1, -8)
	cBg.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
	cBg.BorderSizePixel = 0
	cBg.Parent = cFrame

	local cFill = Instance.new("Frame")
	cFill.Size = UDim2.fromScale(0, 1)
	cFill.BackgroundColor3 = Color3.fromRGB(255, 213, 79)
	cFill.BorderSizePixel = 0
	cFill.Parent = cBg

	scoreLabel = sLabel
	timerLabel = tLabel
	captureFrame = cFrame
	captureLabel = cLabel
	captureFill = cFill
end

function MatchTimer.Update(
	scoreA: number,
	scoreB: number,
	remainingSeconds: number,
	captureOpen: boolean,
	captureOwner: string?,
	captureProgress: number
)
	if scoreLabel then
		scoreLabel.Text = string.format("A: %d   •   B: %d", scoreA, scoreB)
	end

	if timerLabel then
		local sec = math.max(0, math.ceil(remainingSeconds))
		local mins = math.floor(sec / 60)
		local rem = sec % 60
		timerLabel.Text = string.format("%02d:%02d", mins, rem)
	end

	if captureFrame and captureLabel and captureFill then
		captureFrame.Visible = captureOpen
		if captureOpen then
			local requiredDuration = MatchConfig.Capture.RequiredHoldDuration
			local ratio = math.clamp(captureProgress / requiredDuration, 0, 1)
			captureFill.Size = UDim2.fromScale(ratio, 1)
			captureLabel.Text = if captureOwner
				then string.format("Đang giữ: %s (%.1fs / %gs)", captureOwner, captureProgress, requiredDuration)
				else "Vùng chiếm: Trống"
		end
	end
end

return MatchTimer
