--!strict
-- One state per player per combat session. All times are trusted server seconds.
export type State = { last: number, ready: number, tokens: number, at: number }
local function new(now: number): State
	assert(math.abs(now) < math.huge)
	return { last = 0, ready = now, tokens = 4, at = now }
end

local function begin(state: State, now: number, seq: unknown, canAct: boolean): string
	if not (now >= state.at and now < math.huge) then
		return "invalid"
	end
	local elapsed = now - state.at
	state.at = now
	state.tokens = math.min(4, state.tokens + elapsed * 5)
	if state.tokens < 1 - 1e-9 then
		return "rate"
	end
	state.tokens = math.max(0, state.tokens - 1)
	if type(seq) ~= "number" or not (seq >= 1 and seq <= 2147483647 and seq % 1 == 0) then
		return "invalid"
	end
	if seq <= state.last then
		return "replay"
	end
	if seq - state.last > 64 then
		return "resync"
	end
	-- Consume a well-formed request even on a miss or cooldown denial.
	state.last = seq
	if not canAct then
		return "state"
	end
	if now < state.ready then
		return "cooldown"
	end
	state.ready = now + 0.45
	return "swing"
end

local function damage(distance: number, facing: number, visibleEnemy: boolean): number
	if visibleEnemy and distance >= 0 and distance <= 8 and facing >= 0.5 and facing <= 1 then
		return 15
	end
	return 0
end
return table.freeze({ new = new, begin = begin, damage = damage })
