--!strict
-- Single source of player-facing releases, versions and credits.
-- Maintenance contract: docs/update-log.md and AGENTS.md.
export type Category = "New" | "Improved" | "Fixed"
export type Author = { name: string, userId: number? }
export type Credit = { author: string, role: string }
export type Change = {
	id: string,
	category: Category,
	summary: string,
	details: string?,
	credits: { Credit },
}
export type Release = {
	id: string,
	date: string, -- ISO date in Europe/Moscow, independent of the player's timezone.
	version: string, -- Numbers only; the UI supplies the v prefix.
	title: string,
	published: boolean, -- Freeze only after an explicitly authorized game publication.
	changes: { Change },
}
export type Day = { date: string, releases: { Release } }

local UpdateLog = {}
UpdateLog.MaxVisibleDays = 4
UpdateLog.Categories = { "New", "Improved", "Fixed" } :: { Category }
UpdateLog.Authors = {
	dakemo = { name = "Dakemo555", userId = 11789507527 },
	mmaAmm19 = { name = "MMA_AMM19", userId = 11792184677 },
} :: { [string]: Author }

UpdateLog.Releases = {
	{
		id = "2026-12-17-v0.20.0",
		date = "2026-12-17",
		version = "0.20.0",
		title = "Tap to Hatch",
		published = false,
		changes = {
			{
				id = "tap-hatch-tiers",
				category = "Improved",
				summary = "Reveal one rarity at a time",
				details = "MMA_AMM19 suggested revealing each rarity with a tap while keeping the original eggs and sounds. Watch the odds roll and the cracks spread. In a triple hatch, each pet breaks out at its own tier. Tapping reveals your reward without changing the odds.",
				credits = { { author = "mmaAmm19", role = "Suggested tap-by-tap rarity reveals" } },
			},
		},
	},
	{
		id = "2026-12-16-v0.19.1",
		date = "2026-12-16",
		version = "0.19.1",
		title = "Egg Hatching",
		published = false,
		changes = {
			{
				id = "egg-shell-reveals",
				category = "Improved",
				summary = "Hatch odds & eclipse reveals",
				details = "MMA_AMM19 suggested slower hatches with white light shining through the cracks and asked that every egg keep its original colors as it splits. MMA_AMM19 chose the Eclipse reveal and suggested rolling digits and rising sounds. Watch the odds counter grow in stages and listen for higher notes before your pet lights up.",
				credits = {
					{ author = "mmaAmm19", role = "Chose Eclipse, shell cracks and the odds counter" },
				},
			},
		},
	},
	{
		id = "2026-12-15-v0.19.0",
		date = "2026-12-15",
		version = "0.19.0",
		title = "Perfect Kicks & Pet Teams",
		published = false,
		changes = {
			{
				id = "pet-team-progression",
				category = "New",
				summary = "Level up pets and build matching teams",
				details = "MMA_AMM19 requested pet levels, locks, team comparisons, mutation bonuses and Pet Index rewards. Kick to earn XP, match three mutations for a bonus and claim Shards as you discover pets.",
				credits = { { author = "mmaAmm19", role = "Requested all five pet features" } },
			},
			{
				id = "pet-reveal-scenes",
				category = "Improved",
				summary = "Smoother wheel stops and glowing pet capsules",
				details = "MMA_AMM19 suggested a fixed pointer and a more gradual slowdown for both wheels. Watch the wheel coast to a stop before your pet appears in a glowing capsule with effects for its mutation or upgrade. MMA_AMM19 supplied the wheel clicks, victory fanfare and miss sound.",
				credits = { { author = "mmaAmm19", role = "Suggested the wheel motion, capsule and pet effects" } },
			},
			{
				id = "workshop-mutation-cards",
				category = "Improved",
				summary = "Egg portraits, personal pet styles and workshop fixes",
				details = "MMA_AMM19 shared the egg portrait reference and requested brighter rays that spin clockwise behind pets. Drop odds stay fixed. MMA_AMM19 also suggested individual pet details and curved labels, and reported Bloom Fox’s misaligned eyes and the Unequip issue. Cards and displays share markings and effects. Equip and Unequip work on the card, and displays face the path.",
				credits = {
					{ author = "mmaAmm19", role = "Suggested individual looks and matching display effects" },
				},
			},
			{
				id = "fixed-lane-rates",
				category = "Improved",
				summary = "Fixed Skill boosts for two training lanes",
				details = "MMA_AMM19 set Glitch Arcade to 24x Skill and Candy Conveyor to 64x Skill. The signs and shop now show the same multiplier you earn, regardless of rebirths.",
				credits = { { author = "mmaAmm19", role = "Set the two lane multipliers" } },
			},
			{
				id = "perfect-strikes",
				category = "New",
				summary = "Smoother ball flight and elemental kicks",
				details = "MMA_AMM19 reported stutters after bounces and requested Perfect combos, animated results and brighter team effects. The ball keeps its forward speed through bounces. Chain 2, 3, 5 or 10 Perfect kicks and match three mutations for glowing rings.",
				credits = { { author = "mmaAmm19", role = "Reported flight stutters and requested kick effects" } },
			},
		},
	},
	{
		id = "2026-12-14-v0.18.2",
		date = "2026-12-14",
		version = "0.18.2",
		title = "Egg Hatching, Pet Previews and World Colors",
		published = false,
		changes = {
			{
				id = "world-colors",
				category = "Improved",
				summary = "New colors across all three worlds",
				details = "MMA_AMM19 picked the colors for the new look. Look for lime pitches in Football City, turquoise reefs in Ocean Depths and violet skies at Orbital Station. The same colors carry through to menus, kick power and pet effects.",
				credits = {
					{ author = "mmaAmm19", role = "Chose the color reference for the game" },
				},
			},
			{
				id = "pet-form-looks",
				category = "Fixed",
				summary = "Smoother egg hatches and pet effects",
				details = "MMA_AMM19 suggested gentler landings and shakes that match each crack. Hatches keep their pace at lower frame rates and the glass sound is gone. They also suggested glowing pet forms and floating silhouettes. Golden, Diamond and Rainbow effects match across Pets, Craft and equipped pets. Silhouettes now stay above Gilded Sun Vault and Moonwake Pearl.",
				credits = {
					{ author = "mmaAmm19", role = "Suggested hatch timing, pet auras and silhouettes" },
				},
			},
			{
				id = "workshop-path-previews",
				category = "Improved",
				summary = "Pet Workshop wheels and 3D prizes",
				details = "MMA_AMM19 suggested evenly spaced power icons and glowing pet capsules. The outer track shows each mutation’s odds. Watch the pointer settle and your 3D pet appear. Cosmic pets get a golden orbit and twinkling stars.",
				credits = {
					{ author = "mmaAmm19", role = "Station layout, wheels and 3D reveals" },
				},
			},
			{
				id = "ocean-kick-line",
				category = "Fixed",
				summary = "Ocean Depths kick line fixed",
				details = "You can still use the full Kick Zone. Only the ball crosses the line onto the course.",
				credits = {
					{ author = "mmaAmm19", role = "Reported the missing barrier in Ocean Depths" },
				},
			},
			{
				id = "shop-offer-details",
				category = "Fixed",
				summary = "Glitched Dragon and egg previews",
				details = "MMA_AMM19 suggested the glowing Glitched Dragon and asked to see every guaranteed pet at premium egg stands. Look for its pixel wings and floating horn tip. The Premium Egg also includes Royal Medusa. Skill pack listings now match the 500K, 1M and 2M rewards.",
				credits = {
					{ author = "mmaAmm19", role = "Suggested dragon lights and egg previews" },
				},
			},
		},
	},
	{
		id = "2026-12-13-v0.18.1",
		date = "2026-12-13",
		version = "0.18.1",
		title = "Sun and Pearl Pets",
		published = false,
		changes = {
			{
				id = "sun-pearl-pet-sets",
				category = "New",
				summary = "Five new pets in each Sun and Pearl egg",
				details = "Each egg gives all five pets. Look for Zenith Peacock in Gilded Sun Vault and Opal Sea Angel in Moonwake Pearl. Their bodies match the size of other pets, even with wide wings or tails. Your previous pets stay in your collection.",
				credits = {
					{ author = "mmaAmm19", role = "Chose the pet sets and shifting glow" },
				},
			},
			{
				id = "candy-conveyor-detail",
				category = "Improved",
				summary = "Candy Conveyor gets a sweeter look",
				details = "Follow the candy cane arches to the goal in Ocean Depths. Look for swirls, stars and sprinkles on the gumballs spinning between the wafer towers!",
				credits = {
					{ author = "mmaAmm19", role = "Requested more detail on Candy Conveyor" },
				},
			},
			{
				id = "sun-vault-shell",
				category = "Fixed",
				summary = "Gilded Sun Vault fixed",
				details = "The four gold panels close around the sun without crossing. The diamond latch moves with the two front panels.",
				credits = {
					{ author = "mmaAmm19", role = "Reported the overlapping gold panels" },
				},
			},
			{
				id = "skill-pack-amounts",
				category = "Improved",
				summary = "New Skill pack amounts",
				details = "The buttons at the bottom of the screen and the shop now show +500K, +1M and +2M Skill.",
				credits = {
					{ author = "mmaAmm19", role = "Chose the three new Skill amounts" },
				},
			},
		},
	},
	{
		id = "2026-12-12-v0.18.0",
		date = "2026-12-12",
		version = "0.18.0",
		title = "Striker 10 Awakens",
		published = false,
		changes = {
			{
				id = "themed-egg-hatching",
				category = "Improved",
				summary = "Every egg has a scene of its own",
				details = "Common pets pop right out. Each rarity adds a bigger jump and shake. Watch for a peek before a Legendary or higher pet bursts out! Pet textures load ahead of the reveal. Your pets keep floating while you decide what to open next.",
				credits = {
					{ author = "mmaAmm19", role = "Themed hatch scenes and peek animation direction" },
				},
			},
			{
				id = "world1-training-lanes",
				category = "Improved",
				summary = "World 1 training lanes come alive",
				details = "Discover new flower beds, curling waves, cut ice and volcanic ridges on the World 1 pitches. Glitch Arcade now lights up with animated rails, a dancing equalizer and pixel fireworks when you score!",
				credits = {
					{ author = "mmaAmm19", role = "Training lane concept and art direction" },
				},
			},
			{
				id = "striker10-super-kick",
				category = "Improved",
				summary = "Striker 10 takes the super kick",
				details = "Striker 10 starts faster on repeat kicks. Hear the ball hit the turf and the striker speak under the scarlet moon. MMA_AMM19 supplied the striker, face and audio references, directed the slow-motion shots and chose English subtitles. Each manual kick still has a 1 in 100 chance to trigger the 5× boost.",
				credits = {
					{ author = "mmaAmm19", role = "Directed the cutscene and chose English subtitles" },
				},
			},
		},
	},
	{
		id = "2026-12-10-v0.17.0",
		date = "2026-12-10",
		version = "0.17.0",
		title = "Premium Training and Eggs",
		published = false,
		changes = {
			{
				id = "animated-premium-training-lanes",
				category = "New",
				summary = "Three animated training lanes",
				details = "MMA_AMM19 chose the lane themes and directed the Glitch Arcade cabinet and Candy Conveyor wrapping station. Glitch Arcade's arrows start inside the painted lines. Candies hop onto the belts, and Gravity Rift's rocks drift around a black hole. Each lane adds 25% Skill based on your best regular lane in that world.",
				credits = {
					{ author = "mmaAmm19", role = "Directed the arcade and candy designs" },
				},
			},
			{
				id = "animated-premium-egg-stands",
				category = "New",
				summary = "Six new pets with auras",
				details = "MMA_AMM19 directed the egg displays, pet designs and effects. Gilded Sun Vault adds Helio Griffin and Citrine Pangolin, Moonwake Pearl adds Moonlace Sea Bunny and Tideglass Otter, and Eclipse Egg guarantees Umbra Fennec and Pulsar Beetle. Their auras shimmer, flare on kicks and light up each hatch. Sunforge Phoenix and Royal Medusa are still included in their eggs.",
				credits = {
					{ author = "mmaAmm19", role = "Directed the egg displays, pet designs and auras" },
				},
			},
			{
				id = "themed-lobby-portals",
				category = "Improved",
				summary = "Matching lobby and goal portals",
				details = "MMA_AMM19 chose matching portal effects and asked for stronger vortices at the larger goals. Watch foam spiral into the water gate at City Stadium and sparks disappear into the purple portal at Pearl Grotto.",
				credits = {
					{ author = "mmaAmm19", role = "Directed the matching portal effects and stronger goal visuals" },
				},
			},
			{
				id = "lighter-kick-and-goal-effects",
				category = "Improved",
				summary = "Smoother kicks and goal transitions",
				details = "MMA_AMM19 reported freezes during kicks and requested a performance pass. Fast-kick effects are prepared ahead, the course loads ahead of the ball, and goal portals load the next world during the transition.",
				credits = {
					{ author = "mmaAmm19", role = "Reported the kick hitch and requested the performance pass" },
				},
			},
			{
				id = "faster-map-entry",
				category = "Fixed",
				summary = "Faster entry to Football City",
				details = "MMA_AMM19 reported that the map took too long to load. The starting area is ready sooner, and pet models load while you play.",
				credits = {
					{ author = "mmaAmm19", role = "Reported slow map loading" },
				},
			},
		},
	},
	{
		id = "2026-12-09-v0.16.6",
		date = "2026-12-09",
		version = "0.16.6",
		title = "Ocean Depths Training",
		published = false,
		changes = {
			{
				id = "ocean-training-sculptural-lanes",
				category = "Improved",
				summary = "Seven redesigned Ocean Depths training lanes",
				details = "MMA_AMM19 approved the seven lane designs and asked for more detail and glow. Look for coral polyps, kelp shoots, lanterns, jade seals, jelly polyps, glowing vents, and seed pearls at the entrances and goals. Bubbles, pollen, embers, and moving light bring each lane to life.",
				credits = {
					{ author = "mmaAmm19", role = "Approved the designs and directed the detail and lighting pass" },
				},
			},
			{
				id = "forward-ball-spin-on-kicks",
				category = "Improved",
				summary = "Fast forward spin on kicks",
				details = "MMA_AMM19 chose a fast forward spin that settles across the bounces. The ball spins fastest right after the kick and stops spinning before its final landing.",
				credits = { { author = "mmaAmm19", role = "Approved the kick spin and bounce timing" } },
			},
		},
	},
	{
		id = "2026-12-08-v0.16.5",
		date = "2026-12-08",
		version = "0.16.5",
		title = "Clearer First Goals",
		published = false,
		changes = {
			{
				id = "focused-ball-shop-labels",
				category = "Fixed",
				summary = "Ball shop labels are easier to read",
				details = "MMA_AMM19 approved the shop readability update. Look for the Ball Shop sign, then approach a ball to see its training bonus, price, and unlock requirement.",
				credits = { { author = "mmaAmm19", role = "Approved the shop readability update" } },
			},
			{
				id = "local-manual-kick-best",
				category = "Improved",
				summary = "See your manual kick best in each world",
				details = "MMA_AMM19 approved clearer shop goals. The HUD shows your manual best in the current world and the distance that unlocks the next shop tier.",
				credits = { { author = "mmaAmm19", role = "Approved clearer shop goals" } },
			},
			{
				id = "first-ball-and-egg-goals",
				category = "Improved",
				summary = "Clearer goals for your first ball and eggs",
				details = "MMA_AMM19 approved the first-goal improvements. Football City shows how many Wins you still need, and Ocean Depths points you from your first kick to a Kelp Egg.",
				credits = { { author = "mmaAmm19", role = "Approved the first-goal improvements" } },
			},
			{
				id = "loading-and-gameplay-performance",
				category = "Improved",
				summary = "Faster loading and less background work",
				details = "MMA_AMM19 requested a performance pass. The game opens when your character and starting field are ready, and Ocean Depths, the HUD, and shots use less background processing.",
				credits = { { author = "mmaAmm19", role = "Requested the performance improvements" } },
			},
			{
				id = "hatch-and-super-kick-pacing",
				category = "Improved",
				summary = "Faster egg hatches and clearer super kicks",
				details = "MMA_AMM19 requested a faster repeat hatch and a clearer super kick. Familiar eggs open quickly for ordinary rewards, and rare pets get a longer reveal. Super kicks reach the ball sooner and show the distance at landing.",
				credits = { { author = "mmaAmm19", role = "Requested the hatch and super kick improvements" } },
			},
		},
	},
	{
		id = "2026-12-07-v0.16.4",
		date = "2026-12-07",
		version = "0.16.4",
		title = "World Visibility",
		published = false,
		changes = {
			{
				id = "world-distance",
				category = "Fixed",
				summary = "Worlds stay out of sight until you visit",
				details = "MMA_AMM19 spotted neighboring worlds in the distance and asked to move them farther apart. Each world now has its own skyline.",
				credits = { { author = "mmaAmm19", role = "Reported the visibility issue" } },
			},
		},
	},
	{
		id = "2026-12-05-v0.16.3",
		date = "2026-12-05",
		version = "0.16.3",
		title = "Ocean Depths Paths & Training",
		published = false,
		changes = {
			{
				id = "ocean-training-biomes",
				category = "Improved",
				summary = "Seven themed training lanes in Ocean Depths",
				details = "MMA_AMM19 chose the seven-biome design and asked for stronger effects as you unlock each lane. Train beneath coral, a sunken ship, glowing jellyfish, and a giant pearl on the final lane.",
				credits = { { author = "mmaAmm19", role = "Chose the design and directed the effects progression" } },
			},
			{
				id = "ocean-training-rebirths",
				category = "Improved",
				summary = "Rebirths unlock Ocean Depths training lanes",
				details = "MMA_AMM19 chose the new unlock requirements. The first lane is free, and the next six open automatically at 20, 25, 30, 35, 40, and 45 rebirths.",
				credits = { { author = "mmaAmm19", role = "Chose the training lane requirements" } },
			},
			{
				id = "ocean-pearl-quay-paths",
				category = "Improved",
				summary = "Ocean Depths gets new lobby paths",
				details = "MMA_AMM19 chose the Pearl Quay design. Explore the bright pearl paving and the seashell mosaic at the lobby crossroads, then follow the blue arrows to the Kick Zone.",
				credits = { { author = "mmaAmm19", role = "Selected the Pearl Quay reference" } },
			},
		},
	},
	{
		id = "2026-12-04-v0.16.2",
		date = "2026-12-04",
		version = "0.16.2",
		title = "World Progression & Displays",
		published = false,
		changes = {
			{
				id = "pearl-egg-aura",
				category = "Improved",
				summary = "Pearl Egg has a shimmering aura",
				details = "MMA_AMM19 asked for a premium look for Pearl Egg. Iridescent ribbons circle the egg as golden glints and bubbles rise from the shell.",
				credits = { { author = "mmaAmm19", role = "Pearl Egg effects direction" } },
			},
			{
				id = "ocean-ball-display-size",
				category = "Fixed",
				summary = "Bigger balls on display",
				details = "MMA_AMM19 spotted the smaller balls in Ocean Depths and chose the Football City display as the size reference. All ten balls on the Ocean Depths stand are now easier to see.",
				credits = { { author = "mmaAmm19", role = "Reported the size mismatch and chose the reference" } },
			},
			{
				id = "rebirth-level-requirement",
				category = "Fixed",
				summary = "Rebirth goals rise by 10 levels",
				details = "MMA_AMM19 chose the 10-level increase and reported that the Rebirth window was stuck at Level 80. The first rebirth requires Level 80, the second Level 90, and the next ones continue in steps of 10.",
				credits = { { author = "mmaAmm19", role = "Rebirth rules and bug report" } },
			},
			{
				id = "world-practice-and-local-shops",
				category = "Improved",
				summary = "World practice and local shops",
				details = "MMA_AMM19 set the pace and revised shop prices. Practice for 25 minutes in Football City and 40 minutes in Ocean Depths to unlock the next world. Each world has its own balls and egg prices, and local kicks unlock more of the shop.",
				credits = { { author = "mmaAmm19", role = "World pacing and shop prices" } },
			},
		},
	},
	{
		id = "2026-12-03-v0.16.1",
		date = "2026-12-03",
		version = "0.16.1",
		title = "Egg Hatching",
		published = false,
		changes = {
			{
				id = "egg-specific-shell-breaks",
				category = "Improved",
				summary = "Unique egg shells with smoother triple hatches",
				details = "MMA_AMM19 asked for each egg to break into its own shell pieces and reported a pause during triple hatches. Meadow scatters leaves, Frost sheds ice plates, and Jelly splits into two halves. The pieces now fly out with less stutter when several eggs open together.",
				credits = { { author = "mmaAmm19", role = "Hatching effects direction and stutter report" } },
			},
		},
	},
	{
		id = "2026-12-02-v0.16.0",
		date = "2026-12-02",
		version = "0.16.0",
		title = "Course Progression",
		published = false,
		changes = {
			{
				id = "world-course-pacing",
				category = "Improved",
				summary = "Train or kick your way to the next world",
				details = "MMA_AMM19 set the pace for Football City and Ocean Depths. Practice on a training lane or finish kicks to unlock the next world. Ocean Depths starts with a short kick and its own course progress.",
				credits = { { author = "mmaAmm19", role = "Course pacing direction" } },
			},
			{
				id = "orbital-eclipse-black-hole",
				category = "Improved",
				summary = "New displays for Pearl and Eclipse Eggs",
				details = "MMA_AMM19 directed both displays. In Ocean Depths, the white Pearl Egg floats over an open shell on a blue and gold pedestal. In Orbital Station, Eclipse Egg twists open around a ring of light and draws stardust and fragments into a black hole.",
				credits = { { author = "mmaAmm19", role = "Pearl and Eclipse Egg art and effects direction" } },
			},
			{
				id = "pet-workshop-chambers",
				category = "Improved",
				summary = "Pet Workshops come to life in all three worlds",
				details = "MMA_AMM19 chose the workshops' designs and directed their effects. Watch the stadium lights charge, bubbles rise past the porthole, and magnetic rings spin around pets in Orbital Station.",
				credits = { { author = "mmaAmm19", role = "Pet Workshop chamber and effects direction" } },
			},
			{
				id = "orbital-station-world-banner",
				category = "Improved",
				summary = "New Orbital Station artwork in Worlds",
				details = "MMA_AMM19 chose a lobby view that matches the first two worlds. The Orbital Station card now shows its violet Kick Zone, training lanes, and Eclipse Egg.",
				credits = { { author = "mmaAmm19", role = "World banner art direction" } },
			},
			{
				id = "orbital-planet-transition-smoothing",
				category = "Fixed",
				summary = "Planets fade smoothly during Orbital Station shots",
				details = "MMA_AMM19 reported that planets jumped as the ball flew between sectors. Neighboring planets now fade into view smoothly during fast shots and on the way back.",
				credits = { { author = "mmaAmm19", role = "Reported the planet transition stutter" } },
			},
		},
	},
	{
		id = "2026-12-01-v0.15.0",
		date = "2026-12-01",
		version = "0.15.0",
		title = "Orbital Station",
		published = false,
		changes = {
			{
				id = "orbital-station-lobby",
				category = "Improved",
				summary = "Explore the new Orbital Station lobby",
				details = "MMA_AMM19 chose Football City's layout and the four-tier perimeter from the first two worlds. Observation windows and radiators frame the training lanes, shops, workshop, and leaderboards. The violet Kick Zone opens onto Neptune, and the airlock opens Worlds.",
				credits = { { author = "mmaAmm19", role = "Lobby layout and perimeter direction" } },
			},
			{
				id = "orbital-planet-installations",
				category = "Improved",
				summary = "Discover eight distinct planetary sectors",
				details = "MMA_AMM19 chose the detailed reference sheets and directed a different location for each planet. Fly past Neptune's shuttle docks, Uranus's gyroscope, Saturn's ring telescopes, Jupiter's storm labs, Mars's rovers, Earth's greenhouses, Venus's thermal arrays, and Mercury's solar observatory.",
				credits = { { author = "mmaAmm19", role = "Planetary reference selection and art direction" } },
			},
			{
				id = "orbital-space-eggs",
				category = "Improved",
				summary = "Six space eggs light up the station",
				details = "MMA_AMM19 directed the brighter, more detailed space eggs. Hatch the familiar pets from Probe, Comet, Saturn, Jovian Storm, and Helios, and look for Eclipse and its golden crescent at the separate display.",
				credits = { { author = "mmaAmm19", role = "Space egg art direction" } },
			},
		},
	},
	{
		id = "2026-11-29-v0.14.0",
		date = "2026-11-29",
		version = "0.14.0",
		title = "Orbital Station",
		published = false,
		changes = {
			{
				id = "orbital-station",
				category = "New",
				summary = "Kick from Neptune to the Sun",
				details = "MMA_AMM19 directed the planet-colored course, space atmosphere, and both travel routes. Unlock Ocean Depths, then select Orbital Station in Worlds or score a manual goal in Pearl Grotto. Eight fields lead from Neptune to Mercury and the solar finish.",
				credits = { { author = "mmaAmm19", role = "Planet course, atmosphere, and world travel direction" } },
			},
			{
				id = "rising-kick-zone-sparks",
				category = "Improved",
				summary = "Golden sparks rise from the Kick Zone",
				details = "MMA_AMM19 directed the stronger upward motion. Golden sparks and short streaks rise from both edges of the Football City Kick Zone.",
				credits = { { author = "mmaAmm19", role = "Kick Zone effects direction" } },
			},
			{
				id = "ocean-shoreline-detail",
				category = "Improved",
				summary = "Ocean Depths glows",
				details = "MMA_AMM19 directed the denser HD Studs shores and the lights of the deep. Fly past luminous colonies, amber vent sparks, and pulsing crystals. In Abyssal Trench, watch for the glow of anglerfish lures.",
				credits = { { author = "mmaAmm19", role = "Shoreline, HD Studs, and deep-sea lighting direction" } },
			},
		},
	},
	{
		id = "2026-11-28-v0.13.0",
		date = "2026-11-28",
		version = "0.13.0",
		title = "Goals into Ocean Depths",
		published = false,
		changes = {
			{
				id = "rare-cinematic-super-kick",
				category = "New",
				summary = "Rare cinematic super kicks",
				details = "MMA_AMM19 supplied the red-eyed artwork and directed the rarity reveal, manga flight, aura and sound. A 1-in-100 roll on each manual kick reveals a shot with five times the launch speed. Hear the turf shake at each bounce and watch the beam and aura fade as the ball returns.",
				credits = { { author = "mmaAmm19", role = "Manga artwork, cinematic and sound direction" } },
			},
			{
				id = "double-perfect-super-kick",
				category = "New",
				summary = "Double Perfect kicks",
				details = "MMA_AMM19 chose the boot charge, faster flight and spatial trail sounds. Land Perfect on both meters to unleash the charge and finish with a stronger bounce. The launch and bounce sounds of your equipped trail follow the ball.",
				credits = { { author = "mmaAmm19", role = "Super-kick effects, pace, and trail audio direction" } },
			},
			{
				id = "football-city-ball-size",
				category = "Improved",
				summary = "Smaller balls in Football City",
				details = "MMA_AMM19 requested smaller Football City balls and reported that balls could sink into the Kick Zone. All ball designs now rest on the surface during setup in both worlds.",
				credits = { { author = "mmaAmm19", role = "Ball size direction and Kick Zone feedback" } },
			},
			{
				id = "equipped-pet-run-animation",
				category = "Improved",
				summary = "Bouncy movement for equipped pets",
				details = "MMA_AMM19 shared the movement reference. Equipped pets bounce and sway at staggered times as you run, then settle into a gentle hover when you stop.",
				credits = { { author = "mmaAmm19", role = "Pet movement reference" } },
			},
			{
				id = "golden-kick-zone",
				category = "New",
				summary = "Score to enter Ocean Depths",
				details = "MMA_AMM19 directed the reef goal and its cinematic finish. Once Ocean Depths is unlocked, a manual goal makes the ball hang in midair before the vortex draws it in. A wave sweeps across the screen to reveal the new world. The Kick Zone sends a golden pulse along its rim as you step in.",
				credits = { { author = "mmaAmm19", role = "Portal, camera, and Kick Zone effects direction" } },
			},
		},
	},
	{
		id = "2026-11-27-v0.10.0",
		date = "2026-11-27",
		version = "0.10.0",
		title = "Ocean Depths and cinematic kicks",
		published = false,
		changes = {
			{
				id = "ocean-depths-pet-collection",
				category = "New",
				summary = "Meet 22 new pets in Ocean Depths",
				details = "MMA_AMM19 requested an ocean pet collection that follows Football City's square pet style. Hatch sea creatures from Kelp, Leviathan, Treasure, Abyss and the new Pearl Egg. The Premium Egg includes both Royal Medusa and Glitched Dragon.",
				credits = { { author = "mmaAmm19", role = "Ocean pet collection and egg direction" } },
			},
			{
				id = "ocean-depths-ball-meshes",
				category = "Improved",
				summary = "Ten new ball designs for Ocean Depths",
				details = "MMA_AMM19 chose the ten designs and asked for them to match the size of Football City balls. Start with Buoy Ball, discover the jellyfish inside Jelly Core, and work your way up to Tide Crown.",
				credits = { { author = "mmaAmm19", role = "Ball designs, progression, and sizing direction" } },
			},
			{
				id = "ocean-pets-hatch-facing",
				category = "Fixed",
				summary = "Consistent sizing for ocean pet reveals",
				details = "MMA_AMM19 reported that ocean pets showed their backs and asked for consistent sizing. The pets face the camera at the same body scale, with room for wide fins and long tails.",
				credits = { { author = "mmaAmm19", role = "Triple hatch feedback and sizing direction" } },
			},
			{
				id = "cinematic-free-kick",
				category = "Improved",
				summary = "A new windup and camera for manual kicks",
				details = "MMA_AMM19 directed the free-kick windup and catch and flagged a false Kick Zone warning. Step onto the zone to start POWER, then time ACCURACY as your player shifts their weight and swings. After the last bounce, see the two-handed catch from the side before the camera moves behind your player.",
				credits = { { author = "mmaAmm19", role = "Free-kick direction and Kick Zone feedback" } },
			},
		},
	},
	{
		id = "2026-11-26-v0.9.0",
		date = "2026-11-26",
		version = "0.9.0",
		title = "Cinematic egg hatching",
		published = false,
		changes = {
			{
				id = "cinematic-egg-hatching",
				category = "Improved",
				summary = "Cinematic egg openings and pet reactions",
				details = "MMA_AMM19 chose the Solar Crown and Jelly reveals, pet reactions and the shaking cinematic counter. Tap to crack the shell and watch the rarity build. Legendary reveals get their own camera moves, shell effects and sounds.",
				credits = { { author = "mmaAmm19", role = "Hatch direction and pet reaction feedback" } },
			},
			{
				id = "pet-workshop-mobile-warning",
				category = "Fixed",
				summary = "Full Pet Workshop warning on phones",
				details = "MMA_AMM19 asked for the full warning to appear before confirmation. Pet Workshop now shows that every selected pet is lost even when crafting fails.",
				credits = { { author = "mmaAmm19", role = "Mobile warning feedback" } },
			},
			{
				id = "pet-workshop-roulette-reveal",
				category = "Improved",
				summary = "Pet Workshop roulette and pet reveals",
				details = "MMA_AMM19 asked for suspense in the original Workshop and a bigger payoff. The reel zooms in on a hidden tile. Once it locks, a spinning silhouette bursts into light, and your pet leaps into view and bounces as it lands.",
				credits = { { author = "mmaAmm19", role = "Workshop reel and pet reveal direction" } },
			},
			{
				id = "mobile-hud-clearance",
				category = "Fixed",
				summary = "Auto Kick and Balls stay clear on phones",
				details = "MMA_AMM19 pointed out that the top buttons covered Auto Kick and the joystick overlapped Balls. Auto Kick now sits below the top buttons, and Balls sits above the joystick area.",
				credits = { { author = "mmaAmm19", role = "Mobile HUD feedback" } },
			},
		},
	},
	{
		id = "2026-11-24-v0.8.1",
		date = "2026-11-24",
		version = "0.8.1",
		title = "Smoother egg hatching",
		published = false,
		changes = {
			{
				id = "smoother-egg-taps",
				category = "Fixed",
				summary = "Smoother egg displays and hatches",
				details = "MMA_AMM19 reported stutters at the Frost and Solar Crown stands and during hatches in Ocean Depths. Display eggs float and turn more smoothly, and jumps and landings are easier to follow when hatching.",
				credits = { { author = "mmaAmm19", role = "Egg display and hatch stutter reports" } },
			},
		},
	},
	{
		id = "2026-11-09-v0.8.0",
		date = "2026-11-09",
		version = "0.8.0",
		title = "A new pet collection",
		published = false,
		changes = {
			{
				id = "forest-egg-pets",
				category = "New",
				summary = "Twenty-five new pets across five eggs",
				details = "Dakemo555 chose the pet designs and bold portraits. Solar Crown Egg hatches Honey Bee, Dawn Chick, Sun Lion, Sky Pegasus and Solar Seraph for 300K Wins. Find Glitched Dragon in the Shop. Pets from earlier eggs get their new looks automatically.",
				credits = { { author = "dakemo", role = "Pet art direction and Solar Crown reward selection" } },
			},
			{
				id = "egg-preview-discoveries",
				category = "Improved",
				summary = "Egg previews with mystery pet silhouettes",
				details = "Dakemo555 chose a preview that follows the egg in 3D and scales to stay in view. Press E on the egg or click Hatch 1 or Hatch 3 beside it. The catalogue shows chances and black silhouettes for pets you have never obtained. Discoveries stay visible after recycling.",
				credits = { { author = "dakemo", role = "UI direction and discovery concept" } },
			},
			{
				id = "immersive-pet-collection",
				category = "Improved",
				summary = "A new pet collection with an interactive 3D card",
				details = "Dakemo555 chose a closer, angled pet card with larger portraits, rarity-based colours and clearer action buttons. The translucent collection keeps Equip Best, sorting, recycling and crafting together. Upgraded forms show their new pet models. Turn Effects off to keep the card still.",
				credits = { { author = "dakemo", role = "UI direction and concept selection" } },
			},
		},
	},
	{
		id = "2026-11-08-v0.7.0",
		date = "2026-11-08",
		version = "0.7.0",
		title = "Pet Workshop & progression",
		published = false,
		changes = {
			{
				id = "steadier-training-and-kicks",
				category = "Improved",
				summary = "Additive ball training and steadier kicks",
				details = "Dakemo555 chose additive training bonuses for every ball. Balls no longer directly extend flight distance; accurate kicks give a controlled power bonus. Strong training bubbles appear half as often. Rebirth requirements and bonuses stay the same.",
				credits = { { author = "dakemo", role = "Balance direction" } },
			},
			{
				id = "pet-shards-and-secret",
				category = "New",
				summary = "Craft pet forms and spin five mutations",
				details = "Dakemo555 designed duplicate fusion into Golden, Diamond and Rainbow with rare form jumps, plus five replacing mutations for Shards. Previous upgrade costs are refunded. Dakemo555 also reported the missing pet list: owned pets now appear, equipped pets can be unequipped here, and station prompts hide while the window is open.",
				credits = { { author = "dakemo", role = "Forms, mutations and bug report" } },
			},
			{
				id = "secret-eclipse-cat",
				category = "New",
				summary = "Discover a Secret pet",
				details = "Dakemo555 proposed an elusive pet as an optional collection goal. The fourth egg can reveal a Secret at 0.05%, alongside gentler ordinary pet boosts.",
				credits = { { author = "dakemo", role = "Rare pet direction" } },
			},
			{
				id = "zone-challenge-rewards",
				category = "New",
				summary = "Earn rewards through zone challenges",
				details = "Dakemo555 approved permanent challenges for reaching zones and landing accurate kicks in each world. Claim Wins and Pet Shards in Challenges & Gifts; smaller playtime gifts complement active progress.",
				credits = { { author = "dakemo", role = "Progression design" } },
			},
			{
				id = "original-gameplay-restored",
				category = "Fixed",
				summary = "Return to the original game",
				details = "Dakemo555 requested the return to the original gameplay. The experimental downhill course and controls are removed; the original worlds, interface and progression are active again.",
				credits = { { author = "dakemo", role = "Gameplay decision" } },
			},
		},
	},
	{
		id = "2026-11-06-v0.5.0",
		date = "2026-11-06",
		version = "0.5.0",
		title = "Shop & permanent upgrades",
		published = false,
		changes = {
			{
				id = "permanent-game-passes",
				category = "New",
				summary = "Permanent passes & a one-time Starter Pack",
				details = "Dakemo555 connected Auto Kick, 2x Skill, 2x Wins and Starter Pack to permanent ownership. Starter Pack grants 10K Wins once and permanent double Skill; its Skill bonus does not stack with the separate pass.",
				credits = { { author = "dakemo", role = "Shop & gameplay" } },
			},
			{
				id = "repeatable-shop-purchases",
				category = "Improved",
				summary = "Repeatable Skill packs, boosts & guaranteed pets",
				details = "Dakemo555 connected Skill packs, Skip Rebirth, three single-kick training boosts and guaranteed Glitched Dragons. Paid pets wait safely when storage is full, and retrying a purchase cannot grant the same reward twice.",
				credits = { { author = "dakemo", role = "Shop & gameplay" } },
			},
			{
				id = "shop-prices-ownership",
				category = "Improved",
				summary = "Roblox prices, clear ownership & egg availability",
				details = "Dakemo555 connected Roblox prices across the shop and purchase buttons, with clear Owned and Off Sale states. Where random paid rewards are restricted, Wins eggs show and grant one guaranteed pet instead.",
				credits = { { author = "dakemo", role = "Shop UI & gameplay" } },
			},
		},
	},
	{
		id = "2026-11-05-v0.4.0",
		date = "2026-11-05",
		version = "0.4.0",
		title = "Ocean Depths opens",
		published = false,
		changes = {
			{
				id = "world1-hd-studs",
				category = "Improved",
				summary = "HD studs across both worlds",
				details = "Dakemo555 directed the material update for Football City and Ocean Depths. Square studs are clearer on terrace edges, reef shelves and the smaller galleon.",
				credits = { { author = "dakemo", role = "Map art direction" } },
			},
			{
				id = "dev-map-navigation",
				category = "Improved",
				summary = "Developer world travel & noclip flight",
				details = "Dakemo555 added world travel and noclip flight to the developer panel. Developers can visit the Ocean Depths preview in Studio, fly around its scenery and return to Football City without changing their saved world progress.",
				credits = { { author = "dakemo", role = "Developer tools" } },
			},
			{
				id = "ocean-course-scenery",
				category = "New",
				summary = "Ocean Depths: seven new landscapes",
				details = "Dakemo555 built seven Ocean Depths landscapes with landmarks on both banks: amber kelp, wrecked ships, mosaic ruins, jellyfish, basalt vents, a deep-blue amphitheatre and a mint pearl grotto.",
				credits = { { author = "dakemo", role = "Map & art" } },
			},
			{
				id = "ocean-life-atmosphere",
				category = "New",
				summary = "Animated sea life across Ocean Depths",
				details = "Dakemo555 added close fish schools, moving caustic light, drifting plankton and bubble streams throughout Ocean Depths. Mantas pass above the course, jellyfish glow in waves and the squid appears in the distance. Spatial audio, distant reefs and a local underwater backdrop replace the old background. Fish remain twice as large and fast.",
				credits = { { author = "dakemo", role = "Models, effects & animation" } },
			},
			{
				id = "ocean-world-travel",
				category = "New",
				summary = "Ocean Depths is fully playable",
				details = "Dakemo555 selected Kelp, Leviathan, Treasure, Abyss and Jelly eggs with nautilus shell cradles, labels, levitation, outlines and themed effects. Unlock Ocean Depths for 100,000 Wins and earn triple training and kick rewards. Eight named locations lead to Pearl Grotto, where reaching the finish lights the pearl.",
				credits = { { author = "dakemo", role = "UI, gameplay & fix direction" } },
			},
		},
	},
	{
		id = "2026-11-04-v0.3.0",
		date = "2026-11-04",
		version = "0.3.0",
		title = "Voxel Football City & leaderboards",
		published = false,
		changes = {
			{
				id = "voxel-locations",
				category = "Improved",
				summary = "Studded voxel makeover for every location",
				details = "Dakemo555 rebuilt all eight course locations in a studded voxel style, with stands full of fans, a park pond, a brick shopping street, dock cranes, factory chimneys, rooftop towers and academy halls. Taller dividers display each location's name and leave a clear view down the pitch.",
				credits = { { author = "dakemo", role = "Map & art" } },
			},
			{
				id = "leaderboards",
				category = "New",
				summary = "New leaderboards with a Donate ranking",
				details = "Dakemo555 rebuilt the four lobby leaderboards with bold colour frames, category icons, player avatars and gold, silver and bronze top places. The new Donate board ranks the Robux players have spent in the game.",
				credits = { { author = "dakemo", role = "Map, UI & code" } },
			},
			{
				id = "egg-preview-world-size",
				category = "Improved",
				summary = "Egg previews centered above each egg",
				details = "Dakemo555 centered previews above the eggs, sized them in world studs and restyled them with the game's studded panels.",
				credits = { { author = "dakemo", role = "Egg preview layout & styling" } },
			},
			{
				id = "loading-skip",
				category = "Fixed",
				summary = "Click anywhere to skip asset loading",
				details = "Dakemo555 fixed the skip control and added a confirmation while your character and ground finish loading.",
				credits = { { author = "dakemo", role = "Loading screen fix" } },
			},
			{
				id = "club-lobby",
				category = "Improved",
				summary = "Football club lobby & Ocean Depths preview",
				details = "Dakemo555 dressed Football City's lobby with a Champions Cup, FREE chest and matching shops, and built an Ocean Depths art preview with a sandy Coral Reef, shell trophy, reef portal, four colourful fish species and manta rays.",
				credits = { { author = "dakemo", role = "Map & art" } },
			},
		},
	},
	{
		id = "2026-11-03-v0.2.1",
		date = "2026-11-03",
		version = "0.2.1",
		title = "Map readability & scenery",
		published = false,
		changes = {
			{
				id = "stand-readability",
				category = "Improved",
				summary = "Instant ball buying, reveals & compact alerts",
				details = "Dakemo555 made E at the ball stand buy or equip on the spot and added 3D reveals for new balls and rebirths. Messages and upgrade alerts are compact, stack under Auto Kick and each alert appears once; Welcome Back shows only after an hour away. Ball prices and training requirements sit neatly above their stands.",
				credits = {
					{ author = "dakemo", role = "Code, map & UI" },
				},
			},
			{
				id = "lobby-scenery",
				category = "Fixed",
				summary = "Matching egg displays & city landmarks",
				details = "Dakemo555 built a lower curved stand in path grey with a dark studded rim, displaying Meadow, Glacier, Magma, Void and Celestial eggs on matching raised studded seats, gave each Football City location a distinct sideline landmark and varied the cloud borders. Prices, rewards and purchases stay the same.",
				credits = { { author = "dakemo", role = "Map & art" } },
			},
			{
				id = "lobby-paths",
				category = "Improved",
				summary = "Smoother paths & moving arrows",
				details = "Dakemo555 joined whole checker squares and larger studs cleanly across the lobby, gave the orange Kick Zone complete tiles and one even border without protruding edges, and added bold chevrons that flow toward it and fade gently at each end.",
				credits = { { author = "dakemo", role = "Map & animation" } },
			},
			{
				id = "lobby-walls",
				category = "Improved",
				summary = "A more compact, cleaner map",
				details = "Dakemo555 made the whole map about a quarter smaller in proportion, so stations and locations are closer together; textures shrank with it and distances and rewards stay the same. Dakemo555 also removed loose lobby props, centred the approaches on the ball stand and added a recessed upper terrace to the studded walls.",
				credits = { { author = "dakemo", role = "Map" } },
			},
			{
				id = "spawn-loading",
				category = "Fixed",
				summary = "Safer joins with solid ground underfoot",
				details = "Dakemo555 improved joining and respawning: the loading screen counts the assets as they load and stays until your character stands on the loaded floor, so you never fall through the map.",
				credits = { { author = "dakemo", role = "Code & gameplay" } },
			},
		},
	},
	{
		id = "2026-11-02-v0.2.0",
		date = "2026-11-02",
		version = "0.2.0",
		title = "Football City & gameplay",
		published = false,
		changes = {
			{
				id = "update-log",
				category = "New",
				summary = "Upgrade alerts & rebirth reminders",
				details = "Compact top-screen alerts match the game's translucent windows, with clearer spacing for new balls, trails, training fields and ready rebirths. Open the matching menu or follow arrows to training; turn alerts off in Settings. Rebirth has a centred icon, progress percentage and ready pulse. Updates include daily cards and contributor credits.",
				credits = { { author = "dakemo", role = "UI & code" } },
			},
			{
				id = "lobby",
				category = "Improved",
				summary = "Redesigned lobby",
				details = "A central plaza links training, balls and eggs, with leaderboards by the rear waterfall and an open entrance to the course. Cleaner paths, warmer walls and matching stands complete a 20% smaller map; shot distances and rewards stay the same.",
				credits = { { author = "dakemo", role = "Map" } },
			},
			{
				id = "kicking",
				category = "Improved",
				summary = "Better kicking controls",
				details = "Kick from your position anywhere inside the orange zone, with the ball launching from your foot. A larger distance counter follows the ball throughout its flight.",
				credits = { { author = "dakemo", role = "Gameplay & UI" } },
			},
			{
				id = "world",
				category = "Improved",
				summary = "A longer Football City",
				details = "Explore eight football locations, now twice as long, from a local field to City Stadium. Buildings and props keep their proportions; pitches, paths and cloud borders follow the longer course. Club-colour accents mark the academy and stadium. Longer shots earn more Wins. Your lobby, training and saved progress are preserved.",
				credits = { { author = "dakemo", role = "Map & gameplay" } },
			},
			{
				id = "spawn",
				category = "Fixed",
				summary = "Safer spawning",
				details = "Your character no longer falls under the map when joining or skipping the loading screen.",
				credits = { { author = "dakemo", role = "Gameplay" } },
			},
		},
	},
} :: { Release }

local function versionParts(version: string): (number, number, number)
	local major, minor, patch = string.match(version, "^(%d+)%.(%d+)%.(%d+)$")
	return tonumber(major) or 0, tonumber(minor) or 0, tonumber(patch) or 0
end

-- Limit dates, never their releases. Sorting a copy preserves authored history.
function UpdateLog.groupReleases(releases: { Release }, limit: number?): { Day }
	local sorted = table.clone(releases)
	table.sort(sorted, function(a, b)
		if a.date ~= b.date then
			return a.date > b.date
		end
		local aMajor, aMinor, aPatch = versionParts(a.version)
		local bMajor, bMinor, bPatch = versionParts(b.version)
		if aMajor ~= bMajor then
			return aMajor > bMajor
		elseif aMinor ~= bMinor then
			return aMinor > bMinor
		end
		return aPatch > bPatch
	end)
	local days: { Day } = {}
	local maximum = math.max(0, math.floor(limit or UpdateLog.MaxVisibleDays))
	for _, release in sorted do
		local day = days[#days]
		if not day or day.date ~= release.date then
			if #days >= maximum then
				break
			end
			local newDay: Day = { date = release.date, releases = {} }
			table.insert(days, newDay)
			day = newDay
		end
		table.insert(day.releases, release)
	end
	return days
end

function UpdateLog.displayDate(date: string): string
	local year, month, day = string.match(date, "^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	local months = {
		"January",
		"February",
		"March",
		"April",
		"May",
		"June",
		"July",
		"August",
		"September",
		"October",
		"November",
		"December",
	}
	return string.format("%s %d, %s", months[tonumber(month) or 0] or "", tonumber(day) or 0, year or "")
end

return UpdateLog
