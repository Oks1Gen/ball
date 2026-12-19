--!strict
local Geometry = game:GetService("GeometryService")
local Run = game:GetService("RunService")

local Shell = {}
Shell.Duration = 1.05
Shell.ViewScale = 1.9
Shell.TripleViewScale = 1.65

type Pattern = { count: number, phase: number, lift: number, spread: number, spin: number, fall: number }
local patterns: { [number]: { [string]: Pattern } } = {
	[1] = {
		Common = { count = 6, phase = 0.3, lift = 0.78, spread = 0.86, spin = 2.7, fall = 0.92 }, -- Leaves flutter up.
		Uncommon = { count = 8, phase = 0.2, lift = 0.48, spread = 1.14, spin = 2.2, fall = 1.08 }, -- Ice splinters.
		Rare = { count = 7, phase = 0.6, lift = 0.32, spread = 1.1, spin = 3.8, fall = 1.32 }, -- Heavy lava plates.
		Rainbow = { count = 7, phase = 1.1, lift = 0.62, spread = 0.92, spin = -4.3, fall = 0.8 }, -- Void blades spiral.
		SolarCrown = { count = 9, phase = 0.5, lift = 0.84, spread = 1.13, spin = 3.1, fall = 1.0 },
	},
	[2] = {
		Common = { count = 5, phase = 0.9, lift = 0.56, spread = 0.8, spin = 2.1, fall = 0.59 },
		Uncommon = { count = 7, phase = 0.4, lift = 0.42, spread = 1.02, spin = 2.5, fall = 0.82 },
		Rare = { count = 6, phase = 0.2, lift = 0.41, spread = 0.96, spin = -3.1, fall = 0.94 },
		Rainbow = { count = 8, phase = 0.7, lift = 0.33, spread = 1.08, spin = 1.6, fall = 0.88 },
		Pearl = { count = 5, phase = 0.1, lift = 0.63, spread = 0.94, spin = 2.0, fall = 0.67 },
		AdminEgg = { count = 2, phase = 0.12, lift = 0.25, spread = 0.92, spin = 0.98, fall = 0.52 },
	},
	[3] = {
		Common = { count = 5, phase = 0.15, lift = 0.47, spread = 1.16, spin = 1.7, fall = 0.51 },
		Uncommon = { count = 7, phase = 0.5, lift = 0.61, spread = 1.2, spin = 3.7, fall = 0.65 },
		Rare = { count = 6, phase = 0.8, lift = 0.37, spread = 1.22, spin = 2.0, fall = 0.5 },
		Rainbow = { count = 8, phase = 1.3, lift = 0.66, spread = 0.93, spin = -4.0, fall = 0.5 },
		SolarCrown = { count = 8, phase = 0.3, lift = 0.63, spread = 1.25, spin = 2.8, fall = 0.67 },
	},
}
patterns[1].AdminEgg = patterns[1].SolarCrown
patterns[3].AdminEgg = patterns[3].SolarCrown

type Piece = {
	origin: Vector3,
	radial: Vector3,
	lift: number,
	delay: number,
	angular: Vector3,
	first: number,
	last: number,
	drift: Vector3,
	turn: Vector3,
}
type Preparation = {
	template: Model,
	owned: boolean,
	listeners: { [() -> ()]: boolean },
	finished: boolean,
	incomplete: boolean,
}
type Session = { [string]: Preparation }
local sessions: { [{ number }]: Session } = {}
local cached: { source: Model, size: Vector3, id: string, world: number, single: boolean, template: Model }? = nil

-- One set of world-space cuts through both the shell and its trim.
-- Front and rear faces of each cell stay together all the way through launch.
local layout = {
	Vector3.new(-0.11, 0.038, 0),
	Vector3.new(0.10, -0.04, 0),
	Vector3.new(-0.31, -0.11, 0),
	Vector3.new(0.34, 0.074, 0),
	Vector3.new(-0.27, 0.214, 0),
	Vector3.new(0.018, 0.19, 0),
	Vector3.new(0.18, 0.31, 0),
	Vector3.new(-0.078, 0.376, 0),
	Vector3.new(-0.146, -0.206, 0),
	Vector3.new(0.228, -0.21, 0),
	Vector3.new(0.041, -0.339, 0),
}
local function makeSites(pattern: Pattern, size: Vector3, planar: boolean): { Vector3 }
	local sites = {}
	if planar then
		for _, v in layout do
			table.insert(sites, v * size)
		end
		return sites
	end
	for index = 1, pattern.count do
		local angle = (index - 1) / pattern.count * 2 * math.pi + pattern.phase
		local height = if pattern.count == 2 then 0 else (if index % 2 == 0 then 0.23 else -0.21)
		table.insert(sites, Vector3.new(math.cos(angle) * 0.43, height, math.sin(angle) * 0.43) * size)
	end
	return sites
end

local function closest(sites: { Vector3 }, position: Vector3): number
	local nearest, distance = 1, math.huge
	for index, site in sites do
		local gap = (position - site).Magnitude
		if gap < distance then
			nearest, distance = index, gap
		end
	end
	return nearest
end

local function shellPart(part: BasePart, source: BasePart, parent: Model)
	part.Name = source.Name
	-- FragmentAsync already bakes multicolored unions into vertex colors.
	-- Keep the returned neutral tint so the original palette is applied once.
	if not (source:IsA("PartOperation") and not source.UsePartColor and part:IsA("MeshPart")) then
		part.Color = source.Color
	end
	part.Material = source.Material
	part.MaterialVariant = source.MaterialVariant
	part.Transparency = source.Transparency
	part.Reflectance = source.Reflectance
	part.LocalTransparencyModifier = 0
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
end

local function copyPart(source: BasePart): BasePart?
	local copy = source:Clone()
	if not copy then
		return nil
	end
	for _, child in copy:GetChildren() do
		if not (child:IsA("DataModelMesh") or child:IsA("SurfaceAppearance") or child:IsA("Decal")) then
			child:Destroy()
		end
	end
	return copy
end

local function prepare(
	record: Preparation,
	model: Model,
	sites: { Vector3 },
	size: Vector3,
	single: boolean,
	planar: boolean
)
	local groups: { Model } = {}
	local details: { { BasePart } } = {}
	for i, site in sites do
		local group = Instance.new("Model")
		group.Name = tostring(i)
		group.WorldPivot = CFrame.new(site)
		group.Parent = record.template
		groups[i] = group
		details[i] = {}
	end
	local cuts: { BasePart } = {}
	for _, source in model:GetDescendants() do
		if source:IsA("BasePart") and source.Transparency < 1 then
			if
				(source.Size.X > size.X * 0.54 and source.Size.Z > size.Z * 0.54)
				or (planar and source.Size.Magnitude > size.Y * 0.32 and source.Position.Z < 0.035 * size.Z)
			then
				table.insert(cuts, source)
			else
				table.insert(details[closest(sites, source.Position)], source)
			end
		end
	end

	-- Keep the large plates and recognizable trim. The smallest repeated details
	-- overlap inside the same chunk and add draw calls without shaping it.
	local function area(part: BasePart): number
		local s = part.Size
		return math.max(s.X * s.Y, s.X * s.Z, s.Y * s.Z)
	end
	local detailLimit = if single then 20 else 12
	for i, list in details do
		if not next(record.listeners) then
			return
		end
		table.sort(list, function(a, b)
			return area(a) > area(b)
		end)
		for index = 1, math.min(detailLimit, #list) do
			local source = list[index]
			local copy = copyPart(source)
			if copy then
				shellPart(copy, source, groups[i])
			end
		end
		if i % 4 == 0 then
			Run.Heartbeat:Wait()
		end
	end

	-- Bound outstanding geometry jobs. Every plate shares the same sites.
	local function cut(source: BasePart)
		if not next(record.listeners) then
			return
		end
		local copy = copyPart(source)
		if not copy then
			return
		end
		local ok, result = pcall(function()
			return Geometry:FragmentAsync(copy, sites, { SplitApart = false })
		end)
		if not ok then
			task.wait(0.3)
			if next(record.listeners) then
				ok, result = pcall(function()
					return Geometry:FragmentAsync(copy, sites, { CollisionFidelity = Enum.CollisionFidelity.Box })
				end)
			end
		end
		if ok then
			-- A CSG fallback can report several disconnected islands for a cell.
			-- Retain its main fragment to keep the breakup geometry bounded.
			local largest: { [number]: BasePart } = {}
			for _, item in result do
				local part = item.Instance
				local previous = largest[item.Index]
				if next(record.listeners) and groups[item.Index] and area(part) > size.Y ^ 2 * 0.00005 then
					if not previous or area(part) > area(previous) then
						if previous then
							previous:Destroy()
						end
						largest[item.Index] = part
						continue
					end
				end
				part:Destroy()
			end
			for i, part in largest do
				shellPart(part, copy, groups[i])
			end
		elseif next(record.listeners) then
			record.incomplete = true
		end
		copy:Destroy()
	end
	local pending = 0
	for _, source in cuts do
		while pending >= 3 do
			Run.Heartbeat:Wait()
		end
		if not next(record.listeners) then
			break
		end
		pending += 1
		task.spawn(function()
			local ok = pcall(cut, source)
			if not ok then
				record.incomplete = true
				warn("Failed to fragment egg part", source.Name)
			end
			pending -= 1
		end)
	end
	while pending > 0 do
		Run.Heartbeat:Wait()
	end
end

-- Same templates can be shared by all three eggs. Each moving copy enters its
-- viewport on a different frame, while the intact egg still hides the breakup.
function Shell.bind(
	model: Model,
	source: Model?,
	size: Vector3,
	world: number,
	id: string,
	clicks: { number },
	single: boolean,
	viewport: ViewportFrame,
	ready: () -> ()
)
	local profile = (patterns[world] or patterns[1])[id] or patterns[1].Common
	local planar = model:GetAttribute("OrbitalEggTheme") == nil and profile.count > 2
	local sites = makeSites(profile, size, planar)
	local session = sessions[clicks] or {}
	sessions[clicks] = session
	local record = session[id]
	local start = record == nil
	if not record then
		local theme = model:GetAttribute("OrbitalEggTheme")
		local baked = if type(theme) == "string" then script.Parent.OrbitalHatchShells:FindFirstChild(theme) else nil
		local saved = cached
		local reused = if saved
				and saved.source == source
				and saved.world == world
				and saved.id == id
				and saved.single == single
				and (saved.size - size).Magnitude < 0.015
			then saved.template
			else nil
		if reused then
			cached = nil
		end
		record = {
			template = if baked and baked:IsA("Model") then baked else reused or Instance.new("Model"),
			owned = not (baked and baked:IsA("Model")),
			listeners = {},
			finished = reused ~= nil,
			incomplete = false,
		}
		session[id] = record
	end

	local active = true
	local worldModel: WorldModel? = nil
	local holder: Model? = nil
	local hidden = Vector3.new(0, -size.Y * 40, 0)
	local pieces: { Piece } = {}
	local parts: { BasePart } = {}
	local offsets: { CFrame } = {}
	local frames: { CFrame } = {}
	local showing = false
	local mounted = false
	local function warm()
		local scene = worldModel
		if mounted and scene and scene.Parent ~= viewport then
			scene.Parent = viewport
		end
	end
	local function mount()
		if not active or holder then
			return
		end
		local copy = Instance.new("Model")
		copy.Name = "HatchShellPool"
		local scene = Instance.new("WorldModel")
		scene.Name = "HatchShellScene"
		copy.Parent = scene
		scene.Parent = viewport
		worldModel = scene
		holder = copy
		for i, child in record.template:GetChildren() do
			if not active then
				return
			end
			if child:IsA("Model") and #child:GetChildren() > 0 then
				local index = assert(tonumber(child.Name))
				local origin = child:GetPivot()
				local site = sites[index]
				local first = #parts + 1
				local chunk = child:Clone()
				for _, part in chunk:GetDescendants() do
					if part:IsA("BasePart") then
						table.insert(parts, part)
						table.insert(offsets, origin:ToObjectSpace(part.CFrame))
						table.insert(frames, part.CFrame + hidden)
						part.CFrame += hidden
					end
				end
				table.insert(pieces, {
					origin = origin.Position,
					radial = if planar then site.Unit else Vector3.new(site.X, 0, site.Z).Unit,
					lift = if planar then profile.lift * 0.5 else profile.lift + site.Y / size.Y * 1.55,
					delay = (index % 3) * 0.025,
					angular = Vector3.new(0.6 * math.sin(index * 2), 0.4 * math.cos(index * 2), 0),
					first = first,
					last = #parts,
					drift = Vector3.zero,
					turn = Vector3.zero,
				})
				chunk.Parent = copy
			end
			if i % 2 == 0 then
				Run.Heartbeat:Wait()
			end
		end
		if active then
			mounted = true
			ready()
		end
	end

	record.listeners[mount] = true
	if start then
		task.defer(function()
			Run.Heartbeat:Wait()
			if not next(record.listeners) then
				return
			end
			if record.owned and not record.finished then
				prepare(record, model, sites, size, single, planar)
			end
			record.finished = true
			for build in record.listeners do
				build()
				Run.Heartbeat:Wait()
			end
		end)
	elseif record.finished then
		task.defer(mount)
	end

	local function draw(age: number, camera: CFrame, gap: number?, progress: number?, rank: number?)
		local copy = holder
		local scene = worldModel
		if not mounted or not copy or not scene or #parts == 0 then
			return
		end
		if (age < 0 and not gap) or age >= Shell.Duration then
			if showing then
				showing = false
				copy.Name = "HatchShellPool"
				scene.Parent = nil
			end
			return
		end
		if not showing then
			showing = true
			copy.Name = "HatchShellFragments"
			if scene.Parent ~= viewport then
				scene.Parent = viewport
			end
			for _, piece in pieces do
				local screenSide = piece.radial:Dot(camera.RightVector)
				local direction = piece.radial * 0.55 + camera.RightVector * (if screenSide >= 0 then 0.51 else -0.51)
				piece.drift = direction * profile.spread + Vector3.yAxis * piece.lift
				piece.turn = (piece.angular - Vector3.zAxis * (screenSide * 1.2)) * profile.spin
			end
		end
		for _, piece in pieces do
			local t = math.max(0, age - piece.delay)
			local launch = t / (1 + t * 1.6)
			local motion = piece.drift * launch - Vector3.yAxis * (profile.fall * t * t)
			local turn = piece.turn * t
			-- Carry the displacement from each knock into the launch.
			local normal = piece.origin.Unit
			local sign = if normal.Y > 0 then 1 else -1
			local p = progress or 0
			local distance = Vector2.new(piece.origin.X / size.X, piece.origin.Y / size.Y).Magnitude
			local onset = math.clamp((distance - 0.14) * 2.1, 0, 0.62)
			local opened = math.clamp((p - onset) / (1 - onset), 0, 1)
			local spread = normal * (gap or 0) * (if planar then 0.45 + distance else 1) * math.min(1, opened * 3.5)
			local arc = math.sin(math.pi * math.min(t / 0.66, 1))
			local twist = 0
			if rank == 4 then
				twist = 2.7 * t
				motion += Vector3.yAxis * sign * arc * 0.16
			elseif rank and rank >= 5 then
				-- Spread the cells around the silhouette in screen space.
				local heading = math.atan2(if planar then piece.radial.Y else piece.radial.Z, piece.radial.X)
				local outward = -camera.RightVector * math.cos(heading) + Vector3.yAxis * math.sin(heading)
				motion = outward * (1.54 * launch) - Vector3.yAxis * (0.55 * t * t)
				turn *= 0.57
			end
			local transform = CFrame.Angles(0, 0, twist)
				* CFrame.new(piece.origin + (motion + spread) * size.Y)
				* CFrame.Angles(turn.X, turn.Y, turn.Z)
			for index = piece.first, piece.last do
				frames[index] = transform * offsets[index]
			end
		end
		scene:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end

	return {
		draw = draw,
		ready = function()
			return mounted and #pieces >= 2 and not record.incomplete
		end,
		warm = warm,
		destroy = function()
			active = false
			if worldModel then
				worldModel:Destroy()
			end
			record.listeners[mount] = nil
			if not next(record.listeners) then
				if record.owned then
					if source and source.Parent and record.finished and not record.incomplete then
						if cached then
							cached.template:Destroy()
						end
						cached = {
							source = source,
							size = size,
							id = id,
							world = world,
							single = single,
							template = record.template,
						}
					else
						record.template:Destroy()
					end
				end
				session[id] = nil
				if next(session) == nil then
					sessions[clicks] = nil
				end
			end
		end,
	}
end

return Shell
