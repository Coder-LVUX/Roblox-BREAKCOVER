--!strict
local MatchConfig = {
	RequiredPlayers = 2,
	CountdownDuration = 3,
	RoundDuration = 90,
	RoundResultDuration = 5,
	RoundsToWin = 3,
	MaximumRounds = 5,
	Capture = table.freeze({
		OpenAtElapsed = 60,
		RequiredHoldDuration = 8,
		Radius = 8,
	}),
}

return table.freeze(MatchConfig)
