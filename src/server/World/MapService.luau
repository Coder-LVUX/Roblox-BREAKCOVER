--!strict

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MapService = {
	Name = "MapService",
	Dependencies = {},
}

local generatedArena: Model? = nil

local function createPart(parent: Instance, name: string, size: Vector3, cframe: CFrame, transparency: number): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Anchored = true
	part.Transparency = transparency
	part.Parent = parent
	return part
end

local function hasRequiredMarkers(): boolean
	local sides: { [string]: boolean } = {}
	for _, instance in CollectionService:GetTagged("BC_Spawn") do
		if instance:IsA("BasePart") then
			local side = instance:GetAttribute("Side")
			if side == "A" or side == "B" then
				sides[side] = true
			end
		end
	end
	return sides.A == true and sides.B == true and #CollectionService:GetTagged("BC_CaptureZone") > 0
end

function MapService:Init(_context: any)
	generatedArena = nil
end

function MapService:Start()
	if hasRequiredMarkers() then
		return
	end
	if not RunService:IsStudio() then
		warn("BREAKCOVER map markers are missing; matches will remain in Waiting")
		return
	end

	local arena = Instance.new("Model")
	arena.Name = "BREAKCOVER_DevelopmentArena"
	arena.Parent = Workspace
	generatedArena = arena

	local floor = createPart(arena, "Floor", Vector3.new(100, 1, 60), CFrame.new(0, -0.5, 0), 0)
	floor.Material = Enum.Material.Concrete

	local spawnA =
		createPart(arena, "SpawnA", Vector3.new(6, 1, 6), CFrame.lookAt(Vector3.new(-35, 3, 0), Vector3.zero), 1)
	spawnA.CanCollide = false
	spawnA.CanQuery = false
	spawnA:SetAttribute("Side", "A")
	CollectionService:AddTag(spawnA, "BC_Spawn")

	local spawnB =
		createPart(arena, "SpawnB", Vector3.new(6, 1, 6), CFrame.lookAt(Vector3.new(35, 3, 0), Vector3.zero), 1)
	spawnB.CanCollide = false
	spawnB.CanQuery = false
	spawnB:SetAttribute("Side", "B")
	CollectionService:AddTag(spawnB, "BC_Spawn")

	local capture = createPart(arena, "CaptureZone", Vector3.new(16, 0.2, 16), CFrame.new(0, 0.1, 0), 0.75)
	capture.Color = Color3.fromRGB(255, 193, 7)
	capture.Material = Enum.Material.Neon
	capture.CanCollide = false
	capture.CanQuery = false
	CollectionService:AddTag(capture, "BC_CaptureZone")
end

function MapService:Destroy()
	if generatedArena then
		generatedArena:Destroy()
		generatedArena = nil
	end
end

return MapService
