--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local CombatRules = require(Shared.Combat.CombatRules)
local NetworkConfig = require(Shared.Config.NetworkConfig)
local PayloadValidator = require(Shared.Network.PayloadValidator)

local tests = {}

local function expect(condition: boolean, message: string)
	assert(condition, message)
end

function tests.slidingDamageUsesConfirmedReductionAndHalfUpRounding()
	expect(CombatRules.CalculateDamage(32, false) == 32, "standing AR damage mismatch")
	expect(CombatRules.CalculateDamage(32, true) == 22, "sliding AR damage must round to 22")
end

function tests.fireCadenceUsesWeaponRate()
	expect(CombatRules.IsFireIntervalValid(nil, 10, 8), "first shot must be valid")
	expect(not CombatRules.IsFireIntervalValid(10, 10.1, 8), "AR shot before 0.125 seconds was accepted")
	expect(CombatRules.IsFireIntervalValid(10, 10.125, 8), "AR shot at cadence boundary was rejected")
end

function tests.reloadTransferPreservesReserveRules()
	expect(CombatRules.CalculateReloadTransfer(8, 30, 12) == 12, "partial AR reload transfer mismatch")
	expect(CombatRules.CalculateReloadTransfer(8, 30, 90) == 22, "full AR reload transfer mismatch")
end

function tests.firePayloadRequiresAimPoint()
	local valid = PayloadValidator.ValidateActionRequest({
		protocolVersion = NetworkConfig.ProtocolVersion,
		roundId = 1,
		sequence = 1,
		action = "Fire",
		clientTime = 10,
		payload = { aimPoint = Vector3.new(1, 2, 3) },
	})
	expect(valid, "valid Fire payload was rejected")
	local invalid = PayloadValidator.ValidateActionRequest({
		protocolVersion = NetworkConfig.ProtocolVersion,
		roundId = 1,
		sequence = 2,
		action = "Fire",
		clientTime = 10,
		payload = {},
	})
	expect(not invalid, "Fire payload without aimPoint was accepted")
end

return tests
