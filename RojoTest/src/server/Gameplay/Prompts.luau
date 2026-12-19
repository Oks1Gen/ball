--!strict
-- World interaction prompts: the eggs, the item stands and
-- the admin egg. Every handler checks that the player really is in the arena
-- that owns the prompt.
-- A prop that is missing from the map is reported and skipped: the install
-- must never raise, or the whole server would start without a single session.
local Prompts = {}
local OceanCatalog = require(game.ReplicatedStorage.Shared.OceanEggCatalog)
local WorldRefs = require(game.ReplicatedStorage.Shared.WorldRefs)
local BallPurchases = require(game.ReplicatedStorage.Shared.BallPurchases)
local BallVisuals = require(game.ReplicatedStorage.Shared.BallVisuals)
local Tutorial = require(game.ReplicatedStorage.Shared.Core.Tutorial)
local PremiumOffers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)

export type Context = {
	states: { [Player]: any },
	Config: any,
	effect: RemoteEvent,
	kickTiming: any,
	publish: (Player, string?) -> (),
	stopTraining: (Player, boolean?) -> (),
	arenaFor: (Player) -> any,
	rootFor: (Player) -> (any, any),
	promptPurchase: (Player, string) -> (),
}

function Prompts.install(context: Context, map: any, world2: Instance?, world3: Instance?)
	-- The stand buys or equips on the spot. A new ball gets the unlock reveal
	-- instead of a text notice; the price check stays in BallPurchases.
	local function buyBall(player: Player, id: any)
		local s = context.states[player]
		if type(id) ~= "string" then
			return
		end
		if os.clock() < s.busyUntil then
			context.publish(player, "Wait for your throw to finish")
			return
		end
		context.kickTiming.cancel(player)
		local owned = s.data.stones[id] == true
		local success, message = BallPurchases.buyOrEquip(s.data, id)
		if success then
			Tutorial.ball(s.data, id)
		end
		if success and not owned then
			context.publish(player)
			context.effect:FireClient(player, "BallUnlocked", id)
		else
			context.publish(player, message)
		end
	end
	local function installBalls(arena: any)
		local stand = WorldRefs.balls(arena)
		if not stand then
			warn("[Ball] " .. arena.Name .. " has no BallShop")
			return
		end
		for _, prompt in stand:GetDescendants() do
			local anchor = prompt.Parent
			local id = prompt:GetAttribute("BallId")
			if prompt:IsA("ProximityPrompt") and typeof(id) == "string" and anchor and anchor:IsA("BasePart") then
				if arena.Name == "World2" then
					prompt.ObjectText = BallVisuals.displayName(id, 2)
				end
				prompt.Triggered:Connect(function(player)
					local root, humanoid = context.rootFor(player)
					if
						context.states[player]
						and context.arenaFor(player) == arena
						and root
						and humanoid
						and humanoid.Health > 0
						and (root.Position - anchor.Position).Magnitude <= 15
					then
						buyBall(player, id)
					end
				end)
			end
		end
	end
	installBalls(map)
	if world2 then
		local source = WorldRefs.balls(map)
		local destination = WorldRefs.balls(world2)
		if source and destination then
			for _, slot in source.Displays:GetChildren() do
				local target = destination.Displays:FindFirstChild(slot.Name)
				local anchor = target and target:FindFirstChild("PurchaseAnchor")
				local prompt = slot:FindFirstChild("BallPurchasePrompt", true)
				if anchor and prompt and not anchor:FindFirstChild(prompt.Name) then
					prompt:Clone().Parent = anchor
				end
				local labelAnchor = target and target:FindFirstChild("LabelAnchor")
				local label = labelAnchor and labelAnchor:FindFirstChildWhichIsA("BillboardGui")
				if label then
					label:AddTag("BallStandSign")
				end
				local ball = target and target:FindFirstChild("Ball")
				if ball and typeof(ball:GetAttribute("DisplayBaseLocal")) == "CFrame" then
					ball:AddTag("BallStandPreview")
				end
			end
		end
		installBalls(world2)
	end
	if world3 then
		installBalls(world3)
	end
	local function eggAnchor(arena: any, id: string): BasePart?
		local _, anchor = WorldRefs.eggStation(arena, id)
		return anchor
	end
	local function installEgg(arena: any, id: string)
		local anchor = eggAnchor(arena, id)
		local prompt = anchor and anchor:FindFirstChildWhichIsA("ProximityPrompt", true)
		if anchor and not prompt and arena ~= map then
			local source = eggAnchor(map, if id == "AdminEgg" then "SolarCrown" else id)
			local template = source and source:FindFirstChildWhichIsA("ProximityPrompt", true)
			if template then
				local clone = template:Clone()
				clone.Parent = anchor
				prompt = clone
			end
		end
		if not anchor or not prompt then
			warn("[Ball] " .. arena.Name .. " has no prompt for the egg " .. id)
			return
		end
		local world = if arena == world3 then 3 elseif arena == world2 then 2 else 1
		local ocean = OceanCatalog.find(id, world)
		if ocean then
			prompt.ObjectText = ocean.name
		elseif world == 3 then
			local egg = context.Config.find(context.Config.eggsForWorld(world), id)
			if egg then
				prompt.ObjectText = egg.name
			end
		end
		prompt.Triggered:Connect(function(player)
			local root, humanoid = context.rootFor(player)
			if
				context.states[player]
				and context.arenaFor(player) == arena
				and root
				and humanoid
				and humanoid.Health > 0
				and (root.Position - anchor.Position).Magnitude <= prompt.MaxActivationDistance + 2
			then
				if id == "AdminEgg" then
					context.effect:FireClient(player, "AdminEgg", {})
				else
					context.effect:FireClient(player, "Egg", id)
				end
			end
		end)
	end
	for _, arena in { map, world2, world3 } do
		local scenery = WorldRefs.eggs(arena)
		if not scenery then
			warn("[Ball] " .. arena.Name .. " has no EggShop")
			continue
		end
		local ocean = arena == world2
		for _, egg in context.Config.eggsForWorld(if arena == world3 then 3 elseif ocean then 2 else 1) do
			installEgg(arena, egg.id)
		end
		if ocean then
			installEgg(arena, "AdminEgg")
		end
		local world = if arena == world3 then 3 elseif ocean then 2 else 1
		local function connect(model: Instance?, offer: string)
			local anchor = model and model:FindFirstChild("PremiumPurchaseAnchor", true)
			local prompt = anchor and anchor:FindFirstChildWhichIsA("ProximityPrompt")
			if not anchor or not anchor:IsA("BasePart") or not prompt then
				return
			end
			prompt.Triggered:Connect(function(player)
				local state = context.states[player]
				local root, humanoid = context.rootFor(player)
				if
					state
					and state.data.world == world
					and context.arenaFor(player) == arena
					and root
					and humanoid
					and humanoid.Health > 0
					and os.clock() >= state.busyUntil
					and not player:GetAttribute("AdminFlight")
					and not player:GetAttribute("DevPreviewWorld")
					and (root.Position - anchor.Position).Magnitude <= prompt.MaxActivationDistance + 2
				then
					context.promptPurchase(player, offer)
				end
			end)
		end
		local lanes = WorldRefs.training(arena)
		local laneOffer = PremiumOffers.Lanes[world]
		if lanes and laneOffer then
			connect(lanes:FindFirstChild("TrainingLane" .. PremiumOffers.LaneIndex), laneOffer.key)
		end
		for key, offer in PremiumOffers.Eggs do
			if offer.world == world then
				connect(scenery:FindFirstChild(offer.stand), key)
			end
		end
	end
end

return Prompts
