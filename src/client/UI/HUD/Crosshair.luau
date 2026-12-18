--!strict
-- HUD-03: Tâm ngắm và dấu trúng tách biệt giữa trúng người và trúng vật chắn

local Crosshair = {}

local hitLabel: TextLabel? = nil
local hitToken = 0

function Crosshair.Init(parent: ScreenGui)
	local center = Instance.new("Frame")
	center.Name = "Crosshair"
	center.AnchorPoint = Vector2.new(0.5, 0.5)
	center.Position = UDim2.fromScale(0.5, 0.5)
	center.Size = UDim2.fromOffset(24, 24)
	center.BackgroundTransparency = 1
	center.Parent = parent

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(4, 4)
	dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	dot.BorderSizePixel = 0
	dot.Parent = center

	local hit = Instance.new("TextLabel")
	hit.Name = "Hitmarker"
	hit.AnchorPoint = Vector2.new(0.5, 0.5)
	hit.Position = UDim2.fromScale(0.5, 0.5)
	hit.Size = UDim2.fromOffset(32, 32)
	hit.BackgroundTransparency = 1
	hit.Font = Enum.Font.GothamBlack
	hit.TextSize = 18
	hit.Text = ""
	hit.Visible = false
	hit.Parent = center

	hitLabel = hit
end

function Crosshair.ShowHit(targetType: "Player" | "Cover")
	if not hitLabel then
		return
	end
	hitToken += 1
	local currentToken = hitToken

	if targetType == "Player" then
		hitLabel.Text = "✕"
		hitLabel.TextColor3 = Color3.fromRGB(255, 82, 82)
	else
		hitLabel.Text = "▢"
		hitLabel.TextColor3 = Color3.fromRGB(100, 181, 246)
	end
	hitLabel.Visible = true

	task.delay(0.15, function()
		if hitToken == currentToken and hitLabel then
			hitLabel.Visible = false
		end
	end)
end

return Crosshair
