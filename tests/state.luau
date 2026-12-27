local Inv = require("../skills/rbxkit-data/assets/Inventory")
local Lifetime = require("../skills/rbxkit-luau/assets/Lifetime")
local p = table.freeze({ version = 1, coins = 18, last = 0, items = table.freeze({ tonic = 7 }), flag = "keep" })
local function pot(seq, amount)
	return { seq = seq, item = "tonic", amount = amount }
end
for _, req in
	{
		true,
		{},
		pot(0, 1),
		pot(1, 0 / 0),
		pot(1, math.huge),
		pot(1, 1.1),
		pot(1, 4),
		pot(2 ^ 53, 1),
		{ seq = 1, item = "tonic", amount = 1, price = 0 },
		setmetatable(pot(1, 1), {}),
	}
do
	local out, status = Inv.buy(p, req)
	assert(out == p and status == "invalid")
end
local nextP, ok = Inv.buy(p, pot(1, 3))
assert(ok == "ok" and nextP.items.tonic == 10 and nextP.coins == 0 and nextP.flag == "keep")
assert(nextP.items ~= p.items and p.coins == 18 and p.last == 0)
assert(select(2, Inv.buy(nextP, pot(1, 3))) == "duplicate")
assert(select(2, Inv.buy(nextP, pot(2, 1))) == "capacity")
assert(select(2, Inv.buy(nextP, { seq = 2, item = "beacon", amount = 1 })) == "funds")
assert(select(2, Inv.buy(p, pot(2, 1))) == "gap")
assert(select(2, Inv.buy({ version = 2 }, pot(1, 1))) == "schema")
-- Simulate a conflicting writer winning before UpdateAsync re-enters.
local winner = Inv.buy(p, { seq = 1, item = "beacon", amount = 1 })
local fresh, code = Inv.buy(winner, pot(1, 3))
assert(fresh == winner and code == "duplicate" and fresh.items.tonic == 7)
local scope = Lifetime.new()
local trace = ""
local function mark()
	trace ..= "A"
end
scope.add(mark)
scope.add(function()
	trace ..= "B"
	error("fixture")
end)
local old = scope.ticket()
scope.advance()
local current = scope.ticket()
assert(current() and not old())
assert(#scope.close() == 1 and trace == "BA" and not current())
assert(#scope.close() == 0)
scope.add(mark)
assert(trace == "BAA")
print("PASS inventory, retry, lifecycle")
