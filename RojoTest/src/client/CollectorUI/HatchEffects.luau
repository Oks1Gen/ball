--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local Sequence = require(game.ReplicatedStorage.Shared.Core.HatchSequence)
local Egg = require(script.Parent.HatchEgg)
local e = React.createElement
local C = Color3.fromRGB
local WHITE = C(255, 250, 222)
local GOLD = C(255, 197, 98)
local AQUA = C(111, 255, 240)
local VIOLET = C(191, 133, 255)
local BUBBLE = "rbxassetid://14425843511"
local GLOW = "rbxasset://textures/particles/smoke_main.dds"
local STAR = "rbxasset://textures/particles/sparkles_main.dds"
local CENTER = Vector2.new(0.5, 0.5)
local TAU = 2 * math.pi
local clamp, smooth = Egg.clamp, Egg.smooth

type At = ((number) -> any) -> any
type Props = {
	At: At,
	ChargeAt: At,
	Center: Vector2,
	Size: number,
	Age: (number) -> number,
	Track: Egg.Track,
	Color: Color3,
	Single: boolean,
}

local function point(v: Vector2): UDim2
	return UDim2.fromOffset(v.X, v.Y)
end

local function out(n: number): number
	return 1 - (1 - clamp(n)) ^ 3
end

local function wave(at: At, position: any, size: any, tint: Color3, alpha: any, turn: number, z: number)
	return e("Frame", {
		Name = "HatchShockwave",
		BackgroundTransparency = 1,
		AnchorPoint = CENTER,
		Position = position,
		Size = size,
		Rotation = turn,
		ZIndex = z,
	}, {
		Shape = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Stroke = e("UIStroke", { Color = tint, Thickness = 2.6, Transparency = at(alpha) }),
	})
end

return function(p: Props)
	local size, center, at, track = p.Size, p.Center, p.At, p.Track
	local aquatic = track.ocean
	local hero = track.feature
	local color = if aquatic and hero then AQUA else p.Color
	local children: { [string]: any } = {}
	local t0, age, release = -math.huge, -math.huge, center
	local function sample(t: number): number
		if t ~= t0 then
			local wasActive = age >= 0
			t0, age = t, p.Age(t)
			if age >= 0 and not wasActive then
				release = center + Egg.releaseOffset(track) * size
			end
		end
		return age
	end
	local function active(t: number): boolean
		local a = sample(t)
		return a >= 0 and a < 1.34
	end
	local function alpha(t: number, start: number, length: number): number
		local a = sample(t) - start
		return if a < 0 then 1 else 1 - smooth(a / 0.044) * (1 - smooth((a - 0.044) / length))
	end
	local origin = at(function(t)
		sample(t)
		return point(release)
	end)
	-- A compact visible core with two offset hues in the water.
	for i = 1, (if hero then 2 else 1) do
		children["Flash" .. i] = e("ImageLabel", {
			Name = "HatchFlash",
			BackgroundTransparency = 1,
			AnchorPoint = CENTER,
			Position = origin,
			Image = GLOW,
			ImageColor3 = if i == 1 then WHITE elseif aquatic then VIOLET else GOLD,
			Size = at(function(t)
				local radius = size * ((if i == 1 then 0.51 else 1.07) + out(sample(t) / 0.64) * 0.57)
				return UDim2.fromOffset(radius, radius)
			end),
			ImageTransparency = at(function(t)
				local value = alpha(t, if i == 1 then 0 else 0.015, if i == 1 then 0.29 else 0.62)
				return if i == 1 then value else 0.23 + value * 0.77
			end),
			ZIndex = 8,
		})
	end
	if hero then
		children.Core = e("ImageLabel", {
			Name = "HatchBurstCore",
			BackgroundTransparency = 1,
			AnchorPoint = CENTER,
			Position = origin,
			Image = STAR,
			ImageColor3 = WHITE,
			Size = UDim2.fromOffset(size * 0.53, size * 0.53),
			ImageTransparency = at(function(t)
				return alpha(t, 0.012, 0.18)
			end),
			ZIndex = 9,
		})
	end
	for i = 1, (if hero then 3 else 1) do
		local wait = (i - 1) * 0.075
		children["Ring" .. i] = wave(
			at,
			origin,
			at(function(t)
				local distance = size * (0.26 + (1 + i * 0.20) * out((sample(t) - wait) / 0.72))
				return UDim2.fromOffset(distance, distance * (if aquatic then 0.52 + i * 0.11 else 0.88))
			end),
			if i == 1 and hero then GOLD elseif i == 3 and aquatic then VIOLET else color,
			function(t)
				return alpha(t, wait, 0.64)
			end,
			if aquatic then (i - 2) * 17 else 0,
			11
		)
	end
	-- The shell is the largest moving layer. Keep the accent particles light
	-- when three separate viewports and all three flashes are visible.
	local sparks = if p.Single then (if hero then 23 else 11) else (if hero then 9 else 5)
	for i = 1, sparks do
		local angle = TAU * (i * 0.618034 % 1)
		local wait = 0.035 + (i % 5) * 0.037
		local length = 0.81 + i % 5 * 0.06
		local bubble = aquatic and i % 4 ~= 0
		local radius = size * (0.037 + i % 4 * 0.012)
		children["Mote" .. i] = e("ImageLabel", {
			Name = if bubble then "HatchBurstBubble" else "HatchStar",
			BackgroundTransparency = 1,
			AnchorPoint = CENTER,
			Size = UDim2.fromOffset(radius, radius),
			Image = if bubble then BUBBLE else STAR,
			ImageColor3 = if aquatic and i % 3 == 0 then VIOLET elseif i % 5 == 0 then GOLD else color,
			Position = at(function(t)
				local q = clamp((sample(t) - wait) / length)
				local r = size * (0.08 + out(q) * (0.50 + i % 5 * 0.08))
				local x = math.cos(angle) * r
				local y = math.sin(angle) * r * 0.67 + size * (if bubble then -0.35 * q else 0.22 * q ^ 2)
				return point(release + Vector2.new(x, y))
			end),
			ImageTransparency = at(function(t)
				return alpha(t, wait, length - 0.06)
			end),
			ZIndex = 15,
		})
	end
	local layers: { [string]: any } = {
		Burst = e("Frame", {
			Name = "HatchShellBurst",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = at(active),
		}, children),
	}
	if hero then
		local live = p.ChargeAt
		local chargeTime, chargeAge = -math.huge, -1
		local chargeShot = Sequence.shot(-1, track.ceremony)
		local function charge(t: number): (number, Sequence.Shot)
			if t ~= chargeTime then
				chargeTime = t
				local finale = Sequence.finale(track.clicks, track.delay)
				chargeAge = if finale then t - finale else -1
				chargeShot = Sequence.shot(chargeAge, track.ceremony)
			end
			return chargeAge, chargeShot
		end
		local gather = {}
		for i = 1, (if p.Single then 12 else 8) do
			local radius = size * (0.028 + i % 3 * 0.011)
			gather["Mote" .. i] = e("ImageLabel", {
				Name = if aquatic then "HatchGatherBubble" else "HatchGatherSpark",
				BackgroundTransparency = 1,
				AnchorPoint = CENTER,
				Size = UDim2.fromOffset(radius, radius),
				Image = if aquatic then BUBBLE else STAR,
				ImageColor3 = if i % 3 == 0 then (if aquatic then VIOLET else WHITE) else color,
				Position = live(function(t)
					local v, shot = charge(t)
					local a = i * 2.399 + math.min(v, 1.06) * 0.74 + shot.lift * 2.1
					local r = size * (0.52 + i % 4 * 0.055) * (1 - 0.38 * shot.near + 0.10 * shot.lift)
					return point(
						center + Vector2.new(math.cos(a) * r, math.sin(a) * r * 0.66 - shot.lift * size * 0.24)
					)
				end),
				ImageTransparency = live(function(t)
					local v, shot = charge(t)
					return 1 - (0.25 + 0.55 * shot.near) * smooth(v / 0.39)
				end),
				ZIndex = 3,
			})
		end
		layers.Gather = e("Frame", {
			Name = "HatchPressureGather",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = live(function(t)
				local v = charge(t)
				return v > 0 and (p.Age(t) < 0)
			end),
			ZIndex = 1,
		}, gather)
	end
	return e("Frame", {
		Name = "HatchReferenceEffects",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, layers)
end
