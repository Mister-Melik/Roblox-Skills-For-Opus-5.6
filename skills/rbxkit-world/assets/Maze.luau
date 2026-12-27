--!strict
-- Deterministic layout v1. No global RNG. Not suitable for hidden rewards.
local function generate(width: number, height: number, seed: number): { { number } }
	assert(width >= 1 and width % 1 == 0 and height >= 1 and height % 1 == 0 and width * height <= 4096)
	assert(seed >= 1 and seed < 2147483647 and seed % 1 == 0)
	local cells: { { number } } = {}
	for i = 1, width * height do
		cells[i] = {}
	end
	local seen: { [number]: boolean } = { [1] = true }
	local stack = { 1 }
	while #stack > 0 do
		local at = stack[#stack]
		local options: { number } = {}
		local function offer(n: number)
			if cells[n] and not seen[n] then
				table.insert(options, n)
			end
		end
		if (at - 1) % width > 0 then
			offer(at - 1)
		end
		if at % width > 0 then
			offer(at + 1)
		end
		offer(at - width)
		offer(at + width)
		if #options == 0 then
			table.remove(stack)
		else
			seed = seed * 48271 % 2147483647
			local nextCell = options[1 + seed % #options]
			table.insert(cells[at], nextCell)
			table.insert(cells[nextCell], at)
			seen[nextCell] = true
			table.insert(stack, nextCell)
		end
	end
	return cells
end
return table.freeze({ generate = generate })
