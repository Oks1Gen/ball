-- Studio MCP Client: isolated React tree, no purchases, profile or network actions.
-- PreviewTime replays the synthetic clicks of HatchSequence.PreviewClicks.
local React = require(game.ReplicatedStorage.Packages.React)
local ReactRoblox = require(game.ReplicatedStorage.Packages.ReactRoblox)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Sequence = require(game.ReplicatedStorage.Shared.Core.HatchSequence)
local Client = game.Players.LocalPlayer.PlayerScripts.Client.CollectorUI
local Stage = require(Client.HatchStage)
local Egg = require(Client.HatchEgg)
local Media = require(Client.HatchMedia)
local gui = Instance.new("ScreenGui")
gui.Name = "HatchReferenceVerification"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = false
gui.Parent = game.Players.LocalPlayer.PlayerGui
local root = ReactRoblox.createRoot(gui)
local assertions = 0
local function check(value, message)
	assert(value, message)
	assertions += 1
end
local function named(name)
	local list = {}
	for _, item in gui:GetDescendants() do
		if item.Name == name then
			table.insert(list, item)
		end
	end
	return list
end
local function fragments(count)
	local deadline = os.clock() + 4
	local shells = named("HatchShellFragments")
	while #shells < count and os.clock() < deadline do
		task.wait()
		shells = named("HatchShellFragments")
	end
	check(#shells == count, "One moving shell per egg")
	return shells
end
local function hasShellPart(shell, prefix)
	for _, item in shell:GetDescendants() do
		if item:IsA("BasePart") and string.find(item.Name, prefix, 1, true) then
			return true
		end
	end
	return false
end
local function petArt()
	local portraits = named("PetPreview")
	for _, image in named("PetCardArt") do
		table.insert(portraits, image)
	end
	for _, image in named("HatchPegasusArt") do
		table.insert(portraits, image)
	end
	return portraits
end
local function fracturedEggs()
	local count = 0
	for _, view in named("HatchDebrisView") do
		if view.Visible and view:FindFirstChild("HatchShellFragments", true) then
			count += 1
		end
	end
	return count
end
-- `extra` adds the server marks (fresh, owned per pet) and the Open again inputs.
local function render(time, count, reduced, egg, world, defs, extra)
	extra = extra or {}
	local pets = {}
	for i = 1, count do
		local def = (defs or Config.Pets)[i]
		local mark = extra.marks and extra.marks[i] or {}
		table.insert(pets, {
			uid = "preview-" .. i,
			id = def.id,
			name = def.name,
			rarity = def.rarity,
			boost = def.boost,
			eggId = egg,
			sourceWorld = world,
			fresh = mark.fresh,
			owned = mark.owned,
		})
	end
	root:render(React.createElement(Stage, {
		-- The full screen stage of a 16:9 desktop in design units.
		Width = 1280,
		Height = 720,
		Hatched = pets,
		EggId = egg or "Common",
		Data = { world = world or 1, wins = extra.wins },
		Inventory = extra.inventory,
		Request = extra.request,
		Busy = extra.busy,
		RepeatHatch = extra.repeatHatch,
		PreviewTime = time,
		Reduced = reduced,
		Close = function() end,
	}))
	task.wait(0.08)
	return pets
end
local clicks = Sequence.PreviewClicks
local finale = assert(Sequence.finale(clicks, 0))
local burst = assert(Sequence.burst(clicks, 0))
local ok, result = pcall(function()
	for world = 1, 2 do
		for _, egg in Config.eggsForWorld(world) do
			render(0.2, 1, false, egg.id, world, Config.eggPets(egg.id, world))
			check(#named("HatchingEgg") == 1, "Egg viewport: " .. egg.id)
			check(named("HatchEggStage")[1].Visible, "Egg visible before the clicks")
			check(#named("CrackCore") == 0 and fracturedEggs() == 0, "Intact shell before landing")
			check(named("HatchTapHint")[1].Text ~= "", "Tap hint")
		end
	end
	for _, count in { 1, 3 } do
		render(0.2, count, false)
		local models = named("HatchPedestals")
		check(#models == 1 and #models[1]:GetChildren() == count * 6, "Six parts per podium")
		check(#named("HatchPedestalRim") == count, "One pedestal per egg")
		check(named("HatchStadiumBackdrop")[1] ~= nil, "Stadium decor")
		check(named("HatchPetReveal")[1].ZIndex > named("HatchEggLayers")[1].ZIndex, "Pets above every egg light")
	end
	for _, count in { 1, 3 } do
		render(clicks[2] + Sequence.Jump + 0.1 + (count - 1) * Sequence.EggDelay, count, false)
		local timeout = os.clock() + 4
		while fracturedEggs() < count and os.clock() < timeout do
			task.wait()
		end
		check(fracturedEggs() == count, "Each shell has separated into 3D cells after two landings")
		check(#named("HatchClickPip") == Sequence.Clicks, "Five click pips")
		check(not named("HatchContinue")[1].Visible, "No continue while clicking")
		-- Instances of a triple come in no particular order, so every egg is checked.
		render(finale + Sequence.Charge * 0.6, count, false)
		for _, glow in named("HatchChargeGlow") do
			check(glow.ImageTransparency < 0.85, "Egg lights up while shaking")
		end
		for _, stage in named("HatchEggStage") do
			check(stage.Visible, "Egg visible while shaking")
		end
		local breakupSize = named("HatchDebrisView")[1].Size
		check(#named("HatchDebrisView") == count, "One fixed breakup viewport per egg")
		render(burst + 0.08, count, false)
		check(#named("HatchStar") == (if count == 1 then 11 else 15), "Star budget")
		for _, shell in fragments(count) do
			check(hasShellPart(shell, "Meadow_Leaf"), "Common debris uses the meadow egg's leaves")
		end
		check(named("HatchShellBurst")[1].Visible, "Burst effect renders during release")
		for _, stage in named("HatchEggStage") do
			check(not stage.Visible, "Shell viewport stops rendering after the burst")
		end
		for _, view in named("HatchDebrisView") do
			check(view.Visible and view.Size == breakupSize, "Breakup viewport switches on without resizing")
		end
		for _, view in named("HatchingEgg") do
			check(not view.Visible, "The intact egg is hidden during the breakup")
		end
		check(not named("HatchContinue")[1].Visible, "No continue during the burst")
		local knock = named("HatchShake")[1].Position
		check(Vector2.new(knock.X.Offset, knock.Y.Offset).Magnitude > 0.3, "The burst knocks the scene")
		check(named("HatchSkyWash")[1].ImageTransparency < 0.8, "The burst washes the sky")
		check(named("HatchPresentation")[1].BackgroundTransparency == 1, "No dark reveal panel")
		render(burst + Sequence.RouletteDelay + 0.5, count, false)
		local silhouettes = 0
		for _, view in petArt() do
			if view.Visible then
				silhouettes += 1
				check(view.ImageColor3 == Color3.new(0, 0, 0), "Roulette shows black silhouettes")
			end
		end
		check(silhouettes == count, "One silhouette per egg")
		for _, item in named("HatchPetResult") do
			check(not item.Visible and item.GroupTransparency == 1, "No result canvas during the roulette")
		end
		local pets = render(12, count, false)
		check(named("HatchContinue")[1].Visible, "Continue after the last egg")
		for _, item in named("HatchPetResult") do
			check(item.Visible and item.GroupTransparency == 0, "Result fully visible")
		end
		for _, view in petArt() do
			if view.Visible then
				check(view.ImageColor3 == Color3.new(1, 1, 1), "Granted pet filled with colour")
			end
		end
		local glows = named("HatchTierGlow")
		check(#glows == count, "One light per egg")
		local expected = {}
		for _, pet in pets do
			local tier = Sequence.tierOf(pet.rarity)
			expected[tier] = (expected[tier] or 0) + 1
		end
		for _, glow in glows do
			local tier = table.find(Egg.TierColors, glow.ImageColor3)
			check(tier and (expected[tier] or 0) > 0, "Light ends on the rarity of a granted pet")
			expected[tier] -= 1
		end
		for _, item in named("HatchShellBurst") do
			check(not item.Visible, "Burst layers stop drawing")
		end
		check(#named("HatchShellFragments") == 0, "Shell geometry is released after fading")
		local rest = named("HatchShake")[1].Position
		check(rest.X.Offset == 0 and rest.Y.Offset == 0, "The scene rests after the reveal")
	end
	local orca = Config.pet("OceanRoyalOrca")
	local manta = Config.pet("OceanDeepManta")
	render(12, 3, false, "Uncommon", 2, { orca, manta, manta })
	local oceanResults = 0
	local referenceSize
	for _, view in petArt() do
		if view.Visible and view:IsA("ViewportFrame") then
			local model = view:FindFirstChildOfClass("WorldModel"):FindFirstChildOfClass("Model")
			local body = model:FindFirstChild("Body")
			local marker = body:FindFirstChild("HatchBodyCenter")
			local camera = view.CurrentCamera
			check(body.CFrame.LookVector.Z > 0.99, "Ocean reveal preserves the authored half-turn")
			check(camera.CFrame.Position.Z < 0, "Ocean reveal camera faces the pet")
			check(marker and marker:IsA("Attachment"), "Ocean pet has a body center")
			local edge = 1.8 * model:GetScale()
			local bottom = marker.WorldPosition - Vector3.yAxis * edge / 2
			local top = bottom + Vector3.yAxis * edge
			local function projectY(point)
				local projected = camera.CFrame:PointToObjectSpace(point)
				return projected.Y
					/ -projected.Z
					* view.AbsoluteSize.Y
					/ (2 * math.tan(math.rad(camera.FieldOfView / 2)))
			end
			local height = projectY(top) - projectY(bottom)
			referenceSize = referenceSize or height
			check(math.abs(referenceSize - height) < 1, "Ocean pet bodies match in screen pixels")
			oceanResults += 1
		end
	end
	check(oceanResults == 3, "Ocean triple reveal renders all three 3D pets")
	local function shellPose(time)
		render(time, 1, false)
		local stage = named("HatchEggStage")[1]
		local shadow = named("HatchEggShadow")[1]
		return shadow.Size.X.Offset, stage.Position.Y.Offset, stage.Rotation
	end
	for _, moment in { clicks[1] + Sequence.Windup, clicks[1] + Sequence.Jump } do
		local before, beforeY, beforeTilt = shellPose(moment - 0.001)
		local after, afterY, afterTilt = shellPose(moment + 0.001)
		check(math.abs(after - before) / before < 0.02, "Shell squash is continuous at takeoff and landing")
		check(math.abs(afterY - beforeY) < 4, "Shell position is continuous at takeoff and landing")
		check(math.abs(afterTilt - beforeTilt) < 1, "Shell tilt is continuous at takeoff and landing")
	end
	-- The egg holds still at its biggest right before the burst.
	render(burst - Sequence.Freeze / 2, 1, false)
	local still = named("HatchEggStage")[1]
	check(still.Rotation == 0 and still.Visible, "Still moment before the burst")
	local function close(a, b)
		return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.04
	end
	local solar = Config.SolarPets
	local solarLegend = { solar[5] }
	render(1.0, 3, false, "SolarCrown", 1, solar, { repeatHatch = true })
	check(#named("HatchClickPip") == 0, "A familiar ordinary hatch runs without extra taps")
	check(not named("HatchContinue")[1].Visible, "The quick reward settles briefly")
	render(1.85, 3, false, "SolarCrown", 1, solar, { repeatHatch = true })
	check(named("HatchContinue")[1].Visible, "Quick triple hatch finishes after the slower split")
	check(fracturedEggs() == 0, "Quick shell cracks disappear before the revealed pets")
	for _, item in named("HatchPetResult") do
		check(item.Visible, "All three quick results arrive together")
	end
	render(
		burst + Sequence.Spin + Sequence.Hold + 0.35,
		3,
		false,
		"SolarCrown",
		1,
		{ solar[5], solar[1], solar[2] },
		{ repeatHatch = true }
	)
	local completed = 0
	for _, item in named("HatchPetResult") do
		if item.Visible then
			completed += 1
		end
	end
	check(completed == 2, "Ordinary rewards appear together before the Legendary reveal")
	check(not named("HatchContinue")[1].Visible, "A Legendary result keeps the full reveal on a repeat")
	render(finale + 2.32, 1, false, "SolarCrown", 1, solarLegend)
	check(named("HatchEpicDim")[1].BackgroundTransparency < 0.6, "Legendary darkens the stadium")
	check(#named("HatchOddsNumber") == 0, "Cinematics never display invented odds")
	render(finale + Sequence.SolarBurst + 0.20, 1, false, "SolarCrown", 1, solarLegend)
	check(hasShellPart(fragments(1)[1], "Celestial_Plate"), "Solar Crown breaks into its own gold plates")
	check(named("HatchBurstCore")[1] ~= nil, "Top tier has a bright core")
	if Media.atlasReady() then
		local epicFill = burst + Sequence.RouletteDelay + Sequence.Spin + Sequence.Hold
		render(epicFill + 0.20, 1, false, "SolarCrown", 1, { solar[4] })
		local folded
		for _, art in named("HatchPegasusArt") do
			if art.Visible then
				folded = art.ImageRectOffset
			end
		end
		check(folded == Media.cell(0), "Sky Pegasus starts with folded wings")
		render(epicFill + 0.81, 1, false, "SolarCrown", 1, { solar[4] })
		local extended
		for _, art in named("HatchPegasusArt") do
			if art.Visible then
				extended = art.ImageRectOffset
			end
		end
		check(extended == Media.cell(8), "Sky Pegasus reaches the wide wing pose")
	end
	render(finale + 1.75, 1, false, "AdminEgg", 2, { Config.AdminPet })
	check(named("HatchOceanBackdrop")[1] ~= nil, "Underwater lighting replaces the stadium")
	check(#named("HatchGatherBubble") == 12, "Bubbles gather in the pause")
	local waterGlow = named("HatchTierGlow")[1].ImageColor3
	check(waterGlow.B > waterGlow.R, "Jelly charge uses purple ocean light")
	check(#named("HatchOddsNumber") == 0, "Jelly has no artificial chance counter")
	check(#petArt() == 1, "The paid guaranteed reward has a single silhouette")
	local restY = named("HatchEggStage")[1].Position.Y.Offset
	render(finale + Sequence.OceanLift + 0.30, 1, false, "AdminEgg", 2, { Config.AdminPet })
	local x1 = named("HatchShake")[1].Position.X.Offset
	check(named("HatchEggStage")[1].Position.Y.Offset < restY - 26, "Jelly lifts off the podium")
	render(finale + Sequence.OceanLift + 0.54, 1, false, "AdminEgg", 2, { Config.AdminPet })
	check(x1 > 0 and named("HatchShake")[1].Position.X.Offset < 0, "Camera pans in both directions")
	render(finale + Sequence.OceanBurst + 0.18, 1, false, "AdminEgg", 2, { Config.AdminPet })
	local jellyShell = fragments(1)[1]
	check(#jellyShell:GetChildren() == 2 and #named("HatchBurstBubble") >= 16, "Jelly parts and releases bubbles")
	check(hasShellPart(jellyShell, "Legendary_Jelly_Shell"), "Jelly uses its own curved shell")
	check(not named("HatchEggStage")[1].Visible, "Jelly shell hands off to the burst")
	local start = finale + Sequence.OceanBurst + Sequence.RouletteDelay
	local fill = start + Sequence.OceanStop
	render(fill + 0.24, 1, false, "AdminEgg", 2, { Config.AdminPet })
	local landedY = petArt()[1].Position.Y.Offset
	render(fill + 0.86, 1, false, "AdminEgg", 2, { Config.AdminPet })
	check(petArt()[1].Position.Y.Offset < landedY - 25, "The granted pet swims in the payoff")
	check(named("HatchContinue")[1].Visible, "Continue returns after the payoff starts")
	local guarantee = false
	for _, descendant in named("HatchPetResult")[1]:GetDescendants() do
		if descendant:IsA("TextLabel") then
			guarantee = guarantee or descendant.Text:find("Guaranteed", 1, true) ~= nil
		end
	end
	check(guarantee, "Admin Egg still displays its guarantee on the reward")

	render(nil, 3, true)
	check(#named("HatchReferenceEffects") == 0, "Effects off skips decorative layers")
	check(#named("HatchEggLayers") == 0, "Effects off skips the clicks")
	check(#petArt() == 3, "Effects off loads only the granted pets")
	check(#named("HatchPedestals") == 1, "Effects off keeps the static podiums")
	check(#named("HatchEpicDim") + #named("HatchSkyWash") == 0, "Effects off skips mood changes")
	check(close(named("HatchPedestalRim")[1].Color, Color3.fromRGB(255, 185, 75)), "Effects off keeps the default rim")
	check(named("HatchContinue")[1].Visible, "Effects off reveals result immediately")
	for _, item in named("HatchPetResult") do
		check(item.GroupTransparency == 0, "Effects off shows all pets")
	end
	-- Badges: NEW! for a new kind, the count for a duplicate, none without marks.
	local function badges()
		local texts = {}
		for _, label in named("HatchPetBadgeText") do
			table.insert(texts, label.Text)
		end
		table.sort(texts)
		return table.concat(texts, "|")
	end
	render(12, 3, false, nil, nil, nil, { marks = { { fresh = true, owned = 1 }, { owned = 2 }, {} } })
	check(badges() == "NEW!|You have 2", "NEW! and duplicate badges")
	for _, badge in named("HatchPetBadge") do
		check(badge.BackgroundTransparency < 0.5, "Badges shown after the reveal")
	end
	render(burst + Sequence.RouletteDelay + 0.5, 3, false, nil, nil, nil, { marks = { { fresh = true, owned = 1 } } })
	check(named("HatchPetBadge")[1].BackgroundTransparency == 1, "No badge during the roulette")
	render(12, 1, false)
	check(#named("HatchPetBadge") == 0, "No badge without the server marks")
	-- Open again: the same egg and amount, only with the wins and room for it.
	local common = Config.find(Config.Eggs, "Common")
	-- The click itself is checked live in Play: a script cannot fire Activated.
	local again = {
		wins = common.cost * 3,
		inventory = { pets = {} },
		request = function() end,
	}
	local sameEgg = {}
	for _, def in Config.eggPets("Common") do
		table.insert(sameEgg, def)
	end
	while #sameEgg < 3 do
		table.insert(sameEgg, sameEgg[1])
	end
	render(1, 3, false, nil, nil, sameEgg, again)
	check(not named("HatchOpenAgain")[1].Visible, "No Open again before the result")
	render(12, 3, false, nil, nil, sameEgg, again)
	local againFrame = named("HatchOpenAgain")[1]
	check(againFrame and againFrame.Visible, "Open again after the result")
	-- U.Button keeps its caption in a child label.
	local function caption()
		local texts = {}
		for _, item in named("HatchOpenAgain")[1]:GetDescendants() do
			if item:IsA("TextLabel") or item:IsA("TextButton") then
				table.insert(texts, item.Text)
			end
		end
		return table.concat(texts, " ")
	end
	check(string.find(caption(), Config.format(common.cost * 3), 1, true) ~= nil, "Open again shows the price")
	check(
		againFrame.Position.Y.Offset == named("HatchContinue")[1].Position.Y.Offset,
		"Open again stands beside Continue"
	)
	render(
		12,
		3,
		false,
		nil,
		nil,
		sameEgg,
		{ wins = common.cost * 3 - 1, inventory = again.inventory, request = again.request }
	)
	check(#named("HatchOpenAgain") == 0, "No Open again without the wins")
	local full = {}
	for i = 1, 58 do
		full[i] = { uid = "full-" .. i }
	end
	render(
		12,
		3,
		false,
		nil,
		nil,
		sameEgg,
		{ wins = common.cost * 3, inventory = { pets = full }, request = again.request }
	)
	check(#named("HatchOpenAgain") == 0, "No Open again without room")
	render(12, 3, false, nil, nil, sameEgg, { wins = common.cost * 3, inventory = again.inventory })
	check(#named("HatchOpenAgain") == 0, "No Open again without a request")
	render(
		12,
		1,
		false,
		nil,
		2,
		{ Config.eggPets("Common", 2)[1] },
		{ wins = common.cost * 10, inventory = again.inventory, request = again.request }
	)
	check(string.find(caption(), Config.format(common.cost * 10), 1, true) ~= nil, "World 2 price")
	render(nil, 1, false)
	task.wait(1)
	check(named("HatchTapArea")[1].Visible, "Live stage waits for the clicks")
	check(not named("HatchContinue")[1].Visible, "No result without clicks")
	local podium = named("HatchPedestals")[1]
	root:unmount()
	root = ReactRoblox.createRoot(gui)
	task.wait(0.05)
	check(podium.Parent == nil, "Closing the stage releases the podium")
	check(
		game:GetService("SoundService"):FindFirstChild("HatchCinematicsSound") == nil,
		"Closing the stage releases audio voices"
	)
	render(12, 1, false)
	check(#named("HatchPedestals") == 1, "The next stage gets one podium group")
	return { assertions = assertions, worlds = 2, eggTypes = #Config.Eggs, counts = { 1, 3 }, profilesChanged = false }
end)
root:unmount()
gui:Destroy()
assert(ok, tostring(result))
return result
