--!strict
-- Server path admission. Store current goals on agents. Repeated requests coalesce in place.
-- Reuse tokens only after the old worker has exited. Active work counts until finish().
export type Job = { read id: string }
local function new(maxQueued: number, maxActive: number)
	assert(maxQueued > 0 and maxQueued % 1 == 0 and maxActive > 0 and maxActive % 1 == 0)
	local jobs: { [string]: Job } = {}
	local active = 0
	local head: string?, tail: string? = nil, nil
	local before: { [string]: string } = {}
	local after: { [string]: string } = {}
	local waiting: { [string]: boolean } = {}
	local count = 0

	local function request(id: string): boolean
		if waiting[id] then
			return true
		end
		if count >= maxQueued or #id == 0 then
			return false
		end
		waiting[id] = true
		if tail then
			after[tail] = id
			before[id] = tail
		else
			head = id
		end
		tail = id
		count += 1
		return true
	end
	local function cancel(id: string)
		if not waiting[id] then
			return
		end
		local prev, nextId = before[id], after[id]
		if prev then
			after[prev] = nextId
		else
			head = nextId
		end
		if nextId then
			before[nextId] = prev
		else
			tail = prev
		end
		before[id], after[id], waiting[id] = nil, nil, nil
		count -= 1
	end
	-- Scan at most maxActive busy agents before reaching the first free agent.
	local function take(): Job?
		if active >= maxActive then
			return nil
		end
		local id = head
		while id and jobs[id] do
			id = after[id]
		end
		if not id then
			return nil
		end
		cancel(id)
		local job = table.freeze({ id = id })
		jobs[id] = job
		active += 1
		return job
	end
	local function finish(job: Job): boolean
		if jobs[job.id] ~= job then
			return false
		end
		jobs[job.id] = nil
		active -= 1
		return true
	end
	return table.freeze({ request = request, cancel = cancel, take = take, finish = finish })
end
return table.freeze({ new = new })
