# Ocean eggs — 2026-11-05

## Moonwake Pearl display — 2026-12-10

Moonwake Pearl occupies the right-hand station beside the Orbital Station
portal. Its nacre shell matches the size and position of the Pearl Egg that
previously stood there. A layered oyster pedestal supports the display.
A 7.6-second showcase cycle builds from a small sway into a shell tremor.
Three nacre bands pull apart and expose the rising pearl. Its cyan light,
orbiting ribbons, bubble burst and glints crest together, then settle as the
bands return to rest. The animation uses the Effects setting and runs on the
client within viewing range.
The former Wins egg and its left-hand stand have been retired. Its original
model is archived in ServerStorage, and previously hatched pets remain
available in player inventories. Moonwake Pearl offers Royal Medusa.

## Previous Pearl Egg display — 2026-12-02

The white nacre egg floats above an open shell and a two-tier plinth in the
existing Ocean Depths Pearl Egg station. Pearl Egg costs 3M Wins.
`PearlEggStage` fits the Rojo model to the original ground position, keeps
the interaction anchor, and moves the caption above the new silhouette.
`EggDisplay` animates the egg locally on a four-second loop. `PearlEggAura`
adds two counter-rotating ribbons, golden glints, rising bubbles, and a ripple
above the shell. The aura follows the levitation and uses the Effects setting,
the same distance cutoff as the other egg effects, and the hatch screen's
visibility state.

The source model is asset **124326936430433**, owned by **MMA_AMM19**
(11792184677). The [asset manifest](../Assets/OceanDepths/PearlEggStage/model/roblox-assets.json)
records the MeshPart and texture IDs. The old seat, shell and pearl are in
`ServerStorage.WorldBackups.BeforePearlEggStage` in the edited scene.

## Ocean pet pools — 2026-11-27

Ocean Depths has five Wins eggs and one Robux egg. The curved stand still
holds Kelp, Leviathan, Treasure, Abyss and Jelly. The separate pearl in its
nautilus cradle is now the Pearl Egg, with its own proximity prompt and
catalogue. The pearl, cradle and approach retain their existing placement.

| Egg | Cost | Pet rewards |
| --- | ---: | --- |
| Kelp | 500 Wins | Kelp Guppy, Shell Snail, Pebble Crab, Reef Turtle |
| Leviathan | 5,000 Wins | Tide Shark, Deep Manta, Royal Orca, Crown Leviathan |
| Treasure | 50,000 Wins | Copper Puffer, Treasure Octopus, Gilded Hermit, Ruby Koi |
| Abyss | 400,000 Wins | Lantern Shrimp, Ink Squid, Angler Cub, Abyss Kraken, Abyss Nautilus |
| Pearl | 3,000,000 Wins | Bubble Jelly, Pearl Clam, Pearl Narwhal, Prism Manta |
| Jelly / Premium | Existing Developer Product 3728591825 | Glitched Dragon ×25 Skill and Royal Medusa ×8 Skill, both guaranteed |

The first five pools use Common / Uncommon / Rare / Legendary weights
55% / 30% / 14% / 1%. Abyss takes 0.05% from Rare for the Secret
Abyss Nautilus. The shared pool supplies both the preview and server roll.
The restricted hatch path still shows and issues its guaranteed first result.
The new species have distinct IDs, even when both worlds share an egg ID.
The server stores egg and source world for ordinary hatches, so previously
obtained World1 species and bonuses keep working.

The premium reward is global to the existing product, including its Shop
offer. A new receipt reserves both pets. A full inventory preserves any
undelivered pets across saves and offers them again when space frees up.
Reservations from before this update still grant Glitched Dragon.

Twenty-two Blender pets provide 25 MeshParts and one shared color atlas.
The package owner is the Ball creator, UserId 11792184677. Model asset
82981033015900 is approved. Individual mesh IDs and the shared atlas ID
are recorded in [the asset manifest](../Assets/Pets/World2/models-v1/exports/roblox-assets.json).
Rojo maps the new templates alongside the Football City pets. Source
models remain in [the Blender library](../Assets/Pets/World2/models-v1/README.md).

## Original egg stand integration

The approved Blender set is integrated into World2's existing EggShop. From the
front, left to right: Kelp (Common), Leviathan (Uncommon), Treasure (Rare), Abyss
(Epic), Jelly (Legendary). Keys remain Common, Uncommon, Rare, Rainbow, AdminEgg;
prices, reward pools and premium-product configuration retain their existing values.

`shared/OceanEggCatalog` owns the world-specific display mapping. `server/OceanEggStyle`
reuses the existing curved stand, places Rare in the centre and Jelly at the last
seat, preserves interaction anchors, applies captions and tags each visual for
`EggDisplay`. WorldService reapplies this styling on startup. The old shop snapshot
is in `ServerStorage.WorldBackups.BeforeOceanEggs_20261105`.

Exact Blender triangles were transferred through Rojo as thin native surfaces,
then consolidated with GeometryService into 301 persistent CSG components; all
301 unions succeeded. Final templates: `ServerStorage.Assets.Eggs.Ocean`.
Source mapping: `ServerStorage.OceanEggTemplates`; source file and authoring scripts
are under `Assets/OceanDepths/Eggs/work`. Jelly retains 30 translucent components;
neon markings remain opaque for readability. Runtime visual height is 7.5 studs,
matching the current world's scale, with a 0.06-stud resting clearance.

`EggDisplay` supplies the existing client levitation, slight turn, animated
highlight and orbiting emitters. `EggAura` adds gold/kelp rings, crown glints,
treasure sparkles, cyan abyss spirals and lilac/cyan jelly pulses. VfxForgeUltra
authored the additional themed mote templates in `ReplicatedStorage.OceanEggVFX`;
the display controller clones them and gates them with the other effects.
Egg preview panels, ordinary egg inventory titles/tabs and prompt labels use the
Ocean mapping; Football City's labels retain their own catalog.

## Verification

- PC Play: all five models move over time; all five outlines activate nearby.
- Model order, seats, names and rarities checked in Edit and Play.
- All four normal egg approach raycasts find valid ground after rearrangement.
- Jelly's translucent parts survive native import and Play.
- StyLua, Selene, 126 Lune tests, five verification tests, Rojo build and typecheck pass.
- Current Studio player: Dakemo555, UserId 11789507527, confirmed through MCP.
- No purchase or reward mutation was performed for this visual integration.
- Stop Play after inspection. Save the Studio place to retain the optimized CSG
  templates, installed models and VfxForge templates. No game publication occurred.

At the time of this integration, the separate Premium Egg / Coming Soon stand
was decorative. The Ocean pet pools section above describes its current use.

## Nautilus shell cradles — 2026-11-05

The user selected shell concept 5. The Blender source, reference sheet and
exports live in `Assets/OceanDepths/EggShellStand`. The smooth GLB is uploaded as
Model **70791212451135**, owned by **Dakemo555 (11789507527)**, with explicit user
consent. One successful upload created the Model and 29 mesh dependencies; no
image assets were created. Use access, including dependencies, was granted only
to universe **10770268214**. The source Model passed moderation.

Template: `ServerStorage.Assets.EggStands.NautilusShell`. Blender's 24 source
meshes become 29 MeshParts because the importer splits material groups. All
materials arrived grey; source sRGB colors were restored from the GLB material
manifest. Source bounds, upright orientation and the paired volutes were checked.
The repaired template and scene copies are independent local copies; reinserting
the cloud package would need the same color and placement repairs.

`server/OceanEggCradle` fits one model into each of the five existing stations.
The shell has 31 MeshParts including a two-piece shallow contact foot, faces the player,
follows the seat yaw and stays stationary. The egg and caption are raised above
its rim. Old shell models are retired outside Workspace in
`ServerStorage.WorldBackups.BeforeNautilusShells_20261105`.

Verification: 316 static stand/interaction parts retain their transforms, sizes,
visibility and physics. Reapplying causes no drift. All 45 sole probes find a
visible seat surface with no gap. PC Play confirms five stationary shells, five
floating eggs and five active outlines; themed effects remain active. No hatch,
purchase or profile mutation was triggered. Code gate passes (126 Lune tests,
five gate tests, formatting, lint, build and typecheck).

Client preload of the five actual shell Models succeeds for all 155 MeshPart
references. Independent visual review: 4/4, including the central spiral in an
isolated Studio inspection copy (removed afterward). Update Log opens and closes
on PC with the current text and confirmed author. Play is stopped after checks.

The earlier exact native CSG source is retained outside Workspace as
`ServerStorage.Assets.EggStands.NautilusShellNative`; the original imported
package is `NautilusShellImported`. `tools/ImportNautilusShell.luau` and
`work/geometry.json` can reproduce the native source without a temporary Rojo
mapping or HTTP server. `model/roblox-asset.json` records the final mesh IDs and
colors. Save the Studio place to retain the repaired manual assets. The game
itself was not published.
