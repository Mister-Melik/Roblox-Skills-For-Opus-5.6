--!strict

export type Profile = {
	coins: number,
	last: number,
	items: { [string]: number },
}

export type Status = "invalid" | "replay" | "gap" | "full" | "poor" | "ok"

local MAX_SAFE_INTEGER = 9007199254740991

local function validInteger(value: number, limit: number): boolean
	return value >= 1 and value <= limit and value % 1 == 0
end

local function spend(profile: Profile, request: unknown): (Profile, Status)
	if type(request) ~= "table" or getmetatable(request) ~= nil then
		return profile, "invalid"
	end

	local fields = request :: { [any]: unknown }
	for key in pairs(fields) do
		if key ~= "seq" and key ~= "sku" and key ~= "count" then
			return profile, "invalid"
		end
	end

	local seq, sku, count = fields.seq, fields.sku, fields.count
	if type(seq) ~= "number" or not validInteger(seq, MAX_SAFE_INTEGER)
		or type(sku) ~= "string" or (sku ~= "flare" and sku ~= "torch")
		or type(count) ~= "number" or not validInteger(count, 5)
	then
		return profile, "invalid"
	end

	if seq <= profile.last then
		return profile, "replay"
	end
	if seq > profile.last + 1 then
		return profile, "gap"
	end

	local stock = (profile.items[sku] or 0) + count
	if stock > 20 then
		return profile, "full"
	end
	local cost = count * (if sku == "flare" then 7 else 12)
	if cost > profile.coins then
		return profile, "poor"
	end

	local updated = table.clone(profile)
	updated.items = table.clone(profile.items)
	updated.items[sku] = stock
	updated.coins -= cost
	updated.last = seq
	return updated, "ok"
end

return table.freeze({ spend = spend })
