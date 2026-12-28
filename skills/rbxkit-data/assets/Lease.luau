--!strict
-- Put this header inside the same server-owned record as the saved state.
-- Evaluate against the latest validated record INSIDE each atomic transform.
export type Header = { owner: string, epoch: number, revision: number, expires: number }
local MAX = 9007199254740991
local function whole(n: number): boolean
	return n >= 0 and n <= MAX and n % 1 == 0
end
local function empty(): Header
	return { owner = "", epoch = 0, revision = 0, expires = 0 }
end
local function valid(h: Header): boolean
	return whole(h.epoch)
		and whole(h.revision)
		and whole(h.expires)
		and ((h.owner == "" and h.expires == 0) or (#h.owner > 0 and h.epoch > 0 and h.expires > 0))
end
local function deadline(now: number, ttl: number): number
	assert(whole(now) and whole(ttl) and ttl > 0 and now + ttl <= MAX)
	return now + ttl
end
local function acquire(current: Header, nonce: string, now: number, ttl: number): Header?
	local expires = deadline(now, ttl)
	if not valid(current) or current.expires > now or current.epoch == MAX or nonce == "" then
		return nil
	end
	return { owner = nonce, epoch = current.epoch + 1, revision = 0, expires = expires }
end
-- Commit exactly the snapshot prepared for this revision. On release retain epoch and revision.
local function commit(current: Header, expected: Header, now: number, ttl: number, release: boolean): Header?
	local expires = deadline(now, ttl)
	if
		not valid(current)
		or current.owner == ""
		or current.expires <= now
		or current.revision == MAX
		or current.owner ~= expected.owner
		or current.epoch ~= expected.epoch
		or current.revision ~= expected.revision
	then
		return nil
	end
	return {
		owner = if release then "" else current.owner,
		epoch = current.epoch,
		revision = current.revision + 1,
		expires = if release then 0 else math.max(current.expires, expires),
	}
end
return table.freeze({ empty = empty, acquire = acquire, commit = commit })
