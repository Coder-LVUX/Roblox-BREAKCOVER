--!strict

local MatchConfig = require(script.Parent.Parent.Config.MatchConfig)

local MatchRules = {}

function MatchRules.ResolveTimeout(
	firstUserId: number,
	firstHealth: number,
	secondUserId: number,
	secondHealth: number
): (number?, string)
	if firstHealth == secondHealth then
		return nil, "TimeoutDraw"
	end
	return if firstHealth > secondHealth then firstUserId else secondUserId, "Health"
end

function MatchRules.ShouldEndMatch(scores: { [number]: number }, roundNumber: number): boolean
	for _, score in scores do
		if score >= MatchConfig.RoundsToWin then
			return true
		end
	end
	return roundNumber >= MatchConfig.MaximumRounds
end

function MatchRules.ResolveMatchWinner(firstUserId: number, secondUserId: number, scores: { [number]: number }): number?
	local firstScore = scores[firstUserId] or 0
	local secondScore = scores[secondUserId] or 0
	if firstScore == secondScore then
		return nil
	end
	return if firstScore > secondScore then firstUserId else secondUserId
end

return table.freeze(MatchRules)
