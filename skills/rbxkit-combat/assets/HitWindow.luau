--!strict
-- One cast per object. Seconds are measured on the server, using one clock throughout.
-- A victim token identifies a character life, not a limb, username or shared team.
local function new(opens: number, closes: number, cap: number)
	assert(opens > -math.huge and closes < math.huge and opens < closes)
	assert(cap >= 1 and cap <= 1024 and cap % 1 == 0)
	local remaining = cap
	local seen: { [string]: boolean } = {}
	local latest = -math.huge
	local function cancel()
		remaining = 0
		table.clear(seen)
	end
	local function claim(now: number, life: string): boolean
		if not (now >= latest and now < math.huge) then
			return false
		end
		latest = now
		if now >= closes then
			cancel()
			return false
		end
		if now < opens or remaining == 0 or #life == 0 or seen[life] then
			return false
		end
		seen[life] = true
		remaining -= 1
		return true
	end
	return table.freeze({ claim = claim, cancel = cancel })
end
return table.freeze({ new = new })
