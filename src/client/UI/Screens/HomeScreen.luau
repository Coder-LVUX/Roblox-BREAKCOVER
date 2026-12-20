--!strict

export type HomeCallbacks = {
	OnPlayClicked: (() -> ())?,
	OnLoadoutClicked: (() -> ())?,
	OnSettingsClicked: (() -> ())?,
}

local HomeScreen = {}
HomeScreen.__index = HomeScreen

export type HomeScreenInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_playerNameLabel: TextLabel?,
		_callbacks: HomeCallbacks,
		_connections: { RBXScriptConnection },
	},
	HomeScreen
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

function HomeScreen.new(callbacks: HomeCallbacks?): HomeScreenInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_playerNameLabel = nil :: TextLabel?,
		_callbacks = callbacks or {},
		_connections = {} :: { RBXScriptConnection },
	}, HomeScreen)

	return self
end

local function createMenuButton(
	parent: GuiObject,
	name: string,
	text: string,
	bgColor: Color3,
	layoutOrder: number
): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.LayoutOrder = layoutOrder
	btn.Size = UDim2.new(1, 0, 0, 52)
	btn.BackgroundColor3 = bgColor
	btn.Font = Enum.Font.GothamBlack
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(248, 250, 252)
	btn.TextSize = 16
	btn.AutoButtonColor = false
	btn.Parent = parent
	createCorner(btn, 10)
	return btn
end

function HomeScreen:Init(playerGui: PlayerGui, playerName: string?)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverHomeScreen"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundTransparency = 1
	backdrop.Parent = screenGui

	-- Left Navigation Sidebar (Military Tactical Theme)
	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Position = UDim2.fromOffset(32, 32)
	sidebar.Size = UDim2.new(0, 320, 1, -64)
	sidebar.BackgroundColor3 = Color3.fromRGB(22, 25, 30)
	sidebar.BackgroundTransparency = 0.08
	sidebar.BorderSizePixel = 0
	sidebar.Parent = backdrop
	createCorner(sidebar, 8)
	createStroke(sidebar, Color3.fromRGB(64, 70, 80), 1.5)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Position = UDim2.fromOffset(28, 32)
	titleLabel.Size = UDim2.new(1, -56, 0, 44)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Text = "BREAKCOVER"
	titleLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
	titleLabel.TextSize = 36
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = sidebar

	local subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.Position = UDim2.fromOffset(28, 76)
	subtitleLabel.Size = UDim2.new(1, -56, 0, 20)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Font = Enum.Font.GothamMedium
	subtitleLabel.Text = "TACTICAL COVER SHOOTER"
	subtitleLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
	subtitleLabel.TextSize = 13
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	subtitleLabel.Parent = sidebar

	local menuContainer = Instance.new("Frame")
	menuContainer.Name = "MenuContainer"
	menuContainer.Position = UDim2.fromOffset(28, 140)
	menuContainer.Size = UDim2.new(1, -56, 0, 220)
	menuContainer.BackgroundTransparency = 1
	menuContainer.Parent = sidebar

	local menuLayout = Instance.new("UIListLayout")
	menuLayout.Padding = UDim.new(0, 14)
	menuLayout.SortOrder = Enum.SortOrder.LayoutOrder
	menuLayout.Parent = menuContainer

	local playBtn = createMenuButton(menuContainer, "PlayButton", "CHƠI NGAY", Color3.fromRGB(180, 95, 24), 1)
	local loadoutBtn = createMenuButton(menuContainer, "LoadoutButton", "KHO VŨ KHÍ", Color3.fromRGB(32, 36, 43), 2)
	local settingsBtn = createMenuButton(menuContainer, "SettingsButton", "CÀI ĐẶT", Color3.fromRGB(32, 36, 43), 3)

	table.insert(
		self._connections,
		playBtn.MouseButton1Click:Connect(function()
			if self._callbacks.OnPlayClicked then
				self._callbacks.OnPlayClicked()
			end
		end)
	)
	table.insert(
		self._connections,
		loadoutBtn.MouseButton1Click:Connect(function()
			if self._callbacks.OnLoadoutClicked then
				self._callbacks.OnLoadoutClicked()
			end
		end)
	)
	table.insert(
		self._connections,
		settingsBtn.MouseButton1Click:Connect(function()
			if self._callbacks.OnSettingsClicked then
				self._callbacks.OnSettingsClicked()
			end
		end)
	)

	-- Player badge at bottom of sidebar
	local playerBadge = Instance.new("Frame")
	playerBadge.Name = "PlayerBadge"
	playerBadge.AnchorPoint = Vector2.new(0, 1)
	playerBadge.Position = UDim2.new(0, 28, 1, -28)
	playerBadge.Size = UDim2.new(1, -56, 0, 52)
	playerBadge.BackgroundColor3 = Color3.fromRGB(32, 36, 43)
	playerBadge.BorderSizePixel = 0
	playerBadge.Parent = sidebar
	createCorner(playerBadge, 6)
	createStroke(playerBadge, Color3.fromRGB(64, 70, 80), 1)

	local playerNameLabel = Instance.new("TextLabel")
	playerNameLabel.Position = UDim2.fromOffset(16, 0)
	playerNameLabel.Size = UDim2.new(1, -32, 1, 0)
	playerNameLabel.BackgroundTransparency = 1
	playerNameLabel.Font = Enum.Font.GothamBold
	playerNameLabel.Text = "Người chơi: " .. (playerName or "Guest")
	playerNameLabel.TextColor3 = Color3.fromRGB(226, 232, 240)
	playerNameLabel.TextSize = 14
	playerNameLabel.TextXAlignment = Enum.TextXAlignment.Left
	playerNameLabel.Parent = playerBadge
	self._playerNameLabel = playerNameLabel
end

function HomeScreen:SetPlayerName(name: string)
	if self._playerNameLabel then
		self._playerNameLabel.Text = "Người chơi: " .. name
	end
end

function HomeScreen:Show()
	if self._screenGui then
		self._screenGui.Enabled = true
	end
end

function HomeScreen:Hide()
	if self._screenGui then
		self._screenGui.Enabled = false
	end
end

function HomeScreen:Destroy()
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
	table.clear(self._connections)

	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return HomeScreen
