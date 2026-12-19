--!strict
-- Proximity-only egg catalogue. Uses the same surfaces and button motion as Pets.
local React = require(game.ReplicatedStorage.Packages.React)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Offers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local OceanCatalog = require(game.ReplicatedStorage.Shared.OceanEggCatalog)
local Marketplace = require(script.Parent.Parent.Modules.MarketplaceCatalog)
local PetPreload = require(script.Parent.Parent.Modules.PetPreload)
local HatchSet = require(script.Parent.HatchSet)
local HatchThemes = require(script.Parent.HatchThemes)
local PetTile = require(script.Parent.EggPetCard)
local U = require(script.Parent.Components)
local T = require(script.Parent.Theme)
local Run = game:GetService("RunService")
local e = React.createElement
local Panel = {}
local CARD, GAP, PAD, TOP, COLUMNS = 128, 12, 16, 76, 3
local WIDTH = COLUMNS * CARD + (COLUMNS - 1) * GAP + PAD * 2
local LEFT, ACTION_W, ACTION_H = 24, 176, 88
local ACTION_X = LEFT + WIDTH + 24
local KEY_SIZE = 136
Panel.Center = Vector2.new(ACTION_X + ACTION_W + 28 + KEY_SIZE / 2, 254)
Panel.Canvas = Vector2.new(Panel.Center.X + KEY_SIZE / 2 + 30, 2 * Panel.Center.Y)

local function pool(id: string, world: number, restricted: boolean?): { any }
	if id == "AdminEgg" then
		return Config.PremiumEggPets
	end
	local bundle = Offers.Eggs[id]
	if bundle then
		local pets = {}
		for _, petId in bundle.pets do
			table.insert(pets, Config.PremiumPets[petId])
		end
		return pets
	end
	local items = Config.eggPets(id, world)
	return if restricted then { items[1] } else items
end

local function label(props: { [string]: any }, thickness: number?)
	props.BackgroundTransparency = 1
	props.Font = Enum.Font.GothamBlack
	props.TextColor3 = props.TextColor3 or T.Text
	props.TextStrokeTransparency = 1
	return e("TextLabel", props, {
		Stroke = e("UIStroke", {
			Color = T.Outline,
			Thickness = thickness or 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		}),
	})
end

local function Price(p)
	return e("Frame", {
		Name = "Price",
		BackgroundTransparency = 1,
		Position = p.Position,
		Size = p.Size,
		ZIndex = 30,
	}, {
		Layout = e("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 5),
		}),
		Icon = e(U.Icon, { Kind = p.Currency, Size = UDim2.fromOffset(30, 30), ZIndex = 31 }),
		Amount = label({
			Name = "Amount",
			LayoutOrder = 2,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromScale(0, 1),
			Text = p.Text,
			TextSize = p.TextSize or 25,
			ZIndex = 31,
		}),
	})
end

local function HatchButton(p)
	return e(U.Button, {
		Name = p.Name,
		Color = p.Color,
		Position = p.Position,
		Size = UDim2.fromOffset(ACTION_W, ACTION_H),
		Disabled = p.Disabled,
		Radius = T.PanelRadius,
		Studs = true,
		ZIndex = 20,
		OnActivated = p.OnActivated,
		Children = {
			Caption = label({
				Name = "Caption",
				Text = p.Text,
				Position = UDim2.fromOffset(0, 10),
				Size = UDim2.new(1, 0, 0, 36),
				TextSize = 29,
				ZIndex = 30,
			}, 2.5),
			Price = e(Price, {
				Currency = p.Currency,
				Text = p.Price,
				Position = UDim2.fromOffset(0, 49),
				Size = UDim2.new(1, 0, 0, 32),
			}),
			Key = p.Key and label({
				Name = "Letter",
				Text = p.Key,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 1, -3),
				Size = UDim2.fromOffset(44, 35),
				TextSize = 29,
				ZIndex = 35,
			}, 3),
		},
	})
end

local function CenterButton(p)
	return e(U.Button, {
		Name = "EggPreviewCenter",
		Color = T.Text,
		BottomColor = T.Text:Lerp(T.Slot, 0.16),
		Position = UDim2.fromOffset(Panel.Center.X, Panel.Center.Y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(KEY_SIZE, KEY_SIZE),
		Radius = KEY_SIZE / 2,
		Outline = 4,
		Studs = false,
		Disabled = p.Disabled,
		OnActivated = p.OnActivated,
		Children = {
			Caption = label({
				Name = "BuyEgg",
				Text = "Buy Egg!",
				Position = UDim2.new(0.5, 0, 0, -43),
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.fromOffset(180, 36),
				TextSize = 28,
				ZIndex = 30,
			}, 3),
			Key = label({
				Name = "CenterKey",
				Text = p.Key or "Hatch",
				Size = UDim2.fromScale(1, 1),
				TextSize = if p.Key then 85 else 28,
				TextColor3 = T.Outline,
				ZIndex = 30,
			}, 0),
		},
	})
end

function Panel.View(p: any): any
	local id = p.Egg
	local bundle = Offers.Eggs[id]
	local paid = id == "AdminEgg" or bundle ~= nil
	local items = pool(id, p.World, p.PaidRandomRestricted)
	React.useEffect(function()
		if paid then
			for _, item in items do
				PetPreload.reward(item.visual or item.id)
			end
		else
			PetPreload.egg(p.World, id)
			local theme = HatchThemes.get(p.World, id)
			if theme then
				task.defer(HatchSet.warm, theme)
			end
		end
	end, { p.World, id })
	local rows = math.ceil(#items / COLUMNS)
	local height = TOP + rows * CARD + (rows - 1) * GAP + PAD
	local ocean = OceanCatalog.find(id, p.World)
	local egg = if not paid then Config.find(Config.eggsForWorld(p.World), id) else nil
	local title = p.Title or (bundle and bundle.name) or (ocean and ocean.name) or (egg and egg.name) or "Premium Egg"
	local currency = if paid then "Robux" else "Wins"
	local cost = if egg then Config.eggCost(egg, p.World) else 0
	local distance = if egg then Config.eggRequiredDistance(egg.id) else 0
	local unlocked = distance == 0 or (p.Data and Config.Balance.shopUnlocked(p.Data, distance))
	local price = if paid then Marketplace.label(id) else Config.format(cost)
	-- Studio can inspect the configured base while sales are off. Checkout
	-- always uses the player's current Marketplace quote, never this label.
	local caption = if paid
			and Run:IsStudio()
			and price == "Off Sale"
		then "Base " .. tostring(Config.Products[id].price)
		else price
	local keyboard, gamepad = p.Input == "Keyboard", p.Input == "Gamepad"
	local singleKey = if keyboard then "E" elseif gamepad then "Y" else nil
	local singleDisabled = if paid
		then not Marketplace.available(id) and price ~= "Retry"
		else not p.PurchasePolicyReady or not unlocked or p.Pets + 1 > 60
	local function hatchOne()
		if paid then
			p.BuyEgg(id)
		else
			p.Hatch(id, 1)
		end
	end
	local total, known = 0, 0
	for _, item in items do
		total += item.weight or 1
		if p.Discovered[item.id] then
			known += 1
		end
	end
	local tiles: { [string]: any } = {}
	for i, item in items do
		local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
		local countInRow = math.min(COLUMNS, #items - row * COLUMNS)
		local rowInset = (COLUMNS - countInRow) * (CARD + GAP) / 2
		tiles[item.id] = e(PetTile, {
			Item = item,
			Side = CARD,
			Chance = if paid
				then "100%"
				else string.format("%g%%", math.floor((item.weight or 1) / total * 10000 + 0.5) / 100),
			Position = UDim2.fromOffset(PAD + rowInset + column * (CARD + GAP), TOP + row * (CARD + GAP)),
			Reduced = p.Reduced,
		})
	end
	return e("Frame", {
		Name = "EggPreviewContent",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	}, {
		Plate = e(U.Surface, {
			Name = "EggPreviewPlate",
			Color = T.Body,
			Transparency = 0.3,
			Radius = T.PanelRadius,
			Outline = T.WindowStroke,
			Studs = false,
			Quiet = true,
			NoShadow = true,
			Position = UDim2.fromOffset(LEFT, Panel.Center.Y - height / 2),
			Size = UDim2.fromOffset(WIDTH, height),
			Children = {
				Title = label({
					Name = "Title",
					Text = title,
					Position = UDim2.fromOffset(0, -39),
					Size = UDim2.fromOffset(WIDTH, 64),
					TextSize = 43,
					TextColor3 = p.TitleColor or T.Text,
					ZIndex = 40,
				}, 3.5),
				Price = e(U.Surface, {
					Name = "EggPrice",
					Color = T.Colors.Green,
					Position = UDim2.fromOffset(PAD, 25),
					Size = UDim2.fromOffset(176, 36),
					NoShadow = true,
					Studs = false,
					Children = {
						Value = e(Price, { Currency = currency, Text = caption, Size = UDim2.fromScale(1, 1) }),
					},
				}),
				Progress = label({
					Name = "Discovered",
					Text = if bundle
						then "All " .. #items .. " included"
						elseif paid then "Both pets included"
						else string.format("%d / %d Found", known, #items),
					Position = UDim2.fromOffset(WIDTH - PAD - 190, 25),
					Size = UDim2.fromOffset(190, 36),
					TextSize = 24,
					ZIndex = 20,
				}),
				Tiles = e("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 10 }, tiles),
			},
		}),
		Center = e(CenterButton, { Key = singleKey, Disabled = singleDisabled, OnActivated = hatchOne }),
		Hatch = e(HatchButton, {
			Name = "EggPreviewHatch",
			Text = if paid
				then "Buy Egg"
				elseif not unlocked then Config.format(distance) .. " m kick"
				elseif p.PaidRandomRestricted then "Get Pet"
				else "Hatch 1",
			Key = singleKey,
			Currency = currency,
			Price = price,
			Color = T.Colors.Green,
			Position = UDim2.fromOffset(ACTION_X, Panel.Center.Y - ACTION_H / 2),
			Disabled = singleDisabled,
			OnActivated = hatchOne,
		}),
		Multi = not paid and e(HatchButton, {
			Name = "EggPreviewHatch3",
			Text = if p.PaidRandomRestricted then "Get 3 Pets" else "Hatch 3",
			Key = if keyboard then "R" elseif gamepad then "X" else nil,
			Currency = currency,
			Price = Config.format(cost * 3),
			Color = T.Colors.Gold,
			Position = UDim2.fromOffset(Panel.Center.X - ACTION_W / 2, Panel.Center.Y + KEY_SIZE / 2 + 23),
			Disabled = not p.PurchasePolicyReady or not unlocked or p.Pets + 3 > 60,
			OnActivated = function()
				p.Hatch(id, 3)
			end,
		}),
	})
end

return Panel
