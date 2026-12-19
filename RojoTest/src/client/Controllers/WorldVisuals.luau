--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- World side visuals: the portal beams and the ball stands.
-- Every value here is written per frame, so the collections are cached and the
-- transparency and the camera state only change when they really change.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local BallVisuals = require(game.ReplicatedStorage.Shared.BallVisuals)
local WorldRefs = require(game.ReplicatedStorage.Shared.WorldRefs)
local PathArrowMotion = require(game.ReplicatedStorage.Shared.PathArrowMotion)
local Balance = require(game.ReplicatedStorage.Shared.Core.Balance)
local PremiumOffers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local MarketplaceCatalog = require(script.Parent.Parent.Modules.MarketplaceCatalog)
local PremiumOfferVisuals = require(script.Parent.PremiumOfferVisuals)

local World = {}

export type Context = {
	effects: () -> boolean,
	progress: () -> any,
}

export type Handle = {
	frame: () -> boolean,
	lane: (number, number) -> any,
	destroy: () -> (),
}

function World.mount(context: Context): Handle
	local premiumVisuals = PremiumOfferVisuals.mount(context)
	local standPreviews: { Instance } = CollectionService:GetTagged("BallStandPreview")
	local arrowRoots = CollectionService:GetTagged("LobbyPathArrowRoot")
	local arrowAdded = CollectionService:GetInstanceAddedSignal("LobbyPathArrowRoot"):Connect(function(root)
		table.insert(arrowRoots, root)
	end)
	local arrowRemoved = CollectionService:GetInstanceRemovedSignal("LobbyPathArrowRoot"):Connect(function(root)
		local index = table.find(arrowRoots, root)
		if index then
			table.remove(arrowRoots, index)
		end
	end)
	local mapCache: { [number]: any } = {}
	local laneCache: { [string]: { instance: any, found: boolean, retryAt: number } } = {}
	local signs: { [Instance]: { RBXScriptConnection } } = {}
	local lastProgress: any = nil
	local shownBallPrompts: { [ProximityPrompt]: boolean } = {}
	local focusedBall: BillboardGui? = nil
	local outline = Instance.new("Highlight")
	outline.Name = "BallShopFocus"
	outline.DepthMode = Enum.HighlightDepthMode.Occluded
	outline.FillTransparency = 1
	outline.OutlineColor = P.Honey
	outline.OutlineTransparency = 0.13
	outline.Enabled = false
	outline.Parent = workspace.CurrentCamera
	local headers: { [BillboardGui]: boolean } = {}
	local player = Players.LocalPlayer
	local shown = ProximityPromptService.PromptShown:Connect(function(prompt)
		if prompt.Name == "BallPurchasePrompt" and typeof(prompt:GetAttribute("BallId")) == "string" then
			shownBallPrompts[prompt] = true
		end
	end)
	local hidden = ProximityPromptService.PromptHidden:Connect(function(prompt)
		shownBallPrompts[prompt] = nil
	end)
	local function updateHeader(header: BillboardGui)
		header.Enabled = not focusedBall or focusedBall:GetAttribute("BallWorld") ~= header:GetAttribute("BallWorld")
	end
	local function addHeader(node: Instance)
		if node:IsA("BillboardGui") then
			headers[node] = true
			updateHeader(node)
		end
	end
	local headerAdded = CollectionService:GetInstanceAddedSignal("BallShopHeader"):Connect(addHeader)
	local headerRemoved = CollectionService:GetInstanceRemovedSignal("BallShopHeader"):Connect(function(node)
		if node:IsA("BillboardGui") then
			headers[node] = nil
		end
	end)
	for _, node in CollectionService:GetTagged("BallShopHeader") do
		addHeader(node)
	end
	local prompts: { [ProximityPrompt]: boolean } = {}
	local function updatePrompt(prompt: ProximityPrompt, data: any)
		local world = prompt:GetAttribute("TrainingWorld")
		local index = prompt:GetAttribute("TrainingIndex")
		prompt.Enabled = data ~= nil
			and data.world == world
			and type(index) == "number"
			and index == (data.worldLanes[tostring(world)] or 1) + 1
	end
	local function addPrompt(instance: Instance)
		if instance:IsA("ProximityPrompt") then
			prompts[instance] = true
			updatePrompt(instance, context.progress())
		end
	end
	local promptAdded = CollectionService:GetInstanceAddedSignal("TrainingLaneUnlock"):Connect(addPrompt)
	local promptRemoved = CollectionService:GetInstanceRemovedSignal("TrainingLaneUnlock"):Connect(function(prompt)
		if prompt:IsA("ProximityPrompt") then
			prompts[prompt] = nil
		end
	end)
	for _, prompt in CollectionService:GetTagged("TrainingLaneUnlock") do
		addPrompt(prompt)
	end
	local function updateSign(gui: Instance)
		local status = gui:FindFirstChild("Status")
		if not status or not status:IsA("TextLabel") then
			return
		end
		local id = gui:GetAttribute("BallId")
		local data = context.progress()
		if not data then
			return
		end
		local wanted: string
		local color: Color3
		local ownedColor = P.Lime
		local lockedColor = P.Red
		if typeof(id) == "string" then
			if gui:GetAttribute("BallWorld") ~= data.world then
				return
			end
			local required = gui:GetAttribute("RequiredDistance")
			local cost = gui:GetAttribute("Cost")
			local price = gui:FindFirstChild("Price")
			local showPrice = data.stones[id] ~= true
			if price and price:IsA("TextLabel") and price.Visible ~= showPrice then
				price.Visible = showPrice
			end
			if data.stone == id then
				wanted, color = "EQUIPPED", ownedColor
			elseif data.stones[id] then
				wanted, color = "OWNED", ownedColor
			elseif type(required) == "number" and not Balance.shopUnlocked(data, required) then
				wanted, color = Config.format(required) .. " m manual kick", lockedColor
			elseif type(cost) == "number" and data.wins < cost then
				wanted, color = Config.format(cost - data.wins) .. " more Wins", lockedColor
			else
				wanted, color = "AVAILABLE", P.Cream
			end
		else
			local required = gui:GetAttribute("RequiredRebirths")
			local index = gui:GetAttribute("TrainingIndex")
			if
				gui:GetAttribute("TrainingWorld") ~= data.world
				or type(required) ~= "number"
				or type(index) ~= "number"
			then
				return
			end
			local unlocked = Balance.trainingLaneUnlocked(data, index, required)
			local premium = PremiumOffers.lane(data.world, index)
			if premium and not unlocked then
				local price = MarketplaceCatalog.get(premium.key)
				wanted = if price and price.available then tostring(price.price) .. " ROBUX" else "OFF SALE"
				color = P.Gold
			else
				wanted = if unlocked then "UNLOCKED" else "LOCKED"
				color = if unlocked then P.Lime else P.Red
			end
			local multiplier = gui:FindFirstChild("Multiplier")
			if multiplier and multiplier:IsA("TextLabel") then
				multiplier.Text = string.format("%gx SKILL", Balance.trainingLaneMultiplier(data, Config.Lanes, index))
			end
		end
		if status.Text ~= wanted then
			status.Text = wanted
			status.TextColor3 = color
		end
	end
	local function addSign(gui: Instance)
		if signs[gui] or not gui:IsA("BillboardGui") then
			return
		end
		signs[gui] = {
			gui.ChildAdded:Connect(function()
				updateSign(gui)
			end),
			gui:GetAttributeChangedSignal("RequiredRebirths"):Connect(function()
				updateSign(gui)
			end),
			gui:GetAttributeChangedSignal("BallId"):Connect(function()
				updateSign(gui)
			end),
		}
		updateSign(gui)
	end
	local function removeSign(gui: Instance)
		local connections = signs[gui]
		if connections then
			for _, connection in connections do
				connection:Disconnect()
			end
			signs[gui] = nil
		end
	end
	local signAdded = CollectionService:GetInstanceAddedSignal("TrainingLaneSign"):Connect(addSign)
	local signRemoved = CollectionService:GetInstanceRemovedSignal("TrainingLaneSign"):Connect(removeSign)
	for _, gui in CollectionService:GetTagged("TrainingLaneSign") do
		addSign(gui)
	end
	local ballSignAdded = CollectionService:GetInstanceAddedSignal("BallStandSign"):Connect(addSign)
	local ballSignRemoved = CollectionService:GetInstanceRemovedSignal("BallStandSign"):Connect(removeSign)
	for _, gui in CollectionService:GetTagged("BallStandSign") do
		addSign(gui)
	end

	local standAdded = CollectionService:GetInstanceAddedSignal("BallStandPreview"):Connect(function(instance: Instance)
		table.insert(standPreviews, instance)
	end)
	local standRemoved = CollectionService:GetInstanceRemovedSignal("BallStandPreview")
		:Connect(function(instance: Instance)
			for i, item in standPreviews do
				if item == instance then
					table.remove(standPreviews, i)
					break
				end
			end
		end)

	-- The lane is looked up once per world and lane number: the string
	-- concatenation and the tree search do not belong in the frame loop.
	-- A miss is not final: the map or the zone can still be streaming in, so
	-- a negative result is kept only until the next retry.
	local LANE_RETRY = 1

	local function trainingLane(world: number, index: number): any
		local key = world .. ":" .. index
		local cached = laneCache[key]
		if cached then
			if cached.found and cached.instance and cached.instance.Parent then
				return cached.instance
			end
			if not cached.found and cached.retryAt > os.clock() then
				return nil
			end
			-- The lane left the tree or the miss is stale, look it up again.
			laneCache[key] = nil
		end
		local map = mapCache[world]
		if map == nil or not map.Parent then
			map = WorldRefs.world(world)
			mapCache[world] = map
		end
		local found: any = nil
		if map then
			local zone = WorldRefs.training(map)
			found = zone and zone:FindFirstChild("TrainingLane" .. index)
		end
		if found == nil then
			laneCache[key] = { instance = nil, found = false, retryAt = os.clock() + LANE_RETRY }
		else
			laneCache[key] = { instance = found, found = true, retryAt = 0 }
		end
		return found
	end

	local function updateStands()
		local camera = workspace.CurrentCamera
		local root = player.Character and player.Character.PrimaryPart
		local selected: BillboardGui? = nil
		local nearest = math.huge
		for prompt in shownBallPrompts do
			if not prompt:IsDescendantOf(workspace) then
				shownBallPrompts[prompt] = nil
				continue
			end
			local anchor = prompt.Parent
			local slot = anchor and anchor.Parent
			local labelAnchor = slot and slot:FindFirstChild("LabelAnchor")
			local gui = labelAnchor and labelAnchor:FindFirstChildOfClass("BillboardGui")
			if
				root
				and prompt.Enabled
				and anchor
				and anchor:IsA("BasePart")
				and gui
				and gui:HasTag("BallStandSign")
			then
				local distance = (root.Position - anchor.Position).Magnitude
				if distance <= prompt.MaxActivationDistance and distance < nearest then
					nearest, selected = distance, gui
				end
			end
		end
		if selected ~= focusedBall then
			if focusedBall then
				focusedBall.Enabled = false
			end
			focusedBall = selected
			local labelAnchor = selected and selected.Parent
			local slot = labelAnchor and labelAnchor.Parent
			outline.Adornee = slot and slot:FindFirstChild("Ball")
			outline.Enabled = outline.Adornee ~= nil
			if selected then
				updateSign(selected)
				selected.Enabled = true
			end
			for header in headers do
				updateHeader(header)
			end
		end
		for _, model in standPreviews do
			if model:IsA("Model") and model:IsDescendantOf(workspace) then
				local base, labelBase = BallVisuals.displayOrigin(model)
				if base and camera and (camera.CFrame.Position - base.Position).Magnitude < 250 then
					local pose, bob = BallVisuals.standPose(
						base,
						workspace:GetServerTimeNow(),
						0,
						model:GetAttribute("DisplayBob") :: number?
					)
					model:PivotTo(pose)
					local link = model:FindFirstChild("DisplayLabel")
					local labelAnchor = if link and link:IsA("ObjectValue") then link.Value else nil
					if
						selected
						and labelAnchor
						and labelAnchor == selected.Parent
						and labelAnchor:IsA("BasePart")
						and labelBase
					then
						local depth = -camera.CFrame:PointToObjectSpace(base.Position).Z
						local gap = (model:GetAttribute("DisplayLabelGap") :: number?) or 3
						labelAnchor.Position = BallVisuals.captionPosition(
							model,
							camera,
							depth,
							gap,
							selected.Size.Y.Scale
						) or (labelBase + Vector3.new(0, bob, 0))
					end
				end
			end
		end
	end

	return {
		frame = function()
			premiumVisuals.frame(os.clock())
			local data = context.progress()
			if data ~= lastProgress then
				lastProgress = data
				for gui in signs do
					updateSign(gui)
				end
				for prompt in prompts do
					updatePrompt(prompt, data)
				end
			end
			updateStands()
			for _, root in arrowRoots do
				if root:IsA("Model") and root:IsDescendantOf(workspace) then
					PathArrowMotion.update(root, workspace:GetServerTimeNow())
				end
			end
			return focusedBall ~= nil
		end,
		lane = trainingLane,
		destroy = function()
			premiumVisuals.destroy()
			outline:Destroy()
			shown:Disconnect()
			hidden:Disconnect()
			headerAdded:Disconnect()
			headerRemoved:Disconnect()
			if focusedBall then
				focusedBall.Enabled = false
				focusedBall = nil
			end
			for header in headers do
				updateHeader(header)
			end
			arrowAdded:Disconnect()
			arrowRemoved:Disconnect()
			standAdded:Disconnect()
			standRemoved:Disconnect()
			signAdded:Disconnect()
			signRemoved:Disconnect()
			ballSignAdded:Disconnect()
			ballSignRemoved:Disconnect()
			promptAdded:Disconnect()
			promptRemoved:Disconnect()
			for gui in signs do
				removeSign(gui)
			end
			standPreviews = {}
		end,
	}
end

return World
