--!strict
-- Ownership and policy are server-owned; the client only opens native checkout.
local Players = game:GetService("Players")
local Marketplace = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local PassRewards = require(game.ReplicatedStorage.Shared.Core.PassRewards)
local Funnels = require(script.Parent.Funnels)
local Commerce = {}
Commerce.__index = Commerce

export type Context = {
	states: { [Player]: any },
	save: (Player, boolean?, string?) -> boolean,
	publish: (Player, string?) -> (),
	effect: RemoteEvent,
}

function Commerce.new(context: Context)
	local self = setmetatable({ context = context }, Commerce)
	Marketplace.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		local state = context.states[player]
		if not state then
			return -- Ownership is restored when the profile is ready or on next join.
		end
		for key, item in Config.Products do
			if item.kind == "GamePass" and item.id == passId then
				-- The finished signal also fires for trials. Only a purchase is permanent.
				local generation = state.purchaseGeneration
				local flow = Funnels.match(state, "GamePass", passId)
				local owned = self:owns(player, key, true, true)
				if context.states[player] ~= state or state.purchaseGeneration ~= generation then
					return
				end
				if not owned then
					context.publish(player, "Permanent ownership not confirmed. Rejoin to check again.")
					return
				end
				if PassRewards.apply(state.data, key) then
					context.save(player, false)
				end
				Funnels.granted(player, state, flow)
				context.publish(player, item.name .. " unlocked!")
				break
			end
		end
	end)
	return self
end

function Commerce.owns(self: any, player: Player, key: string, refresh: boolean?, afterPurchase: boolean?): boolean?
	local state = self.context.states[player]
	local item = Config.Products[key]
	if not state or not item or item.kind ~= "GamePass" then
		return nil
	end
	state.passOwnership = state.passOwnership or {}
	if state.passOwnership[key] == true or (state.passOwnership[key] ~= nil and not refresh) then
		return state.passOwnership[key]
	end
	local generation = state.purchaseGeneration
	for attempt = 1, 3 do
		local ok, owned = pcall(function()
			return Marketplace:GetPassOwnershipAsync(player, item.id).Owned
		end)
		if
			self.context.states[player] ~= state
			or player.Parent ~= Players
			or state.purchaseGeneration ~= generation
		then
			return nil
		end
		-- A completed prompt can arrive while the ownership request yields.
		if state.passOwnership[key] == true then
			return true
		end
		if ok and type(owned) == "boolean" and (owned or not afterPurchase or attempt == 3) then
			state.passOwnership[key] = owned
			return owned
		end
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	warn("[Ball purchases] Game pass ownership is temporarily unavailable: " .. key)
	return nil -- Never cache a failed request as not owned.
end

function Commerce.restore(self: any, player: Player)
	local state = self.context.states[player]
	if not state then
		return
	end
	local generation = state.purchaseGeneration
	-- Wins are obtainable through Starter Pack, so random Wins eggs must obey
	-- each player's paid-random-item policy. The guaranteed Admin Dragon is separate.
	for attempt = 1, 3 do
		local ok, policy = pcall(function()
			return PolicyService:GetPolicyInfoForPlayerAsync(player)
		end)
		if
			self.context.states[player] ~= state
			or player.Parent ~= Players
			or state.purchaseGeneration ~= generation
		then
			return
		end
		if ok and type(policy) == "table" and type(policy.ArePaidRandomItemsRestricted) == "boolean" then
			state.paidRandomRestricted = policy.ArePaidRandomItemsRestricted
			state.purchasePolicyReady = true
			self.context.publish(player)
			break
		end
		if attempt < 3 then
			task.wait(attempt)
		else
			warn("[Ball purchases] Purchase policy unavailable; random eggs remain unavailable")
		end
	end
	for key, item in Config.Products do
		if item.kind == "GamePass" and item.id > 0 then
			local owned = self:owns(player, key)
			if self.context.states[player] ~= state or state.purchaseGeneration ~= generation then
				return
			end
			if owned and PassRewards.apply(state.data, key) then
				self.context.save(player, false)
				self.context.publish(player)
			end
		end
	end
end

function Commerce.prompt(self: any, player: Player, key: string, source: string)
	local context = self.context
	local state = context.states[player]
	local item = Config.Products[key]
	if not state or not item then
		return
	end
	if item.id <= 0 then
		context.publish(player, "This offer is currently off sale.")
		return
	end
	local now = os.clock()
	if state.purchaseRequestAt and now - state.purchaseRequestAt < 2 then
		return
	end
	state.purchaseRequestAt = now
	local generation = state.purchaseGeneration
	if item.kind == "GamePass" then
		if PassRewards.owned(state.data, key, item.kind) then
			context.publish(player, "Already owned")
			return
		end
		local owned = self:owns(player, key, true)
		if
			context.states[player] ~= state
			or state.purchaseGeneration ~= generation
			or state.purchaseRequestAt ~= now
		then
			return
		end
		if owned == nil then
			context.publish(player, "Could not check ownership. Please try again.")
			return
		elseif owned then
			PassRewards.apply(state.data, key)
			context.save(player, false)
			context.publish(player, "Already owned")
			return
		end
	end
	local token = Funnels.request(player, state, key, item, source)
	context.effect:FireClient(player, "PurchasePrompt", { key = key, token = token })
end

return Commerce
