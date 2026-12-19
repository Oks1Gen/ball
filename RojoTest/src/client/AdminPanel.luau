--!strict
local P = require(game.ReplicatedStorage.Shared.Palette)
-- The admin panel only exists for an authorized player.
-- Nothing is created, no log listener is attached and no input is captured
-- until a snapshot says `isAdmin`, and every subscription is released when the
-- panel goes away.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local LogService = game:GetService("LogService")
local TextService = game:GetService("TextService")
local Motion = require(game.ReplicatedStorage.Shared.UiMotion)
local MotionConfig = require(game.ReplicatedStorage.Shared.UiMotionConfig)
local Spacing = require(game.ReplicatedStorage.Shared.UiSpacing)
local Config = require(game.ReplicatedStorage.Shared.GameConfig)
local Kit = require(script.Parent.Controllers.HudKit)
local Style = require(script.Parent.UiStyle)
local GuiInsets = require(script.Parent.Modules.GuiInsets)
local Net = require(game.ReplicatedStorage.Shared.Net)
local SuperKick = require(game.ReplicatedStorage.Shared.Core.SuperKick)
local FlightController = require(script.Parent.Controllers.AdminFlightController)

local Panel = {}
local C = Color3.fromRGB
local white = C(255, 255, 255)
local TIMEOUT = 10
-- The launcher lives in BallTopbar; this GUI owns the authorized window
-- and the test-mode indicator. F2 continues to open the same window.
local LAYER_WINDOW = 20
local tabsList = {
	"Проверки",
	"Прогресс",
	"Петы / яйца",
	"Карта",
	"Мячи / трейлы",
	"Суперудары",
}

-- The light of a brick: the gradient multiplies the fill of the plate, so the
-- bright end keeps the colour of the plate and the dark end deepens it.
local function topLight(plate: GuiObject, color: Color3)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(white, color)
	gradient.Parent = plate
end

-- A brick plate: a flat fill, the light from the top, the stud texture and
-- the chunky ink border of the style.
local function brick(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	radius: number?,
	studs: Color3?
): Frame
	local plate = Kit.frame(parent, name, x, y, w, h, color)
	Kit.corner(plate, radius or Style.Radius)
	topLight(plate, color)
	Kit.pattern(plate, studs or color)
	Kit.stroke(plate, Style.Stroke, Style.Ink)
	return plate
end

-- Kit.button builds the brick of the legacy HUD with a 7 px corner. The panel
-- uses the 9 px of the bricks of the style, so the corner is set afterwards.
local function brickButton(
	parent: Instance,
	name: string,
	value: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	size: number?,
	callback: (() -> ())?
): TextButton
	local button = Kit.button(parent, name, value, x, y, w, h, color, size, callback)
	local corner = Kit.cornerOf(button)
	if corner then
		corner.CornerRadius = UDim.new(0, Style.Radius)
	end
	local shadow = parent:FindFirstChild(name .. "Shadow")
	if shadow and shadow:IsA("GuiObject") then
		local shadowCorner = Kit.cornerOf(shadow)
		if shadowCorner then
			shadowCorner.CornerRadius = UDim.new(0, Style.Radius)
		end
	end
	return button
end

export type Context = {
	closePanel: () -> (),
	activate: () -> (),
}

function Panel.mount(context: Context)
	local authorized, busy = false, false
	local indicatorHidden = false
	local window: any = nil
	local windowGroup: any = nil
	local windowAnimation: any = nil
	local windowClosing = false
	local indicatorAnimation: any = nil
	local statusLabel: any = nil
	local summary: any = nil
	local body: any = nil
	local indicator: any = nil
	local status: any = {}
	local rows: any = nil
	local tab = "Проверки"
	local confirmingReset = false
	local selectedEgg = "Uncommon"
	local clientLogs: { { ok: boolean, title: string, detail: string } } = {}
	local gui: ScreenGui? = nil
	local probe: Frame? = nil
	local connections: { RBXScriptConnection } = {}
	local pending: any = nil
	local destroyFlight: (() -> ())? = nil
	local remote: RemoteFunction? = nil
	local width, height, bodyWidth = 980, 620, 948
	local build, renderPage, request, open

	local function showStatus(message: string, color: Color3)
		if statusLabel and statusLabel.Parent then
			statusLabel.Text = message
			statusLabel.TextColor3 = color
		end
	end

	-- The gameplay remotes are the single source of truth for the contract.
	local function resolveRemote(): RemoteFunction?
		if remote then
			return remote
		end
		local ok, folder = pcall(function()
			return Net.client()
		end)
		if not ok then
			return nil
		end
		-- The server creates the admin remote when an authorized player
		-- enters, so it can still be on its way.
		local node = Net.adminClient(folder, 5)
		if node then
			remote = node
			return node
		end
		return nil
	end

	local function close(immediate: boolean?)
		confirmingReset = false
		if windowGroup and windowAnimation and not immediate then
			local group = windowGroup
			windowClosing = true
			windowAnimation.setOpen(false, function()
				if windowGroup == group and windowClosing then
					window, windowGroup, windowAnimation = nil, nil, nil
					group:Destroy()
				end
			end)
			return
		end
		windowClosing = false
		if window then
			window:Destroy()
			window = nil
		end
		if windowGroup then
			windowGroup:Destroy()
			windowGroup = nil
		end
	end

	local function refreshSummary()
		if not window then
			return
		end
		local mode = window:FindFirstChild("Mode")
		if mode and mode:IsA("TextLabel") then
			mode.Text = if tab == "Карта"
				then "Просмотр карты · перемещение и свободный полёт"
				elseif
					tab == "Суперудары"
				then "Проверка катсцен · без наград и рекордов"
				else "Изменения сохраняются в прогресс"
		end
		summary.Text = string.format(
			"Мир %s · Wins %s · Skill %s · RB %s · Петов %s/60",
			status.previewWorld or status.world or 1,
			Config.format(status.wins or 0),
			Config.format(status.skill or 0),
			status.rebirths or 0,
			status.pets or 0
		)
	end

	local function applyResult(result: any, command: string)
		if result.status then
			status = result.status
			if result.ok and command == "NextSuperKick" and status.nextSuperKick == "Striker10" then
				require(script.Parent.Striker10).prepare()
			end
		end
		if result.rows then
			rows = result.rows
		end
		refreshSummary()
		if result.ok and (command == "Teleport" or (command == "Flight" and status.flight)) then
			context.closePanel()
			return
		end
		if window and window.Parent then
			showStatus(result.message or "Готово.", result.ok and Style.Colors.Green or Style.Colors.Red)
			if
				command == "Diagnostics"
				or command == "Logs"
				or command == "ResetProgress"
				or command == "Flight"
				or (result.ok and tab == "Суперудары" and (command == "NextSuperKick" or command == "Status"))
			then
				renderPage()
			end
		end
	end

	request = function(command: string, value: any?)
		if command == "ClientLogs" then
			rows = {}
			for i = #clientLogs, 1, -1 do
				table.insert(rows, clientLogs[i])
			end
			if #rows == 0 then
				rows = {
					{
						ok = true,
						title = "Ошибок клиента нет",
						detail = "Журнал собирается с момента загрузки панели.",
					},
				}
			end
			renderPage()
			showStatus("Журнал клиента.", Style.Muted)
			return
		end
		if busy then
			return
		end
		busy = true
		showStatus("Выполняется…", Style.Muted)
		local token = {}
		pending = token
		-- The remote is looked up inside the thread: waiting for it must not
		-- hold the interface of the panel.
		local thread = task.spawn(function()
			local target = resolveRemote()
			if not target then
				if pending ~= token then
					return
				end
				pending = nil
				busy = false
				showStatus("Сервер недоступен. Повтори команду.", Style.Colors.Red)
				return
			end
			local ok, result = pcall(function()
				return target:InvokeServer(command, value)
			end)
			if pending ~= token then
				return
			end
			pending = nil
			busy = false
			if not ok or type(result) ~= "table" then
				result = { ok = false, message = "Нет ответа сервера. Повтори команду." }
			end
			applyResult(result, command)
		end)
		task.delay(TIMEOUT, function()
			if pending ~= token then
				return
			end
			pending = nil
			busy = false
			-- The server never answered: the waiting thread is stopped, so it
			-- does not hang until the answer arrives after the timeout.
			task.cancel(thread)
			showStatus(
				"Сервер не ответил за " .. TIMEOUT .. " с. Повтори команду.",
				Style.Colors.Red
			)
		end)
	end

	type CommandButton = { label: string, command: string, value: any?, color: Color3? }
	local function grid(items: { CommandButton }, y: number, minWidth: number, cellHeight: number): number
		local inset = MotionConfig.Spacing.ScrollInset
		local available = bodyWidth - inset * 2
		local minimumGap = Spacing.gap(minWidth)
		local columns = math.max(1, math.floor((available + minimumGap) / (minWidth + minimumGap)))
		local cellWidth, gap = Spacing.row(available, columns, cellHeight)
		y += 8
		for i, item in items do
			local x = inset + ((i - 1) % columns) * (cellWidth + gap)
			local row = math.floor((i - 1) / columns)
			brickButton(
				body,
				"Action" .. i .. "_" .. y,
				item.label,
				x,
				y + row * (cellHeight + gap),
				cellWidth,
				cellHeight,
				item.color or Style.Colors.Blue,
				18,
				function()
					if item.command == "ConfirmReset" or item.command == "CancelReset" then
						confirmingReset = item.command == "ConfirmReset"
						renderPage()
					else
						if item.command == "ResetProgress" then
							confirmingReset = false
							renderPage()
						end
						request(item.command, item.value)
					end
				end
			)
		end
		return y + math.ceil(#items / columns) * (cellHeight + gap)
	end

	-- A caption of a section is a gold heading of the window.
	local function label(value: string, y: number): number
		Kit.text(body, "Section" .. y, value, 2, y, bodyWidth - 4, 28, 20, Style.Gold).TextXAlignment =
			Enum.TextXAlignment.Left
		return y + 36
	end

	local function superKicks(y: number): number
		local inset = MotionConfig.Spacing.ScrollInset
		local w = bodyWidth - inset * 2
		local active = SuperKick.scene(status.nextSuperKick)
		y = label(
			if active
				then "Следующий ручной удар  ·  " .. active.title
				else "Выбери катсцену для следующего удара",
			y
		)
		for i, scene in SuperKick.Scenes do
			local selected = scene == active
			local card = brick(body, scene.id, inset, y + 6, w, 98, if selected then P.Sea else P.Galaxy)
			local number = brick(card, "Number", 14, 14, 70, 70, P.Ruby)
			Kit.text(number, "Index", string.format("%02d", i), 0, 0, 70, 70, 30, white)
			local actionWidth = math.min(214, math.floor(w * 0.30))
			local textWidth = w - actionWidth - 136
			Kit.text(card, "Title", scene.title, 104, 13, textWidth, 36, 25, white).TextXAlignment =
				Enum.TextXAlignment.Left
			Kit.text(card, "Scene", scene.subtitle, 104, 51, textWidth, 30, 19, Style.Gold).TextXAlignment =
				Enum.TextXAlignment.Left
			brickButton(
				card,
				"Select",
				if selected then "Отменить" else "Выбрать",
				w - actionWidth - 18,
				22,
				actionWidth,
				50,
				if selected then Style.Colors.Red else Style.Colors.Green,
				20,
				function()
					request("NextSuperKick", if selected then false else scene.id)
				end
			)
			y += 118
		end
		local hint = Kit.text(
			body,
			"Instructions",
			"В KICK ZONE нажми E и пройди POWER и ACCURACY. Автоудары не расходуют выбор.",
			inset,
			y,
			w,
			52,
			17,
			white
		)
		hint.TextXAlignment = Enum.TextXAlignment.Left
		hint.TextWrapped = true
		showStatus(
			if active
				then "Катсцена включена на один удар."
				else "Обычный шанс суперудара — 1 из 100.",
			Style.Muted
		)
		return y + 60
	end

	renderPage = function()
		if not body or not body.Parent then
			return
		end
		for _, child in body:GetChildren() do
			child:Destroy()
		end
		local y = 4
		if tab == "Суперудары" then
			y = superKicks(y)
		elseif tab == "Проверки" then
			y = grid({
				{ label = "Запустить проверки", command = "Diagnostics", color = Style.Colors.Green },
				{ label = "Обновить данные", command = "Status" },
				{ label = "Ошибки сервера", command = "Logs", color = Style.Colors.Purple },
				{ label = "Ошибки клиента", command = "ClientLogs", color = Style.Colors.Purple },
			}, y, 210, 42)
			if not rows then
				rows = {
					{
						ok = true,
						title = "Выдача сохраняется в профиль",
						detail = "Валюта, питомцы, мячи, трейлы и открытия изменяют текущий прогресс и сохраняются между входами.",
					},
					{
						ok = true,
						title = "Что проверяет панель",
						detail = "Стыки и опоры биомов, состав яиц, модели петов, тренировочные площадки, мячи, арку, дальность и ID покупок.",
					},
				}
			end
			for i, row in rows do
				local title = (row.ok and "ОК · " or "ВНИМАНИЕ · ") .. row.title
				-- The stripe on the left of the plate takes 30 px, the text keeps
				-- 8 px away from it.
				local textWidth = bodyWidth - 30
				local th = TextService:GetTextSize(title, 18, Enum.Font.GothamBlack, Vector2.new(textWidth, 10000)).Y
				local dh =
					TextService:GetTextSize(row.detail, 16, Enum.Font.GothamBlack, Vector2.new(textWidth, 10000)).Y
				local h = th + dh + 28
				local card = brick(
					body,
					"Check" .. i,
					0,
					y,
					bodyWidth,
					h,
					Style.plateColor(Style.Colors.Slate),
					Style.Radius,
					white
				)
				-- The state of the row is a stripe on the left of the plate.
				local stripe = Kit.frame(card, "State", 6, 8, 6, h - 16, row.ok and Style.Colors.Green or Style.Gold)
				Kit.corner(stripe, 3)
				Kit.stroke(stripe, Style.Stroke, Style.Ink)
				local heading = Kit.text(
					card,
					"Title",
					title,
					20,
					5,
					textWidth,
					th + 3,
					18,
					row.ok and Style.Colors.Green or Style.Gold
				)
				heading.TextWrapped = true
				heading.TextXAlignment = Enum.TextXAlignment.Left
				local detail = Kit.text(card, "Detail", row.detail, 20, th + 16, textWidth, dh + 3, 16, Style.Muted)
				detail.TextWrapped = true
				detail.TextXAlignment = Enum.TextXAlignment.Left
				y += h + 9
			end
		elseif tab == "Прогресс" then
			local columns = bodyWidth >= 700 and 3 or 1
			local cw = (bodyWidth - (columns - 1) * 12) / columns
			for i, field in { { "wins", "Wins" }, { "skill", "Skill" }, { "rebirths", "Rebirths" } } do
				local x = ((i - 1) % columns) * (cw + 12)
				local top = y + math.floor((i - 1) / columns) * 101
				Kit.text(body, "Stat" .. field[1], field[2], x, top, cw, 27, 21).TextXAlignment =
					Enum.TextXAlignment.Left
				local input = Instance.new("TextBox")
				input.Name = "Input_" .. field[1]
				input.Position = UDim2.fromOffset(x, top + 33)
				input.Size = UDim2.fromOffset(cw - 112, 40)
				input.BackgroundColor3 = Style.Slot
				input.TextColor3 = Style.Text
				input.Text = tostring(status[field[1]] or 0)
				input.Font = Enum.Font.GothamBlack
				input.TextSize = 18
				input.TextStrokeColor3 = Style.Ink
				input.TextStrokeTransparency = 0.3
				input.TextXAlignment = Enum.TextXAlignment.Left
				input.ClearTextOnFocus = false
				input.Parent = body
				Kit.corner(input, Style.Radius)
				Kit.stroke(input, Style.Stroke, Style.Ink)
				brickButton(
					body,
					"Set" .. field[1],
					"Задать",
					x + cw - 104,
					top + 33,
					104,
					40,
					Style.Colors.Blue,
					17,
					function()
						request("SetStat", { key = field[1], amount = input.Text })
					end
				)
			end
			y += math.ceil(3 / columns) * 101
			y = grid({
				{ label = "Wins: 100K", command = "SetStat", value = { key = "wins", amount = 100000 } },
				{ label = "Skill: 1M", command = "SetStat", value = { key = "skill", amount = 1000000 } },
				{ label = "Rebirths: 16", command = "SetStat", value = { key = "rebirths", amount = 16 } },
				{ label = "Открыть всё", command = "Unlock", color = Style.Colors.Green },
			}, y, 170, 42)
			y = label("Сброс твоего прогресса, покупок и доната", y + 8)
			if confirmingReset then
				y = grid({
					{
						label = "Подтвердить сброс",
						command = "ResetProgress",
						value = true,
						color = Style.Colors.Red,
					},
					{ label = "Отмена", command = "CancelReset" },
				}, y, 220, 42)
			else
				y = grid({
					{
						label = "Сбросить мой прогресс",
						command = "ConfirmReset",
						color = Style.Colors.Red,
					},
				}, y, 240, 42)
			end
			y = label("Проверка броска", y + 8)
			y = grid({
				{ label = "Бросок: 60 м", command = "Throw", value = 60 },
				{ label = "Бросок: 629 м", command = "Throw", value = 629 },
				{
					label = "Максимальный бросок",
					command = "Throw",
					value = "max",
					color = Style.Colors.Green,
				},
			}, y, 210, 42)
		elseif tab == "Петы / яйца" then
			local eggs = Config.eggsForWorld(status.world or 1)
			local egg = Config.find(eggs, selectedEgg) or eggs[1]
			selectedEgg = egg.id
			local eggColumns = math.max(1, math.min(#eggs, math.floor((bodyWidth + 10) / 155)))
			local eggWidth, eggGap = Spacing.row(bodyWidth - 32, eggColumns, 36)
			for i, option in eggs do
				brickButton(
					body,
					"SelectEgg_" .. option.id,
					option.name,
					16 + ((i - 1) % eggColumns) * (eggWidth + eggGap),
					y + math.floor((i - 1) / eggColumns) * (38 + eggGap),
					eggWidth,
					38,
					option.id == selectedEgg and Style.Colors.Purple or Style.Colors.Slate,
					18,
					function()
						selectedEgg = option.id
						renderPage()
					end
				)
			end
			y += math.ceil(#eggs / eggColumns) * (38 + eggGap)
			y = label(egg.name .. " · " .. Config.format(egg.cost) .. " Wins", y + 4)
			local pool = Config.eggPets(egg.id, status.world)
			local total = 0
			for _, pet in pool do
				total += pet.weight
			end
			local columns = math.max(1, math.floor((bodyWidth + 10) / 220))
			local cw = (bodyWidth - (columns - 1) * 10) / columns
			for i, pet in pool do
				local x = ((i - 1) % columns) * (cw + 10)
				local top = y + math.floor((i - 1) / columns) * 204
				local card = brick(body, "AdminPet_" .. pet.id, x, top, cw, 192, pet.color, Style.Radius)
				card:SetAttribute("EggId", egg.id)
				Kit.text(card, "Name", pet.name, 6, 3, cw - 12, 26, 19)
				Kit.petIcon(card, pet, 10, 32, cw - 20, 88)
				Kit.text(
					card,
					"Chance",
					Config.formatBoost(pet.weight / total * 100)
						.. "% · ×"
						.. Config.formatBoost(Config.eggPetBoost(egg, pet.boost, 1)),
					5,
					120,
					cw - 10,
					25,
					18
				)
				brickButton(
					card,
					"Give_" .. pet.id,
					"Выдать",
					12,
					151,
					cw - 24,
					32,
					Style.Colors.Green,
					18,
					function()
						request("GivePet", { egg = egg.id, pet = pet.id })
					end
				)
			end
			y += math.ceil(#pool / columns) * 204
			y = grid({
				{ label = "Открыть яйцо", command = "Egg", value = egg.id },
				{
					label = "Выдать из 1 яйца",
					command = "Hatch",
					value = { egg = egg.id, count = 1 },
					color = Style.Colors.Green,
				},
				{
					label = "Выдать из 3 яиц",
					command = "Hatch",
					value = { egg = egg.id, count = 3 },
					color = Style.Colors.Green,
				},
				{
					label = "Выдать всех: " .. #pool,
					command = "GiveEggPets",
					value = egg.id,
					color = Style.Colors.Purple,
				},
			}, y, 200, 42)
			y = label("Особый питомец", y + 8)
			y = grid({
				{
					label = "Выдать " .. Config.AdminPet.name,
					command = "GivePet",
					value = Config.AdminPet.id,
					color = Style.Colors.Purple,
				},
			}, y, 260, 42)
		elseif tab == "Карта" then
			y = label("Миры и свободный полёт", y)
			y = grid({
				{ label = "Мир 1 · Football City", command = "Teleport", value = "World1" },
				{
					label = "Мир 2 · Ocean Depths",
					command = "Teleport",
					value = "World2",
					color = Style.Colors.Green,
				},
				{
					label = "Мир 3 · Orbital Station",
					command = "Teleport",
					value = "World3",
					color = Style.Colors.Green,
				},
				{
					label = if status.flight then "Полёт / Noclip: ВКЛ" else "Полёт / Noclip: ВЫКЛ",
					command = "Flight",
					value = status.flight ~= true,
					color = Style.Colors.Purple,
				},
			}, y, 260, 42)
			Kit.text(
				body,
				"FlightControls",
				"Полёт: WASD · Space вверх · Ctrl вниз · Shift быстрее",
				16,
				y,
				bodyWidth - 32,
				28,
				16,
				Style.Muted
			)
			local portalScript = script.Parent:FindFirstChild("StudioPortalReference")
			local preview = portalScript and portalScript:FindFirstChild("Play")
			if preview and preview:IsA("BindableEvent") then
				brickButton(
					body,
					"PortalReference",
					"Референс портала · F4",
					16,
					y + 33,
					bodyWidth - 32,
					42,
					Style.Colors.Green,
					18,
					function()
						context.closePanel()
						preview:Fire()
					end
				)
				y += 50
			end
			y = label("Локации мира 1", y + 36)
			local items = {}
			for i, biome in Config.Biomes do
				table.insert(items, {
					label = i .. " · " .. (i == 8 and "Сакура" or biome.name),
					command = "Teleport",
					value = i,
				})
			end
			y = grid(items, y, 210, 42)
			y = grid({
				{
					label = "Вернуться в лобби",
					command = "Teleport",
					value = "Lobby",
					color = Style.Colors.Green,
				},
				{
					label = "К финальной арке",
					command = "Teleport",
					value = "Sakura",
					color = Style.Colors.Purple,
				},
			}, y + 10, 210, 42)
			y = label("Тренировочные площадки", y + 8)
			local lanes = {}
			for i = 1, 7 do
				table.insert(lanes, { label = "Площадка " .. i, command = "Training", value = i })
			end
			y = grid(lanes, y, 125, 40)
		elseif tab == "Мячи / трейлы" then
			y = label("Выдать и экипировать мяч", y)
			local items = {}
			for _, ball in Config.Stones do
				table.insert(
					items,
					{ label = ball.name, command = "Stone", value = ball.id, color = Style.Colors.Blue }
				)
			end
			y = grid(items, y, 210, 42)
			y = label("Выдать и экипировать трейл", y + 8)
			items = {}
			for _, trail in Config.Trails do
				table.insert(
					items,
					{ label = trail.name, command = "Trail", value = trail.id, color = Style.Colors.Purple }
				)
			end
			y = grid(items, y, 210, 42)
		end
		body.CanvasSize = UDim2.fromOffset(0, y + 14)
		body.CanvasPosition = Vector2.zero
	end

	build = function(animate: boolean)
		close(true)
		local viewport = workspace.CurrentCamera.ViewportSize
		-- The chrome of the reference panels hangs 54 pixels above the upper
		-- edge of the plate, so the plate starts below it.
		width = math.min(980, viewport.X - 24)
		height = math.min(620, viewport.Y - 124)
		bodyWidth = width - 42
		local container = gui
		if not container then
			return
		end
		-- The window lives in a canvas group: the group carries the scale and
		-- the fade of the opening. The plate and its chrome are copies of the
		-- reference panels: a translucent slate plate of two pixel ink edge and
		-- the heading, the icon and the game cross hanging over its edges. The
		-- margin of the group leaves room for the hanging chrome.
		local group = Instance.new("CanvasGroup")
		group.Name = "AdminWindowGroup"
		group.Size = UDim2.fromOffset(
			width + MotionConfig.Window.ChromeMargin * 2,
			height + MotionConfig.Window.ChromeMargin * 2
		)
		group.AnchorPoint = Vector2.new(0.5, 0.5)
		-- The granted area of the probe does not always start at the top of
		-- the screen, so the plate is centred on the visible screen itself
		-- and its chrome hangs over the upper edge without being cut.
		local grantedProbe = probe
		if not grantedProbe then
			return
		end
		local center = GuiInsets.screenCenter(viewport) - grantedProbe.AbsolutePosition
		group.Position = UDim2.fromOffset(center.X, center.Y)
		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.ZIndex = LAYER_WINDOW
		local blocker = Instance.new("TextButton")
		blocker.Name = "AdminModalBlocker"
		blocker.Size = UDim2.fromScale(1, 1)
		blocker.BackgroundTransparency = 1
		blocker.Text = ""
		blocker.AutoButtonColor = false
		blocker.Modal = true
		blocker.ZIndex = LAYER_WINDOW - 1
		blocker.Parent = container
		group.Destroying:Connect(function()
			blocker:Destroy()
		end)
		group.Parent = container
		windowGroup = group
		windowClosing = false
		window = Kit.frame(
			group,
			"AdminWindow",
			MotionConfig.Window.ChromeMargin,
			MotionConfig.Window.ChromeMargin,
			width,
			height,
			Style.Panel
		)
		window.BackgroundTransparency = 0.3
		window.ZIndex = LAYER_WINDOW
		Kit.stroke(window, Style.Stroke, Style.Ink)
		local heading = Kit.text(window, "Title", "Панель проверок", 85, -50, width - 170, 66, 63)
		heading.ZIndex = 10
		heading.TextScaled = true
		local headingLimit = Instance.new("UITextSizeConstraint")
		headingLimit.MinTextSize = 24
		headingLimit.MaxTextSize = 63
		headingLimit.Parent = heading
		local cornerIcon = Kit.icon(window, "Settings", 0, 0, 100, 100)
		cornerIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		cornerIcon.ZIndex = 10
		local cross = Kit.button(window, "Close", "", width - 32, -31, 60, 60, Style.Colors.Red)
		cross.AnchorPoint = Vector2.new(0.5, 0.5)
		cross.Position = UDim2.fromScale(1, 0)
		cross.ZIndex = 12
		Kit.visualOf(cross).BackgroundTransparency = 1
		Kit.hide(cross, "Studs")
		Kit.hide(cross, "UIStroke")
		Kit.hide(window, "CloseShadow")
		Kit.icon(cross, "Close", 0, 0, 60, 60)
		cross.Activated:Connect(function()
			context.closePanel()
		end)
		Kit.text(window, "Mode", "", 16, 24, width - 32, 27, 21, Style.Gold).TextXAlignment = Enum.TextXAlignment.Left
		summary = Kit.text(window, "Summary", "", 16, 55, width - 32, 24, 16, Style.Muted)
		summary.TextXAlignment = Enum.TextXAlignment.Left
		local tabs = Instance.new("ScrollingFrame")
		tabs.Name = "Tabs"
		tabs.Position = UDim2.fromOffset(16, 94)
		tabs.Size = UDim2.fromOffset(width - 32, 46)
		tabs.BackgroundTransparency = 1
		tabs.BorderSizePixel = 0
		tabs.ScrollBarThickness = 3
		tabs.ScrollingDirection = Enum.ScrollingDirection.X
		local gap = 10
		local tabWidth = math.max(142, math.floor((width - 40 + gap) / #tabsList) - gap)
		tabs.CanvasSize = UDim2.fromOffset((tabWidth + gap) * #tabsList - gap + 8, 0)
		tabs.Parent = window
		for i, name in tabsList do
			local selected = name == tab
			local tabButton = brickButton(
				tabs,
				"Tab" .. i,
				name,
				4 + (i - 1) * (tabWidth + gap),
				3,
				tabWidth,
				36,
				selected and Style.Colors.Purple or Style.Colors.Slate,
				17,
				function()
					tab = name
					confirmingReset = false
					rows = tab == "Проверки" and rows or nil
					build(false)
				end
			)
			if selected then
				-- The open tab carries a gold border, so it is read at once.
				local stroke = Kit.visualOf(tabButton):FindFirstChildOfClass("UIStroke")
				if stroke then
					stroke.Color = Style.Gold
					stroke.Thickness = 3
				end
			end
		end
		body = Instance.new("ScrollingFrame")
		body.Name = "Body"
		body.Position = UDim2.fromOffset(16, 154)
		body.Size = UDim2.fromOffset(width - 32, height - 206)
		body.BackgroundTransparency = 1
		body.BorderSizePixel = 0
		body.ScrollBarThickness = 5
		body.ScrollBarImageColor3 = Style.Gold
		body.Parent = window
		statusLabel = Kit.text(
			window,
			"Status",
			"Выдача и изменения прогресса сохраняются автоматически.",
			16,
			height - 48,
			width - 32,
			40,
			16,
			Style.Muted
		)
		statusLabel.TextWrapped = true
		statusLabel.TextXAlignment = Enum.TextXAlignment.Left
		windowAnimation = Motion.window(group)
		windowAnimation.setOpen(true, nil, not animate)

		refreshSummary()
		renderPage()
	end

	open = function()
		if not authorized then
			return
		end
		if window then
			if windowClosing and windowAnimation then
				context.activate()
				windowClosing = false
				windowAnimation.setOpen(true)
			else
				context.closePanel()
			end
			return
		end
		context.activate()
		build(true)
		request("Status")
	end

	-- The panel is created for an authorized player only.
	local unmounting = false
	local function unmount()
		-- The ScreenGui fires Destroying when it is destroyed and unmount
		-- destroys it: the second call has to do nothing.
		if unmounting then
			return
		end
		unmounting = true
		local created = gui
		gui = nil
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		if indicatorAnimation then
			indicatorAnimation.destroy()
			indicatorAnimation = nil
		end
		window = nil
		windowGroup = nil
		indicator = nil
		probe = nil
		statusLabel = nil
		summary = nil
		body = nil
		pending = nil
		busy = false
		if destroyFlight then
			destroyFlight()
			destroyFlight = nil
		end
		if created and created.Parent then
			created:Destroy()
		end
		unmounting = false
	end

	-- The panel is created for an authorized player only.
	local function mount()
		if gui then
			return
		end
		local created = Instance.new("ScreenGui")
		created.Name = "AdminTools"
		created.ResetOnSpawn = false
		created.IgnoreGuiInset = true
		created.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		created.DisplayOrder = 35
		created.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		created.Parent = Players.LocalPlayer.PlayerGui
		gui = created
		destroyFlight = FlightController.mount(Players.LocalPlayer)
		-- Keep the test-mode indicator inside the granted gameplay area.
		local area = Instance.new("Frame")
		area.Name = "SafeArea"
		area.Size = UDim2.fromScale(1, 1)
		area.BackgroundTransparency = 1
		area.Parent = created
		probe = area
		local top = Instance.new("Frame")
		top.Name = "Top"
		top.Size = UDim2.fromScale(1, 1)
		top.BackgroundTransparency = 1
		top.Parent = area
		indicatorAnimation = Motion.slide(top, "Top")
		indicatorAnimation.setHidden(indicatorHidden, true)
		indicator = Kit.text(top, "TestIndicator", "● ПОЛЁТ / NOCLIP", 16, 6, 210, 30, 16, Style.Gold)
		indicator.TextXAlignment = Enum.TextXAlignment.Left
		local function flightStatus()
			status.flight = Players.LocalPlayer:GetAttribute("AdminFlight") == true
			indicator.Visible = status.flight
		end
		flightStatus()
		table.insert(connections, Players.LocalPlayer:GetAttributeChangedSignal("AdminFlight"):Connect(flightStatus))
		local function placeIndicator()
			local granted = GuiInsets.area(workspace.CurrentCamera.ViewportSize, area)
			indicator.Position = UDim2.fromOffset(16, granted.offset.Y + 6)
		end
		placeIndicator()
		table.insert(connections, area:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeIndicator))

		table.insert(
			connections,
			LogService.MessageOut:Connect(function(message: string, kind: Enum.MessageType)
				if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
					table.insert(
						clientLogs,
						{ ok = false, title = os.date("%H:%M:%S") .. " · " .. kind.Name, detail = message:sub(1, 500) }
					)
					if #clientLogs > 30 then
						table.remove(clientLogs, 1)
					end
				end
			end)
		)
		table.insert(
			connections,
			Input.InputBegan:Connect(function(input: InputObject, processed: boolean)
				if input.KeyCode == Enum.KeyCode.F2 and not processed and not Input:GetFocusedTextBox() then
					open()
				end
			end)
		)
		table.insert(
			connections,
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if window then
					build(false)
				end
			end)
		)
		created.Destroying:Connect(function()
			unmount()
		end)
	end

	local function update(info: any)
		authorized = info.isAdmin == true
		if authorized then
			mount()
		elseif gui then
			unmount()
		end
		if not gui then
			return
		end
		if gui then
			gui:SetAttribute("ReducedMotion", info.data and info.data.settings.effects == false)
		end
		local data = info.data
		if data then
			status.wins = data.wins
			status.skill = data.skill
			status.rebirths = data.rebirths
			status.world = data.world
			status.previewWorld = Players.LocalPlayer:GetAttribute("DevPreviewWorld")
			local inventory = info.inventory
			status.pets = inventory and inventory.pets and #inventory.pets or 0
		end
		refreshSummary()
	end

	return {
		close = close,
		open = open,
		update = update,
		setIndicatorHidden = function(value: boolean)
			if indicatorHidden == value then
				return
			end
			indicatorHidden = value
			if indicatorAnimation then
				indicatorAnimation.setHidden(value)
			end
		end,
		destroy = unmount,
	}
end
return Panel
