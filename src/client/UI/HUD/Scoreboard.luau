--!strict

local UserInputService = game:GetService("UserInputService")

export type ScoreboardEntry = {
	Name: string,
	Team: "A" | "B",
	Kills: number,
	Deaths: number,
	CoversBroken: number,
}

local THEME = {
	PanelBg = Color3.fromRGB(22, 25, 30),
	RowBg = Color3.fromRGB(32, 36, 43),
	Border = Color3.fromRGB(64, 70, 80),
	TextPrimary = Color3.fromRGB(238, 240, 244),
	TextMuted = Color3.fromRGB(154, 162, 174),
	AmberAccent = Color3.fromRGB(217, 119, 6),
}

local Scoreboard = {}
Scoreboard.__index = Scoreboard

export type ScoreboardInstance = typeof(setmetatable(
	{} :: {
		_screenGui: ScreenGui?,
		_container: Frame?,
		_scoreHeaderLabel: TextLabel?,
		_rowsFrame: Frame?,
		_connections: { RBXScriptConnection },
	},
	Scoreboard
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

function Scoreboard.new(): ScoreboardInstance
	local self = setmetatable({
		_screenGui = nil :: ScreenGui?,
		_container = nil :: Frame?,
		_scoreHeaderLabel = nil :: TextLabel?,
		_rowsFrame = nil :: Frame?,
		_connections = {} :: { RBXScriptConnection },
	}, Scoreboard)

	return self
end

function Scoreboard:Init(playerGui: PlayerGui)
	if self._screenGui then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BreakcoverScoreboard"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui
	self._screenGui = screenGui

	local container = Instance.new("Frame")
	container.Name = "ScoreboardContainer"
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.Position = UDim2.fromScale(0.5, 0.5)
	container.Size = UDim2.fromOffset(620, 340)
	container.BackgroundColor3 = THEME.PanelBg
	container.BackgroundTransparency = 0.08
	container.BorderSizePixel = 0
	container.Visible = false
	container.Parent = screenGui
	createCorner(container, 8)
	createStroke(container, THEME.Border, 1.5)
	self._container = container

	local header = Instance.new("TextLabel")
	header.Position = UDim2.fromOffset(20, 14)
	header.Size = UDim2.new(1, -40, 0, 28)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBlack
	header.Text = "BẢNG ĐIỂM  •  ĐỘI A 0 - 0 ĐỘI B"
	header.TextColor3 = THEME.TextPrimary
	header.TextSize = 18
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Parent = container
	self._scoreHeaderLabel = header

	-- Column headers
	local colHeader = Instance.new("Frame")
	colHeader.Position = UDim2.fromOffset(20, 52)
	colHeader.Size = UDim2.new(1, -40, 0, 22)
	colHeader.BackgroundTransparency = 1
	colHeader.Parent = container

	local function addCol(text: string, xScale: number, widthScale: number, align: Enum.TextXAlignment)
		local lbl = Instance.new("TextLabel")
		lbl.Position = UDim2.fromScale(xScale, 0)
		lbl.Size = UDim2.fromScale(widthScale, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = text
		lbl.TextColor3 = THEME.TextMuted
		lbl.TextSize = 11
		lbl.TextXAlignment = align
		lbl.Parent = colHeader
	end

	addCol("NGƯỜI CHƠI", 0, 0.46, Enum.TextXAlignment.Left)
	addCol("PHE", 0.46, 0.14, Enum.TextXAlignment.Center)
	addCol("HẠ GỤC", 0.60, 0.13, Enum.TextXAlignment.Center)
	addCol("CHẾT", 0.73, 0.13, Enum.TextXAlignment.Center)
	addCol("PHÁ CHẮN", 0.86, 0.14, Enum.TextXAlignment.Right)

	local rowsFrame = Instance.new("Frame")
	rowsFrame.Position = UDim2.fromOffset(20, 80)
	rowsFrame.Size = UDim2.new(1, -40, 1, -96)
	rowsFrame.BackgroundTransparency = 1
	rowsFrame.Parent = container
	self._rowsFrame = rowsFrame

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = rowsFrame

	table.insert(
		self._connections,
		UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
			if not gameProcessed and input.KeyCode == Enum.KeyCode.Tab and self._container then
				self._container.Visible = true
			end
		end)
	)
	table.insert(
		self._connections,
		UserInputService.InputEnded:Connect(function(input: InputObject)
			if input.KeyCode == Enum.KeyCode.Tab and self._container then
				self._container.Visible = false
			end
		end)
	)
end

function Scoreboard:Update(teamAScore: number, teamBScore: number, entries: { ScoreboardEntry })
	if self._scoreHeaderLabel then
		self._scoreHeaderLabel.Text =
			string.format("BẢNG ĐIỂM  •  ĐỘI A %d - %d ĐỘI B", teamAScore, teamBScore)
	end

	local rowsFrame = self._rowsFrame
	if not rowsFrame then
		return
	end

	for _, child in ipairs(rowsFrame:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for index, entry in ipairs(entries) do
		local row = Instance.new("Frame")
		row.LayoutOrder = index
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = THEME.RowBg
		row.BorderSizePixel = 0
		row.Parent = rowsFrame
		createCorner(row, 6)

		local function addCell(
			text: string,
			xScale: number,
			widthScale: number,
			align: Enum.TextXAlignment,
			color: Color3
		)
			local lbl = Instance.new("TextLabel")
			lbl.Position = UDim2.fromScale(xScale, 0)
			lbl.Size = UDim2.fromScale(widthScale, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamMedium
			lbl.Text = text
			lbl.TextColor3 = color
			lbl.TextSize = 13
			lbl.TextXAlignment = align
			lbl.Parent = row
		end

		addCell("  " .. entry.Name, 0, 0.46, Enum.TextXAlignment.Left, THEME.TextPrimary)
		addCell("Đội " .. entry.Team, 0.46, 0.14, Enum.TextXAlignment.Center, THEME.AmberAccent)
		addCell(tostring(entry.Kills), 0.60, 0.13, Enum.TextXAlignment.Center, THEME.TextPrimary)
		addCell(tostring(entry.Deaths), 0.73, 0.13, Enum.TextXAlignment.Center, THEME.TextMuted)
		addCell(tostring(entry.CoversBroken) .. "  ", 0.86, 0.14, Enum.TextXAlignment.Right, THEME.TextPrimary)
	end
end

function Scoreboard:Destroy()
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
	table.clear(self._connections)

	if self._screenGui then
		self._screenGui:Destroy()
		self._screenGui = nil
	end
end

return Scoreboard
