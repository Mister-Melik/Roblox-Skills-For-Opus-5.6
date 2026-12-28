--!strict
-- Receiver for a single server-authorized stream. Use a fresh receiver on each epoch change.
-- "base" is nil for a full state. A delta carries absolute changed values.
export type Frame = { epoch: string, revision: number, base: number? }
local function revision(n: number): boolean
	return n >= 0 and n <= 2147483647 and n % 1 == 0
end
local function decide(epoch: string, current: number?, frame: Frame): string
	if epoch == "" or frame.epoch ~= epoch or not revision(frame.revision) then
		return "reject"
	end
	local base = frame.base
	if base ~= nil and (not revision(base) or base >= frame.revision) then
		return "reject"
	end
	if current ~= nil and frame.revision <= current then
		return "stale"
	end
	if base == nil then
		return "replace"
	end
	if base ~= current then
		return "refresh"
	end
	return "merge"
end
return table.freeze({ decide = decide })
