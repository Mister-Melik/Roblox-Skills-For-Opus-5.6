--!strict

-- Keep tickets distinct even when the server schedules several guards together.
local nextTicket = 0

local function new()
    local guard = {}
    local target: number? = nil
    local pending: number? = nil
    local retryAt = -math.huge
    local failureDelay = 0.25
    local destroyed = false

    function guard:setTarget(id: number?)
        if destroyed or target == id then
            return
        end

        target = id
        pending = nil
        retryAt = -math.huge
        failureDelay = 0.25
    end

    function guard:start(now: number): number?
        if destroyed or target == nil or pending ~= nil or now < retryAt then
            return nil
        end

        nextTicket += 1
        pending = nextTicket
        return pending
    end

    function guard:finish(ticket: number, now: number, success: boolean): boolean
        if pending == nil or ticket ~= pending then
            return false
        end

        pending = nil
        if success then
            retryAt = now + 0.5
            failureDelay = 0.25
        else
            retryAt = now + failureDelay
            failureDelay = math.min(failureDelay * 2, 4)
        end
        return success
    end

    function guard:destroy()
        destroyed = true
        target = nil
        pending = nil
    end

    return guard
end

return table.freeze({ new = new })
