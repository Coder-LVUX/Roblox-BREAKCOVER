--!strict
export type CoverType = "WoodCrate" | "WoodFence" | "MetalCrate" | "Sandbag" | "BrickWall" | "Concrete"

local CoverConfig = {
	AttachDistance = 2,
	PeekDuration = 0.25,
	DamageThresholds = table.freeze({ 0.75, 0.5, 0.25 }),
	Types = table.freeze({
		WoodCrate = table.freeze({ DisplayName = "Thùng gỗ", MaximumDurability = 200 }),
		WoodFence = table.freeze({ DisplayName = "Hàng rào gỗ", MaximumDurability = 300 }),
		MetalCrate = table.freeze({ DisplayName = "Thùng sắt", MaximumDurability = 400 }),
		Sandbag = table.freeze({ DisplayName = "Bao cát", MaximumDurability = 600 }),
		BrickWall = table.freeze({ DisplayName = "Tường gạch", MaximumDurability = 800 }),
		Concrete = table.freeze({ DisplayName = "Bê tông", MaximumDurability = 1200 }),
	}),
}

return table.freeze(CoverConfig)
