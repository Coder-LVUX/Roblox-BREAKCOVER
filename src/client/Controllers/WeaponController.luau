--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local NetworkConfig = require(ReplicatedStorage.Shared.Config.NetworkConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.Config.WeaponConfig)

local WeaponController = {}

local localPlayer = Players.LocalPlayer
local connections: { RBXScriptConnection } = {}
local actionRemote: RemoteEvent? = nil
local currentRoundId: number? = nil
local activeWeaponId = WeaponConfig.DefaultWeapon
local sequence = 0
local firing = false
local fireLoopToken = 0

local function getAimPoint(): Vector3?
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local mousePosition = UserInputService:GetMouseLocation()
	local unitRay = camera:ViewportPointToRay(mousePosition.X, mousePosition.Y)
	local direction = unitRay.Direction * NetworkConfig.AimProjectionDistance
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if localPlayer.Character then { localPlayer.Character } else {}
	params.IgnoreWater = true
	local result = Workspace:Raycast(unitRay.Origin, direction, params)
	return if result then result.Position else unitRay.Origin + direction
end

local function sendAction(action: string, payload: { [string]: any })
	if not actionRemote or not currentRoundId then
		return
	end
	sequence += 1
	actionRemote:FireServer({
		protocolVersion = NetworkConfig.ProtocolVersion,
		roundId = currentRoundId,
		sequence = sequence,
		action = action,
		clientTime = Workspace:GetServerTimeNow(),
		payload = payload,
	})
end

local function fireOnce()
	local aimPoint = getAimPoint()
	if aimPoint then
		sendAction("Fire", { aimPoint = aimPoint })
	end
end

local function beginFiring()
	if firing then
		return
	end
	firing = true
	fireLoopToken += 1
	local token = fireLoopToken
	fireOnce()
	if activeWeaponId ~= "AR" then
		return
	end
	task.spawn(function()
		local interval = 1 / WeaponConfig.Weapons.AR.RoundsPerSecond
		while firing and fireLoopToken == token and activeWeaponId == "AR" do
			task.wait(interval)
			if firing and fireLoopToken == token then
				fireOnce()
			end
		end
	end)
end

local function stopFiring()
	firing = false
	fireLoopToken += 1
end

function WeaponController.Init(onStateSync: ((any) -> ())?, onActionFeedback: ((any) -> ())?)
	local folder = ReplicatedStorage:WaitForChild(NetworkConfig.RemoteFolderName)
	actionRemote = folder:WaitForChild("ActionRequest") :: RemoteEvent
	local stateSync = folder:WaitForChild("StateSync") :: RemoteEvent
	local actionFeedback = folder:WaitForChild("ActionFeedback") :: RemoteEvent

	table.insert(
		connections,
		stateSync.OnClientEvent:Connect(function(snapshot)
			if type(snapshot) ~= "table" or type(snapshot.match) ~= "table" then
				return
			end
			local round = snapshot.match.currentRound
			currentRoundId = if snapshot.match.phase == "RoundActive" and type(round) == "table"
				then round.roundId
				else nil
			local playerState = if type(snapshot.players) == "table" then snapshot.players[localPlayer.UserId] else nil
			if type(playerState) == "table" and type(playerState.activeWeaponId) == "string" then
				if activeWeaponId ~= playerState.activeWeaponId and firing then
					stopFiring()
				end
				activeWeaponId = playerState.activeWeaponId
			end
			if not currentRoundId then
				stopFiring()
			end
			if onStateSync then
				onStateSync(snapshot)
			end
		end)
	)
	table.insert(
		connections,
		actionFeedback.OnClientEvent:Connect(function(payload)
			if onActionFeedback and type(payload) == "table" then
				onActionFeedback(payload)
			end
		end)
	)

	table.insert(
		connections,
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				beginFiring()
			elseif input.KeyCode == Enum.KeyCode.R then
				sendAction("Reload", {})
			elseif input.KeyCode == Enum.KeyCode.One then
				sendAction("EquipWeapon", { weaponId = "AR" })
			elseif input.KeyCode == Enum.KeyCode.Two then
				sendAction("EquipWeapon", { weaponId = "Pistol" })
			end
		end)
	)

	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				stopFiring()
			end
		end)
	)
end

function WeaponController.Destroy()
	stopFiring()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	actionRemote = nil
end

return WeaponController
