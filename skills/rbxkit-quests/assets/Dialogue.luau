--!strict
-- Author-time quest lint. An empty dictionary ends the conversation.
-- Validate each accessible flag variant separately. Player text is never a state key.
export type Graph = { [string]: { [string]: string } }
local function walk(edges: { [string]: { string } }, stack: { string }): { [string]: boolean }
	local seen: { [string]: boolean } = {}
	while #stack > 0 do
		local id = table.remove(stack) :: string
		if seen[id] then
			continue
		end
		seen[id] = true
		for _, to in ipairs(edges[id]) do
			table.insert(stack, to)
		end
	end
	return seen
end
local function audit(graph: Graph, entry: string): { string }
	local issues: { string } = {}
	local outbound: { [string]: { string } } = {}
	local inbound: { [string]: { string } } = {}
	local ends: { string } = {}
	for id in pairs(graph) do
		outbound[id], inbound[id] = {}, {}
		if id == "" then
			table.insert(issues, "empty node ID")
		end
	end
	for id, choices in pairs(graph) do
		if next(choices) == nil then
			table.insert(ends, id)
		end
		for choice, dest in pairs(choices) do
			if choice == "" or #choice > 64 then
				table.insert(issues, "invalid choice length at " .. id)
			end
			if graph[dest] == nil then
				table.insert(issues, "broken " .. id .. "/" .. choice .. " -> " .. dest)
			else
				table.insert(outbound[id], dest)
				table.insert(inbound[dest], id)
			end
		end
	end
	if graph[entry] == nil then
		table.insert(issues, "missing entry " .. entry)
	end
	local visible = walk(outbound, if graph[entry] then { entry } else {})
	local canExit = walk(inbound, ends)
	for id in pairs(graph) do
		if not visible[id] then
			table.insert(issues, "unreachable " .. id)
		end
		if not canExit[id] then
			table.insert(issues, "trapped " .. id)
		end
	end
	table.sort(issues)
	return issues
end
-- Bind the current graph to a trusted session and refresh it when eligibility changes.
export type Cursor = { node: string, revision: number }
local function choose(graph: Graph, current: Cursor, revision: unknown, choice: unknown): Cursor?
	if
		revision ~= current.revision
		or type(choice) ~= "string"
		or #choice == 0
		or #choice > 64
		or not (current.revision >= 0 and current.revision < 2147483647 and current.revision % 1 == 0)
	then
		return nil
	end
	local options = graph[current.node]
	local dest = if options then options[choice] else nil
	if not dest or not graph[dest] then
		return nil
	end
	return { node = dest, revision = current.revision + 1 }
end
return table.freeze({ audit = audit, choose = choose })
