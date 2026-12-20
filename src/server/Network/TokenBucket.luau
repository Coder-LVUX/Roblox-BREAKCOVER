--!strict

export type Clock = () -> number
export type Bucket = {
	Consume: (self: Bucket, amount: number?) -> boolean,
	Reset: (self: Bucket) -> (),
}

local TokenBucket = {}
TokenBucket.__index = TokenBucket

function TokenBucket.new(capacity: number, refillPerSecond: number, clock: Clock?): Bucket
	assert(capacity > 0, "capacity must be positive")
	assert(refillPerSecond > 0, "refillPerSecond must be positive")

	local now = (clock or os.clock)()
	local self = {
		capacity = capacity,
		refillPerSecond = refillPerSecond,
		tokens = capacity,
		lastRefillAt = now,
		clock = clock or os.clock,
	}
	return setmetatable(self, TokenBucket) :: any
end

function TokenBucket.Consume(self: any, amount: number?): boolean
	local requested = amount or 1
	assert(requested > 0, "amount must be positive")

	local now = self.clock()
	local elapsed = math.max(0, now - self.lastRefillAt)
	self.tokens = math.min(self.capacity, self.tokens + elapsed * self.refillPerSecond)
	self.lastRefillAt = now

	if self.tokens < requested then
		return false
	end
	self.tokens -= requested
	return true
end

function TokenBucket.Reset(self: any)
	self.tokens = self.capacity
	self.lastRefillAt = self.clock()
end

return table.freeze(TokenBucket)
