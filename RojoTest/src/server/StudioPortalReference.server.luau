--!strict
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
	return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Refs = require(ReplicatedStorage.Shared.WorldRefs)

local remote = Instance.new("RemoteFunction")
remote.Name = "StudioPortalReference"

type Lease = { foci: { BasePart } }
local leases: { [Player]: Lease } = {}

local function release(player: Player, lease: Lease?)
	if not lease or leases[player] ~= lease then
		return
	end
	leases[player] = nil
	for _, focus in lease.foci do
		player:RemoveReplicationFocus(focus)
	end
end

local function supportedGate(world: Instance, pose: CFrame, width: number): CFrame?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { world }
	params.RespectCanCollide = true
	local lowest, highest = math.huge, -math.huge
	local pads = { { center = width / 2 + 0.8, halfX = 1.25, z = 0, halfZ = 1.4 } }
	if width > 30 then
		table.insert(pads, { center = width / 2 - 2.35, halfX = 2.75, z = 0.15, halfZ = 1.95 })
	end
	-- Sample the corners, edge midpoints, and center of each footing.
	for _, pad in pads do
		for _, side in { -1, 1 } do
			for _, x in { -pad.halfX, 0, pad.halfX } do
				for _, z in { -pad.halfZ, 0, pad.halfZ } do
					local at = pose:PointToWorldSpace(Vector3.new(side * pad.center + x, 7, pad.z + z))
					local hit = workspace:Raycast(at, Vector3.new(0, -14, 0), params)
					if not hit or hit.Normal.Y < 0.96 then
						return nil
					end
					lowest = math.min(lowest, hit.Position.Y)
					highest = math.max(highest, hit.Position.Y)
				end
			end
		end
	end
	return if highest - lowest <= 0.07 then pose + Vector3.new(0, lowest - pose.Position.Y, 0) else nil
end

remote.OnServerInvoke = function(player: Player, action: string)
	if action == "release" then
		release(player, leases[player])
		return nil
	end
	if action ~= "prepare" or leases[player] then
		return nil
	end
	local first, second = Refs.world(1), Refs.world(2)
	local finish, spawn = Refs.finish(first), Refs.spawn(second)
	local field = Refs.field(first, 8)
	local oldPortal = Refs.portal(second)
	local foundation = oldPortal and (oldPortal:FindFirstChild("Foundation") or oldPortal:FindFirstChild("Step"))
	if
		not (
			first
			and second
			and finish
			and spawn
			and field
			and field:IsA("BasePart")
			and foundation
			and foundation:IsA("BasePart")
		)
	then
		return nil, "Финиш или Ocean Depths ещё не загружен."
	end
	local source = finish.Position + Vector3.new(0, -2, 2.42)
	-- Leave a narrow strip of grass outside each 2.5-stud footing.
	local goalWidth = field.Size.X - 4.36
	local exitAt = foundation.Position + Vector3.new(14, -0.6, -1)
	local forward = Vector3.new(0, 0, -1)
	local installed = Refs.reefGoal(first)
	local goal = if installed
		then installed:GetPivot()
		else supportedGate(first, CFrame.lookAlong(source, forward), goalWidth)
	local exit = supportedGate(second, CFrame.lookAlong(exitAt, Vector3.new(-0.82, 0, -0.57)), 17)
	if not goal or not exit then
		return nil, "У площадки портала нет ровной опоры."
	end
	local arrive = spawn.Position + Vector3.new(0, 0, -36)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { second }
	ray.RespectCanCollide = true
	local floor = workspace:Raycast(arrive + Vector3.yAxis * 6, -Vector3.yAxis * 12, ray)
	if not floor then
		return nil, "У площадки прибытия нет пола."
	end

	local lease: Lease = { foci = if workspace.StreamingEnabled then { finish, spawn, foundation } else {} }
	leases[player] = lease
	for _, focus in lease.foci do
		player:AddReplicationFocus(focus)
	end
	task.delay(30, function()
		release(player, lease)
	end)
	if workspace.StreamingEnabled then
		local ok, message = pcall(function()
			player:RequestStreamAroundAsync(goal.Position - forward * 53, 2)
			player:RequestStreamAroundAsync(floor.Position, 2)
		end)
		if not ok then
			release(player, lease)
			return nil, tostring(message)
		end
	end
	if leases[player] ~= lease then
		return nil
	end
	return { goal = goal, goalWidth = goalWidth, exit = exit, arrive = CFrame.lookAlong(floor.Position, forward) }
end

Players.PlayerRemoving:Connect(function(player)
	release(player, leases[player])
end)
remote.Parent = ReplicatedStorage
