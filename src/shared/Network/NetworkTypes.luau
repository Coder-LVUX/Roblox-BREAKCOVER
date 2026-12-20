--!strict
export type ActionType = "AimStart" | "AimStop" | "Fire" | "Reload" | "EquipWeapon" | "Slide" | "LeaveCover"
export type ActionRequest = {
	protocolVersion: number,
	roundId: number,
	sequence: number,
	action: ActionType,
	clientTime: number,
	payload: { [string]: any },
}

export type StateSnapshot = {
	protocolVersion: number,
	serverTime: number,
	match: { [string]: any },
	players: { [number]: { [string]: any } },
	weapons: { [number]: { [string]: any } },
}

export type RoundEventPayload = {
	roundId: number,
	event: "Waiting" | "Countdown" | "Started" | "CaptureOpened" | "Ended" | "MatchEnded",
	serverTime: number,
	data: { [string]: any },
}

export type CoverUpdatedPayload = {
	coverId: string,
	durability: number,
	maximumDurability: number,
	isDestroyed: boolean,
	serverTime: number,
}

export type NetworkPayload = ActionRequest | StateSnapshot | RoundEventPayload | CoverUpdatedPayload

local NetworkTypes = {}

return table.freeze(NetworkTypes)
