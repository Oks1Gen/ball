--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- One egg of the clicked reveal: the 3D egg winds up, jumps with a spin around
-- its own axis and lands with a squash; every landing adds cracks, and the
-- light behind it shows the tier revealed so far. Everything reads the stage
-- clock, so the stage owns the only timeline.
local React = require(game.ReplicatedStorage.Packages.React)
local Sequence = require(game.ReplicatedStorage.Shared.Core.HatchSequence)
local Framing = require(script.Parent.PetViewCamera)
local Cracks = require(script.Parent.HatchCracks)
local Shell = require(script.Parent.HatchShell)
local e = React.createElement

local C = Color3.fromRGB
local WHITE = C(255, 255, 255)
local INK = P.Ink
local GLOW = "rbxasset://textures/particles/smoke_main.dds"

local Egg = {}
Egg.TierColors = {
	P.Stone,
	P.Lime,
	P.Blue,
	P.Lilac,
	P.Amber,
	P.Red,
	P.Plasma,
}
-- A stronger tier gets a brighter light.
local GLOW_ALPHA = { 0.85, 0.61, 0.50, 0.41, 0.33, 0.29, 0.26 }
local RAY_ALPHA = { 0.94, 0.84, 0.76, 0.67, 0.52, 0.44, 0.40 }
local RAYS = 8
-- The bottom of every egg model lies this many egg sizes below the centre of
-- its view: the stage stands the egg on its pedestal with it.
Egg.Foot = 0.28

export type Track = {
	clicks: { number },
	plan: { number },
	delay: number,
	frames: { Sequence.Frame },
	stop: number,
	ceremony: Sequence.Ceremony,
	feature: boolean,
	ocean: boolean,
	guaranteed: boolean,
}

type Pose = {
	lift: number,
	sx: number,
	sy: number,
	spin: number,
	tilt: number,
	x: number,
	y: number,
	grow: number,
	white: number,
	alpha: number,
}

local function clamp(x: number): number
	return math.clamp(x, 0, 1)
end
local function smooth(x: number): number
	local q = clamp(x)
	return q * q * (3 - 2 * q)
end
local function pop(t: number): number
	local x = clamp(t) - 1
	return 1 + 2.7 * x * x * x + 1.7 * x * x
end
Egg.clamp, Egg.smooth, Egg.pop = clamp, smooth, pop

-- Moments of the track that follow from its clicks.
function Egg.burst(track: Track): number?
	return Sequence.burst(track.clicks, track.delay, track.ceremony)
end
function Egg.rouletteStart(track: Track): number?
	local burst = Egg.burst(track)
	return burst and burst + Sequence.RouletteDelay
end
function Egg.fill(track: Track): number?
	local start = Egg.rouletteStart(track)
	local hold = if track.ceremony == "quick" or (track.ocean and #track.frames == 1) then 0 else Sequence.Hold
	return start and start + track.stop + hold
end

-- The light colour at `t`: a fresh upgrade blends from the old tier.
function Egg.lightColor(track: Track, t: number): Color3
	local tier, changed, previous = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
	local color = Egg.TierColors[tier]
	if changed and t - changed < 0.22 then
		return Egg.TierColors[previous]:Lerp(color, smooth((t - changed) / 0.22))
	end
	return color
end

-- The latest moment the light flares: an upgrade, the burst or the reveal.
local function flareAt(track: Track, t: number): number?
	local _, changed = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
	local latest = changed
	local burst, fill = Egg.burst(track), Egg.fill(track)
	if fill and t >= fill then
		return fill
	elseif burst and t >= burst then
		return burst
	elseif track.plan[Sequence.Clicks] == 1 then
		local click = track.clicks[Sequence.Clicks]
		local land = click and click + track.delay + Sequence.Jump
		if land and t >= land then
			latest = land
		end
	end
	return latest
end

-- How strongly the latest flare still shines, fading over `fade` seconds.
function Egg.flare(track: Track, t: number, fade: number): number
	local moment = flareAt(track, t)
	return if moment then 1 - smooth((t - moment) / fade) else 0
end

local SETTLE = Sequence.TapTime - Sequence.Jump
local CLICK_LIFT = { 0.18, 0.34, 0.55, 0.30, 0.82 }
local CLICK_TURN = { 0.16, 0.30, 0.70, 0.22 }

local function idleTilt(t: number, landed: number): number
	return math.sin(t * (2.2 + landed * 0.9)) * (3 + landed * 0.8)
end

local function landingSquash(age: number): number
	local q = clamp(age / SETTLE)
	return (1 - q) ^ 2 * math.cos(q * math.pi * 2.6)
end

local function computePose(track: Track, t: number): Pose
	local clicks, delay = track.clicks, track.delay
	local landed = Sequence.landed(clicks, t, delay)
	local pose: Pose = {
		lift = 0,
		sx = 1,
		sy = 1,
		spin = 0,
		-- Idle rock that gets more restless with every crack.
		tilt = idleTilt(t, landed),
		x = 0,
		y = 0,
		grow = 0.88 + 0.12 * pop(t / 0.35),
		white = 0,
		alpha = 1,
	}
	if track.ceremony == "quick" then
		local rise = clamp(t / Sequence.QuickBurst)
		local pulse = math.sin(math.pi * rise)
		pose.lift = 0.30 * pulse
		pose.tilt = 9 * math.sin(rise * math.pi * 2) * pulse
		pose.sx = 1 + 0.13 * pulse
		pose.sy = 1 - 0.13 * pulse
		pose.grow = 1 + 0.06 * rise
		pose.white = rise ^ 2 * 0.62
		pose.alpha = if rise < 1 then 1 else 0
		return pose
	end
	local start, index = nil, 0
	for k = math.min(#clicks, Sequence.Clicks), 1, -1 do
		if clicks[k] + delay <= t then
			start, index = clicks[k] + delay, k
			break
		end
	end
	if start then
		local u = t - start
		local direction = if index % 2 == 0 then -1 else 1
		if u < Sequence.Windup then
			local q = smooth(u / Sequence.Windup)
			-- A buffered click can start while the previous landing is still settling.
			local age = if index > 1 then start - clicks[index - 1] - delay - Sequence.Jump else SETTLE
			local squash = landingSquash(age) * (1 - q)
			pose.sy = 1 - 0.17 * squash - 0.14 * q
			pose.sx = 1 + 0.11 * squash + 0.09 * q
			pose.tilt = idleTilt(start, landed) * smooth(age / SETTLE) * (1 - q)
		elseif u < Sequence.Jump then
			local p = (u - Sequence.Windup) / (Sequence.Jump - Sequence.Windup)
			local release = smooth(p / 0.32)
			local stretch = release * (1 - smooth(p / 0.55))
			local impact = smooth((p - 0.68) / 0.32)
			pose.lift = math.sin(p * math.pi) ^ 2 * CLICK_LIFT[index]
			pose.sy = 1 - 0.14 * (1 - release) + 0.12 * stretch - 0.17 * impact
			pose.sx = 1 + 0.09 * (1 - release) - 0.07 * stretch + 0.11 * impact
			pose.spin = if index == Sequence.Clicks
				then smooth(p) * math.pi * 2 * direction
				else math.sin(p * math.pi) * CLICK_TURN[index] * direction
			pose.tilt = math.sin(p * math.pi) * (5 + index * 2.4) * direction
		elseif u < Sequence.Jump + SETTLE then
			local age = u - Sequence.Jump
			local squash = landingSquash(age)
			pose.sy, pose.sx = 1 - 0.17 * squash, 1 + 0.11 * squash
			pose.tilt *= smooth(age / SETTLE)
		end
	end
	local finale = Sequence.finale(clicks, delay)
	if finale and t >= finale then
		local v = t - finale
		local limit = if track.ceremony == "ocean"
			then Sequence.OceanPause
			elseif track.ceremony == "solar" then Sequence.SolarPause
			else Sequence.Charge
		local clock = math.min(v, limit)
		local charge = clamp(clock / limit)
		local blend = smooth(v / 0.12)
		local motion = blend * smooth((limit - v) / 0.10)
		local wave = math.sin((clock * 1.8 + clock * clock * 0.82) * math.pi * 2)
		pose.tilt = pose.tilt * (1 - blend) + wave * (1 + 5.5 * charge ^ 1.5) * motion
		pose.x = wave * charge ^ 2 * 0.042 * motion
		pose.y = -charge * 0.01
		pose.grow = 1 + 0.09 * charge
		pose.white = charge ^ 1.6 * 0.55
		if track.feature then
			local shot = Sequence.shot(v, track.ceremony)
			local near = shot.near * (1 - shot.retreat)
			pose.y -= 0.022 * near + 0.237 * shot.lift
			pose.x += shot.rock
			pose.tilt += shot.rock * 185
			pose.spin = shot.spin
			pose.grow += 0.17 * near - 0.12 * shot.lift
			pose.white = math.clamp(pose.white + 0.20 * shot.near, 0, 1)
		end
		local burst = Egg.burst(track)
		pose.alpha = if burst and t >= burst then 0 else 1
	end
	return pose
end

function Egg.releaseOffset(track: Track): Vector2
	local burst = Egg.burst(track)
	if not burst then
		return Vector2.zero
	end
	local pose = computePose(track, burst)
	return Vector2.new(pose.x, pose.y + (1 - pose.sy) * Egg.Foot)
end

type Subscribe = ((number) -> ()) -> () -> ()
local INTACT_VIEW_SCALE = 1.12

local function EggView(p: {
	World: number,
	Id: string,
	Color: Color3,
	Track: Track,
	Single: boolean,
	Position: any,
	Size: number,
	Rotation: any,
	Opacity: any,
	Now: () -> number,
	Subscribe: Subscribe,
	Drive: (number) -> Pose,
})
	local ref = React.useRef(nil :: ViewportFrame?)
	local debrisRef = React.useRef(nil :: ViewportFrame?)
	local live = React.useRef(p)
	live.current = p
	local applyPreview = React.useRef(nil :: ((number) -> ())?)
	React.useLayoutEffect(function()
		local viewport = assert(ref.current, "Egg viewport must be mounted")
		local debris = assert(debrisRef.current, "Egg debris viewport must be mounted")
		local refs = require(game.ReplicatedStorage.Shared.WorldRefs)
		local visualId = if p.Id == "AdminEgg" and p.World ~= 2 then "SolarCrown" else p.Id
		local _, _, source = refs.eggStation(refs.world(p.World), visualId)
		local clone = if source then source:Clone() else nil
		local model: Model
		local authored: Model? = nil
		if clone and clone:FindFirstChildWhichIsA("BasePart", true) then
			model = clone
			authored = source
			local aura = model:FindFirstChild("LocalAura")
			if aura and p.World == 3 then
				aura:Destroy()
			end
			local accents = model:FindFirstChild("Accents")
			if accents and accents:IsA("Model") then
				local rest = accents:GetAttribute("HatchRestPivot")
				if typeof(rest) == "CFrame" then
					accents:PivotTo(model:GetPivot() * rest)
				end
			end
		else
			if clone then
				clone:Destroy()
			end
			model = Instance.new("Model")
			local shell = Instance.new("Part")
			shell.Size = Vector3.new(2.2, 3, 2.2)
			shell.Shape = Enum.PartType.Ball
			shell.Color = p.Color
			shell.Material = Enum.Material.SmoothPlastic
			shell.Parent = model
		end
		local cf, size = model:GetBoundingBox()
		if model.PrimaryPart then
			model.PrimaryPart = nil
		end
		model.WorldPivot = cf
		model:PivotTo(CFrame.identity)
		model.Parent = viewport
		local camera = Instance.new("Camera")
		camera.FieldOfView = 34
		camera.Parent = viewport
		viewport.CurrentCamera = camera
		local debrisCamera = Instance.new("Camera")
		debrisCamera.Parent = debris
		debris.CurrentCamera = debrisCamera
		-- The egg viewport stays square even while the stage scales it.
		Framing.fit(camera, size * 1.22, Vector2.one)
		local restingCamera = camera.CFrame
		local angleScale = math.tan(math.rad(camera.FieldOfView / 2))
		local breakupScale = if p.Single then Shell.ViewScale else Shell.TripleViewScale
		local illuminate = Cracks(debris, size)
		local shell = Shell.bind(model, authored, size, p.World, p.Id, p.Track.clicks, p.Single, debris, function()
			local apply = applyPreview.current
			if apply then
				apply(live.current.Now())
			end
		end)
		local lastSpin, lastRatio, lastZoom = math.huge, 0, 0
		local releasedAt: number? = nil
		local function placeCamera(pose: Pose)
			local spin = pose.spin
			local ratio = INTACT_VIEW_SCALE / pose.grow
			local zoom = (pose.sx + pose.sy) * 0.5
			if ratio ~= lastRatio then
				camera.FieldOfView = math.deg(2 * math.atan(angleScale * ratio))
				lastRatio = ratio
			end
			if spin ~= lastSpin or zoom ~= lastZoom then
				camera.CFrame = CFrame.Angles(0, -spin, 0)
					* (CFrame.new(restingCamera.Position / zoom) * restingCamera.Rotation)
				lastSpin, lastZoom = spin, zoom
			end
		end
		local function apply(t: number)
			local current = live.current
			local burst = Egg.burst(current.Track)
			if burst and t >= burst then
				if releasedAt ~= burst then
					local pose = current.Drive(burst)
					local zoom = (pose.sx + pose.sy) * 0.5
					debrisCamera.FieldOfView = math.deg(2 * math.atan(angleScale * breakupScale / pose.grow))
					debrisCamera.CFrame = CFrame.Angles(0, -pose.spin, 0)
						* (CFrame.new(restingCamera.Position / zoom) * restingCamera.Rotation)
					viewport.Visible = false
					releasedAt = burst
				end
				local age = t - burst
				illuminate(1, age)
				debris.Visible = age < Shell.Duration
				shell.draw(age, debrisCamera.CFrame, 0.055, 1)
				return
			end
			if releasedAt then
				shell.draw(-1, debrisCamera.CFrame)
				viewport.Visible = true
				releasedAt = nil
			end
			local pose = current.Drive(t)
			placeCamera(pose)
			local track = current.Track
			local stage = 0
			for _, click in track.clicks do
				stage += smooth((t - click - track.delay - Sequence.Jump) / 0.1)
			end
			if track.ceremony == "quick" then
				stage = Sequence.Clicks * smooth((t - 0.05) / Sequence.QuickBurst)
			end
			local broken = stage > 0 and shell.ready()
			viewport.Visible = not broken
			debris.Visible = broken
			illuminate(stage / Sequence.Clicks, -1)
			if broken then
				debrisCamera.FieldOfView = math.deg(2 * math.atan(angleScale * breakupScale / pose.grow))
				debrisCamera.CFrame = camera.CFrame
				shell.draw(-1, camera.CFrame, 0.055 * stage / Sequence.Clicks, stage / Sequence.Clicks)
			else
				shell.draw(-1, camera.CFrame)
			end
		end
		applyPreview.current = apply
		local disconnect = p.Subscribe(apply)
		return function()
			applyPreview.current = nil
			disconnect()
			shell.destroy()
			model:Destroy()
			camera:Destroy()
			debrisCamera:Destroy()
		end
	end, { p.Id, p.World, p.Single, p.Track.clicks } :: { any })
	React.useLayoutEffect(function()
		local apply = applyPreview.current
		if apply then
			apply(p.Now())
		end
	end)
	local function view(name: string, scale: number, viewportRef: any, visible: boolean, opacity: any)
		local edge = p.Size * scale
		return e("ViewportFrame", {
			ref = viewportRef,
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = visible,
			Position = p.Position,
			Size = UDim2.fromOffset(edge, edge),
			Rotation = p.Rotation,
			BackgroundTransparency = 1,
			ImageTransparency = opacity,
			Ambient = Color3.fromRGB(215, 215, 235),
			LightColor = Color3.new(1, 1, 1),
			LightDirection = Vector3.new(-1, -1, -1),
			ZIndex = 14,
			Active = false,
		})
	end
	local breakupScale = if p.Single then Shell.ViewScale else Shell.TripleViewScale
	return e(React.Fragment, nil, {
		Intact = view("HatchingEgg", INTACT_VIEW_SCALE, ref, true, 0),
		Debris = view("HatchDebrisView", breakupScale, debrisRef, false, p.Opacity),
	})
end

type Props = {
	At: ((number) -> any) -> any,
	Now: () -> number,
	Subscribe: Subscribe,
	Track: Track,
	Center: Vector2,
	Size: number,
	EggId: string,
	World: number,
	Single: boolean,
	ShellColor: Color3,
	JellyCracks: boolean,
}

function Egg.View(p: Props)
	local at, track, size = p.At, p.Track, p.Size
	local cx, cy = p.Center.X, p.Center.Y
	local ground = cy + size * Egg.Foot
	local aquatic = p.JellyCracks
	local cacheT, cache = -math.huge, nil :: Pose?
	local function pose(t: number): Pose
		if t ~= cacheT or cache == nil then
			cacheT, cache = t, computePose(track, t)
		end
		return cache :: Pose
	end
	local function tier(t: number): number
		return (Sequence.tierAt(track.plan, track.clicks, t, track.delay))
	end
	local function flare(t: number): number
		return Egg.flare(track, t, 0.45)
	end
	local function intro(t: number): number
		return smooth(t / 0.3)
	end
	local function auraAnchor(t: number): UDim2
		local q = pose(t)
		return UDim2.fromOffset(cx + q.x * size, cy + q.y * size)
	end
	local tintTime, tint = -math.huge, WHITE
	local function auraColor(t: number): Color3
		if t == tintTime then
			return tint
		end
		tintTime, tint = t, Egg.lightColor(track, t)
		if track.ocean and track.feature then
			local start = Sequence.finale(track.clicks, track.delay)
			if start and t > start then
				local age = t - start
				local current = smooth((age - Sequence.OceanLift) / 0.74)
					* (1 - smooth((age - Sequence.OceanBurst - 0.20) / 0.64))
				local water = P.Lilac:Lerp(P.Cyan, current * 0.82)
				tint = tint:Lerp(water, smooth(age / 0.26))
			end
		end
		return tint
	end
	local children = {}

	-- Light behind the egg.
	children.Glow = e("ImageLabel", {
		Name = "HatchTierGlow",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = at(auraAnchor),
		Image = GLOW,
		ImageColor3 = at(auraColor),
		Size = at(function(t)
			local s = size * 1.55 * (1 + 0.35 * flare(t) + 0.05 * math.sin(t * 3))
			return UDim2.fromOffset(s, s)
		end),
		ImageTransparency = at(function(t)
			return 1 - (1 - GLOW_ALPHA[tier(t)] + 0.3 * flare(t)) * intro(t)
		end),
		ZIndex = 9,
	})
	local rays = {}
	local span = size * 2.2
	for k = 1, RAYS do
		local angle = math.rad(k * 360 / RAYS)
		local length = size * (if k % 2 == 0 then 1.05 else 0.78)
		rays["Ray" .. k] = e("Frame", {
			Name = "HatchTierRay",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(
				0.5 + math.sin(angle) * length / 2 / span,
				0.5 - math.cos(angle) * length / 2 / span
			),
			Size = UDim2.fromOffset(size * (if k % 3 == 0 then 0.075 else 0.048), length),
			Rotation = k * 360 / RAYS,
			BackgroundColor3 = at(auraColor),
			BackgroundTransparency = at(function(t)
				return 1 - (1 - RAY_ALPHA[tier(t)] + 0.25 * flare(t)) * intro(t) * (if aquatic then 0.54 else 1)
			end),
			BorderSizePixel = 0,
			ZIndex = 10,
		}, {
			Fade = e("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.6, 0.35),
					NumberSequenceKeypoint.new(1, 0.15),
				}),
			}),
		})
	end
	children.Rays = e("Frame", {
		Name = "HatchTierRays",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = at(auraAnchor),
		Size = UDim2.fromOffset(span, span),
		Rotation = at(function(t)
			local finale = Sequence.finale(track.clicks, track.delay)
			if finale and track.feature then
				local pause = if track.ocean then Sequence.OceanPause else Sequence.SolarPause
				local age = math.max(0, t - finale)
				local shot = Sequence.shot(age, track.ceremony)
				return (math.min(t, finale) + math.min(age, pause) + math.max(0, age - pause) * 0.13) * 16
					+ shot.spin * 2.4
			end
			return t * 16
		end),
		ZIndex = 10,
	}, rays)
	children.Ring = e("Frame", {
		Name = "HatchUpgradeRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(cx, cy),
		Size = at(function(t)
			local _, changed = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
			local q = if changed then clamp((t - changed) / 0.55) else 1
			local s = size * (0.5 + (1 - (1 - q) ^ 3) * 1.4)
			return UDim2.fromOffset(s, s)
		end),
		ZIndex = 11,
	}, {
		Corner = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Edge = e("UIStroke", {
			Color = at(function(t)
				return Egg.lightColor(track, t)
			end),
			Thickness = at(function(t)
				local _, changed = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
				return if changed then 2 + 6 * (1 - clamp((t - changed) / 0.55)) else 0
			end),
			Transparency = at(function(t)
				local _, changed = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
				return if changed then clamp(0.1 + (t - changed) / 0.55) else 1
			end),
		}),
	})

	-- Shadow and landing dust on the ground.
	children.Shadow = e("ImageLabel", {
		Name = "HatchEggShadow",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(cx, ground),
		Size = at(function(t)
			local q = pose(t)
			local width = size * 0.7 * (1 - q.lift * 0.35) * q.sx * q.grow
			return UDim2.fromOffset(width, width * 0.24)
		end),
		Image = GLOW,
		ImageColor3 = INK,
		ImageTransparency = at(function(t)
			local q = pose(t)
			return 1 - (0.75 - q.lift * 0.3) * q.alpha
		end),
		ZIndex = 12,
	})
	local landingT, landingAge, landingCount = -math.huge, math.huge, 0
	local function sinceLanding(t: number): (number, number)
		if t ~= landingT then
			local count, latest = Sequence.landed(track.clicks, t, track.delay)
			landingT, landingAge, landingCount = t, if latest then t - latest else math.huge, count
		end
		return landingAge, landingCount
	end
	children.Dust = e("Frame", {
		Name = "HatchLandingDust",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(cx, ground),
		Size = at(function(t)
			local q = clamp(sinceLanding(t) / 0.35)
			local width = size * (0.35 + 0.6 * (1 - (1 - q) ^ 2))
			return UDim2.fromOffset(width, width * 0.26)
		end),
		ZIndex = 13,
	}, {
		Corner = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Edge = e("UIStroke", {
			Color = WHITE,
			Thickness = 3,
			Transparency = at(function(t)
				return clamp(0.25 + sinceLanding(t) / 0.35)
			end),
		}),
	})
	local function artPose(t: number): (Pose, number)
		local burst = Egg.burst(track)
		if burst and t >= burst then
			return pose(burst), t - burst
		end
		return pose(t), -1
	end
	local function artPosition(q: Pose): UDim2
		return UDim2.fromOffset(
			math.round(cx + q.x * size),
			math.round(cy + (q.y - q.lift * 0.3 + (1 - q.sy) * Egg.Foot) * size)
		)
	end
	children.Art = e(EggView, {
		Id = p.EggId,
		World = p.World,
		Color = p.ShellColor,
		Track = track,
		Single = p.Single,
		Drive = pose,
		Now = p.Now,
		Subscribe = p.Subscribe,
		Size = size,
		Position = at(function(t)
			local q = artPose(t)
			return artPosition(q)
		end),
		Rotation = at(function(t)
			local q = artPose(t)
			return q.tilt
		end),
		Opacity = at(function(t)
			local _, age = artPose(t)
			return smooth((age - 0.50) / (Shell.Duration - 0.50))
		end),
	})

	-- The charge follows the shell. Cracks are gaps between its 3D cells.
	local eggChildren: { [string]: any } = {
		WhiteGlow = e("ImageLabel", {
			Name = "HatchChargeGlow",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.95),
			Image = GLOW,
			ImageColor3 = WHITE,
			ImageTransparency = at(function(t)
				local q = pose(t)
				return 1 - q.white * q.alpha * 0.95
			end),
			ZIndex = 21,
		}),
	}
	children.Egg = e("Frame", {
		Name = "HatchEggStage",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = at(function(t)
			return pose(t).alpha > 0
		end),
		Position = at(function(t)
			return artPosition(pose(t))
		end),
		Size = at(function(t)
			local s = size * pose(t).grow
			return UDim2.fromOffset(s, s)
		end),
		Rotation = at(function(t)
			return pose(t).tilt
		end),
		ZIndex = 15,
	}, eggChildren)

	-- Upgrade flash and the name of the new tier.
	children.Flash = e("ImageLabel", {
		Name = "HatchUpgradeFlash",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(cx, cy),
		Size = UDim2.fromOffset(size * 1.2, size * 1.2),
		Image = GLOW,
		ImageColor3 = WHITE,
		ImageTransparency = at(function(t)
			local _, changed = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
			return if changed then 1 - (1 - clamp((t - changed) / 0.3)) * 0.75 else 1
		end),
		ZIndex = 23,
	})
	local function popupAge(t: number): number
		local _, changed = Sequence.tierAt(track.plan, track.clicks, t, track.delay)
		local burst = Egg.burst(track)
		local finale = Sequence.finale(track.clicks, track.delay)
		if changed == nil or (burst and t >= burst) or (finale and t >= finale + 0.16) then
			return math.huge
		end
		return t - changed
	end
	local function popupAlpha(t: number): number
		return clamp((popupAge(t) - 0.85) / 0.25)
	end
	children.Popup = e("TextLabel", {
		Name = "HatchTierPopup",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = at(function(t)
			return UDim2.fromOffset(cx, cy - size * 0.64 - clamp(popupAge(t) / 1.1) * size * 0.08)
		end),
		Size = UDim2.fromOffset(size * 1.8, size * 0.24),
		Text = at(function(t)
			return string.upper(Sequence.Tiers[tier(t)]) .. "!"
		end),
		Font = Enum.Font.GothamBlack,
		TextSize = math.floor(math.max(20, size * 0.15)),
		TextColor3 = at(function(t)
			return Egg.TierColors[tier(t)]
		end),
		TextTransparency = at(popupAlpha),
		ZIndex = 26,
	}, {
		Stroke = e("UIStroke", {
			Color = INK,
			Thickness = 3,
			Transparency = at(popupAlpha),
		}),
		Scale = e("UIScale", {
			Scale = at(function(t)
				return math.max(0.05, pop(popupAge(t) / 0.28))
			end),
		}),
	})
	return e("Frame", {
		Name = "HatchEggLayers",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	}, children)
end

return Egg
