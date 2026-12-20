--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerConfig = require(ReplicatedStorage.Shared.Config.PlayerConfig)
local SlideConfig = require(ReplicatedStorage.Shared.Config.SlideConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.Config.WeaponConfig)

type PlayerState = {
	userId: number,
	health: number,
	isAlive: boolean,
	movementState: string,
	coverId: string?,
	coverPointId: string?,
	activeWeaponId: string,
	slide: {
		charges: number,
		nextChargeAt: number?,
		startedAt: number?,
		direction: Vector3?,
	},
	lastAcceptedSequence: number,
}

local PlayerStateService = {
	Name = "PlayerStateService",
	Dependencies = {},
}

local states: { [number]: PlayerState } = {}
local connections: { RBXScriptConnection } = {}
local movementDefaults: { [number]: { walkSpeed: number, jumpPower: number, jumpHeight: number } } = {}

local function applyStateToCharacter(player: Player, state: PlayerState)
	local character = player.Character
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid then
		return
	end
	if not movementDefaults[player.UserId] then
		movementDefaults[player.UserId] = {
			walkSpeed = humanoid.WalkSpeed,
			jumpPower = humanoid.JumpPower,
			jumpHeight = humanoid.JumpHeight,
		}
	end
	humanoid.MaxHealth = PlayerConfig.MaximumHealth
	humanoid.Health = state.health
	local locked = state.movementState == "Locked" or state.movementState == "Dead"
	local defaults = movementDefaults[player.UserId]
	humanoid.WalkSpeed = if locked then 0 else defaults.walkSpeed
	humanoid.JumpPower = if locked then 0 else defaults.jumpPower
	humanoid.JumpHeight = if locked then 0 else defaults.jumpHeight
	humanoid.AutoRotate = not locked
	if root and root:IsA("BasePart") then
		root.Anchored = locked and state.isAlive
	end
end

local function copyState(state: PlayerState): PlayerState
	return {
		userId = state.userId,
		health = state.health,
		isAlive = state.isAlive,
		movementState = state.movementState,
		coverId = state.coverId,
		coverPointId = state.coverPointId,
		activeWeaponId = state.activeWeaponId,
		slide = {
			charges = state.slide.charges,
			nextChargeAt = state.slide.nextChargeAt,
			startedAt = state.slide.startedAt,
			direction = state.slide.direction,
		},
		lastAcceptedSequence = state.lastAcceptedSequence,
	}
end

function PlayerStateService:Init(_context: any)
	Players.RespawnTime = 1_000_000
	table.clear(states)
	table.clear(connections)
	table.clear(movementDefaults)
end

function PlayerStateService:AddPlayer(player: Player)
	if states[player.UserId] then
		return
	end
	states[player.UserId] = {
		userId = player.UserId,
		health = PlayerConfig.MaximumHealth,
		isAlive = true,
		movementState = "Locked",
		coverId = nil,
		coverPointId = nil,
		activeWeaponId = WeaponConfig.DefaultWeapon,
		slide = {
			charges = SlideConfig.MaximumCharges,
			nextChargeAt = nil,
			startedAt = nil,
			direction = nil,
		},
		lastAcceptedSequence = 0,
	}
	if player.Character then
		applyStateToCharacter(player, states[player.UserId])
	end
	table.insert(
		connections,
		player.CharacterAdded:Connect(function()
			task.defer(function()
				local state = states[player.UserId]
				if state then
					applyStateToCharacter(player, state)
				end
			end)
		end)
	)
end

function PlayerStateService:RemovePlayer(player: Player)
	states[player.UserId] = nil
	movementDefaults[player.UserId] = nil
end

function PlayerStateService:Start()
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

function PlayerStateService:GetState(userId: number): PlayerState?
	local state = states[userId]
	return if state then copyState(state) else nil
end

function PlayerStateService:GetLastAcceptedSequence(userId: number): number?
	local state = states[userId]
	return if state then state.lastAcceptedSequence else nil
end

function PlayerStateService:ResetForRound(userId: number): boolean
	local state = states[userId]
	if not state then
		return false
	end
	state.health = PlayerConfig.MaximumHealth
	state.isAlive = true
	state.movementState = "Locked"
	state.coverId = nil
	state.coverPointId = nil
	state.activeWeaponId = WeaponConfig.DefaultWeapon
	state.slide.charges = SlideConfig.MaximumCharges
	state.slide.nextChargeAt = nil
	state.slide.startedAt = nil
	state.slide.direction = nil
	local player = Players:GetPlayerByUserId(userId)
	if player then
		local humanoid = if player.Character then player.Character:FindFirstChildOfClass("Humanoid") else nil
		if not humanoid or humanoid.Health <= 0 then
			local ok = pcall(function()
				player:LoadCharacterAsync()
			end)
			if not ok then
				return false
			end
		end
		applyStateToCharacter(player, state)
	end
	return true
end

function PlayerStateService:SetMovementLocked(userId: number, locked: boolean): boolean
	local state = states[userId]
	if not state or not state.isAlive then
		return false
	end
	state.movementState = if locked then "Locked" else "Free"
	local player = Players:GetPlayerByUserId(userId)
	if player then
		applyStateToCharacter(player, state)
	end
	return true
end

function PlayerStateService:SetHealth(userId: number, health: number): boolean
	local state = states[userId]
	if not state then
		return false
	end
	state.health = math.clamp(health, 0, PlayerConfig.MaximumHealth)
	state.isAlive = state.health > 0
	if not state.isAlive then
		state.movementState = "Dead"
	end
	local player = Players:GetPlayerByUserId(userId)
	if player then
		applyStateToCharacter(player, state)
	end
	return true
end

function PlayerStateService:GetHealth(userId: number): number?
	local state = states[userId]
	return if state then state.health else nil
end

function PlayerStateService:GetActiveWeaponId(userId: number): string?
	local state = states[userId]
	return if state then state.activeWeaponId else nil
end

function PlayerStateService:SetActiveWeaponId(userId: number, weaponId: string): boolean
	local state = states[userId]
	if not state then
		return false
	end
	state.activeWeaponId = weaponId
	return true
end

function PlayerStateService:CommitSequence(userId: number, sequence: number): boolean
	local state = states[userId]
	if not state or sequence <= state.lastAcceptedSequence then
		return false
	end
	state.lastAcceptedSequence = sequence
	return true
end

function PlayerStateService:GetSnapshot(): { [number]: PlayerState }
	local snapshot = {}
	for userId, state in states do
		snapshot[userId] = copyState(state)
	end
	return snapshot
end

function PlayerStateService:Destroy()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	table.clear(states)
	table.clear(movementDefaults)
end

return PlayerStateService
