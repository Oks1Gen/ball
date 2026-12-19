--!strict
-- Session-only state. No funnel flag is an entitlement or a receipt marker.
local Tracker = {}
local tutorial = { "ProfileReady", "TrainingGoal", "ManualKick", "BallEquipped", "EggHatched", "PetEquipped" }
local shop = { "ShopOpened", "OfferSelected", "PurchaseGranted" }
local checkout = { "OfferRequested", "PromptRequested", "PurchaseGranted" }

function Tracker.new(guid: () -> string, clock: () -> number, emit: (...any) -> ())
	local tracker = {}
	local function step(player, flow: any, index: number)
		if flow.step + 1 ~= index then
			return
		end
		flow.step = index
		local ok, err = pcall(function()
			emit(player, flow.name, flow.id, index, flow.steps[index], flow.key, flow.source)
			return true
		end)
		if not ok then
			warn("[Ball funnels] " .. tostring(err))
		end
	end

	function tracker.beginTutorial(player, state: any, firstSession: boolean)
		if firstSession and state.data.tutorialStage == 0 then
			state.onboarding = { name = "Onboarding", steps = tutorial, step = 0 }
			step(player, state.onboarding, 1)
		end
	end

	function tracker.progress(player, state: any)
		local flow = state.onboarding
		if flow and flow.step == state.data.tutorialStage and flow.step < #tutorial then
			step(player, flow, flow.step + 1)
		end
	end

	function tracker.openShop(player, state: any)
		local now = clock()
		if state.shopVisit and now - state.shopVisit.started < 2 then
			return
		end
		state.shopVisit = { name = "RobuxShop", steps = shop, step = 0, id = guid(), started = now }
		step(player, state.shopVisit, 1)
	end

	function tracker.request(player, state: any, key: string, item: any, source: string)
		local now = clock()
		local visit = if source == "Shop" then state.shopVisit else nil
		if visit and now - visit.started < 600 then
			step(player, visit, 2)
		else
			visit = nil
		end
		local flow = {
			name = "RobuxCheckout",
			steps = checkout,
			step = 0,
			id = guid(),
			started = now,
			key = key,
			itemId = item.id,
			kind = item.kind,
			source = source,
			visit = visit,
			generation = state.purchaseGeneration,
		}
		state.checkout = flow
		step(player, flow, 1)
		return flow.id
	end

	local function active(state: any, flow: any): boolean
		return flow ~= nil and flow.generation == state.purchaseGeneration and clock() - flow.started < 180
	end

	-- The client can report a prompt call or abandon an attempt, never a grant.
	function tracker.prompt(player, state: any, token: string, opened: boolean)
		local flow = state.checkout
		if active(state, flow) and flow.id == token then
			if opened then
				step(player, flow, 2)
			else
				state.checkout = nil
			end
		end
	end

	function tracker.match(state: any, kind: string, itemId: number)
		local flow = state.checkout
		if active(state, flow) and flow.step == 2 and flow.kind == kind and flow.itemId == itemId then
			return flow
		end
		return nil
	end

	function tracker.granted(player, state: any, flow: any)
		if not active(state, flow) or flow.step ~= 2 then
			return
		end
		if state.checkout == flow then
			state.checkout = nil
		end
		step(player, flow, 3)
		if flow.visit then
			step(player, flow.visit, 3)
		end
	end
	return tracker
end

return Tracker
