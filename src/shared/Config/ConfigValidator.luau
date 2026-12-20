--!strict

local MatchConfig = require(script.Parent.MatchConfig)
local PlayerConfig = require(script.Parent.PlayerConfig)
local WeaponConfig = require(script.Parent.WeaponConfig)
local CoverConfig = require(script.Parent.CoverConfig)
local SlideConfig = require(script.Parent.SlideConfig)
local NetworkConfig = require(script.Parent.NetworkConfig)

local ConfigValidator = {}

local function positive(errors: { string }, path: string, value: number)
	if value <= 0 then
		table.insert(errors, `{path} must be greater than zero`)
	end
end

function ConfigValidator.Validate(): (boolean, { string })
	local errors = {}
	positive(errors, "Player.MaximumHealth", PlayerConfig.MaximumHealth)
	positive(errors, "Match.RoundDuration", MatchConfig.RoundDuration)
	positive(errors, "Match.MaximumRounds", MatchConfig.MaximumRounds)
	positive(errors, "Match.RoundsToWin", MatchConfig.RoundsToWin)
	positive(errors, "Match.Capture.RequiredHoldDuration", MatchConfig.Capture.RequiredHoldDuration)
	if MatchConfig.RoundsToWin > MatchConfig.MaximumRounds then
		table.insert(errors, "Match.RoundsToWin cannot exceed Match.MaximumRounds")
	end
	if MatchConfig.Capture.OpenAtElapsed >= MatchConfig.RoundDuration then
		table.insert(errors, "Match.Capture.OpenAtElapsed must be before round end")
	end
	positive(errors, "Cover.AttachDistance", CoverConfig.AttachDistance)
	positive(errors, "Cover.PeekDuration", CoverConfig.PeekDuration)
	positive(errors, "Slide.MaximumCharges", SlideConfig.MaximumCharges)
	positive(errors, "Slide.RechargeDuration", SlideConfig.RechargeDuration)
	positive(errors, "Slide.MaximumDistance", SlideConfig.MaximumDistance)
	positive(errors, "Slide.Duration", SlideConfig.Duration)
	if SlideConfig.DamageReduction < 0 or SlideConfig.DamageReduction >= 1 then
		table.insert(errors, "Slide.DamageReduction must be in [0, 1)")
	end
	for weaponId, weapon in WeaponConfig.Weapons do
		positive(errors, `Weapon.{weaponId}.MagazineCapacity`, weapon.MagazineCapacity)
		positive(errors, `Weapon.{weaponId}.ReloadDuration`, weapon.ReloadDuration)
		positive(errors, `Weapon.{weaponId}.RoundsPerSecond`, weapon.RoundsPerSecond)
		if weapon.MaximumReserve ~= nil and weapon.MaximumReserve < 0 then
			table.insert(errors, `Weapon.{weaponId}.MaximumReserve cannot be negative`)
		end
	end
	for coverType, cover in CoverConfig.Types do
		positive(errors, `Cover.{coverType}.MaximumDurability`, cover.MaximumDurability)
	end
	positive(errors, "Network.ProtocolVersion", NetworkConfig.ProtocolVersion)
	positive(errors, "Network.MaximumClientTimeSkew", NetworkConfig.MaximumClientTimeSkew)
	positive(errors, "Network.AimProjectionDistance", NetworkConfig.AimProjectionDistance)
	for group, limit in NetworkConfig.RateLimits do
		positive(errors, `Network.RateLimits.{group}.Capacity`, limit.Capacity)
		positive(errors, `Network.RateLimits.{group}.RefillPerSecond`, limit.RefillPerSecond)
	end
	for action, group in NetworkConfig.ActionRateLimitGroups do
		if NetworkConfig.RateLimits[group] == nil then
			table.insert(errors, `Network action {action} references unknown rate limit group {group}`)
		end
	end
	return #errors == 0, errors
end

function ConfigValidator.AssertValid()
	local valid, errors = ConfigValidator.Validate()
	if not valid then
		error("Invalid BREAKCOVER configuration:\n- " .. table.concat(errors, "\n- "), 2)
	end
end

return table.freeze(ConfigValidator)
