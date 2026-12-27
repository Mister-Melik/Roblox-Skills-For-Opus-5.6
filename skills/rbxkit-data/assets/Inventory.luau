--!strict
-- Pure example. One server-serialized stream per profile, one outstanding intent.
export type Profile = { version: number, coins: number, items: { [string]: number }, last: number }
local prices: { [string]: number } = { tonic = 6, beacon = 18 }
table.freeze(prices)
local allowed: { [string]: boolean } = { seq = true, item = true, amount = true }
local MAX = 9007199254740991

local function integer(n: any, limit: number): boolean
	return type(n) == "number" and n >= 1 and n <= limit and n % 1 == 0
end

local function buy(p: Profile, request: any): (Profile, string)
	if p.version ~= 1 then
		return p, "schema"
	end
	if type(request) ~= "table" or getmetatable(request) ~= nil then
		return p, "invalid"
	end
	for key in pairs(request) do
		if type(key) ~= "string" or not allowed[key] then
			return p, "invalid"
		end
	end
	local seq, item, amount = request.seq, request.item, request.amount
	if not integer(seq, MAX) or not integer(amount, 3) or type(item) ~= "string" or #item > 24 or not prices[item] then
		return p, "invalid"
	end
	if seq <= p.last then
		return p, "duplicate"
	end
	if seq ~= p.last + 1 then
		return p, "gap"
	end
	local cost = prices[item] * amount
	local stock = (p.items[item] or 0) + amount
	if stock > 10 then
		return p, "capacity"
	end
	if cost > p.coins then
		return p, "funds"
	end
	local nextProfile = table.clone(p)
	nextProfile.items = table.clone(p.items)
	nextProfile.items[item] = stock
	nextProfile.coins -= cost
	nextProfile.last = seq
	return nextProfile, "ok"
end

return table.freeze({ buy = buy })
