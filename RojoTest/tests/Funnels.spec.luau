--!strict
local Tracker = require("../src/server/Gameplay/FunnelTracker")
local Net = require("../src/shared/Net")
local catalog = require("../src/shared/CommerceCatalog")

local function fixture()
	local count, now = 0, 0
	local events = {}
	local tracker = Tracker.new(function()
		count += 1
		return tostring(count)
	end, function()
		return now
	end, function(_, name, id, index, label, key, source)
		table.insert(events, { name = name, id = id, index = index, label = label, key = key, source = source })
	end)
	return tracker, { data = { tutorialStage = 0 } } :: any, events, function(dt)
		now += dt
	end
end

return {
	["first-session tutorial tracks each real transition once and ignores restarts"] = function()
		local t, s, events = fixture()
		t.beginTutorial(nil, s, false)
		t.progress(nil, s)
		assert(#events == 0)
		t.beginTutorial(nil, s, true)
		for stage = 0, 5 do
			s.data.tutorialStage = stage
			t.progress(nil, s)
			t.progress(nil, s)
			assert(#events == stage + 1 and events[#events].index == stage + 1)
		end
		s.data.tutorialStage = 0
		t.progress(nil, s)
		assert(#events == 6 and events[6].label == "PetEquipped")
	end,
	["one shop visit tracks a cancelled attempt and one confirmed purchase without duplicate grants"] = function()
		local t, s, events, advance = fixture()
		local item = catalog.Skill10M
		t.openShop(nil, s)
		t.openShop(nil, s)
		local first = t.request(nil, s, "Skill10M", item, "Shop")
		t.prompt(nil, s, "wrong", true)
		assert(#events == 3 and not t.match(s, item.kind, item.id))
		t.prompt(nil, s, first, true)
		t.prompt(nil, s, first, false)
		assert(not t.match(s, item.kind, item.id))
		local second = t.request(nil, s, "Skill10M", item, "Shop")
		assert(first ~= second)
		t.prompt(nil, s, first, false)
		t.prompt(nil, s, second, true)
		t.prompt(nil, s, second, true)
		assert(not t.match(s, "GamePass", item.id) and not t.match(s, item.kind, 1))
		local flow = t.match(s, item.kind, item.id)
		assert(flow)
		t.granted(nil, s, flow)
		t.granted(nil, s, flow)
		assert(#events == 8 and events[7].id == second and events[8].id == events[1].id)
		assert(events[7].key == "Skill10M" and events[7].source == "Shop")
		advance(3)
		t.openShop(nil, s)
		assert(events[9].id ~= events[1].id)
	end,
	["stand purchase excludes shop and ignores expired or reset attempts"] = function()
		local t, s, events, advance = fixture()
		local item = catalog.StarterPack
		t.openShop(nil, s)
		local id = t.request(nil, s, "StarterPack", item, "Stand")
		t.prompt(nil, s, id, true)
		local flow = t.match(s, item.kind, item.id)
		assert(flow and not flow.visit)
		advance(181)
		t.granted(nil, s, flow)
		assert(not t.match(s, item.kind, item.id) and #events == 3)
		id = t.request(nil, s, "StarterPack", item, "Direct")
		t.prompt(nil, s, id, true)
		s.purchaseGeneration = 1
		assert(not t.match(s, item.kind, item.id))
	end,
	["funnel remote never accepts a grant or arbitrary step"] = function()
		local id = string.rep("a", 36)
		assert(Net.validAction("ShopOpened", nil, nil) and not Net.validAction("ShopOpened", 3, nil))
		assert(
			Net.validAction("Product", "Skill10M", "Shop") and not Net.validAction("Product", "StarterPack", "Stand")
		)
		assert(Net.validAction("CheckoutPrompt", id, true) and Net.validAction("CheckoutPrompt", id, false))
		assert(not Net.validAction("CheckoutPrompt", id, "PurchaseGranted"))
		assert(not Net.validAction("CheckoutPrompt", "", true) and not Net.validAction("PurchaseGranted", id, nil))
	end,
}
