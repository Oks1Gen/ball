# Pet Workshop — 2026-11-08

Implements the two crafting systems. Each world's `Lobby/PetWorkshop` is a single portable Model. Open it at either podium or through Pets → Craft. `LayoutKey=PetWorkshop` preserves the object through the legacy layout compiler and installation can recover its own object from Geometry.

## Balance settings

All current economic settings: `RojoTest/src/shared/Core/Balance.luau`. No rebirth, ball, bubble, lane or egg-price changes in this task.

| Setting | Initial value |
| --- | --- |
| FusionCount | 5 matching pets for guaranteed success |
| Forms | Normal ×1, Golden ×2, Diamond ×4, Rainbow ×8 |
| FormOutcomes.Normal | Conditional weights: Golden 9890, Diamond 100, Rainbow 10 |
| FormOutcomes.Golden | Conditional weights: Diamond 9950, Rainbow 50 |
| FormOutcomes.Diamond | Rainbow 10000 |
| MutationCost | 10 Shards per spin |
| Mutations | Wind ×1.25 / 5500; Frost ×1.35 / 2800; Flame ×1.5 / 1200; Storm ×1.75 / 450; Cosmic ×2 / 50 |
| CraftCooldown | 5 seconds, server enforced |
| Crafting.Yield | Recycling: Common 1, Uncommon 2, Rare 4, Legendary 12 |

Form and mutation coefficients multiply the **pet's added contribution**:

`boost = 1 + (baseBoost - 1) * form.multiplier * mutation.multiplier`.

For base ×2.2, Golden is ×3.4; Golden + Wind is ×4.0. Each equipped pet's `boost-1` then enters the existing additive training formula. A form never directly multiplies flight distance. These are starting tuning values, not validated session-time targets.

## Fusion transaction

Select 1–5 unique, unequipped pets with identical species, form and origin strength (egg, world and baseBoost). The first selected pet is primary. Each selected pet contributes 20% success. **Every selected pet is consumed**, including on failure. Success creates one pet, preserving the primary UID, origin and mutation, with a new form and advanced craftRevision. Paid AdminDragon is protected. Secret can be crafted/mutated but remains protected from recycling. Rainbow is terminal for fusion and can still receive mutations.

The real outcome chances are `count/5 * conditionalWeight/totalWeight`; failure is `1-count/5`. For four Normal pets: Fail 20%, Golden 79.12%, Diamond 0.8%, Rainbow 0.08%. Five pets guarantee success, not a particular successful form. UI shows these combined chances before confirmation. Auto-fill excludes equipped pets and mutated materials; a mutated pet can only be selected manually. Only the primary mutation survives. Removing slot 1 makes the next selected pet primary.

## Mutation transaction

One spin always consumes 10 Shards and replaces the old mutation, including a duplicate or weaker result. There is one mutation slot. Form, UID, origin and equipped status remain intact. Confirmation explicitly warns about replacement; all five numerical chances and coefficients are visible before spending. No keep-old choice or hidden pity.

Shards still come from recycling and existing challenges. The previous guaranteed +1/+2/+3 upgrade command is retired. Loading a v2 pet refunds its actual old 10/20/40 costs once, removes that old level and normalizes the pet to the new independent fields. Frozen migration constants describe old saves and must not be retuned as current balance. Rejoining does not refund again or compound form/mutation power. Custom boosts and paid pets stay valid.

## Server and presentation

Net validates bounded dense selections and expected revisions. Commands checks global rate limit, throw state, crafting cooldown and current PolicyService state. Unknown/restricted policy blocks both random operations without consumption: pets and salvage materials can originate indirectly from purchasable Wins. This conservatively follows [Roblox paid random item rules](https://create.roblox.com/docs/production/monetization/paid-random-items). No products, prices or sales were added.

Validation, RNG selection, consumption, result and revision update run synchronously. A repeated request with the old revision cannot charge again. The server commits first, publishes inventory, then sends PetCraftResult. Closing the cosmetic roulette cannot refund, reroll or duplicate a pet. PetCraftRejected unlocks the waiting UI on normal rejections; network loss has a timeout.

Both workshop dials rotate clockwise under a stationary pointer at twelve o'clock after the server commits the result. A spin lasts 5.65–6.25 seconds and covers three or four turns plus a fractional turn. The wheel slows continuously to zero without reversing. The timing varies independently of the outcome. The ODDS highlight and zoom marker sample the inverse disc rotation. The center shows the spin status and reveals the result at rest.

WorkshopAudio integrates the measured click rate of the wheel recording to drive both dials. Its 0.025–3.990 second interval is mapped to the randomly selected duration. Spin playback ends at lock. The win cue follows the silhouette reveal for all mutations and successful forms. Only a failed fusion uses the miss cue. Effects Off skips the wheel, while Sound Effects controls the volume independently. Unavailable result audio falls back to the existing workshop sounds. See [the source recordings](../Assets/PetWorkshop/audio/README.md).

Forms uses one arc per possible result, each spanning its probability times 360 degrees. With three Normal pets, Golden spans 213.624°, Diamond 2.16°, Rainbow 0.216° and Fail 144°. The separate rare zoom bar magnifies Diamond and Rainbow in proportion to each other. On Mutations, repeated sectors sum to each mutation's actual weight. With effects enabled, the 3D reward and its aura keep moving until the player continues.

The mutation dial has twelve upright symbols on colored sectors. Cosmic starts at twelve o'clock and Storm at six. Symbol centers follow clock positions with clearance for narrow dividers. Repeated arcs are selected in proportion to their widths within the committed result. Sector angles represent probabilities.

Both wheels share a sky backdrop, an opal rim, a lime pointer, an odds board and a glass display capsule. The capsule starts with neutral cyan lighting and changes color on reveal. Cosmic adds a violet tint, gold lights, twinkling stars and a tilted gold orbit in the pet viewport. The orbit shares the pet's 3D scene so the far side passes behind the model. Turning effects off skips the spin and moving particles.

The pearl display frame surrounds both the viewport and the reward text. A backdrop behind the model adds drifting clouds for Wind, snowflakes for Frost, rising embers for Flame and lightning for Storm. Golden coins, Diamond crystals and the Wind and Rainbow trails move in the viewport around the actual pet. The reveal loop owns their lifetime and pauses the motion with effects off. Fail keeps the neutral capsule without a reward model.

The pointer locks before the 0.48-second silhouette reveal. PetView shows the awarded model in a ViewportFrame with its form or mutation, a visible full turn, orbiting 3D accents, rays and sparks. Effects Off skips motion. A failed craft does not spawn a reward. PreviewPetWorkshop uses isolated data for Play checks.

Forms use the saved pet.form on local copies of the original model. PetVariantMeshes tints the body and keeps the face texture intact. Inventory, hatch and crafting portraits use a translucent body layer and a gradient on the ViewportFrame. The selected inventory portrait shifts the sheen while animated. No EditableMesh permission or live mesh upload is required.

PetFormAura adds a gold halo and stars, an angular blue halo and diamonds, or a changing hue and short rainbow ribbon to equipped pets. A mutation takes the outline while the form keeps its body colour and aura. Effects Off keeps the surface and outline, with the moving effects disabled. The follower's existing update loop handles the animation. Run RojoTest/tools/VerifyPetFormLooks.luau on the Play client after PetTemplates is ready to check all template and form combinations without changing the inventory.

Revision 5 places the two round podiums in opposite corners before the egg stand. Facing the eggs, Forms is on the left and Mutations on the right. The assembly follows EggStand at local offsets (±10.8, −0.19375, −21.8595). The 7.3-stud bases rest on the lawn or deck and leave the path, curb and Free chest untouched. Each has a server-checked prompt opening the corresponding tab in the same Pet Workshop window.

Within 120 studs the client turns the symbols, pets and labels toward the viewer. Every 4.5 seconds a new silhouette appears, reveals a catalog pet after two seconds, then shrinks. The floating chevrons and double helix lift as the player approaches. Three pairs per world rotate through the examples. The prompt names the current preview. Local tint and Highlight preserve the original texture without requiring editable mesh permissions. Rainbow cycles through hues. Effects Off and hatch cinematics use a static color example. A nearby craft flashes its result color or dims briefly on failure.

The original cabinet assets in `Assets/PetWorkshop` and the old Rojo templates are historical sources. The current parts are built by `PetWorkshopStation`. In the edited place the previous models are archived outside Workspace under `ServerStorage/PetWorkshopOriginals/WorldN`.

## Verification

See `docs/verification.md` and `design/ACCEPTANCE.md`. Test fixture `tools/PreviewPetWorkshop.luau` uses real production UI/pure rules with isolated data, no gameplay remotes. `tools/VerifyPetWorkshop.luau` exercises isolated Commands state and policy/cooldown/replay/save boundaries. Neither writes a loaded profile.

Full novice-to-endgame pacing with forms/mutations and retention impact still need measured sessions. Mobile testing remains deferred by project rules. No publication or commit.

## Inventory integration correction — 2026-11-08

The live snapshot intentionally separates `data` (progress) from `inventory` (pets/equipped). The initial screen incorrectly read `data.pets` and `data.equipped`, while the first fixture put them there and masked the integration bug. The screen now uses `PetWorkshopState.inventory(snapshot)` and the fixture uses the real split shape. Progress-only updates retain cached inventory; new inventory replaces it.

All owned pets are shown, including equipped pets, paid protected pets and terminal Rainbow. Their restrictions are labelled rather than silently filtering them out. Forms offer Unequip to craft for an equipped primary, through the existing server Pet command; auto-fill continues to exclude equipped materials. Protected/max forms have disabled craft actions, and Rainbow can still roll mutations. Search-with-no-matches is distinguished from owning zero pets. A count shows pets and equipped slots.

GameplayController suppresses ProximityPromptService while any modal is open and restores the previous value on closing or teardown. This replaces the old hatch-only suppression and prevents the station prompt appearing on top of the workshop. No economic parameters or ownership data changed.

## Mutation design proposal — 2026-12-02

Let players try the same pet in its current form and a selected preview for free at the workshop. Show the look on a walk and a landing, the next form, the materials required and the exact change in the pet's Skill contribution. The first workshop goal is to turn a duplicate pet into a visible upgrade, then equip it and see the previewed effect play on the field. Use two visual layers so an equipped pet's form and mutation stay legible together.

| Layer | Equipped appearance | Existing contribution multiplier |
| --- | --- | --- |
| Golden form | Gold shell, two warm glints at rest, a small burst of gold flakes on landing | ×2 |
| Diamond form | Pale blue facets and a brief prism flash at the feet when it lands | ×4 |
| Rainbow form | A thin iridescent ring that drifts around the pet and leaves a short ribbon as it runs | ×8 |
| Wind mutation | Mint eddies curl off the sides when the pet accelerates | ×1.25 |
| Frost mutation | Ice crystals hang by the feet and scatter outward on landing | ×1.35 |
| Flame mutation | A few amber embers lift from the shoulders and flare on a Perfect kick | ×1.50 |
| Storm mutation | Two short violet flashes cross the pet on a Perfect kick | ×1.75 |
| Cosmic mutation | A miniature orbit draws in stars, then emits a single ring on a Perfect kick | ×2 |

Example for a base ×2.2 pet. Its display reads ×3.4 as Golden, ×10.6 as Rainbow, and ×17.8 as Rainbow + Storm. These values follow the existing contribution formula. A new buff to test could be a mutation pulse. A Perfect kick with a mutated pet equipped triggers its signature effect and grants 10% extra Skill from training for six seconds, with a single team-wide 45-second cooldown. The effect would live within the Skill economy. The prototype would measure whether players equip the result and use it in the football loop before changing prices, weights, or the progression formula.

The free comparison UI and kick-triggered pulse are proposed gameplay. The podiums, display pets and equipped form auras are in the game. The table above describes possible further refinements.
