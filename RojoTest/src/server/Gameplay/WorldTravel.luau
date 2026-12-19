--!strict
local Shared = game.ReplicatedStorage.Shared
local Refs = require(Shared.WorldRefs)
local Config = require(Shared.GameConfig)
local Worlds = require(Shared.Worlds)
local Course = require(Shared.Core.CourseProgress)
local ProfileData = require(Shared.Core.ProfileData)
local Spawn = require(Shared.SpawnProtocol)

local Travel = {}

local function portalPlacement(arena: Instance): (Model?, CFrame?)
	local portal = Refs.portal(arena)
	local step = portal and (portal:FindFirstChild("Step") or portal:FindFirstChild("Foundation"))
	if not portal or not step or not step:IsA("BasePart") then
		return nil, nil
	end
	local center = step.Position + step.CFrame.LookVector * (step.Size.Z / 2 + 5)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(center + Vector3.yAxis * 3, -Vector3.yAxis * 12, params)
	if not hit then
		return nil, nil
	end
	local point = Vector3.new(center.X, hit.Position.Y + 0.045, center.Z)
	return portal, CFrame.lookAt(point, point + step.CFrame.LookVector)
end

local function installZone(portal: Model, frame: CFrame)
	local previous = portal:FindFirstChild("TravelZone")
	local zone: BasePart = if previous and previous:IsA("BasePart") then previous else Instance.new("Part")
	zone.Name = "TravelZone"
	zone.Size = Vector3.new(14, 0.05, 10)
	zone.CFrame = frame
	zone.Anchored, zone.CastShadow = true, false
	zone.CanCollide, zone.CanTouch, zone.CanQuery = false, false, false
	zone.Transparency = 1
	zone:SetAttribute("PartRole", "InteractionZone")
	zone:SetAttribute("Purpose", "Bounds of the world selection portal")
	zone:SetAttribute("PortalDestination", portal:GetAttribute("PortalDestination"))
	zone.Parent = portal
end

function Travel.prepare(first: Instance, third: Instance?): Instance?
	local second = Refs.world(2)
	if not second or second:GetAttribute("OceanDepthsPreview") ~= true then
		return nil
	end
	local portal1, cf1 = portalPlacement(first)
	local portal2, cf2 = portalPlacement(second)
	if not (portal1 and cf1 and portal2 and cf2 and Refs.kickZoneFloor(second)) then
		warn("[WorldTravel] Ocean Depths needs both portals and an arrival floor")
		return nil
	end
	for index = 1, 8 do
		if not Refs.field(second, index) then
			warn("[WorldTravel] Ocean Depths is missing field " .. index)
			return nil
		end
	end
	installZone(portal1, cf1)
	installZone(portal2, cf2)
	if third then
		local returnPortal, returnFrame = portalPlacement(third)
		if returnPortal and returnFrame then
			installZone(returnPortal, returnFrame)
		end
	end
	return second
end

export type Context = {
	states: { [Player]: any },
	arenas: { [number]: any },
	rootFor: (Player) -> (BasePart?, Humanoid?),
	stopTraining: (Player, boolean?) -> (),
	publish: (Player, string?) -> (),
	effect: RemoteEvent,
}

local function arrive(context: Context, player: Player, state: any, root: BasePart, world: number, pose: CFrame)
	state.blockedLane = nil
	state.auto = false
	ProfileData.changeWorld(state.data, world)
	-- Hold physics on the server until the client receives the distant pose.
	-- The goal cinematic already keeps its root anchored until arrival.
	if root:CanSetNetworkOwnership() then
		root:SetNetworkOwner(nil)
		task.delay(0.5, function()
			if player.Character and root.Parent == player.Character and root:CanSetNetworkOwnership() then
				root:SetNetworkOwnershipAuto()
			end
		end)
	end
	root.CFrame = pose
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	context.publish(player)
	context.effect:FireClient(player, "World", world)
end

local function streamArrival(player: Player, floor: BasePart): boolean
	if not workspace.StreamingEnabled then
		return true
	end
	player:AddReplicationFocus(floor)
	local streamed = pcall(player.RequestStreamAroundAsync, player, floor.Position, 3)
	task.delay(1.5, function()
		if player.Parent then
			player:RemoveReplicationFocus(floor)
		end
	end)
	return streamed
end

function Travel.build(context: Context): (Player, number) -> ()
	return function(player, destination)
		if not Worlds[destination] then
			return
		end
		local state = context.states[player]
		local root, humanoid = context.rootFor(player)
		local character = player.Character
		local target = context.arenas[destination]
		if not (state and character and root and humanoid and target) or state.worldTravelPending then
			return
		end
		local data = state.data
		local source = data.world
		local zone = Refs.portalZone(context.arenas[source])
		local forward = zone and zone:GetAttribute("PortalDestination")
		if typeof(forward) == "number" and destination > source and destination ~= forward then
			return
		end
		local floor = Refs.kickZoneFloor(target)
		local function canTravel(): boolean
			return context.states[player] == state
				and state.data == data
				and data.world == source
				and destination ~= source
				and player.Character == character
				and character:GetAttribute(Spawn.Ready) == true
				and humanoid.Health > 0
				and player:GetAttribute("AdminFlight") ~= true
				and player:GetAttribute("DevPreviewWorld") == nil
				and os.clock() >= state.busyUntil
				and zone ~= nil
				and Refs.insidePortal(zone, root.Position)
		end
		if not (floor and canTravel()) or os.clock() < (state.nextWorldTravel or 0) then
			return
		end
		state.nextWorldTravel = os.clock() + 0.8
		if not Course.canTravel(data, destination) then
			context.publish(player, "Finish practicing in " .. Worlds[destination - 1].name)
			return
		end
		state.worldTravelPending = true
		local streamed = streamArrival(player, floor)
		state.worldTravelPending = nil
		if not canTravel() or not Course.canTravel(data, destination) then
			return
		end
		if not streamed then
			context.publish(player, "The destination could not load. Try again.")
			return
		end
		local position = Config.kickZoneCharacterPose(target, root, humanoid, Config.KickZoneStandFromFront)
		context.stopTraining(player)
		arrive(context, player, state, root, destination, position)
	end
end

function Travel.reefShot(context: Context): (Player, () -> boolean) -> (() -> Vector3?)?
	return function(player, isCurrent)
		local state = context.states[player]
		local data = state and state.data
		local source = data and data.world
		if source ~= 1 and source ~= 2 then
			return nil
		end
		local destination = source + 1
		local target = context.arenas[destination]
		local floor = Refs.kickZoneFloor(target)
		local character = player.Character
		local root, humanoid = context.rootFor(player)
		local function eligible(): boolean
			return data ~= nil
				and context.states[player] == state
				and state.data == data
				and data.world == source
				and Course.canTravel(data, destination)
				and player.Character == character
				and character ~= nil
				and character:GetAttribute(Spawn.Ready) == true
				and player:GetAttribute("AdminFlight") ~= true
				and player:GetAttribute("DevPreviewWorld") == nil
				and humanoid ~= nil
				and humanoid.Health > 0
		end
		if not (target and floor and root and humanoid and eligible()) then
			return nil
		end
		local consumed = false
		return function()
			if consumed or not player.Parent or not isCurrent() or not eligible() then
				return nil
			end
			consumed = true
			-- The portal has covered the view. Stream the destination only after
			-- the course focus has been released, so the two worlds do not compete.
			if not (streamArrival(player, floor) and isCurrent() and eligible() and floor:IsDescendantOf(target)) then
				return nil
			end
			local pose = Config.kickZoneCharacterPose(target, root, humanoid, Config.KickZoneStandFromFront)
			arrive(context, player, state, root, destination, pose)
			return pose.Position
		end
	end
end

return Travel
