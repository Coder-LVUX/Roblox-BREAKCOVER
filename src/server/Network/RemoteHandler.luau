--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local NetworkConfig = require(ReplicatedStorage.Shared.Config.NetworkConfig)
local Remotes = require(ReplicatedStorage.Shared.Network.Remotes)

type ActionHandler = (player: Player, request: any) -> ()

local RemoteHandler = {
	Name = "RemoteHandler",
	Dependencies = { "AmmoService", "CaptureService", "MatchService", "PlayerStateService", "RequestValidator" },
}

local requestValidator: any
local matchService: any
local playerStateService: any
local ammoService: any
local captureService: any
local remoteFolder: Folder? = nil
local remoteEvents: { [string]: RemoteEvent } = {}
local actionHandlers: { [string]: ActionHandler } = {}
local actionConnection: RBXScriptConnection? = nil
local matchEventConnection: RBXScriptConnection? = nil
local ammoChangedConnection: RBXScriptConnection? = nil
local captureChangedConnection: RBXScriptConnection? = nil
local playerAddedConnection: RBXScriptConnection? = nil
local stateBroadcastPending = false
local destroyed = false

local function getOrCreateFolder(): Folder
	local existing = ReplicatedStorage:FindFirstChild(NetworkConfig.RemoteFolderName)
	if existing then
		assert(existing:IsA("Folder"), `Remote container {NetworkConfig.RemoteFolderName} must be a Folder`)
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = NetworkConfig.RemoteFolderName
	folder.Parent = ReplicatedStorage
	return folder
end

local function getOrCreateRemote(folder: Folder, remoteName: string): RemoteEvent
	local existing = folder:FindFirstChild(remoteName)
	if existing then
		assert(existing:IsA("RemoteEvent"), `{remoteName} must be a RemoteEvent`)
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = remoteName
	remote.Parent = folder
	return remote
end

function RemoteHandler:Init(context: any)
	destroyed = false
	stateBroadcastPending = false
	requestValidator = context:GetService("RequestValidator")
	matchService = context:GetService("MatchService")
	playerStateService = context:GetService("PlayerStateService")
	ammoService = context:GetService("AmmoService")
	captureService = context:GetService("CaptureService")
	remoteFolder = getOrCreateFolder()
	table.clear(remoteEvents)
	table.clear(actionHandlers)
	for _, definition in Remotes do
		remoteEvents[definition.Name] = getOrCreateRemote(remoteFolder, definition.Name)
	end
end

function RemoteHandler:Start()
	local actionRemote = remoteEvents.ActionRequest
	assert(actionRemote, "ActionRequest remote was not initialized")
	actionConnection = actionRemote.OnServerEvent:Connect(function(player, request)
		if type(request) ~= "table" or type(request.action) ~= "string" then
			return
		end
		local handler = actionHandlers[request.action]
		if not handler then
			return
		end
		local accepted, rejectionReason = requestValidator:ValidateAndCommit(player, request)
		if not accepted then
			self:SendActionFeedback(player, {
				kind = "Rejected",
				action = request.action,
				reason = rejectionReason or "request_rejected",
			})
			return
		end
		local ok, message = pcall(handler, player, request)
		if not ok then
			warn(`Action handler failed for {request.action}: {message}`)
		end
	end)
	matchEventConnection = matchService:ConnectEvent(function(payload)
		self:BroadcastRoundEvent(payload)
		self:BroadcastState()
	end)
	ammoChangedConnection = ammoService:ConnectChanged(function()
		self:BroadcastState()
	end)
	captureChangedConnection = captureService:ConnectChanged(function()
		self:BroadcastState()
	end)
	playerAddedConnection = Players.PlayerAdded:Connect(function(player)
		task.defer(function()
			if not destroyed and player.Parent == Players then
				self:SendState(player, self:BuildStateSnapshot())
			end
		end)
	end)
	for _, player in Players:GetPlayers() do
		self:SendState(player, self:BuildStateSnapshot())
	end
end

function RemoteHandler:RegisterActionHandler(action: string, handler: ActionHandler)
	assert(actionHandlers[action] == nil, `Action handler already registered: {action}`)
	actionHandlers[action] = handler
end

function RemoteHandler:GetRemote(name: string): RemoteEvent
	local remote = remoteEvents[name]
	assert(remote, `Unknown remote: {name}`)
	return remote
end

function RemoteHandler:SendState(player: Player, payload: any)
	self:GetRemote("StateSync"):FireClient(player, payload)
end

function RemoteHandler:SendActionFeedback(player: Player, payload: any)
	self:GetRemote("ActionFeedback"):FireClient(player, payload)
end

function RemoteHandler:BuildStateSnapshot(): any
	return {
		protocolVersion = NetworkConfig.ProtocolVersion,
		serverTime = Workspace:GetServerTimeNow(),
		match = matchService:GetSnapshot(),
		players = playerStateService:GetSnapshot(),
		weapons = ammoService:GetSnapshot(),
	}
end

function RemoteHandler:BroadcastState()
	if stateBroadcastPending or destroyed then
		return
	end
	stateBroadcastPending = true
	task.defer(function()
		stateBroadcastPending = false
		if not destroyed then
			self:GetRemote("StateSync"):FireAllClients(self:BuildStateSnapshot())
		end
	end)
end

function RemoteHandler:BroadcastRoundEvent(payload: any)
	self:GetRemote("RoundEvent"):FireAllClients(payload)
end

function RemoteHandler:BroadcastCoverUpdated(payload: any)
	self:GetRemote("CoverUpdated"):FireAllClients(payload)
end

function RemoteHandler:Destroy()
	destroyed = true
	stateBroadcastPending = false
	if actionConnection then
		actionConnection:Disconnect()
		actionConnection = nil
	end
	if matchEventConnection then
		matchEventConnection:Disconnect()
		matchEventConnection = nil
	end
	if ammoChangedConnection then
		ammoChangedConnection:Disconnect()
		ammoChangedConnection = nil
	end
	if captureChangedConnection then
		captureChangedConnection:Disconnect()
		captureChangedConnection = nil
	end
	if playerAddedConnection then
		playerAddedConnection:Disconnect()
		playerAddedConnection = nil
	end
	table.clear(actionHandlers)
	table.clear(remoteEvents)
	remoteFolder = nil
	requestValidator = nil
	matchService = nil
	playerStateService = nil
	ammoService = nil
	captureService = nil
end

return RemoteHandler
