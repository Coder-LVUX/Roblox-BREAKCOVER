--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local MatchRules = require(Shared.Match.MatchRules)

local tests = {}

local function expect(condition: boolean, message: string)
	assert(condition, message)
end

function tests.timeoutUsesHealthAndAllowsDraw()
	local winner, reason = MatchRules.ResolveTimeout(10, 300, 20, 200)
	expect(winner == 10 and reason == "Health", "higher health must win timeout")
	local drawWinner, drawReason = MatchRules.ResolveTimeout(10, 200, 20, 200)
	expect(drawWinner == nil and drawReason == "TimeoutDraw", "equal health must draw")
end

function tests.matchEndsAtTargetScoreOrMaximumRound()
	expect(MatchRules.ShouldEndMatch({ [10] = 3, [20] = 1 }, 4), "three wins must end match")
	expect(MatchRules.ShouldEndMatch({ [10] = 2, [20] = 2 }, 5), "round five must end match")
	expect(not MatchRules.ShouldEndMatch({ [10] = 2, [20] = 1 }, 4), "unfinished match ended early")
end

function tests.matchWinnerMayBeDraw()
	expect(MatchRules.ResolveMatchWinner(10, 20, { [10] = 3, [20] = 2 }) == 10, "higher score must win")
	expect(MatchRules.ResolveMatchWinner(10, 20, { [10] = 2, [20] = 2 }) == nil, "equal score must draw")
end

return tests
