--!strict
local Gate = require("../skills/rbxkit-network/assets/Gate")
local Queue = require("../skills/rbxkit-luau/assets/Queue")
local Grid = require("../skills/rbxkit-ui/assets/Grid")

local Strike = require("../skills/rbxkit-combat/assets/Strike")
local Yields = require("../skills/rbxkit-economy/assets/Yields")
local combat = Strike.new(0)
for i = 1, 4 do
	assert(Strike.begin(combat, 0, i, false) == "state")
end
for i = 1, 300 do
	assert(Strike.begin(combat, i / 5, i + 4, false) == "state")
end
assert(Strike.begin(combat, 0 / 0, 310, true) == "invalid")
local sparse = { [1] = { 100, 1 }, [3] = { 100, 1 }, [4] = { 100, 1 } }
assert(not pcall(Yields.measure, 100, 0, 2, sparse))
assert(not pcall(Yields.measure, 100, 0, 2, { { [1] = 100, [3] = 1 } }))
local Lifetime = require("../skills/rbxkit-luau/assets/Lifetime")
local done = false
local scope = Lifetime.new()
scope.add(function()
	done = true
end)
scope.add(function()
	error(setmetatable({}, {
		__tostring = function(): string
			error("cannot print")
		end,
	}))
end)
assert(#scope.close() == 1 and done)

local gate = Gate.new(0)
for i = 1, 8 do
	assert(Gate.accept(gate, 0, i, 0))
end
for i = 1, 600 do
	assert(not Gate.accept(gate, i / 10 - 0.001, i + 8, 0))
	assert(Gate.accept(gate, i / 10, i + 8, 0))
	assert(gate.tokens >= 0)
end
assert(not Gate.accept(gate, 61, gate.last + 65, 0))
assert(Gate.accept(gate, 61, gate.last + 1, 0))

local calls = 0
local queue = Queue.new(1, function(v: string)
	calls += 1
	return #v > 0
end)
assert(not queue.push(nil :: any))
assert(queue.push("x") and not queue.push("y"))
queue.close()
assert(queue.pop() == "x" and not queue.push("z") and calls == 1)

for width = 0, 1000 do
	for _, gap in { 0, 1, 2.5, 10 } do
		local n, cell = Grid.fit(width, 0, gap, 100.5, 10)
		assert(n == 0 or (cell >= 100.5 and n * cell + (n - 1) * gap <= width))
	end
end
assert(not pcall(Grid.fit, 202, 0, math.huge, 100.5, 10))
print("Boundary regressions passed: precise cadence, queue rejection and fractional grid sizes")
