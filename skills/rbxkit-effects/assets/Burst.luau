--!strict
-- Throttle cosmetics only. Adjacent fixed windows can still burst at a boundary.
local function new(cap: number, seconds: number)
	assert(cap >= 0 and cap % 1 == 0 and seconds > 0 and seconds < math.huge)
	local start, remaining = -math.huge, cap
	return function(now: number, requested: number): number
		if not (now >= start and now < math.huge and requested >= 0 and requested % 1 == 0) then
			return 0
		end
		if now - start >= seconds then
			start, remaining = now, cap
		end
		local granted = math.min(requested, remaining)
		remaining -= granted
		return granted
	end
end
return table.freeze({ new = new })
