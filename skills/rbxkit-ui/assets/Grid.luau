--!strict
-- Width is the usable container after safe insets and scrollbar reservation.
local function fit(width: number, padding: number, gap: number, minimum: number, maxCols: number): (number, number)
	assert(
		width >= 0
			and width < math.huge
			and padding >= 0
			and padding < math.huge
			and gap >= 0
			and gap < math.huge
			and minimum >= 1
			and minimum < math.huge
			and maxCols >= 1
			and maxCols % 1 == 0
	)
	minimum = math.ceil(minimum)
	local inner = math.floor(width - 2 * padding)
	if inner < minimum then
		return 0, math.max(inner, 0)
	end
	local n = math.min(maxCols, math.floor((inner + gap) / (minimum + gap)))
	return n, math.floor((inner - gap * (n - 1)) / n)
end
return table.freeze({ fit = fit })
