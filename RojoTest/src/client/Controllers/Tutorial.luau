--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- Live onboarding. Roblox tutorial Beam texture and a free Creator Store
-- hand cursor; no generated artwork, recording, autoplay or synthetic input.
local Players = game:GetService("Players")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Shared = game.ReplicatedStorage.Shared
local Config: any = require(Shared.GameConfig)
local OceanEggCatalog = require(Shared.OceanEggCatalog)
local WorldRefs = require(Shared.WorldRefs)
local Insets = require(script.Parent.Parent.Modules.GuiInsets)
local Kit: any = require(script.Parent.HudKit)
local Guide = {}
local HAND = "rbxassetid://9071533698"
local firstBall = Config.find(Config.stonesForWorld(1), "Smooth")
local forestEgg = Config.find(Config.Eggs, "Common")
local kelpEgg = assert(OceanEggCatalog.find("Common", 2))
local kelpPets = Config.eggPets(kelpEgg.id, 2)
local kelpCost = Config.eggCost(forestEgg, 2)

local function needsOceanGuide(data: any): boolean
	if Config.Balance.manualBest(data) >= Config.eggRequiredDistance("Rare") then
		return false
	end
	for _, pet in kelpPets do
		if data.discoveredPets and data.discoveredPets[pet.id] then
			return false
		end
	end
	return true
end

function Guide.mount(context: any)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "BallTutorial"
	Insets.prepare(gui)
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 58
	gui.Parent = player:WaitForChild("PlayerGui")
	local safe = Instance.new("Frame")
	safe.Name = "SafeArea"
	safe.BackgroundTransparency = 1
	safe.Size = UDim2.fromScale(1, 1)
	safe.Parent = gui
	local title = Kit.text(safe, "Instruction", "", 0, 0, 600, 58, 24)
	title.AnchorPoint = Vector2.new(0.5, 0)
	title.TextWrapped = true
	local hand = Instance.new("ImageLabel")
	hand.Name = "TapPointer"
	hand.BackgroundTransparency = 1
	hand.Image = HAND
	hand.Size = UDim2.fromOffset(58, 58)
	hand.AnchorPoint = Vector2.new(0.5, 0)
	hand.Parent = safe
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ hand })
		end)
	end)
	local arrows = require(Shared.DirectionGuide).new({ name = "TutorialChevrons", automatic = false })
	local summary = Kit.frame(safe, "FirstKickHelp", 0, 0, 500, 184, P.Deep)
	summary.AnchorPoint = Vector2.new(0.5, 0.5)
	Kit.corner(summary, 12)
	Kit.stroke(summary, 2)
	Kit.text(summary, "Heading", "GREAT KICK! WHAT'S NEXT?", 14, 10, 472, 32, 23, P.Gold)
	local explanation = Kit.text(
		summary,
		"Explanation",
		"Train for Skill. Kick for Wins.\nSpend Wins on balls and pets to train faster.",
		16,
		51,
		468,
		64,
		21
	)
	local summaryDismissed = false
	Kit.button(summary, "Continue", "LET'S GO!", 145, 128, 210, 44, P.Lime, 22, function()
		summaryDismissed = true
	end)
	local lastStage: number? = nil
	local hasSeenShot = false
	local cachedTarget: BasePart? = nil
	local cachedKey = ""
	local lookupAt = 0
	local searchAt = 0
	local cachedButton: GuiObject? = nil
	local function visible(node: Instance): boolean
		local current: Instance? = node
		while current and current ~= player.PlayerGui do
			if current:IsA("GuiObject") and not current.Visible then
				return false
			end
			if current:IsA("ScreenGui") and not current.Enabled then
				return false
			end
			current = current.Parent
		end
		return current == player.PlayerGui
	end
	local function findButton(names: { string }, now: number): GuiObject?
		if now < searchAt and cachedButton and visible(cachedButton) and table.find(names, cachedButton.Name) then
			return cachedButton
		end
		searchAt = now + 0.25
		cachedButton = nil
		for _, name in names do
			for _, node in player.PlayerGui:GetDescendants() do
				if node.Name == name and node:IsA("GuiButton") and visible(node) then
					cachedButton = node
					return node
				end
			end
		end
		return nil
	end
	local function target(arena: Instance, key: string, now: number): BasePart?
		local lookupKey = arena.Name .. ":" .. key
		if lookupKey == cachedKey and cachedTarget and cachedTarget:IsDescendantOf(arena) then
			return cachedTarget
		end
		if lookupKey == cachedKey and now < lookupAt then
			return nil
		end
		cachedKey, cachedTarget, lookupAt = lookupKey, nil, now + 1
		if key == "Train" then
			local zone = WorldRefs.training(arena)
			local lane = zone and zone:FindFirstChild("TrainingLane1")
			local strip = lane and lane:FindFirstChild("TrainingStrip")
			if strip and strip:IsA("BasePart") then
				cachedTarget = strip
			end
		elseif key == "Kick" then
			local apron = WorldRefs.kickZoneFloor(arena)
			if apron and apron:IsA("BasePart") then
				cachedTarget = apron
			end
		elseif key == "Egg" then
			local _, anchor = WorldRefs.eggStation(arena, "Common")
			cachedTarget = anchor
		elseif key == "Ball" then
			local stand = WorldRefs.balls(arena)
			if stand then
				for _, node in stand:GetDescendants() do
					if node:IsA("ProximityPrompt") and node:GetAttribute("BallId") == "Smooth" then
						local parent = node.Parent
						if parent and parent:IsA("Attachment") then
							parent = parent.Parent
						end
						if parent and parent:IsA("BasePart") then
							cachedTarget = parent
						end
						break
					end
				end
			end
		end
		return cachedTarget
	end
	local function clear()
		arrows:setEnabled(false)
		hand.Visible = false
		summary.Visible = false
		title.Visible = false
	end
	return {
		frame = function(now: number)
			clear()
			local info = context.snapshot()
			if not info then
				return
			end
			local d = info.data
			local stage = d.tutorialStage or 0
			local ocean = d.world == 2
			if d.world == 1 then
				if lastStage == 1 and stage == 2 then
					hasSeenShot = true
				elseif lastStage and stage < lastStage then
					summaryDismissed, hasSeenShot = false, false
				end
				lastStage = stage
			end
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if
				(d.world == 1 and stage >= 5)
				or (ocean and not needsOceanGuide(d))
				or (d.world ~= 1 and not ocean)
				or not root
				or not root:IsA("BasePart")
				or not hum
				or hum.Health <= 0
				or context.flying()
				or player:GetAttribute("DevPreviewWorld") ~= nil
				or player:GetAttribute("MapIntroActive") ~= false
				or GuiService.MenuIsOpen
			then
				return
			end
			local panel = context.panel()
			if panel and panel ~= "Inventory" and panel ~= "Pets" and not string.find(panel, "Egg") then
				return
			end
			local size = safe.AbsoluteSize
			local phone = size.Y < 520
			local auto = context.autoButton
			local top = auto.AbsolutePosition.Y + auto.AbsoluteSize.Y - safe.AbsolutePosition.Y + 10
			title.Position = UDim2.new(0.5, 0, 0, math.max(if phone then 64 else 100, top))
			title.Size = UDim2.fromOffset(math.min(620, size.X - 160), if phone then 44 else 58)
			title.TextSize = if phone then 18 else 24
			title.Visible = true
			local key = ""
			local button: GuiObject? = nil
			local pointer: Vector2? = nil
			if ocean then
				if Config.Balance.manualBest(d) == 0 then
					title.Text, key = "Kick once to earn your first Kelp Egg", "Kick"
				elseif d.wins < kelpCost then
					title.Text, key = Config.format(kelpCost - d.wins) .. " more Wins for " .. kelpEgg.name, "Kick"
				else
					title.Text, key = "Hatch a " .. kelpEgg.name .. " for " .. Config.format(kelpCost) .. " Wins", "Egg"
				end
			elseif stage == 0 then
				if info.training then
					title.Text = "Train on the field: " .. tostring(math.floor(d.tutorialSkill or 0)) .. " / 30 Skill"
				else
					title.Text, key = "Walk onto the first training field", "Train"
				end
			elseif stage == 1 then
				key = "Kick"
				title.Text = if info.training
					then "Leave the field and follow the arrows to KICK"
					else "Go to the yellow zone and KICK your ball"
				if info.canThrow and not info.training then
					key = ""
					button = context.throwButton
					title.Text = "Step onto Kick Zone or press KICK to prepare"
				end
				if context.timing() then
					button = nil
					title.Text = "Click / tap or press Space to lock each meter"
				end
			elseif stage == 2 then
				local cost = firstBall.cost
				if d.wins < cost and not d.stones.Smooth then
					key = "Kick"
					title.Text = Config.format(cost - d.wins) .. " more Wins for " .. firstBall.name
				else
					key = "Ball"
					local ballName = firstBall.name
					title.Text = if d.stones.Smooth
						then "Equip " .. ballName .. " at the ball stand to continue"
						else "Buy " .. ballName .. " for " .. Config.format(cost) .. " Wins"
					if panel == "Inventory" then
						key = ""
						local selected = false
						local collector = player.PlayerGui:FindFirstChild("CollectorUI")
						if collector then
							local details = collector:FindFirstChild("BallDetails", true)
							if details then
								for _, node in details:GetDescendants() do
									if node:IsA("TextLabel") and node.Text == firstBall.name then
										selected = true
										break
									end
								end
							end
						end
						button = findButton(if selected then { "EquipBall" } else { "BallCardSmooth" }, now)
					end
				end
			elseif stage == 3 then
				local cost = Config.eggCost(forestEgg, 1)
				if d.wins < cost then
					title.Text, key = Config.format(cost - d.wins) .. " more Wins for " .. forestEgg.name, "Kick"
				else
					title.Text, key = "Hatch a " .. forestEgg.name .. " for " .. Config.format(cost) .. " Wins", "Egg"
				end
			elseif stage == 4 then
				title.Text = "Open Pets and Equip Best to boost your training"
				button = findButton(
					if panel == "Pets"
						then { "HatchTap", "HatchContinue", "EquipBest" }
						else { "HatchTap", "HatchContinue", "NavPets" },
					now
				)
			end
			if key == "Egg" then
				pointer = context.eggTutorialPoint("Common")
				if pointer or panel then
					key = ""
					if not pointer then
						button = findButton({ "Hatch" }, now)
					end
				end
			elseif key == "Kick" and info.canThrow and not info.training and not context.timing() then
				button, key = context.throwButton, ""
			end
			if
				not ocean
				and stage == 2
				and hasSeenShot
				and not summaryDismissed
				and not panel
				and not context.timing()
			then
				local missing = math.max(0, firstBall.cost - d.wins)
				explanation.Text = if d.stones.Smooth
					then "Equip " .. firstBall.name .. " to train faster."
					else firstBall.name .. " costs " .. Config.format(firstBall.cost) .. " Wins.\n" .. (if missing
							> 0
						then Config.format(missing) .. " more Wins to train faster."
						else "Visit the ball shop to train faster.")
				title.Visible = false
				summary.Position = UDim2.fromScale(0.5, 0.48)
				local scale = summary:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
				scale.Scale = math.min(1, (size.X - 120) / 500, (size.Y - 140) / 184)
				scale.Parent = summary
				summary.Visible = true
				return
			end
			if button and visible(button) then
				pointer = button.AbsolutePosition + button.AbsoluteSize * Vector2.new(0.65, 1)
			end
			if pointer and not context.timing() then
				hand.Position = UDim2.fromOffset(
					math.clamp(pointer.X - safe.AbsolutePosition.X, 32, size.X - 32),
					math.clamp(
						pointer.Y
							- safe.AbsolutePosition.Y
							- 5
							+ (if d.settings.effects then math.sin(now * 5) * 5 else 0),
						0,
						size.Y - 60
					)
				)
				hand.Visible = true
			end
			if panel or key == "" or context.timing() then
				return
			end
			local arena = WorldRefs.world(d.world)
			local goal = arena and target(arena, key, now)
			if not goal then
				return
			end
			local destination = goal.Position
			if key == "Train" or key == "Kick" then
				local localRoot = goal.CFrame:PointToObjectSpace(root.Position)
				destination = goal.CFrame:PointToWorldSpace(
					Vector3.new(
						math.clamp(localRoot.X, -goal.Size.X / 2 + 3, goal.Size.X / 2 - 3),
						goal.Size.Y / 2 + 1.2,
						math.clamp(localRoot.Z, -goal.Size.Z / 2 + 3, goal.Size.Z / 2 - 3)
					)
				)
			end
			local start = root.Position - Vector3.new(0, 1, 0)
			arrows:setSource(start)
			arrows:setTarget(destination)
			arrows:setEnabled(true)
			arrows:update(now, d.settings.effects == false)
		end,
		destroy = function()
			arrows:destroy()
			gui:Destroy()
		end,
	}
end

return Guide
