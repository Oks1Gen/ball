--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local Shared = game.ReplicatedStorage.Shared
local Course = require(Shared.Core.CourseProgress)
local Refs = require(Shared.WorldRefs)
local Worlds = require(Shared.Worlds)
local React = require(game.ReplicatedStorage.Packages.React)
local ReactRoblox = require(game.ReplicatedStorage.Packages.ReactRoblox)
local Style = require(script.Parent.Parent.UiStyle)
local Kit = require(script.Parent.HudKit)

local e = React.createElement
local View = {}
local art = { "rbxassetid://134218720041114", "rbxassetid://72479154074171", "rbxassetid://130456046257826" }
local colors = { P.Leaf, P.Trench, P.Void }
local width, height, gap = 696, 144, 15
View.Width = width + 48
View.Height = 36 + height * #Worlds + gap * (#Worlds - 1) + 22

local function label(value: string, size: number, right: boolean)
	return e("TextLabel", {
		Position = UDim2.fromOffset(if right then 350 else 18, 9),
		Size = UDim2.fromOffset(if right then 328 else 322, 48),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		Text = value,
		TextSize = size,
		TextColor3 = Style.Text,
		TextXAlignment = if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, {
		Outline = e("UIStroke", {
			Color = Style.Ink,
			Thickness = if right then 2.5 else 3.5,
			LineJoinMode = Enum.LineJoinMode.Round,
		}),
	})
end

local function Card(props: any)
	local ref = React.useRef(nil :: Frame?)
	local current = props.current
	local index = props.index
	local locked = props.lockText ~= nil
	local enabled = not current and not locked
	local labelText = if current
		then "YOU ARE HERE"
		else props.lockText or (if props.primary then "Enter" else "Teleport")
	local tint = if current then P.Blue elseif enabled then P.Lime else P.Steel
	local buttonWidth = if current then 232 elseif locked then 350 else 177
	React.useEffect(function(): (() -> ())?
		local holder = ref.current
		if not holder then
			return nil
		end
		local button = Kit.button(holder, "Travel", labelText, 0, 0, buttonWidth, 49, tint, 25, function()
			if enabled then
				props.send("TravelWorld", index)
			end
		end)
		button.Selectable = enabled
		button.Active = enabled
		return function()
			holder:ClearAllChildren()
		end
	end, { current, labelText, enabled })
	return e("ImageLabel", {
		Name = "World" .. index,
		LayoutOrder = index,
		Size = UDim2.fromOffset(width, height),
		BorderSizePixel = 0,
		BackgroundColor3 = colors[index],
		Image = art[index] or "",
		ScaleType = Enum.ScaleType.Crop,
	}, {
		Corner = e("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Outline = e("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = if props.primary then P.Foam elseif current then P.Ice else Style.Ink,
			Thickness = 3.5,
		}),
		Shade = e("Frame", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundColor3 = Style.Ink,
			ZIndex = 2,
		}, {
			Corner = e("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Gradient = e("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.14),
					NumberSequenceKeypoint.new(0.34, 0.92),
					NumberSequenceKeypoint.new(0.74, 1),
					NumberSequenceKeypoint.new(1, 0.77),
				}),
			}),
		}),
		Index = label("World " .. index, 38, false),
		WorldName = label(Worlds[index].name, 32, true),
		Action = e("Frame", {
			ref = ref,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -17, 1, -16),
			Size = UDim2.fromOffset(buttonWidth, 49),
			BackgroundTransparency = 1,
			ZIndex = 4,
		}),
	})
end

function View.mount(modal: Frame, context: any): () -> ()
	local container = Instance.new("Frame")
	container.Name = "WorldCards"
	container.BackgroundTransparency = 1
	container.Position = UDim2.fromOffset(24, 36)
	container.Size = UDim2.fromOffset(width, height * #Worlds + gap * (#Worlds - 1))
	container.Parent = modal
	local root = ReactRoblox.createRoot(container)
	modal.Destroying:Connect(function()
		root:unmount()
	end)
	local priorWorld: number?
	local priorForward: number?
	local priorFootball: string?
	local priorOcean: string?
	return function()
		local snapshot = context.snapshot()
		if not snapshot then
			return
		end
		local data = snapshot.data
		local zone = Refs.portalZone(Refs.world(data.world))
		local entrance = zone and zone:GetAttribute("PortalDestination")
		local forward = if typeof(entrance) == "number" then entrance else nil
		local function lockText(destination: number): string?
			if forward and destination > data.world and destination ~= forward then
				return "Via " .. Worlds[destination - 1].name
			end
			if Course.canTravel(data, destination) then
				return nil
			end
			local world = destination - 1
			local percent = math.floor((Course.fraction(data, world) or 0) * 100)
			return Worlds[world].name .. " • " .. percent .. "%"
		end
		local football, ocean = lockText(2), lockText(3)
		if
			priorWorld == data.world
			and priorForward == forward
			and priorFootball == football
			and priorOcean == ocean
		then
			return
		end
		priorWorld, priorForward, priorFootball, priorOcean = data.world, forward, football, ocean
		local cards = {
			Layout = e("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }),
		}
		for index in ipairs(Worlds) do
			cards["World" .. index] = e(Card, {
				index = index,
				current = data.world == index,
				primary = index == forward,
				lockText = if index == 2 then football elseif index == 3 then ocean else nil,
				send = context.send,
			})
		end
		root:render(e(React.Fragment, nil, cards))
	end
end

return View
