--!strict
-- One-way room graph with permanent pickups stored as key bits.
-- Find a winning path AND check that every reachable state still has one.
export type Edge = { to: number, requires: number? }
export type Room = { exits: { Edge }, grants: number?, finish: boolean? }
export type Result = { status: string, explored: number, path: { number } }
type State = { at: number, keys: number, parent: number, from: { number } }

local function validMask(mask: number): boolean
	return mask >= 0 and mask < 2 ^ 32 and mask % 1 == 0
end
local function check(rooms: { Room }, start: number, cap: number): Result
	assert(cap >= 1 and cap % 1 == 0 and start % 1 == 0 and rooms[start])
	for _, room in rooms do
		assert(validMask(room.grants or 0))
		for _, edge in room.exits do
			assert(edge.to % 1 == 0 and rooms[edge.to] and validMask(edge.requires or 0))
		end
	end
	local index: { [number]: { [number]: number } } = {}
	local states: { State } = {}
	local function visit(at: number, held: number, parent: number): boolean
		local keys = bit32.bor(held, rooms[at].grants or 0)
		local row = index[at] or {}
		index[at] = row
		local id = row[keys]
		if not id then
			if #states >= cap then
				return false
			end
			id = #states + 1
			row[keys] = id
			states[id] = { at = at, keys = keys, parent = parent, from = {} }
		end
		if parent ~= 0 then
			table.insert(states[id].from, parent)
		end
		return true
	end
	local function report(status: string, id: number): Result
		local rev: { number } = {}
		while id ~= 0 do
			local state = states[id]
			table.insert(rev, state.at)
			id = state.parent
		end
		local path: { number } = {}
		for i = #rev, 1, -1 do
			table.insert(path, rev[i])
		end
		return { status = status, explored = #states, path = path }
	end
	visit(start, 0, 0)
	local good: { [number]: boolean } = {}
	local queue: { number } = {}
	local i = 1
	while i <= #states do
		local state = states[i]
		local room = rooms[state.at]
		if room.finish then
			table.insert(queue, i)
			good[i] = true
		else
			for _, edge in room.exits do
				local need = edge.requires or 0
				if bit32.band(state.keys, need) == need and not visit(edge.to, state.keys, i) then
					return report("limit", i)
				end
			end
		end
		i += 1
	end
	if #queue == 0 then
		return report("unreachable", 1)
	end
	i = 1
	while i <= #queue do
		for _, parent in states[queue[i]].from do
			if not good[parent] then
				good[parent] = true
				table.insert(queue, parent)
			end
		end
		i += 1
	end
	for id = 1, #states do
		if not good[id] then
			return report("trap", id)
		end
	end
	return report("ok", queue[1])
end
return table.freeze({ check = check })
