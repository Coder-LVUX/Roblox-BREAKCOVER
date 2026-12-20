--!strict

local RoundService = {
	Name = "RoundService",
	Dependencies = {},
}

local generation = 0
local currentRoundId: number? = nil
local trackedConnections: { RBXScriptConnection } = {}
local cleanupCallbacks: { () -> () } = {}

function RoundService:Init(context: any)
	local _ = context
	generation = 0
	currentRoundId = nil
	table.clear(trackedConnections)
	table.clear(cleanupCallbacks)
end

function RoundService:Start() end

function RoundService:CancelCurrent()
	generation += 1
	currentRoundId = nil
	for _, connection in trackedConnections do
		connection:Disconnect()
	end
	for index = #cleanupCallbacks, 1, -1 do
		local ok, message = pcall(cleanupCallbacks[index])
		if not ok then
			warn(`Round cleanup failed: {message}`)
		end
	end
	table.clear(trackedConnections)
	table.clear(cleanupCallbacks)
end

function RoundService:Begin(roundId: number)
	assert(roundId > 0 and roundId % 1 == 0, "roundId must be a positive integer")
	self:CancelCurrent()
	currentRoundId = roundId
end

function RoundService:IsCurrent(roundId: number): boolean
	return currentRoundId == roundId
end

function RoundService:TrackConnection(connection: RBXScriptConnection)
	assert(currentRoundId ~= nil, "cannot track a connection without an active round scope")
	table.insert(trackedConnections, connection)
end

function RoundService:AddCleanup(callback: () -> ())
	assert(currentRoundId ~= nil, "cannot add cleanup without an active round scope")
	table.insert(cleanupCallbacks, callback)
end

function RoundService:Delay(seconds: number, callback: () -> ())
	assert(currentRoundId ~= nil, "cannot schedule without an active round scope")
	assert(seconds >= 0, "delay must not be negative")
	local scheduledGeneration = generation
	task.delay(seconds, function()
		if generation == scheduledGeneration and currentRoundId ~= nil then
			callback()
		end
	end)
end

function RoundService:Destroy()
	self:CancelCurrent()
end

return RoundService
