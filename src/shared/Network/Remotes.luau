--!strict
export type RemoteName = "ActionRequest" | "StateSync" | "RoundEvent" | "CoverUpdated" | "ActionFeedback"

local Remotes = {
	ActionRequest = table.freeze({ Name = "ActionRequest", Direction = "ClientToServer" }),
	StateSync = table.freeze({ Name = "StateSync", Direction = "ServerToClient" }),
	RoundEvent = table.freeze({ Name = "RoundEvent", Direction = "ServerToClient" }),
	CoverUpdated = table.freeze({ Name = "CoverUpdated", Direction = "ServerToClient" }),
	ActionFeedback = table.freeze({ Name = "ActionFeedback", Direction = "ServerToClient" }),
}

return table.freeze(Remotes)
