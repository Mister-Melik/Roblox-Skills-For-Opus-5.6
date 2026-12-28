--!strict
-- One wheel. Compression = rest length minus hit distance after tire radius correction.
-- Compression rate is positive on approach. Inputs in Roblox mass, studs and seconds.
local function new(massShare: number, gravity: number, sag: number, dampingRatio: number, cap: number)
	local function positive(x: number): boolean
		return x > 0 and x < math.huge
	end
	assert(positive(massShare) and positive(gravity) and positive(sag) and positive(cap))
	assert(dampingRatio >= 0 and dampingRatio < math.huge)
	local spring = massShare * gravity / sag
	local damping = 2 * dampingRatio * math.sqrt(spring * massShare)
	assert(positive(spring) and damping < math.huge and cap >= massShare * gravity)
	local function force(compression: number?, rate: number): number
		if compression == nil or compression <= 0 then
			return 0
		end
		assert(positive(compression) and math.abs(rate) < math.huge)
		return math.clamp(spring * compression + damping * rate, 0, cap)
	end
	return table.freeze({ spring = spring, damping = damping, force = force })
end
return table.freeze({ new = new })
