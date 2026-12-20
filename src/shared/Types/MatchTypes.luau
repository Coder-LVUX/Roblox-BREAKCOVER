--!strict
export type MatchPhase = "Waiting" | "Countdown" | "RoundActive" | "RoundResult" | "MatchResult" | "Destroyed"
export type RoundResultReason = "Elimination" | "DoubleKO" | "Capture" | "Health" | "TimeoutDraw" | "Forfeit"
export type RoundState = {
	roundId: number,
	roundNumber: number,
	countdownEndsAt: number?,
	startedAt: number?,
	endsAt: number?,
	winnerUserId: number?,
	resultReason: RoundResultReason?,
	captureOwnerUserId: number?,
	captureStartedAt: number?,
}
export type MatchState = {
	matchId: string,
	phase: MatchPhase,
	playerUserIds: { number },
	scores: { [number]: number },
	currentRound: RoundState?,
	winnerUserId: number?,
}

local MatchTypes = {}

return table.freeze(MatchTypes)
