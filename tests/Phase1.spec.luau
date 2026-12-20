--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ServerModules = ServerStorage:WaitForChild("ServerModules")

local NetworkConfig = require(Shared.Config.NetworkConfig)
local ServiceRunner = require(Shared.Service.ServiceRunner)
local TokenBucket = require(ServerModules.Network.TokenBucket)
local PlayerStateService = require(ServerModules.Player.PlayerStateService)
local MatchService = require(ServerModules.Match.MatchService)
local RoundService = require(ServerModules.Match.RoundService)
local CaptureService = require(ServerModules.Match.CaptureService)
local SpawnService = require(ServerModules.Match.SpawnService)
local RequestValidator = require(ServerModules.Network.RequestValidator)
local RemoteHandler = require(ServerModules.Network.RemoteHandler)
local AmmoService = require(ServerModules.Combat.AmmoService)
local MapService = require(ServerModules.World.MapService)

local tests = {}

local function expect(condition: boolean, message: string)
	assert(condition, message)
end

function tests.tokenBucketRefillsUsingInjectedClock()
	local now = 0
	local bucket = TokenBucket.new(2, 2, function()
		return now
	end)
	expect(bucket:Consume(), "first token should be available")
	expect(bucket:Consume(), "second token should be available")
	expect(not bucket:Consume(), "empty bucket should reject")
	now = 0.5
	expect(bucket:Consume(), "one token should refill after half a second")
end

function tests.serverFoundationCreatesRemotesAndCancelsRoundScope()
	local runner = ServiceRunner.new({
		PlayerStateService,
		MapService,
		CaptureService,
		SpawnService,
		MatchService,
		AmmoService,
		RoundService,
		RequestValidator,
		RemoteHandler,
	})
	runner:Run()

	local folder = ReplicatedStorage:FindFirstChild(NetworkConfig.RemoteFolderName)
	expect(folder ~= nil and folder:IsA("Folder"), "remote folder was not created")
	for _, remoteName in { "ActionRequest", "StateSync", "RoundEvent", "CoverUpdated", "ActionFeedback" } do
		local remote = folder:FindFirstChild(remoteName)
		expect(remote ~= nil and remote:IsA("RemoteEvent"), `{remoteName} was not created as RemoteEvent`)
	end

	RoundService:Begin(1)
	expect(RoundService:IsCurrent(1), "round scope was not opened")

	local cleaned = false
	RoundService:AddCleanup(function()
		cleaned = true
	end)
	RoundService:CancelCurrent()
	expect(cleaned, "round cleanup callback did not run")
	expect(not RoundService:IsCurrent(1), "cancelled round remained current")

	runner:Destroy()
	folder:Destroy()
end

return tests
