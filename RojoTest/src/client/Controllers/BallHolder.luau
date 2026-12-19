--!strict
-- The ball in the player's hand and the practice ball on the training lane, both the same size.
-- Both are rebuilt only when the equipped stone changes, and their
-- transparency is written only when the visibility actually changes.
local BallVisuals = require(game.ReplicatedStorage.Shared.BallVisuals)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)

local Holder = {}
local gripOffset = CFrame.new(0, -0.4, -0.2)

function Holder.grip(character: Model?): CFrame?
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	return if hand and hand:IsA("BasePart") then hand.CFrame * gripOffset else nil
end

export type Handle = {
	setStone: (string, number?) -> (),
	setPractice: (string?, number?) -> (),
	held: () -> Model,
	practice: () -> Model?,
	showHeld: (boolean) -> (),
	showPractice: (boolean) -> (),
	destroy: () -> (),
}

function Holder.mount(): Handle
	local held = BallVisuals.create("Pebble", Config.ballDiameter(1))
	held.Name = "HeldBall"
	held.Parent = workspace
	local heldId = "Pebble"
	local heldWorld = 1
	local heldVisible: boolean? = nil
	local practice: Model? = nil
	local practiceWorld = 1
	local practiceVisible: boolean? = nil

	local function showHeld(visible: boolean)
		if heldVisible == visible then
			return
		end
		heldVisible = visible
		BallVisuals.visible(held, visible)
	end

	local function showPractice(visible: boolean)
		if practiceVisible == visible or not practice then
			return
		end
		practiceVisible = visible
		BallVisuals.visible(practice, visible)
	end

	return {
		setStone = function(id: string, world: number?)
			local designWorld = if world == 2 then 2 else 1
			if heldId == id and heldWorld == designWorld then
				return
			end
			held:Destroy()
			held = BallVisuals.create(id, Config.ballDiameter(designWorld), designWorld)
			held.Name = "HeldBall"
			held.Parent = workspace
			heldId = id
			heldWorld = designWorld
			heldVisible = nil
		end,
		setPractice = function(id: string?, world: number?)
			if id == nil then
				if practice then
					practice:Destroy()
				end
				practice = nil
				practiceVisible = nil
				return
			end
			local designWorld = if world == 2 then 2 else 1
			if practice and practiceWorld == designWorld and practice:GetAttribute("BallId") == id then
				return
			end
			if practice then
				practice:Destroy()
			end
			local created = BallVisuals.create(id, Config.ballDiameter(designWorld), designWorld)
			created.Name = "PracticeBall"
			created.Parent = workspace
			practice = created
			practiceWorld = designWorld
			practiceVisible = nil
		end,
		held = function(): Model
			return held
		end,
		practice = function(): Model?
			return practice
		end,
		showHeld = showHeld,
		showPractice = showPractice,
		destroy = function()
			held:Destroy()
			if practice then
				practice:Destroy()
			end
		end,
	}
end

return Holder
