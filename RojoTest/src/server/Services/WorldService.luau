--!strict
local Service: any = {}
local root = script.Parent.Parent
local hierarchy = require(root.MapHierarchy)
local refs = require(game.ReplicatedStorage.Shared.WorldRefs)

-- Streaming may evict a stand before the reveal (or while changing worlds).
-- Snapshot only the fitted display models, without prompts, signs or map geometry.
local function cacheHatchVisuals()
	local shared = game.ReplicatedStorage.Shared
	if shared:FindFirstChild("HatchVisuals") then
		return
	end
	local config = require(shared.GameConfig)
	local folder = Instance.new("Folder")
	folder.Name = "HatchVisuals"
	for w = 1, 3 do
		local world = refs.world(w)
		for _, egg in config.eggsForWorld(w) do
			local _, _, visual = refs.eggStation(world, egg.id)
			if visual and visual.Archivable then
				local copy = visual:Clone()
				copy.Name = tostring(w) .. "_" .. egg.id
				copy.Parent = folder
			end
		end
	end
	folder.Parent = shared
end

local function buildWorld1(): any
	require(root.SingleWorld).apply()
	local worlds = workspace:FindFirstChild("Map")
	local existing = worlds and worlds:FindFirstChild("World1")
	if existing then
		require(root.KickZoneMigration).apply(existing)
	end
	hierarchy.migrate()
	local layout = require(root.WorldLayout)
	for _, world in hierarchy.container():GetChildren() do
		if world.Name == "World1" then
			require(root.CourseLength).apply(world)
			layout.prepare(world)
		end
	end
	local map = require(root.MapBuilder).build()
	require(root.MapPolish).apply(map)
	require(root.MapSurfaceFix).apply(map)
	require(root.SkippingWorld).apply(map)
	require(root.ImportedFields).apply(map)
	require(root.BallStand).apply(map)
	require(root.EnvironmentRefresh).apply(map)
	require(root.EnvironmentRefresh).lighting()
	require(root.LobbyRankings).apply(map)
	require(root.LobbyDecorCleanup).apply(map)
	require(root.LobbyFlowers).apply(map)
	require(root.ImportedEggs).apply(map)
	require(root.SpawnGarden).apply(map)
	require(root.SpawnGardenPolish).apply(map)
	require(root.ExplorerOutpost).apply(map)
	require(root.PalmBeachScenery).apply(map)
	require(root.DesertDunesScenery).apply(map)
	require(root.CandyBeachScenery).apply(map)
	require(root.VioletValleyScenery).apply(map)
	require(root.EmberRiverScenery).apply(map)
	require(root.MoonlightScenery).apply(map)
	require(root.PolarExpeditionScenery).apply(map)
	require(root.SakuraFinaleScenery).apply(map)
	require(root.SakuraJapaneseScenery).apply(map)
	require(root.BiomeLengthExpansion).apply(map)
	require(root.SmallMapFlowers).apply(map)
	require(root.LobbyLayoutTwoAxes).apply(map)
	require(root.VolcanicEgg).apply(map)
	require(root.FootballPitches).apply(map)
	require(root.ZoneDividers).apply(map)
	require(root.MapCleanup).apply(map)
	hierarchy.organize(map)
	require(root.TrainingLaneSigns).apply(map)
	require(root.EggSigns).apply(map)
	require(root.LobbyRankings).style(map)
	require(root.SurfaceSeparation).apply(map)
	require(root.WorldGeometryPolish).apply(map)
	require(root.CompactLobbyLayout).apply(map)
	require(root.TrainingLaneThemes).apply(map)
	layout.apply(map)
	return map
end

local function authoredWorld1(container: Folder): Instance?
	local world = container:FindFirstChild("World1")
	local ocean = container:FindFirstChild("World2")
	if
		not world
		or world:GetAttribute("WorldLayoutVersion") ~= 1
		or world:GetAttribute("WorldLayoutReady") ~= true
		or world:GetAttribute("TransparentCleanupVersion") ~= 1
		or workspace:FindFirstChild("ProgressionMap")
		or (ocean and ocean:GetAttribute("OceanDepthsPreview") ~= true)
		or not refs.kickZoneFloor(world)
		or not refs.balls(world)
		or not refs.training(world)
	then
		return nil
	end
	for index = 1, 8 do
		if not refs.field(world, index) then
			return nil
		end
	end
	return world
end

function Service:Init(_context: any) end
function Service:Start()
	local container = hierarchy.container()
	local authored = authoredWorld1(container)
	-- The saved scene already has the compiled layout. Avoid moving it back
	-- through legacy folders and replicating the same geography again at startup.
	local map: any = authored or buildWorld1()
	require(root.WorldLighting).apply()
	require(root.BallShopStyle).apply(map)
	require(root.CourseRegions).apply(map)
	require(root.EntranceArchRemoval).apply(map)
	require(root.LobbyWalls).apply(map)
	require(root.KickZoneStyle).apply(map)
	local kickFloor = refs.kickZoneFloor(map)
	local editAura = kickFloor and kickFloor.Parent:FindFirstChild("GoldenKickZoneEditAura")
	if editAura then
		editAura:Destroy()
	end
	require(root.LobbyPaths).apply(map)
	require(root.LobbyLawn).apply(map)
	require(root.BallStandSigns).apply(map)
	require(root.TrainingLaneSigns).apply(map)
	require(root.FootballCityScenery).apply(map, authored ~= nil)
	require(root.FootballCityLandmarks).apply(map)
	require(root.CourseVoxelStyle).apply(map)
	require(root.CloudSea).apply(map)
	require(root.LobbySceneCleanup).apply(map)
	require(root.LobbyWallDecor).apply(map)
	require(root.LobbyDecorRemoval).apply(map)
	if not authored then
		require(root.TransparentCleanup).apply(container)
	end
	require(root.EggStandStyle).apply(map)
	require(root.ElementalEggStyle).apply(map)
	require(root.EggSigns).applySolar(map)
	local hdStuds = require(root.WorldHDStuds)
	for _, world in container:GetChildren() do
		if world.Name:match("^World%d+$") and world:FindFirstChild("Lobby") then
			hdStuds.apply(world)
		end
	end
	self.map = map
	require(root.WorldPlacement).apply(map)
	local orbital = require(root.OrbitalStation)
	self.world3 = orbital.apply(container, map)
	local ocean = refs.world(2)
	if ocean and not require(root.LobbyPortals).apply(map, ocean) then
		warn("[WorldTravel] Lobby portals could not be restyled")
	end
	local world2 = require(root.Gameplay.WorldTravel).prepare(map, self.world3)
	if world2 then
		require(root.ReefGoal).apply(map)
		if world2:GetAttribute("WorldScale") == nil then
			world2:SetAttribute("WorldScale", map:GetAttribute("WorldScale"))
		end
		require(root.OceanBallStand).apply(world2)
		require(root.OceanLobbyPaths).apply(world2)
		require(root.OceanTrainingLanes).apply(world2)
		require(root.TrainingLaneSigns).apply(world2)
		require(root.OceanEggStyle).apply(world2)
		require(root.ZoneDividers).applyOcean(world2, map)
		require(root.OceanShoreDetail).apply(world2)
		require(root.OceanGlowSites).apply(world2)
	end
	self.world2 = world2
	local workshop = require(root.PetWorkshopStation)
	workshop.install(map)
	if self.world3 then
		require(root.BallStandSigns).apply(self.world3)
		require(root.TrainingLaneSigns).apply(self.world3)
	end
	workshop.install(self.world3)
	require(root.OrbitalEggStyle).apply(self.world3)
	cacheHatchVisuals()
	if world2 then
		workshop.install(world2)
		orbital.installGate(world2)
	end
	local premiumLanes = require(root.PremiumTrainingLanes)
	local premiumEggs = require(root.PremiumEggStands)
	premiumLanes.apply(map, 1)
	require(root.LaneCraft).apply(map)
	premiumEggs.apply(map, 1)
	if world2 then
		premiumLanes.apply(world2, 2)
		premiumEggs.apply(world2, 2)
	end
	if self.world3 then
		premiumLanes.apply(self.world3, 3)
		premiumEggs.apply(self.world3, 3)
	end
	local palette = require(root.WorldPalette)
	palette.apply(map, 1)
	palette.apply(world2, 2)
	palette.apply(self.world3, 3)
end
return Service
