--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Shared = game.ReplicatedStorage.Shared
local Sequence = require(Shared.Core.HatchSequence)
local Paid = require(Shared.Core.PaidRewards)
local Config = require(Shared.GameConfig)
local Refs = require(Shared.WorldRefs)
local Steps = require(script.Parent.HatchSteps)
local Themes = require(script.Parent.HatchThemes)
local Set = require(script.Parent.HatchSet)
local Atmosphere = require(script.Parent.HatchAtmosphere)
local PetPreload = require(script.Parent.Parent.Modules.PetPreload)
local Performer = require(script.Parent.HatchPerformer)

local Roulette = require(script.Parent.HatchRoulette)
local Sound = require(script.Parent.HatchSound)
local Score = require(script.Parent.HatchScore)
local Counter = require(script.Parent.HatchCounter)
local e = React.createElement
local pulse = Themes.pulse
local sin = math.sin
local Cinema = {}
type Scene = {
	world: number,
	id: string,
	theme: Themes.Theme,
	source: Model,
	sorted: { any },
	odds: { string },
	rank: number,
	chances: { [string]: string },
}
local function selection(p: any): Scene?
	local pets = p.Hatched
	if #pets ~= 1 and #pets ~= 3 then
		return nil
	end
	local world = pets[1].sourceWorld or (p.Data and p.Data.world) or 1
	local id = Roulette.eggOf(pets[1]) or pets[1].eggId or p.EggId
	if not id then
		return nil
	end
	local theme = Themes.get(world, id)
	if not theme then
		return nil
	end
	local pool = Config.eggPets(id, world)
	for _, pet in pets do
		if Paid.isPaid(pet.id) or (pet.sourceWorld or world) ~= world or not Config.find(pool, pet.id) then
			return nil
		end
	end
	local cache = Shared:FindFirstChild("HatchVisuals")
	local cached = cache and cache:FindFirstChild(tostring(world) .. "_" .. id)
	local model: Model? = nil
	if cached and cached:IsA("Model") then
		model = cached
	else
		local _, _, station = Refs.eggStation(Refs.world(world), id)
		model = station
	end
	if not model or not model:FindFirstChildWhichIsA("BasePart", true) then
		return nil
	end
	local sorted = table.clone(pets)
	table.sort(sorted, function(a: any, b: any)
		local r1, r2 = Sequence.tierOf(a.rarity), Sequence.tierOf(b.rarity)
		if r1 == r2 then
			return a.boost < b.boost
		end
		return r1 < r2
	end)
	local best = sorted[#sorted]
	local rank = Sequence.tierOf(best.rarity)
	local total = 0
	for _, def in pool do
		total += def.weight or 1
	end
	local chances, odds, weights = {}, {}, {}
	for _, def in pool do
		local k = Sequence.tierOf(def.rarity)
		weights[k] = (weights[k] or 0) + (def.weight or 1)
		chances[def.id] = if p.PaidRandomRestricted or #pool == 1
			then "Guaranteed"
			else Steps.odds(def.weight or 1, total)
	end
	if not p.PaidRandomRestricted and #pool > 1 then
		for k, weight in weights do
			odds[k] = Steps.odds(weight, total)
		end
	end
	return {
		world = world,
		id = id,
		source = model,
		theme = theme,
		sorted = sorted,
		rank = rank,
		chances = chances,
		odds = odds,
	}
end
Cinema.selection = selection
local function build(parent: Frame, scene: Scene)
	local triple = #scene.sorted == 3
	local camera = Set.build(parent, scene.theme, triple)
	local atmosphere = Atmosphere(parent, scene.theme, scene.theme.accent, { feature = false, peak = 2 })
	local shade = Performer.frame(parent, "Shade", 3, Color3.fromHex("09112B"))
	shade.Position, shade.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
	local prompt = Performer.label(parent, "Hint", 18)
	local counter = Counter.new(parent, scene.odds)
	local poses = {}
	local key: { number } = {}
	for i, pet in scene.sorted do
		local side = if i == #scene.sorted then 0 elseif i == 1 then -1 else 1
		poses[i] = Performer.new(parent, scene, pet, side, key, scene.chances[pet.id])
	end
	local last = -1
	local beat = Score.revealDelay(scene.rank)
	return function(s: Steps.State, w: number, h: number)
		local t = s.time
		local k = Steps.tier(s)
		local elapsed = t - (s.hits[#s.hits] or 0)
		local age = Steps.age(s, scene.rank)
		local impact = pulse(elapsed, 0, 0.24) + pulse(age, -0.025, 0.16) + pulse(age, beat - 0.04, 0.16)
		local focus = 0.34 + 0.09 * math.min(k, 5) + 0.19 * pulse(age, 0, beat)
		local target = Vector3.new(0.027 * impact * sin(t * 63), 1.93 + 0.04 * impact * sin(t * 50), 0)
		camera.CFrame = CFrame.lookAt(
			target + Vector3.new(0.21 * sin(t * 0.71), 1.05, 13.45 - 0.48 * impact - 0.42 * focus),
			target
		)
		if t - last >= 1 / 31 then
			atmosphere(t, w, h, focus, impact)
			last = t
		end
		shade.BackgroundTransparency = 0.77 - 0.31 * focus
		for _, pose in poses do
			pose(s, w, h, age)
		end
		counter(k, elapsed, age, beat, w, h)
		prompt(
			if triple then "Tap to hatch  ×3" else "Tap to hatch",
			w * 0.5,
			h * 0.90,
			h * (0.044 + 0.003 * sin(4 * t)),
			Color3.new(1, 1, 1),
			if #s.hits < s.limit then 1 else 0,
			w * 0.7
		)
		return age >= beat + 0.47
	end
end
function Cinema.View(props: any)
	local p, scene = props.Stage, props.Scene
	local bleed: Vector2 = p.Bleed or Vector2.zero
	local w, h = math.ceil(p.Width + bleed.X * 2) + 1, math.ceil(p.Height + bleed.Y) + 1
	local host = React.useRef(nil :: Frame?)
	local fixed = p.PreviewTime ~= nil or p.Reduced == true
	local done, setDone = React.useBinding(false)
	local state = React.useMemo(function()
		local s = Steps.new(scene.rank)
		if fixed then
			local untilTime = if p.Reduced then 20 else p.PreviewTime
			for i = 1, s.limit do
				if i * 0.72 > untilTime then
					break
				end
				s.time = i * 0.72
				Steps.press(s)
			end
			s.time = untilTime
		end
		return s
	end, { scene, p.Reduced == true, p.PreviewTime or false } :: { any })
	local onTap = React.useRef(nil :: (() -> ())?)
	local function tap()
		if onTap.current then
			onTap.current()
		end
	end
	React.useEffect(function()
		if p.Active == false then
			return function() end
		end
		local canvas = Instance.new("Frame")
		canvas.Name = scene.theme.name .. " Hatch"
		canvas.Position = UDim2.fromOffset(-bleed.X, -bleed.Y)
		canvas.Size = UDim2.fromOffset(w, h)
		canvas.BackgroundColor3 = Color3.new(1, 1, 1)
		canvas.BorderSizePixel = 0
		canvas.Parent = assert(host.current)
		for _, pet in scene.sorted do
			local def = Config.pet(pet.id)
			PetPreload.reward((def and def.visual) or pet.id)
		end
		local draw = build(canvas, scene)
		local audio = if fixed then nil else Sound.new()
		local ready = draw(state, w, h)
		setDone(ready)
		local connection: RBXScriptConnection? = nil
		local keys: RBXScriptConnection? = nil
		if audio then
			local beat = Score.revealDelay(scene.rank)
			local function press()
				if Steps.press(state) then
					local n = #state.hits
					audio.play(Score.crack(n), 0.9 + 0.08 * n, "Upgrade")
					audio.play("Press", 0.94 + 0.08 * n)
					if n == state.limit then
						audio.play("Spin", 1.14)
					end
				end
			end
			onTap.current = press
			keys = Input.InputBegan:Connect(function(key, processed)
				if
					(not processed and key.KeyCode == Enum.KeyCode.E)
					or key.KeyCode == Enum.KeyCode.ButtonX
					or key.KeyCode == Enum.KeyCode.ButtonA
				then
					press()
				end
			end)
			local pending = 0
			connection = Run.PreRender:Connect(function(dt)
				pending += Sequence.visualDelta(dt)
				if ready and pending < 1 / 31 then
					return
				end
				local before = Steps.age(state, state.limit)
				local n = #state.hits
				local elapsed = state.time - (state.hits[n] or 0)
				local sideSplit = false
				for i = 1, #scene.sorted - 1 do
					local rank = Sequence.tierOf(scene.sorted[i].rarity)
					if rank < state.limit and Steps.age(state, rank) < 0 then
						if Steps.age(state, rank, pending) >= 0 then
							sideSplit = true
						end
					end
				end
				state.time += pending
				local age = Steps.age(state, state.limit)
				if sideSplit then
					audio.play("SideSplit")
				end
				if n > 0 and n < state.limit and elapsed < 0.24 and elapsed + pending >= 0.24 then
					audio.play("CountTick", 0.85 + 0.22 * n)
				end
				if before < 0 and age >= 0 then
					audio.play("Split", 1, "Burst")
				end
				if before < beat and age >= beat then
					audio.play("Reward", 1)
				end
				pending = 0
				if draw(state, w, h) and not ready then
					ready = true
					setDone(true)
					task.defer(Set.warm, scene.theme)
				end
			end)
		end
		return function()
			onTap.current = nil
			if connection then
				connection:Disconnect()
			end
			if keys then
				keys:Disconnect()
			end
			if audio then
				audio.destroy()
			end
			canvas:Destroy()
		end
	end, { w, h, bleed.X, bleed.Y, p.Active ~= false, state } :: { any })
	local children = props.Controls(p, done)
	children.Canvas = e("Frame", { ref = host, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	if not fixed then
		children.Tap = e("TextButton", {
			Name = "HatchTapArea",
			Text = "",
			Active = true,
			AutoButtonColor = false,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 30,
			Visible = done:map(function(value: boolean)
				return not value
			end),
			[React.Event.Activated] = function(_, input)
				if input.KeyCode ~= Enum.KeyCode.ButtonA then
					tap()
				end
			end,
		})
	end
	return e(
		"Frame",
		{ Name = "HatchPresentation", Size = UDim2.fromOffset(p.Width, p.Height), BackgroundTransparency = 1 },
		children
	)
end
return Cinema
