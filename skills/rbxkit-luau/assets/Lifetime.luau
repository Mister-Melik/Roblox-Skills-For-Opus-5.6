--!strict
-- Own non-yielding teardown callbacks. Capture ticket() before yielding.
local function new()
	local cleanups: { () -> () } = {}
	local closed, generation = false, 0
	local function ticket(): () -> boolean
		local captured = generation
		return function()
			return not closed and captured == generation
		end
	end
	local function advance()
		generation += 1
	end
	local function add(cleanup: () -> ())
		if closed then
			cleanup()
		else
			table.insert(cleanups, cleanup)
		end
	end
	local function close(): { string }
		local errors: { string } = {}
		if closed then
			return errors
		end
		closed = true
		for i = #cleanups, 1, -1 do
			local ok, err = pcall(cleanups[i])
			if not ok then
				local printable, message = pcall(tostring, err)
				table.insert(errors, if printable then message else "Cleanup error could not be formatted")
			end
		end
		table.clear(cleanups)
		return errors
	end
	return table.freeze({ ticket = ticket, advance = advance, add = add, close = close })
end
return table.freeze({ new = new })
