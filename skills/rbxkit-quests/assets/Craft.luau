--!strict
-- Single server transaction. Capacity is total units, with one stack per item ID.
-- Resolve a trusted, unlocked recipe before applying. Persist outcome and operation marker together.
export type Inventory = { [string]: number }
export type Recipe = { cost: Inventory, gain: Inventory }
local function whole(n: number, limit: number): boolean
	return n >= 1 and n <= limit and n % 1 == 0
end
local function check(items: Inventory): boolean
	for key, amount in pairs(items) do
		if #key == 0 or not whole(amount, 1000000) then
			return false
		end
	end
	return true
end
local function make(
	stock: Inventory,
	recipe: Recipe,
	batch: unknown,
	capacity: number,
	stack: number
): (Inventory, string)
	if type(batch) ~= "number" or not whole(batch, 1000) then
		return stock, "batch"
	end
	if not whole(capacity, 1000000) or not whole(stack, 1000000) or not check(stock) then
		return stock, "stock"
	end
	if not next(recipe.cost) or not next(recipe.gain) or not check(recipe.cost) or not check(recipe.gain) then
		return stock, "recipe"
	end
	local result = table.clone(stock)
	for key, amount in pairs(recipe.cost) do
		local left = (stock[key] or 0) - amount * batch
		if left < 0 then
			return stock, "ingredients"
		end
		result[key] = if left == 0 then nil else left
	end
	for key, amount in pairs(recipe.gain) do
		result[key] = (result[key] or 0) + amount * batch
	end
	local total = 0
	for _, amount in pairs(result) do
		total += amount
		if amount > stack or total > capacity then
			return stock, "capacity"
		end
	end
	return result, "ok"
end
return table.freeze({ make = make })
