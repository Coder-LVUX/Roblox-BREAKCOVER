--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Config = Shared:WaitForChild("Config")
local ConfigValidator = require(Config.ConfigValidator)
local MatchConfig = require(Config.MatchConfig)
local PlayerConfig = require(Config.PlayerConfig)
local WeaponConfig = require(Config.WeaponConfig)
local CoverConfig = require(Config.CoverConfig)
local SlideConfig = require(Config.SlideConfig)
local NetworkConfig = require(Config.NetworkConfig)
local PayloadValidator = require(Shared.Network.PayloadValidator)
local ServiceRunner = require(Shared.Service.ServiceRunner)
local StateTransitionRules = require(Shared.State.StateTransitionRules)

local tests = {}

local function expect(condition: boolean, message: string)
	assert(condition, message)
end

function tests.configValidationAndFreeze()
	local valid, errors = ConfigValidator.Validate()
	assert(valid, table.concat(errors, ", "))
	expect(table.isfrozen(MatchConfig), "MatchConfig must be frozen")
	expect(table.isfrozen(MatchConfig.Capture), "nested match config must be frozen")
	expect(table.isfrozen(WeaponConfig.Weapons.AR), "weapon definitions must be frozen")
	expect(table.isfrozen(CoverConfig.Types), "cover type map must be frozen")
end

function tests.configMatchesConfirmedSrs()
	expect(PlayerConfig.MaximumHealth == 500, "P0 health mismatch")
	expect(MatchConfig.RoundDuration == 90, "round duration mismatch")
	expect(MatchConfig.Capture.RequiredHoldDuration == 8, "capture duration mismatch")
	expect(SlideConfig.MaximumCharges == 2, "slide charge mismatch")
	expect(SlideConfig.RechargeDuration == 6, "slide recharge mismatch")
	expect(SlideConfig.MaximumDistance == 15, "slide distance mismatch")
	expect(SlideConfig.Duration == 0.65, "slide duration mismatch")
	expect(SlideConfig.DamageReduction == 0.3, "slide damage reduction mismatch")
	expect(WeaponConfig.Weapons.AR.MagazineCapacity == 30, "AR magazine mismatch")
	expect(WeaponConfig.Weapons.Pistol.MaximumReserve == nil, "Pistol reserve must be unlimited")
	local count = 0
	for _ in CoverConfig.Types do
		count += 1
	end
	expect(count == 6, "exactly six P0 cover types are required")
end

function tests.actionPayloadValidation()
	local valid = PayloadValidator.ValidateActionRequest({
		protocolVersion = NetworkConfig.ProtocolVersion,
		roundId = 1,
		sequence = 1,
		action = "Slide",
		clientTime = 10,
		payload = { direction = Vector3.xAxis },
	})
	expect(valid, "valid Slide request was rejected")
	local badProtocol = PayloadValidator.ValidateActionRequest({ protocolVersion = 999 })
	expect(not badProtocol, "unsupported protocol was accepted")
	local badDirection = PayloadValidator.ValidateActionRequest({
		protocolVersion = NetworkConfig.ProtocolVersion,
		roundId = 1,
		sequence = 2,
		action = "Slide",
		clientTime = 10,
		payload = { direction = "right" },
	})
	expect(not badDirection, "invalid Slide direction was accepted")
	local authoritativeField = PayloadValidator.ValidateActionRequest({
		protocolVersion = NetworkConfig.ProtocolVersion,
		roundId = 1,
		sequence = 3,
		action = "Fire",
		clientTime = 10,
		payload = { damage = 999 },
	})
	expect(not authoritativeField, "client authoritative damage field was accepted")
end

local function fakeService(name: string, dependencies: { string }?, log: { string })
	return {
		Name = name,
		Dependencies = dependencies,
		Init = function()
			table.insert(log, `init:{name}`)
		end,
		Start = function()
			table.insert(log, `start:{name}`)
		end,
		Destroy = function()
			table.insert(log, `destroy:{name}`)
		end,
	}
end

function tests.serviceLifecycleOrder()
	local log = {}
	local runner = ServiceRunner.new({ fakeService("B", { "A" }, log), fakeService("A", nil, log) })
	runner:Run()
	expect(table.concat(log, ",") == "init:A,init:B,start:A,start:B", "lifecycle startup order mismatch")
	runner:Destroy()
	expect(
		table.concat(log, ",") == "init:A,init:B,start:A,start:B,destroy:B,destroy:A",
		"lifecycle destroy order mismatch"
	)
end

function tests.serviceLifecycleRejectsCycles()
	local ok = pcall(function()
		ServiceRunner.new({ fakeService("A", { "B" }, {}), fakeService("B", { "A" }, {}) })
	end)
	expect(not ok, "circular dependencies must fail")
end

function tests.confirmedStateTransitions()
	expect(StateTransitionRules.CanTransition("Match", "Waiting", "Countdown"), "confirmed match transition rejected")
	expect(StateTransitionRules.CanTransition("Player", "Covered", "Sliding"), "confirmed player transition rejected")
	expect(StateTransitionRules.CanTransition("Cover", "Peeking", "Lowering"), "confirmed cover transition rejected")
	expect(StateTransitionRules.CanTransition("Weapon", "Ready", "Reloading"), "confirmed weapon transition rejected")
	expect(StateTransitionRules.CanTransition("Slide", "Sliding", "Recovering"), "confirmed slide transition rejected")
	expect(
		not StateTransitionRules.CanTransition("Match", "Waiting", "MatchResult"),
		"invalid match transition accepted"
	)
	expect(
		not StateTransitionRules.CanTransition("Weapon", "Reloading", "ReloadingElsewhere"),
		"unknown weapon transition accepted"
	)
end

return tests
