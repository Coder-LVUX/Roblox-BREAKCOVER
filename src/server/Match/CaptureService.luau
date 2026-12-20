--!strict

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MatchConfig = require(ReplicatedStorage.Shared.Config.MatchConfig)

local CAPTURE_TAG = "BC_CaptureZone"

local CaptureService = {
	Name = "CaptureService",
	Dependencies = { "PlayerStateService" },
}

local playerStateService: any
local heartbeatConnection: RBXScriptConnection? = nil
local ownerUserId: number? = nil
local holdStartedAt: number? = nil
local activeRoundId: number? = nil
local changedSignal: BindableEvent

local function findZone(): BasePart?
	for _, instance in CollectionService:GetTagged(CAPTURE_TAG) do
		if instance:IsA("BasePart") then
			return instance
		end
	end
	return nil
end

local function isPlayerInside(player: Player, zone: BasePart): boolean
	local state = playerStateService:GetState(player.UserId)
	if not state or not state.isAlive then
		return false
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return false
	end
	local offset = root.Position - zone.Position
	local horizontalDistance = Vector2.new(offset.X, offset.Z).Magnitude
	return horizontalDistance <= MatchConfig.Capture.Radius
end

function CaptureService:Init(context: any)
	playerStateService = context:GetService("PlayerStateService")
	ownerUserId = nil
	holdStartedAt = nil
	activeRoundId = nil
	changedSignal = Instance.new("BindableEvent")
end

function CaptureService:Start() end

function CaptureService:Close()
	local wasOpen = activeRoundId ~= nil
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end
	ownerUserId = nil
	holdStartedAt = nil
	activeRoundId = nil
	if wasOpen then
		changedSignal:Fire()
	end
end

function CaptureService:Open(roundId: number, players: { Player }, onCaptured: (number) -> ()): boolean
	self:Close()
	local zone = findZone()
	if not zone then
		warn(`No {CAPTURE_TAG} BasePart found; capture is unavailable for round {roundId}`)
		return false
	end
	activeRoundId = roundId
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local occupants = {}
		for _, player in players do
			if isPlayerInside(player, zone) then
				table.insert(occupants, player.UserId)
			end
		end

		if #occupants ~= 1 then
			local hadOwner = ownerUserId ~= nil
			ownerUserId = nil
			holdStartedAt = nil
			if hadOwner then
				changedSignal:Fire()
			end
			return
		end

		local occupant = occupants[1]
		local now = Workspace:GetServerTimeNow()
		if ownerUserId ~= occupant then
			ownerUserId = occupant
			holdStartedAt = now
			changedSignal:Fire()
			return
		end
		if holdStartedAt and now - holdStartedAt >= MatchConfig.Capture.RequiredHoldDuration then
			self:Close()
			onCaptured(occupant)
		end
	end)
	return true
end

function CaptureService:ConnectChanged(callback: () -> ()): RBXScriptConnection
	return changedSignal.Event:Connect(callback)
end

function CaptureService:GetSnapshot(): { ownerUserId: number?, holdStartedAt: number?, progress: number, isOpen: boolean }
	local progress = 0
	if holdStartedAt then
		progress = math.min(MatchConfig.Capture.RequiredHoldDuration, Workspace:GetServerTimeNow() - holdStartedAt)
	end
	return {
		ownerUserId = ownerUserId,
		holdStartedAt = holdStartedAt,
		progress = progress,
		isOpen = activeRoundId ~= nil,
	}
end

function CaptureService:GetQualifiedOwner(): number?
	if ownerUserId and holdStartedAt then
		local heldFor = Workspace:GetServerTimeNow() - holdStartedAt
		if heldFor >= MatchConfig.Capture.RequiredHoldDuration then
			return ownerUserId
		end
	end
	return nil
end

function CaptureService:Destroy()
	self:Close()
	changedSignal:Destroy()
	playerStateService = nil
end

return CaptureService
