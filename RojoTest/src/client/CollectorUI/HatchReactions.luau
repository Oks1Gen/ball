--!strict
-- Normalized distances scale with the pedestal. Timeline starts at colour fill.
local Reactions = {}

export type Pose = { x: number, y: number, tilt: number, sx: number, sy: number, wings: number }

local styles = {
	Dog = "pounce",
	Cat = "bow",
	Bunny = "hops",
	Fox = "bound",
	Dragon = "rise",
	ScarletMushroom = "hops",
	StrawberryCake = "bound",
	AutumnCat = "bow",
	MoonOwl = "flight",
	FlameCat = "stomp",
	Cactus = "pounce",
	Frog = "waddle",
	Watermelon = "stomp",
	AuroraLynx = "bow",
	GreenDragon = "flight",
	Shark = "bow",
	CloudBird = "bound",
	AngelCat = "stomp",
	BlazeBat = "zigzag",
	IceCat = "rise",
	Butterfly = "zigzag",
	MoonCat = "waddle",
	GalaxyCat = "swim",
	CrystalCat = "flight",
	EclipseCat = "rise",
	HoneyBee = "zigzag",
	DawnChick = "hops",
	SunLion = "stomp",
	SkyPegasus = "wings",
	SolarSeraph = "rise",
	ReefJellyfish = "swim",
	AdminDragon = "stomp",
}

function Reactions.style(id: string, ocean: boolean): string
	if ocean and id == "AdminDragon" then
		return "swim"
	end
	return styles[id] or (if ocean then "swim" else "pounce")
end

local function clamp(n: number): number
	return math.clamp(n, 0, 1)
end

local function smooth(n: number): number
	local t = clamp(n)
	return t * t * (3 - 2 * t)
end

local function wave(t: number): number
	return math.sin(math.pi * clamp(t))
end

local BEE = {
	{ 0, 0, 0, 0 },
	{ 0.22, -0.132, -0.080, -10 },
	{ 0.49, 0.147, -0.134, 9 },
	{ 0.73, -0.052, -0.062, -5 },
	{ 1, 0, 0, 0 },
}

function Reactions.pose(style: string, age: number): Pose
	local p: Pose = { x = 0, y = 0, tilt = 0, sx = 1, sy = 1, wings = 0 }
	if age < 0.21 then
		return p
	end
	local u = clamp((age - 0.22) / 0.89)
	if style == "zigzag" then
		u = clamp((age - 0.25) / 0.81)
		for i = 2, #BEE do
			local a, b = BEE[i - 1], BEE[i]
			if u <= b[1] then
				local q = smooth((u - a[1]) / (b[1] - a[1]))
				p.x = a[2] + (b[2] - a[2]) * q
				p.y = a[3] + (b[3] - a[3]) * q
				p.tilt = a[4] + (b[4] - a[4]) * q
				break
			end
		end
	elseif style == "hops" then
		local second = u > 0.42
		local hop = if second then (u - 0.42) / 0.58 else u / 0.42
		local arc = wave(hop)
		p.y = -(if second then 0.132 else 0.062) * arc
		p.x = (if second then 0.034 else -0.026) * arc
		p.tilt = (if second then 8 else -5.7) * arc
		p.sy += 0.075 * arc
		p.sx = 1 / math.sqrt(p.sy)
	elseif style == "stomp" then
		local crouch = wave(u / 0.42)
		local hit = smooth((u - 0.32) / 0.14) * (1 - smooth((u - 0.53) / 0.41))
		p.x = 0.067 * hit
		p.y = -0.037 * wave((u - 0.30) / 0.19)
		p.sx += 0.21 * hit + 0.10 * crouch
		p.sy += 0.12 * hit - 0.15 * crouch
		p.tilt = 5 * crouch - 4.8 * hit
	elseif style == "wings" or style == "flight" then
		p.wings = smooth(u / 0.43)
		p.y = -wave(u) * (if style == "wings" then 0.065 else 0.135)
		p.tilt = 2.5 * math.sin(2 * math.pi * u)
	elseif style == "rise" or style == "swim" then
		u = clamp((age - 0.30) / 1.16)
		local pulse = wave(u)
		if style == "rise" then
			p.y = -0.177 * (if u < 0.48 then smooth(u / 0.48) else 1 - smooth((u - 0.48) / 0.52))
		else
			p.y = -0.17 * pulse ^ 1.75
			p.x = 0.046 * pulse * math.sin(u * 3.9)
			p.sy = 1 - 0.16 * pulse * math.sin(u * 7.04)
			p.sx = 1 / math.sqrt(p.sy)
			p.tilt = 5.3 * pulse * math.sin(u * 6)
		end
	elseif style == "bow" then
		local bow = wave(u) ^ 2
		p.sy -= 0.13 * bow
		p.sx += 0.09 * bow
		p.tilt = -10 * bow
	elseif style == "waddle" then
		p.x = 0.076 * wave(u) * math.sin(math.pi * 4 * u)
		p.y = -0.03 * math.abs(math.sin(math.pi * 3 * u)) * wave(u)
		p.tilt = p.x * 160
	else
		local arc = wave(u) ^ 1.5
		p.x = (if style == "bound" then 0.16 else 0.075) * arc
		p.y = -(if style == "bound" then 0.11 else 0.07) * arc
		p.tilt = 7 * arc
	end
	return p
end

return Reactions
