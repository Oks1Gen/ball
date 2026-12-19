--!strict
-- Client-side requests only. MeshReady means the server hydrated the template;
-- it says nothing about either of the two downloads on this client.
local Content = game:GetService("ContentProvider")
local Shared = game.ReplicatedStorage.Shared
local Config = require(Shared.GameConfig)
local Visuals = require(Shared.PetVisuals)
local PetPreload = {}
local BACKGROUND, SELECTED, REWARD = 1, 2, 3
local limits = { 2, 4, 7 }
local running = 0
local queued: { [string]: number } = {}
local active: { [string]: boolean } = {}
local world = 0

local function fetched(uri: string): boolean
	return uri == "" or Content:GetAssetFetchStatus(uri) == Enum.AssetFetchStatus.Success
end

local function cached(model: Model): boolean
	local found = false
	for _, part in model:GetDescendants() do
		if part:IsA("MeshPart") then
			found = true
			if not fetched(part.MeshId) or not fetched(part.TextureID) then
				return false
			end
		end
	end
	return found
end

local function fetch(id: string): boolean
	-- Partial replication must not occupy a worker indefinitely.
	local model = Visuals.template(id)
	if not model then
		local folder = Shared:FindFirstChild("PetTemplates") or Shared:WaitForChild("PetTemplates", 3)
		if folder then
			folder:WaitForChild(id, 3)
		end
		model = Visuals.template(id)
	end
	if not model then
		return false
	end
	if not model:FindFirstChildWhichIsA("MeshPart", true) then
		local deadline = os.clock() + 2
		repeat
			task.wait(0.1)
		until model:FindFirstChildWhichIsA("MeshPart", true) or os.clock() >= deadline
	end
	-- Asking for the actual parts preserves mesh/image types and lets Roblox
	-- share a single texture between several pets that use the same atlas.
	if not cached(model) then
		Content:PreloadAsync({ model })
	end
	return true
end

local function pump()
	while true do
		local best: string? = nil
		local priority = 0
		for id, level in queued do
			if level > priority then
				priority = level
				best = id
			end
		end
		if not best or running >= limits[priority] then
			return
		end
		local key = best
		queued[key] = nil
		active[key] = true
		running += 1
		task.defer(function()
			local ok, err = pcall(fetch, key)
			active[key] = nil
			running -= 1
			if not ok then
				warn("[PetPreload] " .. key .. ": " .. tostring(err))
			end
			pump()
		end)
	end
end
local function request(id: string, priority: number)
	if active[id] or (queued[id] or 0) >= priority then
		return
	end
	local model = Visuals.template(id)
	if model and cached(model) then
		return
	end
	queued[id] = priority
end
local function pool(w: number, id: string, priority: number)
	for _, def in Config.eggPets(id, w) do
		request(def.visual or def.id, priority)
	end
end

function PetPreload.world(w: number)
	if world == w then
		return
	end
	world = w
	-- Drop queued work for the previous map. In-flight requests finish normally.
	for id, priority in queued do
		if priority < REWARD then
			queued[id] = nil
		end
	end
	task.defer(function()
		if w ~= world then
			return
		end
		for _, egg in Config.eggsForWorld(w) do
			pool(w, egg.id, BACKGROUND)
		end
		pump()
	end)
end

function PetPreload.egg(w: number, id: string?)
	if not id or not Config.find(Config.eggsForWorld(w), id) then
		return
	end
	pool(w, id, SELECTED)
	pump()
end

function PetPreload.reward(id: string)
	request(id, REWARD)
	pump()
end

return PetPreload
