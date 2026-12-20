--!strict

export type LobbyPlayerInfo = {
	Name: string,
	IsReady: boolean,
}

export type LobbyCallbacks = {
	OnToggleReady: (() -> ())?,
	OnSelectMap: ((mapId: string) -> ())?,
}

local LobbyScreen = {}
LobbyScreen.__index = LobbyScreen

local AVAILABLE_MAPS = {
	{ Id = "Warehouse", Label = "Warehouse (1v1)" },
}

export type LobbyScreenInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_readyButton: TextButton?,
		_statusLabel: TextLabel?,
		_playerListFrame: Frame?,
		_mapButtons: { [string]: TextButton },
		_selectedMapId: string,
		_isReady: boolean,
		_callbacks: LobbyCallbacks,
		_connections: { RBXScriptConnection },
	},
	LobbyScreen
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

function LobbyScreen.new(callbacks: LobbyCallbacks?): LobbyScreenInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_readyButton = nil :: TextButton?,
		_statusLabel = nil :: TextLabel?,
		_playerListFrame = nil :: Frame?,
		_mapButtons = {} :: { [string]: TextButton },
		_selectedMapId = "Warehouse",
		_isReady = false,
		_callbacks = callbacks or {},
		_connections = {} :: { RBXScriptConnection },
	}, LobbyScreen)

	return self
end

function LobbyScreen:_updateMapSelectionVisuals()
	for mapId, button in pairs(self._mapButtons) do
		local isSelected = mapId == self._selectedMapId
		button.BackgroundColor3 = if isSelected then Color3.fromRGB(180, 95, 24) else Color3.fromRGB(22, 25, 30)
		button.TextColor3 = if isSelected then Color3.fromRGB(238, 240, 244) else Color3.fromRGB(154, 162, 174)
	end
end

function LobbyScreen:Init(playerGui: PlayerGui)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverLobbyScreen"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
	backdrop.BackgroundTransparency = 0.2
	backdrop.BorderSizePixel = 0
	backdrop.Parent = screenGui

	local container = Instance.new("Frame")
	container.Name = "MainContainer"
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.Size = UDim2.fromOffset(720, 460)
	container.BackgroundColor3 = Color3.fromRGB(22, 25, 30)
	container.BorderSizePixel = 0
	container.Parent = backdrop
	createCorner(container, 8)
	createStroke(container, Color3.fromRGB(64, 70, 80), 1.5)

	-- Header
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.Position = UDim2.fromOffset(28, 22)
	titleLabel.Size = UDim2.fromOffset(400, 38)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBlack
	titleLabel.Text = "BREAKCOVER"
	titleLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
	titleLabel.TextSize = 32
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = container

	local subtitleLabel = Instance.new("TextLabel")
	subtitleLabel.Name = "SubtitleLabel"
	subtitleLabel.Position = UDim2.fromOffset(28, 60)
	subtitleLabel.Size = UDim2.fromOffset(400, 20)
	subtitleLabel.BackgroundTransparency = 1
	subtitleLabel.Font = Enum.Font.GothamMedium
	subtitleLabel.Text = "TACTICAL COVER SHOOTER • LOBBY"
	subtitleLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
	subtitleLabel.TextSize = 13
	subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	subtitleLabel.Parent = container

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.AnchorPoint = Vector2.new(1, 0)
	statusLabel.Position = UDim2.new(1, -28, 0, 32)
	statusLabel.Size = UDim2.fromOffset(240, 28)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Font = Enum.Font.GothamBold
	statusLabel.Text = "Đang chờ người chơi..."
	statusLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
	statusLabel.TextSize = 14
	statusLabel.TextXAlignment = Enum.TextXAlignment.Right
	statusLabel.Parent = container
	self._statusLabel = statusLabel

	-- Left Panel: Player List
	local playerPanel = Instance.new("Frame")
	playerPanel.Name = "PlayerPanel"
	playerPanel.Position = UDim2.fromOffset(28, 100)
	playerPanel.Size = UDim2.fromOffset(320, 256)
	playerPanel.BackgroundColor3 = Color3.fromRGB(32, 36, 43)
	playerPanel.BorderSizePixel = 0
	playerPanel.Parent = container
	createCorner(playerPanel, 6)
	createStroke(playerPanel, Color3.fromRGB(64, 70, 80), 1)

	local playerHeader = Instance.new("TextLabel")
	playerHeader.Position = UDim2.fromOffset(14, 10)
	playerHeader.Size = UDim2.new(1, -28, 0, 22)
	playerHeader.BackgroundTransparency = 1
	playerHeader.Font = Enum.Font.GothamBold
	playerHeader.Text = "NGƯỜI CHƠI TRONG PHÒNG"
	playerHeader.TextColor3 = Color3.fromRGB(148, 163, 184)
	playerHeader.TextSize = 12
	playerHeader.TextXAlignment = Enum.TextXAlignment.Left
	playerHeader.Parent = playerPanel

	local playerListFrame = Instance.new("Frame")
	playerListFrame.Name = "PlayerListFrame"
	playerListFrame.Position = UDim2.fromOffset(12, 40)
	playerListFrame.Size = UDim2.new(1, -24, 1, -52)
	playerListFrame.BackgroundTransparency = 1
	playerListFrame.Parent = playerPanel
	self._playerListFrame = playerListFrame

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = playerListFrame

	-- Right Panel: Map Selection
	local mapPanel = Instance.new("Frame")
	mapPanel.Name = "MapPanel"
	mapPanel.Position = UDim2.fromOffset(368, 100)
	mapPanel.Size = UDim2.fromOffset(324, 256)
	mapPanel.BackgroundColor3 = Color3.fromRGB(32, 36, 43)
	mapPanel.BorderSizePixel = 0
	mapPanel.Parent = container
	createCorner(mapPanel, 6)
	createStroke(mapPanel, Color3.fromRGB(64, 70, 80), 1)

	local mapHeader = Instance.new("TextLabel")
	mapHeader.Position = UDim2.fromOffset(14, 10)
	mapHeader.Size = UDim2.new(1, -28, 0, 22)
	mapHeader.BackgroundTransparency = 1
	mapHeader.Font = Enum.Font.GothamBold
	mapHeader.Text = "CHỌN BẢN ĐỒ"
	mapHeader.TextColor3 = Color3.fromRGB(148, 163, 184)
	mapHeader.TextSize = 12
	mapHeader.TextXAlignment = Enum.TextXAlignment.Left
	mapHeader.Parent = mapPanel

	local mapListFrame = Instance.new("Frame")
	mapListFrame.Position = UDim2.fromOffset(12, 40)
	mapListFrame.Size = UDim2.new(1, -24, 1, -52)
	mapListFrame.BackgroundTransparency = 1
	mapListFrame.Parent = mapPanel

	local mapLayout = Instance.new("UIListLayout")
	mapLayout.Padding = UDim.new(0, 10)
	mapLayout.SortOrder = Enum.SortOrder.LayoutOrder
	mapLayout.Parent = mapListFrame

	for index, mapInfo in ipairs(AVAILABLE_MAPS) do
		local mapBtn = Instance.new("TextButton")
		mapBtn.Name = "Map_" .. mapInfo.Id
		mapBtn.LayoutOrder = index
		mapBtn.Size = UDim2.new(1, 0, 0, 46)
		mapBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
		mapBtn.Font = Enum.Font.GothamBold
		mapBtn.Text = mapInfo.Label
		mapBtn.TextColor3 = Color3.fromRGB(203, 213, 225)
		mapBtn.TextSize = 14
		mapBtn.AutoButtonColor = false
		mapBtn.Parent = mapListFrame
		createCorner(mapBtn, 8)

		self._mapButtons[mapInfo.Id] = mapBtn
		local conn = mapBtn.MouseButton1Click:Connect(function()
			self._selectedMapId = mapInfo.Id
			self:_updateMapSelectionVisuals()
			if self._callbacks.OnSelectMap then
				self._callbacks.OnSelectMap(mapInfo.Id)
			end
		end)
		table.insert(self._connections, conn)
	end
	self:_updateMapSelectionVisuals()

	-- Bottom Ready Button
	local readyButton = Instance.new("TextButton")
	readyButton.Name = "ReadyButton"
	readyButton.AnchorPoint = Vector2.new(0.5, 1)
	readyButton.Position = UDim2.new(0.5, 0, 1, -24)
	readyButton.Size = UDim2.fromOffset(260, 52)
	readyButton.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
	readyButton.Font = Enum.Font.GothamBlack
	readyButton.Text = "SẴN SÀNG"
	readyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	readyButton.TextSize = 18
	readyButton.AutoButtonColor = false
	readyButton.Parent = container
	createCorner(readyButton, 6)
	self._readyButton = readyButton

	local readyConn = readyButton.MouseButton1Click:Connect(function()
		self:SetReadyState(not self._isReady)
		if self._callbacks.OnToggleReady then
			self._callbacks.OnToggleReady()
		end
	end)
	table.insert(self._connections, readyConn)
end

function LobbyScreen:SetReadyState(isReady: boolean)
	self._isReady = isReady
	if not self._readyButton then
		return
	end

	if isReady then
		self._readyButton.BackgroundColor3 = Color3.fromRGB(185, 28, 28)
		self._readyButton.Text = "HỦY SẴN SÀNG"
	else
		self._readyButton.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
		self._readyButton.Text = "SẴN SÀNG"
	end
end

function LobbyScreen:SetStatusText(text: string)
	if self._statusLabel then
		self._statusLabel.Text = text
	end
end

function LobbyScreen:SetPlayers(players: { LobbyPlayerInfo })
	if not self._playerListFrame then
		return
	end

	for _, child in ipairs(self._playerListFrame:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for index, info in ipairs(players) do
		local row = Instance.new("Frame")
		row.Name = "PlayerRow_" .. tostring(index)
		row.LayoutOrder = index
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
		row.BorderSizePixel = 0
		row.Parent = self._playerListFrame
		createCorner(row, 6)

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Position = UDim2.fromOffset(12, 0)
		nameLabel.Size = UDim2.new(0.65, -12, 1, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Font = Enum.Font.GothamMedium
		nameLabel.Text = info.Name
		nameLabel.TextColor3 = Color3.fromRGB(241, 245, 249)
		nameLabel.TextSize = 14
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		nameLabel.Parent = row

		local stateLabel = Instance.new("TextLabel")
		stateLabel.AnchorPoint = Vector2.new(1, 0)
		stateLabel.Position = UDim2.new(1, -12, 0, 0)
		stateLabel.Size = UDim2.fromScale(0.35, 1)
		stateLabel.BackgroundTransparency = 1
		stateLabel.Font = Enum.Font.GothamBold
		stateLabel.Text = if info.IsReady then "SẴN SÀNG" else "ĐANG CHỜ"
		stateLabel.TextColor3 = if info.IsReady then Color3.fromRGB(52, 211, 153) else Color3.fromRGB(148, 163, 184)
		stateLabel.TextSize = 12
		stateLabel.TextXAlignment = Enum.TextXAlignment.Right
		stateLabel.Parent = row
	end
end

function LobbyScreen:Show()
	if self._screenGui then
		self._screenGui.Enabled = true
	end
end

function LobbyScreen:Hide()
	if self._screenGui then
		self._screenGui.Enabled = false
	end
end

function LobbyScreen:Destroy()
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
	table.clear(self._connections)
	table.clear(self._mapButtons)

	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return LobbyScreen
