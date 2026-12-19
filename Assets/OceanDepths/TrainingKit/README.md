# Ocean Depths · мячи и тренировочные дорожки

Актуальное оформление World2 находится в [отдельной сцене Blender](model/Ocean-Training-Reference-Details.blend).
[Утверждённый лист](../../../output/ocean-training-lane-references/approved-detail/all-seven.png)
показывает общий ряд, основные силуэты и отделку. Игровое поле и сетку собирает
`OceanTrainingLanes` по исходным габаритам. Для повторного экспорта деталей
запусти Blender в фоне с `work/reference_lanes.py`. Скрипт сохраняет редакторский
файл и данные 34 мешей для `RojoTest/src/server/OceanTrainingMeshes`.
Борта разделены на опоры и секции, рельеф с фигурными стойками и световые
накладки над цветным стеклом.

[Открыть редакторский файл Blender](model/Ocean-Depths-Balls-and-Training.blend). При открытии активна сцена `01 · Ocean Depths Balls`. Для дорожек выберите `02 · Ocean Depths Training Lanes` в переключателе сцен и нажмите `Home` в 3D-виде, чтобы поместить весь ряд в кадр. Материалы видны в режиме Material Preview.

Каждая модель выделена в отдельную нумерованную коллекцию с корневым Empty. Материалы и 22 карты HD Studs упакованы в файл. Порядок моделей соответствует [комплекту референсов](../Concepts/2026-11-27-balls-and-training/README.md).

## Мячи

Buoy Ball · Puffer Ball · Bowling Ball · Reef Stone · Shell Spiral · Octopus Capsule · Arcade Pinball · Jelly Core · Trench Relic · Crown Pearl.

Общий максимальный диаметр от центра модели составляет 1,458 stud в масштабе витрины World2. У Bowling Ball три настоящих углубления. У Jelly Core медуза смоделирована объёмно внутри стеклянной сферы. У Crown Pearl жемчужина расположена между створками. Лицевая сторона фугу направлена по `−Y`, объёмный рисунок кожи и кремового живота продолжается на тыльной стороне.

[Мячи 01–05](work/renders/balls-01-05.png) · [Мячи 06–10](work/renders/balls-06-10.png) · [Обратный ракурс 01–05](work/renders/balls-01-05-reverse.png) · [Обратный ракурс 06–10](work/renders/balls-06-10-reverse.png).

## Дорожки

Coral Reef · Kelp Forest · Sunken Fleet · Lost City · Jellyfish Canyon · Abyssal Vents · Pearl Grotto.

Единица Blender соответствует одному игровому stud. Ширина полосы 7,8 stud, длины от 20,4 до 34,8 stud, шаг сборки 10,2 stud между осями. Входы выровнены, ворота на дальних концах. Проём и положение цели перенесены из Studio. Геометрия дорожки, сетка ворот и декор редактируются отдельно.

На полях уложено по восемь целых stud в ряду. Шаг 0,9 stud и повтор карты 3,6 stud соответствуют действующему материалу World2. По бокам и на дальних неполных участках предусмотрены гладкие дренажные полосы. Цветные карты используют оригинальный AO Diffuse, рельеф — оригинальный Smooth Normal. [Источник и MIT-лицензия HD Studs](../../Materials/HDStuds/README.md).

[Общий вид](work/renders/training-overview.png) · [Дорожки 01–04](work/renders/training-shallow.png) · [Дорожки 05–07](work/renders/training-deep.png) · [Деталь входа и studs](work/renders/training-studs-entry.png) · [Ворота Abyssal Vents](work/renders/training-vents-goal.png).

## Дым для этапа Roblox

Три Empty `VFX_Vent_Smoke_01`–`03` стоят внутри открытых жерл Abyssal Vents. Локальная ось `+Z` Blender направлена вверх. Излучатели создаются в Roblox на отдельных Attachments. Для эффекта подойдут короткие полупрозрачные серо-лиловые шлейфы с небольшим подъёмом и рассеиванием над трубой. Плоскость сетки и подпись должны оставаться читаемыми. Координаты и размеры устьев доступны в Blender и частично продублированы в [отчёте проверки](work/verification.json).

Редакторский файл проверен повторным открытием в Blender 5.3. Импорт должен отдельно проверить материалы, коллизии и читаемость с игровой камеры Studio.
