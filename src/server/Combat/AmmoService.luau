--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local WeaponConfig = require(ReplicatedStorage.Shared.Config.WeaponConfig)
local CombatRules = require(ReplicatedStorage.Shared.Combat.CombatRules)

type WeaponRuntimeState = {
	magazine: number,
	reserve: number?,
	status: "Ready" | "Reloading" | "Locked",
	lastShotAt: number?,
	reloadEndsAt: number?,
}

type LoadoutState = {
	weapons: { [string]: WeaponRuntimeState },
	lastAnyShotAt: number?,
	nextReserveRegenerationAt: number?,
	reloadGeneration: number,
}

local AmmoService = {
	Name = "AmmoService",
	Dependencies = { "MatchService", "PlayerStateService" },
}

local matchService: any
local playerStateService: any
local loadouts: { [number]: LoadoutState } = {}
local connections: { RBXScriptConnection } = {}
local changedSignal: BindableEvent

local function newWeaponState(weaponId: string): WeaponRuntimeState
	local definition = WeaponConfig.Weapons[weaponId]
	return {
		magazine = definition.MagazineCapacity,
		reserve = definition.MaximumReserve,
		status = "Ready",
		lastShotAt = nil,
		reloadEndsAt = nil,
	}
end

local function resetLoadout(userId: number)
	local previous = loadouts[userId]
	loadouts[userId] = {
		weapons = {
			AR = newWeaponState("AR"),
			Pistol = newWeaponState("Pistol"),
		},
		lastAnyShotAt = nil,
		nextReserveRegenerationAt = nil,
		reloadGeneration = if previous then previous.reloadGeneration + 1 else 0,
	}
	playerStateService:SetActiveWeaponId(userId, WeaponConfig.DefaultWeapon)
	changedSignal:Fire()
end

local function copyLoadout(loadout: LoadoutState): { [string]: any }
	local weapons = {}
	for weaponId, state in loadout.weapons do
		weapons[weaponId] = table.clone(state)
	end
	return {
		weapons = weapons,
		lastAnyShotAt = loadout.lastAnyShotAt,
		nextReserveRegenerationAt = loadout.nextReserveRegenerationAt,
	}
end

function AmmoService:Init(context: any)
	matchService = context:GetService("MatchService")
	playerStateService = context:GetService("PlayerStateService")
	table.clear(loadouts)
	table.clear(connections)
	changedSignal = Instance.new("BindableEvent")
	matchService:RegisterRoundResetHandler(function()
		for _, player in Players:GetPlayers() do
			resetLoadout(player.UserId)
		end
	end)
end

function AmmoService:Start()
	for _, player in Players:GetPlayers() do
		resetLoadout(player.UserId)
	end
	table.insert(
		connections,
		Players.PlayerAdded:Connect(function(player)
			resetLoadout(player.UserId)
		end)
	)
	table.insert(
		connections,
		Players.PlayerRemoving:Connect(function(player)
			loadouts[player.UserId] = nil
		end)
	)
	table.insert(
		connections,
		matchService:ConnectEvent(function(event)
			if event.event ~= "Ended" and event.event ~= "MatchEnded" then
				return
			end
			for _, loadout in loadouts do
				loadout.reloadGeneration += 1
				for _, weaponState in loadout.weapons do
					if weaponState.status == "Reloading" then
						weaponState.status = "Ready"
						weaponState.reloadEndsAt = nil
					end
				end
			end
			changedSignal:Fire()
		end)
	)
	table.insert(
		connections,
		RunService.Heartbeat:Connect(function()
			local now = Workspace:GetServerTimeNow()
			for _, loadout in loadouts do
				local roundId = matchService:GetCurrentRoundId()
				if not roundId or not matchService:IsRoundActive(roundId) then
					continue
				end
				local regeneration = WeaponConfig.Weapons.AR.ReserveRegeneration
				local arState = loadout.weapons.AR
				if regeneration and loadout.nextReserveRegenerationAt and now >= loadout.nextReserveRegenerationAt then
					local maximumReserve = WeaponConfig.Weapons.AR.MaximumReserve
					if maximumReserve and arState.reserve then
						local previousReserve = arState.reserve
						arState.reserve = math.min(maximumReserve, arState.reserve + regeneration.Amount)
						if arState.reserve ~= previousReserve then
							changedSignal:Fire()
						end
					end
					loadout.nextReserveRegenerationAt += regeneration.Interval
					if maximumReserve and arState.reserve == maximumReserve then
						loadout.nextReserveRegenerationAt = nil
					end
				end
			end
		end)
	)
end

function AmmoService:ConnectChanged(callback: () -> ()): RBXScriptConnection
	return changedSignal.Event:Connect(callback)
end

function AmmoService:GetWeaponState(userId: number, weaponId: string): WeaponRuntimeState?
	local loadout = loadouts[userId]
	local state = if loadout then loadout.weapons[weaponId] else nil
	return if state then table.clone(state) else nil
end

function AmmoService:GetSnapshot(): { [number]: { [string]: any } }
	local snapshot = {}
	for userId, loadout in loadouts do
		snapshot[userId] = copyLoadout(loadout)
	end
	return snapshot
end

function AmmoService:ConsumeRound(userId: number, weaponId: string, now: number): boolean
	local loadout = loadouts[userId]
	local state = if loadout then loadout.weapons[weaponId] else nil
	if not loadout or not state or state.status ~= "Ready" or state.magazine <= 0 then
		return false
	end
	state.magazine -= 1
	state.lastShotAt = now
	loadout.lastAnyShotAt = now
	local regeneration = WeaponConfig.Weapons.AR.ReserveRegeneration
	if regeneration then
		loadout.nextReserveRegenerationAt = now + regeneration.IdleDelay + regeneration.Interval
	end
	changedSignal:Fire()
	return true
end

function AmmoService:CanFire(userId: number, weaponId: string, now: number): (boolean, string?)
	local loadout = loadouts[userId]
	local state = if loadout then loadout.weapons[weaponId] else nil
	local definition = WeaponConfig.Weapons[weaponId]
	if not state or not definition then
		return false, "unknown_weapon"
	end
	if state.status ~= "Ready" then
		return false, "weapon_not_ready"
	end
	if state.magazine <= 0 then
		return false, "empty_magazine"
	end
	if not CombatRules.IsFireIntervalValid(state.lastShotAt, now, definition.RoundsPerSecond) then
		return false, "fire_rate_limited"
	end
	return true, nil
end

function AmmoService:Equip(userId: number, weaponId: string): boolean
	local loadout = loadouts[userId]
	if not loadout or not loadout.weapons[weaponId] then
		return false
	end
	loadout.reloadGeneration += 1
	for _, state in loadout.weapons do
		if state.status == "Reloading" then
			state.status = "Ready"
			state.reloadEndsAt = nil
		end
	end
	local equipped = playerStateService:SetActiveWeaponId(userId, weaponId)
	if equipped then
		changedSignal:Fire()
	end
	return equipped
end

function AmmoService:BeginReload(userId: number, weaponId: string): boolean
	local loadout = loadouts[userId]
	local state = if loadout then loadout.weapons[weaponId] else nil
	local definition = WeaponConfig.Weapons[weaponId]
	if not loadout or not state or not definition or state.status ~= "Ready" then
		return false
	end
	if state.magazine >= definition.MagazineCapacity then
		return false
	end
	if state.reserve ~= nil and state.reserve <= 0 then
		return false
	end

	loadout.reloadGeneration += 1
	local generation = loadout.reloadGeneration
	state.status = "Reloading"
	state.reloadEndsAt = Workspace:GetServerTimeNow() + definition.ReloadDuration
	changedSignal:Fire()
	task.delay(definition.ReloadDuration, function()
		local currentLoadout = loadouts[userId]
		local currentState = if currentLoadout then currentLoadout.weapons[weaponId] else nil
		if not currentLoadout or not currentState or currentLoadout.reloadGeneration ~= generation then
			return
		end
		if currentState.reserve == nil then
			currentState.magazine = definition.MagazineCapacity
		else
			local transferred = CombatRules.CalculateReloadTransfer(
				currentState.magazine,
				definition.MagazineCapacity,
				currentState.reserve
			)
			currentState.magazine += transferred
			currentState.reserve -= transferred
		end
		currentState.status = "Ready"
		currentState.reloadEndsAt = nil
		changedSignal:Fire()
	end)
	return true
end

function AmmoService:Destroy()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for _, loadout in loadouts do
		loadout.reloadGeneration += 1
	end
	table.clear(loadouts)
	changedSignal:Destroy()
	matchService = nil
	playerStateService = nil
end

return AmmoService
