--!strict

export type BannerTone = "Neutral" | "Win" | "Lose" | "Alert"

local THEME = {
	PanelBg = Color3.fromRGB(22, 25, 30),
	Border = Color3.fromRGB(64, 70, 80),
	TextPrimary = Color3.fromRGB(238, 240, 244),
	TextMuted = Color3.fromRGB(154, 162, 174),
	AmberAccent = Color3.fromRGB(217, 119, 6),
	GreenAccent = Color3.fromRGB(22, 163, 74),
	RedAccent = Color3.fromRGB(185, 28, 28),
}

local RoundBanner = {}
RoundBanner.__index = RoundBanner

export type RoundBannerInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_bannerFrame: Frame?,
		_accentBar: Frame?,
		_titleLabel: TextLabel?,
		_subtitleLabel: TextLabel?,
		_hideToken: number,
	},
	RoundBanner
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

function RoundBanner.new(): RoundBannerInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_bannerFrame = nil :: Frame?,
		_accentBar = nil :: Frame?,
		_titleLabel = nil :: TextLabel?,
		_subtitleLabel = nil :: TextLabel?,
		_hideToken = 0,
	}, RoundBanner)

	return self
end

function RoundBanner:Init(playerGui: PlayerGui)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverRoundBanner"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	local bannerFrame = Instance.new("Frame")
	bannerFrame.Name = "BannerFrame"
	bannerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	bannerFrame.Position = UDim2.fromScale(0.5, 0.24)
	bannerFrame.Size = UDim2.fromOffset(440, 76)
	bannerFrame.BackgroundColor3 = THEME.PanelBg
	bannerFrame.BackgroundTransparency = 0.08
	bannerFrame.BorderSizePixel = 0
	bannerFrame.Visible = false
	bannerFrame.Parent = screenGui
	createCorner(bannerFrame, 8)
	createStroke(bannerFrame, THEME.Border, 1.5)
	self._bannerFrame = bannerFrame

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 6, 1, 0)
	accentBar.BackgroundColor3 = THEME.AmberAccent
	accentBar.BorderSizePixel = 0
	accentBar.Parent = bannerFrame
	createCorner(accentBar, 3)
	self._accentBar = accentBar

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Position = UDim2.fromOffset(22, 12)
	titleLabel.Size = UDim2.new(1, -34, 0, 30)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Text = "HIỆP 1 - BẮT ĐẦU"
	titleLabel.TextColor3 = THEME.TextPrimary
	titleLabel.TextSize = 22
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = bannerFrame
	self._titleLabel = titleLabel

	local subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.Position = UDim2.fromOffset(22, 44)
	subtitleLabel.Size = UDim2.new(1, -34, 0, 20)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Font = Enum.Font.GothamMedium
	subtitleLabel.Text = "Tiêu diệt đối thủ hoặc chiếm vùng trung tâm"
	subtitleLabel.TextColor3 = THEME.TextMuted
	subtitleLabel.TextSize = 13
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	subtitleLabel.Parent = bannerFrame
	self._subtitleLabel = subtitleLabel
end

function RoundBanner:ShowBanner(title: string, subtitle: string?, tone: BannerTone?, durationSeconds: number?)
	if not self._bannerFrame or not self._titleLabel or not self._subtitleLabel or not self._accentBar then
		return
	end

	self._titleLabel.Text = title
	self._subtitleLabel.Text = subtitle or ""

	local resolvedTone: BannerTone = tone or "Neutral"
	if resolvedTone == "Win" then
		self._accentBar.BackgroundColor3 = THEME.GreenAccent
	elseif resolvedTone == "Lose" then
		self._accentBar.BackgroundColor3 = THEME.RedAccent
	elseif resolvedTone == "Alert" then
		self._accentBar.BackgroundColor3 = THEME.AmberAccent
	else
		self._accentBar.BackgroundColor3 = THEME.TextMuted
	end

	self._bannerFrame.Visible = true
	self._hideToken += 1
	local currentToken = self._hideToken
	local duration = durationSeconds or 2.5

	task.delay(duration, function()
		if self._hideToken == currentToken and self._bannerFrame then
			self._bannerFrame.Visible = false
		end
	end)
end

function RoundBanner:Hide()
	self._hideToken += 1
	if self._bannerFrame then
		self._bannerFrame.Visible = false
	end
end

function RoundBanner:Destroy()
	self._hideToken += 1
	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return RoundBanner
