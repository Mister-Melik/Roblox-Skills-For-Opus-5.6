--!strict
-- Offline domain tests. No experience, store, receipt endpoint or physics solver is used.
local Queue = require("../skills/rbxkit-luau/assets/Queue")
local HitWindow = require("../skills/rbxkit-combat/assets/HitWindow")
local Lease = require("../skills/rbxkit-data/assets/Lease")
local Yields = require("../skills/rbxkit-economy/assets/Yields")
local Dispatch = require("../skills/rbxkit-npc/assets/Dispatch")
local Gate = require("../skills/rbxkit-network/assets/Gate")
local Snapshot = require("../skills/rbxkit-network/assets/Snapshot")
local Flight = require("../skills/rbxkit-physics/assets/Flight")
local Suspension = require("../skills/rbxkit-physics/assets/Suspension")
local Dialogue = require("../skills/rbxkit-quests/assets/Dialogue")
local Craft = require("../skills/rbxkit-quests/assets/Craft")
local Receipt = require("../skills/rbxkit-commerce/assets/Receipt")
local nan = 0 / 0

do
	local pending: Queue.Queue<string> = Queue.new(2, function(id: string)
		return #id > 0
	end)
	assert(not pending.push(""))
	assert(pending.pop() == nil and pending.push("A") and pending.push("B") and not pending.push("C"))
	assert(pending.pop() == "A" and pending.push("C") and pending.count() == 2)
	pending.close()
	assert(pending.pop() == "B" and pending.pop() == "C" and not pending.push("D") and pending.pop() == nil)
	local toggles: Queue.Queue<boolean> = Queue.new(1, function(_: boolean)
		return true
	end)
	for _ = 1, 100 do
		assert(toggles.push(false) and toggles.pop() == false and toggles.count() == 0)
	end
	assert(not pcall(function()
		Queue.new(0, function(_: number)
			return true
		end)
	end))
end

do
	local swing = HitWindow.new(10, 11, 2)
	assert(not swing.claim(9.9, "a") and swing.claim(10, "a"))
	assert(not swing.claim(10, "a") and not swing.claim(nan, "b"))
	assert(swing.claim(10.8, "b") and not swing.claim(10.9, "c"))
	local timed = HitWindow.new(10, 11, 3)
	assert(not timed.claim(11, "a") and not timed.claim(10.5, "a"))
	local interrupted = HitWindow.new(0, 2, 2)
	interrupted.cancel()
	assert(not interrupted.claim(1, "a"))
end

do
	local first = assert(Lease.acquire(Lease.empty(), "serverA", 10, 5))
	assert(not Lease.acquire(first, "serverB", 14, 4))
	local renewed = assert(Lease.commit(first, first, 13, 5, false))
	assert(renewed.expires == 18 and renewed.revision == 1 and first.revision == 0)
	assert(not Lease.commit(renewed, first, 14, 5, false))
	assert(not Lease.commit(renewed, renewed, 18, 5, true))
	local takeover = assert(Lease.acquire(renewed, "serverB", 18, 5))
	assert(takeover.epoch == first.epoch + 1 and takeover.revision == 0)
	assert(not Lease.commit(takeover, renewed, 18, 5, true))
	local freed = assert(Lease.commit(takeover, takeover, 19, 5, true))
	assert(freed.owner == "" and freed.epoch == takeover.epoch)
	local again = assert(Lease.acquire(freed, "serverB", 19, 5))
	assert(not Lease.commit(again, takeover, 19, 5, false))
	assert(not Lease.acquire(Lease.empty(), "", 1, 3))
	assert(not pcall(function()
		Lease.acquire(Lease.empty(), "test", 1, 0)
	end))
end

do
	local outcome = Yields.measure(8, 2, 3, { { 1, 2, 3 }, { 6, 0, 0 }, { 0, 0, 0 }, { 2, -2, 1 } })
	assert(outcome.p50 == 3 and outcome.p90 == nil and outcome.stalled == 2)
	local covered = Yields.measure(1, 0, 2, { { 0, 1 }, { 1, 0 }, { 1, 1 } })
	assert(covered.p50 == 1 and covered.p90 == 2 and covered.stalled == 0)
	assert(Yields.measure(2, 2, 0, { {} }).p50 == 0)
	assert(not pcall(function()
		Yields.measure(10, 1, 2, { { 1 } })
	end))
	assert(not pcall(function()
		Yields.measure(5, 1, 1, { { -2 } })
	end))
end

do
	local scheduler = Dispatch.new(3, 2)
	assert(scheduler.request("A") and scheduler.request("B") and scheduler.request("C"))
	assert(scheduler.request("A") and not scheduler.request("D"))
	scheduler.cancel("B")
	assert(scheduler.request("D"))
	local a = assert(scheduler.take())
	local c = assert(scheduler.take())
	assert(a.id == "A" and c.id == "C" and not scheduler.take())
	assert(scheduler.request("A") and scheduler.request("E") and scheduler.finish(c))
	local d = assert(scheduler.take())
	assert(d.id == "D" and scheduler.finish(d))
	local e = assert(scheduler.take())
	assert(e.id == "E" and scheduler.finish(e) and not scheduler.take())
	assert(scheduler.finish(a))
	local again = assert(scheduler.take())
	assert(again.id == a.id and not scheduler.finish(a) and scheduler.finish(again))
	assert(not scheduler.take())
	scheduler.request("A")
	scheduler.request("B")
	scheduler.cancel("B")
	scheduler.cancel("A")
	assert(not scheduler.take())
end

do
	local g = Gate.new(0)
	for i = 1, 8 do
		assert(Gate.accept(g, 0, i, 64))
	end
	assert(not Gate.accept(g, 0, 9, 1) and not Gate.accept(g, 0.09, 9, 1))
	assert(Gate.accept(g, 0.1, 9, 0) and not Gate.accept(g, 0.5, 9, 0))
	assert(not Gate.accept(g, 0.4, 10, 1) and not Gate.accept(g, nan, 10, 1))
	assert(not Gate.accept(g, 1, nan, 1) and not Gate.accept(g, 1, 10, 65) and not Gate.accept(g, 1, 10, "a"))
	assert(Gate.accept(g, 1, 10, 1) and g.last == 10)
	local exact = Gate.new(0)
	assert(not Gate.accept(exact, 0, 1, 1, nil) and not Gate.accept(exact, 0, 1))
	assert(not Gate.accept(exact, 0, 65, 1) and not Gate.accept(exact, 0, math.huge, 1))
	assert(not Gate.accept(exact, 0, 1, nan) and not Gate.accept(exact, 0, 1, 2.5))
	assert(exact.tokens == 2 and exact.last == 0 and Gate.accept(exact, 0, 64, 1))
	assert(Snapshot.decide("a", nil, { epoch = "a", revision = 0 }) == "replace")
	assert(Snapshot.decide("a", nil, { epoch = "a", revision = 1, base = 0 }) == "refresh")
	assert(Snapshot.decide("a", 0, { epoch = "a", revision = 1, base = 0 }) == "merge")
	assert(Snapshot.decide("a", 1, { epoch = "a", revision = 3, base = 2 }) == "refresh")
	assert(Snapshot.decide("a", 1, { epoch = "a", revision = 1 }) == "stale")
	assert(Snapshot.decide("a", 1, { epoch = "a", revision = 3, base = 3 }) == "reject")
	assert(Snapshot.decide("a", 1, { epoch = "b", revision = 9 }) == "reject")
end

do
	local function close(a: number, b: number): boolean
		return math.abs(a - b) < 1e-7
	end
	for _, acceleration in { -196.2, 0, 22 } do
		local v = Flight.launch(20, acceleration, 0.75)
		assert(close(Flight.at(-4, v, acceleration, 0.75), 16))
		local steps = assert(Flight.segments(math.abs(v), math.abs(acceleration), 0.75, 0.01, 2, 1000))
		local dt = 0.75 / steps
		for i = 1, steps do
			local a = Flight.at(-4, v, acceleration, (i - 1) * dt)
			local b = Flight.at(-4, v, acceleration, i * dt)
			local m = Flight.at(-4, v, acceleration, (i - 0.5) * dt)
			assert(math.abs(a - b) <= 2 + 1e-10 and math.abs(m - (a + b) / 2) <= 0.01 + 1e-10)
		end
	end
	assert(not Flight.segments(100, 0, 1, 0.5, 1, 99))
	assert(Flight.segments(100, 0, 1, 0.5, 1, 100) == 100)
	assert(not pcall(function()
		Flight.launch(1, 0, 0)
	end))
	local wheel = Suspension.new(100, 10, 0.2, 1, 3000)
	assert(close(wheel.force(0.2, 0), 1000))
	assert(wheel.force(nil, 5) == 0 and wheel.force(0.2, -20) == 0 and wheel.force(1, 10) == 3000)
	assert(not pcall(function()
		Suspension.new(100, 10, 0.2, 1, 999)
	end))
end

do
	local graph = { dock = { accept = "trail", leave = "end" }, trail = { returnHome = "dock" }, ["end"] = {} }
	assert(#Dialogue.audit(graph, "dock") == 0)
	local cursor = { node = "dock", revision = 1 }
	local nextNode = assert(Dialogue.choose(graph, cursor, 1, "accept"))
	assert(nextNode.node == "trail" and nextNode.revision == 2 and cursor.node == "dock")
	assert(not Dialogue.choose(graph, nextNode, 1, "returnHome") and not Dialogue.choose(graph, nextNode, 2, "leave"))
	local tooLong = string.rep("x", 65)
	local bad = { a = { [tooLong] = "b" }, b = {} }
	assert(#Dialogue.audit(bad, "a") == 1 and not Dialogue.choose(bad, { node = "a", revision = 1 }, 1, tooLong))
	assert(not Dialogue.choose(graph, { node = "dock", revision = 2147483647 }, 2147483647, "accept"))
	local issues = Dialogue.audit({ a = { x = "b" }, b = { y = "a", z = "c" }, isolated = {} }, "a")
	assert(table.concat(issues, ",") == "broken b/z -> c,trapped a,trapped b,unreachable isolated")
	local bag: Craft.Inventory = { wood = 4, twig = 2 }
	local recipe = { cost = { wood = 2, twig = 1 }, gain = { torch = 1 } }
	local result, status = Craft.make(bag, recipe, 2, 6, 4)
	assert(status == "ok" and result.torch == 2 and not result.wood and bag.wood == 4 and bag.torch == nil)
	assert(select(2, Craft.make(bag, recipe, 3, 6, 4)) == "ingredients")
	assert(select(2, Craft.make(bag, recipe, 1.1, 6, 4)) == "batch")
	assert(select(2, Craft.make(bag, recipe, nan, 6, 4)) == "batch")
	assert(select(2, Craft.make(bag, recipe, 2, 6, 1)) == "capacity")
	local same, denied = Craft.make(bag, { cost = { wood = 1 }, gain = { twig = 3 } }, 1, 6, 6)
	assert(same == bag and denied == "capacity" and bag.wood == 4)
	assert(select(2, Craft.make(bag, { cost = {}, gain = { twig = 3 } }, 1, 6, 6)) == "recipe")
end

do
	local initial: Receipt.Wallet = { userId = 8, coins = 2, products = {} }
	local catalog: { [number]: number } = { [101] = 10, [102] = 20 }
	local a = { PlayerId = 8, PurchaseId = "A", ProductId = 101 }
	local b = { PlayerId = 8, PurchaseId = "B", ProductId = 102 }
	local proposed, first = Receipt.apply(initial, a, catalog, 2)
	assert(first == "candidate" and proposed.coins == 12 and initial.coins == 2 and initial.products.A == nil)
	-- A second server commits B before the first server's transform retries against it.
	local winner = Receipt.apply(initial, b, catalog, 2)
	local committed = Receipt.apply(winner, a, catalog, 2)
	assert(committed.coins == 32 and committed.products.A == 101 and committed.products.B == 102)
	-- Timeout after commit. The catalog no longer sells A.
	local replay, code = Receipt.apply(committed, a, {}, 2)
	assert(replay == committed and code == "recorded")
	assert(
		select(2, Receipt.apply(committed, { PlayerId = 8, PurchaseId = "A", ProductId = 102 }, catalog, 2))
			== "conflict"
	)
	assert(
		select(2, Receipt.apply(committed, { PlayerId = 8, PurchaseId = "C", ProductId = 101 }, catalog, 2))
			== "capacity"
	)
	assert(
		select(2, Receipt.apply(initial, { PlayerId = 9, PurchaseId = "B", ProductId = 102 }, catalog, 2)) == "invalid"
	)
	assert(select(2, Receipt.apply(initial, b, {}, 2)) == "unknown")
	assert(select(2, Receipt.apply(initial, b, { [102] = math.huge }, 2)) == "balance")
end

print("Systems passed | lifecycle, combat, lease, pace, navigation, networking, physics, quests and receipts")
