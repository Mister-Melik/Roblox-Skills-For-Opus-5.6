local Framing = require("../skills/rbxkit-camera/assets/Framing")
local Targets = require("../skills/rbxkit-ui/assets/Targets")
local Routes = require("../skills/rbxkit-world/assets/Routes")
local Cues = require("../skills/rbxkit-effects/assets/Cues")

local function close(a, b)
	assert(math.abs(a - b) < 1e-7, tostring(a) .. " != " .. tostring(b))
end

-- Check the reported distance against an independent perspective projection.
local safe = { left = 0.15, top = 0.09, right = 0.79, bottom = 0.7 }
local points = {}
for x = -5, 5, 10 do
	for y = -2, 2, 4 do
		for z = -4, 4, 8 do
			table.insert(points, { x = x, y = y, z = z })
		end
	end
end
for _, aspect in { 9 / 19, 3 / 4, 1, 16 / 9, 21 / 9 } do
	for _, fov in { 25, 45, 70, 95 } do
		local d = Framing.fit(points, fov, aspect, safe, 0.2)
		local function fits(distance)
			for _, p in points do
				local depth = distance + p.z
				local v = depth * math.tan(math.rad(fov) / 2)
				local x = 0.5 + p.x / (2 * v * aspect)
				local y = 0.5 - p.y / (2 * v)
				if
					depth < 0.2
					or x < safe.left - 1e-9
					or x > safe.right + 1e-9
					or y < safe.top - 1e-9
					or y > safe.bottom + 1e-9
				then
					return false
				end
			end
			return true
		end
		assert(fits(d) and not fits(d - 0.001))
	end
end
close(Framing.fit({ { x = 0, y = 0, z = -2 } }, 70, 1, safe, 0.7), 2.7)
assert(not pcall(Framing.fit, points, 0, 1, safe, 0.2))
assert(not pcall(Framing.fit, points, 70, 1, { left = 0.5, right = 1, top = 0, bottom = 1 }, 0.2))
for _, hz in { 15, 30, 60, 90, 144 } do
	local d = 0
	for _ = 1, hz do
		d = Framing.follow(d, 10, 12, 1 / hz, 0.5)
	end
	close(d, 7.5)
	close(Framing.follow(d, 10, 3, 1 / hz, 0.5), 3)
end
local x, y = Framing.stick(0.08, 0.12, 0.2, 2)
assert(x == 0 and y == 0)
x, y = Framing.stick(-1, 1, 0.2, 2)
close(x, -y)
close(x * x + y * y, 1)
close(Framing.stick(0.6, 0, 0.2, 2), 0.25)
assert(not pcall(Framing.stick, 0, 0, 1, 1))

local function box(x, y, w, h)
	return { x = x, y = y, w = w, h = h }
end
local area = box(0, 0, 320, 180)
local buttons = { { id = "a", box = box(0, 0, 44, 44) }, { id = "b", box = box(44, 0, 44, 44) } }
assert(#Targets.audit(area, buttons, {}, 44) == 0)
local jump = { id = "jump", box = box(30, 0, 20, 20) }
local overlap = Targets.audit(area, buttons, { jump }, 44)
assert(#overlap == 2 and overlap[1].issue == "overlap" and overlap[2].other == "jump")
jump.clips = { box(0, 0, 44, 44) }
assert(#Targets.audit(area, buttons, { jump }, 44) == 1)
buttons[2].clips = { box(44, 0, 44, 44), box(45, 12, 44, 44) }
local clipped = Targets.audit(area, buttons, {}, 44)
assert(#clipped == 2 and clipped[1].issue == "clipped" and clipped[2].issue == "small")
buttons[1].box = box(-44, 0, 44, 44)
buttons[2].clips = nil
assert(Targets.audit(area, buttons, {}, 44)[1].issue == "hidden")
assert(not pcall(Targets.audit, area, buttons, { buttons[2] }, 44))

local rooms = {
	{ exits = { { to = 2 }, { to = 3 } } },
	{ grants = 1, exits = { { to = 1 } } },
	{ exits = { { to = 4, requires = 1 } } },
	{ finish = true, exits = {} },
}
local report = Routes.check(rooms, 1, 500)
assert(report.status == "trap" and table.concat(report.path, ",") == "1,3")
table.insert(rooms[3].exits, { to = 1 })
report = Routes.check(rooms, 1, 500)
assert(report.status == "ok" and table.concat(report.path, ",") == "1,2,1,3,4")
assert(Routes.check(rooms, 1, report.explored - 1).status == "limit")
assert(Routes.check(rooms, 1, report.explored).status == "ok")
rooms[1].exits[1].requires = 1
assert(Routes.check(rooms, 1, 500).status == "unreachable")
rooms[1].exits[1].requires = 0
rooms[3].grants = 2 ^ 31
rooms[3].exits[1].requires = 2 ^ 31 + 1
assert(Routes.check(rooms, 1, 500).status == "ok")
rooms[3].grants = 2 ^ 32
assert(not pcall(Routes.check, rooms, 1, 500))

-- Exhaust all 64 directed three-room graphs plus optional permanent key and lock.
-- Oracle checks finite-state simple walks from each reachable room+key pair.
for bits = 0, 63 do
	for key = 0, 2 do
		for lock = 0, 1 do
			local graph = { { exits = {} }, { exits = {} }, { exits = {}, finish = true } }
			if key ~= 0 then
				graph[key].grants = 1
			end
			local edgeIndex = 0
			for i = 1, 3 do
				for j = 1, 3 do
					if i ~= j then
						if bit32.btest(bits, 2 ^ edgeIndex) then
							table.insert(graph[i].exits, { to = j, requires = if j == 3 then lock else 0 })
						end
						edgeIndex += 1
					end
				end
			end
			local function canReach(i, held, seen)
				if i == 3 then
					return true
				end
				held = held or i == key
				local hash = if held then i + 3 else i
				if seen[hash] then
					return false
				end
				seen[hash] = true
				local ok = false
				for _, edge in graph[i].exits do
					if edge.requires == 0 or held then
						ok = canReach(edge.to, held, seen) or ok
					end
				end
				return ok
			end
			local reached = {}
			local expected = if canReach(1, false, reached) then "ok" else "unreachable"
			if expected == "ok" then
				for s in reached do
					if not canReach((s - 1) % 3 + 1, s > 3, {}) then
						expected = "trap"
					end
				end
			end
			assert(Routes.check(graph, 1, 6).status == expected)
		end
	end
end

local c = Cues.new(2, 2)
assert(c.push(0, "a", "predict") == "preview")
assert(c.push(0.1, "a", "predict") == "ignore")
assert(c.push(1, "a", "accept") == "confirm")
assert(c.push(1, "a", "accept") == "ignore")
assert(c.push(1, "b", "predict") == "preview")
assert(c.push(1, "c", "accept") == "full")
assert(c.push(2, "b", "deny") == "cancel")
assert(c.push(2, "b", "accept") == "ignore")
assert(c.push(2.5, "c", "accept") == "full")
assert(c.push(3, "c", "accept") == "play")
assert(c.push(4, "d", "predict") == "preview")
local result, expired = c.push(6, "d", "accept")
assert(result == "play" and #expired == 1 and expired[1] == "d")
assert(c.push(6, "e", "deny") == "ignore" and c.push(6, "e", "predict") == "ignore")
assert(#c.sweep(8) == 0 and c.push(8, "f", "predict") == "preview")
assert(c.sweep(10)[1] == "f")
assert(not pcall(c.sweep, 1))
print("PASS framing projection, stick response, touch bounds, 384 route graphs and effect reconciliation")
