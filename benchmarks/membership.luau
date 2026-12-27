-- Synthetic operation-count lab. Includes building the membership index on every batch.
local members = {}
for n = 1, 2000 do
	members[n] = n * 3
end
local function linear()
	local total = 0
	for id = 1, 6000 do
		if table.find(members, id) then
			total += 1
		end
	end
	return total
end
local function indexed()
	local index = {}
	for _, id in members do
		index[id] = true
	end
	local total = 0
	for id = 1, 6000 do
		if index[id] then
			total += 1
		end
	end
	return total
end
local function measure(f)
	local start = os.clock()
	assert(f() == 2000)
	return (os.clock() - start) * 1000
end
measure(linear)
measure(indexed)
local a, b = {}, {}
for i = 1, 21 do
	if i % 2 == 0 then
		a[i] = measure(linear)
		b[i] = measure(indexed)
	else
		b[i] = measure(indexed)
		a[i] = measure(linear)
	end
end
table.sort(a)
table.sort(b)
print(string.format("21 batches, ms, linear p50 %.4f p95 %.4f | indexed p50 %.4f p95 %.4f", a[11], a[20], b[11], b[20]))
