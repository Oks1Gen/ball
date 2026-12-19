--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local Controller = {}
function Controller:Init(_context: any) end
function Controller:Start()
	local clientRoot = script.Parent.Parent
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local Lighting = game:GetService("Lighting")
	local ProximityPrompts = game:GetService("ProximityPromptService")
	local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
	local WorldRefs = require(ReplicatedStorage.Shared:WaitForChild("WorldRefs"))
	local TrainingMotion = require(ReplicatedStorage.Shared:WaitForChild("TrainingMotion"))
	local TrainingShot = require(clientRoot.Modules:WaitForChild("TrainingShot"))
	local KickAnimation = require(clientRoot:WaitForChild("KickAnimation"))
	local FlightVisuals = require(clientRoot:WaitForChild("FlightVisuals"))
	local Snapshot = require(clientRoot.Modules:WaitForChild("Snapshot"))
	local MarketplaceCatalog = require(clientRoot.Modules:WaitForChild("MarketplaceCatalog"))
	MarketplaceCatalog.start()
	local GuiInsets = require(clientRoot.Modules:WaitForChild("GuiInsets"))
	local HudLayout = require(clientRoot.Modules:WaitForChild("HudLayout"))
	local Presentation = require(clientRoot.Modules:WaitForChild("UiPresentation"))
	local Kit = require(clientRoot.Controllers:WaitForChild("HudKit"))
	local HudBuilder = require(clientRoot.Controllers:WaitForChild("HudBuilder"))
	local UpgradeNotices = require(clientRoot.Controllers:WaitForChild("UpgradeNotices"))
	local TopbarControls = require(clientRoot.Controllers:WaitForChild("TopbarControls"))
	local HudMotion = require(clientRoot.Controllers:WaitForChild("HudMotion"))
	local MotionConfig = require(ReplicatedStorage.Shared:WaitForChild("UiMotionConfig"))
	local HudPanels = require(clientRoot.Controllers:WaitForChild("HudPanels"))
	local PetFollowers = require(clientRoot.Controllers:WaitForChild("PetFollowers"))
	local InputController = require(clientRoot.Controllers:WaitForChild("InputController"))
	local AudioEffects = require(clientRoot.Controllers:WaitForChild("AudioEffects"))
	local LevelUpEffects = require(clientRoot.Controllers:WaitForChild("LevelUpEffects"))
	local GoalImpactEffects = require(clientRoot.Controllers:WaitForChild("GoalImpactEffects"))
	local TrainingBoost = require(clientRoot.Controllers:WaitForChild("TrainingBoost"))
	local BallHolder = require(clientRoot.Controllers:WaitForChild("BallHolder"))
	local WorldVisuals = require(clientRoot.Controllers:WaitForChild("WorldVisuals"))
	local portalOutline = require(clientRoot.Controllers:WaitForChild("PortalOutline")).new()
	local kickZoneAura = require(clientRoot.Controllers:WaitForChild("KickZoneAura")).new()
	local EggDisplay = require(clientRoot.Controllers:WaitForChild("EggDisplay"))
	task.spawn(function()
		require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("VolcanicEggVisual")).start()
	end)
	local player = Players.LocalPlayer
	local remotes = require(ReplicatedStorage.Shared:WaitForChild("Net")).client()
	local function remote(name: string): RemoteEvent
		local node = remotes:WaitForChild(name)
		if node and node:IsA("RemoteEvent") then
			return node
		end
		error("Missing gameplay remote: " .. name)
	end
	local action = remote("Action")
	local update = remote("Update")
	local effect = remote("Effect")
	local yellow = P.Gold
	local latest: any = nil
	local currentPanel: string? = nil
	local visitedPortal: BasePart? = nil
	local topbar: any = nil
	local flight: any = nil
	local trainingShot: any = nil
	local hatchBusy = false
	local modalPromptState: boolean? = nil
	local activeEgg = "Common"
	local collectorUI: any = nil
	local adminUI: any = nil
	local panels: any = nil
	local kickTiming: any = nil
	local petUiSound: ((string, number?, number?) -> ())? = nil
	local openPanel: (string) -> () = function() end

	local function send(command: string, value: any?, extra: any?)
		if command == "PetCraft" then
			openPanel("PetCraft")
			return
		end
		if command == "Throw" and kickTiming then
			kickTiming.request()
			return
		end
		if player:GetAttribute("MapIntroActive") and command ~= "Snapshot" then
			return
		end
		action:FireServer(command, value, extra)
	end

	-- The HUD lives on a probe frame that reports the area the engine really
	-- granted, so the board never reaches into the notch or the gesture bar.
	local gui = Instance.new("ScreenGui")
	gui.Name = "SkippingHUD"
	GuiInsets.prepare(gui)
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local probe = Instance.new("Frame")
	probe.Name = "SafeArea"
	probe.Size = UDim2.fromScale(1, 1)
	probe.BackgroundTransparency = 1
	probe.Parent = gui
	local canvas = Instance.new("Frame")
	canvas.Name = "Canvas"
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.fromScale(0.5, 0.5)
	canvas.Size = UDim2.fromOffset(1280, 720)
	canvas.BackgroundTransparency = 1
	canvas.Parent = probe
	local scale = Instance.new("UIScale")
	scale.Parent = canvas
	local blur = Instance.new("BlurEffect")
	blur.Name = "SkippingMenuBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local effectsFolder = Instance.new("Folder")
	effectsFolder.Name = "SkippingClientEffects"
	effectsFolder.Parent = workspace
	local followerFolder = Instance.new("Folder")
	followerFolder.Name = "PetFollowers"
	followerFolder.Parent = effectsFolder
	EggDisplay.mount(effectsFolder, function()
		return latest == nil or latest.data.settings.effects ~= false
	end, function()
		return hatchBusy
	end)
	require(clientRoot.Controllers.OrbitalEggDisplay).mount(function()
		return latest == nil or latest.data.settings.effects ~= false
	end, function()
		return hatchBusy
	end)
	local playWorkshopResult = require(clientRoot.Controllers.PetWorkshopShowpiece).mount(function()
		return not hatchBusy and (latest == nil or latest.data.settings.effects ~= false)
	end)

	local hudRefs = HudBuilder.build({
		canvas = canvas,
		send = send,
		openPanel = function(name: string)
			openPanel(name)
		end,
		snapshot = function()
			return latest
		end,
	})
	local hud = hudRefs.hud
	local hudMotion = HudMotion.mount(hud, canvas, scale)
	local blurTween: Tween? = nil
	local levelTween: Tween? = nil
	local levelTarget: number? = nil
	local levelReduced: boolean? = nil
	local notifications: any = nil
	local function syncPresentation()
		local modal = currentPanel ~= nil
		if modal then
			if modalPromptState == nil then
				modalPromptState = ProximityPrompts.Enabled
			end
			ProximityPrompts.Enabled = false
		elseif modalPromptState ~= nil then
			ProximityPrompts.Enabled = modalPromptState
			modalPromptState = nil
		end
		local reduced = latest ~= nil and latest.data.settings.effects == false
		local cinematics = flight ~= nil and flight.rare == true and not reduced
		gui.Enabled = not cinematics
		followerFolder.Parent = if cinematics then nil else effectsFolder
		if notifications then
			notifications.setReduced(reduced)
			notifications.setHidden(cinematics)
		end
		if topbar then
			topbar.setHidden(modal or cinematics, reduced)
		end
		if modal and kickTiming and kickTiming.active() then
			kickTiming.cancel()
		end
		hud.Visible = true
		hudMotion.setHidden(modal, latest and latest.data.settings.effects == false)
		if collectorUI then
			collectorUI:setModalOpen(modal)
		end
		if adminUI then
			adminUI.setIndicatorHidden(modal)
		end
		local goal = if modal then MotionConfig.Blur.Size else 0
		if blur:GetAttribute("Goal") ~= goal or reduced then
			if blurTween then
				blurTween:Cancel()
			end
			blur:SetAttribute("Goal", goal)
			blurTween = nil
			if reduced then
				blur.Size = goal
			else
				local tween = TweenService:Create(blur, TweenInfo.new(MotionConfig.Blur.Time), { Size = goal })
				blurTween = tween
				tween:Play()
			end
		end
	end

	local layout =
		{ mode = "landscape", portrait = false, width = 1280, height = 720, levelWidth = 592, levelHeight = 61 }
	local pins = HudLayout.pins(HudLayout.landscape(), hud)
	local catalogConnection = MarketplaceCatalog.changed:Connect(function(key)
		if latest and hud:FindFirstChild(key, true) then
			HudBuilder.updateCommerce(hudRefs, latest.data, layout.mode == "phoneLandscape")
		end
	end)
	local measured = Vector2.zero
	-- The probe reports the granted rectangle only after the engine runs its
	-- first layout pass. The first real measurement therefore only sets the
	-- orientation, it never switches it, so no panel is closed on startup.
	local orientationKnown = false

	local function closePanel(switching: boolean?, onClosed: (() -> ())?)
		if currentPanel == "Offline" and not switching and latest and not latest.welcome.claimed then
			return
		end

		if collectorUI then
			collectorUI:close()
			collectorUI:setHidden(false)
		end
		if adminUI then
			adminUI.close()
		end
		currentPanel = nil
		panels.close(onClosed)
		hatchBusy = false
		if not switching then
			syncPresentation()
		end
	end

	panels = HudPanels.mount({
		canvas = canvas,
		send = send,
		snapshot = function()
			return latest
		end,
		closePanel = closePanel,
		showPanel = function(name: string)
			currentPanel = name
			syncPresentation()
		end,
		finishWelcome = function()
			closePanel(true, function()
				if currentPanel == nil and latest and latest.dailyReward.ready then
					panels.open("Daily")
				else
					syncPresentation()
				end
			end)
		end,
	})

	-- Landscape keeps the wide board, portrait rebuilds the same elements as a
	-- narrow column with the primary buttons at the bottom of the screen.
	local function applyLayout()
		local camera = workspace.CurrentCamera
		local viewport = camera.ViewportSize
		local area = GuiInsets.area(viewport, probe)
		local granted = probe.AbsoluteSize
		local portrait = area.size.X < area.size.Y
		if not orientationKnown then
			layout.portrait = portrait
			if granted.X > 0 and granted.Y > 0 then
				orientationKnown = true
			end
		elseif portrait ~= layout.portrait then
			layout.portrait = portrait
			closePanel()
		end
		layout.width = area.size.X
		layout.height = area.size.Y
		local spec = if portrait then HudLayout.portrait(area.size.X, area.size.Y) else HudLayout.landscape()
		local phone = game:GetService("UserInputService").TouchEnabled and area.size.Y < 520
		if not portrait and phone then
			spec = HudLayout.phoneLandscape(math.min(area.size.X / 1280, area.size.Y / 720), area.size.X)
		end
		layout.mode = spec.mode
		hudMotion.layout(phone)
		HudLayout.apply(spec, { hud, canvas })
		-- Scale the entire offer, including its artwork, price and hover motion.
		for _, name in { "StarterPack", "DoubleSkill", "DoubleWins" } do
			local offer = HudLayout.findNode(hud, name)
			local base = if phone or portrait then 1 else 1.4
			if offer then
				offer:SetAttribute("RestScale", base)
				local motion = offer:FindFirstChild("RestScale")
				if not motion then
					local resting = Instance.new("UIScale")
					resting.Name = "RestScale"
					resting.Parent = offer
					motion = resting
				end
				if motion and motion:IsA("UIScale") then
					motion.Scale = base
				end
			end
			local shadow = HudLayout.findNode(hud, name .. "Shadow")
			if shadow then
				local motion = shadow:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
				motion.Scale = base
				motion.Parent = shadow
			end
		end
		local level = spec.elements["LevelBar"]
		layout.levelWidth = level.w
		layout.levelHeight = level.h
		if portrait then
			scale.Scale = 1
			canvas.Size = UDim2.fromOffset(area.size.X, area.size.Y)
			canvas.Position = UDim2.fromOffset(area.offset.X + area.size.X / 2, area.offset.Y + area.size.Y / 2)
		else
			local factor = math.max(0.01, math.min(area.size.X / 1280, area.size.Y / 720))
			scale.Scale = factor
			canvas.Size = UDim2.fromOffset(1280, 720)
			-- The canvas is anchored in its middle, so the board is centred
			-- inside the granted rectangle.
			canvas.Position = UDim2.fromOffset(area.offset.X + area.size.X / 2, area.offset.Y + area.size.Y / 2)
			local gutter = (area.size.X / factor - 1280) / 2
			local margin = 16 / factor
			pins = HudLayout.pins(spec, hud)
			for _, pin in pins do
				local x = pin.side == "left" and (-gutter + margin + pin.offset)
					or (1280 + gutter - margin + pin.offset)
				local position = pin.node.Position
				pin.node.Position = UDim2.new(0, x, position.Y.Scale, position.Y.Offset)
			end
		end
		-- TextScaled constraints cap physical pixels, so they must follow the
		-- board and the larger side offers as well as their containing plates.
		for _, label in hud:GetDescendants() do
			if label:IsA("TextLabel") then
				local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
				if limit then
					local extra = 1
					local ancestor = label.Parent
					while ancestor and ancestor ~= hud do
						local rest = ancestor:GetAttribute("RestScale")
						if typeof(rest) == "number" then
							extra *= rest
						end
						ancestor = ancestor.Parent
					end
					local factor = scale.Scale * extra
					limit.MinTextSize = 1
					limit.MaxTextSize = math.max(1, math.floor(label.TextSize * factor))
					limit.MinTextSize = math.min(limit.MaxTextSize, math.max(1, math.floor(10 * factor)))
				end
			end
		end
		if latest then
			HudBuilder.updateCommerce(hudRefs, latest.data, layout.mode == "phoneLandscape")
		end
		hudMotion.refresh()
		panels.layout()
	end

	local function notice(message: string?, kind: string?, wins: number?, distance: number?)
		if flight and flight.rare and (not latest or latest.data.settings.effects) then
			table.insert(flight.notices, { message = message, kind = kind, wins = wins, distance = distance })
		elseif notifications then
			notifications.show(message, kind, wins, distance)
		end
	end

	local function openCollector(name: string, kind: string, eggId: string?)
		local inventoryTab = kind == "Pets" or kind == "Eggs" or kind == "Inventory"
		if not (inventoryTab and collectorUI:isInventoryOpen()) then
			closePanel(true)
		end
		currentPanel = name
		syncPresentation()
		collectorUI:setHidden(false)
		collectorUI:open(kind, eggId)
	end

	local function availableEggs()
		return Config.eggsForWorld(if latest then latest.data.world else 1)
	end

	local function selectedEgg()
		local eggs = availableEggs()
		return Config.find(eggs, activeEgg) or eggs[1]
	end

	local function openEgg(id: string)
		local egg = Config.find(availableEggs(), id)
		if not egg then
			return
		end
		activeEgg = id
		openCollector(egg.name, "Eggs", id)
	end

	collectorUI = require(clientRoot.CollectorUI).mount({
		playSound = function(id, volume, speed)
			if petUiSound then
				petUiSound(id, volume, speed)
			end
		end,
		send = send,
		close = closePanel,
		open = function(name: string)
			if name == "Eggs" and currentPanel == selectedEgg().name then
				closePanel()
			else
				openPanel(name)
			end
		end,
		selectEgg = function(id: string)
			activeEgg = id
			currentPanel = Config.find(Config.Eggs, id).name
		end,
	})

	openPanel = function(name: string)
		if currentPanel == name then
			closePanel()
			return
		end
		if name == "Eggs" then
			openEgg(selectedEgg().id)
			return
		end
		if name == "Trails" then
			openCollector("Trails", "Trails")
		elseif name == "Settings" then
			panels.open("Settings")
		elseif name == "UpdateLog" then
			panels.open("UpdateLog")
		elseif name == "Dev" then
			if adminUI then
				adminUI.open()
			end
		elseif name == "Rebirth" then
			panels.open("Rebirth")
		elseif name == "Inventory" then
			openCollector("Inventory", "Inventory")
		elseif name == "Pets" then
			openCollector("Pets", "Pets")
		elseif name == "PetCraft" then
			panels.open("PetCraft")
		elseif name == "Gifts" then
			panels.open("Gifts")
		elseif name == "Daily" then
			panels.open("Daily")
		elseif name == "Shop" then
			openCollector("Shop", "Shop")
		end
	end

	local upgradeNotices = UpgradeNotices.mount({
		parent = player:WaitForChild("PlayerGui"),
		send = send,
		-- Absolute Y of the Auto Kick bottom: the top cluster stacks under it.
		top = function(): number
			local auto = hudRefs.auto
			return auto.AbsolutePosition.Y + auto.AbsoluteSize.Y
		end,
		blocked = function()
			return currentPanel ~= nil
				or flight ~= nil
				or hatchBusy
				or player:GetAttribute("MapIntroActive") == true
				or (kickTiming ~= nil and kickTiming.active())
				or game:GetService("GuiService").MenuIsOpen
		end,
		open = function(upgrade: any)
			if upgrade.kind == "Ball" then
				openCollector("Inventory", "Inventory", upgrade.itemId)
			else
				openPanel(if upgrade.kind == "Trail" then "Trails" else "Rebirth")
			end
		end,
	})

	topbar = TopbarControls.mount(player, function(name: string)
		openPanel(name)
	end)

	applyLayout()
	local viewportConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)
	probe:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyLayout)

	local effects = AudioEffects.mount({
		canvas = canvas,
		distanceLabel = hudRefs.distanceText,
		effectsFolder = effectsFolder,
		snapshot = function()
			return latest
		end,
		panelOpen = function()
			return currentPanel ~= nil
		end,
	})
	petUiSound = effects.playSound
	local levelUp = LevelUpEffects.mount({
		player = player,
		effectsFolder = effectsFolder,
		snapshot = function()
			return latest
		end,
		playSound = effects.playSound,
		blocked = function()
			return flight ~= nil or player:GetAttribute("MapIntroActive") == true
		end,
	})
	local reveal = require(clientRoot.Controllers.UnlockReveal).mount({
		player = player,
		world = function()
			return if latest then latest.data.world else 1
		end,
		reduced = function()
			return latest ~= nil and latest.data.settings.effects == false
		end,
		playSound = effects.playSound,
	})
	notifications = require(clientRoot.Controllers.Notifications).mount({
		parent = player:WaitForChild("PlayerGui"),
		snapshot = function()
			return latest
		end,
		playSound = effects.playSound,
		anchor = function(): Vector2
			local auto = hudRefs.auto
			return Vector2.new(auto.AbsolutePosition.X + auto.AbsoluteSize.X / 2, upgradeNotices.bottom())
		end,
	})
	local followers = PetFollowers.mount({
		effectsFolder = followerFolder,
		effects = function()
			return latest == nil or latest.data.settings.effects
		end,
	})
	-- A premium template can arrive after the initial equipped snapshot.
	local templateAdded = game.ReplicatedStorage.Shared.PetTemplates.ChildAdded:Connect(function(template)
		if latest and template:GetAttribute("MeshReady") then
			for _, pet in Snapshot.pets() do
				if pet.id == template.Name then
					followers.refresh(Snapshot.equipped(), Snapshot.pets())
					break
				end
			end
		end
	end)
	local balls = BallHolder.mount()
	local trainingTrail = require(clientRoot:WaitForChild("TrainingTrail")).new()
	local world = WorldVisuals.mount({
		progress = function()
			return latest and latest.data
		end,
		effects = function()
			return latest == nil or latest.data.settings.effects
		end,
	})
	local laneAura = require(clientRoot.Modules:WaitForChild("LaneAura")).mount(world, effectsFolder)
	local goalEffects = GoalImpactEffects.mount({
		laneHit = laneAura.hit,
		folder = effectsFolder,
		enabled = function()
			return latest == nil or latest.data.settings.effects ~= false
		end,
	})
	local trainingBoost = TrainingBoost.mount({
		skillLabel = hudRefs.skillText,
		playSound = effects.playSound,
		folder = effectsFolder,
		snapshot = function()
			return latest
		end,
		blocked = function()
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			return currentPanel ~= nil
				or flight ~= nil
				or player:GetAttribute("MapIntroActive") == true
				or not hum
				or hum.Health <= 0
		end,
		send = send,
		pop = function(paid: boolean)
			effects.playSound("rbxasset://sounds/volume_slider.ogg", 0.26, if paid then 1.65 else 1.3)
		end,
	})
	local kickScene = require(clientRoot.KickScene).mount(player, {
		effects = function()
			return not latest or latest.data.settings.effects ~= false
		end,
		shake = function()
			return not latest or latest.data.settings.shake ~= false
		end,
	})
	kickTiming = require(clientRoot.Controllers.KickTiming).mount({
		snapshot = function()
			return latest
		end,
		canStart = function()
			return latest ~= nil
				and latest.canThrow
				and not latest.training
				and not flight
				and currentPanel == nil
				and not player:GetAttribute("MapIntroActive")
		end,
		canContinue = function()
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			return latest ~= nil
				and latest.canThrow
				and not latest.training
				and not flight
				and currentPanel == nil
				and hum ~= nil
				and hum.Health > 0
				and not player:GetAttribute("MapIntroActive")
		end,
		send = function(command: string, value: any?, extra: any?)
			action:FireServer(command, value, extra)
		end,
		beginScene = function()
			local worldIndex = latest and latest.data.world
			kickScene.begin(
				worldIndex and WorldRefs.world(worldIndex),
				balls.held():GetPivot(),
				worldIndex,
				if latest then latest.data.stone else "Pebble"
			)
		end,
		readyScene = kickScene.ready,
		accuracyScene = kickScene.accuracy,
		cancelScene = kickScene.cancel,
		moving = function()
			local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			return humanoid ~= nil and humanoid.MoveDirection.Magnitude > 0.15
		end,
	})
	local eggPlayerGui = player:WaitForChild("PlayerGui")
	local eggNavShop: GuiObject? = nil
	local eggRightOffer = hud:FindFirstChild("DoubleSkill", true)
	local function buyEgg(key: string)
		local entry = MarketplaceCatalog.get(key)
		if entry and entry.error then
			task.spawn(MarketplaceCatalog.load, key)
		elseif MarketplaceCatalog.available(key) then
			send("Product", key)
		end
	end
	local eggPreview = require(clientRoot.Controllers.EggPreview).mount({
		parent = eggPlayerGui,
		hudBounds = function(): (Vector2, Vector2)
			if not eggNavShop or not eggNavShop.Parent then
				local navigation = eggPlayerGui:FindFirstChild("CollectorUI")
				local shop = navigation and navigation:FindFirstChild("NavShop", true)
				eggNavShop = if shop and shop:IsA("GuiObject") then shop else nil
			end
			local expansion = (MotionConfig.Button.MaximumScale - 1) / 2
			local left = if eggNavShop
				then eggNavShop.AbsolutePosition.X + eggNavShop.AbsoluteSize.X * (1 + expansion)
				else -math.huge
			local right = if eggRightOffer
					and eggRightOffer:IsA("GuiObject")
					and eggRightOffer.Visible
				then eggRightOffer.AbsolutePosition.X - eggRightOffer.AbsoluteSize.X * expansion
				else math.huge
			local top = hudRefs.auto.AbsolutePosition.Y + hudRefs.auto.AbsoluteSize.Y * (1 + expansion)
			return Vector2.new(left, top), Vector2.new(right, hudRefs.skillText.AbsolutePosition.Y)
		end,
		playSound = effects.playSound,
		snapshot = function()
			return latest
		end,
		pets = Snapshot.pets,
		blocked = function()
			return currentPanel ~= nil or flight ~= nil or hatchBusy or player:GetAttribute("MapIntroActive") == true
		end,
		hatch = function(id: string, count: number)
			collectorUI:request("Hatch", id, count)
		end,
		buyEgg = buyEgg,
	})
	local input = InputController.mount({
		player = player,
		send = send,
		openPanel = function(name: string)
			openPanel(name)
		end,
		closePanel = closePanel,
		panel = function()
			return currentPanel
		end,
		clearHatch = function()
			hatchBusy = false
		end,
		snapshot = function()
			return latest
		end,
		activeEgg = function()
			return selectedEgg().id
		end,
		eggName = function(id: string)
			local isOrbital = latest and latest.data.world == 3
			local egg = Config.find(if isOrbital then availableEggs() else Config.Eggs, id)
			return egg and egg.name or ""
		end,
		hatch = function(id: string, count: number)
			collectorUI:request("Hatch", id, count)
		end,
		previewEgg = eggPreview.egg,
		buyEgg = buyEgg,
	})

	local tutorial = require(clientRoot.Controllers.Tutorial).mount({
		snapshot = function()
			return latest
		end,
		panel = function()
			return currentPanel
		end,
		flying = function()
			return flight ~= nil
		end,
		timing = function()
			return kickTiming.active()
		end,
		throwButton = hudRefs.throwButton,
		autoButton = hudRefs.auto,
		eggTutorialPoint = eggPreview.tutorialPoint,
	})

	local function showShotResult(info: any)
		notifications.show(
			"+" .. Config.format(info.wins) .. " WINS • " .. Config.format(info.distance) .. " m",
			"Success",
			info.wins,
			info.distance,
			info.personalBest
		)
	end

	local function finishThrowPresentation(token: any)
		flight = nil
		hudRefs.distanceText.Text = ""
		hudRefs.powerText.Visible = true
		if token.rare then
			syncPresentation()
			for _, item in token.notices do
				notice(item.message, item.kind, item.wins, item.distance)
			end
			if token.result then
				showShotResult(token.result)
			end
		end
	end

	local function beginThrow(info: any)
		local me = info.userId == player.UserId
		local viewedWorld = player:GetAttribute("DevPreviewWorld") or player:GetAttribute("SkippingWorld")
		if
			not me
			and typeof(viewedWorld) == "number"
			and typeof(info.world) == "number"
			and info.world ~= viewedWorld
		then
			return
		end
		if me and flight and flight.saved and flight.saved.cancel then
			local previous = flight
			previous.saved.cancel()
			finishThrowPresentation(previous)
		end
		local prep = if me then kickScene.take() else nil
		local manual = (info.returnDuration or 0) > 0
		local rare = info.superKickSlope ~= nil
		KickAnimation.play(
			info.userId,
			info.startedAt or workspace:GetServerTimeNow(),
			info.perfectCount,
			if manual then info.windup else nil,
			if prep then prep.phase else 0,
			rare
		)
		local token: any = { rare = rare, startedAt = info.startedAt, notices = {} }
		if me then
			kickTiming.accepted(info.timingMultiplier or 1)
			closePanel()
			flight = token
			balls.showHeld(false)
			hudRefs.powerText.Visible = false
			collectorUI:setHidden(true)
			if rare then
				syncPresentation()
			end
		end
		local saved = FlightVisuals.start(info, {
			me = me,
			player = player,
			preparation = prep,
			air = kickScene.air,
			active = function()
				return flight == token
			end,
			effects = function()
				return not latest or latest.data.settings.effects
			end,
			shake = function()
				return latest and latest.data.settings.shake
			end,
			ripple = effects.ripple,
			bounce = effects.bounce,
			trailLaunch = effects.trailLaunch,
			cinematicSound = effects.playCinematicSound,
			duckMusic = effects.duckMusic,
			zone = effects.zoneTransition,
			distance = function(value: string)
				hudRefs.distanceText.Text = value
			end,
			kick = function(feedback: any, themed: boolean?)
				followers.kick()
				if not themed and (info.perfectCount or 0) > 0 and (not latest or latest.data.settings.effects) then
					effects.playSound("rbxasset://sounds/impact_explosion_03.mp3", 0.24, 0.72)
				end
				if not themed then
					effects.playSound("rbxasset://sounds/action_jump.mp3", feedback.kickVolume, feedback.kickPlayback)
				end
			end,
			finish = function()
				finishThrowPresentation(token)
			end,
			receive = function(frame: CFrame)
				if latest and not latest.training and BallHolder.grip(player.Character) then
					balls.held():PivotTo(frame)
					balls.showHeld(true)
				end
			end,
		})
		token.saved = saved
	end

	local function hatchAnimation(pets: any, repeatHatch: boolean?)
		if hatchBusy then
			-- Open again on the hatch screen: the new pets replace the shown ones.
			if currentPanel == "Hatch" then
				collectorUI:hatch(pets, repeatHatch)
			end
			return
		end
		closePanel(true)
		hatchBusy = true
		currentPanel = "Hatch"
		syncPresentation()
		collectorUI:setHidden(false)
		collectorUI:hatch(pets, repeatHatch)
	end

	effect.OnClientEvent:Connect(function(kind: string, info: any, repeatHatch: boolean?)
		if kind == "PurchasePrompt" and type(info) == "table" then
			task.spawn(MarketplaceCatalog.prompt, info.key, latest and latest.data, function(message: string)
				notice(message)
			end, function(opened: boolean)
				send("CheckoutPrompt", info.token, opened)
			end)
		elseif kind == "KickReady" then
			kickTiming.ready(info)
		elseif kind == "KickAccuracyReady" then
			kickTiming.accuracyReady(info)
		elseif kind == "KickCancelled" then
			kickTiming.rejected(info)
		elseif kind == "Throw" then
			beginThrow(info)
		elseif kind == "ShotBounce" then
			if not (flight and flight.rare and (not latest or latest.data.settings.effects)) then
				effects.floatingGain(info.gain)
			end
		elseif kind == "ReefGoalArrival" then
			if flight and flight.startedAt == info.startedAt and flight.saved and flight.saved.reefGoalResult then
				flight.saved.reefGoalResult(info.position)
			end
		elseif kind == "Train" then
			effects.floatingGain(info.gain, info.boostMultiplier)
			balls.setPractice(latest and latest.data.stone or "Pebble", latest and latest.data.world)
		elseif kind == "TrainingBoost" then
			trainingBoost.confirmed(info)
		elseif kind == "Result" then
			if info.superKickStartedAt and flight and flight.startedAt == info.superKickStartedAt then
				flight.result = info
			else
				showShotResult(info)
			end
		elseif kind == "Hatch" then
			task.spawn(hatchAnimation, info, repeatHatch)
		elseif kind == "Egg" then
			openEgg(info)
		elseif kind == "AdminEgg" then
			local modal = panels.shell("Premium Egg", "Egg", 620, 385)
			for i, pet in Config.PremiumEggPets do
				local x = 20 + (i - 1) * 290
				Kit.petIcon(modal, pet, x + 50, 48, 180, 174)
				Kit.text(modal, "PetName" .. i, pet.name, x, 225, 280, 36, 25, pet.color)
				Kit.text(modal, "Boost" .. i, "×" .. pet.boost .. " Skill", x, 260, 280, 27, 22, yellow)
			end
			local label = MarketplaceCatalog.label("AdminEgg")
			Kit.button(modal, "BuyAdmin", "Get Both • " .. label, 143, 312, 334, 49, P.Lime, 27, function()
				if MarketplaceCatalog.available("AdminEgg") then
					send("Product", "AdminEgg")
				end
			end)
		elseif kind == "OpenWorkshop" then
			panels.open("PetCraft", info)
		elseif kind == "Open" then
			openPanel(info)
		elseif kind == "BallUnlocked" and type(info) == "string" then
			reveal.show(info)
		elseif kind == "PetCraftRejected" then
			require(clientRoot.Controllers.PetWorkshop).reject()
		elseif kind == "PetCraftResult" then
			playWorkshopResult(info)
			require(clientRoot.Controllers.PetWorkshop).present(info)
			if currentPanel ~= "PetCraft" then
				openPanel("PetCraft")
			end
		elseif kind == "PetLevelUp" then
			followers.levelUp(info)
			notice(
				"LEVEL UP!  " .. (if #info == 1 then info[1].name .. "  Lv " .. info[1].level else #info .. " pets"),
				"Success"
			)
		elseif kind == "ProgressionReward" then
			notice(info.message, if info.success then "Success" else "Error")
		elseif kind == "Rebirth" then
			closePanel()
			levelUp.rebirth()
			local count = type(info) == "table" and info.rebirths
			if type(count) == "number" then
				reveal.rebirth(count)
			else
				notice("REBIRTH! Your skill multiplier increased!", "Success")
			end
		elseif kind == "AdminResetView" or kind == "ShotCancelled" then
			kickTiming.cancel()
			if flight then
				local previous = flight
				local saved = flight.saved
				if saved and saved.cancel then
					saved.cancel()
				else
					FlightVisuals.releaseCamera(player, saved, saved and saved.fov or 70)
				end
				finishThrowPresentation(previous)
			end
		elseif kind == "World" then
			if currentPanel == "Worlds" then
				closePanel()
			end
			notice(
				if info == 3
					then "ORBITAL STATION"
					elseif info == 2 then "WORLD 2 • ×3 SKILL & WINS"
					else "Welcome back to World 1"
			)
		end
	end)

	update.OnClientEvent:Connect(function(payload: any)
		local info = Snapshot.apply(payload)
		latest = info
		levelUp.observe(info)
		if adminUI then
			adminUI.update(info)
		end
		topbar.setAdmin(info.isAdmin == true)
		collectorUI:update(info)
		collectorUI:setHidden(flight ~= nil)
		reveal.update(info)
		local d = info.data
		HudBuilder.updateCommerce(hudRefs, d, layout.mode == "phoneLandscape")
		gui:SetAttribute("ReducedMotion", d.settings.effects == false)
		upgradeNotices.update(info)
		hudRefs.skillText.Text = Config.format(d.skill) .. " SKILL"
		hudRefs.multiText.Text = "×" .. string.format("%.2f", info.multiplier) .. " Multiplier"
		local gainedLevels = info.trainingLevelsGained or 0
		hudRefs.levelUpText.Text = "Level Up! [x" .. tostring(gainedLevels) .. "]"
		hudRefs.levelUpText.Visible = info.training ~= nil and gainedLevels > 0
		hudRefs.levelText.Text = "Level " .. info.level
		hudRefs.maxText.Text = info.rebirthReady and "MAX LEVEL"
			or Config.format(d.skill - info.levelStart) .. " / " .. Config.format(info.nextLevel - info.levelStart)
		local progress = info.rebirthReady and 1
			or math.clamp((d.skill - info.levelStart) / math.max(1, info.nextLevel - info.levelStart), 0, 1)
		local reduced = d.settings.effects == false
		if progress ~= levelTarget or reduced ~= levelReduced then
			levelTarget, levelReduced = progress, reduced
			if levelTween then
				levelTween:Cancel()
				levelTween = nil
			end
			if reduced then
				hudRefs.levelFill.Size = UDim2.fromScale(progress, 1)
			else
				local tween = TweenService:Create(hudRefs.levelFill, TweenInfo.new(0.3), {
					Size = UDim2.fromScale(progress, 1),
				})
				levelTween = tween
				tween:Play()
			end
		end
		hudRefs.rebirthText.Text = tostring(d.rebirths)
		hudRefs.winsText.Text = Config.format(d.wins)
		hudRefs.friendText.Text = "Friend Boost +" .. info.friendBoost .. "%"
		hudRefs.powerText.Text = "HIT: "
			.. Config.format(info.shotDistance or Config.shotDistance(d.skill, 1, d.world))
			.. " m"
			.. (if info.courseProgress then "  •  COURSE " .. math.floor(info.courseProgress * 100) .. "%" else "")
		hudRefs.powerText.Visible = not flight
		local manualBest = Config.Balance.manualBest(d)
		local nextShopDistance = Config.Balance.nextShopDistance(manualBest)
		hudRefs.bestText.Text = "MANUAL BEST "
			.. Config.format(manualBest)
			.. " m"
			.. (if nextShopDistance then "  •  SHOP " .. Config.format(nextShopDistance) .. " m" else "")
		hudRefs.rebirthPercent.Text = math.floor((info.rebirthProgress or 0) * 100) .. "%"
		hudRefs.throwButton.Visible = info.canThrow and not flight and not info.training
		local throwShadow = HudLayout.findNode(hud, "ThrowShadow")
		if throwShadow and throwShadow:IsA("GuiObject") then
			throwShadow.Visible = hudRefs.throwButton.Visible
		end
		local autoCaption = Kit.captionOf(hudRefs.auto)
		if autoCaption then
			autoCaption.Text = info.auto and "AUTO: ON" or "AUTO KICK"
		end
		syncPresentation()
		hudRefs.tutorial.Visible = not flight
		hudRefs.tutorial.Text = Presentation.kickHint(info.canThrow, info.training ~= nil)
		if not info.training then
			balls.setPractice(nil)
		else
			balls.setPractice(d.stone, d.world)
		end
		balls.setStone(d.stone, d.world)
		eggPreview.refresh()
		panels.refresh()
		followers.refresh(Snapshot.equipped(), Snapshot.pets())
		notice(info.notice)
	end)

	effect.OnClientEvent:Connect(function(kind: string)
		if kind == "Hatch" then
			effects.playSound("rbxasset://sounds/volume_slider.ogg", 0.25, 1.4)
		end
	end)

	adminUI = require(clientRoot.AdminPanel).mount({
		closePanel = closePanel,
		activate = function()
			closePanel(true)
			currentPanel = "Admin"
			syncPresentation()
		end,
	})

	local appliedSoundVolume = -1
	local appliedMusicVolume = -1
	local welcomeShown = false
	local entryCharacter: Model? = nil
	local entryArena: Instance? = nil
	local wasInside = true

	local followersHidden = false
	local gameplayFrame = RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		upgradeNotices.frame(dt)
		notifications.frame(dt)
		-- Welcome Back opens only when an hour-long break left Skill to claim.
		if
			not welcomeShown
			and latest
			and latest.welcome
			and player:GetAttribute("MapIntroActive") == false
			and not currentPanel
			and not flight
		then
			welcomeShown = true
			if not latest.welcome.claimed and (latest.welcome.skill or 0) > 0 then
				panels.open("Offline")
			end
		end
		-- The safe area is only known after the first layout pass, so the
		-- board is rebuilt whenever the granted rectangle changes. A zero
		-- measurement means the probe is not laid out yet, it is ignored.
		local granted = probe.AbsoluteSize
		if granted.X > 0 and granted.Y > 0 and granted ~= measured then
			measured = granted
			applyLayout()
		end
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local ballShopFocused = world.frame()
		local worldIndex = player:GetAttribute("SkippingWorld")
		local preview = player:GetAttribute("DevPreviewWorld")
		local arena = WorldRefs.world(preview or worldIndex or 1)
		local visualsEnabled = not latest or latest.data.settings.effects ~= false
		local kickZoneFloor = if arena and arena.Name == "World1" then WorldRefs.kickZoneFloor(arena) else nil
		kickZoneAura.frame(kickZoneFloor, root and root.Position, visualsEnabled, now)
		local zone = WorldRefs.portalZone(arena)
		local closeToPortal = root and zone and (root.Position - zone.Position).Magnitude < 70
		portalOutline(if closeToPortal then zone else nil, visualsEnabled)
		local inside = root and zone and WorldRefs.insidePortal(zone, root.Position)
		if
			not inside
			or not player.Character
			or player.Character:GetAttribute("SpawnReady") ~= true
			or preview ~= nil
			or player:GetAttribute("AdminFlight") == true
			or player:GetAttribute("MapIntroActive") == true
		then
			visitedPortal = nil
			if currentPanel == "Worlds" then
				closePanel()
			end
		elseif visitedPortal ~= zone and latest and not currentPanel and not flight then
			visitedPortal = zone
			panels.open("Worlds")
		end
		eggPreview.frame()
		-- The hit estimate shares the top-center space with nearby purchase details.
		hudRefs.powerText.Visible = flight == nil and not ballShopFocused and eggPreview.egg() == nil
		local grip = BallHolder.grip(player.Character)
		local placed = kickScene.frame(dt)
		if placed then
			balls.held():PivotTo(placed)
		elseif grip and latest and not flight then
			balls.held():PivotTo(grip)
		end
		balls.showHeld(grip ~= nil and latest ~= nil and not flight and not latest.training)
		-- Avoid animating the entire lobby formation while the camera is downfield.
		local away = flight and root and (workspace.CurrentCamera.CFrame.Position - root.Position).Magnitude > 95
		if not away or not followersHidden then
			followers.update(if away then nil else root, now)
		end
		followersHidden = away == true
		local laneBall: Vector3? = nil
		local practice = balls.practice()
		if practice and latest and latest.training and root then
			local lane = world.lane(latest.data.world, latest.training)
			local started = player.Character:GetAttribute("TrainingStarted") or latest.trainingStarted
			if lane and started then
				local elapsed = math.max(0, workspace:GetServerTimeNow() - started)
				local phase = elapsed % Config.TrainingCycle
				local seed = player.Character:GetAttribute("TrainingSeed")
					or latest.trainingSeed
					or math.floor(started * 1000) % 2147483647
				trainingShot =
					TrainingShot.update(trainingShot, lane, root.Position, seed, elapsed, started, latest.data.world)
				local shot = trainingShot.shot
				if shot then
					local position = TrainingMotion.position(shot.start, shot.finish, phase, latest.training)
					if phase >= Config.KickContact and phase < Config.KickContact + TrainingMotion.FlightTime then
						laneBall = position
					end
					local boosted = trainingBoost.frame(trainingShot, elapsed, position)
					goalEffects.training(
						lane,
						shot.start,
						shot.finish,
						elapsed,
						latest.training,
						started,
						shot.seed,
						boosted,
						latest.data.world
					)
					local distance = (position - shot.start).Magnitude
					local facing = shot.finish - shot.start
					practice:PivotTo(CFrame.lookAt(position, position + facing) * CFrame.Angles(distance / 0.8, 0, 0))
					trainingTrail.update(
						latest.data.trail,
						position,
						phase < 1.15,
						latest.data.settings.effects ~= false
					)
				end
				if not shot then
					trainingBoost.clear()
					trainingTrail.clear()
				end
				balls.showPractice(shot ~= nil and phase < 1.15)
			else
				trainingBoost.clear()
				trainingTrail.clear()
			end
		else
			trainingShot = nil
			trainingBoost.clear()
			trainingTrail.clear()
			goalEffects.clearTraining()
		end
		laneAura.update(now, latest and latest.data, latest and latest.training, laneBall)
		if latest then
			-- Geometry is local and immediate; cooldown/readiness still comes from the server.
			local character = player.Character
			local characterRoot = character and character.PrimaryPart
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local available = preview == nil
				and player:GetAttribute("AdminFlight") ~= true
				and characterRoot ~= nil
				and characterRoot:IsA("BasePart")
				and humanoid ~= nil
				and humanoid.Health > 0
			local insideKickZone = available
				and arena ~= nil
				and characterRoot ~= nil
				and Config.inKickZone(arena, characterRoot.Position)
			latest.canThrow = latest.throwReady == true and insideKickZone
			local entryReady = available
				and arena ~= nil
				and character ~= nil
				and character:GetAttribute("SpawnReady") == true
				and player:GetAttribute("MapIntroActive") ~= true
			if not entryReady then
				entryCharacter, entryArena = nil, nil
			elseif character ~= entryCharacter or arena ~= entryArena then
				entryCharacter, entryArena = character, arena
				wasInside = insideKickZone
			elseif not insideKickZone then
				wasInside = false
			elseif humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
				if not wasInside then
					if characterRoot then
						kickZoneAura.enter(characterRoot.Position, now)
					end
					if not flight and not latest.auto then
						kickTiming.enter(true)
					end
				end
				wasInside = true
			end
			local timingActive = kickTiming.active()
			hudRefs.throwButton.Visible = latest.canThrow and not flight and not latest.training and not timingActive
			local throwShadow = HudLayout.findNode(hud, "ThrowShadow")
			if throwShadow and throwShadow:IsA("GuiObject") then
				throwShadow.Visible = hudRefs.throwButton.Visible
			end
			hudRefs.tutorial.Visible = not flight and not timingActive
			hudRefs.tutorial.Text = Presentation.kickHint(latest.canThrow, latest.training ~= nil)
			local soundVolume = latest.data.settings.sound / 100
			local musicVolume = latest.data.settings.music / 100
			if soundVolume ~= appliedSoundVolume or musicVolume ~= appliedMusicVolume then
				appliedSoundVolume = soundVolume
				appliedMusicVolume = musicVolume
				effects.applyVolumes(soundVolume, musicVolume)
			end
		end
		levelUp.frame(dt)
		tutorial.frame(now)
	end)

	player.CharacterAdded:Connect(function()
		kickTiming.cancel()
		trainingBoost.clear()
		if flight then
			local previous = flight
			local saved = previous.saved
			if saved and saved.cancel then
				saved.cancel()
			else
				FlightVisuals.releaseCamera(player, saved, saved and saved.fov or 70)
			end
			finishThrowPresentation(previous)
		end
	end)

	clientRoot.Destroying:Connect(function()
		gameplayFrame:Disconnect()
		if flight and flight.saved and flight.saved.cancel then
			flight.saved.cancel()
		end
		if modalPromptState ~= nil then
			ProximityPrompts.Enabled = modalPromptState
			modalPromptState = nil
		end
		upgradeNotices.destroy()
		tutorial.destroy()
		kickTiming.destroy()
		kickScene.destroy()
		viewportConnection:Disconnect()
		catalogConnection:Disconnect()
		input.destroy()
		levelUp.destroy()
		laneAura.destroy()
		goalEffects.destroy()
		trainingBoost.destroy()
		templateAdded:Disconnect()
		followers.destroy()
		followerFolder:Destroy()
		notifications.destroy()
		effects.destroy()
		balls.destroy()
		world.destroy()
		portalOutline(nil, false)
		kickZoneAura.destroy()
		if adminUI then
			adminUI.destroy()
		end
		collectorUI:destroy()
		panels.destroy()
		hudMotion.destroy()
		topbar.destroy()
		if blurTween then
			blurTween:Cancel()
		end
		if levelTween then
			levelTween:Cancel()
		end
		blur:Destroy()
	end)

	send("Snapshot")
	print("StoneSkipping HUD ready")
end
return Controller
