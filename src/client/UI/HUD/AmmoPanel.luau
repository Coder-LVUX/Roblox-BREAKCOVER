--!strict
-- HUD-02: Góc dưới phải hiện súng đang cầm, băng/dự trữ, tiến độ thay và gợi ý nạp/đổi súng

local AmmoPanel = {}
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.Config.WeaponConfig)

local weaponLabel: TextLabel? = nil
local ammoLabel: TextLabel? = nil
local hintLabel: TextLabel? = nil
local reloadFill: Frame? = nil
local reloadBg: Frame? = nil
local transientHint: string? = nil
local hintToken = 0

function AmmoPanel.Init(parent: ScreenGui)
	local frame = Instance.new("Frame")
	frame.Name = "AmmoPanel"
	frame.AnchorPoint = Vector2.new(1, 1)
	frame.Position = UDim2.new(1, -24, 1, -24)
	frame.Size = UDim2.fromOffset(220, 68)
	frame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	frame.BackgroundTransparency = 0.25
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = frame

	local wLabel = Instance.new("TextLabel")
	wLabel.Name = "WeaponName"
	wLabel.Size = UDim2.new(1, -16, 0, 20)
	wLabel.Position = UDim2.fromOffset(8, 6)
	wLabel.BackgroundTransparency = 1
	wLabel.Font = Enum.Font.GothamBold
	wLabel.TextSize = 14
	wLabel.TextColor3 = Color3.fromRGB(180, 188, 200)
	wLabel.TextXAlignment = Enum.TextXAlignment.Right
	wLabel.Text = WeaponConfig.DefaultWeapon
	wLabel.Parent = frame

	local aLabel = Instance.new("TextLabel")
	aLabel.Name = "AmmoCount"
	aLabel.Size = UDim2.new(1, -16, 0, 28)
	aLabel.Position = UDim2.fromOffset(8, 24)
	aLabel.BackgroundTransparency = 1
	aLabel.Font = Enum.Font.GothamBlack
	aLabel.TextSize = 24
	aLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	aLabel.TextXAlignment = Enum.TextXAlignment.Right
	local defaultWeapon = WeaponConfig.Weapons[WeaponConfig.DefaultWeapon]
	aLabel.Text = string.format("%d / %d", defaultWeapon.MagazineCapacity, defaultWeapon.MaximumReserve or 0)
	aLabel.Parent = frame

	local hLabel = Instance.new("TextLabel")
	hLabel.Name = "HintLabel"
	hLabel.Size = UDim2.new(1, -16, 0, 16)
	hLabel.Position = UDim2.fromOffset(8, 6)
	hLabel.BackgroundTransparency = 1
	hLabel.Font = Enum.Font.GothamBold
	hLabel.TextSize = 12
	hLabel.TextColor3 = Color3.fromRGB(255, 193, 7)
	hLabel.TextXAlignment = Enum.TextXAlignment.Left
	hLabel.Text = ""
	hLabel.Visible = false
	hLabel.Parent = frame

	local rBg = Instance.new("Frame")
	rBg.Name = "ReloadBg"
	rBg.Size = UDim2.new(1, -16, 0, 6)
	rBg.Position = UDim2.new(0, 8, 1, -10)
	rBg.BackgroundColor3 = Color3.fromRGB(45, 48, 56)
	rBg.BorderSizePixel = 0
	rBg.Visible = false
	rBg.Parent = frame

	local rFill = Instance.new("Frame")
	rFill.Name = "ReloadFill"
	rFill.Size = UDim2.fromScale(0, 1)
	rFill.BackgroundColor3 = Color3.fromRGB(255, 193, 7)
	rFill.BorderSizePixel = 0
	rFill.Parent = rBg

	weaponLabel = wLabel
	ammoLabel = aLabel
	hintLabel = hLabel
	reloadBg = rBg
	reloadFill = rFill
end

function AmmoPanel.Update(weaponName: string, mag: number, reserve: number, reloadProgress: number?)
	if weaponLabel then
		weaponLabel.Text = weaponName
	end

	if ammoLabel then
		local reserveText = if reserve == math.huge then "∞" else tostring(reserve)
		ammoLabel.Text = string.format("%d / %s", mag, reserveText)
	end

	if reloadBg and reloadFill then
		if reloadProgress and reloadProgress >= 0 and reloadProgress < 1 then
			reloadBg.Visible = true
			reloadFill.Size = UDim2.fromScale(math.clamp(reloadProgress, 0, 1), 1)
		else
			reloadBg.Visible = false
		end
	end

	if hintLabel then
		if transientHint then
			hintLabel.Visible = true
			hintLabel.Text = transientHint
		elseif mag <= 0 and not reloadProgress then
			hintLabel.Visible = true
			hintLabel.Text = if reserve > 0 then "[R] Thay đạn" else "[2] Đổi súng"
		else
			hintLabel.Visible = false
		end
	end
end

function AmmoPanel.ShowTransientHint(text: string, duration: number?)
	transientHint = text
	hintToken += 1
	local token = hintToken
	task.delay(duration or 1.2, function()
		if hintToken == token then
			transientHint = nil
		end
	end)
end

return AmmoPanel
