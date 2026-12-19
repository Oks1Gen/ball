--!strict
-- Prices are fetched on this client, including Roblox's personal discounts.
-- Config prices are base metadata and are never checkout price fallbacks.
local Marketplace = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local Products = require(game.ReplicatedStorage.Shared.CommerceCatalog)
local PassRewards = require(game.ReplicatedStorage.Shared.Core.PassRewards)
local Catalog = {}
local entries: { [string]: any } = {}
local started = false
local prompting: { key: string, report: (boolean) -> () }? = nil
local changed = Instance.new("BindableEvent")
Catalog.changed = changed.Event

local function setEntry(key: string, entry: any)
	entries[key] = entry
	changed:Fire(key)
	return entry
end

function Catalog.get(key: string): any
	return entries[key]
end

function Catalog.label(key: string, data: any?): string
	local product = Products[key]
	if product and data and PassRewards.owned(data, key, product.kind) then
		return "Owned"
	end
	local entry = entries[key]
	if not entry or entry.loading then
		return "..."
	elseif entry.error then
		return "Retry"
	elseif not entry.available then
		return "Off Sale"
	end
	return tostring(entry.price)
end

function Catalog.available(key: string): boolean
	local entry = entries[key]
	return entry ~= nil and entry.available == true and not entry.loading
end

function Catalog.load(key: string): any
	local product = Products[key]
	if not product then
		return nil
	end
	if product.id <= 0 then
		return setEntry(key, { available = false, loadedAt = os.clock() })
	end
	if entries[key] and entries[key].loading then
		return entries[key]
	end
	setEntry(key, { loading = true })
	local infoType = if product.kind == "GamePass" then Enum.InfoType.GamePass else Enum.InfoType.Product
	for attempt = 1, 3 do
		local ok, info = pcall(function()
			return Marketplace:GetProductInfoAsync(product.id, infoType)
		end)
		if ok and type(info) == "table" and (info.IsForSale == false or type(info.PriceInRobux) == "number") then
			-- Reject the retired listings if Roblox still serves cached metadata.
			local stale = product.skill
				and (
					info.Name == "10 Million Skill"
					or info.Name == "100 Million Skill"
					or info.Name == "1 Billion Skill"
				)
			return setEntry(key, {
				price = info.PriceInRobux,
				available = info.IsForSale == true and not stale,
				loadedAt = os.clock(),
			})
		end
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	warn("[Ball purchases] Could not load Roblox offer: " .. key)
	return setEntry(key, { error = true, available = false, loadedAt = os.clock() })
end

local function finished(kind: string, id: number, purchased: boolean)
	local active = prompting
	if active and Products[active.key].kind == kind and Products[active.key].id == id then
		prompting = nil
		if not purchased then
			active.report(false)
		end
	end
end

function Catalog.refresh()
	for key in Products do
		local entry = entries[key]
		if not entry or (not entry.loading and os.clock() - entry.loadedAt > 60) then
			task.spawn(Catalog.load, key)
		end
	end
end

function Catalog.start()
	if started then
		return
	end
	started = true
	Catalog.refresh()
	-- Finished events release only the matching local lock. They never grant rewards.
	Marketplace.PromptProductPurchaseFinished:Connect(function(userId, id, purchased)
		if userId == Players.LocalPlayer.UserId then
			finished("DeveloperProduct", id, purchased)
		end
	end)
	Marketplace.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
		if player == Players.LocalPlayer then
			finished("GamePass", id, purchased)
		end
	end)
end

function Catalog.prompt(key: string, data: any?, notice: (string) -> (), report: (boolean) -> ())
	local item = Products[key]
	if prompting or not item then
		report(false)
		return
	end
	if data and PassRewards.owned(data, key, item.kind) then
		report(false)
		notice("Already owned")
		return
	end
	local active = { key = key, report = report }
	prompting = active
	local entry = entries[key]
	local previousPrice = entry and entry.price
	if not entry or entry.error or os.clock() - (entry.loadedAt or 0) > 60 then
		entry = Catalog.load(key)
	end
	if not entry or not entry.available or previousPrice ~= entry.price then
		prompting = nil
		report(false)
		notice(
			if entry and entry.loading
				then "Loading price. Please try again."
				elseif entry and entry.available then "Price updated. Check the new price and try again."
				else "This offer is currently unavailable."
		)
		return
	end
	local ok, err = pcall(function()
		if item.kind == "GamePass" then
			Marketplace:PromptGamePassPurchase(Players.LocalPlayer, item.id)
		else
			Marketplace:PromptProductPurchase(Players.LocalPlayer, item.id)
		end
	end)
	if ok and prompting == active then
		report(true)
		-- Recover if the platform never signals completion for this prompt.
		task.delay(180, function()
			if prompting == active then
				prompting = nil
				report(false)
			end
		end)
	elseif not ok then
		prompting = nil
		report(false)
		warn("[Ball purchases] Checkout could not open: " .. tostring(err))
		notice("Could not open checkout. Please try again.")
	end
end

return Catalog
