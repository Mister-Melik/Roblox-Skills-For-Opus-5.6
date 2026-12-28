--!strict
-- Scalar axes in studs and seconds. No drag. Use Workspace.Gravity negated for Y.
local function at(origin: number, velocity: number, acceleration: number, t: number): number
	return origin + (velocity + 0.5 * acceleration * t) * t
end
local function launch(delta: number, acceleration: number, duration: number): number
	assert(duration > 0 and duration < math.huge)
	return delta / duration - 0.5 * acceleration * duration
end
-- For constant acceleration, deviation from each segment is at most |a| dt^2 / 8.
-- Speed is the initial magnitude. Endpoint speed cannot exceed speed + |a| duration.
local function segments(
	speed: number,
	accel: number,
	duration: number,
	errorStuds: number,
	stepStuds: number,
	budget: number
): number?
	assert(speed >= 0 and speed < math.huge and accel >= 0 and accel < math.huge)
	assert(duration > 0 and duration < math.huge and errorStuds > 0 and errorStuds < math.huge)
	assert(stepStuds > 0 and stepStuds < math.huge and budget >= 1 and budget % 1 == 0)
	local byError = duration * math.sqrt(accel / (8 * errorStuds))
	local byLength = duration * (speed + accel * duration) / stepStuds
	local count = math.max(1, math.ceil(byError), math.ceil(byLength))
	if count > budget then
		return nil
	end
	return count
end
return table.freeze({ at = at, launch = launch, segments = segments })
