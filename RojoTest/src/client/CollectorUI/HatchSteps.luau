--!strict
-- The server has already granted all pets. Only a press can advance the shared tier.
local Steps = {}
export type State = { time: number, hits: { number }, limit: number }
function Steps.new(limit: number): State
	return { time = 0, hits = {}, limit = limit }
end
function Steps.press(s: State): boolean
	local n = #s.hits
	if n >= s.limit or s.time - (s.hits[n] or 0) < 0.32 then
		return false
	end
	table.insert(s.hits, s.time)
	return true
end
function Steps.tier(s: State): number
	return math.min(#s.hits + 1, s.limit)
end
function Steps.age(s: State, rank: number, advance: number?): number
	local at = s.hits[rank]
	if not at then
		return -1
	end
	local elapsed = s.time + (advance or 0) - at - (if rank >= 5 then 0.41 elseif rank == 4 then 0.29 else 0.18)
	-- Stretch only the separation of the shell. The reveal and sound use this same clock.
	if elapsed <= 0 then
		return elapsed
	end
	local extra = if rank >= 5 then 0.62 elseif rank == 4 then 0.44 else 0.14
	local u = math.min(1, elapsed / (extra * 2.8))
	return elapsed - extra * u * (2 - u)
end
function Steps.odds(weight: number, total: number): string
	if weight <= 0 or total <= 0 then
		return ""
	end
	if total % weight == 0 and total / weight >= 10 then
		return "1 in " .. tostring(total / weight)
	end
	return string.format("%g%%", math.round(weight / total * 10000) / 100)
end
return Steps
