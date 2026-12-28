--!strict
-- Single-server transitions. One authoritative owner supplies monotonic seconds and eligible count.
export type Phase = "waiting" | "countdown" | "active" | "finished"
export type Outcome = "aborted" | "elapsed" | "resolved"
local function new(minimum: number, countdown: number, duration: number)
	assert(minimum > 0 and minimum % 1 == 0)
	assert(countdown > 0 and countdown < math.huge and duration > 0 and duration < math.huge)
	local phase: Phase = "waiting"
	local generation = 0
	local deadline: number? = nil
	local previous = -math.huge
	local outcome: Outcome? = nil

	local function snapshot()
		return { phase = phase, generation = generation, deadline = deadline, outcome = outcome }
	end

	local function finish(reason: Outcome)
		phase = "finished"
		deadline = nil
		outcome = reason
	end

	local function step(now: number, eligible: number)
		assert(now >= previous and math.abs(now) < math.huge and eligible >= 0 and eligible % 1 == 0)
		previous = now
		if phase == "waiting" and eligible >= minimum then
			generation += 1
			phase = "countdown"
			deadline = now + countdown
		elseif phase == "countdown" then
			if eligible < minimum then
				phase = "waiting"
				deadline = nil
			elseif deadline and now >= deadline then
				phase = "active"
				deadline = now + duration
			end
		elseif phase == "active" then
			if deadline and now >= deadline then
				finish("elapsed")
			elseif eligible < minimum then
				finish("aborted")
			end
		end
		return snapshot()
	end

	-- Call step with the latest eligible count before resolving an objective.
	local function resolve(expected: number, now: number): boolean
		if phase ~= "active" or generation ~= expected then
			return false
		end
		assert(now >= previous and math.abs(now) < math.huge)
		previous = now
		if deadline and now >= deadline then
			finish("elapsed")
			return false
		end
		finish("resolved")
		return true
	end

	local function reset(expected: number): boolean
		if generation ~= expected or phase ~= "finished" then
			return false
		end
		phase = "waiting"
		outcome = nil
		return true
	end

	return table.freeze({ step = step, resolve = resolve, reset = reset, snapshot = snapshot })
end
return table.freeze({ new = new })
