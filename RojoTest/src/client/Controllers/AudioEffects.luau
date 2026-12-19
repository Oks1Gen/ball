--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- Client sound and short lived world effects.
-- The music and the effect bus live here so the render loop only writes a
-- volume when the setting actually changed.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TextService = game:GetService("TextService")
local Ripple = require(game.ReplicatedStorage.Packages.Ripple)
local Motion = require(game.ReplicatedStorage.Shared.UiMotion)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Kit = require(script.Parent.HudKit)
local ZoneSound = require(game.ReplicatedStorage.Shared.ZoneTransitionSound)
local LevelSound = require(game.ReplicatedStorage.Shared.LevelUpSound)
local SuperKickSound = require(script.Parent.Parent.SuperKickSound)

local Effects = {}
local yellow = P.Gold
local IMPACT_SOUNDS = {
	None = { asset = "action_jump_land.mp3", speed = 1.1, volume = 0.13 },
	White = { asset = "action_jump.mp3", speed = 0.8, volume = 0.12 },
	Red = { asset = "impact_explosion_03.mp3", speed = 1.65, volume = 0.18 },
	Blue = { asset = "volume_slider.ogg", speed = 1.85, volume = 0.16 },
	Purple = { asset = "volume_slider.ogg", speed = 0.7, volume = 0.16 },
	Rainbow = { asset = "volume_slider.ogg", speed = 1.35, volume = 0.13 },
	Tidal = { asset = "impact_water.mp3", speed = 1.15, volume = 0.2 },
	Electric = { asset = "impact_explosion_03.mp3", speed = 2.6, volume = 0.14 },
	Earthquake = { asset = "impact_explosion_03.mp3", speed = 0.62, volume = 0.22 },
	Cosmic = { asset = "volume_slider.ogg", speed = 1.6, volume = 0.13 },
	Divine = { asset = "volume_slider.ogg", speed = 1.05, volume = 0.14 },
}

export type Context = {
	canvas: Frame,
	distanceLabel: TextLabel?,
	effectsFolder: Folder,
	snapshot: () -> any?,
	panelOpen: () -> boolean,
}

export type Handle = {
	playSound: (string, number?, number?) -> (),
	playCinematicSound: (string, number, number) -> Sound?,
	duckMusic: (number) -> (),
	bounce: (Vector3, string, number, number, BasePart?) -> (),
	trailLaunch: (BasePart, boolean) -> (),
	ripple: (Vector3, Color3?, number?) -> (),
	floatingGain: (number, number?) -> (),
	zoneTransition: (any) -> (),
	applyVolumes: (number, number) -> (),
	destroy: () -> (),
}

function Effects.mount(context: Context): Handle
	local canvas = context.canvas
	local alive = true
	local lastImpact = -math.huge
	local activeImpacts = 0
	local impactAudio = Instance.new("Folder")
	impactAudio.Name = "TrailImpactAudio"
	impactAudio.Parent = context.effectsFolder
	local musicGroup = Instance.new("SoundGroup")
	musicGroup.Name = "SkippingMusic"
	musicGroup.Parent = SoundService
	local effectsGroup = Instance.new("SoundGroup")
	effectsGroup.Name = "SkippingSounds"
	effectsGroup.Parent = SoundService
	local music = Instance.new("Sound")
	music.Name = "PlayfulTropicalHouse"
	music.SoundId = Config.Music
	local musicLevel = 0.12
	music.Volume = musicLevel
	music.Looped = true
	music.SoundGroup = musicGroup
	music.Parent = SoundService
	music:Play()

	local function startSound(id: string, volume: number?, speed: number?): Sound?
		local snapshot = context.snapshot()
		if snapshot and snapshot.data.settings.sound == 0 then
			return nil
		end
		local sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Volume = volume or 0.3
		sound.PlaybackSpeed = speed or 1
		sound.SoundGroup = effectsGroup
		sound.Parent = SoundService
		sound:Play()
		Debris:AddItem(sound, 3)
		return sound
	end
	local function playSound(id: string, volume: number?, speed: number?)
		startSound(id, volume, speed)
	end

	-- Warm notification audio without delaying the HUD or creating overlapping sounds.
	local notificationSounds = require(game.ReplicatedStorage.Shared.NotificationSounds)
	local notificationAudio = Instance.new("Folder")
	notificationAudio.Name = "NotificationAudio"
	notificationAudio.Parent = context.effectsFolder
	local preload = {}
	local zoneAudio = Instance.new("Sound")
	zoneAudio.Name = "ZoneTransitionPreload"
	zoneAudio.SoundId = ZoneSound.id
	zoneAudio.Volume = 0
	zoneAudio.Parent = notificationAudio
	table.insert(preload, zoneAudio)
	local levelAudio = Instance.new("Sound")
	levelAudio.Name = "LevelUpPreload"
	levelAudio.SoundId = LevelSound.id
	levelAudio.Volume = 0
	levelAudio.Parent = notificationAudio
	table.insert(preload, levelAudio)
	for role, entry in notificationSounds do
		local sound = Instance.new("Sound")
		sound.Name = "Notification" .. role
		sound.SoundId = entry.id
		sound.Volume = 0
		sound.Parent = notificationAudio
		table.insert(preload, sound)
	end
	for _, id in SuperKickSound.Assets do
		local sound = Instance.new("Sound")
		sound.Name = "SuperKickPreload"
		sound.SoundId, sound.Volume, sound.Parent = id, 0, notificationAudio
		table.insert(preload, sound)
	end
	table.insert(preload, SuperKickSound.prepare(notificationAudio, effectsGroup, musicGroup))
	task.spawn(function()
		local ok, reason = pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(preload)
		end)
		if not ok and alive then
			warn("Notification audio preload failed: " .. tostring(reason))
		end
	end)

	local function setupSpatial(sound: Sound)
		sound.SoundGroup = effectsGroup
		sound.RollOffMinDistance, sound.RollOffMaxDistance = 8, 85
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
	end

	local function trailLaunch(ball: BasePart, super: boolean)
		local camera = workspace.CurrentCamera
		if
			not alive
			or effectsGroup.Volume <= 0
			or (camera and (camera.CFrame.Position - ball.Position).Magnitude > 85)
		then
			return
		end
		local sound = Instance.new("Sound")
		sound.Name = "TrailLaunchWhoosh"
		sound.SoundId = ZoneSound.id
		sound.Volume = if super then 0.28 else 0.16
		sound.PlaybackSpeed = if super then 1.30 else 1.0
		setupSpatial(sound)
		sound.Parent = ball
		sound:Play()
		Debris:AddItem(sound, 1.2)
	end

	local function bounce(position: Vector3, trailId: string, contact: number, intensity: number, ball: BasePart?)
		local snapshot = context.snapshot()
		local camera = workspace.CurrentCamera
		if
			not alive
			or (snapshot and snapshot.data.settings.sound == 0)
			or (camera and (camera.CFrame.Position - position).Magnitude > 100)
			or os.clock() - lastImpact < 0.045
			or activeImpacts >= 8
		then
			return
		end
		lastImpact = os.clock()
		local profile = IMPACT_SOUNDS[trailId] or IMPACT_SOUNDS.None
		local strength = math.clamp((1 - (contact - 1) / 8) * (0.75 + intensity * 0.4), 0.25, 1.2)
		local source: Instance
		if ball and ball.Parent then
			local attachment = Instance.new("Attachment")
			attachment.Parent = ball
			source = attachment
		else
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
			part.Transparency = 1
			part.Size = Vector3.one * 0.1
			part.Position = position
			part.Parent = impactAudio
			source = part
		end
		source.Name = "TrailImpactSound"
		source:SetAttribute("TrailStyle", trailId)
		activeImpacts += 1
		source.Destroying:Once(function()
			activeImpacts -= 1
		end)
		Debris:AddItem(source, 1.1)
		local function note(speed: number)
			if not alive or not source.Parent then
				return
			end
			local sound = Instance.new("Sound")
			sound.Name = trailId .. "Impact"
			sound.SoundId = "rbxasset://sounds/" .. profile.asset
			sound.Volume = profile.volume * strength * 2
			sound.PlaybackSpeed = speed
			setupSpatial(sound)
			sound.Parent = source
			if trailId == "Red" or trailId == "White" or trailId == "Earthquake" or trailId == "Electric" then
				local heavy = trailId == "Red" or trailId == "Earthquake"
				local equalizer = Instance.new("EqualizerSoundEffect")
				equalizer.LowGain = heavy and (trailId == "Earthquake" and 6 or 2) or -15
				equalizer.HighGain = heavy and -10 or (trailId == "Electric" and 6 or 2)
				equalizer.Parent = sound
			elseif trailId == "Purple" or trailId == "Cosmic" or trailId == "Divine" then
				local echo = Instance.new("EchoSoundEffect")
				echo.Delay, echo.Feedback, echo.WetLevel = 0.09, 0.2, -12
				echo.Parent = sound
			end
			sound:Play()
			task.delay(trailId == "White" and 0.12 or 0.3, function()
				if sound.Parent then
					TweenService:Create(sound, TweenInfo.new(0.12), { Volume = 0 }):Play()
				end
			end)
		end
		note(profile.speed * (1 + (contact % 3 - 1) * 0.035))
		if trailId == "Rainbow" or trailId == "Divine" or trailId == "Cosmic" then
			task.delay(0.075, function()
				note(profile.speed * (trailId == "Divine" and 1.5 or 1.25))
			end)
		end
	end

	local function makePart(name: string, size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = context.effectsFolder
		return p
	end

	local function ripple(pos: Vector3, color: Color3?, splashScale: number?)
		local snapshot = context.snapshot()
		if snapshot and not snapshot.data.settings.effects then
			return
		end
		splashScale = splashScale or 1
		local p = makePart("Splash", Vector3.new(0.1, 1, 1), color or P.Ice)
		p.Shape = Enum.PartType.Cylinder
		p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
		p.Transparency = 0.4
		TweenService:Create(
			p,
			TweenInfo.new(0.5),
			{ Size = Vector3.new(0.02, 7 * (splashScale or 1), 7 * (splashScale or 1)), Transparency = 1 }
		):Play()
		Debris:AddItem(p, 0.6)
	end

	local gains: { CanvasGroup } = {}
	local gainCleanup: { [CanvasGroup]: () -> () } = {}
	local function clearGains()
		while #gains > 0 do
			gainCleanup[gains[1]]()
		end
	end
	local gui = canvas:FindFirstAncestorOfClass("ScreenGui")
	local reducedConnection = if gui
		then gui:GetAttributeChangedSignal("ReducedMotion"):Connect(function()
			if Motion.reduced(canvas) then
				clearGains()
			end
		end)
		else nil
	local canvasConnection = canvas.Destroying:Connect(clearGains)

	local function floatingGain(gain: number, boosted: number?)
		if not alive or context.panelOpen() then
			return
		end
		-- Measure the actual number: centred text in a fixed box left a large
		-- variable gap after the icon, especially for short rewards.
		local caption = "+" .. Config.format(gain) .. (if boosted then " ×" .. tostring(boosted) else "")
		local textWidth = math.ceil(
			TextService:GetTextSize(caption, 54, Enum.Font.GothamBlack, Vector2.new(2000, 78)).X
		) + 4
		local width = 66 + textWidth
		local group = Instance.new("CanvasGroup")
		group.Name = "SkillGain"
		group.AnchorPoint = Vector2.new(0.5, 0.5)
		local start = UDim2.new(0.5, math.random(-85, 85), 0.52, 0)
		group.Position = start
		-- Padding keeps the outline and tilted artwork inside the composited canvas.
		group.Size = UDim2.fromOffset(width + 64, 142)
		group.BackgroundTransparency = 1
		group.Active = false
		group.Interactable = false
		group.ZIndex = 25
		local content = Kit.frame(group, "Content", 32, 32, width, 78)
		content.BackgroundTransparency = 1
		Kit.icon(content, "Skill", 0, 3, 72, 72)
		local label =
			Kit.text(content, "Amount", caption, 66, 0, textWidth, 78, 54, if boosted then P.Lilac else yellow)
		label.TextXAlignment = Enum.TextXAlignment.Left
		local scale = Instance.new("UIScale")
		scale.Parent = group
		local snapshot = context.snapshot()
		local reduced = Motion.reduced(canvas) or (snapshot ~= nil and snapshot.data.settings.effects == false)
		scale.Scale = if reduced then 1 else 0.35
		group.Parent = canvas
		if #gains >= 8 then
			gainCleanup[gains[1]]()
		end
		table.insert(gains, group)
		local progress = Ripple.createMotion(0, { start = true })
		local changed: (() -> ())? = nil
		local completed: (() -> ())? = nil
		local destroying: RBXScriptConnection? = nil
		local cleaned = false
		local function cleanup()
			if cleaned then
				return
			end
			cleaned = true
			if changed then
				changed()
			end
			if completed then
				completed()
			end
			if destroying then
				destroying:Disconnect()
			end
			progress:destroy()
			gainCleanup[group] = nil
			local index = table.find(gains, group)
			if index then
				table.remove(gains, index)
			end
			group:Destroy()
		end
		gainCleanup[group] = cleanup
		destroying = group.Destroying:Connect(cleanup)
		local direction = if math.random() < 0.5 then -1 else 1
		changed = progress:onChange(function(value: number)
			if context.panelOpen() then
				cleanup()
				return
			end
			if reduced then
				return -- Keep reward feedback static when effects are disabled.
			end
			local elapsed = value * 1.1
			if elapsed < 0.16 then
				scale.Scale = 0.35 + 0.83 * (1 - (1 - elapsed / 0.16) ^ 4)
			else
				local settle = elapsed - 0.16
				scale.Scale = 1 + 0.18 * math.exp(-10 * settle) * math.cos(18 * settle)
			end
			group.Position = start
				+ UDim2.fromOffset(direction * 24 * math.sin(value * math.pi / 2), -110 * (1 - (1 - value) ^ 2))
			group.Rotation = direction * 10 * math.exp(-6 * elapsed) * math.cos(12 * elapsed)
			-- One opacity for text, UIStroke and energy artwork: nothing lingers.
			group.GroupTransparency = math.clamp((value - 0.64) / 0.36, 0, 1)
		end)
		completed = progress:onComplete(cleanup)
		progress:tween(1, { duration = if reduced then 0.8 else 1.1, easing = "linear" })
	end

	local zoneLabel: TextLabel? = nil
	local zoneToken = 0
	local function zoneTransition(crossing: any)
		zoneToken += 1
		local token = zoneToken
		if zoneLabel then
			zoneLabel:Destroy()
		end
		local label = Instance.new("TextLabel")
		label.Name = "ZoneTransition"
		label.AnchorPoint = Vector2.new(0.5, 0)
		local top = 148
		local distanceLabel = context.distanceLabel
		if distanceLabel then
			local scale = canvas.AbsoluteSize.Y / math.max(1, canvas.Size.Y.Offset)
			top = (distanceLabel.AbsolutePosition.Y + distanceLabel.AbsoluteSize.Y - canvas.AbsolutePosition.Y)
					/ math.max(0.001, scale)
				+ 8
		end
		label.Position = UDim2.new(0.5, 0, 0, top)
		label.Size = UDim2.new(1, -24, 0, 42)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextSize = 28
		label.TextScaled = false
		label.TextColor3 = yellow
		label.TextStrokeColor3 = P.Midnight
		label.TextStrokeTransparency = 0
		label.Text = crossing.name .. "  ·  ×" .. string.format("%.1f", crossing.multiplier) .. " WINS"
		label.ZIndex = 30
		label.Parent = canvas
		zoneLabel = label
		playSound(ZoneSound.id, ZoneSound.volume, 1 + (crossing.zone - 2) * 0.035)
		task.delay(0.65, function()
			if not alive or zoneToken ~= token then
				return
			end
			TweenService:Create(label, TweenInfo.new(0.25), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end)
		Debris:AddItem(label, 1)
	end

	return {
		playSound = playSound,
		playCinematicSound = startSound,
		duckMusic = function(factor)
			music.Volume = musicLevel * factor
		end,
		bounce = bounce,
		trailLaunch = trailLaunch,
		ripple = ripple,
		floatingGain = floatingGain,
		zoneTransition = zoneTransition,
		applyVolumes = function(sound: number, musicVolume: number)
			effectsGroup.Volume = sound
			musicGroup.Volume = musicVolume
		end,
		destroy = function()
			alive = false
			clearGains()
			canvasConnection:Disconnect()
			if reducedConnection then
				reducedConnection:Disconnect()
			end
			if zoneLabel then
				zoneLabel:Destroy()
			end
			impactAudio:Destroy()
			notificationAudio:Destroy()
			music:Stop()
			music:Destroy()
			musicGroup:Destroy()
			effectsGroup:Destroy()
		end,
	}
end

return Effects
