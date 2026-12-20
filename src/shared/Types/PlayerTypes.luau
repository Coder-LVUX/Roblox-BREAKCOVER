--!strict
export type MovementState = "Free" | "Covered" | "Peeking" | "Sliding" | "Locked" | "Dead"
export type SlideState = {
	charges: number,
	nextChargeAt: number?,
	startedAt: number?,
	direction: Vector3?,
}
export type PlayerState = {
	userId: number,
	health: number,
	isAlive: boolean,
	movementState: MovementState,
	coverId: string?,
	coverPointId: string?,
	activeWeaponId: "AR" | "Pistol",
	slide: SlideState,
	lastAcceptedSequence: number,
}

local PlayerTypes = {}

return table.freeze(PlayerTypes)
