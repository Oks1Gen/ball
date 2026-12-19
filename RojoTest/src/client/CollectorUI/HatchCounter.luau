--!strict
local Art = require(script.Parent.HatchPerformer)
local Counter = {}
local Sequence = require(game.ReplicatedStorage.Shared.Core.HatchSequence)

local calls = { "", "LUCKY!", "VERY LUCKY!", "MEGA LUCKY!", "ULTRA LUCKY!", "MYTHIC!", "SECRET!" }

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- A carry moves the next wheel only as the lower wheel rolls through nine.
-- Drive both faces from the absolute count so dropped frames never queue tweens.
local function wheels(layer: Frame, goal: number, percent: boolean)
	local row = Art.frame(layer, "Count", 21)
	local prefix = Art.label(row, "Prefix", 21)
	local suffix = Art.label(row, "Suffix", 21)
	local columns = {}
	local places = if percent and goal % 1 ~= 0 then 2 else 0
	local factor = 10 ^ places
	local limit = math.round(goal * factor)
	local count = math.max(places + 1, #tostring(limit))
	for i = 1, count do
		columns[i] = {
			front = Art.label(row, "Digit" .. i, 21),
			back = Art.label(row, "Next" .. i, 21),
			separator = Art.label(row, "Separator" .. i, 21),
		}
	end
	return function(fraction: number, w: number, h: number, size: number, color: Color3, alpha: number, angle: number)
		local initial = if percent then 0 else 1
		local value = initial + (limit - initial) * fraction
		local base = math.floor(value)
		local turn = ease((value - base - 0.18) / 0.82)
		local visible = math.max(places + 1, #tostring(base))
		local carry = if visible < count and base + 1 == 10 ^ visible then turn else 0
		local width = if percent then 1.04 else 1.89
		local function gap(i: number)
			if i == places and places > 0 then
				return 0.30
			end
			if i > places and (i - places) % 3 == 0 then
				return 0.31
			end
			return 0
		end
		for i = 1, visible do
			width += 0.71
			if i < visible then
				width += gap(i)
			end
		end
		width += carry * (0.71 + gap(visible))
		size = math.min(size, w * 0.86 / width)
		row.Size = UDim2.fromOffset(width * size, size)
		row.Position = UDim2.fromOffset(w * 0.5, h * 0.125)
		row.Rotation = angle
		local y = size * 0.5
		prefix("1 in", size * 0.88, y, size, Color3.new(1, 1, 1), if percent then 0 else alpha, size * 3)
		suffix("%", size * (width - 0.5), y, size, color, if percent then alpha else 0, size * 1.3)
		local right = width - (if percent then 1.04 else 0)
		for i, col in columns do
			local digit = math.floor(base / 10 ^ (i - 1)) % 10
			local front = math.cos(turn * math.pi / 2)
			local back = math.sin(turn * math.pi / 2)
			local x = (right - 0.355) * size
			local opacity = if i <= visible then alpha else 0
			col.front(tostring(digit), x, y - size * 0.45 * back, size * front, color, opacity * front, size)
			col.back(
				tostring((digit + 1) % 10),
				x,
				y + size * 0.45 * front,
				size * back,
				color,
				if i <= visible + 1 then alpha * back else 0,
				size
			)
			right -= 0.71
			local space = gap(i)
			if space == 0 then
				col.separator("", 0, 0, 1, color, 0, 1)
			else
				col.separator(
					if i == places then "." else ",",
					(right - space / 2) * size,
					y,
					size,
					color,
					if i < visible then alpha elseif i == visible then alpha * carry else 0,
					size
				)
				right -= space
			end
			if digit ~= 9 then
				turn = 0
			end
		end
	end
end
function Counter.new(parent: Frame, odds: { string })
	local title = Art.label(parent, "StageTier", 20)
	local lucky = Art.label(parent, "Lucky", 20)
	local layer = Art.frame(parent, "HatchCounter", 19)
	layer.Size = UDim2.fromScale(1, 1)
	layer.Position = UDim2.fromScale(0.5, 0.574)
	local ring = Art.frame(parent, "Shockwave", 6)
	ring.Position = UDim2.fromScale(0.5, 0.53)
	Art.round(ring)
	local stroke = Instance.new("UIStroke")
	stroke.Parent = ring
	local current = 0
	local roll = nil
	local initial = 0
	return function(k: number, elapsed: number, age: number, beat: number, w: number, h: number)
		local color = Art.color(k)
		if current ~= k then
			layer:ClearAllChildren()
			current = k
			local chance = odds[k] or ""
			local goal = tonumber(string.match(chance, "([%d.]+)%%?$") or "")
			local percent = string.sub(chance, -1) == "%"
			local previous = tonumber(string.match(odds[k - 1] or "", "^1 in (%d+)$") or "")
			initial = if previous and goal and not percent and goal > previous then (previous - 1) / (goal - 1) else 0
			roll = if goal then wheels(layer, goal, percent) else nil
		end
		local alpha = 1 - ease((age + 0.12) / 0.2)
		local swing = math.sin(elapsed * 24) * math.exp(-elapsed * 9)
		local width = w * 0.59
		title(string.upper(Sequence.Tiers[k]), w * 0.5, h * 0.096, h * (0.085 + 0.023 * swing), color, alpha, width)
		lucky(
			calls[k],
			w * 0.5,
			h * 0.112,
			h * 0.073,
			color,
			ease(age / 0.16) * (1 - ease((age - beat + 0.14) / 0.17)),
			width
		)
		if roll then
			roll(
				initial + (1 - initial) * ease(elapsed / 0.31),
				w,
				h,
				h * (0.06 + 0.013 * swing),
				color,
				alpha,
				8 * swing
			)
		end
		local wave = math.min(1, elapsed / 0.52)
		local d = h * (0.34 + 0.67 * wave)
		ring.Size = UDim2.fromOffset(d, d)
		stroke.Color = color
		stroke.Thickness = math.max(1, h * 0.006 * (1 - wave))
		stroke.Transparency = 1 - 0.86 * (1 - wave) ^ 2
	end
end
return Counter
