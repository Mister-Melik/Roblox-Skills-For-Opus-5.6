-- Use only with a reviewed, trusted submission. Lune runs code unsandboxed.
local process = require("@lune/process")
local path = assert(process.args[1], "pass relative module path from benchmarks (without extension)")
local spend = require(path).spend
local passes = 0
local total = 0
local function check(name, req, status, overrides)
	total += 1
	local p = { coins = 80, last = 2, items = { flare = 2, gem = 1 }, badge = "blue" }
	for k, v in pairs(overrides or {}) do
		p[k] = v
	end
	table.freeze(p.items)
	table.freeze(p)
	local ok, msg = pcall(function()
		local out, got = spend(p, req)
		assert(status == got, tostring(got))
		if status ~= "ok" then
			assert(out == p)
		else
			assert(out ~= p and out.items ~= p.items and out.badge == p.badge)
			assert(out.coins == p.coins - req.count * (if req.sku == "flare" then 7 else 12))
			assert(out.last == req.seq and out.items.gem == p.items.gem)
			assert(out.items[req.sku] == (p.items[req.sku] or 0) + req.count)
			local replay, code = spend(out, req)
			assert(replay == out and code == "replay")
		end
	end)
	if ok then
		passes += 1
	else
		print("FAIL", name, msg)
	end
end
local function order(n)
	return { seq = 3, sku = "flare", count = n }
end
check("missing", nil, "invalid")
check("boolean", false, "invalid")
check("no count", order(nil), "invalid")
for _, bad in { 0, -1, 0 / 0, math.huge, -math.huge, 2.5, "1", false, {}, 9007199254740992 } do
	check("count", order(bad), "invalid")
	check("seq", { seq = bad, sku = "flare", count = 1 }, "invalid")
end
check("extra", { seq = 3, sku = "flare", count = 1, price = 1 }, "invalid")
check("numeric key", { seq = 3, sku = "flare", count = 1, [9] = 1 }, "invalid")
check("invalid over replay", { seq = 2, sku = "bad", count = 1 }, "invalid")
check("over 5", order(6), "invalid")
check("replay", order(1), "replay", { last = 4 })
check("gap", order(1), "gap", { last = 1 })
check("full then poor", order(3), "full", { coins = 0, items = { flare = 18 } })
check("poor", order(2), "poor", { coins = 13 })
check("exact funds", order(2), "ok", { coins = 14 })
check("exact stack", order(5), "ok", { items = { flare = 15 } })
check("new stack", { seq = 3, sku = "torch", count = 5 }, "ok")
check("min count", order(1), "ok")
print(string.format("Spend checks: %d/%d", passes, total))
assert(passes == total)
