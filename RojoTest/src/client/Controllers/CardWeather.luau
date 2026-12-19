--!strict
-- The same transparent layer works in ScreenGui and on the inventory SurfaceGui.
local Run = game:GetService("RunService")
local React = require(game.ReplicatedStorage.Packages.React)
local center = Vector2.one * 0.5
local scale = UDim2.fromScale
local white = Color3.new(1, 1, 1)
local glow = "rbxasset://textures/particles/smoke_main.dds"
-- Same 4x4 flame flipbook and light sprites as TrailThemes.
local fire = "rbxassetid://13818306392"
local star = "rbxassetid://16670162492"
local ember = "rbxassetid://11187840108"
local tau = 2 * math.pi
type Step = (number) -> ()
local active: { [Frame]: Step } = {}
local connection: RBXScriptConnection? = nil
local function animate(root: Frame, step: Step): () -> ()
	active[root] = step
	if not connection then
		local last = 0
		connection = Run.RenderStepped:Connect(function()
			local now = os.clock()
			if now - last < 1 / 32 then
				return
			end
			last = now
			for layer, update in active do
				if layer.Parent and layer.AbsoluteSize.X > 0 then
					update(now)
				end
			end
		end)
	end
	return function()
		active[root] = nil
		if not next(active) and connection then
			connection:Disconnect()
			connection = nil
		end
	end
end

local function group(parent: Frame, name: string): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.AnchorPoint = center
	f.Parent = parent
	return f
end
local function sprite(parent: Frame, image: string, tint: Color3, z: number): ImageLabel
	local p = Instance.new("ImageLabel")
	p.AnchorPoint = center
	p.BackgroundTransparency = 1
	p.Image = image
	p.ImageColor3 = tint
	p.ZIndex = z
	p.Parent = parent
	return p
end
local strokes = require(script.Parent.WeatherStrokes)
local line, snow, bolt, fork = strokes.line, strokes.snow, strokes.bolt, strokes.fork
local gust, breeze = strokes.gust, strokes.breeze
local function envelope(u: number): number
	return math.min(1, u * 5, (1 - u) * 5)
end

local function build(root: Frame, id: string, s: any, large: boolean): Step
	local steps: { Step } = {}
	local unit = if large then 2.45 else 1
	local function add(step: Step)
		table.insert(steps, step)
	end
	for side = 0, 1 do
		local dir = 1 - 2 * side
		local x = 0.11 + 0.78 * side
		local delay = 0.47 * side
		if id == "Frost" then
			for i = 1, 2 do
				local flake = group(root, "Snowflake")
				local diameter = if i == 1 then 0.171 else 0.108
				line(flake, snow, if i == 1 then white else s.light, unit * (if i == 1 then 1.32 else 1), 2)
				local haze = sprite(flake, glow, s.accent, 1)
				haze.Position = scale(0.5, 0.5)
				haze.Size = scale(2, 2)
				haze.ImageTransparency = 0.47
				add(function(t)
					local u = (t / 4.25 + delay + i * 0.5) % 1
					local d = diameter * envelope(u)
					flake.Visible = d > 0.035
					flake.Position = scale(x + dir * (0.022 + 0.046 * math.sin(u * tau + side + i)), 0.08 + 0.83 * u)
					flake.Size = scale(d, d * (if large then 0.7 else 1))
					flake.Rotation = dir * (u * 122 + 33 * i)
				end)
			end
		elseif id == "Wind" then
			for i = 1, 2 do
				local stream = group(root, "Gust")
				line(
					stream,
					if i == 1 then gust else breeze,
					if i == 1 then s.light else white,
					unit * (if i == 1 then 1.85 else 1.1),
					2
				)
				add(function(t)
					local u = (t / 2.65 + delay - 0.053 * i) % 1
					local d = envelope(u)
					stream.Visible = d > 0.08
					stream.Size = scale(0.44 * d, 0.265 * d)
					stream.Position =
						scale(0.086 + 0.828 * u, 0.17 + side * 0.56 + 0.068 * math.sin(u * tau) + 0.043 * i)
				end)
			end
		elseif id == "Storm" then
			local flash = group(root, "Bolt")
			local halo = sprite(flash, glow, s.light, 1)
			halo.Position = scale(0.5, 0.5)
			halo.Size = scale(2.4, 1.3)
			line(flash, bolt, s.light, unit * 3.2, 2)
			line(flash, bolt, white, unit * 1.35, 3)
			line(flash, fork, s.light, unit * 1.25, 2)
			add(function(t)
				local u = (t / 2.15 + delay) % 1
				local pulse = math.sin(math.pi * u) ^ 3
				local d = envelope(u)
				flash.Visible = d > 0.09
				flash.Size = scale((0.105 + 0.099 * pulse) * d, (0.19 + 0.23 * pulse) * d)
				flash.Position = scale(x + 0.024 * math.sin(13 * u), 0.105 + 0.79 * u)
				halo.ImageTransparency = 0.93 - 0.48 * pulse
			end)
		elseif id == "Flame" then
			local haze = sprite(root, glow, s.sky, 1)
			haze.Size = scale(0.43, 0.58)
			haze.Position = scale(x, 0.7)
			haze.ImageTransparency = 0.24
			for i = 1, 2 do
				local tongue = sprite(root, fire, white, 2)
				tongue.ImageRectSize = Vector2.one * 256
				add(function(t)
					local u = (t / 1.26 + delay + i * 0.5) % 1
					local index = math.floor(u * 16)
					tongue.ImageRectOffset = Vector2.new(index % 4, math.floor(index / 4)) * 256
					tongue.Size = scale(0.32, 0.43 + 0.073 * math.sin(5 * t + i))
					tongue.Position = scale(x + dir * (0.024 + 0.027 * math.sin(6 * u + i)), 0.85 - 0.37 * u)
					tongue.Rotation = dir * math.sin(t * 4.6 + i) * 16
				end)
			end
		else
			for i = 1, 2 do
				local flare = group(root, "Twinkle")
				local color = if i == 1 then s.light else s.accent
				local haze = sprite(flare, glow, color, 1)
				haze.Position = scale(0.5, 0.5)
				haze.Size = scale(1.7, 1.7)
				local shine = sprite(flare, star, white, 2)
				shine.Position = scale(0.5, 0.5)
				shine.Size = scale(1.25, 1.25)
				shine.ImageColor3 = color
				add(function(t)
					local a = t * (1.9 + i * 0.42) + side * 2 + i * 3.5
					local pulse = (0.5 + 0.5 * math.sin(a)) ^ 2
					local d = (0.072 + 0.125 * pulse) * (if i == 1 then 1 else 0.63)
					flare.Size = scale(d, d)
					flare.Position = scale(x + dir * (i - 1) * 0.067, 0.29 + (i - 1) * 0.4 + 0.035 * math.cos(a))
					flare.Rotation = 14 * math.cos(a)
					haze.ImageTransparency = 0.85 - 0.46 * pulse
				end)
			end
		end
		for i = 1, 3 do
			local spark = sprite(root, ember, if i == 2 then white else s.light, 4)
			add(function(t)
				local u = (t / (1.6 + i * 0.39) + i * 0.31 + delay) % 1
				local d = (0.066 + 0.017 * i) * envelope(u)
				local y = if id == "Frost" or id == "Storm" then u else 1 - u
				spark.Size = scale(d, if id == "Flame" then d * 1.72 else d)
				spark.Position = scale(x + dir * (0.036 + 0.071 * math.sin(6 * u + i * 3)), 0.085 + 0.83 * y)
				spark.ImageTransparency = 0.15 + 0.28 * math.sin(u * math.pi) ^ 2
			end)
		end
	end
	return function(t)
		for _, step in steps do
			step(t)
		end
	end
end

return function(props: any)
	local ref = React.useRef(nil :: Frame?)
	React.useEffect(function()
		local host = assert(ref.current)
		local root = group(host, props.Id .. "Effect")
		root.Size = scale(1, 1)
		root.Position = scale(0.5, 0.5)
		local draw = build(root, props.Id, props.Style, props.Large)
		local phase = (string.byte(props.Key, -1) or 0) * 0.37
		local scroll = host:FindFirstAncestorWhichIsA("ScrollingFrame")
		local function step(t: number)
			if scroll then
				local y = host.AbsolutePosition.Y - scroll.AbsolutePosition.Y
				if y > scroll.AbsoluteSize.Y or y + host.AbsoluteSize.Y < 0 then
					return
				end
			end
			draw(t + phase)
		end
		draw(0.72)
		local stop = if props.Reduced then nil else animate(root, step)
		return function()
			if stop then
				stop()
			end
			root:Destroy()
		end
	end, { props.Id, props.Key, props.Reduced, props.Large } :: { any })
	return React.createElement("Frame", {
		ref = ref,
		Name = "CardWeather",
		Size = scale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
	})
end
