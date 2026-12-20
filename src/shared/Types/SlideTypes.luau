--!strict

export type SlideStatus = "Ready" | "Sliding" | "Recovering" | "Locked"
export type SlideState = {
	status: SlideStatus,
	charges: number,
	nextChargeAt: number?,
	startedAt: number?,
	direction: Vector3?,
}

return table.freeze({})
