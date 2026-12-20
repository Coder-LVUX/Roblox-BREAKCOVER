--!strict
export type WeaponId = "AR" | "Pistol"
export type WeaponDefinition = {
	DisplayName: string,
	MagazineCapacity: number,
	MaximumReserve: number?,
	ReloadDuration: number,
	BodyDamage: number,
	HeadDamage: number,
	CoverDamage: number,
	RoundsPerSecond: number,
	ReserveRegeneration: { IdleDelay: number, Interval: number, Amount: number }?,
}

local ar: WeaponDefinition = {
	DisplayName = "AR",
	MagazineCapacity = 30,
	MaximumReserve = 90,
	ReloadDuration = 2.2,
	BodyDamage = 32,
	HeadDamage = 48,
	CoverDamage = 20,
	RoundsPerSecond = 8,
	ReserveRegeneration = table.freeze({ IdleDelay = 5, Interval = 10, Amount = 15 }),
}

local pistol: WeaponDefinition = {
	DisplayName = "Pistol",
	MagazineCapacity = 15,
	MaximumReserve = nil,
	ReloadDuration = 1.3,
	BodyDamage = 25,
	HeadDamage = 40,
	CoverDamage = 2,
	RoundsPerSecond = 4,
	ReserveRegeneration = nil,
}

local WeaponConfig = {
	DefaultWeapon = "AR" :: WeaponId,
	Weapons = table.freeze({
		AR = table.freeze(ar),
		Pistol = table.freeze(pistol),
	}),
}

return table.freeze(WeaponConfig)
