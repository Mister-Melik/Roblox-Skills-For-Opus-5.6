--!strict
-- Reliable, ordered action stream. Create a new gate per connection, reset on leave.
export type Gate = { tokens: number, at: number, last: number }
local function new(now: number): Gate
	assert(math.abs(now) < math.huge)
	return { tokens = 8, at = now, last = 0 }
end
local function accept(g: Gate, now: number, ...: unknown): boolean
	if not (now >= g.at and now < math.huge) then
		return false
	end
	g.tokens = math.min(8, g.tokens + (now - g.at) * 10)
	g.at = now
	-- Allow clock roundoff at exact refill boundaries. Use session-relative seconds.
	if g.tokens < 1 - 1e-9 then
		return false
	end
	g.tokens = math.max(0, g.tokens - 1)
	if select("#", ...) ~= 2 then
		return false
	end
	local seq, index = ...
	if type(seq) ~= "number" or not (seq > g.last and seq - g.last <= 64 and seq <= 2147483647 and seq % 1 == 0) then
		return false
	end
	if type(index) ~= "number" or not (index >= 0 and index <= 64 and index % 1 == 0) then
		return false
	end
	g.last = seq
	return true
end
return table.freeze({ new = new, accept = accept })
