--!strict

-- Stable import surface for runtime modules. Type-only modules remain separated by domain.
return table.freeze({
	Match = require(script.Parent.MatchTypes),
	Player = require(script.Parent.PlayerTypes),
	Weapon = require(script.Parent.WeaponTypes),
	Cover = require(script.Parent.CoverTypes),
	Slide = require(script.Parent.SlideTypes),
	Service = require(script.Parent.ServiceTypes),
})
