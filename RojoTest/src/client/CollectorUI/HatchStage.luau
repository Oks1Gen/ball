--!strict
-- Clicked egg reveal. The pets arrive already rolled by the server: five clicks
-- crack the egg and reveal its rarity tier by tier, the egg shakes and bursts,
-- and black silhouettes of the egg's pets stop on the granted one.
local React = require(game.ReplicatedStorage.Packages.React)
local Run = game:GetService("RunService")
local UserInput = game:GetService("UserInputService")
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Sequence = require(game.ReplicatedStorage.Shared.Core.HatchSequence)
local OceanCatalog = require(game.ReplicatedStorage.Shared.OceanEggCatalog)
local U = require(script.Parent.Components)
local T = require(script.Parent.Theme)
local HatchEffects = require(script.Parent.HatchEffects)
local HatchSound = require(script.Parent.HatchSound)
local Score = require(script.Parent.HatchScore)
local Media = require(script.Parent.HatchMedia)
local Egg = require(script.Parent.HatchEgg)
local Roulette = require(script.Parent.HatchRoulette)
local Scenery = require(script.Parent.HatchScenery)
local Presentation = require(script.Parent.Parent.Modules.UiPresentation)
local PaidRewards = require(game.ReplicatedStorage.Shared.Core.PaidRewards)
local Cinema = require(script.Parent.HatchCinema)
local e = React.createElement

type Pet = {
	uid: string,
	id: string,
	name: string,
	rarity: string,
	boost: number,
	eggId: string?,
	sourceWorld: number?,
	fresh: boolean?,
	owned: number?,
}
type Props = {
	Active: boolean?,
	Width: number,
	Height: number,
	Hatched: { Pet },
	EggId: string?,
	Data: { world: number, wins: number? }?,
	Inventory: { pets: { any } }?,
	-- Open again sends the same hatch; the reply replaces this stage.
	Request: ((string, any?, any?) -> ())?,
	Busy: boolean?,
	PaidRandomRestricted: boolean?,
	RepeatHatch: boolean?,
	Variant: number?,
	-- Offline capture: a fixed clock with synthetic clicks.
	PreviewTime: number?,
	Reduced: boolean?,
	Close: () -> (),
}
type EggEntry = {
	pet: Pet,
	pool: { any },
	final: number,
	eggId: string,
	tier: number,
	track: Egg.Track,
}
type Cue = { at: number, name: string, speed: number?, haptic: string? }
type Session = {
	time: number,
	quick: boolean,
	clicks: { number },
	pressed: { number },
	eggs: { EggEntry },
	cues: { Cue },
	nextCue: number,
	featured: EggEntry?,
}

-- Effects=false and the capture show the end state of the synthetic clicks.
local SETTLED = 1000
local INK = T.Outline

local function finishedAt(session: Session): number?
	local latest = 0
	for _, entry in session.eggs do
		local fill = Egg.fill(entry.track)
		if fill == nil then
			return nil
		end
		latest = math.max(latest, fill + 0.57)
	end
	return latest
end

local function schedule(session: Session, click: number)
	local function cue(moment: number?, name: string, speed: number?, haptic: string?)
		if moment then
			table.insert(session.cues, { at = moment, name = name, speed = speed, haptic = haptic })
		end
	end
	local index = #session.clicks
	local lead = session.featured or session.eggs[1]
	if not lead then
		return
	end
	local track = lead.track
	local land = if session.quick then 0.05 else click + Sequence.Jump + track.delay
	cue(land, Score.crack(index), 1, "Land")
	if not session.quick and index < Sequence.Clicks then
		return
	end
	local shaking = Sequence.finale(session.clicks, track.delay)
	if shaking then
		local duration = if track.feature
			then (if track.ocean then Sequence.OceanPause else Sequence.SolarPause)
			else Sequence.Charge
		-- The shell rocks faster until it freezes. Leave room for the break.
		cue(shaking + duration * 0.32, "Crack3", 1)
		cue(shaking + duration * 0.70, "Crack1", 1)
	end
	cue(Egg.burst(track), "Split", 1, "Burst")
	local start = Egg.rouletteStart(track)
	if start and #track.frames > 1 then
		cue(start, "Spin", 1)
	end
	cue(Egg.fill(track), "Reward", 1, "Upgrade")
	for _, other in session.eggs do
		if lead.track.feature and not other.track.feature then
			cue(Egg.burst(other.track), "SideSplit", 1)
			break
		end
	end
	table.sort(session.cues, function(a, b)
		return a.at < b.at
	end)
end

-- The same hatch once more: the egg of the pets, their count and the price,
-- or nil when the player cannot pay, has no room or the pets came from no egg.
local function againOf(p: Props): { egg: string, count: number, cost: number }?
	local eggs = p.Hatched
	local count = #eggs
	if count ~= 1 and count ~= 3 then
		return nil
	end
	local eggId = Roulette.eggOf(eggs[1])
	for _, entry in eggs do
		if Roulette.eggOf(entry) ~= eggId then
			return nil
		end
	end
	local data = p.Data
	if not data or data.wins == nil then
		return nil
	end
	if eggs[1].sourceWorld and eggs[1].sourceWorld ~= data.world then
		return nil
	end
	local egg = eggId and Config.find(Config.eggsForWorld(data.world), eggId)
	if not egg then
		return nil
	end
	local cost = Config.eggCost(egg, data.world) * count
	local pets = if p.Inventory then #p.Inventory.pets else 0
	if
		data.wins < cost
		or pets + count > 60
		or not Config.Balance.shopUnlocked(data, Config.eggRequiredDistance(egg.id))
	then
		return nil
	end
	return { egg = egg.id, count = count, cost = cost }
end

local function TapHint(p: { At: ((number) -> any) -> any, Session: Session, Width: number, Height: number })
	local at, session = p.At, p.Session
	local function idle(t: number): number
		local last = session.clicks[#session.clicks]
		return t - (if last then last + Sequence.Jump else 0)
	end
	local function alpha(t: number): number
		local last = session.clicks[Sequence.Clicks]
		return if last
			then math.max(1 - Egg.smooth((t - 0.3) / 0.3), Egg.smooth((t - last - Sequence.Jump) / 0.18))
			else 1 - Egg.smooth((t - 0.3) / 0.3)
	end
	local pips = {}
	local gap, pip = 10, 14
	local rowWidth = Sequence.Clicks * pip + (Sequence.Clicks - 1) * gap
	for k = 1, Sequence.Clicks do
		pips["Pip" .. k] = e("Frame", {
			Name = "HatchClickPip",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(
				math.floor((p.Width - rowWidth) / 2) + (k - 1) * (pip + gap) + pip / 2,
				p.Height - 16
			),
			Size = at(function(t)
				local click = session.pressed[k]
				local s = pip * (if click and t >= click then Egg.pop((t - click) / 0.2) else 0.8)
				return UDim2.fromOffset(s, s)
			end),
			BackgroundColor3 = at(function(t)
				local click = session.pressed[k]
				return if click and t >= click then T.Gold else T.Slot
			end),
			BackgroundTransparency = at(alpha),
			BorderSizePixel = 0,
			ZIndex = 27,
		}, {
			Corner = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Edge = e("UIStroke", { Color = INK, Thickness = 2, Transparency = at(alpha) }),
		})
	end
	pips.Text = e("TextLabel", {
		Name = "HatchTapHint",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(p.Width / 2, p.Height - 46),
		Size = UDim2.fromOffset(p.Width - 20, 30),
		Text = at(function(t)
			local last = session.pressed[Sequence.Clicks]
			return if last and t >= last then "Opening…" else Presentation.hatchHint()
		end),
		Font = Enum.Font.GothamBlack,
		TextSize = 22,
		TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = at(alpha),
		ZIndex = 27,
	}, {
		Stroke = e("UIStroke", { Color = INK, Thickness = 2, Transparency = at(alpha) }),
		-- The hint pulses harder while the player waits.
		Scale = e("UIScale", {
			Scale = at(function(t)
				local strength = if idle(t) > 2.5 then 0.08 else 0.03
				return 1 + math.sin(t * 6) * strength
			end),
		}),
	})
	return e(
		"Frame",
		{ Name = "HatchTapProgress", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 4 },
		pips
	)
end

local function controls(p: Props, visible: any)
	local w, h = p.Width, p.Height
	local children: { [string]: any } = {}
	-- Open again: the same egg and count, shown only when the player can pay
	-- for it and has room for the pets.
	local again = againOf(p)
	local request = p.Request
	local againWidth = 300
	local rowLeft = math.floor((w - (if again and request then 240 + 16 + againWidth else 240)) / 2)
	if again and request then
		children.Again = e("Frame", {
			Name = "HatchOpenAgain",
			Size = UDim2.fromOffset(againWidth, 46),
			Position = UDim2.fromOffset(rowLeft + 240 + 16, h - 78),
			BackgroundTransparency = 1,
			Visible = visible,
			ZIndex = 20,
		}, {
			Button = e(U.Button, {
				Name = "OpenAgain",
				Text = "Open again / " .. Config.format(again.cost) .. " Wins",
				Size = UDim2.fromOffset(againWidth, 46),
				Position = UDim2.fromOffset(0, 0),
				Color = T.Colors.Eggs,
				OnActivated = function()
					request("Hatch", again.egg, again.count)
				end,
				Disabled = p.Busy == true,
			}),
		})
	end
	children.Continue = e("Frame", {
		Name = "HatchContinue",
		Size = UDim2.fromOffset(240, 46),
		Position = UDim2.fromOffset(rowLeft, h - 78),
		BackgroundTransparency = 1,
		Visible = visible,
		ZIndex = 20,
	}, {
		Button = e(U.Button, {
			Name = "Continue",
			Text = "Continue",
			Size = UDim2.fromOffset(240, 46),
			Position = UDim2.fromOffset(0, 0),
			Color = T.Colors.Pets,
			OnActivated = p.Close,
			Disabled = false,
		}),
	})
	return children
end

local function classic(p: Props)
	local fixed = p.PreviewTime ~= nil or p.Reduced == true
	local world = p.Data and p.Data.world or 1
	local ocean = world == 2
	local atlasReady, setAtlasReady = React.useState(Media.atlasReady)
	local hasAtlas = atlasReady or Media.atlasReady()
	React.useEffect(function()
		return Media.preloadAtlas(setAtlasReady)
	end, {})
	local session: Session = React.useMemo(
		function()
			local random = if fixed then Random.new(7) else Random.new()
			local function roll(): number
				return random:NextNumber()
			end
			local hasFeature = false
			for _, pet in p.Hatched do
				hasFeature = hasFeature or Sequence.tierOf(pet.rarity) >= Sequence.EpicTier
			end
			local quick = p.RepeatHatch == true and not hasFeature
			local clicks = if quick then { 0 } elseif fixed then table.clone(Sequence.PreviewClicks) else {}
			local eggs: { EggEntry } = {}
			local featured: EggEntry?
			local featureCount = 0
			for i, pet in p.Hatched do
				local pool, final, eggId = Roulette.pool(pet, p.EggId or "Common")
				local admin = PaidRewards.isPaid(pet.id)
				local guaranteed = admin or p.PaidRandomRestricted == true or #pool == 1
				if quick or p.Reduced or p.PaidRandomRestricted or admin then
					-- Guaranteed regional rewards never suggest other random outcomes.
					pool, final = { pool[final] }, 1
				end
				local tier = Sequence.tierOf(pet.rarity)
				local feature = tier >= Sequence.EpicTier
				local ceremony: Sequence.Ceremony = if quick
					then "quick"
					elseif feature then (if ocean then "ocean" else "solar")
					else "standard"
				local delay = if feature then featureCount * Sequence.EggDelay else 0
				local baseSpin = if quick
					then Sequence.QuickSpin
					elseif ocean and #pool == 1 then Sequence.OceanStop
					else Sequence.Spin
				local frames, stop = Sequence.roulette(#pool, final, baseSpin, roll)
				if feature then
					featureCount += 1
				end
				eggs[i] = {
					pet = pet,
					pool = pool,
					final = final,
					eggId = eggId,
					tier = tier,
					track = {
						clicks = clicks,
						plan = Sequence.plan(tier, roll),
						delay = delay,
						frames = frames,
						stop = stop,
						ceremony = ceremony,
						feature = feature,
						ocean = ocean,
						guaranteed = guaranteed,
					},
				}
				if feature and (not featured or tier > featured.tier) then
					featured = eggs[i]
				end
			end
			local prepared: Session = {
				time = 0,
				quick = quick,
				clicks = clicks,
				pressed = table.clone(clicks),
				eggs = eggs,
				cues = {},
				nextCue = 1,
				featured = featured,
			}
			return prepared
		end,
		{
			p.Hatched,
			p.EggId or "",
			p.PreviewTime ~= nil,
			p.Reduced == true,
			p.PaidRandomRestricted == true,
			world,
			p.RepeatHatch == true,
		} :: { any }
	)
	local function now(): number
		if p.PreviewTime ~= nil then
			return p.PreviewTime
		end
		return if p.Reduced then SETTLED else session.time
	end
	local eggUpdates = React.useMemo(function()
		return {} :: { [(number) -> ()]: boolean }
	end, {})
	local subscribe = React.useCallback(function(update: (number) -> ())
		eggUpdates[update] = true
		return function()
			eggUpdates[update] = nil
		end
	end, { eggUpdates })
	local time, setTime = React.useBinding(0)
	local revealTime, setRevealTime = React.useBinding(-1)
	local hover, setHover = React.useBinding(0)
	local sound = React.useRef(nil :: typeof(HatchSound.new())?)
	React.useEffect(function()
		if fixed or p.Active == false then
			return
		end
		setHover(0)
		setTime(now())
		setRevealTime(-1)
		local audio = HatchSound.new()
		sound.current = audio
		if session.quick then
			table.clear(session.cues)
			session.nextCue = 1
			schedule(session, 0)
		end
		local holding, idleTime, credit = false, 0, 0
		local connection = Run.PreRender:Connect(function(delta)
			if holding then
				idleTime += math.min(delta, 0.1)
				credit += delta
				if credit >= 1 / 30 - 0.0001 then
					credit = math.clamp(credit - 1 / 30, 0, 1 / 30)
					setHover(idleTime)
				end
				return
			end
			local t = session.time + Sequence.visualDelta(delta)
			session.time = t
			for update in eggUpdates do
				update(t)
			end
			setTime(t)
			-- Leave the hidden burst and roulette bindings idle during the clicks.
			-- The burst flash begins a fraction of a second before the shell breaks.
			for _, entry in session.eggs do
				local burst = Egg.burst(entry.track)
				if burst and t >= burst - 0.08 then
					setRevealTime(t)
					break
				end
			end
			local event = session.cues[session.nextCue]
			while event and event.at <= t do
				audio.play(event.name, event.speed, event.haptic)
				session.nextCue += 1
				event = session.cues[session.nextCue]
			end
			local finished = finishedAt(session)
			-- Freeze the roulette, labels and cues. Only the granted portraits float.
			holding = finished ~= nil and t > finished + 1.5
		end)
		return function()
			connection:Disconnect()
			sound.current = nil
			audio.destroy()
		end
	end, { session, p.Active ~= false } :: { any })
	local function tap()
		if fixed or session.quick then
			return
		end
		local pressedAt = now()
		local startAt = Sequence.accept(session.clicks, pressedAt)
		if startAt then
			table.insert(session.clicks, startAt)
			table.insert(session.pressed, pressedAt)
			local audio = sound.current
			if audio then
				audio.play("Press")
			end
			schedule(session, startAt)
		end
	end
	React.useEffect(function()
		if fixed or session.quick then
			return
		end
		local connection = UserInput.InputBegan:Connect(function(input, processed)
			local key = input.KeyCode
			-- E typed into the chat is not a click; the gamepad has no text box.
			local keyboard = key == Enum.KeyCode.E and not processed
			if keyboard or key == Enum.KeyCode.ButtonA or key == Enum.KeyCode.ButtonX then
				tap()
			end
		end)
		return function()
			connection:Disconnect()
		end
	end, { session } :: { any })
	local function at(fn: (number) -> any): any
		if fixed then
			return fn(now())
		end
		return time:map(fn)
	end
	local function atReveal(fn: (number) -> any): any
		if fixed then
			return fn(now())
		end
		return revealTime:map(fn)
	end

	local w, h = p.Width, p.Height
	local count = math.max(1, #session.eggs)
	-- The eggs of a triple stand side by side on their own pedestals, close
	-- enough to share the plaza on a wide screen.
	local spacing = math.min((w - 16) / count, h * (if count == 1 then 0.69 else 0.52))
	local eggSize =
		math.round(math.min(spacing * (if count == 1 then 0.9 else 0.72), h * (if count == 1 then 0.61 else 0.42)))
	local groundY = math.round(h * (if count == 1 then 0.72 else 0.7))
	local spots: { Scenery.Spot } = {}
	for i = 1, count do
		spots[i] = { x = math.round(w / 2 + (i - (count + 1) / 2) * spacing), y = groundY, size = eggSize }
	end
	-- The garden follows the light of every egg; effects off keeps it still.
	local lights: { Scenery.Light }? = nil
	if not p.Reduced then
		local list: { Scenery.Light } = {}
		for i, entry in session.eggs do
			local track = entry.track
			list[i] = {
				color = function(t: number): Color3
					return Egg.lightColor(track, t)
				end,
				tier = function(t: number): number
					return (Sequence.tierAt(track.plan, track.clicks, t, track.delay))
				end,
				flare = function(t: number): number
					return Egg.flare(track, t, 1)
				end,
				epic = function(t: number): number
					local moment = Sequence.reached(track.plan, track.clicks, track.delay, Sequence.EpicTier)
					return if moment then Egg.smooth((t - moment) / 0.6) else 0
				end,
			}
		end
		lights = list
	end
	local children: { [string]: any } = {
		Scenery = e(Scenery.View, {
			At = at,
			Now = now,
			Width = w,
			Height = h,
			Spots = spots,
			Lights = lights,
			Ocean = ocean,
			Subscribe = subscribe,
			PreviewTime = p.PreviewTime,
		}),
	}
	local overlays: { [string]: any } = {}
	for i, entry in session.eggs do
		local foot = Vector2.new(spots[i].x, groundY)
		local eggCenter = foot - Vector2.new(0, math.round(eggSize * Egg.Foot))
		local egg = Config.find(Config.eggsForWorld(world), entry.eggId) or Config.Eggs[1]
		local catalog = OceanCatalog.find(entry.eggId, world)
		local shellColor = if catalog then catalog.color else egg.color
		local track = entry.track
		if not p.Reduced then
			children["Egg" .. i] = e(Egg.View, {
				At = at,
				Now = now,
				Subscribe = subscribe,
				Track = track,
				Center = eggCenter,
				Size = eggSize,
				EggId = entry.eggId,
				World = world,
				Single = count == 1,
				ShellColor = shellColor,
				JellyCracks = catalog ~= nil and (catalog.theme == "Jelly" or catalog.theme == "Pearl"),
			})
			children["Effects" .. i] = e(HatchEffects, {
				At = atReveal,
				ChargeAt = at,
				Center = eggCenter,
				Size = eggSize,
				Track = track,
				Age = function(t: number): number
					local burst = Egg.burst(track)
					return if burst then t - burst else -math.huge
				end,
				Color = Egg.TierColors[entry.tier],
				Single = count == 1,
			})
		end
		children["Pet" .. i] = e(Roulette.View, {
			At = atReveal,
			Hover = if fixed then nil else hover,
			Side = i - (count + 1) / 2,
			Track = track,
			Pool = entry.pool,
			Final = entry.final,
			Pet = entry.pet,
			Tier = entry.tier,
			Foot = foot,
			Size = eggSize,
			Width = spacing - 8,
			Height = h,
			Single = count == 1,
			Reduced = p.Reduced == true,
			HasAtlas = hasAtlas,
		})
		if i == 1 and not fixed and not session.quick then
			-- The egg itself is a button too, so the tutorial can point at it.
			overlays.EggTap = e("TextButton", {
				Name = "HatchTap",
				Text = "",
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(eggCenter.X, eggCenter.Y),
				Size = UDim2.fromOffset(eggSize * 0.7, eggSize * 0.8),
				Visible = at(function()
					return #session.clicks < Sequence.Clicks
				end),
				ZIndex = 31,
				[React.Event.Activated] = tap,
			})
		end
	end
	if not p.Reduced and not session.quick then
		overlays.Hint = e(TapHint, { At = at, Session = session, Width = w, Height = h })
	end
	-- Landings, upgrades and the burst knock the whole scene; the buttons
	-- below stay still.
	local amplitude = h * 0.009
	local function computeShot(t: number): (number, number, number)
		local hero = session.featured
		if not hero then
			return 0, 0, 1
		end
		local track = hero.track
		local finale = Sequence.finale(track.clicks, track.delay)
		local burst = Egg.burst(track)
		if not finale or not burst or t < finale or t > burst + 0.6 then
			return 0, 0, 1
		end
		local shot = Sequence.shot(t - finale, track.ceremony)
		local follow = shot.lift * (1 - Egg.smooth((t - burst) / 0.60))
		local near = shot.near * (1 - shot.retreat)
		local pan = shot.pan * eggSize * (if count == 1 then 1 else 0.65)
		return pan, follow * eggSize * 0.13, if count == 1 then 1 + 0.13 * near + 0.10 * follow else 1
	end
	local cameraTime, cameraX, cameraY, cameraScale = -math.huge, 0, 0, 1
	local function cameraShot(t: number): (number, number, number)
		if t ~= cameraTime then
			cameraTime = t
			cameraX, cameraY, cameraScale = computeShot(t)
		end
		return cameraX, cameraY, cameraScale
	end
	if not p.Reduced then
		children.CameraZoom = e("UIScale", {
			Scale = at(function(t)
				local _, _, scale = cameraShot(t)
				return scale
			end),
		})
	end
	overlays.Shake = e("Frame", {
		Name = "HatchShake",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = if p.Reduced
			then UDim2.fromScale(0.5, 0.5)
			else at(function(t)
				local strength, age = 0, 0
				for _, entry in session.eggs do
					local track = entry.track
					local power, elapsed = Sequence.shake(track.plan, track.clicks, t, track.delay, track.ceremony)
					if power > strength then
						strength, age = power, elapsed
					end
				end
				local a = amplitude * strength * Egg.smooth(age / 0.07)
				local x, y = cameraShot(t)
				return UDim2.new(0.5, x + math.sin(age * 23) * a, 0.5, y + math.cos(age * 19) * a * 0.7)
			end),
		ZIndex = 1,
	}, children)
	children = overlays
	if not fixed and not session.quick then
		children.TapArea = e("TextButton", {
			Name = "HatchTapArea",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Visible = at(function()
				return #session.clicks < Sequence.Clicks
			end),
			ZIndex = 30,
			[React.Event.Activated] = tap,
		})
	end
	local function finished(t: number): boolean
		local moment = finishedAt(session)
		return moment ~= nil and t >= moment
	end
	for key, child in controls(p, at(finished)) do
		children[key] = child
	end
	return e(
		"Frame",
		{ Name = "HatchPresentation", Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1 },
		children
	)
end

return function(p: Props)
	local scene = React.useMemo(function()
		return Cinema.selection(p)
	end, { p.Hatched, p.EggId or false, p.Data and p.Data.world or 1, p.PaidRandomRestricted == true } :: { any })
	if scene then
		return e(Cinema.View, { Stage = p, Scene = scene, Controls = controls })
	end
	return e(classic, p)
end
