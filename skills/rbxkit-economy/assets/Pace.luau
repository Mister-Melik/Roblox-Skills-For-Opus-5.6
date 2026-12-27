--!strict
export type Tier = { price: number, boost: number }
export type Row = { rounds: number, seconds: number, remaining: number }
local function valid(n: number): boolean
	return n >= 0 and n <= 1000000 and n % 1 == 0
end
local function plan(coins: number, income: number, seconds: number, tiers: { Tier }): ({ Row }, number?)
	assert(valid(coins) and valid(income) and valid(seconds) and seconds > 0 and #tiers <= 1000)
	local rows: { Row } = {}
	local elapsed = 0
	for i, tier in ipairs(tiers) do
		assert(valid(tier.price) and valid(tier.boost))
		local short = math.max(0, tier.price - coins)
		if income == 0 and short > 0 then
			return rows, i
		end
		local rounds = if short == 0 then 0 else math.ceil(short / income)
		coins += rounds * income - tier.price
		income += tier.boost
		elapsed += rounds * seconds
		table.insert(rows, { rounds = rounds, seconds = elapsed, remaining = coins })
	end
	return rows, nil
end
return table.freeze({ plan = plan })
