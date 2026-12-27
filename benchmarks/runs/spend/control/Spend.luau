--!strict

export type Profile = {
    coins: number,
    last: number,
    items: { [string]: number },
}

export type Status = "invalid" | "replay" | "gap" | "full" | "poor" | "ok"

local MAX_SAFE_INTEGER = 9007199254740991
local STACK_LIMIT = 20

local function spend(profile: Profile, request: unknown): (Profile, Status)
    if type(request) ~= "table" then
        return profile, "invalid"
    end

    -- Inspect the actual fields, including non-string keys, without invoking metamethods.
    for key in next, request do
        if key ~= "seq" and key ~= "sku" and key ~= "count" then
            return profile, "invalid"
        end
    end

    local seq: unknown = rawget(request, "seq")
    local sku: unknown = rawget(request, "sku")
    local count: unknown = rawget(request, "count")

    if type(seq) ~= "number" or seq < 1 or seq > MAX_SAFE_INTEGER or seq % 1 ~= 0 then
        return profile, "invalid"
    end
    if type(sku) ~= "string" or (sku ~= "flare" and sku ~= "torch") then
        return profile, "invalid"
    end
    if type(count) ~= "number" or count < 1 or count > 5 or count % 1 ~= 0 then
        return profile, "invalid"
    end

    if seq <= profile.last then
        return profile, "replay"
    end
    if seq > profile.last + 1 then
        return profile, "gap"
    end

    local total = (profile.items[sku] or 0) + count
    if total > STACK_LIMIT then
        return profile, "full"
    end
    local price = count * (if sku == "flare" then 7 else 12)
    if price > profile.coins then
        return profile, "poor"
    end

    local updated = table.clone(profile)
    updated.items = table.clone(profile.items)
    updated.items[sku] = total
    updated.coins = profile.coins - price
    updated.last = seq
    return updated, "ok"
end

return { spend = spend }
