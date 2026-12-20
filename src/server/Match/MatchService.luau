--!strict

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MatchConfig = require(ReplicatedStorage.Shared.Config.MatchConfig)
local MatchRules = require(ReplicatedStorage.Shared.Match.MatchRules)
local StateTransitionRules = require(ReplicatedStorage.Shared.State.StateTransitionRules)

type RoundState = {
	roundId: number,
	roundNumber: number,
	countdownEndsAt: number?,
	startedAt: number?,
	endsAt: number?,
	winnerUserId: number?,
	resultReason: string?,
	captureOwnerUserId: number?,
	captureStartedAt: number?,
}

type MatchState = {
	matchId: string,
	phase: string,
	playerUserIds: { number },
	scores: { [number]: number },
	currentRound: RoundState?,
	winnerUserId: number?,
}

local MatchService = {
	Name = "MatchService",
	Dependencies = { "CaptureService", "MapService", "PlayerStateService", "RoundService", "SpawnService" },
}

local state: MatchState
local playerStateService: any
local roundService: any
local spawnService: any
local captureService: any
local connections: { RBXScriptConnection } = {}
local eventSignal: BindableEvent
local nextRoundId = 0
local hasStartedFirstRound = false
local roundResetHandlers: { () -> () } = {}

local function copyRound(round: RoundState?): RoundState?
	return if round then table.clone(round) else nil
end

local function getParticipants(): { Player }
	local participants = {}
	for _, userId in state.playerUserIds do
		local player = Players:GetPlayerByUserId(userId)
		if player then
			table.insert(participants, player)
		end
	end
	return participants
end

local function emit(event: string, data: { [string]: any })
	eventSignal:Fire({
		roundId = if state.currentRound then state.currentRound.roundId else 0,
		event = event,
		serverTime = Workspace:GetServerTimeNow(),
		data = data,
	})
end

local function resetMatchState()
	state.matchId = HttpService:GenerateGUID(false)
	state.phase = "Waiting"
	state.scores = {}
	state.currentRound = nil
	state.winnerUserId = nil
	nextRoundId = 0
	hasStartedFirstRound = false
	for _, userId in state.playerUserIds do
		state.scores[userId] = 0
	end
end

local function scheduleReturnToWaiting(service: any)
	task.delay(MatchConfig.RoundResultDuration, function()
		if state.phase ~= "MatchResult" then
			return
		end
		resetMatchState()
		service:FillOpenSlots()
		if #state.playerUserIds == MatchConfig.RequiredPlayers then
			service:BeginCountdown()
		else
			emit("Waiting", { reason = "MissingPlayer" })
		end
	end)
end

function MatchService:Init(context: any)
	playerStateService = context:GetService("PlayerStateService")
	roundService = context:GetService("RoundService")
	spawnService = context:GetService("SpawnService")
	captureService = context:GetService("CaptureService")
	state = {
		matchId = HttpService:GenerateGUID(false),
		phase = "Waiting",
		playerUserIds = {},
		scores = {},
		currentRound = nil,
		winnerUserId = nil,
	}
	eventSignal = Instance.new("BindableEvent")
	table.clear(connections)
	table.clear(roundResetHandlers)
	nextRoundId = 0
	hasStartedFirstRound = false
end

function MatchService:SetPhase(nextPhase: string)
	assert(
		StateTransitionRules.CanTransition("Match", state.phase, nextPhase),
		`Invalid match transition: {state.phase} -> {nextPhase}`
	)
	state.phase = nextPhase
end

function MatchService:ConnectEvent(callback: (any) -> ()): RBXScriptConnection
	return eventSignal.Event:Connect(callback)
end

function MatchService:RegisterRoundResetHandler(handler: () -> ())
	table.insert(roundResetHandlers, handler)
end

function MatchService:AddPlayer(player: Player)
	if table.find(state.playerUserIds, player.UserId) or #state.playerUserIds >= MatchConfig.RequiredPlayers then
		return
	end
	table.insert(state.playerUserIds, player.UserId)
	state.scores[player.UserId] = 0
	if #state.playerUserIds == MatchConfig.RequiredPlayers then
		if state.phase == "MatchResult" then
			resetMatchState()
		end
		self:BeginCountdown()
	end
end

function MatchService:FillOpenSlots()
	if #state.playerUserIds >= MatchConfig.RequiredPlayers then
		return
	end
	for _, candidate in Players:GetPlayers() do
		if not table.find(state.playerUserIds, candidate.UserId) then
			self:AddPlayer(candidate)
			if #state.playerUserIds >= MatchConfig.RequiredPlayers then
				return
			end
		end
	end
end

function MatchService:RemovePlayer(player: Player)
	local index = table.find(state.playerUserIds, player.UserId)
	if not index then
		return
	end

	if state.phase == "Countdown" and not hasStartedFirstRound then
		roundService:CancelCurrent()
		captureService:Close()
		state.currentRound = nil
		self:SetPhase("Waiting")
	elseif state.phase == "Countdown" or state.phase == "RoundActive" or state.phase == "RoundResult" then
		local winnerUserId: number? = nil
		for _, userId in state.playerUserIds do
			if userId ~= player.UserId then
				winnerUserId = userId
				break
			end
		end
		roundService:CancelCurrent()
		captureService:Close()
		self:SetPhase("MatchResult")
		state.winnerUserId = winnerUserId
		emit("MatchEnded", { reason = "Forfeit", winnerUserId = winnerUserId, loserUserId = player.UserId })
		scheduleReturnToWaiting(self)
	end

	table.remove(state.playerUserIds, index)
	state.scores[player.UserId] = nil
	task.defer(function()
		if state.phase == "Waiting" then
			self:FillOpenSlots()
		end
	end)
end

function MatchService:Start()
	table.insert(
		connections,
		spawnService:ConnectAvailabilityChanged(function()
			if state.phase == "Waiting" then
				self:BeginCountdown()
			end
		end)
	)
	for _, player in Players:GetPlayers() do
		self:AddPlayer(player)
	end
	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			self:AddPlayer(player)
		end)
	)
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			self:RemovePlayer(player)
		end)
	)
end

function MatchService:BeginCountdown()
	if #state.playerUserIds ~= MatchConfig.RequiredPlayers then
		return
	end
	if state.phase ~= "Waiting" and state.phase ~= "RoundResult" then
		return
	end
	if not spawnService:HasRequiredSpawns() then
		emit("Waiting", { reason = "MissingSpawns" })
		return
	end

	nextRoundId += 1
	local roundNumber = if state.currentRound then state.currentRound.roundNumber + 1 else 1
	roundService:Begin(nextRoundId)
	captureService:Close()
	self:SetPhase("Countdown")
	state.currentRound = {
		roundId = nextRoundId,
		roundNumber = roundNumber,
		countdownEndsAt = Workspace:GetServerTimeNow() + MatchConfig.CountdownDuration,
		startedAt = nil,
		endsAt = nil,
		winnerUserId = nil,
		resultReason = nil,
		captureOwnerUserId = nil,
		captureStartedAt = nil,
	}

	local participants = getParticipants()
	spawnService:AssignSides(participants, roundNumber)
	for _, player in participants do
		if not playerStateService:ResetForRound(player.UserId) then
			roundService:CancelCurrent()
			state.currentRound = nil
			self:SetPhase("Waiting")
			emit("Waiting", { reason = "CharacterUnavailable" })
			return
		end
	end
	for _, handler in roundResetHandlers do
		handler()
	end
	emit("Countdown", {
		duration = MatchConfig.CountdownDuration,
		roundNumber = roundNumber,
		sides = spawnService:GetAssignments(),
	})

	local roundId = nextRoundId
	roundService:Delay(MatchConfig.CountdownDuration, function()
		if state.phase == "Countdown" and roundService:IsCurrent(roundId) then
			self:StartRound()
		end
	end)
end

function MatchService:StartRound()
	local round = state.currentRound
	if state.phase ~= "Countdown" or not round then
		return
	end
	local participants = getParticipants()
	if #participants ~= MatchConfig.RequiredPlayers then
		return
	end

	if not spawnService:SpawnPlayers(participants) then
		roundService:CancelCurrent()
		state.currentRound = nil
		self:SetPhase("Waiting")
		emit("Waiting", { reason = "SpawnFailed" })
		task.delay(1, function()
			if state.phase == "Waiting" then
				self:BeginCountdown()
			end
		end)
		return
	end
	local now = Workspace:GetServerTimeNow()
	round.startedAt = now
	round.endsAt = now + MatchConfig.RoundDuration
	hasStartedFirstRound = true
	self:SetPhase("RoundActive")
	for _, player in participants do
		playerStateService:SetMovementLocked(player.UserId, false)
	end
	emit("Started", { roundNumber = round.roundNumber, endsAt = round.endsAt })

	local roundId = round.roundId
	roundService:Delay(MatchConfig.Capture.OpenAtElapsed, function()
		if self:IsRoundActive(roundId) then
			local opened = captureService:Open(roundId, participants, function(winnerUserId)
				if self:IsRoundActive(roundId) then
					self:FinishRound(winnerUserId, "Capture")
				end
			end)
			if opened then
				emit("CaptureOpened", { radius = MatchConfig.Capture.Radius })
			end
		end
	end)
	roundService:Delay(MatchConfig.RoundDuration, function()
		if self:IsRoundActive(roundId) then
			self:ResolveTimeout()
		end
	end)
end

function MatchService:ResolveTimeout()
	local captureWinner = captureService:GetQualifiedOwner()
	if captureWinner then
		self:FinishRound(captureWinner, "Capture")
		return
	end
	local firstUserId = state.playerUserIds[1]
	local secondUserId = state.playerUserIds[2]
	if not firstUserId or not secondUserId then
		return
	end
	local firstHealth = playerStateService:GetHealth(firstUserId) or 0
	local secondHealth = playerStateService:GetHealth(secondUserId) or 0
	local winnerUserId, reason = MatchRules.ResolveTimeout(firstUserId, firstHealth, secondUserId, secondHealth)
	self:FinishRound(winnerUserId, reason)
end

function MatchService:ReportEliminatedPlayers(eliminatedUserIds: { number })
	if state.phase ~= "RoundActive" then
		return
	end
	local eliminated = {}
	for _, userId in eliminatedUserIds do
		if table.find(state.playerUserIds, userId) then
			eliminated[userId] = true
		end
	end
	if next(eliminated) == nil then
		return
	end
	if eliminated[state.playerUserIds[1]] and eliminated[state.playerUserIds[2]] then
		self:FinishRound(nil, "DoubleKO")
		return
	end
	for _, userId in state.playerUserIds do
		if not eliminated[userId] then
			self:FinishRound(userId, "Elimination")
			return
		end
	end
end

function MatchService:IsParticipant(userId: number): boolean
	return table.find(state.playerUserIds, userId) ~= nil
end

function MatchService:FinishRound(winnerUserId: number?, reason: string)
	local round = state.currentRound
	if state.phase ~= "RoundActive" or not round then
		return
	end
	captureService:Close()
	for _, userId in state.playerUserIds do
		playerStateService:SetMovementLocked(userId, true)
	end
	round.winnerUserId = winnerUserId
	round.resultReason = reason
	if winnerUserId then
		state.scores[winnerUserId] = (state.scores[winnerUserId] or 0) + 1
	end
	self:SetPhase("RoundResult")
	emit("Ended", { winnerUserId = winnerUserId, reason = reason, scores = table.clone(state.scores) })

	local matchShouldEnd = MatchRules.ShouldEndMatch(state.scores, round.roundNumber)

	roundService:Delay(MatchConfig.RoundResultDuration, function()
		if state.phase ~= "RoundResult" then
			return
		end
		if matchShouldEnd then
			self:FinishMatch()
		else
			self:BeginCountdown()
		end
	end)
end

function MatchService:FinishMatch()
	local firstUserId = state.playerUserIds[1]
	local secondUserId = state.playerUserIds[2]
	local winnerUserId = if firstUserId and secondUserId
		then MatchRules.ResolveMatchWinner(firstUserId, secondUserId, state.scores)
		else nil
	state.winnerUserId = winnerUserId
	self:SetPhase("MatchResult")
	roundService:CancelCurrent()
	emit("MatchEnded", { winnerUserId = winnerUserId, scores = table.clone(state.scores) })
	scheduleReturnToWaiting(self)
end

function MatchService:GetCurrentRoundId(): number?
	return if state.currentRound then state.currentRound.roundId else nil
end

function MatchService:IsRoundActive(roundId: number): boolean
	return state.phase == "RoundActive" and state.currentRound ~= nil and state.currentRound.roundId == roundId
end

function MatchService:GetSnapshot(): MatchState
	local roundSnapshot = copyRound(state.currentRound)
	if roundSnapshot then
		local captureSnapshot = captureService:GetSnapshot()
		roundSnapshot.captureOwnerUserId = captureSnapshot.ownerUserId
		roundSnapshot.captureStartedAt = captureSnapshot.holdStartedAt
	end
	return {
		matchId = state.matchId,
		phase = state.phase,
		playerUserIds = table.clone(state.playerUserIds),
		scores = table.clone(state.scores),
		currentRound = roundSnapshot,
		winnerUserId = state.winnerUserId,
	}
end

function MatchService:Destroy()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(roundResetHandlers)
	roundService:CancelCurrent()
	captureService:Close()
	eventSignal:Destroy()
	state.currentRound = nil
	state.phase = "Destroyed"
end

return MatchService
