--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ConfigValidator = require(ReplicatedStorage.Shared.Config.ConfigValidator)
local ServiceRunner = require(ReplicatedStorage.Shared.Service.ServiceRunner)

local PlayerStateService = require(script.Parent.Player.PlayerStateService)
local MatchService = require(script.Parent.Match.MatchService)
local RoundService = require(script.Parent.Match.RoundService)
local CaptureService = require(script.Parent.Match.CaptureService)
local SpawnService = require(script.Parent.Match.SpawnService)
local RequestValidator = require(script.Parent.Network.RequestValidator)
local RemoteHandler = require(script.Parent.Network.RemoteHandler)
local AmmoService = require(script.Parent.Combat.AmmoService)
local DamageService = require(script.Parent.Combat.DamageService)
local WeaponService = require(script.Parent.Combat.WeaponService)
local CombatService = require(script.Parent.Combat.CombatService)
local MapService = require(script.Parent.World.MapService)

ConfigValidator.AssertValid()

local runner = ServiceRunner.new({
	PlayerStateService,
	MapService,
	RoundService,
	CaptureService,
	SpawnService,
	MatchService,
	AmmoService,
	RequestValidator,
	RemoteHandler,
	DamageService,
	WeaponService,
	CombatService,
})

runner:Run()

game:BindToClose(function()
	runner:Destroy()
end)

print("[BREAKCOVER] Server foundation started")
