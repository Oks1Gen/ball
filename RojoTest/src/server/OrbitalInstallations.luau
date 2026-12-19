--!strict
local Shared = game.ReplicatedStorage.Shared
local Course = require(Shared.OrbitalCourse)
local Refs = require(Shared.WorldRefs)
local Props = require(script.Parent.OrbitalProps)

local Installations = {}
local VERSION = 2
local C, V = Color3.fromRGB, Vector3.new
local deck, steel, trim = C(157, 172, 190), C(49, 62, 82), C(109, 128, 150)
local blue, mint, gold = C(65, 113, 181), C(108, 188, 180), C(228, 163, 71)
local copper, terracotta, warm = C(183, 89, 62), C(181, 75, 43), C(255, 184, 87)
type Context = { root: Instance, frame: CFrame, accent: Color3 }

-- Installations face the field. Their x axis runs along the field and the
-- pitch-facing edge of each mounting deck is at |x| = 61.2 in course space.
local function site(context: Context, name: string, side: number, along: number, inner: boolean?): (Model, CFrame)
	local x, y = if inner then 51.6 else 80.4, if inner then 0 else 1.2
	local frame = context.frame * CFrame.new(side * x, y, along) * CFrame.Angles(0, -side * math.pi / 2, 0)
	local model = Props.model(context.root, name, frame)
	model:SetAttribute("CourseSide", side)
	model:SetAttribute("PromenadeFixture", inner == true)
	return model, frame
end

local function supplies(context: Context, side: number, along: number, accent: Color3, name: string)
	local node, frame = site(context, name, side, along, true)
	Props.cargo(node, frame * CFrame.new(-5.4, 0, 0), accent)
	Props.console(node, frame * CFrame.new(5.4, 0, 0), context.accent)
end

local function dock(context: Context, name: string, along: number, width: number, height: number, ship: boolean)
	local node, frame = site(context, name, 1, along)
	Props.hangar(node, frame, context.accent, blue, width, height)
	Props.shuttle(node, frame * CFrame.new(if ship then 4.8 else -4.8, 1.2, 1.2), context.accent)
	Props.cargo(node, frame * CFrame.new(if ship then -11 else 7.2, 1.2, 7.2), gold)
end

local function neptune(context: Context)
	local node, frame = site(context, "DeepSpaceCommunicationArray", -1, 84)
	Props.dish(node, frame, context.accent, 28.8, 20.4, steel)
	node, frame = site(context, "TwinNavigationRelays", -1, -6)
	for _, x in { -13.2, 13.2 } do
		Props.dish(node, frame * CFrame.new(x, 0, 0), context.accent, 14.4, 10.8, trim)
	end
	node, frame = site(context, "RefuellingStation", -1, -99.6)
	Props.cooling(node, frame, context.accent, 3)
	dock(context, "ArrivalHangar", 59, 43.2, 14.4, true)
	dock(context, "ShuttleServiceBay", -36, 31.2, 10.8, false)
	node, frame = site(context, "DepartureControl", 1, -115.2)
	Props.observation(node, frame, context.accent)
	supplies(context, -1, 45.6, blue, "AntennaServiceTools")
	supplies(context, 1, 23, gold, "DocksideFreight")
end

local function uranus(context: Context)
	for i, along in { 100.8, 21.6, -72 } do
		local node, frame = site(context, "CryogenicLoop" .. i, -1, along)
		Props.cooling(node, frame, context.accent, 5 - i)
	end
	local node, frame = site(context, "InclinationGyroscope", 1, 72)
	Props.gyroscope(node, frame, context.accent, 13.2)
	node, frame = site(context, "CryogenicExchangers", 1, -13.2)
	Props.radiator(node, frame, mint, 6)
	node, frame = site(context, "CalibrationCradle", 1, -103.2)
	Props.gyroscope(node, frame, mint, 8.4)
	supplies(context, -1, -121.2, mint, "CoolantControls")
	supplies(context, 1, 51.6, mint, "GyroscopeServiceDeck")
end

local function saturn(context: Context)
	local node, frame = site(context, "RingViewingTerrace", -1, 97.2)
	Props.grandstand(node, frame, gold)
	node, frame = site(context, "PrimaryRingTelescope", -1, 33.6)
	Props.telescope(node, frame, context.accent, 4.2, 12)
	node, frame = site(context, "RingViewingPavilion", -1, -36)
	Props.grandstand(node, frame, gold)
	node, frame = site(context, "OuterRingTelescope", -1, -107)
	Props.telescope(node, frame, context.accent, 3, 8.4)
	node, frame = site(context, "OrbitalMaintenanceGantry", 1, 70.8)
	Props.crane(node, frame, context.accent)
	node, frame = site(context, "RingServiceWorkshop", 1, -9.6)
	Props.hangar(node, frame, context.accent, gold, 32.4, 9.6)
	Props.rover(node, frame * CFrame.new(4.8, 1.2, 4.8), context.accent, gold)
	node, frame = site(context, "ReplacementSatelliteCradle", 1, -99.6)
	Props.satellite(node, frame, context.accent)
	supplies(context, -1, 9.6, gold, "OpticalInstrumentCases")
	supplies(context, 1, -42, gold, "RepairParts")
end

local function jupiter(context: Context)
	for i, along in { 99.6, 8.4, -93.6 } do
		local node, frame = site(context, "StormChamberBank" .. i, -1, along)
		Props.stormLab(node, frame, context.accent, if i == 2 then 2 else 3)
	end
	local node, frame = site(context, "GreatRedSpotRadar", 1, 79.2)
	Props.dish(node, frame, context.accent, 26.4, 24, copper)
	node, frame = site(context, "PressureMonitorStation", 1, -3.6)
	Props.observation(node, frame, context.accent:Lerp(warm, 0.26))
	node, frame = site(context, "StormProbeCradles", 1, -96)
	Props.cooling(node, frame, context.accent, 4)
	supplies(context, -1, -34.8, copper, "ChamberSampleCases")
	supplies(context, 1, 25.2, copper, "RadarInstruments")
end

local function mars(context: Context)
	for i, along in { 91.2, 2.4 } do
		local node, frame = site(context, "RoverWorkshop" .. i, -1, along)
		Props.hangar(node, frame, context.accent, terracotta, if i == 1 then 34.8 else 28.8, 10.8)
		Props.rover(node, frame * CFrame.new(-6, 1.2, 9.6), context.accent, if i == 1 then gold else terracotta)
		Props.cargo(node, frame * CFrame.new(6, 1.2, 10.8), terracotta)
	end
	local node, frame = site(context, "RoverStagingYard", -1, -90)
	Props.block(node, "RoverPad", frame, V(34.8, 1.2, 22.8), V(0, 0.6, 0), steel)
	Props.rover(node, frame * CFrame.new(-9.6, 1.2, 1.2), context.accent, terracotta)
	Props.sampleTray(node, frame * CFrame.new(7.2, 1.2, -3.6), terracotta)
	node, frame = site(context, "SurveyRadar", 1, 106.8)
	Props.dish(node, frame, context.accent, 18, 12, terracotta)
	for i, along in { 45.6, -33.6, -108 } do
		node, frame = site(context, "SurveySolarArray" .. i, 1, along)
		Props.solarWing(node, frame, context.accent, if i == 2 then 2 else 3)
	end
	node, frame = site(context, "RedSoilSamples", -1, -33.6, true)
	Props.sampleTray(node, frame, terracotta)
	supplies(context, 1, 17, terracotta, "SurveyFieldKit")
end

local function earth(context: Context)
	for i, along in { 100.8, 22.8, -82.8 } do
		local node, frame = site(context, "HydroponicsGreenhouse" .. i, -1, along)
		Props.greenhouse(node, frame, context.accent, if i == 2 then 38.4 else 28.8, 8.4 + (i % 3) * 2.4)
	end
	local node, frame = site(context, "BluePlanetObservationTower", 1, 82.8)
	Props.observation(node, frame, context.accent)
	node, frame = site(context, "SatelliteRefitYard", 1, -1.2)
	Props.satellite(node, frame, context.accent)
	node, frame = site(context, "ReturnCapsuleHangar", 1, -90)
	Props.hangar(node, frame, context.accent, blue, 28.8, 9.6)
	Props.cargo(node, frame * CFrame.new(0, 1.2, 8.4), mint)
	supplies(context, -1, -127.2, mint, "IrrigationCabinet")
	supplies(context, 1, -36, blue, "SatelliteSpareParts")
end

local function venus(context: Context)
	for i, along in { 100.8, 16.8, -86.4 } do
		local node, frame = site(context, "AtmosphereSamplingDome" .. i, -1, along)
		Props.dome(node, frame, context.accent, if i == 1 then 13.2 else 9.6)
	end
	for i, along in { 86.4, 0, -92.4 } do
		local node, frame = site(context, "HeatRejectionBank" .. i, 1, along)
		Props.radiator(node, frame, context.accent, if i == 1 then 7 else 5)
	end
	supplies(context, -1, -37.2, gold, "AtmosphericCapsules")
	supplies(context, 1, 33.6, gold, "ExchangerValveControls")
end

local function mercury(context: Context)
	for i, along in { 110.4, 37.2, -38.4, -111.6 } do
		local node, frame = site(context, "SunwardHeatShield" .. i, -1, along)
		Props.shield(node, frame, warm)
	end
	local node, frame = site(context, "MercuryCraterSurveyDome", 1, 100.8)
	Props.dome(node, frame, warm, 10.8)
	node, frame = site(context, "MercurySurveyApron", 1, 22.8)
	Props.block(node, "SurveyDeck", frame, V(36, 1.2, 24), V(0, 0.6, 0), steel)
	Props.rover(node, frame * CFrame.new(-9.6, 1.2, 1.2), warm, trim)
	Props.sampleTray(node, frame * CFrame.new(7.2, 1.2, 2.4), C(112, 103, 105))
	node, frame = site(context, "SolarObservatory", 1, -83)
	Props.telescope(node, frame, warm, 5.4, 15.6)
	supplies(context, -1, -126, warm, "ShieldMaintenanceTools")
	supplies(context, 1, -35, warm, "CraterSurveyInstruments")
end

local buildSites = { neptune, uranus, saturn, jupiter, mars, earth, venus, mercury }
local frontage = {
	{ west = "AntennaFeed", east = "DockPower", tint = blue },
	{ west = "CoolantManifold", east = "GyroscopePower", tint = mint },
	{ west = "TelescopeControl", east = "GantryHydraulics", tint = gold },
	{ west = "StormSampleLine", east = "RadarPower", tint = copper },
	{ west = "RoverRecharging", east = "ArrayPower", tint = terracotta },
	{ west = "HydroponicPlanter", east = "SatellitePower", tint = mint },
	{ west = "AtmosphereSampleLine", east = "RadiatorCoolant", tint = gold },
	{ west = "HeatShieldPower", east = "CraterSampleLine", tint = warm },
}

local function promenade(context: Context, side: number, tint: Color3, length: number, index: number)
	local sideName = if side < 0 then "West" else "East"
	local frame = context.frame * CFrame.new(80.4 * side, 0, 0)
	local bridge = Props.model(context.root, sideName .. "EquipmentDeck", frame)
	bridge:SetAttribute("CourseSide", side)
	Props.block(bridge, "Deck", frame, V(38.4, 4.8, length), V(0, -1.2, 0), deck:Lerp(tint, 0.15))
	Props.block(bridge, "ServiceLane", frame, V(14.4, 0.07, length), V(-side * 28.8, 0.012, 0), deck:Lerp(tint, 0.19))
	Props.block(bridge, "OuterBeam", frame, V(1.2, 2.4, length), V(side * 18.6, 2.4, 0), steel)
	Props.light(bridge, frame, V(0.42, 0.22, length - 2.4), V(side * 18.6, 3.68, 0), context.accent)
	for z = -length / 2 + 12, length / 2 - 2.4, 24 do
		Props.block(bridge, "WingJoist", frame, V(45.6, 3.6, 2.4), V(-side * 3.6, -5.4, z), steel)
		Props.block(bridge, "OuterRib", frame, V(1.2, 7.2, 2.4), V(side * 18.6, -2.4, z), trim)
	end
	for _, along in { 123.6, 86.4, 44.4, 0, -44.4, -86.4, -128.4 } do
		local pose = context.frame * CFrame.new(side * 39.6, 0, along)
		local lamp = Props.model(context.root, sideName .. "PromenadeLamp", pose)
		lamp:SetAttribute("CourseSide", side)
		lamp:SetAttribute("PromenadeFixture", true)
		Props.lamp(lamp, pose, context.accent)
	end
	local category = frontage[index]
	local name = if side < 0 then category.west else category.east
	for slot, along in { 110.4, 75.6, -7.2, -69.6, -107.2 } do
		local node, pose = site(context, name .. slot, side, along, true)
		if index == 6 and side < 0 then
			Props.planter(node, pose, context.accent)
		elseif slot % 2 == 0 then
			Props.serviceLine(node, pose, category.tint, 16.8)
			Props.console(node, pose * CFrame.new(12, 0, 0), context.accent)
		else
			Props.cargo(node, pose, category.tint)
		end
	end
end

-- Retire only shells generated by the previous OrbitalStation builder. The
-- field, marker, SolarGoal, bound parts and other authored models stay in place.
local previousDecor = {
	{ "DeepSpaceArray", "SignalRelay", "ShuttleDock" },
	{ "CryogenicReservoir", "RadiatorBank", "OrbitalGyroscope" },
	{ "RingObservationDeck", "ShuttleDock", "ServicingGantry" },
	{ "StormObservationVessel", "StormMonitor", "WeatherRadar" },
	{ "ShuttleDock", "SampleLaboratory", "SolarWings", "MarsRelay" },
	{ "OrbitalGreenhouse", "EarthObservationBay" },
	{ "AtmosphereObservatory", "ThermalRadiators" },
	{ "SunwardShields", "CraterSurveyLab", "MercuryScanner", "SolarHeatShields", "SolarObservatory" },
}

function Installations.apply(world: Instance)
	for index, palette in Course.Zones do
		local zone, field = Refs.zone(world, index), Refs.field(world, index)
		local environment = zone and zone:FindFirstChild("Environment")
		if not environment or not field or not field:IsA("BasePart") then
			continue
		end
		local current = environment:FindFirstChild("Installations")
		if current and current:GetAttribute("OrbitalInstallationsVersion") == VERSION then
			continue
		end

		local nextScene = Instance.new("Folder")
		nextScene.Name = "Installations"
		local context: Context = {
			root = nextScene,
			frame = field.CFrame * CFrame.new(0, field.Size.Y / 2, 0),
			accent = palette.accent,
		}
		for _, side in { -1, 1 } do
			promenade(context, side, palette.pitch, field.Size.Z, index)
		end
		buildSites[index](context)
		nextScene:SetAttribute("OrbitalInstallationsVersion", VERSION)

		local obsolete = { "ServiceModule", "WestApproachLights", "EastApproachLights" }
		for _, name in previousDecor[index] do
			table.insert(obsolete, name)
		end
		for _, child in environment:GetChildren() do
			if child == current or (child:IsA("Model") and table.find(obsolete, child.Name)) then
				child:Destroy()
			end
		end
		nextScene.Parent = environment
		task.wait()
	end
end

return Installations
