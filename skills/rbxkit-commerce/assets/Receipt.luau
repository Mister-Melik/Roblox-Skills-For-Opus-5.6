--!strict
-- Pure single-wallet transform, only for trusted server receipt callbacks.
-- The host must durably commit wallet + purchase IDs in one key before acknowledgement.
export type Wallet = {
	userId: number,
	coins: number,
	products: { [string]: number },
}
export type Receipt = { PlayerId: number, ProductId: number, PurchaseId: string }
local MAX = 9007199254740991
local function positive(n: number): boolean
	return n > 0 and n <= MAX and n % 1 == 0
end
local function apply(
	wallet: Wallet,
	receipt: Receipt,
	catalog: { [number]: number },
	capacity: number
): (Wallet, string)
	local user, product, id = receipt.PlayerId, receipt.ProductId, receipt.PurchaseId
	if not positive(user) or user ~= wallet.userId or not positive(product) or #id == 0 then
		return wallet, "invalid"
	end
	local recorded = wallet.products[id]
	if recorded ~= nil then
		return wallet, if recorded == product then "recorded" else "conflict"
	end
	local amount = catalog[product]
	if amount == nil then
		return wallet, "unknown"
	end
	if not positive(amount) or not (wallet.coins >= 0 and wallet.coins % 1 == 0 and wallet.coins <= MAX - amount) then
		return wallet, "balance"
	end
	assert(positive(capacity))
	local count = 0
	for _ in pairs(wallet.products) do
		count += 1
		if count >= capacity then
			return wallet, "capacity"
		end
	end
	local candidate = table.clone(wallet)
	candidate.products = table.clone(wallet.products)
	candidate.products[id] = product
	candidate.coins += amount
	return candidate, "candidate"
end
return table.freeze({ apply = apply })
