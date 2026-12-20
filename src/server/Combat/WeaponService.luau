--!strict

local Players = game:GetService("Players")
local WeaponConfig = require(game:GetService("ReplicatedStorage").Shared.Config.WeaponConfig)

local WeaponService = {
	Name = "WeaponService",
	Dependencies = { "AmmoService", "PlayerStateService", "RemoteHandler" },
}

local ammoService: any
local playerStateService: any
local remoteHandler: any
local connections: { RBXScriptConnection } = {}

local function ensureFallbackMuzzle(character: Model)
	if character:FindFirstChild("Muzzle", true) or character:FindFirstChild("WeaponMuzzle", true) then
		return
	end
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "WeaponMuzzle"
	attachment:SetAttribute("GeneratedFallback", true)
	attachment.Parent = hand
end

function WeaponService:Init(context: any)
	ammoService = context:GetService("AmmoService")
	playerStateService = context:GetService("PlayerStateService")
	remoteHandler = context:GetService("RemoteHandler")
	table.clear(connections)
	remoteHandler:RegisterActionHandler("Reload", function(player: Player)
		self:Reload(player)
	end)
	remoteHandler:RegisterActionHandler("EquipWeapon", function(player: Player, request: any)
		self:Equip(player, request.payload.weaponId)
	end)
end

function WeaponService:Start()
	for _, player in Players:GetPlayers() do
		if player.Character then
			ensureFallbackMuzzle(player.Character)
		end
		table.insert(connections, player.CharacterAdded:Connect(ensureFallbackMuzzle))
	end
	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			if player.Character then
				ensureFallbackMuzzle(player.Character)
			end
			table.insert(connections, player.CharacterAdded:Connect(ensureFallbackMuzzle))
		end)
	)
end

function WeaponService:Reload(player: Player)
	local playerState = playerStateService:GetState(player.UserId)
	if not playerState or not playerState.isAlive or playerState.movementState == "Sliding" then
		return
	end
	local weaponId = playerState.activeWeaponId
	if ammoService:BeginReload(player.UserId, weaponId) then
		remoteHandler:BroadcastState()
	else
		remoteHandler:SendActionFeedback(
			player,
			{ kind = "Rejected", action = "Reload", reason = "reload_unavailable" }
		)
	end
end

function WeaponService:Equip(player: Player, weaponId: string)
	if WeaponConfig.Weapons[weaponId] == nil then
		return
	end
	local playerState = playerStateService:GetState(player.UserId)
	if not playerState or not playerState.isAlive then
		return
	end
	if ammoService:Equip(player.UserId, weaponId) then
		remoteHandler:BroadcastState()
	else
		remoteHandler:SendActionFeedback(
			player,
			{ kind = "Rejected", action = "EquipWeapon", reason = "equip_unavailable" }
		)
	end
end

function WeaponService:Destroy()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	ammoService = nil
	playerStateService = nil
	remoteHandler = nil
end

return WeaponService
