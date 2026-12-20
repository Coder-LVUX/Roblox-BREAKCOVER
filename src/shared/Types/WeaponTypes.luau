--!strict
export type WeaponId = "AR" | "Pistol"
export type WeaponStatus = "Ready" | "Reloading" | "Locked"
export type WeaponState = {
	id: WeaponId,
	magazine: number,
	reserve: number?,
	status: WeaponStatus,
	lastShotAt: number?,
	reloadEndsAt: number?,
	nextReserveRegenerationAt: number?,
}

local WeaponTypes = {}

return table.freeze(WeaponTypes)
