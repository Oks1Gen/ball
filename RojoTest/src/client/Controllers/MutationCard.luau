--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local U = require(script.Parent.Parent.CollectorUI.Components)
local PetName = require(script.Parent.Parent.CollectorUI.PetName)
local T = require(script.Parent.Parent.CollectorUI.Theme)
local CardWeather = require(script.Parent.CardWeather)
local e = React.createElement
local c = Color3.fromRGB
local white = c(255, 255, 255)
local center = Vector2.one * 0.5
local function theme(accent: Color3, sky: Color3, base: Color3, light: Color3)
	return { accent = accent, sky = sky, base = base, light = light }
end
local styles: { [string]: any } = {
	Wind = theme(c(85, 255, 186), c(17, 180, 148), c(6, 47, 63), c(221, 255, 154)),
	Frost = theme(c(100, 233, 255), c(58, 163, 251), c(22, 39, 103), c(224, 255, 255)),
	Flame = theme(c(255, 140, 51), c(246, 74, 40), c(82, 17, 50), c(255, 240, 97)),
	Storm = theme(c(194, 130, 255), c(127, 75, 232), c(38, 20, 89), c(133, 247, 255)),
	Cosmic = theme(c(255, 108, 211), c(172, 54, 190), c(29, 20, 86), c(255, 223, 105)),
	Golden = theme(c(255, 208, 54), c(248, 157, 24), c(95, 40, 9), c(255, 249, 177)),
	Diamond = theme(c(151, 255, 255), c(32, 209, 221), c(38, 28, 133), c(243, 255, 255)),
	Rainbow = theme(c(255, 173, 252), c(173, 85, 241), c(53, 21, 107), c(255, 248, 172)),
}
local spectrum = require(game.ReplicatedStorage.Shared.PetVariantMeshes).spectrum
local Card = {}
function Card.style(pet: any)
	return styles[pet.mutation] or styles[pet.form]
end

-- Keep the dark end behind both lines of text, even when selection replaces the rim.
function Card.backdrop(pet: any, large: boolean?)
	local s = Card.style(pet)
	if not s then
		return nil
	end
	local form = styles[pet.form]
	local radius = if large then 24 else T.Radius
	local inset = if large then 6 else 3
	local rainbow = s == styles.Rainbow
	local peak = if large then 0.46 else 0.35
	return e("Frame", {
		Name = "MutationSky",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, {
		Corner = U.corner(radius),
		Shade = e("UIGradient", {
			Rotation = if rainbow then 28 else 90,
			Color = if rainbow
				then spectrum
				else ColorSequence.new({
					ColorSequenceKeypoint.new(0, s.base:Lerp(s.sky, 0.12)),
					ColorSequenceKeypoint.new(peak * 0.57, s.sky:Lerp(s.base, 0.15)),
					ColorSequenceKeypoint.new(peak, s.sky:Lerp(s.base, 0.58)),
					ColorSequenceKeypoint.new(0.76, s.base),
					ColorSequenceKeypoint.new(1, s.base),
				}),
		}),
		Vignette = rainbow and e("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = s.base,
			BorderSizePixel = 0,
		}, {
			Round = U.corner(radius),
			Fade = e("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.15),
					NumberSequenceKeypoint.new(peak * 0.62, 0.8),
					NumberSequenceKeypoint.new(peak, 0.48),
					NumberSequenceKeypoint.new(0.78, 0.09),
					NumberSequenceKeypoint.new(1, 0.17),
				}),
			}),
		}),
		Trim = (form or large) and e("Frame", {
			Name = "VariantTrim",
			Position = UDim2.fromOffset(inset, inset),
			Size = UDim2.new(1, -2 * inset, 1, -2 * inset),
			BackgroundTransparency = 1,
			ZIndex = 2,
		}, {
			Round = U.corner(radius - inset),
			Edge = e("UIStroke", {
				Color = white,
				Thickness = if large then 2.5 else 1.6,
				Transparency = if form then 0 else 0.44,
			}, {
				Shine = e("UIGradient", {
					Rotation = 32,
					Color = if form == styles.Rainbow
						then spectrum
						else ColorSequence.new((form or s).accent, (form or s).light),
				}),
			}),
		}),
	})
end

function Card.badge(s: any, variant: string, compact: boolean, form: string, static: boolean)
	local width = if #variant > 7 then 104 else 76
	return e("Frame", {
		Name = "MutationBadge",
		AnchorPoint = center,
		Position = UDim2.new(0.5, 0, 0, if compact then 98 else 109),
		Size = UDim2.fromOffset(width, if compact then 15 else 19),
		BackgroundColor3 = s.sky,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, {
		Round = U.corner(9),
		Rim = e("UIStroke", { Color = s.accent, Thickness = 1 }),
		Shade = e("UIGradient", { Rotation = 90, Color = ColorSequence.new(white, c(118, 110, 150)) }),
		Label = e(PetName, {
			Form = form,
			StaticEffects = static,
			Text = variant,
			TextSize = 12,
			Scaled = true,
			MinTextSize = 9,
			Position = UDim2.fromOffset(4, 0),
			Size = UDim2.new(1, -8, 1, 0),
		}),
	})
end

function Card.portrait(props: any)
	local pet = props.Pet
	local id = if styles[pet.mutation] then pet.mutation else pet.form
	local inner = table.clone(props)
	inner.Position = UDim2.fromScale(0, 0)
	inner.Size = UDim2.fromScale(1, 1)
	return e("Frame", {
		Name = id .. "Portrait",
		BackgroundTransparency = 1,
		Size = props.Size,
		Position = props.Position,
		ZIndex = 15,
	}, {
		Weather = e(CardWeather, {
			Id = id,
			Style = styles[id],
			Key = tostring(pet.uid or pet.id),
			Large = props.PortraitOnly == true,
			Reduced = props.StaticEffects == true,
		}),
		Pet = e(U.PetView, inner),
	})
end
return Card
