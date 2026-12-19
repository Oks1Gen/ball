--!strict
local CollectionService = game:GetService("CollectionService")
local Marketplace = require(script.Parent.Parent.Modules.MarketplaceCatalog)
local MoonwakeDisplay = require(script.Parent.MoonwakePearlDisplay)
local EggPet = require(script.Parent.PremiumEggPet)
local Offers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local Premium = {}
local DISTANCE = 140
local TAU = math.pi * 2
local V = Vector3.new

type Track = {
	node: PVInstance,
	base: CFrame,
	kind: string,
	world: number,
	period: number,
	phase: number,
	travel: Vector3,
	clampIndex: number,
	parts: { BasePart },
	hidden: boolean,
	active: boolean,
	startedAt: number?,
	light: PointLight?,
	moonwake: MoonwakeDisplay.Display?,
	preview: EggPet.Handle?,
}

local function visible(track: Track, show: boolean)
	if track.hidden == not show then
		return
	end
	track.hidden = not show
	for _, part in track.parts do
		part.LocalTransparencyModifier = if show then 0 else 1
	end
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function candyTransparency(track: Track, transparency: number)
	for _, part in track.parts do
		part.Transparency = transparency
	end
end

local function stepCandy(track: Track, seconds: number)
	local startedAt = track.startedAt or seconds
	track.startedAt = startedAt
	local elapsed = (seconds - startedAt) / track.period - track.phase
	if elapsed < 0 then
		return
	end

	local cycle = elapsed % 1
	local entry = math.clamp(cycle / 0.045, 0, 1)
	local lift = 0.35 * 4 * entry * (1 - entry)
	local opacity = smooth(entry) * smooth((1 - cycle) / 0.04)
	track.node:PivotTo(track.base + track.travel * cycle + V(0, lift, 0))
	candyTransparency(track, 1 - opacity)
end

local function solarPressure(cycle: number): (number, number)
	local closing = math.clamp((cycle - 0.50) / 0.43, 0, 1)
	local function recoil(start: number, peak: number, finish: number): number
		return smooth((closing - start) / (peak - start)) * (1 - smooth((closing - peak) / (finish - peak)))
	end
	local rebound = 0.19 * recoil(0.13, 0.26, 0.39) + 0.17 * recoil(0.43, 0.53, 0.65) + 0.11 * recoil(0.71, 0.79, 0.87)
	local open = smooth((cycle - 0.11) / 0.23) * (1 - smooth(closing))
	local strain = smooth(closing / 0.14) * (1 - smooth((closing - 0.79) / 0.21))
	return math.min(1, open + rebound), strain
end

local function step(track: Track, seconds: number)
	if track.kind == "CandyBelt" then
		stepCandy(track, seconds)
		return
	end

	local elapsed = seconds / track.period + track.phase
	local cycle = elapsed % 1
	local a = cycle * TAU
	local base = track.base
	local kind, travel = track.kind, track.travel
	if kind == "Moonwake" and track.node:IsA("Model") then
		track.moonwake = track.moonwake or MoonwakeDisplay.bind(track.node, base)
		if track.moonwake then
			track.moonwake.update(cycle, seconds)
			track.preview = track.preview or EggPet.bind(track.node, true, base.Position)
			if track.preview then
				track.preview.update(
					seconds,
					math.floor(elapsed),
					smooth((cycle - 0.39) / 0.085) * (1 - smooth((cycle - 0.64) / 0.105))
				)
			end
		end
	elseif kind == "Flow" then
		visible(track, cycle > 0.014 and cycle < 0.978)
		track.node:PivotTo(base + travel * cycle)
	elseif kind == "RisingSpark" then
		local opacity = smooth(cycle / 0.14) * (1 - smooth((cycle - 0.45) / 0.55))
		for _, part in track.parts do
			part.LocalTransparencyModifier = 1 - opacity
		end
		track.node:PivotTo((base + travel * cycle) * CFrame.Angles(a * 2, a, a))
	elseif kind == "Roll" then
		track.node:PivotTo(base * CFrame.Angles(0, 0, -a))
	elseif kind == "Orbit" then
		track.node:PivotTo(base + V(math.cos(a) * travel.X, math.sin(a * 2) * travel.Y, math.sin(a) * travel.Z))
	elseif kind == "PulseSlide" then
		track.node:PivotTo(base + travel * (0.5 - 0.5 * math.cos(a)))
	elseif kind == "Equalizer" and track.node:IsA("BasePart") then
		local height = 0.38 + travel.Y * (0.5 + 0.33 * math.sin(a) + 0.17 * math.sin(2 * a + 0.55))
		local size = track.node.Size
		track.node.Size = V(size.X, height, size.Z)
		track.node:PivotTo(base + V(0, (height - travel.X) * 0.5, 0))
	elseif kind == "Bob" then
		track.node:PivotTo((base + travel * math.sin(a)) * CFrame.Angles(0.13 * math.sin(a), a, 0.09 * math.cos(a)))
	else
		local lift = 0.17 * math.sin(a)
		local open, strain = solarPressure(cycle)
		local position = base + V(0, lift, 0)
		if kind == "GoldPanel" then
			local sideways = V(travel.Z, 0, -travel.X).Unit
			local shudder = strain * math.sin(a * 22 + track.clampIndex * 1.48)
			local center = position.Position + travel * open + sideways * (0.064 * shudder) + V(0, 0.031 * shudder, 0)
			position = CFrame.new(center)
				* CFrame.fromAxisAngle(sideways, 0.13 * open + 0.047 * shudder)
				* CFrame.Angles(0, 0.038 * shudder, 0)
				* base.Rotation
			for _, inlay in track.parts do
				inlay.LocalTransparencyModifier = math.clamp(0.49 - 0.37 * open - 0.18 * strain - 0.065 * shudder, 0, 1)
			end
		elseif kind == "SolarCore" or kind == "SolarFlames" then
			local turn = (seconds * 0.44) % TAU
			position *= CFrame.Angles(
				0.12 * math.sin(a),
				turn,
				if kind == "SolarFlames" then 0.17 * math.sin(2 * a) else 0
			)
		end
		track.node:PivotTo(position)
		if kind == "SolarCore" then
			track.preview = track.preview or EggPet.bind(track.node, false, base.Position)
			if track.preview then
				track.preview.update(
					seconds,
					math.floor(elapsed),
					smooth((cycle - 0.245) / 0.09) * (1 - smooth((cycle - 0.55) / 0.12))
				)
			end
		end
		if track.light then
			track.light.Brightness = 0.36 + open * 1.21 + strain * (0.88 + 0.27 * math.sin(a * 12))
		end
	end
end

local function reset(track: Track)
	if track.preview then
		track.preview.destroy()
		track.preview = nil
	end
	if track.moonwake then
		track.moonwake.destroy()
		track.moonwake = nil
	end
	if track.kind == "CandyBelt" then
		candyTransparency(track, 1)
		track.startedAt = nil
		return
	end
	if track.kind == "Equalizer" and track.node:IsA("BasePart") then
		local size = track.node.Size
		track.node.Size = V(size.X, track.travel.X, size.Z)
	end
	if track.kind == "RisingSpark" or track.kind == "GoldPanel" then
		for _, part in track.parts do
			part.LocalTransparencyModifier = if track.kind == "GoldPanel" then 0.49 else 0
		end
	end
	if track.light and track.kind == "SolarCore" then
		track.light.Brightness = 0.36
	end
	visible(track, true)
end

function Premium.mount(context: { progress: () -> any, effects: () -> boolean })
	local motion: { [Instance]: Track } = {}
	local eggs: { [Instance]: BillboardGui } = {}
	local prompts: { [Instance]: ProximityPrompt } = {}
	local connections: { RBXScriptConnection } = {}
	local last = 0
	local lastOffers = 0
	local function observe(tag: string, add: (Instance) -> (), remove: (Instance) -> ())
		table.insert(connections, CollectionService:GetInstanceAddedSignal(tag):Connect(add))
		table.insert(connections, CollectionService:GetInstanceRemovedSignal(tag):Connect(remove))
		for _, node in CollectionService:GetTagged(tag) do
			add(node)
		end
	end
	observe("PremiumOfferMotion", function(node)
		if not node:IsA("PVInstance") then
			return
		end
		local base = node:GetAttribute("MotionOrigin")
		local kind = node:GetAttribute("MotionKind")
		local world = node:GetAttribute("MotionWorld")
		local period = node:GetAttribute("MotionPeriod")
		local phase = node:GetAttribute("MotionPhase")
		local travel = node:GetAttribute("MotionTravel")
		if
			typeof(base) ~= "CFrame"
			or type(kind) ~= "string"
			or type(world) ~= "number"
			or type(period) ~= "number"
			or period <= 0
		then
			return
		end
		local parts: { BasePart } = {}
		if kind == "GoldPanel" then
			for _, item in node:GetDescendants() do
				if item:IsA("BasePart") and item:GetAttribute("SolarFiligree") == true then
					table.insert(parts, item)
				end
			end
		elseif kind == "Flow" or kind == "CandyBelt" or kind == "RisingSpark" then
			if node:IsA("BasePart") then
				table.insert(parts, node)
			else
				for _, item in node:GetDescendants() do
					if item:IsA("BasePart") then
						table.insert(parts, item)
					end
				end
			end
		end
		motion[node] = {
			node = node,
			base = base,
			kind = kind,
			world = world,
			period = period,
			phase = if type(phase) == "number" then phase else 0,
			travel = if typeof(travel) == "Vector3" then travel else Vector3.zero,
			clampIndex = (node:GetAttribute("ClampIndex") :: number?) or 0,
			parts = parts,
			hidden = false,
			active = false,
			light = node:FindFirstChildWhichIsA("PointLight"),
		}
	end, function(node)
		local track = motion[node]
		if track then
			if track.kind == "CandyBelt" or track.kind == "Moonwake" or track.kind == "SolarCore" then
				reset(track)
			else
				visible(track, true)
			end
		end
		motion[node] = nil
	end)
	observe("PremiumEggSign", function(node)
		if node:IsA("BillboardGui") then
			local key = node:GetAttribute("PremiumOffer")
			if key == "GildedSunVault" or key == "MoonwakePearl" then
				-- Leave room for the silhouette between the lid and the price.
				node.StudsOffset = Vector3.yAxis * (if key == "MoonwakePearl" then 3.8 else 3.1)
			end
			eggs[node] = node
		end
	end, function(node)
		eggs[node] = nil
	end)
	observe("PremiumPurchasePrompt", function(node)
		if node:IsA("ProximityPrompt") then
			prompts[node] = node
			node.Enabled = false
		end
	end, function(node)
		prompts[node] = nil
	end)

	local function frame(now: number)
		if now - last < 1 / 30 then
			return
		end
		last = now
		local data = context.progress()
		if now - lastOffers >= 0.30 then
			lastOffers = now
			for _, gui in eggs do
				local key = gui:GetAttribute("PremiumOffer")
				local price = gui:FindFirstChild("Price")
				if type(key) == "string" and price and price:IsA("TextLabel") then
					price.Text = if Marketplace.available(key) then Marketplace.label(key) .. " ROBUX" else "OFF SALE"
				end
			end
			for _, prompt in prompts do
				local key = prompt:GetAttribute("PremiumOffer")
				prompt.Enabled = data ~= nil
					and prompt:GetAttribute("PremiumWorld") == data.world
					and type(key) == "string"
					and not Offers.Eggs[key]
					and Marketplace.available(key)
					and (not data.perks or data.perks[key] ~= true)
			end
		end
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local animate = context.effects()
		local seconds = workspace:GetServerTimeNow()
		local cameraPosition = camera.CFrame.Position
		for _, track in motion do
			local keepPhase = track.kind == "Flow"
			local moonwake = track.kind == "Moonwake"
			local range = if moonwake then 80 else DISTANCE
			local nearby = track.node:IsDescendantOf(workspace)
				and (track.base.Position - cameraPosition).Magnitude <= range
			if nearby and animate then
				step(track, seconds)
				track.active = true
			elseif track.active and (nearby or track.kind == "CandyBelt" or moonwake or track.kind == "SolarCore") then
				reset(track)
				if not keepPhase and not moonwake then
					track.node:PivotTo(track.base)
				end
				track.active = false
			end
		end
	end

	local function destroy()
		for _, connection in connections do
			connection:Disconnect()
		end
		for _, track in motion do
			reset(track)
			if track.kind ~= "Moonwake" then
				track.node:PivotTo(
					if track.kind == "Flow" then track.base + track.travel * (track.phase % 1) else track.base
				)
			end
		end
	end

	return { frame = frame, destroy = destroy }
end

return Premium
