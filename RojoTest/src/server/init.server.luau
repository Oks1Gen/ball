--!strict
-- All services are initialized before any starts. Scene migrations retain their existing guards.
local Profiles = require(script.Services.ProfileService)
local World = require(script.Services.WorldService)
local CharacterSpawn = require(script.CharacterSpawn)
local spawnRemote = CharacterSpawn.open()
local context = { ProfileStore = require(game.ServerStorage.ServerPackages.ProfileStore) }
local services = { Profiles, World }
for _, service in services do
	service:Init(context)
end
for _, service in services do
	service:Start()
end
CharacterSpawn.start(spawnRemote, World.map, World.world2, World.world3)
require(script.SkippingGame).start(World.map, World.world2, World.world3)
print("[Ball] Server started - BUILD stack-1")
local shared = game.ReplicatedStorage.Shared
require(script.SunforgePhoenix).install(shared.PetTemplates)
require(shared.PetVisuals).prepare()
task.defer(require(script.PremiumPetModels).install, shared.PetTemplates)
