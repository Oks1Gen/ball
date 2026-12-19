--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local PetArt = require(script.Parent.Parent.Modules.PetCardArt)
local U = require(script.Parent.Components)
local Art = require(script.Parent.Art)
local e = React.createElement
local rgb = Color3.fromRGB
local rainbow = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(255, 87, 54)),
	ColorSequenceKeypoint.new(0.16, rgb(255, 229, 50)),
	ColorSequenceKeypoint.new(0.32, rgb(133, 238, 47)),
	ColorSequenceKeypoint.new(0.49, rgb(25, 232, 189)),
	ColorSequenceKeypoint.new(0.66, rgb(43, 142, 255)),
	ColorSequenceKeypoint.new(0.83, rgb(165, 53, 240)),
	ColorSequenceKeypoint.new(1, rgb(255, 45, 144)),
})
local palettes: { [string]: ColorSequence } = {
	Common = ColorSequence.new(rgb(54, 125, 214), rgb(27, 61, 122)),
	Uncommon = ColorSequence.new(rgb(141, 82, 218), rgb(73, 40, 137)),
	Rare = ColorSequence.new(rgb(166, 73, 213), rgb(89, 37, 136)),
	Epic = ColorSequence.new(rgb(236, 172, 38), rgb(142, 97, 9)),
}
local function corner()
	return e("UICorner", { CornerRadius = UDim.new(0.14, 0) })
end

return function(p)
	local item = p.Item
	local image = PetArt.outlinedImage(item.id)
	local ref: any = React.useRef(nil)
	local rays = React.useRef(nil :: ImageLabel?)
	React.useEffect(function()
		local glow = rays.current
		if not glow or p.Reduced then
			return function() end
		end
		local spin = game:GetService("TweenService"):Create(
			glow,
			TweenInfo.new(12, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
			{ Rotation = 360 }
		)
		spin:Play()
		return function()
			spin:Cancel()
			glow.Rotation = 0
		end
	end, { p.Reduced == true })

	local failed, setFailed = React.useState(false)
	React.useEffect(function()
		local picture = ref.current
		if not picture then
			return function() end
		end
		Art.bind(picture)
		local alive = true
		task.delay(4, function()
			if alive and picture.Parent and not picture.IsLoaded and picture.ImageContent.Object == nil then
				setFailed(true)
			end
		end)
		return function()
			alive = false
		end
	end, { image or "" })

	React.useEffect(function()
		local picture = ref.current
		if not picture or p.Reduced then
			return function() end
		end
		local bob = game:GetService("TweenService"):Create(
			picture,
			TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Position = UDim2.fromScale(0.02, -0.01) }
		)
		bob:Play()
		return function()
			bob:Cancel()
			picture.Position = UDim2.fromScale(0.02, 0.02)
		end
	end, { p.Reduced == true, failed })
	local palette = palettes[item.rarity] or rainbow
	local edge = if palette == rainbow
		then rgb(255, 249, 217)
		else palette.Keypoints[1].Value:Lerp(Color3.new(1, 1, 1), 0.38)
	local side = p.Side
	return e("Frame", {
		Name = "EggPreviewPet" .. item.id,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Position = p.Position,
		Size = UDim2.fromOffset(side, side),
		ZIndex = 12,
	}, {
		Corner = corner(),
		Gradient = e("UIGradient", { Color = palette, Rotation = 90 }),
		Border = e("UIStroke", { Color = edge, Thickness = math.max(1, side * 0.016) }),
		Rays = e("ImageLabel", {
			ref = rays,
			Name = "Rays",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Image = Art.Sunburst,
			ImageTransparency = 0.02,
			ZIndex = 13,
		}, { Corner = corner() }),
		Pet = if image and not failed
			then e("ImageLabel", {
				ref = ref,
				Name = "PetCardArt",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.02, 0.02),
				Size = UDim2.fromScale(0.96, 0.89),
				Image = image,
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 15,
			})
			else e(U.PetView, {
				Def = item,
				Key = item.id,
				Position = UDim2.fromScale(0.02, 0.02),
				Size = UDim2.fromScale(0.96, 0.83),
				FitToView = true,
				Animated = true,
				ReducedMotion = p.Reduced,
				ZIndex = 15,
			}),
		Chance = e("TextLabel", {
			Name = "Chance",
			Text = p.Chance,
			Font = Enum.Font.GothamBlack,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.045, 0.735),
			Size = UDim2.fromScale(0.91, 0.25),
			ZIndex = 20,
		}, { Stroke = e("UIStroke", { Color = rgb(10, 12, 16), Thickness = side * 0.029 }) }),
	})
end
