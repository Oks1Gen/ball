# Питомцы премиальных яиц BALL

## Наборы от 13 декабря 2026 года

[Актуальное сравнение размеров в Play](concepts-2026-12-13/SizeMatch-play.jpg) — первые две модели из Ocean Depths и десять новых. Куб 1,8 студa с центром на высоте 1,05, привязка HatchBodyCenter. Стенды используют масштаб спутника. Первые обзорные снимки ниже показывают форму до выравнивания масштаба.

- [Gilded Sun Vault в Play](concepts-2026-12-13/GildedSunVault-play.jpg) — Ember Panda, Dawn Stag, Forge Rhino, Solar Cobra, Zenith Peacock.
- [Moonwake Pearl в Play](concepts-2026-12-13/MoonwakePearl-play.jpg) — Lunar Seal, Prism Betta, Bloom Anemone, Glacier Hammerhead, Opal Sea Angel.

В каждой покупке гарантированы все пять. Питомцы предыдущих наборов сохранены в каталоге для инвентарей и ранее зарезервированных наград. Eclipse и AdminEgg сохранили свои награды.

В папке [исходников](concepts-2026-12-13/) лежат эскизы, десять файлов Blender и сборщик. Из корня игры запустить `blender -b --factory-startup --python-exit-code 1 --python Assets/Pets/PremiumEggReferences/concepts-2026-12-13/build.py` с Node.js в PATH. Для одной модели добавить, например, `-- DawnStag`. Сборка заменяет соответствующие .blend и три файла в RojoTest/src/server/PremiumOfferMeshes. Рисунок хранится в атрибуте цвета вершин Glaze. Свечение и внешняя аура отделены от корпуса. Индивидуальные параметры перелива задаёт PremiumPetEffects.

## Исходная коллекция и действующая пара Eclipse

[Общий лист v2](v2/overview.jpg) · [Промпты ImageGen v2](v2/prompts.json)

У всех шести питомцев один кубический корпус с небольшим скруглением,
крупные глаза и короткие лапы или плавники. На каждом листе есть вид спереди
и профиль в одной позе и масштабе. Ауры показаны вокруг корпуса, чтобы
моделировщик мог отдельно прочитать геометрию и свет.

| Яйцо | Питомец | Аура и свет |
| --- | --- | --- |
| Gilded Sun Vault | [Helio Griffin](v2/helio-griffin.png) | Солнечный диск, золотые дуги у крыльев и мелкие искры |
| Gilded Sun Vault | [Citrine Pangolin](v2/citrine-pangolin.png) | Янтарная спираль вокруг корпуса, огранённые блёстки и подсветка чешуи |
| Moonwake Pearl | [Moonlace Sea Bunny](v2/moonlace-sea-bunny.png) | Перламутровая лента, прозрачные пузырьки и бирюзовая кромка |
| Moonwake Pearl | [Tideglass Otter](v2/tideglass-otter.png) | Водяные завитки, круги под лапами и светящаяся жемчужина |
| Eclipse | [Umbra Fennec](v2/umbra-fennec.png) | Ореол затмения за ушами, бирюзовые точки созвездий и золотой серп |
| Eclipse | [Pulsar Beetle](v2/pulsar-beetle.png) | Голубая и фиолетовая орбиты, световые швы панциря и звёздные искры |

Форму и посадку мордочки сверили с моделями Solar Crown и Void и с
разворотами Jelly. У каждого питомца сохранилась своя крупная деталь
силуэта: крылья, чешуя, жабры, хвост, уши или усики. Для космической
пары цвет и световые акценты взяты из оформления Eclipse в Orbital Station.

[Модели BALL и каталоги](../README.md) · [Сцена питомцев Ocean Depths](../World2/models-v1/preview.png) · [Eclipse в Orbital Station](../../OrbitalStation/Eggs/work/installed-eclipse.png)

## Модели Blender и экспорты

[Обзор моделей спереди и в профиль](work/blender-overview.jpg). Каждый исходник содержит корпус, светящиеся детали и геометрию ауры. Экспорты GLB и FBX повторно открыты в Blender с проверкой размеров и количества треугольников.

| Яйцо | Исходник Blender | Экспорт |
| --- | --- | --- |
| Gilded Sun Vault | [Helio Griffin](model/HelioGriffin.blend) | [GLB](model/HelioGriffin.glb) · [FBX](model/HelioGriffin.fbx) |
| Gilded Sun Vault | [Citrine Pangolin](model/CitrinePangolin.blend) | [GLB](model/CitrinePangolin.glb) · [FBX](model/CitrinePangolin.fbx) |
| Moonwake Pearl | [Moonlace Sea Bunny](model/MoonlaceSeaBunny.blend) | [GLB](model/MoonlaceSeaBunny.glb) · [FBX](model/MoonlaceSeaBunny.fbx) |
| Moonwake Pearl | [Tideglass Otter](model/TideglassOtter.blend) | [GLB](model/TideglassOtter.glb) · [FBX](model/TideglassOtter.fbx) |
| Eclipse Egg | [Umbra Fennec](model/UmbraFennec.blend) | [GLB](model/UmbraFennec.glb) · [FBX](model/UmbraFennec.fbx) |
| Eclipse Egg | [Pulsar Beetle](model/PulsarBeetle.blend) | [GLB](model/PulsarBeetle.glb) · [FBX](model/PulsarBeetle.fbx) |

До замены Gilded Sun Vault также содержал Sunforge Phoenix, а Moonwake Pearl содержал Royal Medusa. Три яйца показывают Off Sale, пока продажи их товаров выключены в Roblox.
