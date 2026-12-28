--!strict
-- Time to first affordable purchase, in rounds. Every run must have the same observation horizon.
-- A run still short at the end contributes to the denominator of every percentile.
export type Result = { players: number, stalled: number, p50: number?, p90: number? }
local function valid(n: number): boolean
	return n >= 0 and n <= 1000000000 and n % 1 == 0
end
local function dense<T>(rows: { T }, n: number)
	local count = 0
	for i in rows do
		assert(i >= 1 and i <= n and i % 1 == 0, "unexpected index")
		count += 1
	end
	assert(count == n, "sparse input")
end

local function measure(price: number, initial: number, horizon: number, runs: { { number } }): Result
	assert(valid(price) and valid(initial) and valid(horizon) and horizon * #runs <= 10000000 and #runs > 0)
	dense(runs, #runs)
	local arrivals: { number } = {}
	for _, row in ipairs(runs) do
		dense(row, horizon)
		local balance = initial
		local first: number? = if balance >= price then 0 else nil
		for i = 1, horizon do
			local delta = row[i]
			assert(valid(math.abs(delta)))
			if first == nil then
				balance += delta
				assert(balance >= 0, "infeasible spend before target")
				if balance >= price then
					first = i
				end
			end
		end
		if first ~= nil then
			table.insert(arrivals, first)
		end
	end
	table.sort(arrivals)
	return {
		players = #runs,
		stalled = #runs - #arrivals,
		p50 = arrivals[math.ceil(#runs * 0.5)],
		p90 = arrivals[math.ceil(#runs * 0.9)],
	}
end
return table.freeze({ measure = measure })
