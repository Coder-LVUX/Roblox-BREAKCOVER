--!strict

local StateTransitionRules = {}

local RULES: { [string]: { [string]: boolean } } = {
	Match = {
		["Waiting>Countdown"] = true,
		["Countdown>Waiting"] = true,
		["Countdown>RoundActive"] = true,
		["Countdown>MatchResult"] = true,
		["RoundActive>RoundResult"] = true,
		["RoundActive>MatchResult"] = true,
		["RoundResult>Countdown"] = true,
		["RoundResult>MatchResult"] = true,
		["MatchResult>Destroyed"] = true,
	},
	Player = {
		["Free>Covered"] = true,
		["Free>Sliding"] = true,
		["Free>Locked"] = true,
		["Free>Dead"] = true,
		["Covered>Peeking"] = true,
		["Covered>Free"] = true,
		["Covered>Sliding"] = true,
		["Covered>Dead"] = true,
		["Peeking>Covered"] = true,
		["Peeking>Sliding"] = true,
		["Peeking>Dead"] = true,
		["Sliding>Free"] = true,
		["Sliding>Covered"] = true,
		["Sliding>Dead"] = true,
		["Locked>Free"] = true,
		["Locked>Dead"] = true,
	},
	Cover = {
		["Free>Attaching"] = true,
		["Attaching>Covered"] = true,
		["Attaching>Free"] = true,
		["Covered>Peeking"] = true,
		["Covered>Detaching"] = true,
		["Peeking>Lowering"] = true,
		["Peeking>Detaching"] = true,
		["Lowering>Covered"] = true,
		["Lowering>Detaching"] = true,
		["Detaching>Free"] = true,
	},
	Weapon = {
		["Ready>Reloading"] = true,
		["Ready>Locked"] = true,
		["Reloading>Ready"] = true,
		["Reloading>Locked"] = true,
		["Locked>Ready"] = true,
	},
	Slide = {
		["Ready>Sliding"] = true,
		["Sliding>Recovering"] = true,
		["Sliding>Locked"] = true,
		["Recovering>Ready"] = true,
		["Recovering>Sliding"] = true,
		["Recovering>Locked"] = true,
		["Locked>Ready"] = true,
	},
}

function StateTransitionRules.CanTransition(machine: string, fromState: string, toState: string): boolean
	if fromState == toState then
		return true
	end
	local machineRules = RULES[machine]
	return machineRules ~= nil and machineRules[`{fromState}>{toState}`] == true
end

return table.freeze(StateTransitionRules)
