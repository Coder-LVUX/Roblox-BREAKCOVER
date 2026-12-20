--!strict

local NetworkConfig = require(script.Parent.Parent.Config.NetworkConfig)

local PayloadValidator = {}

local ACTIONS = table.freeze({
	AimStart = true,
	AimStop = true,
	Fire = true,
	Reload = true,
	EquipWeapon = true,
	Slide = true,
	LeaveCover = true,
})

local FORBIDDEN_AUTHORITATIVE_FIELDS = table.freeze({
	damage = true,
	health = true,
	hp = true,
	ammo = true,
	cooldown = true,
	durability = true,
	matchResult = true,
	roundResult = true,
})

local function reject(message: string): (boolean, string)
	return false, message
end

local function isFiniteNumber(value: number): boolean
	return value == value and value > -math.huge and value < math.huge
end

local function isFiniteVector3(value: any): boolean
	return typeof(value) == "Vector3"
		and isFiniteNumber(value.X)
		and isFiniteNumber(value.Y)
		and isFiniteNumber(value.Z)
end

local function hasOnlyFields(payload: { [any]: any }, allowed: { [string]: boolean }): boolean
	for field in payload do
		if type(field) ~= "string" or not allowed[field] then
			return false
		end
	end
	return true
end

function PayloadValidator.ValidateActionRequest(value: any): (boolean, string?)
	if type(value) ~= "table" then
		return reject("payload must be a table")
	end
	if value.protocolVersion ~= NetworkConfig.ProtocolVersion then
		return reject("unsupported protocolVersion")
	end
	if type(value.roundId) ~= "number" or value.roundId < 1 or value.roundId % 1 ~= 0 then
		return reject("roundId must be a positive integer")
	end
	if type(value.sequence) ~= "number" or value.sequence < 1 or value.sequence % 1 ~= 0 then
		return reject("sequence must be a positive integer")
	end
	if type(value.action) ~= "string" or not ACTIONS[value.action] then
		return reject("unknown action")
	end
	if type(value.clientTime) ~= "number" then
		return reject("clientTime must be a number")
	end
	if type(value.payload) ~= "table" then
		return reject("action payload must be a table")
	end
	for field in FORBIDDEN_AUTHORITATIVE_FIELDS do
		if value.payload[field] ~= nil then
			return reject(`client cannot submit authoritative field: {field}`)
		end
	end
	if value.action == "Fire" and not isFiniteVector3(value.payload.aimPoint) then
		return reject("Fire requires a finite Vector3 aimPoint")
	end
	if value.action == "Fire" and not hasOnlyFields(value.payload, { aimPoint = true }) then
		return reject("Fire payload contains unknown fields")
	end
	if value.action == "Slide" and not isFiniteVector3(value.payload.direction) then
		return reject("Slide requires a Vector3 direction")
	end
	if value.action == "Slide" and not hasOnlyFields(value.payload, { direction = true }) then
		return reject("Slide payload contains unknown fields")
	end
	if value.action == "EquipWeapon" and value.payload.weaponId ~= "AR" and value.payload.weaponId ~= "Pistol" then
		return reject("EquipWeapon requires a P0 weaponId")
	end
	if value.action == "EquipWeapon" and not hasOnlyFields(value.payload, { weaponId = true }) then
		return reject("EquipWeapon payload contains unknown fields")
	end
	if
		(
			value.action == "AimStart"
			or value.action == "AimStop"
			or value.action == "Reload"
			or value.action == "LeaveCover"
		) and next(value.payload) ~= nil
	then
		return reject(`{value.action} payload must be empty`)
	end
	return true, nil
end

return table.freeze(PayloadValidator)
