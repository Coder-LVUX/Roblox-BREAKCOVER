--!strict

local SlideConfig = require(script.Parent.Parent.Config.SlideConfig)

local CombatRules = {}

function CombatRules.CalculateDamage(baseDamage: number, isSliding: boolean): number
	local multiplier = if isSliding then 1 - SlideConfig.DamageReduction else 1
	return math.floor(baseDamage * multiplier + 0.5)
end

function CombatRules.IsFireIntervalValid(lastShotAt: number?, now: number, roundsPerSecond: number): boolean
	return lastShotAt == nil or now - lastShotAt >= 1 / roundsPerSecond
end

function CombatRules.CalculateReloadTransfer(magazine: number, capacity: number, reserve: number): number
	return math.min(math.max(0, capacity - magazine), math.max(0, reserve))
end

return table.freeze(CombatRules)
