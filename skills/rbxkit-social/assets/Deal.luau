--!strict
-- In-memory consent only. Opaque quote IDs refer to immutable server-owned snapshots.
type Quotes = { [number]: string }
type Checks = { [number]: boolean }
export type Receipt = { read id: string, read revision: number, read quotes: Quotes }
local function new(id: string, first: number, second: number)
	assert(#id > 0 and first % 1 == 0 and second % 1 == 0 and first ~= second)
	local revision = 0
	local quotes: Quotes = {}
	local accepted: Checks = {}
	local closed = false

	local function valid(user: number, seen: number): boolean
		return not closed and (user == first or user == second) and seen == revision
	end

	local function offer(user: number, seen: number, quote: string?): boolean
		if not valid(user, seen) or quote == "" or quotes[user] == quote then
			return false
		end
		quotes[user] = quote
		revision += 1
		table.clear(accepted)
		return true
	end

	local function consent(user: number, seen: number): boolean
		if not valid(user, seen) or not quotes[first] or not quotes[second] or accepted[user] then
			return false
		end
		accepted[user] = true
		return true
	end

	local function snapshot()
		return { revision = revision, quotes = table.clone(quotes), accepted = table.clone(accepted), closed = closed }
	end

	local function cancel()
		closed = true
	end

	-- Server only, immediately after final checks. Never yield between checks and seal.
	local function seal(seen: number): Receipt?
		if closed or seen ~= revision or not accepted[first] or not accepted[second] then
			return nil
		end
		closed = true
		return table.freeze({ id = id, revision = revision, quotes = table.freeze(table.clone(quotes)) })
	end

	return table.freeze({ offer = offer, consent = consent, snapshot = snapshot, cancel = cancel, seal = seal })
end
return table.freeze({ new = new })
