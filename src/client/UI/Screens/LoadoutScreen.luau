--!strict

export type WeaponSpec = {
	Id: string,
	Name: string,
	Category: "Primary" | "Secondary",
	Damage: number,
	FireRateRPM: number,
	Control: number, -- 0..100
	MagazineSize: number,
	Description: string,
}

export type LoadoutCallbacks = {
	OnSelectWeapon: ((weaponId: string, category: "Primary" | "Secondary") -> ())?,
	OnBack: (() -> ())?,
}

local WEAPON_CATALOG: { WeaponSpec } = {
	{
		Id = "AR",
		Name = "AR",
		Category = "Primary",
		Damage = 32,
		FireRateRPM = 480,
		Control = 78,
		MagazineSize = 30,
		Description = "Súng trường P0 tiêu chuẩn, bắn liên thanh và phá vật chắn.",
	},
	{
		Id = "Pistol",
		Name = "Pistol",
		Category = "Secondary",
		Damage = 25,
		FireRateRPM = 240,
		Control = 85,
		MagazineSize = 15,
		Description = "Súng lục P0 có dự trữ vô hạn và bắn từng phát.",
	},
}

local THEME = {
	PanelBg = Color3.fromRGB(22, 25, 30),
	CardBg = Color3.fromRGB(32, 36, 43),
	CardActive = Color3.fromRGB(180, 95, 24),
	Border = Color3.fromRGB(64, 70, 80),
	TextPrimary = Color3.fromRGB(238, 240, 244),
	TextMuted = Color3.fromRGB(154, 162, 174),
	BarBg = Color3.fromRGB(40, 45, 54),
	BarFill = Color3.fromRGB(217, 119, 6),
}

local LoadoutScreen = {}
LoadoutScreen.__index = LoadoutScreen

export type LoadoutScreenInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_activeTab: "Primary" | "Secondary",
		_tabButtons: { [string]: TextButton },
		_listFrame: Frame?,
		_weaponButtons: { [string]: TextButton },
		_detailNameLabel: TextLabel?,
		_detailDescLabel: TextLabel?,
		_statBars: { [string]: { Fill: Frame, ValueLabel: TextLabel } },
		_selectedPrimary: string,
		_selectedSecondary: string,
		_callbacks: LoadoutCallbacks,
		_connections: { RBXScriptConnection },
	},
	LoadoutScreen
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

function LoadoutScreen.new(callbacks: LoadoutCallbacks?): LoadoutScreenInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_activeTab = "Primary" :: "Primary" | "Secondary",
		_tabButtons = {} :: { [string]: TextButton },
		_listFrame = nil :: Frame?,
		_weaponButtons = {} :: { [string]: TextButton },
		_detailNameLabel = nil :: TextLabel?,
		_detailDescLabel = nil :: TextLabel?,
		_statBars = {} :: { [string]: { Fill: Frame, ValueLabel: TextLabel } },
		_selectedPrimary = "AR_Standard",
		_selectedSecondary = "Pistol_Standard",
		_callbacks = callbacks or {},
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutScreen)

	return self
end

function LoadoutScreen:_createStatRow(parent: GuiObject, key: string, labelText: string, layoutOrder: number)
	local row = Instance.new("Frame")
	row.LayoutOrder = layoutOrder
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = labelText
	label.TextColor3 = THEME.TextMuted
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.AnchorPoint = Vector2.new(1, 0)
	valueLabel.Position = UDim2.fromScale(1, 0)
	valueLabel.Size = UDim2.new(0.4, 0, 0, 16)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamBlack
	valueLabel.Text = "0"
	valueLabel.TextColor3 = THEME.TextPrimary
	valueLabel.TextSize = 12
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Parent = row

	local barBg = Instance.new("Frame")
	barBg.Position = UDim2.fromOffset(0, 20)
	barBg.Size = UDim2.new(1, 0, 0, 8)
	barBg.BackgroundColor3 = THEME.BarBg
	barBg.BorderSizePixel = 0
	barBg.Parent = row
	createCorner(barBg, 3)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = THEME.BarFill
	fill.BorderSizePixel = 0
	fill.Parent = barBg
	createCorner(fill, 3)

	self._statBars[key] = { Fill = fill, ValueLabel = valueLabel }
end

function LoadoutScreen:_updateStatsPanel(spec: WeaponSpec)
	if self._detailNameLabel then
		self._detailNameLabel.Text = spec.Name
	end
	if self._detailDescLabel then
		self._detailDescLabel.Text = spec.Description
	end

	local function setBar(key: string, ratio: number, text: string)
		local bar = self._statBars[key]
		if bar then
			bar.Fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
			bar.ValueLabel.Text = text
		end
	end

	setBar("Damage", spec.Damage / 50, tostring(spec.Damage))
	setBar("FireRate", spec.FireRateRPM / 900, string.format("%d RPM", spec.FireRateRPM))
	setBar("Control", spec.Control / 100, string.format("%d%%", spec.Control))
	setBar("Magazine", spec.MagazineSize / 40, string.format("%d viên", spec.MagazineSize))
end

function LoadoutScreen:_rebuildWeaponList()
	local listFrame = self._listFrame
	if not listFrame then
		return
	end

	for _, child in ipairs(listFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	table.clear(self._weaponButtons)

	for tabKey, tabBtn in pairs(self._tabButtons) do
		local active = tabKey == self._activeTab
		tabBtn.BackgroundColor3 = if active then THEME.CardActive else THEME.CardBg
		tabBtn.TextColor3 = if active then THEME.TextPrimary else THEME.TextMuted
	end

	local order = 1
	local firstSpec: WeaponSpec? = nil
	for _, spec in ipairs(WEAPON_CATALOG) do
		if spec.Category == self._activeTab then
			if not firstSpec then
				firstSpec = spec
			end
			local isEquipped = spec.Id == self._selectedPrimary or spec.Id == self._selectedSecondary
			local btn = Instance.new("TextButton")
			btn.Name = "Weapon_" .. spec.Id
			btn.LayoutOrder = order
			order += 1
			btn.Size = UDim2.new(1, 0, 0, 50)
			btn.BackgroundColor3 = if isEquipped then THEME.CardActive else THEME.CardBg
			btn.Font = Enum.Font.GothamBold
			btn.Text = if isEquipped then spec.Name .. "  [ĐANG DÙNG]" else spec.Name
			btn.TextColor3 = THEME.TextPrimary
			btn.TextSize = 13
			btn.AutoButtonColor = false
			btn.Parent = listFrame
			createCorner(btn, 6)

			self._weaponButtons[spec.Id] = btn
			table.insert(
				self._connections,
				btn.MouseButton1Click:Connect(function()
					if spec.Category == "Primary" then
						self._selectedPrimary = spec.Id
					else
						self._selectedSecondary = spec.Id
					end
					self:_rebuildWeaponList()
					self:_updateStatsPanel(spec)
					if self._callbacks.OnSelectWeapon then
						self._callbacks.OnSelectWeapon(spec.Id, spec.Category)
					end
				end)
			)
		end
	end

	if firstSpec then
		self:_updateStatsPanel(firstSpec)
	end
end

function LoadoutScreen:Init(playerGui: PlayerGui)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverLoadoutScreen"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	-- Transparent root so 3D workbench camera remains clearly visible
	local root = Instance.new("Frame")
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Parent = screenGui

	-- Left Weapon Selection Panel
	local leftPanel = Instance.new("Frame")
	leftPanel.Position = UDim2.fromOffset(32, 32)
	leftPanel.Size = UDim2.new(0, 320, 1, -64)
	leftPanel.BackgroundColor3 = THEME.PanelBg
	leftPanel.BackgroundTransparency = 0.08
	leftPanel.BorderSizePixel = 0
	leftPanel.Parent = root
	createCorner(leftPanel, 8)
	createStroke(leftPanel, THEME.Border, 1.5)

	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(20, 18)
	title.Size = UDim2.new(1, -40, 0, 32)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.Text = "KHO VŨ KHÍ"
	title.TextColor3 = THEME.TextPrimary
	title.TextSize = 24
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = leftPanel

	-- Tabs: Primary / Secondary
	local tabRow = Instance.new("Frame")
	tabRow.Position = UDim2.fromOffset(20, 62)
	tabRow.Size = UDim2.new(1, -40, 0, 34)
	tabRow.BackgroundTransparency = 1
	tabRow.Parent = leftPanel

	local function makeTab(key: "Primary" | "Secondary", text: string, xPos: UDim2)
		local btn = Instance.new("TextButton")
		btn.Position = xPos
		btn.Size = UDim2.fromScale(0.48, 1)
		btn.BackgroundColor3 = THEME.CardBg
		btn.Font = Enum.Font.GothamBold
		btn.Text = text
		btn.TextColor3 = THEME.TextMuted
		btn.TextSize = 12
		btn.AutoButtonColor = false
		btn.Parent = tabRow
		createCorner(btn, 6)
		self._tabButtons[key] = btn

		table.insert(
			self._connections,
			btn.MouseButton1Click:Connect(function()
				self._activeTab = key
				self:_rebuildWeaponList()
			end)
		)
	end

	makeTab("Primary", "VŨ KHÍ CHÍNH", UDim2.fromScale(0, 0))
	makeTab("Secondary", "VŨ KHÍ PHỤ", UDim2.fromScale(0.52, 0))

	local listFrame = Instance.new("Frame")
	listFrame.Position = UDim2.fromOffset(20, 110)
	listFrame.Size = UDim2.new(1, -40, 1, -180)
	listFrame.BackgroundTransparency = 1
	listFrame.Parent = leftPanel
	self._listFrame = listFrame

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 10)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = listFrame

	local backBtn = Instance.new("TextButton")
	backBtn.AnchorPoint = Vector2.new(0, 1)
	backBtn.Position = UDim2.new(0, 20, 1, -20)
	backBtn.Size = UDim2.new(1, -40, 0, 42)
	backBtn.BackgroundColor3 = THEME.CardBg
	backBtn.Font = Enum.Font.GothamBold
	backBtn.Text = "QUAY LẠI"
	backBtn.TextColor3 = THEME.TextPrimary
	backBtn.TextSize = 13
	backBtn.AutoButtonColor = false
	backBtn.Parent = leftPanel
	createCorner(backBtn, 6)
	createStroke(backBtn, THEME.Border, 1)

	table.insert(
		self._connections,
		backBtn.MouseButton1Click:Connect(function()
			if self._callbacks.OnBack then
				self._callbacks.OnBack()
			end
		end)
	)

	-- Bottom-Right Stats Overlay (leaves center clear for 3D weapon on workbench)
	local statsPanel = Instance.new("Frame")
	statsPanel.AnchorPoint = Vector2.new(1, 1)
	statsPanel.Position = UDim2.new(1, -32, 1, -32)
	statsPanel.Size = UDim2.fromOffset(360, 250)
	statsPanel.BackgroundColor3 = THEME.PanelBg
	statsPanel.BackgroundTransparency = 0.08
	statsPanel.BorderSizePixel = 0
	statsPanel.Parent = root
	createCorner(statsPanel, 8)
	createStroke(statsPanel, THEME.Border, 1.5)

	local detailName = Instance.new("TextLabel")
	detailName.Position = UDim2.fromOffset(18, 14)
	detailName.Size = UDim2.new(1, -36, 0, 24)
	detailName.BackgroundTransparency = 1
	detailName.Font = Enum.Font.GothamBlack
	detailName.TextColor3 = THEME.TextPrimary
	detailName.TextSize = 18
	detailName.TextXAlignment = Enum.TextXAlignment.Left
	detailName.Parent = statsPanel
	self._detailNameLabel = detailName

	local detailDesc = Instance.new("TextLabel")
	detailDesc.Position = UDim2.fromOffset(18, 40)
	detailDesc.Size = UDim2.new(1, -36, 0, 32)
	detailDesc.BackgroundTransparency = 1
	detailDesc.Font = Enum.Font.Gotham
	detailDesc.TextColor3 = THEME.TextMuted
	detailDesc.TextSize = 12
	detailDesc.TextWrapped = true
	detailDesc.TextXAlignment = Enum.TextXAlignment.Left
	detailDesc.Parent = statsPanel
	self._detailDescLabel = detailDesc

	local barsContainer = Instance.new("Frame")
	barsContainer.Position = UDim2.fromOffset(18, 82)
	barsContainer.Size = UDim2.new(1, -36, 1, -94)
	barsContainer.BackgroundTransparency = 1
	barsContainer.Parent = statsPanel

	local barsLayout = Instance.new("UIListLayout")
	barsLayout.Padding = UDim.new(0, 6)
	barsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	barsLayout.Parent = barsContainer

	self:_createStatRow(barsContainer, "Damage", "SÁT THƯƠNG", 1)
	self:_createStatRow(barsContainer, "FireRate", "TỐC ĐỘ BẮN", 2)
	self:_createStatRow(barsContainer, "Control", "ĐỘ ỔN ĐỊNH", 3)
	self:_createStatRow(barsContainer, "Magazine", "BĂNG ĐẠN", 4)

	self:_rebuildWeaponList()
end

function LoadoutScreen:Show()
	if self._screenGui then
		self._screenGui.Enabled = true
	end
end

function LoadoutScreen:Hide()
	if self._screenGui then
		self._screenGui.Enabled = false
	end
end

function LoadoutScreen:Destroy()
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
	table.clear(self._connections)
	table.clear(self._weaponButtons)
	table.clear(self._tabButtons)
	table.clear(self._statBars)

	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return LoadoutScreen
