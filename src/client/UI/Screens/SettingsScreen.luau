--!strict

export type UserSettingsData = {
	Sensitivity: number,
	SfxVolume: number,
	MusicVolume: number,
	HighQualityVfx: boolean,
}

export type SettingsCallbacks = {
	OnSettingsChanged: ((settings: UserSettingsData) -> ())?,
	OnBack: (() -> ())?,
}

local SettingsScreen = {}
SettingsScreen.__index = SettingsScreen

export type SettingsScreenInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_settings: UserSettingsData,
		_callbacks: SettingsCallbacks,
		_connections: { RBXScriptConnection },
	},
	SettingsScreen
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

function SettingsScreen.new(callbacks: SettingsCallbacks?): SettingsScreenInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_settings = {
			Sensitivity = 1.0,
			SfxVolume = 0.8,
			MusicVolume = 0.5,
			HighQualityVfx = true,
		},
		_callbacks = callbacks or {},
		_connections = {} :: { RBXScriptConnection },
	}, SettingsScreen)

	return self
end

function SettingsScreen:_notifyChanged()
	if self._callbacks.OnSettingsChanged then
		self._callbacks.OnSettingsChanged(table.clone(self._settings))
	end
end

function SettingsScreen:_createStepperRow(
	parent: GuiObject,
	labelText: string,
	layoutOrder: number,
	getValueText: () -> string,
	onStep: (delta: number) -> ()
)
	local row = Instance.new("Frame")
	row.LayoutOrder = layoutOrder
	row.Size = UDim2.new(1, 0, 0, 52)
	row.BackgroundColor3 = Color3.fromRGB(32, 36, 43)
	row.BorderSizePixel = 0
	row.Parent = parent
	createCorner(row, 6)
	createStroke(row, Color3.fromRGB(64, 70, 80), 1)

	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(16, 0)
	label.Size = UDim2.new(0.55, -16, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(226, 232, 240)
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.AnchorPoint = Vector2.new(1, 0.5)
	valueLabel.Position = UDim2.new(1, -68, 0.5, 0)
	valueLabel.Size = UDim2.fromOffset(70, 32)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamBlack
	valueLabel.Text = getValueText()
	valueLabel.TextColor3 = Color3.fromRGB(217, 119, 6)
	valueLabel.TextSize = 14
	valueLabel.Parent = row

	local minusBtn = Instance.new("TextButton")
	minusBtn.AnchorPoint = Vector2.new(1, 0.5)
	minusBtn.Position = UDim2.new(1, -142, 0.5, 0)
	minusBtn.Size = UDim2.fromOffset(32, 32)
	minusBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
	minusBtn.Font = Enum.Font.GothamBlack
	minusBtn.Text = "-"
	minusBtn.TextColor3 = Color3.fromRGB(248, 250, 252)
	minusBtn.TextSize = 16
	minusBtn.AutoButtonColor = false
	minusBtn.Parent = row
	createCorner(minusBtn, 6)

	local plusBtn = Instance.new("TextButton")
	plusBtn.AnchorPoint = Vector2.new(1, 0.5)
	plusBtn.Position = UDim2.new(1, -20, 0.5, 0)
	plusBtn.Size = UDim2.fromOffset(32, 32)
	plusBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
	plusBtn.Font = Enum.Font.GothamBlack
	plusBtn.Text = "+"
	plusBtn.TextColor3 = Color3.fromRGB(248, 250, 252)
	plusBtn.TextSize = 16
	plusBtn.AutoButtonColor = false
	plusBtn.Parent = row
	createCorner(plusBtn, 6)

	table.insert(
		self._connections,
		minusBtn.MouseButton1Click:Connect(function()
			onStep(-1)
			valueLabel.Text = getValueText()
			self:_notifyChanged()
		end)
	)
	table.insert(
		self._connections,
		plusBtn.MouseButton1Click:Connect(function()
			onStep(1)
			valueLabel.Text = getValueText()
			self:_notifyChanged()
		end)
	)
end

function SettingsScreen:Init(playerGui: PlayerGui)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverSettingsScreen"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
	backdrop.BackgroundTransparency = 0.2
	backdrop.BorderSizePixel = 0
	backdrop.Parent = screenGui

	local container = Instance.new("Frame")
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.Size = UDim2.fromOffset(600, 400)
	container.BackgroundColor3 = Color3.fromRGB(22, 25, 30)
	container.BorderSizePixel = 0
	container.Parent = backdrop
	createCorner(container, 8)
	createStroke(container, Color3.fromRGB(64, 70, 80), 1.5)

	local title = Instance.new("TextLabel")
	title.Position = UDim2.fromOffset(28, 22)
	title.Size = UDim2.fromOffset(300, 36)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.Text = "CÀI ĐẶT"
	title.TextColor3 = Color3.fromRGB(248, 250, 252)
	title.TextSize = 28
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = container

	local backBtn = Instance.new("TextButton")
	backBtn.AnchorPoint = Vector2.new(1, 0)
	backBtn.Position = UDim2.new(1, -28, 0, 24)
	backBtn.Size = UDim2.fromOffset(120, 36)
	backBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
	backBtn.Font = Enum.Font.GothamBold
	backBtn.Text = "QUAY LẠI"
	backBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
	backBtn.TextSize = 13
	backBtn.AutoButtonColor = false
	backBtn.Parent = container
	createCorner(backBtn, 8)

	table.insert(
		self._connections,
		backBtn.MouseButton1Click:Connect(function()
			if self._callbacks.OnBack then
				self._callbacks.OnBack()
			end
		end)
	)

	local listFrame = Instance.new("Frame")
	listFrame.Position = UDim2.fromOffset(28, 84)
	listFrame.Size = UDim2.new(1, -56, 1, -112)
	listFrame.BackgroundTransparency = 1
	listFrame.Parent = container

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 14)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = listFrame

	self:_createStepperRow(listFrame, "Độ nhạy chuột (Aim Sensitivity)", 1, function()
		return string.format("%.1fx", self._settings.Sensitivity)
	end, function(delta: number)
		self._settings.Sensitivity =
			math.clamp(math.round((self._settings.Sensitivity + delta * 0.1) * 10) / 10, 0.2, 3.0)
	end)

	self:_createStepperRow(listFrame, "Âm lượng hiệu ứng (SFX)", 2, function()
		return string.format("%d%%", math.round(self._settings.SfxVolume * 100))
	end, function(delta: number)
		self._settings.SfxVolume = math.clamp(math.round((self._settings.SfxVolume + delta * 0.1) * 10) / 10, 0, 1)
	end)

	self:_createStepperRow(listFrame, "Âm lượng nhạc nền (Music)", 3, function()
		return string.format("%d%%", math.round(self._settings.MusicVolume * 100))
	end, function(delta: number)
		self._settings.MusicVolume = math.clamp(math.round((self._settings.MusicVolume + delta * 0.1) * 10) / 10, 0, 1)
	end)

	-- VFX Toggle Row
	local vfxRow = Instance.new("Frame")
	vfxRow.LayoutOrder = 4
	vfxRow.Size = UDim2.new(1, 0, 0, 52)
	vfxRow.BackgroundColor3 = Color3.fromRGB(32, 36, 43)
	vfxRow.BorderSizePixel = 0
	vfxRow.Parent = listFrame
	createCorner(vfxRow, 6)
	createStroke(vfxRow, Color3.fromRGB(64, 70, 80), 1)

	local vfxLabel = Instance.new("TextLabel")
	vfxLabel.Position = UDim2.fromOffset(16, 0)
	vfxLabel.Size = UDim2.new(0.65, -16, 1, 0)
	vfxLabel.BackgroundTransparency = 1
	vfxLabel.Font = Enum.Font.GothamBold
	vfxLabel.Text = "Hiệu ứng vỡ vật chắn (High VFX)"
	vfxLabel.TextColor3 = Color3.fromRGB(226, 232, 240)
	vfxLabel.TextSize = 14
	vfxLabel.TextXAlignment = Enum.TextXAlignment.Left
	vfxLabel.Parent = vfxRow

	local vfxToggle = Instance.new("TextButton")
	vfxToggle.AnchorPoint = Vector2.new(1, 0.5)
	vfxToggle.Position = UDim2.new(1, -20, 0.5, 0)
	vfxToggle.Size = UDim2.fromOffset(96, 32)
	vfxToggle.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
	vfxToggle.Font = Enum.Font.GothamBlack
	vfxToggle.Text = "BẬT"
	vfxToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
	vfxToggle.TextSize = 13
	vfxToggle.AutoButtonColor = false
	vfxToggle.Parent = vfxRow
	createCorner(vfxToggle, 6)

	table.insert(
		self._connections,
		vfxToggle.MouseButton1Click:Connect(function()
			self._settings.HighQualityVfx = not self._settings.HighQualityVfx
			if self._settings.HighQualityVfx then
				vfxToggle.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
				vfxToggle.Text = "BẬT"
			else
				vfxToggle.BackgroundColor3 = Color3.fromRGB(100, 116, 139)
				vfxToggle.Text = "TẮT"
			end
			self:_notifyChanged()
		end)
	)
end

function SettingsScreen:Show()
	if self._screenGui then
		self._screenGui.Enabled = true
	end
end

function SettingsScreen:Hide()
	if self._screenGui then
		self._screenGui.Enabled = false
	end
end

function SettingsScreen:Destroy()
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
	table.clear(self._connections)

	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return SettingsScreen
