--!strict
export type CoverType = "WoodCrate" | "WoodFence" | "MetalCrate" | "Sandbag" | "BrickWall" | "Concrete"
export type CoverPosture = "Free" | "Attaching" | "Covered" | "Peeking" | "Lowering" | "Detaching"
export type CoverState = {
	id: string,
	coverType: CoverType,
	durability: number,
	maximumDurability: number,
	isDestroyed: boolean,
}

local CoverTypes = {}

return table.freeze(CoverTypes)
