--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatRules = require(ReplicatedStorage.Shared.Combat.CombatRules)

export type DamageEntry = {
	target: Player,
	amount: number,
}

local DamageService = {
	Name = "DamageService",
	Dependencies = { "MatchService", "PlayerStateService" },
}

local matchService: any
local playerStateService: any

function DamageService:Init(context: any)
	matchService = context:GetService("MatchService")
	playerStateService = context:GetService("PlayerStateService")
end

function DamageService:Start() end

function DamageService:ApplyBatch(entries: { DamageEntry }): { [number]: number }
	local roundId = matchService:GetCurrentRoundId()
	if not roundId or not matchService:IsRoundActive(roundId) then
		return {}
	end

	local appliedByUserId: { [number]: number } = {}
	local eliminatedUserIds = {}
	for _, entry in entries do
		if not matchService:IsParticipant(entry.target.UserId) then
			continue
		end
		local state = playerStateService:GetState(entry.target.UserId)
		if not state or not state.isAlive or entry.amount <= 0 then
			continue
		end
		local applied = CombatRules.CalculateDamage(entry.amount, state.movementState == "Sliding")
		local nextHealth = math.max(0, state.health - applied)
		playerStateService:SetHealth(entry.target.UserId, nextHealth)
		appliedByUserId[entry.target.UserId] = applied
		if nextHealth == 0 then
			table.insert(eliminatedUserIds, entry.target.UserId)
		end
	end

	if #eliminatedUserIds > 0 then
		matchService:ReportEliminatedPlayers(eliminatedUserIds)
	end
	return appliedByUserId
end

function DamageService:Destroy()
	matchService = nil
	playerStateService = nil
end

return DamageService
