--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local NetworkConfig = require(ReplicatedStorage.Shared.Config.NetworkConfig)
local PayloadValidator = require(ReplicatedStorage.Shared.Network.PayloadValidator)
local TokenBucket = require(script.Parent.TokenBucket)

local RequestValidator = {
	Name = "RequestValidator",
	Dependencies = { "MatchService", "PlayerStateService" },
}

local matchService: any
local playerStateService: any
local buckets: { [number]: { [string]: any } } = {}
local playerRemovingConnection: RBXScriptConnection? = nil

local function getBucket(userId: number, group: string): any
	local playerBuckets = buckets[userId]
	if not playerBuckets then
		playerBuckets = {}
		buckets[userId] = playerBuckets
	end
	local existing = playerBuckets[group]
	if existing then
		return existing
	end
	local limit = NetworkConfig.RateLimits[group]
	assert(limit, `Unknown rate limit group: {group}`)
	local bucket = TokenBucket.new(limit.Capacity, limit.RefillPerSecond)
	playerBuckets[group] = bucket
	return bucket
end

function RequestValidator:Init(context: any)
	matchService = context:GetService("MatchService")
	playerStateService = context:GetService("PlayerStateService")
	table.clear(buckets)
end

function RequestValidator:Start()
	playerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
		buckets[player.UserId] = nil
	end)
end

function RequestValidator:ValidateAndCommit(player: Player, request: any): (boolean, string?)
	local schemaValid, schemaError = PayloadValidator.ValidateActionRequest(request)
	if not schemaValid then
		return false, schemaError
	end

	if not getBucket(player.UserId, "Global"):Consume() then
		return false, "global_rate_limited"
	end
	local actionGroup = NetworkConfig.ActionRateLimitGroups[request.action]
	if not actionGroup or not getBucket(player.UserId, actionGroup):Consume() then
		return false, "rate_limited"
	end

	local lastSequence = playerStateService:GetLastAcceptedSequence(player.UserId)
	if lastSequence == nil then
		return false, "unknown_player"
	end
	if request.sequence <= lastSequence then
		return false, "duplicate_or_stale_sequence"
	end
	if request.sequence - lastSequence > NetworkConfig.MaximumSequenceGap then
		return false, "sequence_gap_too_large"
	end
	if not matchService:IsRoundActive(request.roundId) then
		return false, "stale_or_inactive_round"
	end
	if not matchService:IsParticipant(player.UserId) then
		return false, "not_match_participant"
	end
	if math.abs(Workspace:GetServerTimeNow() - request.clientTime) > NetworkConfig.MaximumClientTimeSkew then
		return false, "client_time_out_of_range"
	end
	if not playerStateService:CommitSequence(player.UserId, request.sequence) then
		return false, "sequence_commit_failed"
	end
	return true, nil
end

function RequestValidator:Destroy()
	if playerRemovingConnection then
		playerRemovingConnection:Disconnect()
		playerRemovingConnection = nil
	end
	table.clear(buckets)
	matchService = nil
	playerStateService = nil
end

return RequestValidator
