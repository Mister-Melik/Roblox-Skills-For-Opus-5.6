--!strict
-- Perspective fit with the optical axis aimed at a chosen pivot.
-- Points relative to pivot in studs. +x right, +y up, +z away from lens.
-- Bounds are fractions of the full viewport, measured right and down.
export type Point = { x: number, y: number, z: number }
export type Bounds = { left: number, top: number, right: number, bottom: number }

local function finite(x: number): boolean
	return math.abs(x) < math.huge
end

local function fit(points: { Point }, verticalDegrees: number, aspect: number, safe: Bounds, near: number): number
	assert(#points > 0 and verticalDegrees > 0 and verticalDegrees < 180)
	assert(near > 0 and finite(near) and aspect > 0 and finite(aspect))
	assert(0 <= safe.left and safe.left < 0.5 and safe.right > 0.5 and safe.right <= 1)
	assert(0 <= safe.top and safe.top < 0.5 and safe.bottom > 0.5 and safe.bottom <= 1)
	local v = math.tan(math.rad(verticalDegrees) / 2)
	local h = v * aspect
	local distance = 0
	for _, p in points do
		assert(finite(p.x) and finite(p.y) and finite(p.z))
		local halfWidth = if p.x < 0 then 0.5 - safe.left else safe.right - 0.5
		local halfHeight = if p.y < 0 then safe.bottom - 0.5 else 0.5 - safe.top
		distance = math.max(
			distance,
			math.max(near, math.abs(p.x) / (2 * h * halfWidth), math.abs(p.y) / (2 * v * halfHeight)) - p.z
		)
	end
	assert(finite(distance))
	return distance
end

-- Distance limit already includes wall clearance. Never interpolate through a wall.
local function follow(current: number, goal: number, limit: number, dt: number, halfLife: number): number
	assert(current >= 0 and finite(current) and goal >= 0 and finite(goal))
	assert(limit >= 0 and finite(limit) and dt >= 0 and finite(dt) and halfLife > 0 and finite(halfLife))
	return math.min(limit, current + (math.min(limit, goal) - current) * (1 - 2 ^ (-dt / halfLife)))
end

-- Preserve stick direction across the dead zone. Returns normalized input, not degrees.
local function stick(x: number, y: number, dead: number, exponent: number): (number, number)
	assert(math.abs(x) <= 1 and math.abs(y) <= 1 and dead >= 0 and dead < 1 and exponent > 0 and finite(exponent))
	local r = math.sqrt(x * x + y * y)
	if r <= dead then
		return 0, 0
	end
	local magnitude = ((math.min(1, r) - dead) / (1 - dead)) ^ exponent
	return x * magnitude / r, y * magnitude / r
end
return table.freeze({ fit = fit, follow = follow, stick = stick })
