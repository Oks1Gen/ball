--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local Ocean = require(game.ReplicatedStorage.Shared.OceanEggCatalog)
local Orbital = require(game.ReplicatedStorage.Shared.OrbitalEggCatalog)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Progress = require(game.ReplicatedStorage.Shared.Core.PetProgress)
local U = require(script.Parent.Components)
local T = require(script.Parent.Theme)
local e = React.createElement
local rgb = Color3.fromRGB
local cyan = rgb(90, 233, 255)
local muted = rgb(145, 163, 205)
local ink = rgb(25, 27, 56)
local worlds = { "Football City", "Ocean Depths", "Orbital Station" }
local tags = { "Golden", "Diamond", "Rainbow", "Wind", "Frost", "Flame", "Storm", "Cosmic" }
local tints = {
	T.Gold,
	cyan,
	rgb(255, 131, 223),
	rgb(106, 255, 162),
	rgb(175, 235, 255),
	rgb(255, 147, 76),
	rgb(197, 156, 255),
	rgb(253, 145, 244),
}
local function label(s: string, x: number, y: number, w: number, h: number, size: number, color: Color3?): any
	return e(U.Label, {
		Text = s,
		TextSize = size,
		Scaled = true,
		MinTextSize = 10,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		Color = color or T.Text,
	})
end
local function button(
	name: string,
	s: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	click: () -> (),
	disabled: boolean?
): any
	return e(U.Button, {
		Name = name,
		Text = s,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		TextSize = 18,
		Color = color,
		OnActivated = click,
		Disabled = disabled,
		Studs = false,
		NoShadow = true,
	})
end
return function(p: any)
	local world, setWorld = React.useState(math.clamp(p.Data.world or 1, 1, 3))
	local slot, setSlot = React.useState(1)
	local selected, setSelected = React.useState(1)
	local w, h = p.Width, p.Height
	local seen = p.Data.discoveredPets or {}
	local got, total = Progress.count(Config, seen)
	local eggs = Config.eggsForWorld(world)
	local egg = eggs[slot] or eggs[1]
	local list = Config.eggPets(egg.id, world)
	local pet = list[selected] or list[1]
	local seenVariants = (p.Inventory.variants or {})[pet.id] or {}
	local ui: any = {
		Back = button("IndexBack", "‹  My Pets", 8, 5, 120, 40, T.Colors.Blue, p.Close),
		Title = label("Pet Index", 140, 3, w - 288, 42, 30, cyan),
		Score = label(got .. " / " .. total, w - 143, 5, 135, 40, 25, T.Gold),
		Bar = e("Frame", {
			BackgroundColor3 = ink,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(10, 49),
			Size = UDim2.fromOffset(w - 20, 7),
		}, {
			Round = U.corner(6),
			Fill = e("Frame", {
				Size = UDim2.fromScale(got / math.max(1, total), 1),
				BackgroundColor3 = cyan,
				BorderSizePixel = 0,
			}, { U.corner(6) }),
		}),
	}
	for i, name in worlds do
		local width = (w - 36) / 3
		ui["World" .. i] = button(
			"IndexWorld" .. i,
			name,
			8 + (i - 1) * (width + 10),
			64,
			width,
			32,
			if world == i then T.Colors.Green else T.Colors.Blue,
			function()
				setWorld(i)
				setSlot(1)
				setSelected(1)
			end
		)
	end
	for i, item in eggs do
		local entry = if world == 3 then Orbital.find(item.id) else Ocean.find(item.id, world)
		local width = (w - 16 + 7) / #eggs - 7
		ui["Egg" .. i] = button(
			"IndexEgg" .. i,
			(if entry then entry.name else item.name):gsub(" Egg$", ""),
			8 + (i - 1) * (width + 7),
			105,
			width,
			30,
			if i == slot then T.Gold else rgb(83, 101, 156),
			function()
				setSlot(i)
				setSelected(1)
			end
		)
	end
	local cardH = h - 300
	local cw = (w - 16 + 9) / #list - 9
	for i, def in list do
		local known = seen[def.id] == true
		local shade = T.Rarity[def.rarity] or T.Slot
		ui["Pet" .. i] = e(U.Tile, {
			Name = "IndexPet_" .. def.id,
			Position = UDim2.fromOffset(8 + (i - 1) * (cw + 9), 145),
			Size = UDim2.fromOffset(cw, cardH),
			Selected = i == selected,
			SelectionColor = cyan,
			Color = if known then shade:Lerp(ink, 0.3) else rgb(59, 64, 100),
			Quiet = true,
			Studs = false,
			OnActivated = function()
				setSelected(i)
			end,
			Children = {
				Rarity = label(def.rarity, 3, 3, cw - 6, 21, 15, if known then T.Text else muted),
				Pet = e(U.PetView, {
					Def = def,
					FitToView = true,
					ImageColor3 = if known then Color3.new(1, 1, 1) else Color3.new(0, 0, 0),
					Animated = i == selected and known,
					ReducedMotion = p.Reduced,
					Position = UDim2.fromOffset(4, 21),
					Size = UDim2.fromOffset(cw - 8, cardH - 47),
				}),
				Name = label(if known then def.name else "???", 3, cardH - 28, cw - 6, 27, 16, nil),
			},
		})
	end
	ui.Ledger = label(
		(if seen[pet.id] then pet.name else "Undiscovered") .. "  •  Forms & mutations",
		5,
		h - 151,
		w - 10,
		29,
		20,
		cyan
	)
	for i, tag in tags do
		local width = (w - 16 + 6) / 8 - 6
		ui[tag] = e("Frame", {
			Name = "Mark" .. tag,
			Size = UDim2.fromOffset(width, 27),
			Position = UDim2.fromOffset(8 + (i - 1) * (width + 6), h - 122),
			BackgroundColor3 = if seenVariants[tag] then tints[i]:Lerp(ink, 0.35) else ink,
		}, {
			Round = U.corner(9),
			Text = label(
				(if seenVariants[tag] then "✓ " else "") .. tag,
				1,
				2,
				width - 2,
				23,
				15,
				if seenVariants[tag] then T.Text else muted
			),
		})
	end
	ui.Rewards = label("Collection rewards  •  Shards", 4, h - 94, w - 8, 25, 18, T.Gold)
	for i, key in { "25", "50", "75", "100" } do
		local width = (w - 16 + 10) / 4 - 10
		local claimed = (p.Data.indexClaims or {})[key]
		local ready = not claimed and got * 100 >= total * assert(tonumber(key))
		ui["Reward" .. key] = button(
			"ClaimIndex" .. key,
			key
				.. "%  "
				.. (
					if claimed
						then "✓ Claimed"
						elseif ready then "Claim +" .. Progress.Rewards[key]
						else "+" .. Progress.Rewards[key]
				),
			8 + (i - 1) * (width + 10),
			h - 66,
			width,
			35,
			if ready then T.Colors.Green elseif claimed then T.Colors.Blue else rgb(88, 102, 148),
			function()
				p.Request("ClaimPetIndex", key)
			end,
			not ready or p.Busy
		)
	end
	ui.Note =
		label("Each egg species counts once across worlds. Premium pets are optional.", 4, h - 28, w - 8, 26, 15, muted)
	return e("Frame", { Name = "PetIndex", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20 }, ui)
end
