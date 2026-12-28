--!strict
-- One client, one lifecycle. Tracks local anticipation separately from the final hit.
-- Call once per incoming event, never once per particle. No damage or reward logic.
export type Event = "predict" | "accept" | "deny"
export type Change = "preview" | "confirm" | "play" | "cancel" | "ignore" | "full"
type Entry = { at: number, pending: boolean }

local function new(limit: number, lifetime: number)
	assert(limit >= 1 and limit % 1 == 0 and lifetime > 0 and lifetime < math.huge)
	local entries: { [string]: Entry } = {}
	local size = 0
	local previous = -math.huge
	local function sweep(now: number): { string }
		assert(math.abs(now) < math.huge and now >= previous, "local monotonic seconds required")
		previous = now
		local expired: { string } = {}
		for id, item in entries do
			if now - item.at >= lifetime then
				if item.pending then
					table.insert(expired, id)
				end
				entries[id] = nil
				size -= 1
			end
		end
		return expired
	end
	local function push(now: number, id: string, event: Event): (Change, { string })
		assert(#id > 0 and (event == "predict" or event == "accept" or event == "deny"))
		local expired = sweep(now)
		local item = entries[id]
		if item then
			if not item.pending or event == "predict" then
				return "ignore", expired
			end
			item.pending = false
			item.at = now
			if event == "deny" then
				return "cancel", expired
			end
			return "confirm", expired
		end
		if size >= limit then
			return "full", expired
		end
		entries[id] = { at = now, pending = event == "predict" }
		size += 1
		if event == "predict" then
			return "preview", expired
		end
		if event == "accept" then
			return "play", expired
		end
		return "ignore", expired
	end
	return table.freeze({ push = push, sweep = sweep })
end
return table.freeze({ new = new })
