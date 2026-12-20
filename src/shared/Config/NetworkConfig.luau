--!strict

local NetworkConfig = {
	RemoteFolderName = "BREAKCOVERRemotes",
	ProtocolVersion = 1,
	MaximumSequenceGap = 1_000,
	MaximumClientTimeSkew = 2,
	AimProjectionDistance = 4_096,
	RateLimits = table.freeze({
		Global = table.freeze({ Capacity = 40, RefillPerSecond = 30 }),
		Fire = table.freeze({ Capacity = 12, RefillPerSecond = 10 }),
		Aim = table.freeze({ Capacity = 10, RefillPerSecond = 8 }),
		Movement = table.freeze({ Capacity = 6, RefillPerSecond = 3 }),
		WeaponUtility = table.freeze({ Capacity = 6, RefillPerSecond = 3 }),
	}),
	ActionRateLimitGroups = table.freeze({
		AimStart = "Aim",
		AimStop = "Aim",
		Fire = "Fire",
		Reload = "WeaponUtility",
		EquipWeapon = "WeaponUtility",
		Slide = "Movement",
		LeaveCover = "Movement",
	}),
}

return table.freeze(NetworkConfig)
