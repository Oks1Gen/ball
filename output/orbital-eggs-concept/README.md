# Orbital Station · яйца и ауры

Концепт для выбора, 1 декабря 2026. [Лист из шести эскизов](orbital-eggs-v1.png) · [Проба аур в Studio](studio/README.md).

## Что работает в Ocean Depths

На одной дуге стоят Kelp, Leviathan, Treasure, Abyss и Jelly. В Studio Play у всех пяти высота модели около 7,5 studs. Подвес и обводка объединяют ряд, а раковины под яйцами связывают весь стенд с морем. Сильнее всего яйца отличают крупные признаки: рога Leviathan, решётка Treasure, ломаные грани Abyss, полупрозрачная оболочка и щупальца Jelly. У Leviathan и Treasure золотистый ореол и бирюзовые блики близки по цвету и принципу движения, поэтому силуэт особенно важен.

| Яйцо | Форма | Аура и частицы |
| --- | --- | --- |
| Kelp | Бирюзовая гранёная скорлупа, золотые листья по диагонали | Мятное дыхание у основания, листья по кругу, золотой планктон вверх и листья вниз |
| Leviathan | Чешуйчатая броня, костяные рога, крупные бирюзовые вставки | Золотистое кольцо и бирюзовый слой вращаются в разные стороны, вокруг мерцают блики чешуи |
| Treasure | Тёмно-синяя скорлупа в золотой решётке с камнями | Встречное движение золотого и бирюзового слоёв, золотая пыль и отдельные блики камней |
| Abyss | Тёмные ломаные пластины, яркие голубые швы | Две холодные спирали вращаются навстречу и стягиваются, вокруг дрейфуют осколки |
| Jelly | Прозрачная сиреневая оболочка, голубые волны, щупальца | Голубое кольцо расширяется и сжимается, сиреневый слой крутится, вверх плывут светящиеся звёздочки |
| Pearl | Отдельная светлая жемчужина в раскрытой раковине | В проверенном Play у станции свой корпус и отсутствует набор аур общей пятёрки. В исходнике для нового шаблона предусмотрены лёгкий подъём, поворот и наклон. Новый шаблон оценивался по сохранённому рендеру |

Пятёрка вблизи сочетает клиентскую левитацию с небольшим поворотом, пульсирующий контур, два слоя текстур на плоскости под яйцом, два орбитальных источника частиц и дополнительный слой мелких частиц. В исходнике свечение и частицы включаются при видимости и на дистанции до 90 studs, анимация модели работает до 120 studs. Осмотр Play частично перекрывало окно Welcome Back, поэтому конкретные траектории и условия работы сверены по контроллерам, а не оценены по чистому клипу.

[Blender-линейка](../../Assets/OceanDepths/Eggs/work/lineup-front.png) · [Рендер Pearl](../../Assets/OceanDepths/PearlEggStage/work/pearl-egg-preview.png) · [Ocean eggs](../../docs/ocean-eggs.md) · [EggDisplay](../../RojoTest/src/client/Controllers/EggDisplay.luau) · [EggAura](../../RojoTest/src/client/Controllers/EggAura.luau)

## Линейка Orbital Station

Пять основных яиц идут от оборудования станции к небесным телам и солнечному реактору. Eclipse можно поставить отдельно, как композиционный акцент по примеру Pearl. Роли и названия рабочие. Размеры, цены и питомцы требуют отдельного решения.

| Яйцо | Корпус | Что движется на витрине |
| --- | --- | --- |
| **Probe** · зонд | Кобальтовый корпус, белые секции, один крупный тёмный объектив и две прямоугольные боковые скобы | Мятная пунктирная дуга один раз пробегает по кромке пьедестала. Короткий проблеск в объективе завершает проход |
| **Comet** · комета | Тёмное каменное ядро и три крупные ледяные грани, направленные по диагонали назад | Узкий голубой хвост вытягивается в одну сторону и тает с кончика. Из хвоста отделяются редкие ледяные крупинки |
| **Saturn** · Сатурн | Песочно-кремовые полосы и широкое наклонное кольцо с просветом по обеим сторонам | По кольцу медленно идут два маленьких спутника. Точки отражённого света следуют за ними |
| **Jovian Storm** · шторм Юпитера | Широкие кремовые и терракотовые полосы, крупный красный овал шторма | Один облачный пояс обтекает корпус. Внутренний завиток вращается внутри красного глаза, кромка пятна иногда вспыхивает |
| **Helios** · солнечный реактор | Янтарное ядро видно через крупные проёмы трёх графитовых рёбер | Индикаторы пьедестала загораются по очереди. Между рёбрами пробегают короткие оранжевые плазменные дуги, затем ядро возвращается к спокойному свету |
| **Eclipse** · затмение | Две смещённые половины цвета ночного неба с узкой светлой щелью, сбоку тёмный спутник | Спутник медленно пересекает часть серпа. На выходе на конце серпа появляется короткий белый блик, затем свет стихает |

В качестве основы витрины подойдут низкие бело-синие стыковочные платформы с матовой кромкой. Начальный масштаб для сравнения — 7,5 studs корпуса, как у общей морской пятёрки. Кольцо Saturn и хвост Comet выступают в стороны, поэтому при компоновке им нужен просвет до соседнего яйца и подписи. Яркие линии на светлых деталях стоит отделять тёмным кантом. На общем плане каждому яйцу достаточно одного крупного движения, а мелкие частицы читаются при приближении.

Для первой примерки подходят **Probe, Saturn и Helios**. Вместе они проверяют три разных силуэта, холодный и тёплый акценты, спокойный скан, непрерывную орбиту и короткий импульс. Saturn связывает витрину с одноимённой зоной, Helios — с Солнцем за Меркурием. Для Helios характер задаёт видимое через рёбра ядро, поэтому он отличается от короны Solar Crown из Football City. Eclipse держится на частичном перекрытии светлого серпа и визуально отличается от звёздного вихря ворот.

[Orbital Station](../../docs/orbital-station.md) · [Сатурн на трассе](../orbital-station-play/saturn-sector.png) · [Солнечный финиш](../orbital-station-play/solar-finish.png)

### Внешние референсы

- Для широкого наклонного кольца и просвета по краям корпуса. [Сатурн с Cassini](https://science.nasa.gov/resource/the-greatest-saturn-portraityet/)
- Для одного крупного глаза и слоистых полос. [Большое красное пятно, Juno](https://science.nasa.gov/photojournal/the-great-red-spot/) · [Портрет Юпитера, Cassini](https://science.nasa.gov/resource/cassini-jupiter-portrait/)
- Для вытянутого силуэта хвоста и концентрации света у ядра. [Хвосты кометы NEOWISE](https://science.nasa.gov/image-article/apod-2020-july-11-the-tails-of-comet-neowise/)
- Для контраста тёмного диска и светлой кромки, которая появляется из-за него. [Кадры солнечного затмения, NASA](https://science.nasa.gov/feature/solar-eclipse-guide/)

Лист передаёт форму, палитру и отдельные моменты эффектов. На Comet лента выглядит толстой и почти неподвижной, поэтому для модели характер задают ледяные грани, а ленту из таблицы следует собрать отдельным направленным эффектом. У Jovian Storm белый пояс на эскизе показан объёмным, а в рабочем варианте предлагается тонкий облачный слой.

## Промпт листа

Встроенный imagegen. Источники стиля — фронтальный рендер пятёрки Ocean Depths и игровой кадр сектора Saturn.

> Create one wide landscape premium stylized 3D concept board for BALL, the Roblox football simulator's third world ORBITAL STATION. Two supplied internal artwork images are style inputs only: image 1 Ocean Depths egg lineup defines the collectible egg size, faceted bevels, clear big shapes, toy-like colored surfaces, equal-scale presentation; image 2 current Orbital Station game screenshot grounds the environment's clean near-white station panels, midnight-blue metal, sparse black space and graphic planets. Design entirely original objects. 3 columns × 2 rows, equal cells, six upright unmistakably EGG-shaped collectibles (peaked oval, not spheres or characters), clearly separate, large at equal scale, same three-quarter product camera, hovering a small distance over subtle round low white/navy station plinths. Plain dark blue midtone backdrop and soft shadows, rim-lit, generous margins. Each cell has ONLY its clear small clean English label below its egg, exactly these labels and order: top left PROBE, top middle COMET, top right SATURN; bottom left JOVIAN STORM, bottom middle HELIOS, bottom right ECLIPSE. No other typography. Each VFX shown as a single restrained frozen motion cue with dark outline separation, transparent subtle lines, no oversized glows. 1 PROBE cobalt and ice-white chunky service hatch segmented like 3 big plates, oversized circular dark camera port in front, two compact square side brackets, mint single dotted horizontal ping skimming its pedestal. 2 COMET frosted cyan asymmetrical icy egg, 3 very large clear triangular ice fins swept diagonally backwards and a one-sided clean ice ribbon tail, broad faceted chisel cuts, a small dark slate rocky nose. 3 SATURN warm ivory/golden banded egg plus ONE bold continuous wide tilted flat tan ring, clearly visible negative space with ring to the sides on both ends, a small pair of understated orbiting moons, gold without excessive shine. 4 JOVIAN STORM stone-cream and rust terracotta broad zonal shell bands plus one huge bright coral oval storm eye inset near center front, one narrow cloud belt wrapping the egg horizontally, strong dark seam, NO planet ring. 5 HELIOS spherical-looking elongated bright amber energy core visibly in a charcoal-graphite egg-shaped industrial energy cage, three thick dark curved containment fins with clear air gaps, small copper details, restrained attached orange plasma arches in these gaps, subtle sequential amber ticks on its pedestal, no royal crown, no magma rock texture. 6 ECLIPSE matte deep navy egg visibly made of two clean thick offset halves with one strong thin diagonal crescent of ivory light in the slit, the crescent only partially encircles the egg, one dark moonlike occluder crossing the front at its side; almost no particles, no purple vortex. All six eggs vary in BLACK SILHOUETTE via their primary forms or one large addition while retaining their eggshell DNA. Large clean bevels and slightly faceted curved surfaces, readable from game camera with scarcely any greebles, accessible stylized 3D model reference, differentiated chroma, contrast and construction familiar to studio-made Roblox collectibles. No starfield clutter, no neon clouds, no haze concealing any egg.
