--!strict
-- MarketplaceService.ProcessReceipt runs on the server. The product is granted
-- and the receipt id is recorded without a yield in between, so a repeated
-- receipt can never pay twice.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Data = require(game.ReplicatedStorage.Shared.Core.ProfileData)
local PaidRewards = require(game.ReplicatedStorage.Shared.Core.PaidRewards)
local PremiumOffers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local PetNews = require(game.ReplicatedStorage.Shared.Core.PetNews)
local Funnels = require(script.Parent.Funnels)

local Receipts = {}

export type Context = {
	states: { [Player]: any },
	Config: any,
	save: (Player, boolean, string?) -> boolean,
	publish: (Player, string?) -> (),
	effect: RemoteEvent,
	equipBest: (any) -> (),
	rebirth: (Player, boolean?) -> boolean,
}

local function grantPending(config: any, data: any): { any }
	local pets: { any } = {}
	local dragon = PaidRewards.claim(data, config.AdminPet, HttpService:GenerateGUID(false))
	if dragon then
		table.insert(pets, dragon)
	end
	local medusa = PaidRewards.claimBonus(data, config.PremiumOceanPet, HttpService:GenerateGUID(false))
	if medusa then
		table.insert(pets, medusa)
	end
	local phoenix = PaidRewards.claimSun(data, HttpService:GenerateGUID(false))
	if phoenix then
		table.insert(pets, phoenix)
	end
	while #data.pets < 60 do
		local showcasePet = PaidRewards.claimShowcase(data, HttpService:GenerateGUID(false))
		if not showcasePet then
			break
		end
		table.insert(pets, showcasePet)
	end
	return pets
end

local function reveal(context: Context, player: Player, inventory: { any }, pets: { any })
	-- Show the complete five-pet collection. Larger recovered backlogs stay in inventory.
	local first = table.move(pets, 1, math.min(5, #pets), 1, {})
	context.effect:FireClient(player, "Hatch", PetNews.mark(inventory, first))
end

function Receipts.claimPending(context: Context, player: Player): boolean
	local s = context.states[player]
	if not s or not PaidRewards.hasPending(s.data) or #s.data.pets >= 60 then
		return false
	end
	local pets = grantPending(context.Config, s.data)
	if #pets == 0 then
		return false
	end
	context.equipBest(s)
	reveal(context, player, s.data.pets, pets)
	context.publish(player, "Your reserved Premium Egg rewards have arrived!")
	context.save(player, false)
	return true
end

-- Also callable with an isolated context in Studio verification; never installs
-- a test callback into the real MarketplaceService.
function Receipts.process(context: Context, player: Player?, receipt: any): Enum.ProductPurchaseDecision
	local s = player and context.states[player]
	if not player or not s then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if s.data.receipts[receipt.PurchaseId] then
		return context.save(player, false, receipt.PurchaseId) and Enum.ProductPurchaseDecision.PurchaseGranted
			or Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local name, product
	for key, p in context.Config.Products do
		if p.kind == "DeveloperProduct" and p.id > 0 and p.id == receipt.ProductId then
			name = key
			product = p
			break
		end
	end
	if not product then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- The granted pet and the notice of a skipped reward are kept here:
	-- the save below can wait for the receipt and the pet list may change.
	local granted: { any } = {}
	local notice: string? = nil
	if product.trainingBoost then
		local key = tostring(product.trainingBoost)
		s.data.trainingBoosts[key] = (s.data.trainingBoosts[key] or 0) + 1
	elseif product.skill then
		Data.add(s.data, "skill", product.skill)
	elseif name == "SkipRebirth" then
		s.paidRebirthWaiting = true
		while context.states[player] == s and player.Parent == Players and os.clock() < (s.busyUntil or 0) do
			task.wait()
		end
		s.paidRebirthWaiting = nil
		if context.states[player] ~= s or player.Parent ~= Players then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		if not context.rebirth(player, true) then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
	elseif name == "AdminEgg" or (name and PremiumOffers.Eggs[name]) then
		PaidRewards.reserveEgg(s.data, name)
		granted = grantPending(context.Config, s.data)
		if #granted > 0 then
			context.equipBest(s)
		end
		if PaidRewards.hasPending(s.data) then
			notice = "Premium Egg rewards reserved. Free up pet storage to receive them."
		end
	else
		warn("[Ball purchases] No reward handler for product " .. tostring(name))
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	-- Counted together with the receipt mark, so a repeated receipt never adds twice.
	local spent = receipt.CurrencySpent
	if receipt.CurrencyType == Enum.CurrencyType.Robux and Data.finite(spent) and spent > 0 then
		Data.add(s.data, "donated", spent)
	end
	s.data.receipts[receipt.PurchaseId] = true
	if not context.save(player, false, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if #granted > 0 then
		reveal(context, player, s.data.pets, granted)
	end
	-- A later notice replaces the one on the client, so the generic text is
	-- only sent when the purchase had no notice of its own.
	context.publish(player, notice or "Purchase received!")
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- Archive adapter also permits isolated failure/retry verification without
-- invoking MarketplaceService or writing a real player's profile.
function Receipts.fulfill(context: Context, player: Player, receipt: any, archive: any): Enum.ProductPurchaseDecision
	local state = context.states[player]
	local granted = Enum.ProductPurchaseDecision.PurchaseGranted
	local deferred = Enum.ProductPurchaseDecision.NotProcessedYet
	if not state then
		return deferred
	end
	local id = receipt.PurchaseId
	local flow = if receipt.PlaceIdWherePurchased == game.PlaceId
		then Funnels.match(state, "DeveloperProduct", receipt.ProductId)
		else nil
	local archived = archive.read(id)
	if archived == true or (type(archived) == "table" and archived.granted == true) then
		if type(archived) == "table" and archived.playerId ~= receipt.PlayerId then
			warn("[Ball purchases] Receipt archive ownership mismatch")
			return deferred
		end
		state.data.receipts[id] = nil
		return granted
	end
	if context.states[player] ~= state or player.Parent ~= Players then
		return deferred
	end
	-- A recovered profile marker must never be attributed to a later checkout.
	if flow and not flow.receiptId and not state.data.receipts[id] then
		flow.receiptId = id
	end
	if Receipts.process(context, player, receipt) ~= granted then
		return deferred
	end
	if flow and flow.receiptId == id and context.states[player] == state then
		Funnels.granted(player, state, flow)
	end
	-- The reward and receipt are durable before the independent audit record.
	archive.write(id, {
		granted = true,
		playerId = receipt.PlayerId,
		productId = receipt.ProductId,
		robux = if receipt.CurrencyType == Enum.CurrencyType.Robux then receipt.CurrencySpent else 0,
		grantedAt = os.time(),
	})
	state.data.receipts[id] = nil
	return granted
end

function Receipts.install(context: Context)
	local archive =
		DataStoreService:GetDataStore(if RunService:IsStudio() then "BallReceipts_Studio_v1" else "BallReceipts_v1")
	local readOptions = Instance.new("DataStoreGetOptions")
	readOptions.UseCache = false
	local storage = {
		read = function(id: string)
			return archive:GetAsync(id, readOptions)
		end,
		write = function(id: string, record: any)
			archive:SetAsync(id, record)
		end,
	}
	local processing: { [Player]: boolean } = {}
	local deferred = Enum.ProductPurchaseDecision.NotProcessedYet
	for key, item in context.Config.Products do
		if item.kind == "DeveloperProduct" and not (item.id == 0 and PremiumOffers.Eggs[key]) then
			assert(
				item.id > 0
					and (
						item.skill
						or item.trainingBoost
						or key == "SkipRebirth"
						or key == "AdminEgg"
						or PremiumOffers.Eggs[key]
					),
				"Product reward missing: " .. key
			)
		end
	end
	MarketplaceService.ProcessReceipt = function(receipt)
		local player = Players:GetPlayerByUserId(receipt.PlayerId)
		if not player then
			return deferred
		end
		while processing[player] and player.Parent == Players do
			task.wait()
		end
		local state = context.states[player]
		if not state or player.Parent ~= Players then
			return deferred
		end
		processing[player] = true
		state.receiptProcessing = true
		local ok, decision = pcall(function()
			return Receipts.fulfill(context, player, receipt, storage)
		end)
		processing[player] = nil
		state.receiptProcessing = nil
		if not ok then
			warn("[Ball purchases] Receipt processing or archival failed")
			return deferred
		end
		return decision
	end
end

return Receipts
