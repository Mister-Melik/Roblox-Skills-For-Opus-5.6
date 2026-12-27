--!strict
-- Caller supplies one validated candidate per step, distances in studs.
export type State = {
	mode: string,
	target: number?,
	seen: number,
	generation: number,
	retryAt: number,
	failures: number,
	active: number?,
}
local function new(): State
	return { mode = "patrol", target = nil, seen = -math.huge, generation = 0, retryAt = 0, failures = 0, active = nil }
end
local function invalidate(s: State)
	s.generation += 1
	s.retryAt, s.failures = 0, 0
end
local function step(s: State, now: number, id: number?, distance: number, sight: boolean, home: number): string
	local mode, target = "patrol", nil :: number?
	if home > 55 or (s.mode == "return" and home > 2) then
		mode = "return"
	elseif id and distance >= 0 and distance <= (if id == s.target then 36 else 26) then
		if sight then
			s.seen = now
			target = id
			mode = if distance <= 5 then "strike" else "pursue"
		elseif id == s.target and now - s.seen < 1.5 then
			mode, target = "search", id
		end
	end
	if target ~= s.target or mode ~= s.mode then
		invalidate(s)
	end
	s.target, s.mode = target, mode
	return mode
end
-- A stale engine call still occupies a worker. Release only when it returns.
local function start(s: State, now: number): number?
	if s.active ~= nil or now < s.retryAt then
		return nil
	end
	s.active = s.generation
	return s.active
end
local function result(s: State, ticket: number, now: number, success: boolean): boolean
	if ticket ~= s.active then
		return false
	end
	s.active = nil
	if ticket ~= s.generation then
		return false
	end
	s.generation += 1
	s.failures = if success then 0 else math.min(s.failures + 1, 5)
	s.retryAt = now + (if success then 0.35 else 0.25 * 2 ^ (s.failures - 1))
	return success
end
return table.freeze({ new = new, step = step, start = start, result = result, invalidate = invalidate })
