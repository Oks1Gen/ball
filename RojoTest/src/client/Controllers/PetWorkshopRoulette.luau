--!strict
local Run = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local React = require(game.ReplicatedStorage.Packages.React)
local Balance = require(Shared.Core.Balance)
local Variants = require(Shared.Core.PetVariants)
local Audio = require(script.Parent.Parent.Modules.WorkshopAudio)
local C = Color3.fromRGB
local white, ink, gold = C(255, 255, 255), C(12, 18, 42), C(255, 209, 46)
local colors: { [string]: Color3 } = {
	Wind = C(76, 248, 184),
	Frost = C(98, 222, 255),
	Flame = C(255, 129, 47),
	Storm = C(183, 109, 255),
	Cosmic = C(255, 103, 198),
	Fail = C(255, 77, 102),
	Golden = gold,
	Diamond = C(86, 222, 255),
	Rainbow = C(241, 106, 255),
}
local spectrum = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C(255, 92, 139)),
	ColorSequenceKeypoint.new(0.25, gold),
	ColorSequenceKeypoint.new(0.5, C(85, 255, 161)),
	ColorSequenceKeypoint.new(0.75, C(88, 189, 255)),
	ColorSequenceKeypoint.new(1, C(245, 108, 255)),
})
local function frame(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3?,
	radius: number?,
	z: number?
): Frame
	local p = Instance.new("Frame")
	p.AnchorPoint = Vector2.one * 0.5
	p.Size = UDim2.fromOffset(w, h)
	p.Position = UDim2.fromOffset(x, y)
	p.BorderSizePixel = 0
	p.BackgroundTransparency = if color then 0 else 1
	p.BackgroundColor3 = color or white
	p.ZIndex = z or 1
	if radius then
		local edge = Instance.new("UICorner")
		edge.CornerRadius = UDim.new(0, radius)
		edge.Parent = p
	end
	p.Parent = parent
	return p
end
local function text(
	parent: Instance,
	x: number,
	y: number,
	w: number,
	s: string,
	size: number,
	color: Color3
): TextLabel
	local p = Instance.new("TextLabel")
	p.BackgroundTransparency = 1
	p.AnchorPoint = Vector2.one * 0.5
	p.Size = UDim2.fromOffset(w, size + 7)
	p.Position = UDim2.fromOffset(x, y)
	p.Font = Enum.Font.GothamBlack
	p.TextSize = size
	p.TextColor3 = color
	p.TextStrokeColor3 = ink
	p.TextStrokeTransparency = 0.12
	p.Text = s
	p.ZIndex = 6
	p.Parent = parent
	return p
end
local function stroke(p: Instance, color: Color3, width: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = width
	s.Parent = p
	return s
end
local function enamel(obj: Instance, top: Color3, bottom: Color3)
	local g = Instance.new("UIGradient")
	g.Rotation = 78
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, top),
		ColorSequenceKeypoint.new(0.24, top:Lerp(white, 0.42)),
		ColorSequenceKeypoint.new(0.54, bottom:Lerp(top, 0.28)),
		ColorSequenceKeypoint.new(1, bottom),
	})
	g.Parent = obj
	return g
end
local function badge(parent: Instance, x: number, y: number, id: string, scale: number)
	local p = frame(parent, x, y, 32, 32, nil, nil, 5)
	local zoom = Instance.new("UIScale")
	zoom.Scale = scale
	zoom.Parent = p
	local function bar(a: number, b: number, w: number, h: number, r: number, col: Color3)
		local shadow = frame(p, a, b + 1.1, w + 2.6, h + 2.6, colors[id]:Lerp(ink, 0.70), 2, 1)
		shadow.Rotation = r
		local o = frame(p, a, b, w, h, col, 2, 2)
		o.Rotation = r
	end
	if id == "Frost" then
		for j = 0, 5 do
			local a = math.rad(j * 60)
			bar(16 + 6 * math.sin(a), 16 - 6 * math.cos(a), 2.6, 15, j * 60, white)
			for _, sign in { -1, 1 } do
				bar(
					16 + 9 * math.sin(a) + sign * 2 * math.cos(a),
					16 - 9 * math.cos(a) + sign * 2 * math.sin(a),
					2.3,
					7,
					j * 60 + sign * 48,
					white
				)
			end
		end
	elseif id == "Wind" then
		for j = 0, 2 do
			local yy = 10 + 7 * j
			local curl = ({ 16, 25, 18 })[j + 1]
			bar((curl + 4) / 2, yy - 1, curl - 3, 2.9, 0, white)
			local sign = if j == 2 then 1 else -1
			for i = 1, 10 do
				local a = math.rad(i * 24)
				bar(curl + 3.6 * math.sin(a), yy - 1 + sign * 3.6 * (1 - math.cos(a)), 3.6, 2.9, sign * i * 24, white)
			end
		end
	elseif id == "Cosmic" then
		local planet = frame(p, 16, 16, 21, 21, white, 12)
		enamel(planet, C(255, 132, 236), C(104, 43, 243))
		stroke(planet, ink, 1.8)
		frame(p, 13, 11, 6, 3, white, 2, 2).Rotation = -25
		local ring = frame(p, 16, 16, 29, 9, nil, 6, 3)
		ring.Rotation = -28
		stroke(ring, gold, 2)
	elseif id == "Flame" then
		bar(16, 14, 16, 16, 45, C(255, 85, 12))
		frame(p, 16, 19, 21, 20, ink, 10, 1)
		frame(p, 16, 19, 18, 16, C(255, 85, 12), 9, 3)
		frame(p, 16, 21, 9, 10, gold, 5, 4)
	else
		local icon = text(
			p,
			16,
			16,
			36,
			if id == "Storm" then "ϟ" elseif id == "Diamond" then "◆" elseif id == "Fail" then "×" else "★",
			if id == "Storm" then 32 else 26,
			if id == "Storm" then C(245, 198, 255) else colors[id]
		)
		stroke(icon, ink, 1.6)
	end
	return p
end
type Entry = { id: string, chance: number }
local function setup(host: Frame, result: any)
	local fusion = result.kind == "Fusion"
	local odds: { Entry } = {}
	local slices: { Entry } = {}
	local success = 0
	if fusion then
		odds = Variants.odds(Variants.form(result.source), result.count)
		success = 1 - odds[1].chance
		for i = 2, #odds do
			table.insert(slices, odds[i])
		end
		table.insert(slices, odds[1])
	else
		local total = 0
		for _, m in Balance.Mutations do
			total += m.weight
		end
		for _, m in Balance.Mutations do
			table.insert(odds, { id = m.id, chance = m.weight / total })
		end
		-- Mirror the track about Cosmic and Storm. Split repeated outcomes
		-- by weight so every clock position falls inside its matching arc.
		local byId: { [string]: number } = {}
		for _, entry in odds do
			byId[entry.id] = entry.chance
		end
		local function arc(id: string, portion: number)
			table.insert(slices, { id = id, chance = byId[id] * portion })
		end
		arc("Cosmic", 1)
		for _, side in { 1, -1 } do
			arc("Wind", if side == 1 then 3 / 11 else 2.5 / 11)
			arc("Frost", 0.25)
			arc("Flame", 0.5)
			arc("Frost", 0.25)
			arc("Wind", if side == 1 then 2.5 / 11 else 3 / 11)
			if side == 1 then
				arc("Storm", 1)
			end
		end
	end
	local rng = Random.new()
	local board = frame(host, 314, 222, 628, 444, nil)
	local base = frame(board, 207, 222, 302, 302, ink, 155)
	local scale = Instance.new("UIScale")
	scale.Scale = 1.26
	scale.Parent = base
	local pearl = Instance.new("UIGradient")
	pearl.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C(112, 141, 255)),
		ColorSequenceKeypoint.new(0.12, C(252, 237, 255)),
		ColorSequenceKeypoint.new(0.22, C(139, 233, 255)),
		ColorSequenceKeypoint.new(0.36, white),
		ColorSequenceKeypoint.new(0.5, C(214, 157, 253)),
		ColorSequenceKeypoint.new(0.62, C(255, 215, 237)),
		ColorSequenceKeypoint.new(0.72, C(255, 245, 188)),
		ColorSequenceKeypoint.new(0.83, C(161, 226, 255)),
		ColorSequenceKeypoint.new(0.94, white),
		ColorSequenceKeypoint.new(1, C(179, 136, 253)),
	})
	local shell = frame(base, 151, 151, 322, 322, white, 161, 0)
	shell.Name = "Opal"
	stroke(shell, C(34, 43, 122), 2.6)
	pearl.Parent = shell
	local ridge = frame(shell, 161, 160, 313, 313, white, 157)
	stroke(ridge, white, 1.8)
	local opal = pearl:Clone()
	opal.Parent = ridge
	local lip = frame(ridge, 156.5, 158, 292, 292, white, 146)
	local shade = pearl:Clone()
	shade.Rotation = -42
	shade.Parent = lip
	stroke(lip, C(132, 118, 213), 1.2)
	local inset = frame(lip, 146, 146, 280, 280, ink, 140)
	stroke(inset, white, 1.6)
	local wheel = frame(base, 151, 151, 288, 288, nil, nil, 2)
	wheel.Name = "Wheel"
	local trim = frame(base, 151, 151, 302, 302, nil, nil, 3)
	for i = 0, 15 do
		local theta = math.rad(i * 22.5)
		local x, y = 151 + 150 * math.sin(theta), 151 - 150 * math.cos(theta)
		if i % 4 == 0 then
			local cap = frame(trim, x, y, 13, 13, white, 3, 4)
			cap.Rotation = 45
			enamel(cap, C(255, 249, 153), C(245, 141, 11))
			stroke(cap, C(141, 77, 26), 1.2)
			frame(cap, 5, 5, 4, 4, white, 2)
		else
			local seam = frame(trim, x, y, 1.6, 15, C(92, 88, 179), 1, 3)
			seam.BackgroundTransparency = 0.45
			seam.Rotation = i * 22.5
		end
	end
	local pointer = frame(base, 151, 151, 302, 302, nil, nil, 9)
	pointer.Name = "Pointer"
	for i = 0, 16 do
		local width = 29 - i * 1.77
		local y = -6 + i * 1.65
		frame(pointer, 151, y, width + 5, 6, ink, 2, 2)
		frame(pointer, 151, y, width, 3, if i < 2 then white else C(188, 255, 36):Lerp(C(77, 195, 14), i / 20), 1, 3)
	end
	frame(pointer, 151, 21, 1.6, 10, white, 1, 4)
	local gem = frame(pointer, 151, -12, 21, 5, white, 2, 5)
	stroke(gem, ink, 1)
	local target = result.outcome
	local finish = 0
	local sum = 0
	local matchedWeight = 0
	local ends: { number } = {}
	local offset = if fusion then 180 * (1 - success) else -180 * slices[1].chance
	wheel.Rotation = offset
	local sockets: { [number]: Frame } = {}
	local function token(x: number, y: number, id: string)
		local socket = frame(wheel, x, y, 32, 32, nil, 16, 6)
		socket.Name = "Socket_" .. id
		socket.Position = UDim2.fromScale(x / 288, y / 288)
		local size = if id == "Cosmic"
			then 1.36
			elseif id == "Storm" then 1.42
			elseif fusion then 1.75
			elseif id == "Frost" then 0.97
			else 1.15
		badge(socket, 16, 16, id, size)
		return socket
	end
	for index, v in slices do
		local span = v.chance * 360
		if v.id == target and span > 0 then
			matchedWeight += v.chance
			if matchedWeight == v.chance or rng:NextNumber() * matchedWeight < v.chance then
				local margin = math.min(span * 0.42, 1.4)
				finish = sum + rng:NextNumber(margin, span - margin)
			end
		end
		local n = math.ceil(span / 2.5)
		for j = 1, n do
			if span < 4 then
				-- Subdivide radially: the arc width is r * angle, with no min-size
				-- inflation or divider over the small prize at the end of the arc.
				for k = 0, 9 do
					local r = 76.75 + k * 6.5
					local theta = sum + span * 0.5
					local b = math.rad(theta)
					local sliver = frame(
						wheel,
						144 + r * math.sin(b),
						144 - r * math.cos(b),
						r * math.rad(span),
						7,
						colors[v.id],
						nil,
						3
					)
					sliver.Position = UDim2.fromScale(0.5 + r * math.sin(b) / 288, 0.5 - r * math.cos(b) / 288)
					sliver.Rotation = theta
					sliver.Name = v.id
					if r * math.rad(span) < 1 then
						local coverage = r * math.rad(span)
						sliver.Size = UDim2.fromOffset(1, 7)
						sliver.BackgroundTransparency = 1 - coverage
					end
				end
				break
			end
			local a = sum + span * (j - 0.5) / n
			local rad = math.rad(a)
			local strip = frame(
				wheel,
				144 + 106 * math.sin(rad),
				144 - 106 * math.cos(rad),
				math.rad(span / n) * 141 + 1.8,
				65,
				white
			)
			strip.Position = UDim2.fromScale(0.5 + 106 * math.sin(rad) / 288, 0.5 - 106 * math.cos(rad) / 288)
			local tint = colors[v.id]:Lerp(white, 0.035 * (1 + math.cos(math.rad(a * 3))))
			local bevel = Instance.new("UIGradient")
			bevel.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, tint:Lerp(ink, 0.12)),
				ColorSequenceKeypoint.new(0.08, tint:Lerp(white, 0.38)),
				ColorSequenceKeypoint.new(0.21, tint),
				ColorSequenceKeypoint.new(0.82, tint:Lerp(ink, 0.08)),
				ColorSequenceKeypoint.new(1, tint:Lerp(ink, 0.4)),
			})
			bevel.Parent = strip
			bevel.Rotation = 90
			strip.Rotation = a
		end
		if span > 0 then
			local rad = math.rad(sum)
			if (not fusion and index > 2) or (fusion and sum == 0 and success < 1) then
				local sep = frame(wheel, 144 + 106 * math.sin(rad), 144 - 106 * math.cos(rad), 2, 66, ink, nil, 3)
				sep.Position = UDim2.fromScale(0.5 + 106 * math.sin(rad) / 288, 0.5 - 106 * math.cos(rad) / 288)
				sep.Rotation = sum
			end
			local mid = math.rad(sum + span / 2)
			if fusion and span > 35 then
				local medal = token(144 + 108 * math.sin(mid), 144 - 108 * math.cos(mid), v.id)
				sockets[index] = medal
			elseif not fusion then
				local angle = (index - 1) * 360 / #slices - offset
				-- Keep a clear gap between the snowflake tips and the narrow dividers.
				local padding = math.min(span * 0.5, 9.7)
				local clock = math.rad(math.clamp(angle, sum + padding, sum + span - padding))
				local socket = token(144 + 105 * math.sin(clock), 144 - 105 * math.cos(clock), v.id)
				table.insert(sockets, socket)
			end
		end
		sum += span
		table.insert(ends, sum)
	end
	local gloss = frame(wheel, 144, 144, 277, 277, white, 140, 4)
	local sheen = Instance.new("UIGradient")
	sheen.Color = pearl.Color
	sheen.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.82),
		NumberSequenceKeypoint.new(0.18, 0.65),
		NumberSequenceKeypoint.new(0.28, 1),
		NumberSequenceKeypoint.new(0.75, 1),
		NumberSequenceKeypoint.new(0.87, 0.75),
		NumberSequenceKeypoint.new(1, 1),
	})
	sheen.Parent = gloss
	local core = frame(base, 151, 151, 152, 152, white, 76, 7)
	pearl:Clone().Parent = core
	stroke(core, ink, 1.8)
	local hub = frame(core, 76, 76, 142, 142, white, 71, 2)
	local depth = Instance.new("UIGradient")
	depth.Color = ColorSequence.new(C(42, 91, 188), C(12, 21, 76))
	depth.Rotation = 86
	depth.Parent = hub
	local rim = stroke(hub, white, 1.5)
	local title = text(hub, 71, 34, 132, if fusion then "UPGRADE" else "MUTATION", 16, white)
	stroke(title, ink, 1.2)
	local readout =
		text(hub, 71, 69, 132, if fusion then tostring(math.round(success * 100)) .. "%" else "?", 32, white)
	local note = text(hub, 71, 103, 127, "SPINNING", 13, gold)
	local prize = badge(hub, 71, 71, target, 1.4)
	prize.Visible = false
	local rows: { [string]: Frame } = {}
	local rare: UIGradient? = nil
	local panel = frame(board, 524, 222, 193, 400, white, 22)
	pearl:Clone().Parent = panel
	stroke(panel, C(18, 42, 109), 2.5)
	local body = frame(panel, 96.5, 200, 179, 386, white, 17)
	local fill = Instance.new("UIGradient")
	fill.Color = ColorSequence.new(C(30, 83, 170), C(12, 20, 73))
	fill.Rotation = 90
	fill.Parent = body
	stroke(body, C(12, 39, 109), 2)
	for _, x in { 455, 593 } do
		local pin = frame(board, x, 70, 11, 11, white, 2, 3)
		pin.Rotation = 45
		enamel(pin, C(255, 250, 109), C(255, 144, 15))
		stroke(pin, C(144, 80, 31), 1)
	end
	local heading = text(board, 524, 70, 128, "ODDS", 30, white)
	stroke(heading, ink, 1.5)
	local row = 0
	for _, v in odds do
		if v.chance <= 0 then
			continue
		end
		local cell = frame(board, 524, 129 + row * (if fusion then 55 else 59), 156, 46, ink, 13, 2)
		cell.Name = v.id
		rows[v.id] = cell
		local edge = stroke(cell, colors[v.id], 1.6)
		local face = Instance.new("UIGradient")
		face.Color = ColorSequence.new(white, C(145, 176, 224))
		face.Rotation = 90
		face.Parent = cell
		if v.id == "Rainbow" or v.id == "Cosmic" then
			local rainbow = Instance.new("UIGradient")
			rainbow.Color = spectrum
			edge.Color = white
			edge.Thickness = 3
			rainbow.Parent = edge
			rare = rainbow
		end
		badge(cell, 18, 23, v.id, 0.84)
		text(cell, 63, 23, 67, v.id, 15, white)
		text(cell, 124, 23, 59, tostring(math.round(v.chance * 10000) / 100) .. "%", 14, white)
		row += 1
	end

	local marker: Frame? = nil
	local zoomStart = 0
	local zoomSpan = 0
	if fusion and #odds == 4 then
		zoomStart = ends[1]
		zoomSpan = ends[3] - zoomStart
		text(board, 524, 350, 164, "RARE  •  ZOOM", 14, white)
		local bar = frame(board, 524, 380, 148, 15, colors.Diamond, nil, 2)
		local fraction = odds[4].chance / (odds[3].chance + odds[4].chance)
		local band = frame(bar, 148 * (1 - 0.5 * fraction), 7.5, 148 * fraction, 15, white, nil, 3)
		local prism = Instance.new("UIGradient")
		prism.Color = spectrum
		prism.Parent = band
		local indicator = frame(bar, 0, 7.5, 3, 23, white, 1, 4)
		stroke(indicator, ink, 1)
		marker = indicator
	end
	-- The stop belongs to the committed outcome. Only the path varies.
	local duration = rng:NextNumber(5.65, 6.25)
	local travel = 360 * rng:NextInteger(3, 4) + (-finish - offset) % 360
	pointer:SetAttribute("SpinDuration", duration)
	wheel:SetAttribute("ArcOffset", offset)
	wheel:SetAttribute("SpinDuration", duration)
	local previousSocket: Frame? = nil
	local last = ""
	local lastDot = -1
	local function paint(t: number)
		local angle = travel * Audio.progress(t, duration)
		pearl.Rotation = (t * 50) % 360
		opal.Rotation = (t * 31) % 360
		sheen.Rotation = (t * 38) % 360
		-- The fixed pointer samples the inverse of the disc transform.
		wheel.Rotation = (offset + angle) % 360
		trim.Rotation = angle % 360
		local underPointer = -wheel.Rotation % 360
		for _, socket in sockets do
			socket.Rotation = -wheel.Rotation
		end
		if marker then
			local pos = (underPointer - zoomStart) / zoomSpan
			marker.Visible = pos >= 0 and pos <= 1
			marker.Position = UDim2.fromOffset(148 * math.clamp(pos, 0, 1), 7.5)
		end
		local locked = t >= duration
		local dot = math.floor(t * 4) % 4
		if not locked and dot ~= lastDot then
			note.Text = "SPINNING" .. string.rep(".", dot)
			lastDot = dot
		end
		local current = target
		for j, limit in ends do
			if underPointer < limit then
				current = slices[j].id
				local socket = sockets[j]
				if socket and socket ~= previousSocket then
					if previousSocket then
						previousSocket.BackgroundTransparency = 1
					end
					socket.BackgroundColor3 = white
					socket.BackgroundTransparency = 0.63
					previousSocket = socket
				end
				break
			end
		end
		if rare then
			rare.Rotation = (t * 133) % 360
		end
		if current ~= last or (locked and not prize.Visible) then
			last = current
			for id, cell in rows do
				cell.BackgroundColor3 = if id == current then colors[id] else ink:Lerp(colors[id], 0.33)
			end
			rim.Color = colors[current]
			gem.BackgroundColor3 = colors[current]
			if locked then
				readout.Visible = false
				prize.Visible = true
				if current == "Cosmic" then
					depth.Color = ColorSequence.new(C(158, 64, 240), C(28, 14, 81))
				end
				note.Text = current
				note.TextSize = if #current > 6 then 19 else 22
				note.Position = UDim2.fromOffset(71, 108)
				note.TextColor3 = colors[current]
			end
		end
		if locked then
			rim.Thickness = 1.5 + 2.5 * math.max(0, 1 - (t - duration) * 3)
		end
	end
	return board, paint, duration
end
return function(props: any)
	local host = React.useRef(nil :: Frame?)
	local settings = React.useRef(props)
	settings.current = props
	local result = props.Result
	React.useEffect(function()
		local board, paint, duration = setup(assert(host.current), result)
		local impact = if result.pet then 0.48 else 0.2
		local announced = false
		local started = os.clock()
		local audio = props.Audio
		local function update()
			local state = settings.current
			local reduced = state.Reduced
			local elapsed = if reduced then duration + 2 else os.clock() - started
			if not announced then
				audio.spin(elapsed, duration, state.Volume)
			end
			paint(elapsed)
			local age = elapsed - duration
			if age >= 0 and result.pet then
				state.DrawReward(age, impact, reduced, state.Shake)
			end
			if age >= impact and not announced then
				announced = true
				state.Reveal()
			end
			return reduced
		end
		local conn: RBXScriptConnection?
		if not update() then
			conn = Run.RenderStepped:Connect(function()
				if update() and conn then
					conn:Disconnect()
				end
			end)
		end
		return function()
			audio.stop()
			if conn then
				conn:Disconnect()
			end
			board:Destroy()
		end
	end, { result })
	return React.createElement("Frame", {
		ref = host,
		Name = "Roulette",
		Position = UDim2.fromOffset(227, 0),
		Size = UDim2.fromOffset(628, 444),
		BackgroundTransparency = 1,
	})
end
