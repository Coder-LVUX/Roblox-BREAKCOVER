--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local WeaponConfig = require(ReplicatedStorage.Shared.Config.WeaponConfig)

local CombatService = {
	Name = "CombatService",
	Dependencies = { "AmmoService", "DamageService", "MatchService", "PlayerStateService", "RemoteHandler" },
}

local ammoService: any
local damageService: any
local playerStateService: any
local remoteHandler: any
local matchService: any

local function findMuzzle(character: Model): Attachment?
	local instance = character:FindFirstChild("Muzzle", true) or character:FindFirstChild("WeaponMuzzle", true)
	return if instance and instance:IsA("Attachment") then instance else nil
end

function CombatService:Init(context: any)
	ammoService = context:GetService("AmmoService")
	damageService = context:GetService("DamageService")
	playerStateService = context:GetService("PlayerStateService")
	remoteHandler = context:GetService("RemoteHandler")
	matchService = context:GetService("MatchService")
	remoteHandler:RegisterActionHandler("Fire", function(player: Player, request: any)
		self:Fire(player, request.payload.aimPoint)
	end)
end

function CombatService:Start() end

function CombatService:Fire(player: Player, aimPoint: Vector3)
	if not matchService:IsParticipant(player.UserId) then
		return
	end
	local playerState = playerStateService:GetState(player.UserId)
	if not playerState or not playerState.isAlive or playerState.movementState ~= "Free" then
		return
	end
	local character = player.Character
	if not character then
		return
	end
	local muzzle = findMuzzle(character)
	if not muzzle then
		return
	end
	local rayDirection = aimPoint - muzzle.WorldPosition
	if rayDirection.Magnitude <= 0 then
		return
	end

	local weaponId = playerState.activeWeaponId
	local definition = WeaponConfig.Weapons[weaponId]
	if not definition then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local canFire, rejectionReason = ammoService:CanFire(player.UserId, weaponId, now)
	if not canFire or not ammoService:ConsumeRound(player.UserId, weaponId, now) then
		remoteHandler:SendActionFeedback(player, { kind = "Rejected", action = "Fire", reason = rejectionReason })
		return
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character }
	raycastParams.IgnoreWater = true
	local result = Workspace:Raycast(muzzle.WorldPosition, rayDirection, raycastParams)
	if result then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		local targetPlayer = if model then Players:GetPlayerFromCharacter(model) else nil
		if targetPlayer and targetPlayer ~= player and matchService:IsParticipant(targetPlayer.UserId) then
			local damage = if result.Instance.Name == "Head" then definition.HeadDamage else definition.BodyDamage
			damageService:ApplyBatch({ { target = targetPlayer, amount = damage } })
			remoteHandler:SendActionFeedback(player, { kind = "Hit", targetType = "Player" })
		end
	end
	remoteHandler:BroadcastState()
end

function CombatService:Destroy()
	ammoService = nil
	damageService = nil
	playerStateService = nil
	remoteHandler = nil
	matchService = nil
end

return CombatService
