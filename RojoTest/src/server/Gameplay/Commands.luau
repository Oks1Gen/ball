--!strict
-- The Action remote carries player intents only. Every price, reward and
-- requirement is decided here on the server from the authoritative state.
local Net = require(game.ReplicatedStorage.Shared.Net)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local BallPurchases = require(game.ReplicatedStorage.Shared.BallPurchases)
local Data = require(game.ReplicatedStorage.Shared.Core.ProfileData)
local ReturnRewards = require(game.ReplicatedStorage.Shared.Core.ReturnRewards)
local TrainingBoost = require(script.Parent.TrainingBoost)
local Funnels = require(script.Parent.Funnels)

local Tutorial = require(game.ReplicatedStorage.Shared.Core.Tutorial)

local Craft = require(game.ReplicatedStorage.Shared.Core.PetCrafting)
local Pets = require(game.ReplicatedStorage.Shared.Core.PetProgress)
local Challenges = require(game.ReplicatedStorage.Shared.Core.Challenges)
local Commands = {}

export type Context = {
	action: RemoteEvent,
	states: { [Player]: any },
	publish: (Player, string?, boolean?) -> (),
	kickTiming: any,
	hatch: (Player, string, number?, boolean?) -> (),
	purchaseItem: (Player, any, string, string, string) -> (),
	rebirth: (Player, boolean?) -> boolean,
	equipBest: (any) -> (),
	stopTraining: (Player, boolean?) -> (),
	claimPending: (Player) -> (),
	promptPurchase: (Player, string, string) -> (),
	travelWorld: (Player, number) -> (),
	rootFor: (Player) -> (any, any),
	effect: RemoteEvent,
}

function Commands.install(context: Context)
	context.action.OnServerEvent:Connect(function(player, command, value, extra)
		local s = context.states[player]
		if not s or not Net.validAction(command, value, extra) then
			return
		end
		local now = os.clock()
		s.tokens = math.min(12, s.tokens + (now - s.lastAction) * 8)
		s.lastAction = now
		if s.tokens < 1 then
			return
		end
		s.tokens -= 1
		if command == "ShopOpened" then
			Funnels.openShop(player, s)
			return
		elseif command == "CheckoutPrompt" then
			Funnels.prompt(player, s, value, extra)
			return
		end
		if
			command ~= "Throw"
			and command ~= "KickRelease"
			and command ~= "KickCancel"
			and command ~= "Snapshot"
			and command ~= "Setting"
			and command ~= "NoticeSeen"
		then
			context.kickTiming.cancel(player)
		end
		if command == "Snapshot" then
			-- The client asks for the state it lost, so the inventory travels
			-- with it even when nothing changed.
			context.publish(player, nil, true)
		elseif command == "Throw" then
			context.kickTiming.begin(player, value, extra)
		elseif command == "TravelWorld" then
			context.travelWorld(player, value)
		elseif command == "TutorialRestart" then
			Tutorial.restart(s.data)
			context.publish(player)
		elseif command == "KickRelease" then
			context.kickTiming.release(player, value, extra)
		elseif command == "TrainingBoost" then
			TrainingBoost.claim(context, player, value, extra)
		elseif command == "KickCancel" then
			context.kickTiming.cancel(player, value)
		elseif command == "Auto" then
			if s.data.perks.AutoThrow then
				s.auto = not s.auto
				context.publish(player)
			else
				context.publish(player, "Auto Throw unlocks from the shop")
			end
		elseif command == "StopTraining" then
			-- A retry must preserve blockedLane after the first request released the pose.
			if s.lane then
				context.stopTraining(player, true)
				s.stopUntil = now + 0.5
			end
			context.publish(player)
		elseif command == "Rebirth" then
			context.rebirth(player, false)
		elseif command == "Stone" and type(value) == "string" then
			if now < s.busyUntil then
				context.publish(player, "Wait for your throw to finish")
			else
				local success, message = BallPurchases.buyOrEquip(s.data, value)
				if success then
					Tutorial.ball(s.data, value)
				end
				context.publish(player, message)
			end
		elseif command == "FusePets" or command == "MutatePet" then
			if now < s.busyUntil or now < (s.petCraftUntil or 0) then
				context.effect:FireClient(player, "PetCraftRejected")
				context.publish(player, "Wait for the machine to finish")
				return
			end
			if s.purchasePolicyReady ~= true or s.paidRandomRestricted ~= false then
				context.effect:FireClient(player, "PetCraftRejected")
				context.publish(player, "Random pet crafting is unavailable for this account")
				return
			end
			local ok, message, result
			if command == "FusePets" then
				ok, message, result = Craft.fuse(s.data, extra, value, math.random())
			else
				ok, message, result = Craft.mutate(s.data, value, extra, math.random())
			end
			if ok then
				s.petCraftUntil = now + Config.Balance.CraftCooldown
				s.inventoryVersion += 1
				context.claimPending(player)
				context.publish(player)
				context.effect:FireClient(player, "PetCraftResult", result)
			else
				context.effect:FireClient(player, "PetCraftRejected")
				context.effect:FireClient(player, "ProgressionReward", { message = message, success = false })
				context.publish(player)
			end
		elseif command == "PetLock" or command == "ReplacePet" or command == "ClaimPetIndex" then
			local d = s.data
			if command == "ClaimPetIndex" then
				local reward = Pets.claim(d, Config, value)
				if reward > 0 then
					Data.add(d, "petMaterial", reward)
					context.effect:FireClient(
						player,
						"ProgressionReward",
						{ message = "Pet Index  +" .. reward .. " Shards", success = true }
					)
				end
			elseif command == "PetLock" then
				local pet = Pets.find(d, value)
				if pet and (pet.locked == true) ~= extra then
					pet.locked = extra
					pet.craftRevision = (pet.craftRevision or 0) + 1
				end
			elseif Pets.replace(d, value, extra) then
				Tutorial.equipped(d)
			end
			s.inventoryVersion += 1
			context.publish(player)
		elseif command == "RecyclePet" or command == "ClaimChallenge" then
			if now < s.busyUntil then
				return
			end
			local ok, message
			if command == "ClaimChallenge" then
				ok, message = Challenges.claim(s.data, value)
			elseif command == "RecyclePet" then
				ok, message = Craft.salvage(s.data, value)
			end
			if ok then
				s.inventoryVersion += 1
				if command == "RecyclePet" then
					context.claimPending(player)
				end
			end
			context.effect:FireClient(player, "ProgressionReward", { message = message, success = ok })
			context.publish(player)
		elseif command == "Trail" and type(value) == "string" then
			context.purchaseItem(player, Config.Trails, "trails", "trail", value)
		elseif command == "Hatch" and type(value) == "string" then
			context.hatch(player, value, extra)
		elseif command == "EquipBest" then
			context.equipBest(s)
			Tutorial.equipped(s.data)
			context.publish(player)
		elseif command == "UnequipAll" then
			s.data.equipped = {}
			s.inventoryVersion += 1
			context.publish(player)
		elseif (command == "Pet" or command == "DeletePet") and type(value) == "string" then
			-- The pet is looked up first and removed afterwards: a list that
			-- is changed while it is read would skip a pet.
			local index: number? = nil
			for position, pet in s.data.pets do
				if pet.uid == value then
					index = position
					break
				end
			end
			if index then
				local slot = table.find(s.data.equipped, value)
				if command == "DeletePet" then
					if s.data.pets[index].locked then
						context.publish(player, "Unlock this pet first")
						return
					end
					if slot then
						table.remove(s.data.equipped, slot)
					end
					table.remove(s.data.pets, index)
				elseif slot then
					table.remove(s.data.equipped, slot)
				elseif #s.data.equipped < 3 then
					table.insert(s.data.equipped, value)
				else
					context.publish(player, "Equip up to 3 pets")
					return
				end
				s.inventoryVersion += 1
				if command == "Pet" and table.find(s.data.equipped, value) then
					Tutorial.equipped(s.data)
				end
				if command == "DeletePet" then
					context.claimPending(player)
				end
				context.publish(player)
			else
				context.publish(player, "That pet is not in your inventory")
			end
		elseif command == "Gift" and type(value) == "number" and value == math.floor(value) then
			local gift = Config.Gifts[value]
			if not gift then
				context.publish(player, "Unknown gift")
			elseif s.gifts[value] then
				context.publish(player, "Gift already claimed")
			elseif now - s.joined < gift.time then
				context.publish(player, "That gift is not available yet")
			else
				s.gifts[value] = true
				Data.add(s.data, "wins", gift.wins)
				Data.add(s.data, "skill", gift.skill)
				context.publish(player, "Gift claimed!")
			end
		elseif command == "OfflineClaim" then
			if not s.welcomeClaimed then
				s.welcomeClaimed = true
				local amount = ReturnRewards.claimOffline(s.data)
				context.publish(
					player,
					if amount > 0 then "Offline reward claimed! +" .. Config.format(amount) .. " Skill" else nil
				)
			else
				context.publish(player)
			end
		elseif command == "Daily" then
			local reward = ReturnRewards.claimDaily(s.data, os.time())
			if reward then
				context.publish(
					player,
					"Daily gift: +"
						.. Config.format(reward.wins)
						.. " Wins +"
						.. Config.format(reward.skill)
						.. " Skill"
				)
			else
				context.publish(player, "Daily gift already claimed")
			end
		elseif command == "NoticeSeen" and type(value) == "string" and type(extra) == "number" then
			-- Only hides the player's own alerts, so the client's rank is trusted.
			local notices = s.data.notices
			if notices[value] ~= nil then
				notices[value] = math.max(notices[value], math.min(extra, Data.MaxProgress))
			end
		elseif command == "Setting" and type(value) == "string" then
			if (value == "sound" or value == "music") and type(extra) == "number" and extra == extra then
				s.data.settings[value] = math.clamp(math.floor(extra), 0, 100)
			elseif
				(value == "shake" or value == "effects" or value == "upgradeNotices") and type(extra) == "boolean"
			then
				s.data.settings[value] = extra
			end
			context.publish(player)
		elseif command == "Product" and type(value) == "string" then
			context.promptPurchase(player, value, extra or "Direct")
		elseif command == "UnlockAuto" then
			if s.data.perks.AutoThrow then
				s.auto = not s.auto
			elseif s.data.wins >= 2500 then
				s.data.wins -= 2500
				s.data.perks.AutoThrow = true
				s.auto = true
			else
				context.publish(player, "Need 2.5K Wins for Auto Throw")
				return
			end
			context.publish(player)
		end
	end)
end

return Commands
