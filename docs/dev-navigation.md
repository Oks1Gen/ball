# Dev Panel

## Суперудары

Открой **DEV** или нажми **F2**, выбери **Суперудары → Striker 10 · Алая луна → Выбрать**. Закрой панель кнопкой F2. В оранжевой KICK ZONE нажми **E**, затем нажми **пробел** на POWER и ещё раз на ACCURACY. Если шкала запустилась при входе в зону, сразу переходи к пробелу. Для просмотра не требуется Perfect.

Повторное открытие панели показывает, какая сцена выбрана. «Отменить» возвращает обычный шанс. Выбор сохраняется только в текущем сеансе игрока до следующего успешного ручного запуска. Отмена подготовки, автоудар и админский бросок с заданной дистанцией его не тратят. Тест использует настоящий полёт ×5 и временно показывает эффекты, не меняет настройки и не начисляет прогресс или рекорды.

Список сцен и подписи находятся в `Shared.Core.SuperKick.Scenes`. Для новой катсцены добавь запись с уникальным id и соответствующий модуль в `scenes` в `FlightVisuals`. Команда `NextSuperKick` проверяет id на сервере и хранит выбор в состоянии сессии, отдельно от профиля. Обычный розыгрыш остаётся прежним.

## World preview and flight

Open **DEV** (or **F2**) and select **Карта**. The panel is available only to the
server's existing developer allowlist.

- **Мир 1 · Football City** returns to the World1 kick apron.
- **Мир 2 · Ocean Depths** visits the current World2 art preview in Studio.
  A published server without that preview returns an explanatory error.
- **Полёт / Noclip** toggles free flight. WASD follows the camera, Space ascends,
  Ctrl descends, Shift doubles flight speed. Reopen F2 to disable it.
- **Референс портала · F4** plays the Studio-only transition from the reef goal
  at City Stadium to the Ocean Depths lobby. Press F4 again to end the preview early.
  The preview uses the spectating player’s avatar and restores their camera and HUD.

Successful world travel or enabling flight closes the window; the gold indicator
shows when flight is active. Travel preserves an active flight mode. Respawning
clears preview and flight state. Text entry and the Roblox menu pause flight input.

The server validates commands and authorization. `AdminFlight` owns collision state;
`AdminFlightController` owns local movement constraints and restores normal movement
when the mode ends. Training, automatic kicking and manual kick timing stop during
flight. These tools do not change the saved world or write progression to ProfileStore.

`Admin` uses the existing RemoteFunction: `Flight(boolean)` and
`Teleport("World1" | "World2")`. Existing World1 location/training travel remains available.
The Studio preview does not implement normal player unlocks or World2 progression.
