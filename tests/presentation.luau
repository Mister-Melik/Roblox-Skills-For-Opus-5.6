local Grid = require("../skills/rbxkit-ui/assets/Grid")
local Burst = require("../skills/rbxkit-effects/assets/Burst")
local Pace = require("../skills/rbxkit-economy/assets/Pace")
for w = 0, 2048 do
	local n, size = Grid.fit(w, 12, 8, 92, 6)
	if w < 116 then
		assert(n == 0 and size == math.max(0, w - 24))
	else
		assert(n >= 1 and n <= 6 and size >= 92 and size * n + 8 * (n - 1) + 24 <= w)
		assert(n == 6 or (n + 1) * 92 + n * 8 + 24 > w)
	end
end
local cols, px = Grid.fit(320, 12, 8, 92, 6)
assert(cols == 3 and px == 93)
local grant = Burst.new(40, 0.5)
for _, x in { 12, 12, 12, 4, 0, 0 } do
	assert(grant(0, 12) == x)
end
assert(grant(0.49, 3) == 0 and grant(0.5, 2) == 2 and grant(0.5, 0 / 0) == 0 and grant(0.5, 50) == 38)
local tiers = { { price = 12, boost = 2 }, { price = 24, boost = 0 } }
local rows, stalled = Pace.plan(0, 5, 30, tiers)
assert(
	stalled == nil
		and rows[1].seconds == 90
		and rows[1].remaining == 3
		and rows[2].seconds == 180
		and rows[2].remaining == 0
)
assert(select(2, Pace.plan(0, 0, 30, tiers)) == 1)
assert(Pace.plan(12, 0, 30, tiers)[1].rounds == 0)
assert(not pcall(Pace.plan, 0, -1, 30, tiers))
print("PASS 2049 grid widths, burst budget, progression")
