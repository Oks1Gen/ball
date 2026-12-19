--!strict
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LoadingConfig = require(script.Config)
local player = Players.LocalPlayer
local SpawnReadiness = require(script.SpawnReadiness)
task.spawn(SpawnReadiness.start)
player:SetAttribute("MapIntroActive", true)

local playerGui = player:WaitForChild("PlayerGui")
local screen = Instance.new("ScreenGui")
screen.Name = "MapIntro"
screen.IgnoreGuiInset = true
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ResetOnSpawn = false
screen.DisplayOrder = 10000
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Immediate cover and skip, even before packages replicate.
local cover = Instance.new("TextButton")
cover.Name = "SkipAnywhere"
cover.Size = UDim2.fromScale(1, 1)
cover.BackgroundColor3 = LoadingConfig.Colors.Bottom
cover.BorderSizePixel = 0
cover.Text = ""
cover.AutoButtonColor = false
cover.Modal = true
cover.ZIndex = 10
cover.Parent = screen
screen.Parent = playerGui
ReplicatedFirst:RemoveDefaultLoadingScreen()

local hidden: { [ScreenGui]: boolean } = {}
local connections: { RBXScriptConnection } = {}
local coreStates: { [Enum.CoreGuiType]: boolean } = {}
local finished = false
local view: any = nil
local function hideGui(gui: Instance)
	if not gui:IsA("ScreenGui") or gui == screen or hidden[gui] ~= nil then
		return
	end
	hidden[gui] = gui.Enabled
	gui.Enabled = false
	table.insert(
		connections,
		gui:GetPropertyChangedSignal("Enabled"):Connect(function()
			if gui.Enabled then
				hidden[gui] = true
				gui.Enabled = false
			end
		end)
	)
end
for _, gui in playerGui:GetChildren() do
	hideGui(gui)
end
table.insert(connections, playerGui.ChildAdded:Connect(hideGui))
for _, kind in
	{ Enum.CoreGuiType.Backpack, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Chat, Enum.CoreGuiType.Health }
do
	pcall(function()
		coreStates[kind] = StarterGui:GetCoreGuiEnabled(kind)
		StarterGui:SetCoreGuiEnabled(kind, false)
	end)
end
ContextActionService:BindActionAtPriority(
	"MapIntroMovement",
	function()
		return Enum.ContextActionResult.Sink
	end,
	false,
	3000,
	Enum.PlayerActions.CharacterForward,
	Enum.PlayerActions.CharacterBackward,
	Enum.PlayerActions.CharacterLeft,
	Enum.PlayerActions.CharacterRight,
	Enum.PlayerActions.CharacterJump
)

local skipRequested = false
local function cleanup()
	if finished then
		return
	end
	finished = true
	ContextActionService:UnbindAction("MapIntroMovement")
	for _, connection in connections do
		connection:Disconnect()
	end
	if view then
		view.destroy()
	end
	screen:Destroy()
	for gui, enabled in hidden do
		if gui.Parent then
			gui.Enabled = enabled
		end
	end
	for kind, enabled in coreStates do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(kind, enabled)
		end)
	end
	-- Welcome Back / Daily continue to use this lifecycle signal.
	player:SetAttribute("MapIntroActive", false)
end
table.insert(
	connections,
	UserInputService.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if skipRequested or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
			return
		end
		skipRequested = true
		if view and not SpawnReadiness.isReady() then
			view.waiting(true)
		end
	end)
)

-- Preloading can warm the initial UI while the spawn is being confirmed.
-- Optional downloads must not hold input or the whole screen after SpawnReady.
task.spawn(function()
	local function cancelled(): boolean
		return finished or skipRequested
	end
	local result = table.pack(xpcall(function()
		local Preloader = require(script.AssetPreloader)
		local packages = Preloader.waitFor(game:GetService("ReplicatedStorage"), "Packages", cancelled)
		if not packages then
			return
		end
		-- The view requires these modules itself. Wait here so mounting cannot
		-- resume against a screen already removed by the readiness path.
		for _, name in { "React", "ReactRoblox", "Ripple" } do
			if not Preloader.waitFor(packages, name, cancelled) then
				return
			end
		end
		if cancelled() then
			return
		end
		local mounted = require(script.View).mount(screen)
		if finished then
			mounted.destroy()
			return
		end
		view = mounted
		cover.BackgroundTransparency = 1
		if skipRequested then
			mounted.waiting(true)
			return
		end
		local entries = Preloader.collect(player, LoadingConfig.Icon, cancelled)
		if cancelled() then
			Preloader.destroy(entries)
			return
		end
		Preloader.load(entries, cancelled, function(loaded: number, total: number, failed: number)
			if not cancelled() then
				mounted.update(loaded, total, failed)
			end
		end)
		if not cancelled() and not SpawnReadiness.isReady() then
			mounted.waiting()
		end
	end, debug.traceback))
	if not result[1] and not cancelled() then
		warn("Optional loading view or assets unavailable: " .. tostring(result[2]))
	end
end)

while not SpawnReadiness.isReady() do
	RunService.Heartbeat:Wait()
end
if view and not skipRequested then
	view.finish()
	task.wait(LoadingConfig.FadeTime)
end
cleanup()
