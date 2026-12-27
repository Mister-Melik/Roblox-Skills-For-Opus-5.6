local Shop = require("../skills/rbxkit-data/assets/ShopStore")
local Inventory = require("../skills/rbxkit-data/assets/Inventory")
local old = table.freeze({ version = 0, balance = 36, items = table.freeze({ tonic = 1 }), badge = "original" })
local updated = assert(Shop.decode(old))
assert(updated.version == 1 and updated.last == 0 and updated.coins == 36 and updated.balance == nil)
assert(updated.items ~= old.items and updated.badge == "original" and old.version == 0)
local again = assert(Shop.decode(updated))
assert(again.coins == 36 and again.last == 0 and again.items.tonic == 1)
assert(Shop.decode(nil).coins == 0)
for _, bad in
	{
		false,
		"bad",
		{ version = 2 },
		{ version = 0, balance = 5, coins = 1, items = {} },
		{ version = 1, coins = 0 / 0, last = 0, items = {} },
		{ version = 1, coins = 5, last = 1, items = { tonic = 11 } },
		{ version = 1, coins = 5, last = 1, items = { mystery = 1 } },
	}
do
	assert(Shop.decode(bad) == nil)
end
local stored = old
local writes = 0
local mode = "failed read"
local info = {
	GetUserIds = function()
		return table.freeze({ 66 })
	end,
	GetMetadata = function()
		return { source = "fixture" }
	end,
}
local function update(key, transform)
	assert(key == "player/42")
	if mode == "failed read" then
		error("read unavailable")
	end
	local result, ids, meta = transform(stored, info)
	if mode == "race" then
		stored = assert(Inventory.buy(Shop.decode(stored), { seq = 1, item = "tonic", amount = 1 }))
		result, ids, meta = transform(stored, info)
	end
	if result == nil then
		return nil
	end
	assert(ids[1] == 66 and ids[2] == 42 and meta.source == "fixture")
	stored = result
	writes += 1
	if mode == "lost ack" then
		error("timeout after commit")
	end
	return stored
end
local function run(seq)
	return Shop.purchase(update, Inventory.buy, 42, { seq = seq, item = "beacon", amount = 1 })
end
assert(select(2, run(1)) == "unknown" and writes == 0 and stored == old)
mode = "race"
assert(select(2, run(1)) == "resync" and writes == 0 and stored.items.tonic == 2 and stored.items.beacon == nil)
stored = old
mode = "lost ack"
assert(select(2, run(1)) == "unknown" and writes == 1 and stored.coins == 18)
mode = "normal"
assert(select(2, run(1)) == "resync" and writes == 1 and stored.items.beacon == 1)
local final, code = run(2)
assert(code == "committed" and writes == 2 and final.coins == 0 and final.items.beacon == 2)
stored = { version = 3 }
assert(select(2, run(3)) == "resync" and writes == 2 and stored.version == 3)
print("PASS migration, metadata, failed read, callback re-entry, lost acknowledgement")
