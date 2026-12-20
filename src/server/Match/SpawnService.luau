--!strict

local CollectionService = game:GetService("CollectionService")

local SPAWN_TAG = "BC_Spawn"

local SpawnService = {
	Name = "SpawnService",
	Dependencies = {},
}

local sideByUserId: { [number]: "A" | "B" } = {}
local availabilityChanged: BindableEvent
local connections: { RBXScriptConnection } = {}

local function findSpawn(side: "A" | "B"): BasePart?
	for _, instance in CollectionService:GetTagged(SPAWN_TAG) do
		if instance:IsA("BasePart") and instance:GetAttribute("Side") == side then
			return instance
		end
	end
	return nil
end

function SpawnService:Init(_context: any)
	table.clear(sideByUserId)
	table.clear(connections)
	availabilityChanged = Instance.new("BindableEvent")
end

function SpawnService:Start()
	table.insert(
		connections,
		CollectionService:GetInstanceAddedSignal(SPAWN_TAG):Connect(function()
			availabilityChanged:Fire()
		end)
	)
	table.insert(
		connections,
		CollectionService:GetInstanceRemovedSignal(SPAWN_TAG):Connect(function()
			availabilityChanged:Fire()
		end)
	)
end

function SpawnService:ConnectAvailabilityChanged(callback: () -> ()): RBXScriptConnection
	return availabilityChanged.Event:Connect(callback)
end

function SpawnService:AssignSides(players: { Player }, roundNumber: number)
	assert(#players == 2, "exactly two players are required for side assignment")
	local swap = roundNumber % 2 == 0
	sideByUserId[players[1].UserId] = if swap then "B" else "A"
	sideByUserId[players[2].UserId] = if swap then "A" else "B"
end

function SpawnService:GetSide(userId: number): ("A" | "B")?
	return sideByUserId[userId]
end

function SpawnService:GetAssignments(): { [number]: "A" | "B" }
	return table.clone(sideByUserId)
end

function SpawnService:SpawnPlayers(players: { Player }): boolean
	local success = true
	for _, player in players do
		local side = sideByUserId[player.UserId]
		local spawnPart = if side then findSpawn(side) else nil
		local character = player.Character
		if not spawnPart or not character then
			success = false
			continue
		end
		character:PivotTo(spawnPart.CFrame)
	end
	return success
end

function SpawnService:HasRequiredSpawns(): boolean
	return findSpawn("A") ~= nil and findSpawn("B") ~= nil
end

function SpawnService:Destroy()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	availabilityChanged:Destroy()
	table.clear(sideByUserId)
end

return SpawnService
