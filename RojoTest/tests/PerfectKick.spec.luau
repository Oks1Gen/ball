--!strict
local Perfect = require("../src/shared/Core/PerfectKick")
local Motion = require("../src/shared/Core/KickMotion")
local SuperKick = require("../src/shared/Core/SuperKick")
return {
	["the admin preview catalog has stable unique keys and rejects unknown scenes"] = function()
		local ids = {}
		for _, scene in SuperKick.Scenes do
			assert(not ids[scene.id] and scene.title ~= "" and scene.subtitle ~= "")
			assert(SuperKick.scene(scene.id) == scene)
			ids[scene.id] = true
		end
		assert(ids.Striker10)
		assert(not SuperKick.scene("missing") and not SuperKick.scene({ id = "Striker10" }))
		assert(not SuperKick.scene(false) and not SuperKick.scene(nil))
	end,
	["one server roll out of one hundred selects a rare super kick"] = function()
		local hits = 0
		for roll = 1, SuperKick.Odds do
			if SuperKick.winsRoll(roll) then
				hits += 1
			end
		end
		assert(SuperKick.Odds == 100 and hits == 1)
	end,
	["rare flight multiplies launch speed and keeps server and client contact clocks aligned"] = function()
		for _, limit in { 20_000, 12_000 } do
			local normalDistance, normalDuration = 3_000, 5
			local distance, slope = SuperKick.flight(normalDistance, normalDuration, limit)
			assert(distance == math.min(normalDistance * 5, limit))
			assert(math.abs(distance * slope / SuperKick.FlightDuration - normalDistance / normalDuration * 5) < 1e-8)
			local previous = -1
			for i = 0, 7 do
				local alpha = i / 7
				local clock = SuperKick.timeAt(alpha, slope)
				assert(clock > previous)
				assert(math.abs(SuperKick.progress(clock, slope) - alpha) < 1e-8)
				previous = clock
			end
		end
		local hold = SuperKick.LandingHold
		assert(hold == 1.75)
		assert(math.abs(SuperKick.Windup + SuperKick.FlightDuration + SuperKick.ScarletCut - 13.32) < 1e-6)
		assert(math.abs(hold + 1.382 - SuperKick.ScarletCut - 2.982) < 1e-6)
		assert(SuperKick.beamPulse(-0.1) == 0)
		assert(SuperKick.beamPulse(0.15) > 0.85 and SuperKick.beamPulse(hold - 0.15) > 0.85)
		assert(SuperKick.beamPulse(hold) > 0.85)
		assert(SuperKick.beamPulse(hold + SuperKick.BeamFade * 0.5) < 0.6)
		assert(SuperKick.beamPulse(hold + SuperKick.BeamFade) < 1e-8)
	end,
	["rarity reveal precedes the slowed insert and sharp launch on one clock"] = function()
		assert(SuperKick.RevealLock < SuperKick.RevealDuration)
		assert(SuperKick.RevealDuration < SuperKick.PortraitStart and SuperKick.PortraitEnd < SuperKick.InsertStart)
		assert(SuperKick.InsertEnd < SuperKick.Windup and SuperKick.Windup * 60 == 402)
		assert(SuperKick.FlightCut * 60 == 582 and SuperKick.FlightCut < SuperKick.Windup + SuperKick.FlightDuration)
		assert(SuperKick.PortraitStart < 185 / 60 and 185 / 60 < SuperKick.PortraitEnd)
		assert(SuperKick.presentationTime(SuperKick.Windup) == SuperKick.PoseContact)
		for i = 1, 900 do
			assert(SuperKick.presentationTime(i / 100) >= SuperKick.presentationTime((i - 1) / 100))
		end
		local before = SuperKick.presentationTime(SuperKick.InsertEnd)
			- SuperKick.presentationTime(SuperKick.InsertEnd - 0.05)
		local snap = SuperKick.presentationTime(SuperKick.Windup) - SuperKick.presentationTime(SuperKick.InsertEnd)
		assert(snap > before * 4)
	end,
	["perfect accents depend on individual stages, never the combined multiplier"] = function()
		assert(Perfect.count(1, 2) == 0)
		assert(Perfect.count(2, 0.5) == 1, "Weak combined shot retains perfect power feedback")
		assert(Perfect.count(0.5, 3) == 1, "Perfect accuracy works with low power")
		assert(Perfect.count(2, 3) == 2)
		assert(Perfect.count(1.8, 2.99) == 0)
	end,
	["Striker slows near the turf without delaying any bounce or the result"] = function()
		local cut = (SuperKick.FlightCut - SuperKick.Windup) / SuperKick.FlightDuration
		for i = 0, 7 do
			assert(math.abs(SuperKick.slowBounce(i / 7, 7, cut) - i / 7) < 1e-8)
		end
		assert(SuperKick.slowBounce(0.01, 7, 0) < 0.003)
		for _, slope in { 0.5, 1, 1.6, 8, 24 } do
			local last = 0
			for i = 0, 1000 do
				local alpha = SuperKick.progress(i / 1000, slope)
				local value = SuperKick.slowBounce(alpha, 7, SuperKick.progress(cut, slope))
				assert(value >= last and value <= 1)
				last = value
			end
		end
	end,
	["slow windup accelerates into the exact shared contact and recovers"] = function()
		for count = 0, 2 do
			local hit = Perfect.windup(count)
			assert(math.abs(Perfect.phase(hit, count) - Motion.Contact) < 1e-8)
			local before = Motion.sample(Perfect.phase(hit, count))
			local original = Motion.sample(Motion.Contact)
			for name, value in before do
				assert(math.abs(value - original[name]) < 1e-8)
			end
			local previous = -1
			for i = 0, 1400 do
				local phase = Perfect.phase(i / 1000, count)
				assert(phase >= previous and phase - previous < 0.003 or previous == -1)
				previous = phase
			end
			if count > 0 then
				assert(Perfect.phase(hit - 0.13, count) < 0.32)
				assert(Perfect.phase(hit - 0.01, count) > 0.40)
				assert(Perfect.phase(hit + 0.34, count) > Motion.Duration)
			end
		end
	end,
	["perfect camera pulses are bounded and return to their original baseline"] = function()
		assert(Perfect.selectionFov(-1) == 0 and Perfect.selectionFov(0) == 0)
		assert(Perfect.selectionFov(0.1) == -8)
		assert(Perfect.selectionFov(0.52) == 0)
		assert(Perfect.impactFov(-0.01, 2) == 0 and Perfect.impactFov(0.1, 0) == 0)
		for i = 0, 3000 do
			local time = i / 1000
			assert(Perfect.selectionFov(time) >= -8 and Perfect.selectionFov(time) <= 0)
			assert(math.abs(Perfect.impactFov(time, 2)) < 19)
		end
		assert(math.abs(Perfect.impactFov(3, 2)) < 0.001)
	end,
}
