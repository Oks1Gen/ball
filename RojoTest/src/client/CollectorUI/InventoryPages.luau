--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local React = require(game.ReplicatedStorage.Packages.React)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local BallCardArt = require(script.Parent.Parent.Modules.BallCardArt)
local BallVisuals = require(game.ReplicatedStorage.Shared.BallVisuals)
local Spacing = require(game.ReplicatedStorage.Shared.UiSpacing)
local U = require(script.Parent.Components)
local PetName = require(script.Parent.PetName)
local T = require(script.Parent.Theme)
local Art = require(script.Parent.Art)
local PetCardArt = require(script.Parent.Parent.Modules.PetCardArt)
local MutationCard = require(script.Parent.Parent.Controllers.MutationCard)
local Variants = require(game.ReplicatedStorage.Shared.Core.PetVariants)
local PaidRewards = require(game.ReplicatedStorage.Shared.Core.PaidRewards)
local Controls = require(script.Parent.PetControls)
local PetDetailPlane = require(script.Parent.PetDetailPlane)
local e = React.createElement
local Pages = {}
local Progress = require(game.ReplicatedStorage.Shared.Core.PetProgress)
local PetIndex = require(script.Parent.PetIndex)
local CYAN = P.Ice
local GREEN = P.Lime

local function label(text: string, x: number, y: number, w: number, h: number, size: number, color: Color3?): any
	return e(U.Label, {
		Text = text,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		TextSize = size,
		Color = color,
		Scaled = true,
		MinTextSize = 12,
	})
end
local function detailLabel(text: string, x: number, y: number, w: number, h: number, size: number, color: Color3?): any
	return e(U.Label, {
		Text = text,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Scaled = true,
		TextSize = size,
		MaxTextSize = size * 2,
		Color = color,
		ZIndex = 18,
	})
end
local function Synergy(p: any)
	local glow = React.useRef(nil :: UIStroke?)
	React.useEffect(function()
		local stroke = glow.current
		if not stroke or not p.Id or p.Reduced then
			return
		end
		local tween = game:GetService("TweenService"):Create(
			stroke,
			TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Transparency = 0.68 }
		)
		tween:Play()
		return function()
			tween:Cancel()
			stroke.Transparency = 0
		end
	end, { p.Id or "", p.Reduced == true })
	local tint = if p.Id
		then Color3.fromRGB(table.unpack(Progress.Synergies[p.Id].rgb))
		else Color3.fromRGB(142, 170, 215)
	return e("Frame", {
		Name = "TeamSynergy",
		Position = UDim2.fromOffset(184, 6),
		Size = UDim2.fromOffset(p.W - 196, 38),
		BackgroundColor3 = T.Outline:Lerp(tint, 0.19),
	}, {
		Round = U.corner(13),
		Glow = e("UIStroke", { ref = glow, Color = tint, Thickness = p.Id and 3 or 1 }),
		Text = label(
			if p.Id
				then p.Id .. "  3/3   •   " .. Progress.Synergies[p.Id].label
				else "Match 3 mutations for a team bonus",
			6,
			1,
			p.W - 208,
			36,
			19,
			tint
		),
	})
end
local function button(
	name: string,
	text: string,
	x: number,
	y: number,
	w: number,
	h: number,
	action: any,
	color: Color3,
	disabled: boolean?
): any
	return e(U.Button, {
		Name = name,
		Text = text,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		TextSize = math.min(22, math.max(14, math.floor(w * 0.2))),
		OnActivated = action,
		Color = color,
		Disabled = disabled,
		Studs = false,
		NoShadow = true,
	})
end
local function frame(name: string, children: any, w: number, h: number): any
	return e("Frame", { Name = name, Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, ZIndex = 20 }, children)
end
local function recess(name: string, x: number, y: number, w: number, h: number, children: any): any
	return e(U.Slot, {
		Name = name,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Color = T.Recess,
		Radius = 16,
		Outline = 3,
		NoShadow = true,
		Children = children,
	})
end
local function power(value: number, w: number, y: number, size: number, additive: boolean?): any
	return frame("Power", {
		Icon = e(
			U.Icon,
			{ Kind = "Skill", Position = UDim2.fromOffset(4, y), Size = UDim2.fromOffset(size + 6, size + 6) }
		),
		Value = label(
			(if additive then "+" else "×") .. Config.formatBoost(value),
			size + 6,
			y,
			w - size - 10,
			size + 6,
			size,
			GREEN
		),
	}, w, y + size + 6)
end
local function checkMark(w: number): any
	return e(
		U.Icon,
		{ Kind = "Check", Position = UDim2.fromOffset(w - 32, -2), Size = UDim2.fromOffset(34, 34), ZIndex = 36 }
	)
end
local function OceanBallView(p: any): any
	local ref = React.useRef(nil :: Frame?)
	React.useLayoutEffect(function()
		local container = assert(ref.current, "Ball portrait must be mounted")
		local portrait = BallVisuals.preview(container, p.Id, 2)
		portrait.Size, portrait.Position = UDim2.fromScale(1, 1), UDim2.new()
		portrait.Name = "BallPortrait"
		return function()
			portrait:Destroy()
		end
	end, { p.Id })
	return e("Frame", {
		ref = ref,
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		ZIndex = 15,
	})
end

local function BallView(p: any): any
	local ref: any = React.useRef(nil)
	React.useEffect(function()
		if ref.current then
			Art.bind(ref.current)
		end
	end, { p.Id })
	return e("ImageLabel", {
		ref = ref,
		Name = "BallPortrait",
		Image = BallCardArt.image(p.Id),
		ScaleType = Enum.ScaleType.Fit,
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = 15,
	})
end

function Pages.Balls(p: any): any
	local w, h = p.Width, p.Height
	local preview = if p.Data.world == 2 then OceanBallView else BallView
	local balls = Config.stonesForWorld(p.Data.world)
	local selected = Config.find(balls, p.BallId or p.Data.stone) or balls[1]
	local detailW = p.Phone and 132 or 180
	local gridX = detailW + 16
	local gridW = w - gridX
	local header = p.Phone and 26 or 34
	local panelH = h - header
	local cols = p.Phone and (gridW >= 300 and 3 or 2) or 4
	local cardW, gap = Spacing.row(gridW - 32, cols, 96)
	local cardH = cardW
	local cards: any = {}
	local owned = 0
	for i, item in balls do
		local has = p.Data.stones[item.id] == true
		if has then
			owned += 1
		end
		cards[item.id] = e(U.Tile, {
			Name = "BallCard" .. item.id,
			Position = UDim2.fromOffset(
				16 + (i - 1) % cols * (cardW + gap),
				16 + math.floor((i - 1) / cols) * (cardH + gap)
			),
			Size = UDim2.fromOffset(cardW, cardH),
			Color = has and P.Steel or P.Slot,
			BorderColor = P.Paving,
			SelectionColor = CYAN,
			Selected = selected.id == item.id,
			Quiet = true,
			Studs = false,
			OnActivated = function()
				p.SelectBall(item.id)
			end,
			Children = {
				Preview = e(
					preview,
					{ Id = item.id, Position = UDim2.fromOffset(5, 2), Size = UDim2.fromOffset(cardW - 10, cardH - 24) }
				),
				Power = power(item.trainingBonus, cardW, cardH - 29, p.Phone and 17 or 22, true),
				Check = p.Data.stone == item.id and checkMark(cardW) or nil,
				Lock = not has and e(
					U.Icon,
					{ Kind = "Lock", Position = UDim2.fromOffset(cardW - 26, 2), Size = UDim2.fromOffset(24, 24) }
				) or nil,
			},
		})
	end
	local equipped = p.Data.stone == selected.id
	local has = p.Data.stones[selected.id] == true
	local afford = p.Data.wins >= selected.cost
	local unlocked = Config.Balance.shopUnlocked(p.Data, selected.requiredDistance)
	local buyText = if unlocked then "Buy" else Config.format(selected.requiredDistance) .. " m kick"
	local tutorialContinue = p.Data.tutorialStage == 2 and selected.id ~= "Pebble" and equipped
	local detail: any = {
		Name = label(
			BallVisuals.displayName(selected.id, p.Data.world),
			6,
			6,
			detailW - 12,
			p.Phone and 30 or 46,
			p.Phone and 19 or 26
		),
		Portrait = e(preview, {
			Id = selected.id,
			Position = UDim2.fromOffset(8, p.Phone and 35 or 58),
			Size = UDim2.fromOffset(detailW - 16, math.max(32, panelH - (p.Phone and 135 or 175))),
		}),
		Power = power(selected.trainingBonus, detailW, panelH - 98, p.Phone and 21 or 29, true),
		Owned = label(
			has and (equipped and "Equipped" or "Owned") or Config.format(selected.cost) .. " Wins",
			4,
			panelH - 64,
			detailW - 8,
			22,
			16,
			has and CYAN or T.Gold
		),
		Equip = button(
			"EquipBall",
			tutorialContinue and "Continue" or equipped and "Equipped" or has and "Equip" or buyText,
			8,
			panelH - 40,
			detailW - 16,
			38,
			function()
				p.Request("Stone", selected.id)
			end,
			T.Colors.Green,
			p.Busy or (equipped and not tutorialContinue) or (not has and (not afford or not unlocked))
		),
	}
	-- All actions retain a 44 px touch target.
	if p.Phone then
		detail.Equip = button(
			"EquipBall",
			tutorialContinue and "Continue" or equipped and "Equipped" or has and "Equip" or buyText,
			4,
			panelH - 44,
			detailW - 8,
			44,
			function()
				p.Request("Stone", selected.id)
			end,
			T.Colors.Green,
			p.Busy or (equipped and not tutorialContinue) or (not has and (not afford or not unlocked))
		)
	end
	return frame("BallsInventory", {
		Count = label(
			tostring(owned) .. " / " .. #Config.Stones .. " Balls",
			gridX,
			0,
			gridW,
			header - 4,
			p.Phone and 18 or 24
		),
		Details = e(U.Surface, {
			Name = "BallDetails",
			Position = UDim2.fromOffset(0, header),
			Size = UDim2.fromOffset(detailW, panelH),
			Color = P.Trench,
			BorderColor = CYAN,
			Outline = 3,
			Quiet = true,
			NoShadow = true,
			Children = detail,
		}),
		Grid = recess("BallGridPanel", gridX, header, gridW, panelH, {
			Scroll = e(U.Scroll, {
				Name = "BallGrid",
				Size = UDim2.fromScale(1, 1),
				Height = 32 + math.ceil(#Config.Stones / cols) * (cardH + gap) - gap,
				BarColor = CYAN,
				Children = cards,
			}),
		}),
	}, w, h)
end

local function PetCardImage(p: any): any
	local image = if p.Pet and ((p.Pet.form and p.Pet.form ~= "Normal") or p.Pet.mutation)
		then nil
		else PetCardArt.outlinedImage(p.Id)
	local ref: any = React.useRef(nil)
	React.useEffect(function()
		if ref.current then
			Art.bind(ref.current)
		end
	end, { p.Id, image })
	local modelProps = table.clone(p)
	if p.Pet then
		modelProps.Def = table.clone(p.Def)
		modelProps.Def.name = Variants.name(p.Pet)
	end
	modelProps.Position = UDim2.fromOffset(0, p.PortraitOnly and 0 or 14)
	modelProps.Size = p.PortraitOnly and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 1, p.MultilineName and -50 or -30)
	return e("Frame", {
		Name = "PetIllustration",
		BackgroundTransparency = 1,
		Position = p.Position,
		Size = p.Size,
		ZIndex = 15,
	}, {
		Image = image and e("ImageLabel", {
			ref = ref,
			Name = "PetCardArt",
			Image = image,
			BackgroundTransparency = 1,
			Position = modelProps.Position,
			Size = modelProps.Size,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 15,
			Active = false,
		}) or e(if p.Pet and MutationCard.style(p.Pet) then MutationCard.portrait else U.PetView, modelProps),
		Rarity = not p.PortraitOnly and e(U.Label, {
			Text = p.Def.rarity,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 14),
			TextSize = p.MultilineName and 16 or 14,
			Scaled = true,
			MinTextSize = 9,
			Color = T.Text,
			ZIndex = 16,
		}),
		Name = not p.PortraitOnly and e(PetName, {
			Form = p.Pet and Variants.form(p.Pet),
			StaticEffects = p.StaticEffects,
			Text = if p.Pet then Variants.name(p.Pet) else p.Def.name,
			Position = UDim2.new(0, 0, 1, p.MultilineName and -36 or -16),
			Size = UDim2.new(1, 0, 0, p.MultilineName and 36 or 16),
			TextSize = p.MultilineName and 18 or 14,
			Wrap = p.MultilineName,
			Scaled = true,
			MinTextSize = p.MultilineName and 12 or 8,
			ZIndex = 16,
		}),
	})
end

function Pages.Pets(p: any): any
	local confirm, setConfirm = React.useState(false)
	local firstRow, setFirstRow = React.useState(0)
	local byName, setByName = React.useState(false)
	local indexing, setIndexing = React.useState(false)
	if indexing then
		local props = table.clone(p)
		props.Close = function()
			setIndexing(false)
			setFirstRow(0)
		end
		return e(PetIndex, props)
	end
	local openIndex = button("OpenPetIndex", "Pet Index", 10, 5, 157, 40, function()
		setConfirm(false)
		setIndexing(true)
	end, T.Colors.Blue)
	local pets: any = table.clone(p.Inventory.pets)
	local equipped = p.Inventory.equipped
	table.sort(pets, function(a: any, b: any): boolean
		local ae, be = table.find(equipped, a.uid) ~= nil, table.find(equipped, b.uid) ~= nil
		if ae ~= be then
			return ae
		end
		if byName and a.name ~= b.name then
			return a.name < b.name
		end
		if Progress.boost(a) ~= Progress.boost(b) then
			return Progress.boost(a) > Progress.boost(b)
		end
		return a.uid < b.uid
	end)
	local pet: any = pets[1]
	for _, item in pets do
		if item.uid == p.SelectedPet then
			pet = item
			break
		end
	end
	local w, h = p.Width, p.Height
	local header = p.ImmersivePets and 56 or p.Phone and 26 or 34
	if not pet then
		return frame("PetsInventory", {
			Empty = recess("EmptyPetInventory", 0, header, w, h - header, {
				Icon = e(U.Icon, {
					Kind = "Pets",
					Position = UDim2.fromOffset(20, 20),
					Size = UDim2.fromOffset(p.Phone and 100 or 160, p.Phone and 100 or 160),
				}),
				Title = label(
					"Your first pet awaits!",
					p.Phone and 124 or 200,
					24,
					w - (p.Phone and 144 or 220),
					44,
					p.Phone and 22 or 32
				),
				Hint = label(
					"Hatch an egg for a Skill boost",
					p.Phone and 124 or 200,
					74,
					w - (p.Phone and 144 or 220),
					38,
					p.Phone and 17 or 22,
					T.Muted
				),
				Find = button(
					"FindEggs",
					"Find Eggs",
					p.Phone and 124 or 200,
					p.Phone and 124 or 156,
					math.min(240, w - (p.Phone and 144 or 220)),
					44,
					function()
						p.Open("Eggs")
					end,
					T.Colors.Green
				),
			}),
			Index = openIndex,
			Count = label("0 / 60 Pets", 175, 0, w - 180, header - 4, 20),
		}, w, h)
	end
	local detailW = p.ImmersivePets and 300 or p.Phone and 132 or 184
	local gridX = p.ImmersivePets and 0 or detailW + 16
	local gridW = p.ImmersivePets and w or w - detailW - 16
	local gridH = h - header - (p.ImmersivePets and 100 or 70)
	local detailH = p.ImmersivePets and h + 88 or h - header
	local cols = p.Phone and (gridW >= 300 and 3 or 2) or 4
	local cardW, gap = Spacing.row(gridW - 32, cols, 92)
	local paddingY = p.Phone and 8 or 16
	local cardH = if p.Phone
		then math.min(cardW + 28, math.max(72, gridH - paddingY * 2))
		else cardW + (p.ImmersivePets and 68 or 28)
	local artworkSize = math.min(cardW - 6, cardH - 30)
	local visibleRows = math.ceil(gridH / (cardH + gap))
	local cards: any = {}
	for i, item in pets do
		local isEquipped = table.find(equipped, item.uid) ~= nil
		local row = math.floor((i - 1) / cols)
		local color = T.Rarity[item.rarity] or T.Slot
		local style = MutationCard.style(item)
		local def = Config.pet(item.id)
		cards[item.uid] = e(U.Tile, {
			Name = "Pet_" .. item.uid,
			Position = UDim2.fromOffset(16 + (i - 1) % cols * (cardW + gap), paddingY + row * (cardH + gap)),
			Size = UDim2.fromOffset(cardW, cardH),
			Color = if style then style.base else color:Lerp(T.Outline, p.ImmersivePets and 0.08 or 0.2),
			BorderColor = if style then style.accent else color:Lerp(Color3.new(1, 1, 1), 0.5),
			SelectionColor = if style then T.Text else CYAN,
			Selected = item.uid == pet.uid,
			Quiet = true,
			Studs = false,
			OnActivated = function()
				if p.Feedback then
					p.Feedback()
				end
				p.SelectPet(item.uid)
				setConfirm(false)
			end,
			Children = {
				Sky = MutationCard.backdrop(item),
				Preview = def and row >= firstRow - 1 and row <= firstRow + visibleRows and e(PetCardImage, {
					StaticEffects = p.Reduced or p.Visible == false,
					Id = item.id,
					Pet = item,
					Def = def,
					Key = item.uid,
					FitToView = true,
					ReducedMotion = true,
					MultilineName = p.ImmersivePets,
					Position = UDim2.fromOffset((cardW - artworkSize) / 2, 3),
					Size = UDim2.fromOffset(artworkSize, p.ImmersivePets and cardH - 30 or artworkSize),
				}) or nil,
				Power = power(Progress.boost(item), cardW, cardH - 29, p.ImmersivePets and 25 or p.Phone and 17 or 22),
				Level = e("TextLabel", {
					Name = "PetLevel",
					ZIndex = 22,
					BackgroundColor3 = T.Outline,
					BackgroundTransparency = 0.13,
					Position = UDim2.fromOffset(5, 23),
					Size = UDim2.fromOffset(46, 21),
					Font = Enum.Font.GothamBlack,
					TextSize = 13,
					TextColor3 = if item.locked then T.Gold else T.Text,
					Text = "Lv " .. Progress.level(item),
				}, { Round = U.corner(7) }),
				Lock = item.locked and e("Frame", {
					ZIndex = 23,
					Position = UDim2.fromOffset(10, 54),
					Size = UDim2.fromOffset(18, 14),
					BackgroundColor3 = T.Gold,
				}, {
					Round = U.corner(3),
					Edge = e("UIStroke", { Color = T.Outline, Thickness = 2 }),
					Loop = e("Frame", {
						ZIndex = 22,
						Position = UDim2.fromOffset(4, -7),
						Size = UDim2.fromOffset(10, 10),
						BackgroundTransparency = 1,
					}, { Round = U.corner(5), Line = e("UIStroke", { Color = T.Gold, Thickness = 3 }) }),
					Key = e("Frame", {
						ZIndex = 24,
						Position = UDim2.fromOffset(7, 4),
						Size = UDim2.fromOffset(4, 6),
						BackgroundColor3 = T.Outline,
					}, { Round = U.corner(2) }),
				}) or nil,
				Check = isEquipped and checkMark(cardW) or nil,
			},
		})
	end
	local isEquipped = table.find(equipped, pet.uid) ~= nil
	local before, after, removed, nextBonus = Progress.compare(p.Inventory, pet.uid)
	local full = removed ~= nil
	local function equip()
		if removed then
			p.Request("ReplacePet", pet.uid, removed)
		else
			p.Request("Pet", pet.uid)
		end
	end
	-- Both imported models and raster portraits carry their own name/rarity.
	local illustrated = true
	local previewY = if illustrated then 4 else p.Phone and 28 or 48
	local details: any = {
		Sky = not p.ImmersivePets and MutationCard.backdrop(pet),

		Name = not illustrated and label(pet.name, 6, 4, detailW - 12, p.Phone and 24 or 40, p.Phone and 18 or 26)
			or nil,
		Preview = e(PetCardImage, {
			StaticEffects = p.Reduced or p.Visible == false,
			Id = pet.id,
			Pet = pet,
			Def = Config.pet(pet.id),
			Key = pet.uid,
			Position = UDim2.fromOffset(5, previewY),
			Size = UDim2.fromOffset(
				detailW - 10,
				math.max(
					28,
					detailH - previewY - (if illustrated then (p.Phone and 80 or 100) else (p.Phone and 100 or 128))
				)
			),
			FitToView = true,
			ReducedMotion = p.Reduced,
			Animated = true,
		}),
		Rarity = not illustrated and label(
			pet.rarity,
			4,
			detailH - (p.Phone and 98 or 124),
			detailW - 8,
			p.Phone and 22 or 26,
			p.Phone and 17 or 22,
			T.Rarity[pet.rarity]
		) or nil,
		Power = power(Progress.boost(pet), detailW, detailH - (p.Phone and 75 or 92), p.Phone and 21 or 29),
		Equip = button(
			"EquipSelected",
			isEquipped and "Unequip" or full and "Replace" or "Equip",
			8,
			detailH - 46,
			detailW - 16,
			44,
			equip,
			isEquipped and T.Colors.Red or T.Colors.Green,
			p.Busy
		),
	}
	local footerW, footerGap = Spacing.row(gridW - 16, 4, 44)
	local result: any = {
		Count = label(tostring(#pets) .. " / 60", 0, 0, detailW, header - 4, p.Phone and 18 or 25),
		Equipped = label(
			"Team " .. #equipped .. "/3 • " .. (p.Data.petMaterial or 0) .. " Shards",
			gridX,
			0,
			gridW,
			header - 4,
			p.Phone and 18 or 27
		),
		Details = e(U.Surface, {
			Name = "PetDetails",
			Position = UDim2.fromOffset(0, header),
			Size = UDim2.fromOffset(detailW, detailH),
			Color = P.Trench,
			BorderColor = CYAN,
			Outline = 3,
			Quiet = true,
			NoShadow = true,
			Children = details,
		}),
		Grid = recess("PetGridPanel", gridX, header, gridW, gridH, {
			Scroll = e(U.Scroll, {
				Name = "PetGrid",
				Size = UDim2.fromScale(1, 1),
				Height = paddingY * 2 + math.ceil(#pets / cols) * (cardH + gap) - gap,
				BarColor = CYAN,
				OnCanvasPosition = function(y: number)
					setFirstRow(math.floor(y / (cardH + gap)))
				end,
				Children = cards,
			}),
		}),
		Delete = button(
			"RecycleSelected",
			"Recycle",
			gridX + 8,
			h - 44,
			footerW,
			44,
			function()
				setConfirm(true)
			end,
			T.Colors.Red,
			p.Busy
				or pet.locked
				or isEquipped
				or not Config.Balance.Crafting.Yield[pet.rarity]
				or PaidRewards.isPaid(pet.id)
		),
		Best = button("EquipBest", "Best", gridX + 8 + footerW + footerGap, h - 44, footerW, 44, function()
			p.Request("EquipBest")
		end, T.Colors.Green, p.Busy),
		CraftHint = label(Variants.name(pet), gridX, h - 68, gridW, 20, 14, T.Gold),
		Upgrade = button(
			"OpenPetWorkshop",
			"Craft",
			gridX + 8 + 3 * (footerW + footerGap),
			h - 44,
			footerW,
			44,
			function()
				p.Request("PetCraft")
			end,
			T.Colors.Blue,
			p.Busy
		),
		Sort = button(
			"SortPets",
			byName and "Name" or "Power",
			gridX + 8 + 2 * (footerW + footerGap),
			h - 44,
			footerW,
			44,
			function()
				setByName(not byName)
			end,
			T.Gold
		),
	}
	if p.ImmersivePets then
		local rarityColor = T.Rarity[pet.rarity] or T.Slot
		local style = MutationCard.style(pet)
		local common = pet.rarity == "Common"
		local detailBorder = if common then T.Outline else rarityColor:Lerp(Color3.new(1, 1, 1), 0.4)
		local available = w - 24
		local bestW, utilityW, countW =
			math.floor(available * 0.32), math.floor(available * 0.32), math.floor(available * 0.26)
		local groupGap = (available - bestW - utilityW - countW) / 2
		local footerY = h - 78
		local utilityX = 12 + bestW + groupGap
		local countX = utilityX + utilityW + groupGap
		local actionW, actionGap = Spacing.row(utilityW - 20, 3, 50)
		local _, bonus = Progress.team(p.Inventory)
		result.Index = openIndex
		result.Bonus = e(Synergy, { W = w, Id = bonus, Reduced = p.Reduced })
		local level = Progress.level(pet)
		local xp = (pet.xp or 0) - Progress.threshold(level)
		local goal = Progress.threshold(level + 1) - Progress.threshold(level)
		local maxed = level == Progress.MaxLevel
		local delta = (after / before - 1) * 100
		local hint = if removed then "Out: " .. Progress.find(p.Inventory, removed).name else "Team Skill"
		if bonus ~= nextBonus then
			hint ..= if nextBonus then "  •  +" .. nextBonus else "  •  Lose " .. tostring(bonus)
		end
		result.Count = nil
		result.Equipped = nil
		result.Delete = nil
		result.Sort = nil
		result.Upgrade = nil
		result.CraftHint = nil
		result.Best = e(Controls.Button, {
			Name = "EquipBest",
			Text = "Equip Best",
			Position = UDim2.fromOffset(12, footerY),
			Size = UDim2.fromOffset(bestW, 70),
			TextSize = 38,
			Color = P.Lime,
			TopColor = P.Citron,
			BottomColor = P.Leaf,
			Disabled = p.Busy,
			OnActivated = function()
				p.Request("EquipBest")
			end,
		})
		result.Utility = e(Controls.Plate, {
			Name = "PetUtilityBar",
			Position = UDim2.fromOffset(utilityX, footerY),
			Size = UDim2.fromOffset(utilityW, 70),
			Children = {
				Recycle = e(Controls.Action, {
					Name = "RecycleSelected",
					Text = "Recycle",
					Icon = "Recycle",
					Position = UDim2.fromOffset(10, 7),
					Size = UDim2.fromOffset(actionW, 50),
					Disabled = p.Busy
						or pet.locked
						or isEquipped
						or not Config.Balance.Crafting.Yield[pet.rarity]
						or PaidRewards.isPaid(pet.id),
					OnActivated = function()
						setConfirm(true)
					end,
				}),
				Sort = e(Controls.Action, {
					Name = "SortPets",
					Text = byName and "Name" or "Power",
					Icon = "Skill",
					Position = UDim2.fromOffset(10 + actionW + actionGap, 7),
					Size = UDim2.fromOffset(actionW, 50),
					OnActivated = function()
						setByName(not byName)
					end,
				}),
				Craft = e(Controls.Action, {
					Name = "OpenPetWorkshop",
					Text = "Craft",
					Icon = "PetCraft",
					Position = UDim2.fromOffset(10 + 2 * (actionW + actionGap), 7),
					Size = UDim2.fromOffset(actionW, 50),
					Disabled = p.Busy,
					OnActivated = function()
						p.Request("PetCraft")
					end,
				}),
			},
		})
		result.Capacity = e(Controls.Plate, {
			Name = "PetCapacity",
			Position = UDim2.fromOffset(countX, footerY + 11),
			Size = UDim2.fromOffset(countW, 48),
			Children = {
				Paw = e(
					U.Icon,
					{ Kind = "PetTeam", Position = UDim2.fromScale(0.02, 0.12), Size = UDim2.fromScale(0.21, 0.76) }
				),
				Team = e(U.Label, {
					Name = "TeamCount",
					Text = #equipped .. "/3",
					Position = UDim2.fromScale(0.23, 0),
					Size = UDim2.fromScale(0.23, 1),
					TextSize = 20,
					Scaled = true,
				}),
				Box = e(
					U.Icon,
					{ Kind = "PetStorage", Position = UDim2.fromScale(0.49, 0.12), Size = UDim2.fromScale(0.21, 0.76) }
				),
				Count = e(U.Label, {
					Name = "StorageCount",
					Text = #pets .. "/60",
					Position = UDim2.fromScale(0.70, 0),
					Size = UDim2.fromScale(0.28, 1),
					TextSize = 19,
					Scaled = true,
				}),
			},
		})
		result.Details = e(PetDetailPlane, {
			Color = if style then style.base else rarityColor,
			BorderColor = if style then style.accent else detailBorder,
			GlowColor = if style then style.sky elseif common then T.Outline:Lerp(T.Text, 0.12) else rarityColor,
			X = w + 45,
			Y = -70,
			Width = detailW,
			Height = detailH,
			AnchorWidth = 250,
			AnchorHeight = 506,
			Visible = p.Visible,
			Interactive = not confirm,
			Reduced = p.Reduced,
			Children = {
				Sky = MutationCard.backdrop(pet, true),
				Name = e(PetName, {
					Name = "SelectedPetName",
					Form = Variants.form(pet),
					StaticEffects = p.Reduced or p.Visible == false,
					Text = Variants.name(pet),
					Position = UDim2.fromOffset(14, 14),
					Size = UDim2.fromOffset(detailW - 28, 44),
					TextSize = 38,
					MaxTextSize = 76,
					Scaled = true,
					MinTextSize = 16,
					Wrap = true,
				}),
				Rarity = e(U.Surface, {
					Name = "RarityPill",
					Position = UDim2.fromOffset(72, 65),
					Size = UDim2.fromOffset(detailW - 144, 32),
					Quiet = true,
					Color = rarityColor:Lerp(T.Outline, 0.65),
					BorderColor = detailBorder,
					Outline = 2,
					Radius = 16,
					NoShadow = true,
					Children = {
						Text = e(U.Label, {
							Text = pet.rarity,
							TextSize = 21,
							Color = if common then T.Text else detailBorder,
						}),
					},
				}),
				Preview = e(PetCardImage, {
					StaticEffects = p.Reduced or p.Visible == false,
					Id = pet.id,
					Pet = pet,
					Def = Config.pet(pet.id),
					Key = pet.uid,
					PortraitOnly = true,
					FitToView = true,
					ReducedMotion = true,
					Position = UDim2.fromOffset(10, 102),
					Size = UDim2.fromOffset(detailW - 20, detailH - 371),
				}),
				Level = detailLabel(
					"Lv " .. level .. "   " .. (if maxed then "MAX" else xp .. "/" .. goal .. " XP"),
					18,
					detailH - 268,
					168,
					26,
					18,
					T.Text
				),
				Stars = level >= 10 and detailLabel(
					string.rep("★", math.floor(level / 10)),
					30,
					102,
					detailW - 60,
					26,
					19,
					T.Gold
				) or nil,
				Bar = e("Frame", {
					ZIndex = 15,
					Position = UDim2.fromOffset(23, detailH - 238),
					Size = UDim2.fromOffset(158, 11),
					BackgroundColor3 = T.Outline,
				}, {
					Round = U.corner(6),
					Fill = e(
						"Frame",
						{ Size = UDim2.fromScale(if maxed then 1 else xp / goal, 1), BackgroundColor3 = GREEN },
						{ Round = U.corner(6) }
					),
				}),
				Lock = button("PetLock", pet.locked and "Unlock" or "Lock", 193, detailH - 266, 85, 40, function()
					p.Request("PetLock", pet.uid, not pet.locked)
				end, pet.locked and T.Gold or T.Colors.Blue, p.Busy),
				Compare = detailLabel(
					string.format("×%.2f → ×%.2f (%+.1f%%)", before, after, delta),
					12,
					detailH - 163,
					detailW - 24,
					28,
					21,
					if delta < 0 then P.Red elseif delta > 0 then GREEN else T.Text
				),
				Hint = detailLabel(hint, 15, detailH - 136, detailW - 30, 25, 17, T.Text),
				Power = e("Frame", {
					Name = "SelectedPower",
					ZIndex = 15,
					Position = UDim2.fromOffset(38, detailH - 219),
					Size = UDim2.fromOffset(detailW - 76, 52),
					BackgroundTransparency = 1,
				}, {
					Icon = e(U.Icon, { Kind = "Skill", Size = UDim2.fromOffset(48, 52) }),
					Value = e(U.Label, {
						Text = "×" .. Config.formatBoost(Progress.boost(pet)),
						Position = UDim2.fromOffset(59, 0),
						Size = UDim2.new(1, -59, 1, 0),
						TextSize = 52,
						MaxTextSize = 104,
						Scaled = true,
						Color = GREEN,
					}),
				}),
				Equip = e(Controls.Button, {
					Name = "EquipSelected",
					Text = isEquipped and "Unequip" or full and "Replace" or "Equip",
					Position = UDim2.fromOffset(22, detailH - 91),
					Size = UDim2.fromOffset(detailW - 44, 58),
					Color = isEquipped and P.Red or T.Colors.Green,
					TextSize = 42,
					Disabled = p.Busy,
					OnActivated = equip,
				}),
			},
		})
	end
	if confirm then
		result.Confirm = e("TextButton", {
			Name = "DeleteConfirmation",
			Text = "",
			AutoButtonColor = false,
			BackgroundTransparency = 0.15,
			BackgroundColor3 = T.Outline,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 70,
		}, {
			Box = e(U.Surface, {
				Size = UDim2.fromOffset(math.min(w - 16, 400), 180),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Color = T.Body,
				ZIndex = 75,
				Children = {
					Title = e(U.Label, {
						Text = "Recycle "
							.. pet.name
							.. " for "
							.. (Config.Balance.Crafting.Yield[pet.rarity] or 0)
							.. " Shards permanently?",
						Position = UDim2.fromOffset(12, 8),
						Size = UDim2.new(1, -24, 0, 82),
						TextSize = 23,
						Wrap = true,
						ZIndex = 90,
					}),
					Keep = e(U.Button, {
						Name = "KeepPet",
						Text = "Keep",
						Position = UDim2.new(0, 16, 1, -62),
						Size = UDim2.new(0.5, -32, 0, 44),
						ZIndex = 90,
						OnActivated = function()
							setConfirm(false)
						end,
					}),
					Delete = e(U.Button, {
						Name = "ConfirmDeletePet",
						Text = "Recycle",
						Position = UDim2.new(0.5, 16, 1, -62),
						Size = UDim2.new(0.5, -32, 0, 44),
						Color = T.Colors.Red,
						ZIndex = 90,
						OnActivated = function()
							p.Request("RecyclePet", pet.uid)
							setConfirm(false)
						end,
					}),
				},
			}),
		})
	end
	return frame("PetsInventory", result, w, h)
end
return Pages
