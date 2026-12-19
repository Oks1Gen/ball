--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local React = require(game.ReplicatedStorage.Packages.React)
local ReactRoblox = require(game.ReplicatedStorage.Packages.ReactRoblox)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local B = Config.Balance
local V = require(game.ReplicatedStorage.Shared.Core.PetVariants)
local Progress = require(game.ReplicatedStorage.Shared.Core.PetProgress)
local State = require(game.ReplicatedStorage.Shared.Core.PetWorkshopState)
local U = require(script.Parent.Parent.CollectorUI.Components)
local PetName = require(script.Parent.Parent.CollectorUI.PetName)
local T = require(script.Parent.Parent.CollectorUI.Theme)
local Roulette = require(script.Parent.PetWorkshopRoulette)
local WorkshopAudio = require(script.Parent.Parent.Modules.WorkshopAudio)
local Reveal = require(script.Parent.PetWorkshopReveal)
local MutationCard = require(script.Parent.MutationCard)
local e = React.createElement
local View = {}
local event = Instance.new("BindableEvent")
local rejected = Instance.new("BindableEvent")
local receipt: any = nil
local palette = {
	Normal = T.Slot,
	Golden = T.Gold,
	Diamond = T.Colors.Blue,
	Rainbow = T.Colors.Purple,
	Fail = T.Colors.Red,
	Wind = Color3.fromRGB(100, 255, 209),
	Frost = P.Ice,
	Flame = P.Orange,
	Storm = T.Colors.Purple,
	Cosmic = T.Gold,
}
local function skyScene()
	local c = Color3.fromRGB
	local pieces: any = {}
	local function pane(
		key: string,
		x: number,
		y: number,
		w: number,
		h: number,
		r: number,
		z: number,
		from: Color3,
		to: Color3,
		alpha: number?
	)
		pieces[key] = e("Frame", {
			AnchorPoint = Vector2.one * 0.5,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			ZIndex = z,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			BackgroundTransparency = alpha or 0,
		}, {
			Round = e("UICorner", { CornerRadius = UDim.new(0, r) }),
			Tint = e("UIGradient", { Rotation = 78, Color = ColorSequence.new(from, to) }),
		})
	end
	local white = Color3.new(1, 1, 1)
	for _, x in { 120, 768 } do
		pane("Arc" .. x, x, 120, 326, 326, 163, 1, c(104, 107, 223), c(220, 237, 255))
		pane("Opal" .. x, x, 120, 318, 318, 159, 2, white, c(183, 153, 249))
		pane("Gold" .. x, x, 120, 286, 286, 143, 3, c(255, 221, 127), c(236, 135, 49))
		pane("Sky" .. x, x, 120, 273, 273, 137, 4, c(30, 143, 255), c(142, 247, 254))
	end
	for i = 1, 28 do
		local d = 66 + ((i * 43) % 96)
		pane("Cloud" .. i, i * 37 - 70, 423 + 24 * math.sin(i * 1.9), d, d, d / 2, 5, white, c(159, 180, 255))
	end
	pane("Floor", 444, 495, 888, 100, 0, 6, c(179, 231, 255), c(111, 107, 231))
	for i = 1, 3 do
		pane("Reflection" .. i, 444, 454 + i * 17, 740 - i * 130, 3, 2, 7, white, white, 0.43)
	end
	for i = 1, 16 do
		local d = 16 + i * 13 % 60
		pane("Mist" .. i, 30 + i * 53, 528 + 16 * math.cos(i * 2), d, d, d / 2, 8, c(255, 249, 255), c(164, 179, 255))
	end
	for i, point in
		{
			{ 238, 77, 32 },
			{ 627, 136, 18 },
			{ 271, 365, 20 },
			{ 604, 400, 34 },
			{ 285, 33, 16 },
			{ 646, 49, 22 },
			{
				47,
				40,
				12,
			},
			{
				798,
				28,
				21,
			},
		}
	do
		local x, y, d = point[1], point[2], point[3]
		pane("Bubble" .. i, x, y, d, d, d / 2, 9, c(251, 241, 255), c(242, 136, 252), 0.26)
		pane("Lens" .. i, x, y, d - 4, d - 4, d / 2, 10, c(98, 169, 255), c(126, 242, 255), 0.17)
		pane("Spot" .. i, x - d * 0.19, y - d * 0.21, d * 0.25, d * 0.20, 6, 11, white, white)
	end
	pieces.Sky = e("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c(28, 127, 255)),
			ColorSequenceKeypoint.new(0.48, c(80, 202, 255)),
			ColorSequenceKeypoint.new(0.78, c(231, 251, 255)),
			ColorSequenceKeypoint.new(1, c(164, 144, 250)),
		}),
	})
	return e("Frame", {
		Name = "WorkshopSky",
		Position = UDim2.fromOffset(-12, -42),
		Size = UDim2.fromOffset(888, 540),
		BackgroundColor3 = white,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 0,
	}, pieces)
end

local function pearlCase()
	local c = Color3.fromRGB
	return e("Frame", {
		Name = "OpalCase",
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.fromOffset(224, 400),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, {
		Corner = e("UICorner", { CornerRadius = UDim.new(0, 23) }),
		Shadow = e("UIStroke", { Thickness = 3, Color = c(13, 25, 81) }),
		Opal = e("UIGradient", {
			Rotation = 37,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, c(134, 177, 255)),
				ColorSequenceKeypoint.new(0.11, c(252, 255, 255)),
				ColorSequenceKeypoint.new(0.25, c(137, 231, 255)),
				ColorSequenceKeypoint.new(0.37, c(255, 224, 255)),
				ColorSequenceKeypoint.new(0.52, c(178, 155, 255)),
				ColorSequenceKeypoint.new(0.7, c(255, 250, 199)),
				ColorSequenceKeypoint.new(0.87, c(164, 246, 255)),
				ColorSequenceKeypoint.new(1, c(148, 130, 245)),
			}),
		}),
		Bevel = e(
			"Frame",
			{ Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -5), BackgroundTransparency = 1 },
			{
				Corner = e("UICorner", { CornerRadius = UDim.new(0, 21) }),
				Edge = e("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.6, Transparency = 0.18 }),
			}
		),
	})
end

local function text(
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	size: number,
	color: Color3?,
	scaled: boolean?,
	pet: any?,
	static: boolean?
): any
	return e(if pet then PetName else U.Label, {
		Form = pet and V.form(pet),
		StaticEffects = static,
		Text = value,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		TextSize = size,
		Color = color,
		Wrap = true,
		Scaled = scaled ~= false,
		MinTextSize = 12,
	})
end
local function button(
	name: string,
	title: string,
	x: number,
	y: number,
	w: number,
	action: any,
	color: Color3,
	disabled: boolean?
): any
	return e(U.Button, {
		Name = name,
		Text = title,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, 44),
		TextSize = 19,
		Color = color,
		Disabled = disabled,
		OnActivated = action,
		Studs = false,
		NoShadow = true,
	})
end
local function portrait(
	pet: any,
	x: number,
	y: number,
	w: number,
	h: number,
	animated: boolean?,
	staticEffects: boolean?
): any
	local definition = pet and Config.pet(pet.id)
	return definition
			and e(if MutationCard.style(pet) then MutationCard.portrait else U.PetPortrait, {
				Def = definition,
				Pet = pet,
				Key = pet.uid .. ":" .. tostring(pet.craftRevision or 0),
				Position = UDim2.fromOffset(x, y),
				Size = UDim2.fromOffset(w, h),
				Animated = animated ~= false,
				ReducedMotion = staticEffects,
				StaticEffects = staticEffects,
				FitToView = true,
			})
		or text("?", x, y, w, h, 80)
end
function View.dismiss()
	receipt = nil
end
function View.reject()
	rejected:Fire()
end
function View.present(result: any)
	receipt = { result = result, at = os.clock() }
	event:Fire()
end
function View.mount(parent: Frame, context: any): () -> ()
	local host = Instance.new("Frame")
	host.Name = "PetWorkshop"
	host.Position = UDim2.fromOffset(18, 48)
	host.Size = UDim2.new(1, -36, 1, -64)
	host.BackgroundTransparency = 1
	host.Parent = parent
	local audio = WorkshopAudio.mount(parent)
	local root = ReactRoblox.createRoot(host)
	local alive = true
	local function App(p: any): any
		local mode, setMode = React.useState(if context.initialMode == "Mutation" then "Mutation" else "Fusion")
		local selected, setSelected = React.useState({} :: { string })
		local query, setQuery = React.useState("")
		local firstRow, setFirstRow = React.useState(0)
		local confirm, setConfirm = React.useState(false)
		local pending, setPending = React.useState(false)
		local shown, setShown = React.useState(nil :: any)
		local revealed, setRevealed = React.useState(nil :: any)
		local rewardMotion = React.useRef(nil :: ((number, number, boolean, boolean) -> ())?)
		local data = p.Snapshot.data
		local inventory = State.inventory(p.Snapshot)
		local pets, equipped = inventory.pets, inventory.equipped
		local primary: any = nil
		local lookup: any = {}
		for _, pet in pets do
			lookup[pet.uid] = pet
		end
		primary = lookup[selected[1]]
		local ids = {}
		for _, uid in selected do
			if lookup[uid] then
				table.insert(ids, uid)
			end
		end
		local reason = primary and State.reason(primary, equipped, mode)
		local restricted = not p.Snapshot.purchasePolicyReady or p.Snapshot.paidRandomRestricted
		React.useEffect(function(): (() -> ())?
			local function receive()
				if receipt then
					setShown(receipt)
					setPending(false)
					setConfirm(false)
					setSelected({})
				end
			end
			local connection = event.Event:Connect(receive)
			local rejection = rejected.Event:Connect(function()
				setPending(false)
				setConfirm(false)
			end)
			receive()
			return function()
				connection:Disconnect()
				rejection:Disconnect()
			end
		end, {})
		React.useEffect(function()
			setPending(false)
			setConfirm(false)
		end, { equipped })
		React.useEffect(function(): (() -> ())?
			if not pending then
				return nil
			end
			local active = true
			task.delay(7, function()
				if active then
					setPending(false)
				end
			end)
			return function()
				active = false
			end
		end, { pending })
		local children: any = {}
		if shown then
			local result = shown.result
			local spinning = revealed ~= shown
			local subject = result.pet or result.source
			local definition = subject and Config.pet(subject.id)
			local shade = if spinning then Color3.fromRGB(125, 170, 255) else palette[result.outcome]
			children.Sky = skyScene()
			children.Case = pearlCase()
			children.Left = e(U.Surface, {
				Name = "ResultPet",
				Position = UDim2.fromOffset(8, 30),
				Size = UDim2.fromOffset(208, 384),
				ZIndex = 2,
				Color = Color3.new(1, 1, 1),
				TopColor = Color3.fromRGB(39, 70, 161):Lerp(
					if result.outcome == "Cosmic" and not spinning then Color3.fromRGB(152, 72, 255) else shade,
					0.43
				),
				BottomColor = Color3.fromRGB(18, 20, 50),
				Studs = false,
				Radius = 16,
				BorderColor = Color3.fromRGB(20, 36, 95),
				Outline = 2,
				Children = {
					Pet = e("Frame", {
						Size = UDim2.fromOffset(354, 265),
						Position = UDim2.fromOffset(-8, 7),
						BackgroundTransparency = 1,
					}, {
						Scale = e("UIScale", { Scale = 224 / 354 }),
						Show = if definition
							then e(Reveal, {
								key = tostring(shown.at),
								Def = definition,
								Pet = subject,
								Reduced = data.settings.effects == false,
								Outcome = result.outcome,
								Color = palette[result.outcome],
								Revealed = not spinning,
								Bind = function(draw: ((number, number, boolean, boolean) -> ())?)
									rewardMotion.current = draw
								end,
							})
							else portrait(nil, 20, 18, 314, 242, false),
					}),
					Title = text(
						if spinning
							then (if result.kind == "Fusion" then "Crafting..." else "Spinning...")
							else result.outcome,
						8,
						194,
						192,
						48,
						32,
						if spinning then T.Text else palette[result.outcome]
					),
					Name = text(
						if spinning
							then "Revealing your pet..."
							elseif result.pet then V.name(result.pet)
							else "Selected pets consumed",
						8,
						239,
						192,
						34,
						16,
						nil,
						true
					),
					Boost = text(
						if not spinning and result.pet
							then "×" .. Config.formatBoost(Progress.boost(result.pet))
							else "",
						8,
						279,
						192,
						42,
						30,
						T.Colors.Green
					),
				},
			})
			children.Reel = e(Roulette, {
				key = tostring(shown.at),
				Audio = audio,
				Volume = data.settings.sound / 100,
				Result = result,
				Palette = palette,
				Reduced = data.settings.effects == false,
				Shake = data.settings.shake ~= false,
				DrawReward = function(age: number, impact: number, reduced: boolean, shake: boolean)
					local draw = rewardMotion.current
					if draw then
						draw(age, impact, reduced, shake)
					end
				end,
				Reveal = function()
					setRevealed(shown)
					local played = audio.reveal(result.kind, result.outcome, data.settings.sound / 100)
					context.feedback(result.outcome ~= "Fail", result.outcome, played)
				end,
			})
			children.Continue = button("ContinueCraft", "Continue", 17, 362, 190, function()
				View.dismiss()
				setShown(nil)
				setRevealed(nil)
			end, T.Colors.Green, spinning)
			return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, children)
		end
		children.Fusion = button("FusionTab", "Forms", 0, 0, 144, function()
			setMode("Fusion")
			setSelected({})
			setConfirm(false)
		end, if mode == "Fusion" then T.Gold else T.Slot)
		children.Mutations = button("MutationTab", "Mutations", 156, 0, 164, function()
			setMode("Mutation")
			setSelected({})
			setConfirm(false)
		end, if mode == "Mutation" then T.Colors.Purple else T.Slot)
		children.InventoryCount = text(#pets .. " pets · " .. #equipped .. " equipped", 0, 426, 504, 28, 16, T.Muted)
		children.Shards = text(tostring(data.petMaterial or 0) .. " Shards", 552, 0, 286, 40, 24, T.Gold)
		children.Search = e("TextBox", {
			Name = "SearchPets",
			Text = query,
			PlaceholderText = "Search pets...",
			Font = Enum.Font.GothamBold,
			TextSize = 17,
			TextColor3 = T.Text,
			BackgroundColor3 = T.Recess,
			Position = UDim2.fromOffset(0, 56),
			Size = UDim2.fromOffset(300, 38),
			ClearTextOnFocus = false,
			[React.Change.Text] = function(box: any)
				setQuery(box.Text)
			end,
		}, { Corner = e("UICorner", { CornerRadius = UDim.new(0, 8) }) })
		children.Auto = button("AutoFill", "Auto-fill 5", 312, 52, 192, function()
			if not primary or reason then
				return
			end
			local fill = { primary.uid }
			for _, pet in pets do
				if #fill >= B.FusionCount then
					break
				end
				if
					pet.uid ~= primary.uid
					and not pet.mutation
					and not pet.locked
					and V.same(primary, pet)
					and not table.find(equipped, pet.uid)
				then
					table.insert(fill, pet.uid)
				end
			end
			setSelected(fill)
			setConfirm(false)
		end, T.Colors.Green, mode ~= "Fusion" or not primary or reason ~= nil)
		local cards: any = {}
		local count = 0
		for _, pet in pets do
			if not string.find(string.lower(V.name(pet)), string.lower(query), 1, true) then
				continue
			end
			count += 1
			local index = count
			local style = MutationCard.style(pet)
			local status = State.reason(pet, equipped, mode)
			local form = V.form(pet)
			local row = math.floor((index - 1) / 4)
			local inView = row >= firstRow - 1 and row <= firstRow + 3
			local variant = if form == "Normal"
				then pet.mutation or ""
				elseif pet.mutation then form .. " " .. pet.mutation
				else form
			cards[pet.uid] = e(U.Tile, {
				Name = "Select_" .. pet.uid,
				Position = UDim2.fromOffset(6 + (index - 1) % 4 * 124, 6 + math.floor((index - 1) / 4) * 136),
				Size = UDim2.fromOffset(112, 124),
				Color = if style then style.base else palette[form],
				BorderColor = style and style.accent,
				Quiet = true,
				Studs = false,
				Selected = table.find(ids, pet.uid) ~= nil,
				SelectionColor = T.Colors.Green,
				OnActivated = function()
					setConfirm(false)
					if mode == "Mutation" then
						setSelected({ pet.uid })
						return
					end
					local nextIds = table.clone(ids)
					local slot = table.find(nextIds, pet.uid)
					if slot then
						table.remove(nextIds, slot)
					elseif not primary or not V.same(primary, pet) or reason or State.reason(pet, equipped, mode) then
						nextIds = { pet.uid }
					elseif #nextIds < B.FusionCount then
						table.insert(nextIds, pet.uid)
					end
					setSelected(nextIds)
				end,
				Children = {
					Sky = MutationCard.backdrop(pet),
					Pet = if inView then portrait(pet, 6, 2, 100, 80, false, data.settings.effects == false) else nil,
					Name = text(pet.name, 2, if style and status then 72 else 78, 108, 22, 13),
					Status = style and status and text(status, 2, 106, 108, 16, 12),
					Variant = if style
						then MutationCard.badge(
							style,
							variant,
							status ~= nil,
							form,
							not inView or data.settings.effects == false
						)
						else text(status or variant, 2, 100, 108, 20, 12),
				},
			})
		end
		if count == 0 then
			cards.Empty = text(State.empty(#pets), 16, 50, 460, 120, 22)
		end
		children.Grid = e(U.Scroll, {
			Name = "CraftPetGrid",
			OnCanvasPosition = function(y: number)
				setFirstRow(math.floor(y / 136))
			end,
			Position = UDim2.fromOffset(0, 108),
			Size = UDim2.fromOffset(504, 310),
			Height = math.ceil(count / 4) * 136 + 12,
			Children = cards,
		})
		local odds: any = {}
		local oddsText = ""
		if mode == "Fusion" then
			odds = V.odds(if primary then V.form(primary) else "Normal", #ids)
		else
			local total = 0
			for _, m in B.Mutations do
				total += m.weight
			end
			for _, m in B.Mutations do
				table.insert(odds, { id = m.id, chance = m.weight / total })
			end
		end
		for _, o in odds do
			if o.chance > 0 then
				oddsText ..= o.id .. " " .. Config.formatBoost(o.chance * 100) .. "%" .. (if mode == "Mutation"
					then " · ×" .. Config.formatBoost(V.mutation(o.id).multiplier)
					else "") .. "\n"
			end
		end
		local fusion = mode == "Fusion"
		local showFusionWarning = fusion and not reason and not restricted
		local right: any = {
			Pet = portrait(primary, 86, 0, 156, if fusion then 83 else 115, true, data.settings.effects == false),
			Name = text(
				if primary then V.name(primary) else "Select a pet",
				8,
				if fusion then 78 else 110,
				310,
				32,
				20,
				nil,
				nil,
				primary,
				data.settings.effects == false
			),
			Slots = text(
				if fusion
					then tostring(#ids)
						.. " / "
						.. B.FusionCount
						.. " selected  ·  "
						.. (#ids / B.FusionCount * 100)
						.. "% success"
					else "Current: " .. (if primary then primary.mutation or "None" else "None"),
				8,
				if fusion then 110 else 148,
				310,
				if fusion then 32 else 28,
				18,
				T.Gold
			),
			Odds = text(
				if primary or mode == "Mutation" then oddsText else "Choose matching pets to see all odds",
				8,
				if fusion then 188 else 218,
				310,
				76,
				15
			),
			Risk = if showFusionWarning
				then e(U.Label, {
					Name = "FusionWarning",
					Text = "Lose selected pets\neven on failure.",
					Position = UDim2.fromOffset(8, 264),
					Size = UDim2.fromOffset(310, 65),
					TextSize = 32,
					Color = T.Gold,
					Wrap = true,
					Small = true,
				})
				else text(
					if reason == "Equipped"
						then "This pet is equipped. Unequip it here before crafting."
						elseif reason == "Max form" then "Rainbow is the highest form. You can still spin a mutation."
						elseif reason == "Paid pet" then "Paid pets are protected and cannot be crafted or mutated."
						elseif reason == "Locked" then "Unlock this pet in My Pets before crafting."
						elseif restricted then "Random crafting unavailable for this account"
						else "Every spin replaces the old mutation, even if worse. Form stays unchanged.",
					8,
					if fusion then 280 else 298,
					310,
					if fusion then 80 else 54,
					15,
					T.Gold
				),
			MutationNote = if showFusionWarning
				then e(U.Label, {
					Name = "FusionMutationNote",
					Text = "On success, keep the\nprimary mutation.",
					Position = UDim2.fromOffset(8, 329),
					Size = UDim2.fromOffset(310, 41),
					TextSize = 20,
					Color = T.Muted,
					Wrap = true,
					Small = true,
				})
				else nil,
			Action = button(
				"CraftAction",
				if pending
					then "Waiting..."
					elseif reason == "Equipped" then "Unequip to craft"
					elseif reason then reason
					elseif confirm then "Confirm"
					elseif fusion then "Craft!"
					else "Spin · " .. B.MutationCost .. " Shards",
				12,
				if fusion then 372 else 362,
				300,
				function()
					if not primary then
						return
					end
					if reason == "Equipped" then
						setPending(true)
						context.send("Pet", primary.uid)
						return
					end
					if reason then
						return
					end
					if not confirm then
						setConfirm(true)
						return
					end
					setPending(true)
					if fusion then
						context.send("FusePets", primary.craftRevision or 0, ids)
					else
						context.send("MutatePet", primary.uid, primary.craftRevision or 0)
					end
				end,
				if confirm then T.Colors.Red else T.Colors.Green,
				not primary
					or pending
					or (reason ~= nil and reason ~= "Equipped")
					or (restricted and reason ~= "Equipped")
					or (mode == "Mutation" and (data.petMaterial or 0) < B.MutationCost)
			),
		}
		if fusion then
			for slot = 1, B.FusionCount do
				right["Slot" .. slot] = button(
					"MaterialSlot" .. slot,
					if ids[slot] then tostring(slot) else "+",
					14 + (slot - 1) * 61,
					143,
					52,
					function()
						local nextIds = table.clone(ids)
						table.remove(nextIds, slot)
						setSelected(nextIds)
						setConfirm(false)
					end,
					if ids[slot] then T.Gold else T.Slot,
					ids[slot] == nil
				)
			end
		end
		children.Detail = e(U.Surface, {
			Name = "CraftDetails",
			Position = UDim2.fromOffset(522, 52),
			Size = UDim2.fromOffset(326, 418),
			Color = T.Recess,
			Quiet = true,
			Children = right,
		})
		return e("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, children)
	end
	host.Destroying:Once(function()
		alive = false
		root:unmount()
	end)
	return function()
		local snapshot = context.snapshot()
		if alive and snapshot then
			root:render(e(App, { Snapshot = snapshot }))
		end
	end
end
return View
