--!strict
-- Only the arcade runs continuously. The other fields settle after a hit. The existing shot controller owns the clock.
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local V, F, A, C = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local colors = {
	C(124, 239, 58),
	C(255, 182, 45),
	C(47, 218, 255),
	C(162, 244, 255),
	C(220, 77, 255),
	C(255, 91, 9),
	C(255, 207, 54),
	C(251, 49, 194),
}
local white = C(251, 255, 255)
local Aura = {}
local dynamic = {
	Beat = true,
	Runner = true,
	Turbo = true,
	Wing = true,
	Meter = true,
	Scan = true,
	BonusPixel = true,
	["Coin edge"] = true,
	["Crest outline"] = true,
	["Arcade button"] = true,
	["Amber seam"] = true,
}
local function bind(art: Model, parent: Instance)
	local origin = art:GetPivot()
	local id = art:GetAttribute("ThemeId") :: number
	local back = art:GetAttribute("GoalZ") :: number
	local front = art:GetAttribute("StartZ") :: number
	local tone = colors[id]
	local folder = Instance.new("Folder")
	folder.Name = "LaneAura" .. id
	folder.Parent = parent
	local pieces = {}
	local function record(p: BasePart)
		table.insert(pieces, {
			part = p,
			cf = p.CFrame,
			size = p.Size,
			at = origin:PointToObjectSpace(p.Position),
			alpha = p.Transparency,
			tint = p.Color,
			material = p.Material,
		})
	end
	for _, p in art:GetChildren() do
		if p:IsA("BasePart") and dynamic[p.Name] then
			record(p)
		end
	end
	local owner = art.Parent
	if owner then
		for _, p in owner:GetDescendants() do
			if
				p:IsA("BasePart")
				and (
					p.Name == "Pixel football sprite"
					or p.Name == "WhiteNetHorizontal"
					or p.Name == "WhiteNetVertical"
					or p.Name == "Vertical net cord"
					or p.Name == "Horizontal net cord"
				)
			then
				record(p)
			end
		end
	end
	local motes: { Part } = {}
	local function particle(name: string): Part
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanTouch, p.CanQuery, p.CanCollide, p.CastShadow = false, false, false, false
		p.Material = Enum.Material.Neon
		p.Color = tone
		p.Transparency = 1
		p.Size = V(0.1, 0.1, 0.1)
		p.Name = name
		p.Parent = folder
		return p
	end

	local arcade = id == 8
	local waves: { Part } = {}
	if arcade then
		for _ = 1, 2 do
			table.insert(waves, particle("Wake"))
		end
		for j = 1, 24 do
			local p = particle("Spark")
			p.Color = if j % 3 == 0 then colors[3] elseif j % 3 == 1 then colors[8] else C(255, 215, 65)
			table.insert(motes, p)
		end
	end
	local impact, reveal, entry = -100, -100, -100
	local contact = V(0, 1.5, back)
	local last = -100
	local settled = false
	local function tickFX(t: number, active: boolean, ball: Vector3?)
		if settled and not arcade then
			return
		end
		if t - last < (if active or t - impact < 0.7 or t - reveal < 1.6 then 1 / 60 else 1 / 30) then
			return
		end
		last = t
		local age = t - impact
		local opened = t - reveal
		local pulse = math.clamp(1 - age / 0.55, 0, 1)
		local flash = math.clamp(1 - math.abs(opened - 0.7) / 0.55, 0, 1)
		local enter = math.max(0, 1 - (t - entry) / 0.6)
		local strength = math.max(pulse, flash)
		if not arcade and age > 0.61 and opened > 1.3 and enter == 0 then
			settled = true
		end
		local wave = if opened < 0.56
			then front + (back - front) * opened / 0.56
			elseif ball then origin:PointToObjectSpace(ball).Z
			else nil
		for j, p in waves do
			if wave then
				p.Size = V(0.39, 0.108, 1.42)
				p.CFrame = origin
					* F((if j == 1 then -1 else 1) * 4.23, 0.77, math.clamp(wave, back + 0.9, front - 0.9))
				p.Color = if j == 1 then colors[3] else colors[8]
				p.Transparency = 0.075
			elseif p.Transparency ~= 1 then
				p.Transparency = 1
			end
		end
		for _, item in pieces do
			local p = item.part
			if not p.Parent then
				continue
			end
			local n = p.Name
			local pt = item.at
			if n == "Runner" or n == "Turbo" or n == "Beat" then
				local z = pt.Z
				local beam = if wave then math.clamp(1 - math.abs(z - wave) / 4, 0, 1) else 0
				local chase = math.max(0, math.cos(t * 4.68 + z * 0.68)) ^ 3
				local light = math.max(beam, strength, chase)
				p.Color = item.tint:Lerp(white, math.max(beam, pulse) * 0.66)
				p.Transparency = 0.13 + 0.67 * (1 - light)
			elseif n == "Wing" or n == "Crest outline" then
				p.Color = item.tint:Lerp(white, math.max(strength * 0.82, 0.18 + 0.17 * math.sin(5.1 * t - pt.Y * 5)))
			elseif n == "Scan" then
				p.CFrame = item.cf + Vector3.yAxis * (1.17 - 2.34 * ((t * 0.43) % 1))
				p.Transparency = 0.8 - 0.49 * strength
			elseif n == "Meter" then
				local height = 0.24 + 0.86 * (0.5 + 0.5 * math.sin(t * 5.87 + math.abs(pt.X) * 5.32)) + 0.55 * strength
				p.Size = V(item.size.X, height, item.size.Z)
				p.CFrame = item.cf + Vector3.yAxis * (height / 2 - 0.576)
				p.Color = item.tint:Lerp(white, strength * 0.73)
			elseif n == "Arcade button" then
				p.CFrame = item.cf - Vector3.yAxis * (0.058 * strength)
			elseif n == "BonusPixel" then
				local a = math.max(pulse, flash)
				p.Transparency = if a > 0.12 then 0 else 1
				if a > 0 then
					p.CFrame = item.cf + origin.RightVector * math.sin(pt.Y * 40 + t * 38) * math.max(0, a - 0.65) * 2.8
				end
			elseif n == "Pixel football sprite" then
				p.CFrame = item.cf + Vector3.yAxis * (0.163 * math.sin(t * 3.1))
				p.Transparency = if math.max(pulse, flash) > 0.12 then 1 else item.alpha
			elseif
				n == "WhiteNetHorizontal"
				or n == "WhiteNetVertical"
				or n == "Horizontal net cord"
				or n == "Vertical net cord"
			then
				if age < 0.46 then
					local off = if n == "WhiteNetVertical" or n == "Vertical net cord"
						then pt.X - contact.X
						else pt.Y - contact.Y
					local push = math.sin(age * 15) * math.exp(-age * 8) * math.max(0, 1 - math.abs(off) / 1.8)
					p.CFrame = item.cf + origin.LookVector * (push * 0.56)
				elseif p.CFrame ~= item.cf then
					p.CFrame = item.cf
				end
			elseif n == "Amber seam" then
				p.Color =
					item.tint:Lerp(C(255, 217, 98), math.max(flash, math.max(0, 1 - math.abs(pt.Y - 3.18 - age * 10))))
			else
				p.Color = item.tint:Lerp(white, math.max(enter * 0.34, strength * 0.54))
			end
		end
		-- Pixel fireworks are emitted from both sides of the cabinet, outside the net.
		for j, p in motes do
			local s = if j % 2 == 0 then 1 else -1
			local k = math.ceil(j / 2)
			local elapsed = math.min(age, opened - 0.51)
			local u = (elapsed - (k % 4) * 0.033) / 0.52
			if u > 0 and u < 1 then
				local a = k * 2.399
				local pos = V(
					s * (1.22 + (1 + 0.92 * math.cos(a)) * u),
					5.57 + u * (0.68 + 1.23 * math.sin(a)) - u * u,
					back - 0.25 + u * 0.94
				)
				p.Size = Vector3.one * (0.139 + 0.135 * (1 - u))
				p.CFrame = origin * F(pos) * A(0, 0, (k % 2) * u * math.pi / 2)
				p.Transparency = u * u
			elseif p.Transparency ~= 1 then
				p.Transparency = 1
			end
		end
	end
	return {
		art = art,
		step = tickFX,
		enter = function(t: number)
			entry = t
			settled = false
		end,
		hit = function(t: number, point: Vector3)
			settled = false
			impact = t
			contact = origin:PointToObjectSpace(point)
		end,
		unlock = function(t: number)
			settled = false
			reveal = t
		end,
		clear = function()
			for _, item in pieces do
				local p = item.part
				if p.Parent then
					p.Transparency = item.alpha
					p.CFrame = item.cf
					p.Size = item.size
					p.Color = item.tint
					p.Material = item.material
				end
			end
			folder:Destroy()
		end,
	}
end
type LaneState = typeof(bind(nil :: any, nil :: any))
function Aura.mount(world: any, parent: Instance)
	local states: { [number]: LaneState } = {}
	local access: { [number]: boolean } = {}
	local lastScan = -100
	local current: number? = nil

	local function clear()
		for _, s in states do
			s.clear()
		end
		table.clear(states)
		current = nil
		lastScan = -100
	end
	local function update(t: number, data: any, index: number?, position: Vector3?)
		local camera = workspace.CurrentCamera
		if not data or data.world ~= 1 or data.settings.effects == false or not camera then
			if next(states) then
				clear()
			end
			table.clear(access)
			return
		end
		if t - lastScan > 0.34 then
			lastScan = t
			for i = 1, 7 do
				local lane = world.lane(1, i)
				local owner = lane
					and (lane:FindFirstChild("PremiumDecoration") or lane:FindFirstChild("BiomeReferenceVisuals"))
				local art = owner and owner:FindFirstChild("LaneCraft")
				if art and (camera.CFrame.Position - art:GetPivot().Position).Magnitude > 118 then
					art = nil
				end
				local st = states[i]
				if st and st.art ~= art then
					st.clear()
					states[i] = nil
				end
				if art and not states[i] then
					states[i] = bind(art, parent)
				end
				local open = Config.Balance.trainingLaneUnlocked(data, i, Config.Lanes[i].rebirths)

				if access[i] == false and open and states[i] then
					states[i].unlock(t)
				end
				access[i] = open
			end
		end
		for i, st in states do
			if not st.art.Parent then
				st.clear()
				states[i] = nil
				continue
			end
			if i == index and current ~= index then
				st.enter(t)
			end
			st.step(t, i == index, if i == index then position else nil)
		end
		current = index
	end
	return {
		update = update,
		hit = function(i: number, point: Vector3)
			local st = states[i]
			if st then
				st.hit(os.clock(), point)
			end
		end,
		destroy = clear,
	}
end
return Aura
