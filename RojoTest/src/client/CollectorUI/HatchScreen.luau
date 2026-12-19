--!strict
local React = require(game.ReplicatedStorage.Packages.React)
local U = require(script.Parent.Components)
local Scenery = require(script.Parent.HatchScenery)
local HatchStage = require(script.Parent.HatchStage)
local e = React.createElement

type Props = {
	Area: Vector2,
	Inset: Vector2,
	Phone: boolean,
	Visible: boolean,
	Reduced: boolean,
	Stage: { [string]: any },
	Close: () -> (),
	Settled: () -> (),
}

return function(p: Props)
	React.useEffect(function()
		if not p.Visible then
			p.Settled()
		end
	end, { p.Visible })
	local area = p.Area
	local scale = if p.Phone then math.min(1, area.Y / 460) else math.max(0.05, math.min(area.X / 1280, area.Y / 720))
	local w, h = math.floor(area.X / scale), math.floor(area.Y / scale)
	local stage = table.clone(p.Stage)
	stage.Width, stage.Height = w, h
	-- The artwork extends beneath the top bar. Controls stay inside the safe area.
	stage.Bleed = p.Inset / scale
	stage.Active = p.Visible
	return e("Frame", {
		Name = "HatchScreen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = if stage.Data and stage.Data.world == 2 then Scenery.OceanTop else Scenery.SkyTop,
		BorderSizePixel = 0,
		Active = true,
		Visible = p.Visible,
		ClipsDescendants = true,
		ZIndex = 2,
	}, {
		Design = e("Frame", {
			Name = "HatchDesign",
			Position = UDim2.fromOffset(p.Inset.X, p.Inset.Y),
			Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, {
			Fit = e("UIScale", { Scale = scale }),
			Stage = e(HatchStage, stage :: any),
			Close = e(U.CloseButton, {
				Name = "HatchClose",
				Position = UDim2.fromOffset(w - 40, 40),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(52, 52),
				OnActivated = p.Close,
				ZIndex = 40,
			}),
		}),
	})
end
