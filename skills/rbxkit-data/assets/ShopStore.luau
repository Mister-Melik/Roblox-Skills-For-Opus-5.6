--!strict
-- Single-key example. Bind 'update' to an isolated server DataStore, or a fake in tests.
-- Do not use alongside an existing session writer.
export type Profile = { version: number, coins: number, items: { [string]: number }, last: number }
type Request = { seq: number, item: string, amount: number }
type Buy = (Profile, Request) -> (Profile, string)
type Metadata = { [string]: any }
type Info = { GetUserIds: (any) -> { number }, GetMetadata: (any) -> Metadata }
type Transform = (unknown, Info?) -> (Profile?, { number }?, Metadata?)
type Update = (string, Transform) -> Profile?

local function whole(n: unknown, max: number): boolean
	return type(n) == "number" and n >= 0 and n <= max and n % 1 == 0
end

-- nil means a successful read of an absent key. Never pass a failed read here.
local function decode(raw: unknown): Profile?
	if raw == nil then
		return { version = 1, coins = 0, last = 0, items = {} }
	end
	if type(raw) ~= "table" then
		return nil
	end
	local data = raw :: { [string]: any }
	local nextRecord = table.clone(data)
	-- The v0 fixture predates operation numbers. Reject ambiguous partial migrations.
	if data.version == 0 and data.coins == nil and data.last == nil then
		nextRecord.version = 1
		nextRecord.coins = data.balance
		nextRecord.balance = nil
		nextRecord.last = 0
	end
	if
		nextRecord.version ~= 1
		or not whole(nextRecord.coins, 1000000000)
		or not whole(nextRecord.last, 9007199254740991)
		or type(nextRecord.items) ~= "table"
	then
		return nil
	end
	local items: { [string]: number } = {}
	for key, amount in pairs(nextRecord.items) do
		if (key ~= "tonic" and key ~= "beacon") or type(amount) ~= "number" or not whole(amount, 10) then
			return nil
		end
		items[key] = amount
	end
	nextRecord.items = items
	return nextRecord :: any
end

-- Request already shape-checked and authorized before a possible yield.
local function purchase(update: Update, buy: Buy, userId: number, request: Request): (Profile?, string)
	assert(whole(userId, 9007199254740991) and userId > 0)
	local intent = table.clone(request)
	local ok, saved = pcall(function()
		return update(
			"player/" .. tostring(userId),
			function(old: unknown, info: Info?): (Profile?, { number }?, Metadata?)
				local current = decode(old)
				if current == nil then
					return nil, nil, nil
				end
				local candidate, status = buy(current, intent)
				if status ~= "ok" then
					return nil, nil, nil
				end
				local ids: { number } = if info then table.clone(info:GetUserIds()) else {}
				if not table.find(ids, userId) then
					table.insert(ids, userId)
				end
				local metadata: Metadata = if info then info:GetMetadata() else {}
				return candidate, ids, metadata
			end
		)
	end)
	if not ok then
		return nil, "unknown"
	end
	if saved == nil then
		return nil, "resync"
	end
	return saved, "committed"
end
return table.freeze({ decode = decode, purchase = purchase })
