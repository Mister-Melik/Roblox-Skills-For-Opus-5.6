local args = require("@lune/process").args
local Patrol = require(assert(args[1], "pass relative path to Patrol module"))
local count = 0
local function check(value)
	count += 1
	assert(value, "failed case " .. tostring(count))
end
local a, b = Patrol.new(), Patrol.new()
check(a:start(0) == nil)
a:setTarget(5)
local first = a:start(0)
check(type(first) == "number")
a:setTarget(5)
check(a:start(1) == nil)
check(b:start(1) == nil)
a:setTarget(7)
a:setTarget(5)
local second = a:start(1)
check(type(second) == "number" and first ~= second)
check(a:finish(first, 2, true) == false)
check(a:start(2) == nil)
check(a:finish(second, 2, true) == true)
check(a:finish(second, 2.1, false) == false)
check(a:start(2.499) == nil)
local now = 2.5
for _, delay in { 0.25, 0.5, 1, 2, 4, 4, 4 } do
	local t = a:start(now)
	check(type(t) == "number")
	check(a:finish(t, now, false) == false)
	check(a:finish(t, now, true) == false)
	now += delay
	check(a:start(now - 0.001) == nil)
end
local t = a:start(now)
check(a:finish(t, now, true) == true)
now += 0.5
check(a:finish(a:start(now), now, false) == false)
now += 0.25
local pending = a:start(now)
check(type(pending) == "number")
a:setTarget(nil)
check(a:finish(pending, now, true) == false)
check(a:start(now) == nil)
a:setTarget(8)
local final = a:start(now)
check(type(final) == "number")
a:destroy()
a:setTarget(9)
check(a:finish(final, now, true) == false)
check(a:start(now + 100) == nil)
a:destroy()
print("Patrol checks:", count, "passed")
