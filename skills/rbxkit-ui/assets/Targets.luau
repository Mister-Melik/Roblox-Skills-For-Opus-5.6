--!strict
-- Snapshot of a small simultaneous set of axis-aligned required controls.
-- Input rectangles share the same pixel origin. No Instance reads or layout writes.
export type Rect = { x: number, y: number, w: number, h: number }
export type Target = { id: string, box: Rect, clips: { Rect }? }
export type Finding = { id: string, issue: string, other: string? }

local function valid(b: Rect): boolean
	return math.abs(b.x) < math.huge
		and math.abs(b.y) < math.huge
		and b.w >= 0
		and b.h >= 0
		and b.x + b.w < math.huge
		and b.y + b.h < math.huge
end
local function overlap(a: Rect, b: Rect): Rect
	local x, y = math.max(a.x, b.x), math.max(a.y, b.y)
	local w = math.max(0, math.min(a.x + a.w, b.x + b.w) - x)
	local h = math.max(0, math.min(a.y + a.h, b.y + b.h) - y)
	return { x = x, y = y, w = w, h = h }
end
local function audit(safe: Rect, controls: { Target }, reserved: { Target }, minimum: number): { Finding }
	assert(valid(safe) and safe.w > 0 and safe.h > 0 and minimum > 0 and minimum < math.huge)
	local found: { Finding } = {}
	local prior: { Target } = {}
	local ids: { [string]: boolean } = {}
	local function visibleRect(t: Target): Rect
		assert(not ids[t.id] and #t.id > 0 and valid(t.box))
		ids[t.id] = true
		local box = overlap(safe, t.box)
		if t.clips then
			for _, clip in t.clips do
				assert(valid(clip))
				box = overlap(box, clip)
			end
		end
		return box
	end
	for _, t in reserved do
		table.insert(prior, { id = t.id, box = visibleRect(t) })
	end
	for _, t in controls do
		local box = visibleRect(t)
		if box.w == 0 or box.h == 0 then
			table.insert(found, { id = t.id, issue = "hidden" })
			continue
		end
		-- Ignore subpixel floating-point noise in layout coordinates.
		if box.w + 1e-5 < t.box.w or box.h + 1e-5 < t.box.h then
			table.insert(found, { id = t.id, issue = "clipped" })
		end
		if math.min(box.w, box.h) + 1e-5 < minimum then
			table.insert(found, { id = t.id, issue = "small" })
		end
		for _, other in prior do
			local cross = overlap(box, other.box)
			if cross.w > 1e-5 and cross.h > 1e-5 then
				table.insert(found, { id = t.id, issue = "overlap", other = other.id })
			end
		end
		table.insert(prior, { id = t.id, box = box })
	end
	return found
end
return table.freeze({ audit = audit })
