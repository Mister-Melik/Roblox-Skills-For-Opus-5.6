local Strike = require("../skills/rbxkit-combat/assets/Strike")
local Brain = require("../skills/rbxkit-npc/assets/Brain")
local Maze = require("../skills/rbxkit-world/assets/Maze")
local s = Strike.new(0)
assert(Strike.begin(s, 0, 1, true) == "swing")
assert(Strike.begin(s, 0, 1, true) == "replay")
assert(Strike.begin(s, 0, 2, true) == "cooldown")
assert(Strike.begin(s, 0, 0 / 0, true) == "invalid")
assert(Strike.begin(s, 0, 3, true) == "rate")
assert(Strike.begin(s, 0.45, 3, true) == "swing")
assert(Strike.begin(s, 0.46, 4, false) == "state")
assert(Strike.begin(s, 2, 999, true) == "resync")
assert(Strike.begin(s, 2, math.huge, true) == "invalid")
assert(Strike.damage(8, 0.5, true) == 15)
assert(Strike.damage(8.01, 1, true) == 0 and Strike.damage(1, 1, false) == 0 and Strike.damage(1, 0 / 0, true) == 0)
local b = Brain.new()
assert(Brain.step(b, 0, 10, 25, true, 0) == "pursue")
local ticket = assert(Brain.start(b, 0))
assert(Brain.start(b, 0) == nil)
assert(Brain.step(b, 0.2, 10, 34, true, 10) == "pursue" and ticket == b.generation)
assert(Brain.step(b, 0.3, 10, 2, false, 10) == "search")
assert(Brain.start(b, 0.3) == nil)
assert(not Brain.result(b, ticket + 1, 0.3, true) and b.active == ticket)
assert(not Brain.result(b, ticket, 0.4, true))
assert(b.active == nil and b.retryAt == 0)
assert(Brain.step(b, 2, 10, 2, false, 10) == "patrol")
assert(Brain.step(b, 3, 10, 5, true, 20) == "strike")
assert(Brain.step(b, 4, 10, 5, true, 56) == "return")
assert(Brain.step(b, 5, 10, 5, true, 8) == "return")
assert(Brain.step(b, 6, nil, 0, false, 1) == "patrol")
local now = 6
for i = 1, 9 do
	local request = assert(Brain.start(b, now))
	assert(not Brain.result(b, request, now, false))
	assert(not Brain.result(b, request, now, true))
	now += math.min(4, 0.25 * 2 ^ (i - 1))
	assert(b.retryAt == now and Brain.start(b, now - 0.001) == nil)
end
Brain.invalidate(b)
assert(Brain.result(b, assert(Brain.start(b, now)), now, true) and b.failures == 0)
local function check(w, h, seed)
	local grid = Maze.generate(w, h, seed)
	local again = Maze.generate(w, h, seed)
	local reached = { [1] = true }
	local queue = { 1 }
	local i, edges = 1, 0
	while i <= #queue do
		local a = queue[i]
		i += 1
		assert(table.concat(grid[a], ",") == table.concat(again[a], ","))
		for _, v in grid[a] do
			edges += 1
			assert(table.find(grid[v], a))
			assert(math.abs(a - v) == w or (math.abs(a - v) == 1 and (a - 1) // w == (v - 1) // w))
			if not reached[v] then
				reached[v] = true
				table.insert(queue, v)
			end
		end
	end
	assert(#grid == w * h and #queue == #grid and edges == 2 * (#grid - 1))
end
check(1, 1, 1)
check(64, 64, 2147483646)
for seed = 1, 200 do
	check(1 + seed % 17, 1 + seed % 11, seed)
end
assert(not pcall(Maze.generate, 1, 4097, 3))
assert(not pcall(Maze.generate, 10, 10, 0))
print("PASS combat, NPC, 202 deterministic graph fixtures")
