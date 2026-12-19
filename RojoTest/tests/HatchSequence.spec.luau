--!strict
local Sequence = require("../src/shared/Core/HatchSequence")
local Reactions = require("../src/client/CollectorUI/HatchReactions")
local Score = require("../src/client/CollectorUI/HatchScore")
local Rhythm = require("../src/client/CollectorUI/HatchRhythm")
local Steps = require("../src/client/CollectorUI/HatchSteps")

-- A small deterministic generator, so every run checks the same sequences.
local function generator(seed: number): () -> number
	local state = seed
	return function()
		state = state * 16807 % 2147483647
		return state / 2147483647
	end
end

return {
	["one press reveals one tier and idle time cannot hatch another egg"] = function()
		for limit = 1, 7 do
			local s = Steps.new(limit)
			assert(not Steps.press(s))
			for k = 1, limit do
				s.time += 10
				assert(Steps.tier(s) == k and Steps.age(s, k) < 0)
				if k > 1 then
					assert(Steps.age(s, k - 1) > 0)
				end
				assert(Steps.press(s) and not Steps.press(s))
				assert(Steps.age(s, k) < 0 and Steps.age(s, k, 0.6) > 0)
			end
			s.time += 5
			assert(not Steps.press(s) and Steps.age(s, limit) > 2)
		end
	end,
	["stage odds use actual weights"] = function()
		assert(Steps.odds(55, 100) == "55%" and Steps.odds(4, 100) == "1 in 25")
		assert(Steps.odds(1, 100) == "1 in 100" and Steps.odds(0, 100) == "")
	end,
	["count hits the reward once and resumes the result timeline"] = function()
		for rank, duration in { 0, 0.4, 0.8, 1.6, 3.3, 4.5, 6 } do
			local track = Rhythm.track(rank, rank, 0)
			local beat = Score.revealDelay(rank)
			local previous = 0
			for frame = 0, 16 * 60 do
				local elapsed = frame / 60
				local t, progress = Rhythm.count(track, elapsed, beat)
				assert(t >= previous)
				previous = t
				if rank == 1 or elapsed < track.burst then
					assert(progress == -1 and t == Rhythm.sample(track, elapsed))
				elseif progress < 1 then
					assert(t <= track.burst + beat and t < track.ready)
				end
			end
			assert(previous >= track.finish)
			if rank > 1 then
				local t, progress = Rhythm.count(track, track.burst + duration, beat)
				assert(math.abs(progress - 1) < 0.00001 and math.abs(t - track.burst - beat) < 0.00001)
			end
		end
	end,
	["eclipse keeps the silhouette readable and clears before results"] = function()
		for _, rank in { 4, 5 } do
			local main = Rhythm.track(rank, rank, 0)
			local beat = Score.revealDelay(rank)
			assert(beat > 0.62 and beat < 1.1)
			assert(main.burst + beat + (if rank == 5 then 1.21 else 0.97) < main.ready)
			assert(Rhythm.sample(main, main.burst + 1) < main.burst + beat)
		end
		assert(Score.revealDelay(5) > Score.revealDelay(4))
		for _, rank in { 1, 2, 3, 6, 7 } do
			assert(Score.revealDelay(rank) == 0.64)
		end
	end,
	["shell opening progresses continuously from the first split to launch"] = function()
		for rank = 1, 7 do
			local track = Rhythm.track(rank, rank, 0)
			local beats = Score.crackTimes(track, true)
			local last = 0
			for frame = 0, 120 do
				local level = Score.growth(beats, frame / 120 * track.burst, track.burst)
				assert(level >= last and level <= 1 and level - last < 0.15)
				last = level
			end
			assert(last > 0.999 and Score.growth(beats, 0, track.burst) == 0)
		end
	end,
	["rarer hatches linger longer at the split and time stays continuous"] = function()
		local last = math.huge
		for _, rank in { 1, 4, 5 } do
			local track = Rhythm.track(rank, rank, 0)
			local b = track.burst
			assert(Rhythm.sample(track, b) == b)
			local advance = Rhythm.sample(track, b + 0.4) - b
			assert(advance > 0 and advance < 0.3 and advance < last)
			last = advance
			assert(Rhythm.sample(track, track.finish + 0.7) >= track.finish)
		end
	end,
	["shell cracks persist and each rock starts on the recorded cue until the split"] = function()
		for rank = 1, 7 do
			local track = Rhythm.track(rank, rank, 0)
			local beats = Score.crackTimes(track, true)
			local index = 0
			assert(Score.shake(beats, 0, track.burst) == 0)
			for _, note in Score.cinema(track, nil, nil, Rhythm.rate) do
				if string.sub(note[2], 1, 5) == "Crack" then
					index += 1
					local count, tilt, flash = Score.shake(beats, note[1], track.burst)
					assert(count == index and flash == 1)
					local _, before = Score.shake(beats, note[1] - 0.0001, track.burst)
					assert(math.abs(tilt - before) < 0.003, "A new crack must not snap the shell")
					local _, firstRock = Score.shake(beats, note[1] + 0.09, track.burst)
					assert(math.abs(firstRock) > 0.52, "The shake must remain visible")
					assert(Score.shake(beats, note[1] + 0.08, track.burst) == index)
				end
			end
			assert(Score.shake(beats, track.burst - 0.001, track.burst) == index)
			assert(Score.shake(beats, track.burst, track.burst) == 0)
		end
	end,
	["recorded egg cues fit the bank and follow real landings and reveal frames"] = function()
		for i, name in { "Crack1", "Crack2", "Crack3", "Crack1", "Crack2" } do
			assert(Score.crack(i) == name)
		end
		for rank = 1, 7 do
			local main = Rhythm.track(rank, rank, 0)
			for _, triple in { false, true } do
				local tracks = { [0] = main }
				if triple then
					tracks[-1] = Rhythm.track(1, rank, -1)
					tracks[1] = Rhythm.track(rank, rank, 1)
				end
				local events = Score.cinema(main, tracks[-1], tracks[1], Rhythm.rate)
				local last, cracks, splits, rewards = 0, 0, 0, 0
				for _, event in events do
					local at, name = event[1], event[2]
					local region = Score.regions[name]
					assert(region.first >= 0 and region.last > region.first and region.last < 6)
					assert(at >= last and at <= main.finish)
					last = at
					if string.sub(name, 1, 5) == "Crack" then
						cracks += 1
						local shake = if main.feature then 5.26 else main.burst - 0.48
						assert(at < main.burst and (at == shake or table.find(main.order, at)))
					elseif name == "Split" then
						splits += 1
						assert(at == main.burst)
					elseif name == "Reward" then
						rewards += 1
						assert(at == main.burst + Score.revealDelay(rank))
					elseif name == "Spin" then
						assert(math.abs(at + Score.spinDuration * Rhythm.rate / event[3] - main.burst) < 0.001)
					end
					assert(event[3] == 1, "Recorded sounds keep their original pitch")
				end
				assert(cracks >= math.min(rank, 5) and splits == 1 and rewards == 1)
			end
		end
	end,
	["slow frames cannot skip the visible hatch motion"] = function()
		assert(Sequence.visualDelta(1 / 60) == 1 / 60)
		assert(Sequence.visualDelta(1 / 30) == 1 / 30)
		assert(Sequence.visualDelta(0.4) == 1 / 12)
		assert(Sequence.visualDelta(-1) == 0)
	end,
	["the frame clock preserves pace and every audio cue from 15 to 144 Hz"] = function()
		for _, fps in { 15, 24, 30, 45, 59, 60, 75, 120, 144 } do
			local dt = Sequence.visualDelta(1 / fps)
			assert(math.abs(dt * fps - 1) < 0.00001)
			for rank = 1, 7 do
				local track = Rhythm.track(rank, rank, 0)
				local events = Score.cinema(track, nil, nil, Rhythm.rate)
				local clock, nextCue = 0, 1
				for frame = 1, math.ceil((track.finish + 0.7) / Rhythm.rate * fps) + 1 do
					local sample = Rhythm.sample(track, frame * dt * Rhythm.rate)
					assert(sample > clock and sample - clock <= dt * Rhythm.rate + 1e-6)
					clock = sample
					while events[nextCue] and events[nextCue][1] <= clock do
						assert(clock - events[nextCue][1] < 0.28)
						nextCue += 1
					end
				end
				assert(nextCue == #events + 1)
			end
		end
	end,
	["rarities map onto the light tiers"] = function()
		assert(Sequence.tierOf("Common") == 1)
		assert(Sequence.tierOf("Uncommon") == 2)
		assert(Sequence.tierOf("Rare") == 3)
		assert(Sequence.tierOf("Epic") == 4)
		assert(Sequence.tierOf("Legendary") == 5)
		assert(Sequence.tierOf("Mythic") == 6)
		assert(Sequence.tierOf("Secret") == 7)
		assert(Sequence.tierOf("Unknown") == 1)
		assert(Sequence.tierOf(nil) == 1)
	end,
	["upgrade plan rises one step at a time and ends on the granted rarity"] = function()
		local slots = Sequence.Clicks + 1
		for seed = 1, 400 do
			local roll = generator(seed)
			for final = 1, #Sequence.Tiers do
				local plan = Sequence.plan(final, roll)
				assert(#plan == slots, "The final tier is held through the shake")
				local previous = 1
				for slot = 1, slots do
					local step = plan[slot] - previous
					assert(step == 0 or step == 1 or (step == 2 and final == 7 and slot == Sequence.Clicks))
					previous = plan[slot]
				end
				assert(
					plan[slots] == final and plan[Sequence.Clicks] == final,
					"The fifth landing shows the granted rarity"
				)
				assert(plan[1] <= 2, "The first landing starts from white")
			end
		end
	end,
	["earlier rarity upgrades vary but the final upgrade is on click five"] = function()
		local placements: { [string]: boolean } = {}
		local roll = generator(7)
		for _ = 1, 600 do
			local plan = Sequence.plan(5, roll)
			placements[table.concat(plan, ",")] = true
			assert(plan[4] == 4 and plan[5] == 5 and plan[6] == 5)
		end
		local count = 0
		for _ in placements do
			count += 1
		end
		assert(count == 4, "Four placements for the neutral landing")
		local common = Sequence.plan(1, generator(3))
		for _, tier in common do
			assert(tier == 1, "A common pet never shows a coloured light")
		end
	end,
	["all five fast inputs queue at the animation cadence"] = function()
		local clicks = {}
		local first = Sequence.accept(clicks, 1)
		assert(first == 1)
		table.insert(clicks, first :: number)
		local queued = Sequence.accept(clicks, 1.1)
		assert(queued == 1 + Sequence.TapTime, "A press in the air starts after the landing")
		table.insert(clicks, queued :: number)
		assert(Sequence.accept(clicks, 1.2) == 1 + 2 * Sequence.TapTime, "A press is never lost")
		assert(Sequence.accept(clicks, 3) == 3, "A later press starts at once")
		for k = #clicks + 1, Sequence.Clicks do
			clicks[k] = 10 + k
		end
		assert(Sequence.accept(clicks, 100) == nil, "No sixth click")
	end,
	["tier follows the landings including the fifth upgrade"] = function()
		local plan = { 1, 2, 2, 3, 4, 4 }
		local clicks = { 0, 1, 2, 3, 4 }
		local land = Sequence.Jump
		assert(Sequence.tierAt(plan, clicks, land - 0.01, 0) == 1)
		local tier, changed, previous = Sequence.tierAt(plan, clicks, 1 + land, 0)
		assert(tier == 2 and changed == 1 + land and previous == 1, "Upgrade on the second landing")
		tier, changed = Sequence.tierAt(plan, clicks, 2.9, 0)
		assert(tier == 2 and changed == 1 + land, "No upgrade keeps the old moment")
		local finale = Sequence.finale(clicks, 0) :: number
		assert(finale == 4 + land + Sequence.FinaleDelay)
		assert(Sequence.tierAt(plan, clicks, finale - Sequence.FinaleDelay - 0.001, 0) == 3)
		tier, changed, previous = Sequence.tierAt(plan, clicks, finale, 0)
		assert(tier == 4 and previous == 3 and changed == 4 + land, "Last upgrade")
		assert(Sequence.finale({ 0, 1 }, 0) == nil, "No shaking before the fifth click")
		local count, latest = Sequence.landed(clicks, 2 + land, 0.1)
		assert(count == 2 and latest == 1 + 0.1 + land, "A delayed egg lands later")
	end,
	["the egg holds still before the burst"] = function()
		local clicks = { 0, 1, 2, 3, 4 }
		local finale = Sequence.finale(clicks, 0.05) :: number
		assert(math.abs(assert(Sequence.burst(clicks, 0.05)) - finale - Sequence.Charge - Sequence.Freeze) < 1e-8)
		assert(Sequence.Freeze >= 0.08 and Sequence.Freeze <= 0.2, "A beat, not a pause")
		assert(Sequence.burst({ 0, 1 }, 0) == nil, "No burst before the fifth click")
	end,
	["the epic mood starts when the light first turns legendary"] = function()
		local clicks = { 0, 1, 2, 3, 4 }
		local land = Sequence.Jump
		assert(Sequence.reached({ 1, 2, 3, 4, 4, 4 }, clicks, 0, 4) == 3 + land, "On the fourth landing")
		assert(Sequence.reached({ 1, 2, 3, 3, 4, 4 }, clicks, 0, 4) == 4 + land, "Fifth landing")
		assert(Sequence.reached({ 1, 2, 3, 3, 3, 3 }, clicks, 0, 4) == nil, "A rare egg never turns epic")
		assert(Sequence.reached({ 1, 2, 3, 4, 4, 4 }, { 0, 1 }, 0, 4) == nil, "Not before the landing")
	end,
	["landings, upgrades and the burst knock the screen"] = function()
		local plan = { 1, 2, 2, 2, 2, 2 }
		local clicks = { 0, 1, 2, 3, 4 }
		local land = Sequence.Jump
		assert(Sequence.shake(plan, clicks, land - 0.01, 0) == 0, "Still in the air")
		local landing = Sequence.shake(plan, clicks, land, 0)
		local upgrade = Sequence.shake(plan, clicks, 1 + land, 0)
		assert(landing > 0 and upgrade > landing, "An upgrade knocks harder than a landing")
		local _, age = Sequence.shake(plan, clicks, 1 + land + 0.04, 0)
		assert(math.abs(age - 0.04) < 1e-8, "The animation can start at the phase of the strongest knock")
		assert(Sequence.shake(plan, clicks, 1 + land + Sequence.Shake.Decay, 0) == 0, "The knock fades")
		assert(Sequence.shake(plan, clicks, 1.2 + land, 0) < upgrade, "Fading")
		local burst = Sequence.burst(clicks, 0) :: number
		assert(Sequence.shake(plan, clicks, burst, 0) == 1, "The burst is the hardest")
		assert(Sequence.shake(plan, clicks, burst - Sequence.Freeze / 2, 0) == 0, "The still moment")
		local mythic = Sequence.shake({ 2, 3, 4, 5, 5, 5 }, clicks, 3 + land, 0)
		assert(mythic > upgrade and mythic <= 1, "A stronger tier knocks harder")
	end,
	["roulette slows down and stops on the granted pet"] = function()
		for seed = 1, 200 do
			local roll = generator(seed)
			for size = 1, 5 do
				local final = math.min(size, 1 + seed % size)
				local frames, stop = Sequence.roulette(size, final, Sequence.Spin, roll)
				local last = frames[#frames]
				assert(last.index == final and (size == 1 or last.at == stop), "The last silhouette is the granted pet")
				assert(stop >= Sequence.Spin, "The roulette spins for its whole time")
				assert(if size == 1 then #frames == 1 else #frames == #Sequence.RouletteTimes)
				for i = 2, #frames do
					local gap = frames[i].at - frames[i - 1].at
					assert(gap > 0, "Frames move forward")
					if i > 2 then
						assert(gap >= frames[i - 1].at - frames[i - 2].at - 1e-9, "Frames slow down")
					end
					if size > 2 then
						assert(frames[i].index ~= frames[i - 1].index, "Neighbouring frames differ")
					end
					assert(frames[i].index >= 1 and frames[i].index <= size)
				end
				if size > 1 then
					assert(frames[#frames - 1].index ~= final, "The result is not shown a frame early")
				end
			end
		end
		local frames, stop = Sequence.roulette(4, 2, Sequence.Spin, generator(1))
		assert(stop == Sequence.Spin, "Ordinary triple reveals use the same stop time")
		assert(Sequence.frameAt(frames, -0.01) == nil)
		local current, number = Sequence.frameAt(frames, stop + 5)
		assert(current == frames[#frames] and number == #frames)
	end,
	["themed legendary shots pause, pan in both directions and burst at the lifted pose"] = function()
		local clicks = { 0, 1, 2, 3, 4 }
		local finale = assert(Sequence.finale(clicks, 0))
		assert(Sequence.burst(clicks, 0, "solar") == finale + Sequence.SolarBurst)
		assert(Sequence.burst(clicks, 0, "ocean") == finale + Sequence.OceanBurst)
		assert(Sequence.shot(1.68, "ocean").near > 0.5 and Sequence.shot(1.68, "ocean").lift == 0)
		assert(Sequence.shot(Sequence.OceanLift + 0.3, "ocean").pan > 0.05)
		assert(Sequence.shot(Sequence.OceanLift + 0.54, "ocean").pan < -0.05)
		local final = Sequence.shot(Sequence.OceanBurst, "ocean")
		assert(final.lift == 1 and final.spin == math.pi * 2 and math.abs(final.pan) < 0.00001)
	end,
	["quick hatch reaches the reward in one short burst"] = function()
		local burst = assert(Sequence.burst({ 0 }, 0, "quick"))
		local frames, stop = Sequence.roulette(1, 1, Sequence.QuickSpin, generator(1))
		assert(#frames == 1 and frames[1].index == 1)
		local readyAt = burst + Sequence.RouletteDelay + stop + 0.57
		assert(readyAt >= 1 and readyAt <= 1.5)
	end,
	["solar pets and Jelly have distinct timed gestures that return to the pedestal"] = function()
		local function pose(id: string, age: number, ocean: boolean?)
			return Reactions.pose(Reactions.style(id, ocean == true), age)
		end
		assert(pose("HoneyBee", 0.43).x < -0.12 and pose("HoneyBee", 0.65).x > 0.13)
		assert(pose("DawnChick", 0.40).y < -0.055 and pose("DawnChick", 0.84).y < -0.12)
		assert(pose("SunLion", 0.39).sy < 0.90 and pose("SunLion", 0.64).sx > 1.18)
		assert(pose("SkyPegasus", 0.23).wings < 0.02 and pose("SkyPegasus", 0.80).wings == 1)
		assert(pose("SolarSeraph", 0.86).y < -0.17)
		assert(pose("AdminDragon", 0.86, true).y < -0.16 and pose("AdminDragon", 0.86, true).sx ~= 1)
		assert(Reactions.style("ReefJellyfish", true) == "swim")
		for _, id in { "HoneyBee", "DawnChick", "SunLion", "SkyPegasus", "SolarSeraph", "AdminDragon" } do
			local idle = pose(id, 2, true)
			assert(math.abs(idle.x) + math.abs(idle.y) + math.abs(idle.tilt) < 1e-8)
			assert(math.abs(idle.sx - 1) + math.abs(idle.sy - 1) < 1e-8)
		end
	end,
}
