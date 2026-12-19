--!strict
-- Action: client -> server, command:string, value?, extra?. Requests never carry rewards.
-- Update: server -> owner, authoritative snapshot table; receipts are removed.
-- Update.throwReady: server cooldown readiness; canThrow also checks the orange apron.
-- The client uses throwReady with the shared apron boundary for immediate button visibility.
-- Effect: server -> owner/all, effect name:string and server-authored payload.
-- Hatch: granted pets and an optional boolean for an already discovered egg's presentation.
-- Throw.zoneCrossings: ordered {alpha, zone, name, multiplier}; cosmetic timing only.
-- Throw.superKickSlope: optional server-selected launch curve, independent of both timing meters.
-- Throw.reefGoal: confirmed plane/center, hover and entry times, and visual flight distance for an unlocked manual shot.
-- ReefGoalArrival: owner-only result keyed to the shot clock, with the arriving root position on success.
-- Throw(requestId, byEntry?) begins manual timing. KickRelease(token, serverClockPressTime) locks each stage.
-- KickReady starts power; KickAccuracyReady carries a fresh token/clock and locked power.
-- KickCancel(requestId) closes the matching preparation. The second release consumes the token and computes shot power.
-- Result.zone/zoneMultiplier: server-selected furthest zone and Wins factor; no client reward inputs.
-- Result.superKickStartedAt: rare-shot timing key, used by the owner to present the result after the catch.
-- TrainingBoost(seed, offer): claim a scheduled UI bubble; server owns its value/window.
-- RecyclePet(uid): server-owned shard yield and protection checks.
-- FusePets(expectedPrimaryRevision, {primaryUid, materialUid...}): 1-5 unique matching pets.
-- MutatePet(uid, expectedRevision): one authoritative shard spin; even worse outcomes replace.
-- PetCraftResult: committed result for cosmetic roulette. Revision makes retries idempotent.
-- ClaimChallenge(id): one lifetime claim per world; progress from server-confirmed kicks only.
-- ProgressionReward(message, success): confirmed result, sound and toast feedback.
-- ShopOpened(), Product(key, "Shop"?): visit and request. Other entry points omit the source.
-- PurchasePrompt({ key, token }): server -> owner via Effect for native checkout.
-- CheckoutPrompt(token, opened): local prompt call or cancellation. Never a grant.
-- paidRandomRestricted/purchasePolicyReady: server policy results for random Wins eggs.
-- TravelWorld(worldIndex): only from the player's current portal zone.
-- Admin: client -> server RemoteFunction, command:string/value?; authorized and rate-limited server-side.
-- Admin.NextSuperKick(sceneId | false): arm or clear a one-shot manual preview for the caller.
-- Throw.superKickPreview is a server-selected scene id for that preview only.
-- Admin.Flight(boolean): session-only flight. Teleport("World1"|"World2"): preview travel, no saved-world change.
local Net = {}
Net.Folder = "SkippingRemotes"
-- The gameplay remotes exist for every player. The admin remote is created
-- by the server only when an authorized player is in the game, so the admin
-- surface is not part of the world a regular client sees.
local classes: { [string]: string } = { Action = "RemoteEvent", Update = "RemoteEvent", Effect = "RemoteEvent" }
Net.Classes = classes
Net.AdminName = "Admin"
local simple = {
	Snapshot = true,
	Auto = true,
	StopTraining = true,
	Rebirth = true,
	EquipBest = true,
	UnequipAll = true,
	Daily = true,
	OfflineClaim = true,
	UnlockAuto = true,
	TutorialRestart = true,
	ShopOpened = true,
}
local identifiers = {
	Stone = true,
	Trail = true,
	Pet = true,
	DeletePet = true,
	RecyclePet = true,
	ClaimPetIndex = true,

	ClaimChallenge = true,
}

function Net.validAction(command: any, value: any, extra: any): boolean
	if typeof(command) ~= "string" or #command > 32 then
		return false
	end
	if simple[command] then
		return value == nil and extra == nil
	end
	if command == "Product" then
		return typeof(value) == "string" and #value > 0 and #value <= 100 and (extra == nil or extra == "Shop")
	elseif command == "CheckoutPrompt" then
		return typeof(value) == "string" and #value == 36 and typeof(extra) == "boolean"
	end
	if command == "PetLock" or command == "ReplacePet" then
		return typeof(value) == "string"
			and #value > 0
			and #value <= 100
			and (
				if command == "PetLock"
					then typeof(extra) == "boolean"
					else typeof(extra) == "string" and #extra > 0 and #extra <= 100
			)
	end
	if identifiers[command] then
		return typeof(value) == "string" and #value <= 100 and extra == nil
	end
	if command == "MutatePet" then
		return typeof(value) == "string"
			and #value > 0
			and #value <= 100
			and typeof(extra) == "number"
			and extra == extra
			and extra >= 0
			and extra <= 1e9
			and extra % 1 == 0
	end
	if command == "FusePets" then
		if
			typeof(value) ~= "number"
			or value ~= value
			or value < 0
			or value > 1e9
			or value % 1 ~= 0
			or typeof(extra) ~= "table"
		then
			return false
		end
		local count = 0
		for key, uid in extra do
			count += 1
			if
				count > 5
				or typeof(key) ~= "number"
				or key % 1 ~= 0
				or key < 1
				or key > 5
				or typeof(uid) ~= "string"
				or #uid == 0
				or #uid > 100
			then
				return false
			end
		end
		return count >= 1 and count == #extra
	end
	if command == "TravelWorld" then
		return (value == 1 or value == 2 or value == 3) and extra == nil
	end
	if command == "Throw" or command == "KickCancel" then
		local id = typeof(value) == "number" and value >= 1 and value <= 1e9 and value % 1 == 0
		if extra ~= nil then
			return command == "Throw" and extra == true and id
		end
		return value == nil or id
	end
	if command == "KickRelease" then
		return typeof(value) == "string"
			and #value > 0
			and #value <= 64
			and typeof(extra) == "number"
			and extra == extra
			and math.abs(extra) < math.huge
	end
	if command == "TrainingBoost" then
		return typeof(value) == "number"
			and value >= 1
			and value < 2147483647
			and value % 1 == 0
			and typeof(extra) == "number"
			and extra >= 0
			and extra <= 10000000
			and extra % 1 == 0
	end
	if command == "Hatch" then
		return typeof(value) == "string" and #value <= 100 and (extra == nil or extra == 1 or extra == 3)
	end
	if command == "Gift" then
		return typeof(value) == "number" and value >= 1 and value <= 6 and value % 1 == 0 and extra == nil
	end
	if command == "NoticeSeen" then
		return (value == "Training" or value == "Rebirth" or value == "Ball" or value == "Trail")
			and typeof(extra) == "number"
			and extra == extra
			and extra >= 0
			and extra < math.huge
	end
	if command == "Setting" then
		if value == "sound" or value == "music" then
			return typeof(extra) == "number" and extra == extra and math.abs(extra) < math.huge
		end
		return (value == "shake" or value == "effects" or value == "upgradeNotices") and typeof(extra) == "boolean"
	end
	return false
end

function Net.server(): Folder
	local storage = game:GetService("ReplicatedStorage")
	assert(not storage:FindFirstChild(Net.Folder), "Duplicate gameplay bootstrap")
	local folder = Instance.new("Folder")
	folder.Name = Net.Folder
	for name, class in Net.Classes do
		local remote = Instance.new(class)
		remote.Name, remote.Parent = name, folder
	end
	folder.Parent = storage
	return folder
end

-- The admin remote belongs to the server and appears with the first
-- authorized player. Calling it twice returns the same remote.
function Net.admin(folder: Folder): RemoteFunction
	local existing = folder:FindFirstChild(Net.AdminName)
	if existing then
		assert(existing:IsA("RemoteFunction"), "The admin remote has the wrong class")
		return existing
	end
	local remote = Instance.new("RemoteFunction")
	remote.Name = Net.AdminName
	remote.Parent = folder
	return remote
end

-- The client waits for the admin remote: the server creates it when an
-- authorized player enters, so it can still be on its way.
function Net.adminClient(folder: Folder, timeout: number?): RemoteFunction?
	local node = folder:WaitForChild(Net.AdminName, timeout or 5)
	if node and node:IsA("RemoteFunction") then
		return node
	end
	return nil
end

function Net.client(): Folder
	local folder = game:GetService("ReplicatedStorage"):WaitForChild(Net.Folder, 60)
	assert(folder and folder:IsA("Folder"), "Gameplay remotes unavailable after 60 seconds")
	return folder
end

return Net
