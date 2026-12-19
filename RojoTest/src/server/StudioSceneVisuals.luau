--!strict
local RunService = game:GetService("RunService")
local Refs = require(game.ReplicatedStorage.Shared.WorldRefs)

local Scene = {}

-- The two saved Edit effects are authored from the same builders used in Play.
function Scene.apply(world: Instance): (Model?, Model?)
	assert(RunService:IsStudio() and not RunService:IsRunning(), "Scene authoring requires Studio Edit")
	local floor = Refs.kickZoneFloor(world)
	local client = game.StarterPlayer.StarterPlayerScripts.Client
	local aura = if floor then require(client.Controllers.KickZoneAura).placeEditPose(floor) else nil
	return require(script.Parent.ReefGoal).apply(world), aura
end

return Scene
