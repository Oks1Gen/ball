# Orbital Station · детализированные яйца

Шесть редактируемых моделей по [концепту Orbital Station](../../../output/orbital-eggs-concept/README.md). Порядок общего плана слева направо — Probe, Comet, Saturn, Jovian Storm, Helios, Eclipse.

[Спереди](work/lineup-front.png) · [Сзади](work/lineup-back.png) · [Первые три крупно](work/detail-left.png) · [Последние три крупно](work/detail-right.png)

| Яйцо | Детали модели | GLB | FBX |
| --- | --- | --- | --- |
| Probe | Кобальтовый корпус, двойная оптика, вентиляционные прорези, мятные индикаторы и выгравированные схемы на панелях | [Probe](model/probe.glb) | [Probe](model/probe.fbx) |
| Comet | Ледяные пластины, бирюзовые трещины с тёмной подложкой, гранёный метеорит и скошенные назад кристаллы | [Comet](model/comet.glb) | [Comet](model/comet.fbx) |
| Saturn | Разноцветные атмосферные полосы, наклонное многослойное кольцо с тёмным делением и два спутника | [Saturn](model/saturn.glb) | [Saturn](model/saturn.fbx) |
| Jovian Storm | Кремовые и терракотовые волны, светлый спиральный глаз на обеих сторонах и короткие облачные гребни ниже пятна | [Jovian Storm](model/jovian-storm.glb) | [Jovian Storm](model/jovian-storm.fbx) |
| Helios | Янтарное ядро в графитовых рёбрах, медные контакты и разветвлённые дуги в проёмах | [Helios](model/helios.glb) | [Helios](model/helios.fbx) |
| Eclipse | Две смещённые половины с инкрустацией созвездий, золотой серп и тёмный спутник | [Eclipse](model/eclipse.glb) | [Eclipse](model/eclipse.fbx) |

[Редактируемая сцена Blender](model/orbital-eggs.blend) содержит шесть отдельных коллекций с корпусами и материалами. Спутники Saturn и Eclipse и плазменные дуги Helios находятся в отдельных объектах, пригодных для дальнейшей анимации. Пьедесталы и свет входят только в рендеры.

Детали построены геометрией и материалами Blender. Оси Blender — X вправо, −Y вперёд, Z вверх. Единый масштаб временного Studio-превью — ×1,65, около 7,2 studs на базовый корпус. Emissive-слои GLB описывают авторскую яркость. В Studio превью использует Neon лишь для выделенных световых деталей, а яркость картинок также зависит от среды.

Проверены треугольники, наборы материалов и габариты после повторного импорта всех 12 файлов. Наибольшее отклонение границы при обмене меньше 0,000001 единицы Blender. Максимум на материал — 4 772 треугольника, максимум на яйцо с отдельными акцентами — 15 176 у Helios. [Отчёт геометрии](work/geometry.json) · [Обратный импорт](work/roundtrip.json).

До установки модели проверялись по одной на временной клиентской витрине. У Comet светятся трещины, а на крупных кристаллах остаются грани. У Helios дуги отделены от янтарного ядра. После исправления направления граней у Eclipse видны звёздные точки, а у Jovian Storm рельефная спираль окружает цветной центр. Кадр Jovian Storm обрезан по границам активного изображения Studio.

[Studio · Probe](work/probe-studio-play.png) · [Comet](work/comet-studio-play.png) · [Saturn](work/saturn-studio-play.png) · [Jovian Storm](work/jovian-storm-studio-play.png) · [Helios](work/helios-studio-play.png) · [Eclipse](work/eclipse-studio-play.png)

## Установка в Orbital Station

Загружены шесть Model-ассетов на аккаунт MMA_AMM19 по согласованию. Studio вернула 37 MeshParts с исходной геометрией и серым материалом. Шаблоны Rojo восстановили цвета Blender, Neon и ориентацию. Повторная сборка шаблонов выполняется скриптом `work/make_templates.py` из GLB и [записи импорта с ID](work/studio-import.json).

В свежем PC Play клиент загрузил 37 из 37 ссылок на меши. Пять основных яиц сохранили существующие покупки и награды. Eclipse поставлен на отдельный декоративный док. [Устройство мира](../../../docs/orbital-station.md).

[Основная витрина в игре](work/installed-egg-row.png) · [Центр витрины крупным планом](work/installed-egg-row-close.png) · [Eclipse у шлюза](work/installed-eclipse.png) · [Запись в Update Log](work/installed-update-log.png)
