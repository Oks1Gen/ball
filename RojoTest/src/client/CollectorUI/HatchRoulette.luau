--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- Black silhouettes of the egg's pets replace each other, slow down and stop on
-- the granted pet, which then fills with colour. The labels follow the fill.
local React = require(game.ReplicatedStorage.Packages.React)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local PaidRewards = require(game.ReplicatedStorage.Shared.Core.PaidRewards)
local Offers = require(game.ReplicatedStorage.Shared.Core.PremiumOffers)
local PetCardArt = require(script.Parent.Parent.Modules.PetCardArt)
local PremiumEffects = require(script.Parent.Parent.Modules.PremiumPetEffects)
local Sequence = require(game.ReplicatedStorage.Shared.Core.HatchSequence)
local U = require(script.Parent.Components)
local T = require(script.Parent.Theme)
local Egg = require(script.Parent.HatchEgg)
local Reactions = require(script.Parent.HatchReactions)
local Media = require(script.Parent.HatchMedia)
local e = React.createElement

local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)
local INK = P.Ink
local NEW = P.Gold
local GLOW = "rbxasset://textures/particles/smoke_main.dds"
local STAR = "rbxasset://textures/particles/sparkles_main.dds"
local BUBBLE = "rbxassetid://14425843511"

-- `fresh` and `owned` come from the server (PetNews); a pet without them shows
-- no badge.
type Pet = {
	uid: string,
	id: string,
	name: string,
	rarity: string,
	boost: number,
	eggId: string?,
	sourceWorld: number?,
	fresh: boolean?,
	owned: number?,
}
type Props = {
	Hover: any?,
	Side: number?,
	At: ((number) -> any) -> any,
	Track: Egg.Track,
	Pool: { any },
	Final: number,
	Pet: Pet,
	Tier: number,
	-- The pedestal top under the egg, the egg size and the room for the labels.
	Foot: Vector2,
	Size: number,
	Width: number,
	Height: number,
	Single: boolean,
	Reduced: boolean,
	HasAtlas: boolean,
}

local Roulette = {}

-- Seconds since the reveal filled the pet with colour, or nil before it.
function Roulette.revealed(track: Egg.Track, t: number): number?
	local fill = Egg.fill(track)
	return if fill and t >= fill then t - fill else nil
end

function Roulette.View(p: Props)
	local at, track = p.At, p.Track
	local width = p.Width
	-- The pet stands on the pedestal where the egg stood.
	local artSize = p.Size * 0.74
	local artHeight = p.Size * 0.76
	local centerX = p.Foot.X
	-- The pet view keeps a margin around the model, so its box reaches below
	-- the pedestal top.
	local centerY = p.Foot.Y - artHeight * 0.37
	local nameHeight = if p.Single then 34 else 27
	local lineHeight = if p.Single then 23 else 20
	local blockHeight = nameHeight + lineHeight * 2
	local below = p.Foot.Y + math.min(30, p.Size * 0.08)
	local blockTop = if below + blockHeight + 7 < p.Height - 78
		then below
		else math.max(15, p.Foot.Y - artHeight * 0.87 - blockHeight - 6)
	local premium = PremiumEffects[p.Pet.id]
	local color = if premium then premium.color else Egg.TierColors[p.Tier]
	local sampled = -math.huge
	local frame: Sequence.Frame? = nil
	local frameAge, revealAge = math.huge, nil :: number?
	local advance, rollAge, flight, air, travelScale, rollTilt = 1, 0, 0, 0, 1, 0
	local from = Vector2.zero
	local style = if premium then premium.reaction else Reactions.style(p.Pet.id, track.ocean)
	local quick = track.ceremony == "quick"
	local pose = Reactions.pose(style, -1)
	local function sample(t: number)
		if sampled == t then
			return
		end
		local start = Egg.rouletteStart(track)
		frame = if start then Sequence.frameAt(track.frames, t - start) else nil
		frameAge = if frame and start then t - start - frame.at else math.huge
		revealAge = Roulette.revealed(track, t)
		pose = Reactions.pose(
			style,
			if p.Reduced then 10 elseif revealAge then revealAge * (if quick then 2 else 1) else -1
		)
		if frame and start then
			rollAge = t - start
			local land = if quick
				then Sequence.QuickSpin
				else (if track.ocean then Sequence.OceanLand else Sequence.Land)
			local pause = if quick then 0 else 0.21
			advance = Egg.smooth((rollAge - pause) / (land - pause))
			air = math.sin(math.pi * Egg.clamp(rollAge / land))
			if from == Vector2.zero and track.feature then
				from = Egg.releaseOffset(track) * p.Size
			end
			flight = math.sin(rollAge * 22) * (1 - Egg.clamp(rollAge / 1.43)) * 0.03 * p.Size
			rollTilt = math.sin(rollAge * 13) * 7 * (1 - Egg.clamp(rollAge / 1.30))
			travelScale = 0.45 + 0.55 * (1 - (1 - Egg.clamp(rollAge / 0.64)) ^ 3)
		end
		sampled = t
	end
	local function revealAt(t: number): number?
		sample(t)
		return revealAge
	end
	local children: { [string]: any } = {
		Shadow = e("ImageLabel", {
			Name = "PetShadow",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(centerX, p.Foot.Y),
			Size = UDim2.fromOffset(p.Size * 0.7, p.Size * 0.17),
			Image = GLOW,
			ImageColor3 = BLACK,
			ImageTransparency = at(function(t)
				sample(t)
				return if frame then math.min(0.96, 0.35 + air * 0.41 + math.abs(pose.y) * 0.7) else 1
			end),
			ZIndex = 17,
		}),
	}
	for index, def in p.Pool do
		local final = index == p.Final
		local atlas = def.id == "SkyPegasus" and p.HasAtlas
		local footOffset = if atlas then 0.47 else PetCardArt.hatchFootOffset(def.id)
		local matchBody = def.id:sub(1, 5) == "Ocean" or Offers.isSunOrPearlPet(def.id)
		local imageSize = if atlas or matchBody then artSize * 1.12 else artSize
		local portraitY = if footOffset then p.Foot.Y - imageSize * footOffset else centerY
		local props: { [string]: any } = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = at(function(t)
				sample(t)
				if not frame or frame.index ~= index then
					return UDim2.fromOffset(centerX, portraitY)
				end
				local x = centerX + from.X * (1 - advance) + flight + p.Size * pose.x
				local origin = p.Foot.Y - p.Size * (if track.feature then 0.40 else 0.26) + from.Y
				local y = origin + (portraitY - origin) * advance - air * p.Size * (if track.ocean then 0.12 else 0.27)
				y += p.Size * pose.y - imageSize * (pose.sy - 1) * (footOffset or 0.36)
				return UDim2.fromOffset(x, y)
			end),
			Size = at(function(t)
				sample(t)
				local s = 1
				local flip = 1
				if frame and frame.index == index then
					s = if revealAge
						then 1 + 0.14 * math.sin(revealAge * 21) * (1 - Egg.clamp(revealAge / 0.30)) ^ 2
						else travelScale
					if not revealAge and frame.at > 0 then
						flip = 0.62 + 0.38 * Egg.smooth(frameAge / 0.12)
					end
				end
				return UDim2.fromOffset(imageSize * s * pose.sx * flip, imageSize * s * pose.sy)
			end),
			Rotation = at(function(t)
				sample(t)
				return if frame and frame.index == index then rollTilt + pose.tilt else 0
			end),
			Visible = at(function(t)
				sample(t)
				return frame ~= nil and frame.index == index
			end),
			ImageColor3 = if final
				then at(function(t)
					local age = revealAt(t)
					return if age then BLACK:Lerp(WHITE, Egg.smooth(age / Sequence.Fill)) else BLACK
				end)
				else BLACK,
			FitToView = true,
			MatchHatchBody = matchBody,
			ReducedMotion = true,
			ZIndex = 18,
		}
		if final and p.Hover then
			local side = p.Side or 0
			props.Position = React.joinBindings({ props.Position, p.Hover }):map(function(v: any)
				local t = v[2]
				local phase = t * (2.36 + side * 0.13) + side * 1.75
				local lift = p.Size * (0.057 + 0.038 * math.sin(phase)) * Egg.smooth(t / 0.6)
				return v[1] - UDim2.fromOffset(0, lift)
			end)
			props.Rotation = React.joinBindings({ props.Rotation, p.Hover }):map(function(v: any)
				local t = v[2]
				return v[1] + 2.5 * math.sin(t * 2.36 + side * 1.75 + 0.88) * Egg.smooth(t / 0.6)
			end)
		end
		if atlas then
			props.Name = "HatchPegasusArt"
			props.FitToView, props.MatchHatchBody, props.ReducedMotion = nil, nil, nil
			props.BackgroundTransparency = 1
			props.Image = Media.Atlas
			props.ImageRectSize = Media.CellSize
			props.ImageRectOffset = at(function(t)
				sample(t)
				return Media.cell(if final then math.round(pose.wings * 8) else 0)
			end)
			children["Silhouette" .. index] = e("ImageLabel", props)
		else
			props.Def = def
			props.Key = if final then p.Pet.uid else "silhouette-" .. def.id
			children["Silhouette" .. index] = e(U.PetPortrait, props)
		end
	end
	children.RevealFlash = e("ImageLabel", {
		Name = "PetRevealFlash",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(centerX, centerY),
		Image = GLOW,
		ImageColor3 = if premium then premium.accent elseif track.ocean then P.Lilac else color,
		Size = at(function(t)
			local reveal = revealAt(t) or 0
			local s = artSize * (0.7 + Egg.clamp(reveal / 0.3) * (if track.feature then 1.11 else 0.67))
			return UDim2.fromOffset(s, s)
		end),
		ImageTransparency = at(function(t)
			local reveal = revealAt(t)
			return if reveal then Egg.clamp(0.15 + reveal / (if track.feature then 0.74 else 0.35)) else 1
		end),
		ZIndex = 19,
	})
	if not p.Reduced then
		if premium then
			children.PremiumBacklight = e("ImageLabel", {
				Name = "PremiumHatchBacklight",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(centerX, centerY),
				Size = UDim2.fromOffset(artSize * 1.53, artHeight * 1.26),
				Image = GLOW,
				ImageColor3 = premium.color,
				ImageTransparency = at(function(t)
					local age = revealAt(t) or -1
					return 1 - 0.72 * Egg.smooth(age / 0.14) * (1 - Egg.smooth((age - 0.46) / 0.70))
				end),
				ZIndex = 16,
			})
		end
		local bubbles = style == "swim" or (premium ~= nil and track.ocean)
		local hitAt = if style == "stomp" then 0.65 elseif style == "hops" then 0.58 else 0.39
		local atFoot = style == "stomp" or style == "hops"
		for i = 1, (if premium then 7 elseif p.Single then 7 else 4) do
			local a = i * 2.399
			local stagger = if atFoot then 0 else i * 0.038
			local moteSize = p.Size * (0.031 + i % 3 * 0.013)
			local function particle(t: number): number
				return ((revealAt(t) or -2) - hitAt - stagger) / 0.69
			end
			children["GestureMote" .. i] = e("ImageLabel", {
				Name = "HatchReactionMote",
				Image = if premium and i % 3 ~= 0
					then premium.texture
					elseif bubbles and not premium then BUBBLE
					else STAR,
				ImageColor3 = if i % 3 == 0
					then WHITE
					elseif premium then premium.accent
					elseif atFoot then T.Gold
					else color,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(moteSize, moteSize),
				Position = at(function(t)
					local q = Egg.clamp(particle(t))
					local radius = p.Size * (0.12 + 0.28 * q)
					local motion = if atFoot
						then Reactions.pose(style, hitAt)
						else Reactions.pose(style, (revealAt(t) or -1) - stagger)
					return UDim2.fromOffset(
						centerX + math.cos(a) * radius + motion.x * p.Size,
						(if atFoot then p.Foot.Y else centerY + motion.y * p.Size)
							+ math.sin(a) * radius * 0.42
							- q * p.Size * 0.19
					)
				end),
				ImageTransparency = at(function(t)
					local q = particle(t)
					return 1 - Egg.smooth(q / 0.15) * (1 - Egg.smooth((q - 0.20) / 0.80))
				end),
				ZIndex = 17,
			})
		end
		if atFoot or bubbles or style == "rise" then
			children.GestureRing = e("Frame", {
				Name = "HatchReactionRing",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(centerX, p.Foot.Y - 2),
				BackgroundTransparency = 1,
				ZIndex = 17,
				Size = at(function(t)
					local q = Egg.clamp(((revealAt(t) or 0) - hitAt) / 0.47)
					local r = p.Size * (0.32 + 0.53 * (1 - (1 - q) ^ 3))
					return UDim2.fromOffset(r, r * 0.24)
				end),
			}, {
				Circle = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Edge = e("UIStroke", {
					Color = if premium then premium.accent elseif bubbles then P.Foam else T.Gold,
					Thickness = 3,
					Transparency = at(function(t)
						local q = ((revealAt(t) or 0) - hitAt) / 0.47
						return 1 - Egg.smooth(q / 0.12) * (1 - Egg.smooth(q))
					end),
				}),
			})
		end
	end
	children.Result = e("CanvasGroup", {
		Name = "HatchPetResult",
		BackgroundTransparency = 1,
		Visible = at(function(t)
			return revealAt(t) ~= nil
		end),
		Size = UDim2.fromOffset(width, blockHeight),
		Position = at(function(t)
			local reveal = revealAt(t)
			local q = if reveal then Egg.smooth((reveal - 0.12) / 0.3) else 0
			return UDim2.fromOffset(math.round(centerX - width / 2), math.round(blockTop + (1 - q) * 14))
		end),
		GroupTransparency = at(function(t)
			local reveal = revealAt(t)
			return if reveal then 1 - Egg.smooth((reveal - 0.12) / 0.3) else 1
		end),
		ZIndex = 20,
	}, {
		Name = e(U.Label, {
			Text = p.Pet.name,
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(width, nameHeight),
			TextSize = if p.Single then 36 else 26,
			Scaled = premium ~= nil and not p.Single,
			Wrap = premium == nil or p.Single,
			ZIndex = 21,
		}),
		Rarity = e(U.Label, {
			Text = p.Pet.rarity .. (if track.guaranteed then "  ·  Guaranteed" else ""),
			Position = UDim2.fromOffset(0, nameHeight),
			Size = UDim2.fromOffset(width, lineHeight),
			TextSize = if p.Single then 20 else 15,
			Scaled = premium ~= nil and not p.Single,
			Color = Egg.TierColors[p.Tier],
			ZIndex = 21,
		}),
		Boost = e(U.Label, {
			Text = "×" .. Config.formatBoost(p.Pet.boost) .. " Skill",
			Position = UDim2.fromOffset(0, nameHeight + lineHeight),
			Size = UDim2.fromOffset(width, lineHeight),
			TextSize = if p.Single then 26 else 20,
			Color = T.Gold,
			ZIndex = 21,
		}),
	})
	-- NEW! on a kind the player did not hold, the count of the kind otherwise.
	local badge = Roulette.badge(p.Pet)
	if badge then
		local fresh = p.Pet.fresh == true
		local badgeW = if fresh then (if p.Single then 104 else 82) else (if p.Single then 148 else 118)
		local badgeH = if p.Single then 38 else 30
		children.Badge = e("Frame", {
			Name = "HatchPetBadge",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(
				math.round(math.min(centerX + artSize * 0.38, centerX + width / 2 - badgeW / 2)),
				math.round(centerY - artHeight * 0.36)
			),
			Size = UDim2.fromOffset(badgeW, badgeH),
			Rotation = if fresh then -10 else 0,
			BackgroundColor3 = if fresh then NEW else INK,
			BackgroundTransparency = at(function(t)
				return if Roulette.revealed(track, t) then (if fresh then 0 else 0.15) else 1
			end),
			BorderSizePixel = 0,
			ZIndex = 22,
		}, {
			Corner = e("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Edge = e("UIStroke", {
				Color = if fresh then INK else WHITE,
				Thickness = if fresh then 3 else 2,
				Transparency = at(function(t)
					return if Roulette.revealed(track, t) then (if fresh then 0 else 0.5) else 1
				end),
			}),
			Text = e("TextLabel", {
				Name = "HatchPetBadgeText",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Text = badge,
				Font = Enum.Font.GothamBlack,
				TextSize = if p.Single then 22 else 17,
				TextColor3 = WHITE,
				TextTransparency = at(function(t)
					return if Roulette.revealed(track, t) then 0 else 1
				end),
				ZIndex = 23,
			}, {
				Stroke = e("UIStroke", {
					Color = INK,
					Thickness = 2,
					Transparency = at(function(t)
						return if Roulette.revealed(track, t) then 0 else 1
					end),
				}),
			}),
			-- Pops in right after the pet fills with colour.
			Scale = e("UIScale", {
				Scale = at(function(t)
					local reveal = revealAt(t)
					return if reveal then math.max(0.05, Egg.pop((reveal - 0.3) / 0.3)) else 0.05
				end),
			}),
		})
	end
	-- Above every egg layer: the light of a neighbour never covers a pet.
	return e("Frame", {
		Name = "HatchPetReveal",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
	}, children)
end

-- The badge text of a hatched pet, or nil without the server's marks.
function Roulette.badge(pet: Pet): string?
	if pet.fresh == true then
		return "NEW!"
	elseif pet.owned and pet.owned > 1 then
		return "You have " .. pet.owned
	end
	return nil
end

-- The egg that holds the pet, or nil for a pet no egg gives (a paid reward).
function Roulette.eggOf(pet: Pet): string?
	local world = pet.sourceWorld or 1
	for _, egg in Config.eggsForWorld(world) do
		if Config.find(Config.eggPets(egg.id, world), pet.id) then
			return egg.id
		end
	end
	return nil
end

-- The pets the egg can give, with the granted pet among them.
function Roulette.pool(pet: Pet, fallbackEgg: string): ({ any }, number, string)
	if PaidRewards.isPaid(pet.id) then
		return { Config.pet(pet.id) }, 1, "AdminEgg"
	end
	local eggId = Roulette.eggOf(pet) or fallbackEgg
	local pool = table.clone(Config.eggPets(eggId, pet.sourceWorld))
	local final = 0
	for index, def in pool do
		if def.id == pet.id then
			final = index
		end
	end
	if final == 0 then
		table.insert(pool, Config.pet(pet.id) or { id = pet.id, name = pet.name, rarity = pet.rarity })
		final = #pool
	end
	return pool, final, eggId
end

return Roulette
