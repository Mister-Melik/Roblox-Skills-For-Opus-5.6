--!strict
-- Non-yielding bounded FIFO. A full queue leaves the caller responsible for retry or refusal.
export type Queue<T> = { read push: (T) -> boolean, read pop: () -> T?, read count: () -> number, read close: () -> () }
local function new<T>(capacity: number, admit: (T) -> boolean): Queue<T>
	assert(capacity >= 1 and capacity <= 1000000 and capacity % 1 == 0)
	local entries: { [number]: T } = {}
	local head, size, closed = 1, 0, false

	local function push(value: T): boolean
		if value == nil or closed or size == capacity or not admit(value :: T) then
			return false
		end
		entries[(head + size - 1) % capacity + 1] = value
		size += 1
		return true
	end
	local function pop(): T?
		if size == 0 then
			return nil
		end
		local entry = entries[head]
		entries[head] = nil
		head = head % capacity + 1
		size -= 1
		return entry
	end
	local function close()
		closed = true
	end
	local function count(): number
		return size
	end
	return table.freeze({ push = push, pop = pop, close = close, count = count })
end
return table.freeze({ new = new })
