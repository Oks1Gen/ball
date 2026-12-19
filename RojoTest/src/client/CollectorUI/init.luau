--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
local Players = game:GetService("Players")
local React = require(game.ReplicatedStorage.Packages.React)
local ReactRoblox = require(game.ReplicatedStorage.Packages.ReactRoblox)
local PetPreload = require(script.Parent.Modules.PetPreload)
local MarketplaceCatalog = require(script.Parent.Modules.MarketplaceCatalog)
local U = require(script.Components)
local T = require(script.Theme)
local Screens = require(script.Screens)
local GuiInsets = require(script.Parent.Modules.GuiInsets)
local Motion = require(game.ReplicatedStorage.Shared.UiMotion)
local MotionConfig = require(game.ReplicatedStorage.Shared.UiMotionConfig)
local Presentation = require(script.Parent.Modules.UiPresentation)
local InventoryTabs = require(script.InventoryTabs)
local InventoryWindow = require(script.InventoryWindow)
local PetsWindow = require(script.PetsWindow)
local PetControls = require(script.PetControls)
local InventoryPages = require(script.InventoryPages)
local HatchScreen = require(script.HatchScreen)
local e = React.createElement
local UI = {}
-- ReactRoblox mounts the children of an element in the hash order of the
-- props table, so the stacking of the canvas must never depend on the order
-- of the keys: every layer carries its own ZIndex. The dim behind the window
-- stays below the window, the window stays below the tab bar.
local LAYER_BLOCKER = 25
local LAYER_WINDOW = 30
local LAYER_NAVIGATION = 50
local navigation = {
	{ "Shop", "Shop" },
	{ "Pets", "Pets" },
	{ "Rebirth", "Rebirth" },
	{ "Eggs", "Egg" },
	{ "Trails", "Trails" },
	{ "Inventory", "Ball", "Balls" },
	{ "Gifts", "Gifts" },
}
local landscapePhoneSlots: { [string]: number } = {
	Shop = 0,
	Pets = 2,
	Inventory = 3,
	Eggs = 4,
	Trails = 5,
	Rebirth = 6,
	Gifts = 7,
}
-- The windows of the collector are copies of the Settings and Balls panels:
-- a translucent slate plate of a fixed size in the 1280x720 design space of
-- the HUD, with the heading floating over the upper edge, the icon over the
-- left corner and the red cross of the game over the right one.
local WINDOW_WIDTH = 680
local WINDOW_HEIGHT = 470
local WINDOW_MARGIN = MotionConfig.Window.ChromeMargin

type WindowProps = {
	Kind: string,
	Title: string,
	Width: number,
	Height: number,
	DesignScale: number,
	CenterX: number,
	CenterY: number,
	Visible: boolean,
	Reduced: boolean,
	Close: () -> (),
	Settled: () -> (),
	Children: { [string]: any },
	Phone: boolean,
}

local function Window(p: WindowProps)
	local groupRef = React.useRef(nil)
	local animation: any = React.useRef(nil)
	local latest = React.useRef(p)
	latest.current = p
	React.useEffect(function()
		local group = groupRef.current
		if not group then
			return function() end
		end
		animation.current = Motion.window(group, 1, function()
			return latest.current.Reduced
		end)
		return function()
			animation.current.destroy()
			animation.current = nil
		end
	end, {})
	React.useEffect(function()
		if animation.current then
			animation.current.setOpen(p.Visible, function()
				if not latest.current.Visible then
					latest.current.Settled()
				end
			end)
		end
	end, { p.Visible, p.Reduced })
	local w, h = p.Width, p.Height
	local iconSize = p.Phone and 64 or 100
	local closeSize = p.Phone and 44 or 60
	local margin = WINDOW_MARGIN
	local chrome = {
		Icon = e(U.Icon, {
			-- The corner icon of the reference panels: it hangs over the top
			-- left corner of the plate.
			Kind = p.Kind == "Eggs" and "Egg" or p.Kind,
			Position = UDim2.fromOffset(WINDOW_MARGIN, WINDOW_MARGIN),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(iconSize, iconSize),
			ZIndex = 20,
		}),
		Title = e(U.Label, {
			Name = "Title",
			Text = p.Title,
			-- The heading of the reference panels stands half above the upper
			-- edge of the plate and keeps the corners clear for the icon and
			-- the cross.
			Position = UDim2.fromOffset(WINDOW_MARGIN + (p.Phone and 64 or 85), WINDOW_MARGIN - (p.Phone and 38 or 50)),
			Size = UDim2.fromOffset(w - (p.Phone and 128 or 170), p.Phone and 44 or 66),
			TextSize = p.Phone and 34 or T.TitleSize,
			Scaled = true,
			MinTextSize = T.TitleMin,
			MaxTextSize = p.Phone and 34 or T.TitleSize,
			ZIndex = 20,
		}),
		Close = e(U.CloseButton, {
			-- The cross of the reference panels hangs half above the top right
			-- corner of the plate.
			Position = UDim2.fromOffset(WINDOW_MARGIN + w, WINDOW_MARGIN),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(closeSize, closeSize),
			OnActivated = p.Close,
			ZIndex = 20,
		}),
	}
	-- The plate inside the group carries a margin, so the chrome can hang over
	-- the plate edges without being clipped by the group.
	local frameW, frameH = w + margin * 2, h + margin * 2
	local realW = math.round(frameW * p.DesignScale)
	local realH = math.round(frameH * p.DesignScale)
	return e("CanvasGroup", {
		ref = groupRef,
		Name = "CollectorWindow",
		Size = UDim2.fromOffset(realW, realH),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(math.round(p.CenterX), math.round(p.CenterY)),
		Interactable = p.Visible,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = LAYER_WINDOW,
	}, {
		Design = e("Frame", {
			Name = "Design",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(frameW, frameH),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = LAYER_WINDOW,
		}, {
			-- The design pixels of the reference panels become real ones at
			-- the same factor the HUD board uses.
			Fit = e("UIScale", { Scale = p.DesignScale }),
			Zoom = e("Frame", {
				Name = "Zoom",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(frameW, frameH),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = LAYER_WINDOW,
			}, {
				-- The plate of the reference panels: a translucent slate fill
				-- with a two pixel ink edge and squared corners.
				Shell = e("Frame", {
					Name = "WindowShell",
					Position = UDim2.fromOffset(margin, margin),
					Size = UDim2.fromOffset(w, h),
					BackgroundColor3 = T.Body,
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					ZIndex = 1,
				}, {
					Edge = e("UIStroke", {
						Thickness = T.WindowStroke,
						Color = T.Outline,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					Content = e("Frame", {
						Name = "ScreenContent",
						Position = UDim2.fromOffset(12, p.Phone and 28 or 68),
						Size = UDim2.fromOffset(w - 24, h - (p.Phone and 40 or 80)),
						BackgroundTransparency = 1,
						ZIndex = 10,
					}, p.Children),
				}),
				-- The chrome hangs over the shell: the icon over the top left
				-- corner, the heading over the top edge and the cross over the
				-- top right one. A table of children has to be spread over the
				-- parent: a nested table is not a valid child.
				Icon = chrome.Icon,
				Title = chrome.Title,
				Close = chrome.Close,
			}),
		}),
	})
end

local function Navigation(p)
	local ref = React.useRef(nil)
	local animation: any = React.useRef(nil)
	React.useEffect(function()
		if not ref.current then
			return function() end
		end
		animation.current = Motion.slide(ref.current, "Left")
		animation.current.setHidden(p.Hidden, p.Reduced)
		return function()
			animation.current.destroy()
			animation.current = nil
		end
	end, {})
	React.useEffect(function()
		if animation.current then
			animation.current.setHidden(p.Hidden, p.Reduced)
		end
	end, { p.Hidden, p.Reduced })
	return e(
		"Frame",
		{ Name = "Navigation", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = LAYER_NAVIGATION },
		{
			Slide = e("Frame", {
				ref = ref,
				Name = "Left",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = LAYER_NAVIGATION,
			}, {
				Content = e(
					"Frame",
					{ Position = p.Position, Size = p.Size, BackgroundTransparency = 1, ZIndex = LAYER_NAVIGATION },
					p.Children
				),
			}),
		}
	)
end

type Context = {
	playSound: ((string, number?, number?) -> ())?,
	send: (string, any?, any?) -> (),
	close: (boolean?, (() -> ())?) -> (),
	open: (string) -> (),
	selectEgg: (string) -> (),
}
function UI.mount(context: Context)
	local gui = Instance.new("ScreenGui")
	gui.Name = "CollectorUI"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 30
	GuiInsets.prepare(gui)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer.PlayerGui
	local root = ReactRoblox.createRoot(gui)
	local handle = {
		Destroyed = false,
		Snapshot = nil,
		Active = nil,
		View = nil,
		Exiting = {},
		Serial = 0,
		Pending = nil :: string?,
		EggId = "Common",
		BallId = nil,
		SelectedPet = nil,
		Hidden = false,
		ModalOpen = false,
	}
	local render
	local lastPetSound = 0
	local function petFeedback()
		if context.playSound and os.clock() - lastPetSound >= 0.06 then
			lastPetSound = os.clock()
			context.playSound("rbxasset://sounds/volume_slider.ogg", 0.16, 1.35)
		end
	end
	local function request(command: string, value: any?, extra: any?)
		if handle.Pending then
			return
		end
		if command == "Hatch" and type(value) == "string" and handle.Snapshot then
			PetPreload.egg(handle.Snapshot.data.world or 1, value)
		end
		handle.Pending = command
		handle.PendingAt = os.clock()
		context.send(command, value, extra)
		render()
		local requestAt = handle.PendingAt
		task.delay(5, function()
			if handle.PendingAt == requestAt and handle.Pending then
				handle.Pending = nil
				render()
			end
		end)
	end
	local function App()
		local area, setArea = React.useState(Vector2.zero)
		local inset, setInset = React.useState(Vector2.zero)
		local screenCenter, setScreenCenter = React.useState(Vector2.zero)
		local data = handle.Snapshot and handle.Snapshot.data
		local inventory = handle.Snapshot and handle.Snapshot.inventory
		local activeView = handle.View
		local children = {}
		local function open(name)
			context.open(name)
		end
		local reduced = data and data.settings.effects == false or false
		gui:SetAttribute("ReducedMotion", reduced)
		if area.X > 0 then
			local phone = game:GetService("UserInputService").TouchEnabled and area.Y < 520
			local compact = phone and area.X >= area.Y
			local size = if compact
				then 44
				elseif phone then math.clamp(math.floor(area.Y * 0.1), 44, 88)
				else math.clamp(math.floor(area.Y * 0.095), 52, 104)
			-- Reserve room for both neighbours at full hover during a fast cursor move.
			local gap = phone and not compact and area.Y < 300 and 4
				or math.max(8, math.ceil(size * (MotionConfig.Button.MaximumScale - 1)) + 6)
			local columns = if compact then 4 else 2
			local width = size * columns + gap * (columns - 1)
			local banner = math.max(phone and 44 or 36, math.floor(size * 0.62))
			local captionHeight = math.max(22, math.floor(size * 0.3))
			local progressClearance = math.ceil(size * 0.18)
			local rowGap = 4
			local navItems = {}
			for i, item in navigation do
				local shop = i == 1
				local index = if compact then landscapePhoneSlots[item[1]] else i - 2
				local x = shop and 0 or index % columns * (size + gap)
				local y = if compact
					then math.floor(index / columns) * (size + rowGap)
					elseif shop then 0
					else banner + gap + progressClearance + math.floor(index / columns) * (size + gap)
				local bw, bh = shop and (size * 2 + gap) or size, shop and banner or size
				local artSize = if compact
					then size - 4
					else shop and banner + 12 or size * (if item[1] == "Rebirth" then 0.88 else 1.08)
				navItems[item[1]] = e(U.Button, {
					Name = "Nav" .. item[1],
					Position = UDim2.fromOffset(x, y),
					Size = UDim2.fromOffset(bw, bh),
					Color = T.Colors[item[1]],
					TopColor = if shop then P.Cyan else nil,
					BottomColor = if shop then P.Pink else nil,
					Studs = true,
					Transparency = 0,
					NoShadow = true,
					Attention = item[1] == "Rebirth"
						and handle.Snapshot
						and handle.Snapshot.rebirthReady == true
						and not handle.Hidden
						and not handle.ModalOpen,
					OnActivated = function()
						open(item[1])
					end,
					Children = {
						Progress = item[1] == "Rebirth"
								and e(U.Label, {
									Name = "RebirthPercent",
									Text = tostring(
										if handle.Snapshot and handle.Snapshot.rebirthReady
											then 100
											else math.clamp(
												math.floor(
													((handle.Snapshot and handle.Snapshot.rebirthProgress) or 0) * 100
												),
												0,
												99
											)
									) .. "%",
									TextSize = if compact then 13 else math.max(18, math.floor(size * 0.36)),
									Position = if compact
										then UDim2.fromOffset(2, 0)
										else UDim2.fromOffset(-8, -size * 0.22),
									Size = if compact
										then UDim2.fromOffset(size - 4, 15)
										else UDim2.fromOffset(size + 16, size * 0.48),
									ZIndex = 45,
								})
							or nil,
						Ready = item[1] == "Gifts" and Presentation.readyGifts(handle.Snapshot) > 0 and e(U.Surface, {
							Name = "ReadyGifts",
							Position = if compact then UDim2.new(1, -20, 0, 0) else UDim2.new(1, -22, 0, -6),
							Size = UDim2.fromOffset(24, 24),
							Color = T.Colors.Red,
							Radius = 12,
							Quiet = true,
							NoShadow = true,
							ZIndex = 40,
							Children = {
								Count = e(U.Label, {
									Text = tostring(Presentation.readyGifts(handle.Snapshot)),
									TextSize = 16,
									ZIndex = 45,
								}),
							},
						}) or nil,
						Art = e(U.Icon, {
							Kind = item[2],
							AnchorPoint = not compact and item[1] == "Rebirth" and Vector2.new(0.5, 0.5) or nil,
							Position = if compact
								then UDim2.fromOffset(2, 2)
								elseif item[1] == "Rebirth" then UDim2.fromScale(0.5, 0.42)
								else UDim2.fromOffset(shop and -2 or -size * 0.04, shop and -5 or -size * 0.1),
							Size = UDim2.fromOffset(artSize, artSize),
							ZIndex = 30,
						}),
						Caption = e(U.Label, {
							Text = item[3] or item[1],
							Scaled = true,
							MinTextSize = 11,
							TextSize = shop and math.floor(size * 0.37) or math.max(13, math.floor(size * 0.29)),
							Position = shop and UDim2.fromOffset(banner + 5, 0)
								or UDim2.fromOffset(1, size - captionHeight + 1),
							Size = shop and UDim2.fromOffset(bw - banner - 8, banner)
								or UDim2.fromOffset(size - 2, captionHeight),
							ZIndex = 31,
						}),
					},
				})
			end
			local totalH = if compact then 2 * size + rowGap else banner + progressClearance + 3 * (size + gap)
			-- Roblox's dynamic thumbstick takes the lower portion of the landscape screen.
			local navY = if compact
				then math.clamp(math.floor(area.Y / 3 - totalH - 4), 0, 8)
				elseif phone then (if area.Y < 300 then 0 else 8)
				else math.max(0, math.floor((area.Y - totalH) / 2 - area.Y * 0.1))
			children.Navigation = e(Navigation, {
				Hidden = handle.Hidden or handle.ModalOpen,
				Reduced = reduced,
				Position = UDim2.fromOffset(12, navY),
				Size = UDim2.fromOffset(width, totalH),
				BackgroundTransparency = 1,
				ZIndex = LAYER_NAVIGATION,
				Children = navItems,
			})
		end

		local views = table.clone(handle.Exiting)
		if activeView then
			views[activeView.Serial] = activeView
		end
		-- The reveal is not a window: it covers the whole screen, top bar included.
		local hatchScreen = nil
		for _, windowView in views do
			local view = windowView
			if data and area.X > 120 and area.Y > 160 then
				-- The window is built in the design space of the reference panels:
				-- the plate is 680x470 and the HUD board scales it to the screen.
				local phone = game:GetService("UserInputService").TouchEnabled and area.Y < 520
				local designScale = phone and 1 or math.max(0.05, math.min(area.X / 1280, area.Y / 720))
				local collection = view.Kind == "Collection"
				local immersivePets = collection and view.Tab == "Pets"
				if immersivePets then
					designScale = math.max(0.05, math.min(area.X / 1200, area.Y / 620))
				end
				local windowMargin = immersivePets and 50 or WINDOW_MARGIN
				local w = immersivePets and 1120
					or phone and math.min(collection and 900 or 680, area.X - (collection and 144 or 64))
					or (collection and 940 or WINDOW_WIDTH)
				local h = immersivePets and 520
					or phone and math.max(227, area.Y - (collection and 72 or 96))
					or WINDOW_HEIGHT
				local factor = phone and not immersivePets and 1
					or math.min(
						1,
						(area.X - 24)
							/ ((w + windowMargin * 2 + (collection and not immersivePets and 164 or 0)) * designScale),
						(area.Y - 24) / ((h + windowMargin * 2) * designScale)
					)
				local centerY = screenCenter.Y
				-- The screen fills the plate. Only the collection grid asks for
				-- more room than it gets: its rows have a height of their own.
				local baseH = h - (immersivePets and 88 or collection and (phone and 50 or 76) or (phone and 40 or 80))
				local contentHeight = baseH
				local short = baseH < 420
				local props = {
					Data = data,
					PaidRandomRestricted = handle.Snapshot and handle.Snapshot.paidRandomRestricted ~= false,
					PurchasePolicyReady = handle.Snapshot and handle.Snapshot.purchasePolicyReady == true,
					Phone = phone and not immersivePets,
					Inventory = inventory or { pets = {}, equipped = {} },
					Width = immersivePets and 728 or w - 24 - (collection and (phone and 104 or 164) or 0),
					Height = contentHeight,
					Request = request,
					Busy = handle.Pending ~= nil,
					Reduced = data.settings.effects == false,
					Short = short,
					EggId = handle.EggId,
					UnifiedInventory = collection,
					ImmersivePets = immersivePets,
					Visible = handle.Active ~= nil and handle.View == view,
					Feedback = immersivePets and petFeedback or nil,
					BallId = handle.BallId,
					SelectedPet = handle.SelectedPet,
					SelectBall = function(id)
						handle.BallId = id
						render()
					end,
					SelectPet = function(id)
						handle.SelectedPet = id
						render()
					end,
					Open = open,
					Close = context.close,
					SelectEgg = function(id)
						handle.EggId = id
						PetPreload.egg(data.world or 1, id)
						context.selectEgg(id)
						render()
					end,
					Hatched = view.Hatched,
					RepeatHatch = view.RepeatHatch,
				}
				local kind = view.Kind
				local title = kind == "Pets" and "My Pets" or kind
				local serial = view.Serial
				-- The blocker lives only while a screen is open: a modal dim that
				-- outlives the close would swallow every click of the game.
				if view then
					children.Blocker = e("TextButton", {
						Name = "ModalBlocker",
						Text = "",
						AutoButtonColor = false,
						-- The reference panels do not dim the world: the blur and the
						-- translucent plate do the work, the blocker only swallows
						-- the clicks around the window.
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						-- Below the window: a modal dim in front of the window would
						-- swallow every click on the content underneath it.
						ZIndex = LAYER_BLOCKER,
						Modal = true,
						Active = not immersivePets,
						-- Active alone still intercepts presses before the 3D pet card's SurfaceGui.
						Interactable = not immersivePets,
					})
				end
				local function settled()
					if handle.View == view and handle.Active == nil then
						handle.View = nil
					elseif handle.View ~= view then
						handle.Exiting[serial] = nil
					end
					render()
				end
				local page = collection and (InventoryPages[view.Tab] or Screens[view.Tab]) or Screens[kind]
				if kind == "Hatch" then
					hatchScreen = e(HatchScreen, {
						key = kind .. serial,
						Area = area,
						Inset = inset,
						Phone = phone,
						Visible = handle.Active ~= nil and handle.View == view,
						Reduced = props.Reduced,
						Stage = props,
						Close = context.close,
						Settled = settled,
					})
					continue
				end
				children["Window" .. serial] =
					e(immersivePets and PetsWindow or collection and InventoryWindow or Window, {
						key = kind .. serial,
						Kind = kind,
						Tab = view.Tab,
						SelectTab = function(route)
							local nextTab = InventoryTabs.resolve(route)
							if nextTab and nextTab.Id ~= view.Tab then
								open(route)
							end
						end,
						Phone = phone,
						Title = title,
						Width = w,
						MainWidth = 760,
						Shards = data.petMaterial or 0,
						Feedback = immersivePets and petFeedback or nil,
						Height = h,
						DesignScale = designScale * factor,
						CenterX = screenCenter.X,
						CenterY = centerY,
						Visible = handle.Active ~= nil and handle.View == view,
						Reduced = props.Reduced,
						Close = context.close,
						Settled = settled,
						Children = {
							Screen = contentHeight > baseH and e(U.Scroll, {
								Name = "CompactScreenScroll",
								Size = UDim2.fromOffset(w - 24, baseH),
								Height = contentHeight + 6,
								Children = { Screen = e(page, props) },
							}) or e(page, props),
						},
					})
			end
		end
		return e(PetControls.FeedbackContext.Provider, { value = petFeedback }, {
			Content = e(U.MotionContext.Provider, { value = data and data.settings.effects == false }, {
				Area = e("Frame", {
					Name = "SafeArea",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					[React.Change.AbsoluteSize] = function(instance: Frame)
						local viewport = workspace.CurrentCamera.ViewportSize
						local safe = GuiInsets.area(viewport, instance)
						setArea(safe.size)
						setInset(safe.offset)
						setScreenCenter(GuiInsets.screenCenter(viewport) - instance.AbsolutePosition - safe.offset)
					end,
				}, {
					Inset = e("Frame", {
						Name = "Inset",
						Position = UDim2.fromOffset(inset.X, inset.Y),
						Size = UDim2.fromOffset(math.max(1, area.X), math.max(1, area.Y)),
						BackgroundTransparency = 1,
						ZIndex = 1,
					}, children),
					Hatch = hatchScreen,
				}),
			}),
		})
	end
	render = function()
		if not handle.Destroyed and gui.Parent then
			root:render(e(App))
		end
	end
	local catalogConnection = MarketplaceCatalog.changed:Connect(function()
		if handle.Active == "Shop" then
			render()
		end
	end)
	function handle:update(snapshot)
		local previous = self.Snapshot
		local hadPending = self.Pending ~= nil
		self.Snapshot = snapshot
		PetPreload.world(snapshot.data.world or 1)
		self.Pending = nil
		-- A closed collector only displays rebirth progress, gift count and motion settings.
		if
			self.View
			or next(self.Exiting)
			or hadPending
			or not previous
			or previous.rebirthReady ~= snapshot.rebirthReady
			or math.floor((previous.rebirthProgress or 0) * 100) ~= math.floor((snapshot.rebirthProgress or 0) * 100)
			or previous.data.settings.effects ~= snapshot.data.settings.effects
			or Presentation.readyGifts(previous) ~= Presentation.readyGifts(snapshot)
		then
			render()
		end
	end
	function handle:request(command, value, extra)
		request(command, value, extra)
	end
	function handle:setModalOpen(value)
		if self.ModalOpen == value then
			return
		end
		self.ModalOpen = value
		render()
	end
	function handle:setHidden(hidden)
		if self.Hidden == hidden then
			return
		end
		self.Hidden = hidden
		render()
	end
	function handle:open(kind, eggId: string?)
		if kind == "Shop" and self.Active ~= "Shop" then
			context.send("ShopOpened")
			MarketplaceCatalog.refresh()
		end
		local tab = InventoryTabs.resolve(kind)
		if tab and tab.Id == "Eggs" and self.Snapshot then
			PetPreload.egg(self.Snapshot.data.world or 1, eggId or self.EggId)
		end
		if tab and tab.Id == "Pets" and (not self.View or self.Active == nil or self.View.Tab ~= "Pets") then
			petFeedback()
		end
		if tab then
			if tab.Id == "Eggs" and eggId then
				self.EggId = eggId
			elseif tab.Id == "Balls" and eggId then
				self.BallId = eggId
			end
			eggId = nil
			if self.View and self.View.Kind == "Collection" then
				self.View.Tab = tab.Id
				self.Active = "Collection"
				self.Pending = nil
				render()
				return
			end
			kind = "Collection"
		end
		if self.View and self.View.Kind == kind then
			self.Active = kind
			if eggId then
				self.EggId = eggId
			end
			render()
			return
		end
		if self.View then
			self.Exiting[self.View.Serial] = self.View
		end
		for serial, previous in self.Exiting do
			if previous.Kind == kind then
				self.Exiting[serial] = nil
				self.View = previous
				previous.Tab = tab and tab.Id or nil
				self.Active = kind
				if eggId then
					self.EggId = eggId
				end
				render()
				return
			end
		end
		handle.Serial += 1
		self.Active = kind
		self.Pending = nil
		if eggId then
			self.EggId = eggId
		end
		self.View = { Kind = kind, Serial = self.Serial, Tab = tab and tab.Id or nil }
		render()
	end
	function handle:isInventoryOpen()
		return self.Active == "Collection"
	end
	function handle:close()
		-- The view is cleared by the settle callback of the window, not here:
		-- clearing it now would skip the close animation.
		self.Active = nil
		self.Pending = nil
		render()
	end
	function handle:hatch(pets, repeatHatch: boolean?)
		if self.View then
			self.Exiting[self.View.Serial] = self.View
		end
		handle.Serial += 1
		self.Active = "Hatch"
		self.Pending = nil
		self.View = { Kind = "Hatch", Serial = self.Serial, Hatched = pets, RepeatHatch = repeatHatch }
		render()
	end
	function handle:destroy()
		if self.Destroyed then
			return
		end
		self.Destroyed = true
		catalogConnection:Disconnect()
		self.Pending = nil
		root:unmount()
		gui:Destroy()
	end
	render()
	return handle
end
return UI
