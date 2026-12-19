--!nonstrict
-- Optional owner-only segment of FlightVisuals. No input, server requests,
-- scoring or independent render loop. The original chase owns the camera.
local Lighting = game:GetService("Lighting")
local SuperKick = require(game.ReplicatedStorage.Shared.Core.SuperKick)
local buildStage = require(script.Stage)

local Striker = { prepare = require(script.Rig).prepare }
local Reveal = require(script.Parent.SuperKickReveal)
local reported = false

local function release(state)
	if state.released then
		return
	end
	state.released = true
	if state.releaseRig then
		state.releaseRig(state.ready)
		state.releaseRig = nil
	end
	for _, item in { state.group, state.gui, state.flash, state.grade, state.lightMap } do
		item:Destroy()
	end
	for _, resource in state.plates do
		resource:Destroy()
	end
	table.clear(state.plates)
end

local function report(reason)
	if reported then
		return
	end
	reported = true
	warn("Striker10 unavailable, using the standard super kick:", reason)
end

function Striker.new(info, character, playerGui, ball, camera)
	local state = {
		group = Instance.new("Folder"),
		plates = {},
		loading = true,
		cancelled = false,
		clock = Lighting.ClockTime,
		exposure = Lighting.ExposureCompensation,
		liveBall = ball,
		character = character,
	}
	state.group.Name = "Striker10Awakening"
	local gui = Instance.new("ScreenGui")
	gui.Name = "Striker10Film"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 2001
	state.gui = gui
	state.reveal = Reveal.new(gui)
	local stage
	local showing = false
	local hidden, ballParts = {}, {}
	local ballShown = false
	local pausedBlur = {}

	local function conceal(root)
		if not root then
			return
		end
		for _, part in root:GetDescendants() do
			if part:IsA("BasePart") or part:IsA("Decal") then
				hidden[part] = part.LocalTransparencyModifier
				if root == ball then
					ballParts[part] = hidden[part]
				end
				part.LocalTransparencyModifier = 1
			end
		end
	end

	local function destroy()
		if state.cancelled then
			return
		end
		state.cancelled = true
		gui.Parent = nil
		if showing then
			for part, alpha in hidden do
				if part.Parent then
					part.LocalTransparencyModifier = alpha
				end
			end
			table.clear(hidden)
			table.clear(ballParts)
			for _, effect in pausedBlur do
				if effect.Parent then
					effect.Enabled = true
				end
			end
			table.clear(pausedBlur)
			Lighting.ClockTime = state.clock
			Lighting.ExposureCompensation = state.exposure
		end
		stage = nil
		-- An in-flight CreateMeshPartAsync still owns the editable mesh.
		if not state.loading then
			release(state)
		end
	end

	task.defer(function()
		local ok, result = xpcall(buildStage, debug.traceback, state, info, camera, playerGui)
		state.loading = false
		if state.cancelled then
			release(state)
		elseif ok then
			state.ready = true
			stage = result
		else
			destroy()
			report(result)
		end
	end)

	local function draw(age, position, follow, focus, fov)
		if not showing then
			state.clock, state.exposure = Lighting.ClockTime, Lighting.ExposureCompensation
			showing = true
			-- Keep the portrait sharp even when a panel is still fading out.
			for _, effect in Lighting:GetChildren() do
				if effect:IsA("BlurEffect") and effect.Enabled and effect.Name ~= "SuperKickRevealBlur" then
					table.insert(pausedBlur, effect)
					effect.Enabled = false
				end
			end
			conceal(character)
			conceal(ball)
			local effects = workspace:FindFirstChild("SkippingClientEffects")
			if effects then
				conceal(effects:FindFirstChild("PetFollowers"))
			end
			stage.activate()
		end
		local live = age >= SuperKick.FlightCut and age < info.windup + info.duration + SuperKick.LandingHold
		if live ~= ballShown then
			ballShown = live
			for p, alpha in ballParts do
				if p.Parent then
					p.LocalTransparencyModifier = if live then alpha else 1
				end
			end
		end
		stage.frame(age, position, follow, focus, fov)
	end

	local function frame(age, enabled, position, follow, focus, fov)
		if state.cancelled then
			return false
		end
		-- Do not interrupt a portrait already playing on a slow client.
		if not enabled or (not showing and age >= SuperKick.PortraitStart) then
			destroy()
			return false
		end
		if not stage then
			state.reveal(age, camera.ViewportSize)
			gui.Parent = playerGui
			return false
		end
		local ok, err = xpcall(draw, debug.traceback, age, position, follow, focus, fov)
		if not ok then
			state.ready = false
			destroy()
			report(err)
		end
		return ok
	end
	return {
		frame = frame,
		destroy = destroy,
		failed = function()
			return state.cancelled
		end,
		active = function()
			return showing and not state.cancelled
		end,
	}
end

return Striker
