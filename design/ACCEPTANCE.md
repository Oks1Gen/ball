# Acceptance — original gameplay restoration

2026-11-08. Profile: prototype. Scope: removal of the rejected experiment and restoration of the original game. Based on `mem.mjs accept --cwd C:/Users/dakem/Documents/RobloxGames/ball --profile prototype` (69 cross-domain items); unrelated art, shop, VFX, new-project and motion-style criteria are out of scope, not counted as passed.

- [x] Original bootstraps, networking and world references restored: reviewed Git diff and clean status for these files (RBX-03, WF-11).
- [x] Real server-only ProfileStore preserved: project integrity/routing gate passed (RBX-04).
- [x] Formatting, Selene, Rojo build, 132 Lune tests and five verification tests passed, with zero type diagnostics (RBX-05).
- [x] Both authored worlds unchanged: 83,530 part comparisons in Edit; zero differences (WORLD-01/02 preservation scope).
- [x] Desktop original game loaded: World1 spawn, SkippingHUD/CollectorUI/BallTopbar and SkippingRemotes observed in Play. No mobile checks (WF-05).
- [x] Experimental course, controls, modules and prototype-only archives removed; original safety backups retained. No unrelated file cleanup (WF-01, WF-06).
- [x] Disk documentation and restoration Update Log entry describe the final rollback (WF-03).
- [ ] Last Update Log edit delivered through Rojo and checked in its UI (WF-11, BALLUI-06): Studio's plugin disconnected. HTTP server is responding; original bootstraps were already restored and tested. Pending plugin reconnection, not counted as passed.

7 / 8 scoped checks complete. See `docs/verification.md` for evidence and limitations. No standard rules, references, inbox items, commits or publication were created.

## CEO balance audit — 2026-11-08

Profile: prototype. Scope: read-only progression audit and a proposed numerical model. Existing restoration acceptance above is preserved. The 69-item standard was generated with `mem.mjs accept`; implementation, visuals, mobile UI and publication checks are outside this audit and are not counted as passed.

- [x] Mandatory Rojo server checked before continuing the project audit: HTTP 200 on localhost:34872; no second server started (WF-10).
- [x] Active source formulas, training contacts, pet stacking, egg costs, gifts, ball effects, offline rewards and rebirth reset were inspected. Evidence: source paths and observations in `balance-review-2026-11-08.md`.
- [x] Studio MCP confirmed target place/universe, current configuration and scene-derived shot limits; no world builders, Play restart or UI automation used (WF-05, WF-11).
- [x] Reproducible arithmetic completed: `node design/balance-model-2026-11-08.mjs`, exit 0. Current model reproduces all five World1 shot snapshots returned by Studio; rarity mean/median/p90/p95 and rebirth sensitivity through r=30 are reported.
- [x] Facts, proposed parameters, model assumptions and unavailable telemetry are separated; unsupported late progression is explicitly identified (WF-03, WF-06).
- [x] Existing game source, saved profiles, paid rights and scene left untouched by this audit. Only audit documentation/model and this appended checklist were written. No player-facing Update Log entry applies to an analysis-only task.
- [ ] Proposed progression verified in Play: not implemented; remains a future implementation check.
- [ ] Target session times and retention effect measured: no fresh-player sessions or cohort telemetry collected; model estimates are not counted as observed results.

6 / 8 audit checks complete. The two remaining checks concern the proposed gameplay, not completed implementation. No permanent standard changes, commits, purchases, live experiments or publication.

## Progression implementation — 2026-11-08

Profile: prototype. This section supersedes the audit's pending implementation status. User overrides: additive training balls; no direct flight bonus; bubbles twice less frequent with original strengths; no rebirth/lane changes. Standard generated again with `mem.mjs accept`; unrelated art/map/new-project/mobile checks excluded, not marked passed. Moment inventory: `balance-implementation.md`.

- [x] Rojo HTTP 200, target Studio verified, source delivery checked and fresh Play used. No duplicate server or UI automation (WF-10/11).
- [x] Additive training formula, exact rare-drop count, normal pet migration, paid/custom preservation, upgrade boundaries, malformed input and duplicate claims verified by 140 Lune tests (RBX-03/04/05).
- [x] Full formatting/lint/build/type/integrity gate passed, zero diagnostics. Evidence in `RojoTest/.tools/balance-check-console.log` (RBX-05).
- [x] Server runtime: 184 isolated checks across VerifyBalanceRuntime, VerifyTwoStageKick and VerifyBallGameplay. No gameplay profile mutations. Rebirth math and lanes preserved.
- [x] New progression UI uses existing React components and shared motion. PC fixture exercised upgrade, recycle confirmation, claim states, odds scrolling and readable multipliers; imported/raster portraits loaded (RBX-02, WF-05).
- [x] Update Log v0.6.0 author confirmed in Client; date/version/text/avatar and details expand/collapse observed. Historical restoration entry retained (BALLUI-06).
- [x] Feedback retains existing button/notification springs and sound paths. Main progression toast observed; isolated fixtures cleaned and Play stopped (FEEL-03 code/motion scope, WF-06).
- [x] Tunables, formulas, migration, evidence and limitations documented; no changes to permanent standard, publishing or paid rights (WF-03).
- [x] Main success sound observed Playing=true/IsLoaded=true; isolated full Secret reveal driven by five E presses and captured with x10 labels. No gameplay remote or profile mutation. Observer and hatch handle removed (FEEL-03).
- [ ] Full fresh-player session and retention/time targets: not measured. Fixed-loadout calculations are not a Play completion result.

9 / 10 scoped checks complete. Gameplay and feedback implemented and checked; full session pacing measurement remains pending. Mobile testing deferred by project instructions.


## Pet Workshop — 2026-11-08

Profile: prototype. Scope: duplicate-based forms, five replacing mutations, PC UI/feedback, persistent data and one station. Standard generated in `.tools/workshop-acceptance.txt`; unrelated new-project, mobile and new-particle requirements excluded by scope/project rules. Moment inventory: `pet-workshop-implementation.md`.

- [x] Rojo200, single agent, disk/Rojo source delivery and target Studio fresh Play; no map rebuild via manual builder, no Computer Use (WF-10/11).
- [x] Guaranteed five-pet craft, probabilistic1–4, higher-form outcomes and complete Normal→Golden→Diamond→Rainbow chain; exact configured odds and terminal Rainbow checked in Lune/Commands/UI.
- [x] Five mutations, exact weighted distribution, weaker result replaces stronger, exact spend, form retained; Cosmic→Wind fixture observed (code/economy scope).
- [x] Server owns random result/spends; policy, malformed selections, ownership/equipped guards, cooldown and replay boundary tested;20 isolated Commands checks,0 profile writes (RBX-03/04).
- [x] Old upgrade refund once, form/mutation/base/revision persist, no compounding; migration tests pass, paid/custom bonuses retained.
- [x] Full local gate:147 Lune +5 gate tests, formatting/lint/build/types/ProfileStore all pass (RBX-05).
- [x] PC UI adapts shared shell, blur, existing icon/chrome/button motion; selection, slots, autofill, odds, confirmation, reel, success/failure and mutation downgrade exercised (UI-03/04, SMOBM).
- [x] Feedback: reel motion, result art/model/labels, success and failure Sound.Playing/IsLoaded observed; temporary fixtures/observers cleaned (FEEL-03 scoped moments).
- [x] New station39 parts/916 source triangles, three model formats reimported;9/9 footprint support rays and four Edit angles inspected; exactly one station through boot and native E opens (world/3d scope).
- [x] Documentation/settings/asset sources and unpublished Update Log0.7.0 updated; confirmed Dakemo555 credit, expansion/collapse/scroll/open/close checked (WF-03, BALLUI-06).
- [ ] Full new-player and endgame pacing/retention measured: not collected. Starting tuning remains a hypothesis, not a cohort result.

**10 / 11 scoped checks complete.** Implementation acceptance complete; session pacing measurement remains pending. No mobile test, publication, purchase, commit or permanent standard write.


## Pet Workshop inventory regression — 2026-11-08

Profile: prototype; scope: missing pets, equipped eligibility and overlapping station prompt. The previous synthetic UI fixture did not verify the live split snapshot; its earlier display acceptance is superseded here.

- [x] Reproduced root cause in live source transport, compared progress/inventory contracts; no saved pets removed.
- [x] Real profile shows6 owned pets, matching auto-fill4/5 and mutation view; observed on fresh Play, not inferred from fixture.
- [x] Equipped/protected/terminal pets stay visible with reasons; direct unequip and protected autofill exercised on the corrected canonical fixture.
- [x] Canonical fixture performs successful fusion, updates inventory count and replaces mutation with exact cost; no real spending.
- [x] Station prompt hidden while modal open; prior prompt state restored after close; common modal/hatch flow audited.
- [x]149 Lune +5 gate checks pass, including real Snapshot.apply regression tests and eligibility cases; type/lint/build clean.
- [x] Current unpublished Update Log and docs updated; Studio QA cleaned, Play stopped; no publication/commit/mobile test.

**7 / 7 scoped checks.** Long-session pacing remains the separate open item above.

## Pet inventory concept sketches — 2026-11-08

Profile: prototype. Scope: static desktop visual exploration only. Standard generated with `mem.mjs accept`; implementation, Play, mobile, motion, gameplay and publication criteria are outside this task and are not counted as passed. Existing acceptance sections are preserved.

- [x] Rojo checked before project work: HTTP 200 at localhost:34872; no duplicate server started (WF-10).
- [x] User references distinguished: original Pets UI supplies pet identity/data; immersive reference supplies perspective card treatment; subsequent reference supplies button design. Three compositions generated and visually inspected, with 01 selected by the user (UI-03, scoped visual comparison).
- [x] All sketches omit the Balls/Pets/Eggs sidebar. Four owned pets, their multipliers and three equipped checks remain visible. Final 01 and 01B have a single Unequip action on the detached right card. Evidence: final PNGs under `Assets/UI/Pets/immersive-concepts/2026-11-08/`.
- [x] Refinement 01B keeps the detached card/dark inventory and adopts large lime Equip Best, cyan illustrated action capsule, separate team/storage pill, thick contours and extruded button bases. Labels, actions, counts and screen margins visually inspected. No additional purchases or mechanics proposed.
- [x] Four final PNGs saved at 1672x941 and source/copy SHA256 matched; reference inputs, exact prompts, output provenance and limitations saved beside them. Git status contains no conflict copies (WF-01/04/06, artifact scope).

**5 / 5 scoped static-design checks complete.** Cursor parallax, rotation, hover/press, motion settings and hit targets remain unimplemented and unverified. No source UI, scene, profiles, Update Log, permanent standard, commit or publication changed by this task.

### Concept 01C refinement

Same date/profile and static-only scope. Rojo rechecked: HTTP 200. Exact prompt and provenance: `Assets/UI/Pets/immersive-concepts/2026-11-08/refinement-01c.json`.

- [x] Main backing visibly translucent over the blurred world, grey-blue with a thin black frame; original-style small upright red square close button. Evidence: `concept-01c-translucent-flat-card.png` compared visually with the user's current UI screenshot.
- [x] Approved lower Equip Best, Recycle/Power/Craft and team/storage controls retained; all four pet data labels and three equipped checks visible.
- [x] Right detail is depicted as a single flat plane in 3D perspective; thick blue sidewall and separate pet depth removed. Motion remains an illustration, not a runtime test.
- [x] PNG, exact prompt and new references saved; source/copy SHA256 matched. No conflict copies, source/UI implementation changes or permanent-standard writes.

**4 / 4 scoped static refinement checks complete.** Previous concepts retained. Interactive behavior remains unimplemented and unverified.

### Concept 01D refinement

Same date/profile and static-only scope. Rojo rechecked: HTTP 200. Evidence: `Assets/UI/Pets/immersive-concepts/2026-11-08/concept-01d-rounded-contained-footer.png`; exact prompt/provenance: `refinement-01d.json` beside it.

- [x] Detached flat perspective card has four rounded corners; no thick sidewall added. Visually inspected generated output.
- [x] Equip Best, utility capsule and team/storage capsule, including their drawn bases, fit inside the main black border with visible side/bottom padding. Grid well reduced from below without obscuring pet tiles.
- [x] Approved button design, translucent main backing, original-style close X and all pet data retained. PNG saved and source/copy SHA256 matched.

**3 / 3 scoped static refinement checks complete.** Prior variants retained; runtime input and 3D motion remain outside these sketches.

## Pets 01D implementation — 2026-11-09

Profile: prototype. This section supersedes the sketches' unimplemented status. Standard regenerated to `RojoTest/.tools/pets-ui-acceptance.txt`. Scope: desktop inventory UI; phone tests excluded by AGENTS.md, unchanged gameplay/economy/map/commerce/new-project criteria excluded rather than passed. Moment inventory: `design/pets-inventory-implementation.md`.

- [x] Mandatory Rojo HTTP200; target place106456161057435, disk edits delivered and fresh Play used. Single agent, no Computer Use or world builders (WF-10/11).
- [x] React Luau/Ripple retained; server-only ProfileStore unchanged and hash/routing gate passes (RBX-02/03/04).
- [x] Main shell/close match existing UI; no Pets sidebar; approved contained footer and existing pet art. Four new separate transparent icons generated, approved/shared and IsLoaded=true in Play (UI-01/03/04, artifact scope).
- [x] Footer including maximum1.14 growth stays within shell; long names wrap/fit; extreme tilt keeps29.879px close/card separation and21.48px screen margin. Evidence in `verification/results.json` beside assets (UI-02/06, SMOBM-02).
- [x] Rounded single-plane detail:24px radius, invisible0.01-stud support/PartRole, PlayerGui-owned native buttons. Projected Equip/Unequip, hover1.08 and disabled press0.96 measured in canonical isolated fixture; disabled action not dispatched.
- [x] Canonical60-pet fixture scrolls via native wheel to the last rendered row. Empty Find Eggs works and removes the plane. Real inventory remained4/60; no fixture touched saved profiles.
- [x] Recycle confirmation blocks detail; cancel preserves4 and confirm4→3 fixture pets. Best/Sort/Craft callbacks exercised; real Craft opens Window_PetCraft and removes the pet detail.
- [x] Effects Off freezes tilt/scale, On resumes. Camera tracking error0.000372px. Five rapid reversal cycles leave one plane/surface; final close leaves zero (SMOBM-05/10, motion/cleanup scope).
- [x] Shared window/button animation retained; reused project click IsLoaded/Playing=true through SkippingSounds, measured0.845417s. Feedback moments documented (FEEL-03 scoped UI actions).
- [x] Final full check:149 Lune +5 gate tests, StyLua/Selene/build/require/ProfileStore pass and0 known/new/stale diagnostics. Log `.tools/pets-ui-check-console.log` (RBX-05).
- [x] Update Log0.8.0 for2026-11-09 with confirmed Dakemo55511789507527; author/avatar, opening/closing, expand/collapse, fit and scroll checked. published=false, history preserved.
- [x] Documentation, prompts, Image/Decal IDs, evidence and capture limitations saved; final runtime errors empty, temporary observers/fixtures removed, capture changes restored and Play stopped. No commit/publication/permanent standard write.
- [ ] Exact normal-runtime screenshot including AlwaysOnTop plane: engine capture omits it. Reproduced with an independent plain native SurfaceGui; a separately labelled world-pass proof verifies geometry/content but is not counted as this screenshot check. See `docs/pets-inventory.md` and `Assets/UI/Pets/immersive-v1/verification/results.json`.

**12 / 13 scoped checks complete.** Remaining item is the engine screenshot limitation; functional PC checks passed. Mobile deferred by project rules.

## Forest Egg pet roster sketches — 2026-11-09

Profile: prototype. Scope: names and one static 2x2 concept sheet; criteria from
`mem.mjs accept` scoped to this deliverable. Gameplay, UI motion, models, Play,
mobile and publishing are outside this task, not counted as passed.

- [x] Rojo HTTP 200 verified before project reads; server started hidden with the required default.project.json and port 34872. Initial sandbox socket denial resolved by an approved local connectivity check.
- [x] Actual first-egg display title Forest Egg and four existing chances 55/30/14/1% checked in EggSigns, GameConfig and Core/Balance.
- [x] User reference proportions retained: rounded cubes, tiny feet, large expressive eyes and smooth plastic shading. Four full-body characters visually reviewed in `Assets/Pets/ForestEgg/concepts-v1/forest-egg-roster-v1.png`.
- [x] Forest theme and rarity are carried by distinct large forms: long ears, acorn-capped squirrel tail, two fox tails/flower collar, broad guardian antlers/leaf mantle/amber seeds. Static sheet inspected; runtime silhouette readability remains unverified.
- [x] PNG, user reference copies, exact built-in ImageGen prompt, names and limitations saved together. Source/copy SHA256 matches. No game source changes or permanent standard writes.

**5 / 5 scoped static-design checks complete.** User preference remains pending;
this is a proposal, not approval to replace or import game pets.

### Forest Egg simplification v2 — 2026-11-09

Same prototype/static-only scope. User likes soft rendering and pet shapes;
requested less detail/foliage. Rojo HTTP 200 rechecked before this edit.

- [x] Four forms, expressions, rarity labels and 55/30/14/1% preserved in the visually inspected v2 PNG.
- [x] Fox floral collar and guardian foliage/mantle/amulet/particles removed; bunny clover and squirrel cap simplified. Twin tails and broad antlers keep silhouette distinctions.
- [x] ImageGen edit prompt, PNG and scope notes saved in `Assets/Pets/ForestEgg/concepts-v2/`; copy/source SHA256 matches. Original preserved; no permanent-standard write.

**3 / 3 static refinement checks complete.** In-game rendering remains unverified.

### Forest Egg square-base correction v3 — 2026-11-09

Same static prototype scope; Rojo HTTP 200 verified.

- [x] Fox and guardian visually show one square box body with flat faces and tiny feet, matching the upper pets' construction; separate head/torso removed.
- [x] Soft rendering, facial identities, two fox tails, guardian antlers, four labels/odds and minimal decoration preserved in `Assets/Pets/ForestEgg/concepts-v3/forest-egg-roster-v3.png`.
- [x] Exact built-in ImageGen prompt and scope notes retained; image source/copy hashes match. Earlier versions preserved. No game or permanent-standard changes.

**3 / 3 scoped static checks complete.** Runtime geometry and game-scale appearance remain unverified.

### Forest Egg five-pet roster v4 — 2026-11-09

User requires five pet designs in every egg. This task completes the first
egg concept only. Prototype static scope; Rojo HTTP 200 verified.

- [x] Exactly five pets visually present: bunny, squirrel, fox, new Moon Owl, guardian. Owl follows forest theme with a simple nocturnal palette/crescent.
- [x] All five use single square cube bodies, soft edges and tiny feet; no separate head/torso or restored foliage. Original four identities retained.
- [x] Proposed 55/30/10/4/1% labels visually correct and total 100%; explicitly distinguished from unchanged production 55/30/14/1% pool.
- [x] Sheet, exact built-in ImageGen prompt and design rationale retained in `Assets/Pets/ForestEgg/concepts-v4/`; source/copy hashes match. Earlier versions preserved.

**4 / 4 scoped static checks complete.** Other egg concepts and in-game
implementation are outside this request; no permanent-standard write.

## World1 remaining egg roster concepts — 2026-11-09

Prototype static-design scope. Four remaining eggs, including premium Solar
Crown, requested after approval of Forest Egg's five-pet sheet. Reused the
generated standard checklist; runtime/UI/motion/economy criteria are outside scope.

- [x] Rojo HTTP 200 checked before project work. Actual four display titles verified in EggSigns; premium production pool distinguished from concept proposal.
- [x] Exactly five complete pets in each of Frost, Magma, Void and Solar Crown: 20 new pet concepts visually inspected in four PNGs.
- [x] All core bodies read as single square cubes with small soft bevels, tiny feet and faces directly on front; no separate head/neck/torso. Soft materials and low detail follow approved Forest reference.
- [x] Species/silhouettes and palettes fit each egg; broad wings/horns/tails/halo/orbit carry rare identities. Void retains a Secret concept. No new probability values shown or production reward changes.
- [x] All names/rarity labels readable and correct, full appendages inside cells. Four files are 1536x1024 with source/copy SHA256 matching (`verification.json`).
- [x] Exact built-in ImageGen prompts, roster names, design rationale, provenance and limitations saved in `Assets/Pets/World1/remaining-eggs-v1/`; prior Forest concepts preserved. No permanent-standard write.

**6 / 6 scoped static checks complete.** User revisions pending. 3D geometry,
game-scale readability, Play and probability/balance implementation unverified.

## World2 pet concepts and saved modeling reference library — 2026-11-09

Prototype static-art scope. User requested five pets for each World2 egg and
project-local preservation of references for later modeling, then explicitly
requested brighter saturated World2 colors instead of pastel.

- [x] Rojo HTTP200 checked before work. Five World2 themes/keys verified against OceanEggCatalog and docs/ocean-eggs.md.
- [x] Exactly five square-base pets for each of Kelp, Leviathan, Treasure, Abyss and Jelly; 25 new species concepts, names/rarities read visually.
- [x] All five final v2 sheets have visibly stronger actual material saturation than v1; soft edges/faces/species retained. Jelly remains translucent. Flat cube fronts/sides stay readable.
- [x] Full appendages remain inside cells; labels correct and no percentages introduced. Each PNG header confirms1536x1024; original/copy SHA256 matches in World2/verification.json.
- [x] All10 preferred sheets and50 named concepts indexed locally in Assets/Pets/README.md and catalog.json. Original user refs, exact prompts, earlier versions and provenance preserved. World2 v1 clearly superseded by v2; Forest current version is v4.
- [x] Assets/Pets allowed through .gitignore with existing PNG LFS rules. Docs index links library; no source implementation or permanent-standard write.

**6 / 6 scoped static checks complete.** New sheets await user corrections.
3D topology, turnarounds, transparency ordering, Studio lighting and game-scale
readability remain unverified. No commit, push, upload or publication performed.

### Treasure fifth pet replacement v3 — 2026-11-09

Static prototype scope. User rejected Treasure Mimic; Rojo HTTP200 checked.

- [x] Fifth pet replaced by Ruby Koi: single ruby cube, gold fins/fan tail, green eyes; saturated palette and soft style visually retained.
- [x] Four other pets, names/rarities/layout preserved; exactly five complete pets in v3 PNG. Ruby Koi remains inside its cell.
- [x] PNG/prompt saved, source/copy SHA256 matches; catalog and modeling index now select v3 and Ruby Koi. Prior sheets retained as history. No permanent-standard write.

**3 / 3 scoped static checks complete.** User review and 3D checks pending.

## Clover Bunny Blender model — 2026-11-09

Prototype scope: one static editable model, placed in the open Blender, plus
portable deliverables. User named Frost Egg but specifically requested Clover
Bunny; Forest v4 is the correct species reference. No egg reassignment.

- [x] Rojo HTTP200 checked first; Blender MCP scene/version/units inspected. Original default scene preserved and backed up before model creation.
- [x] Reference opened; single soft square body, cream/pink/green palette, upright/folded ears, tiny feet, low glossy eyes/catchlights, blush, clover and round rear tail compared in actual front/rear renders.
- [x] Face orientation -Y and root at ground; separate meaningful parts/modifiers retained. Evaluated export9,988 triangles, maximum1,330 per part, zero degenerate triangles; closed volumes outward. Face overlays intentional.
- [x] Clean BLEND contains only one asset scene, no staging/default objects; two used images packed. GLB has no external resources; FBX carries embedded images extracted/packed by importer.
- [x] BLEND, GLB and FBX independently reimported from isolated deliverable copies. Dimensions/orientation checked; bounds error at most0.00000036 units. Three reimport renders visually match colors/eyes/blush/forms.
- [x] User scene's original object transforms preserved; verification copies removed. Clean CloverBunny scene active with material colors. Source scripts, reports, previews and full-session backup saved; catalog indexes all3 model files.

**6 / 6 scoped Blender/export checks complete.** User visual approval, Roblox
import, in-engine appearance/performance and animation are outside this task.
No source gameplay, Update Log, permanent-standard write, commit or publication.

## Pets 01D — visual revision after rejection, 2026-11-09

Profile: prototype. Scope: the user's six requested corrections to the first implementation. Reused `mem.mjs context ui motion code feel` and `accept --profile prototype`. KB: UI Style Directions / From a direction to tokens, Common mistakes, Checklist; World-Space UI / Common mistakes and Checklist. Take geometry from the approved image and preserve the project stack. The KB phone check is excluded by AGENTS.md. Prior functional acceptance does not establish visual approval.

- [x] Rojo HTTP200 and latest source delivery confirmed; React/Ripple and server-only ProfileStore preserved.
- [x] Original translucent shell and close artwork preserved; close moved22design px inside for card clearance. Source plus diagnostic screenshot.
- [x] Overall composition enlarged, card brought closer, and viewport inset corrected. Final scale1.10; sweep close clearance21.105px/right margin69.080px.
- [x] Flat rounded card retained; larger name/power labels, teal face and bounded tilt. Diagnostic capture, native text bounds and Effects Off/On measured.
- [x] Pet alpha padding trimmed without distortion; golden portrait and shard icon are separate generated transparent PNGs, Approved/shared/loaded, sources/prompts/IDs recorded in immersive-v2/manifest.json.
- [x] Footer has larger labels, short gloss and underside; all groups remain inside shell including1.14 scale/shadow allowance. Final numeric bounds recorded.
- [x] Native Equip/Unequip/disabled action, selection, recycle confirmation, fixture Recycle4→3/Best/sort/Craft; real Craft transition and60-pet scrolling verified without changing saved pets.
- [x] Effects Off stops rotation; On resumes. Three reopen cycles leave one plane; close/Craft leave zero planes/surfaces.
- [x] Final149 Lune +5 gate tests, formatting/lint/build/type/integrity checks pass. git diff --check clean. Existing unrelated startup asset warning documented.
- [x] Same unpublishedv0.8.0 entry rewritten; Dakemo555 identity confirmed, PC open/close/expand/collapse/readability checked. Docs/evidence saved and Play stopped.
- [ ] Exact normal AlwaysOnTop + blur visual capture: Roblox capture limitation persists. Diagnostic image is explicitly labelled and its temporary changes restored. No claim of pixel-identical normal rendering.

**10 / 11 scoped technical checks complete.** Visual comparison is supplied for review; the user has not yet approved the new appearance. No mobile test, permanent-standard write, commit, push or game publication.

### Follow-up: rarity background and Common frame — 2026-11-09

Scope: colour binding only, plus the user's explicit correction that Common must use the main window's dark frame. No layout or motion changes.

- [x] Native selection Rare/Uncommon/Common updates the detail gradient from Theme.Rarity; endpoints match80%/40% RGB and title bounds fit.
- [x] Common card and rarity-pill rims match Theme.Outline RGB12,13,19; neutral halo and white rarity text verified in fresh Play. Uncommon/Rare rim and halo match their rarity palette.
- [x] Final149+5 gate tests pass with0 type diagnostics; source delivery and git diff --check verified.
- [x] Current unpublishedv0.8.0 item updated; PC log open/expand/collapse/close verified, details489.5×85 fit511.07×94.53. Evidence saved, Play stopped; no saved-pet mutation.

**4 / 4 scoped checks complete.** Evidence: `Assets/UI/Pets/immersive-v2/verification/2026-11-09-rarity-colours.json`. Normal-render capture limitation and mobile deferral from the broader revision still apply.

## Egg preview — 2026-11-09

Prototype scope: the desktop proximity overlay and saved pet discoveries.
KB: Pet Hatching and Following End to End, Common mistakes and Checklist.
Rates come from the existing pools, and grants remain server-owned.

- [x] PC capture shows the game's theme, rarity cards, real chances, and one/triple action prices. The Normal selector is absent. UI-01, UI-03, UI-04, UI-05.
- [x] Fresh fixture has black portraits. A discovery restores colour without an inventory copy. The 3D fallback obeys discovery, and migration, retention and reset pass Lune.
- [x] Proximity opens, switches and closes over repeated approaches. Modal overlap blocks actions. Native clicks send 1/3 to isolated callbacks and full storage blocks both.
- [x] Ripple motion uses shared tokens. Hover 1.08, press 0.96, open 0.05–1.06, close 0.05 and Effects Off were observed. The right-hand buttons keep their visual gap. SMOBM-01–03, SMOBM-05–10, SMOBM-12–13.
- [x] Portraits float over rotating rays, and the opening sound is present in SoundService. Hatch uses the existing reveal. FEEL-01, FEEL-03.
- [x] Rojo source verified in Studio, full gate passed 151+5 tests with zero type diagnostics, Update Log checked with the confirmed author, and temporary Play fixtures removed. RBX-02–05, WF-03, WF-11.

**6 / 6 scoped prototype checks passed.** Evidence: `Assets/UI/EggPreview/verification/` and `docs/verification.md`. Modal HUD/blur is outside this proximity overlay. Mobile testing is deferred by project rules.

### World space correction — 2026-11-09

Prototype scope: place the catalogue and hatch controls around the egg in 3D.
KB: World-Space UI, BillboardGui placement and input, Common mistakes, Checklist.

- [x] Live attachment tracks the model centre and levitation. Two camera zooms give the expected perspective scaling. The catalogue is left of the egg, E is centred, and Hatch 3 sits below.
- [x] Native Play clicks dispatch 1/1/3. E/R dispatch 1/3. Off-camera shortcuts are inactive. Known and undiscovered portraits still use the correct tint.
- [x] Switching and leaving restore the old sign. The tutorial projects its hand to E. Effects Off opens instantly, and Update Log hides and restores the billboard.
- [x] Rojo source verified, 151 Lune and five gate tests passed with zero type diagnostics, Update Log checked and Play stopped.
- [ ] Production depth mode visual capture. The diagnostic screenshot uses temporary depth and size settings because Studio capture omits the production billboard. Play input was tested with production settings.

**4 / 5 scoped checks passed.** Evidence: `Assets/UI/EggPreview/verification/2026-11-09-worldspace.*`. Mobile verification remains deferred.

### Egg preview viewport fit — 2026-11-09

Prototype scope: keep the 3D egg interface within the usable PC viewport.
KB: Off-Screen Objective Markers and Waypoint Arrows, Common mistakes and Checklist.

- [x] Close and far samples keep E on the egg. All four edge samples fit between the live HUD bounds with at least 10 px clearance.
- [x] Native mouse clicks still dispatch 1/1/3 after offset in both axes. The last-kick caption clears Buy Egg and returns on exit.
- [x] Rojo source confirmed, 151 Lune and five gate tests pass, Update Log verified in Play and test copies removed.

**3 / 3 scoped checks passed.** Evidence: `Assets/UI/EggPreview/verification/2026-11-09-viewport-fit.*`. The earlier production screenshot limitation and mobile deferral still apply.

### Acorn Squirrel Blender model — 2026-11-09

Prototype scope covers the second Forest Egg model and its reference renders. Rojo answered HTTP 200 before work. Blender ran in background mode.

- [x] Front and rear renders show the square caramel body, cream markings, amber eyes, short paws, and cocoa-capped acorn tail. The unseen rear follows the same palette.
- [x] Model has 9,678 evaluated triangles, ground pivot, and −Y front. The triangle check reports zero degenerate faces.
- [x] BLEND, GLB, and FBX reimports preserve bounds and front orientation. Three embedded textures and the smile survive reimport. Review renders and measurements are in `Assets/Pets/ForestEgg/models/AcornSquirrel/v1/work/`.

**3 / 3 scoped Blender checks passed.** Roblox Studio appearance remains unverified.

### Forest Egg models 3–5 — 2026-11-09

Prototype scope covers Bloom Fox, Moon Owl and Grove Guardian. Rojo responded
with HTTP 200 and the models were built in background Blender. KB sections
used were Chibi Character Rules in Practice and Shape Language and Silhouette
Testing.

- [x] Front and rear renders show the reference palette and rounded square bodies. Bloom Fox has two cream-tipped tails, Moon Owl has scalloped wings and a crescent, and Grove Guardian has branched antlers with amber tips. The unseen sides follow the single reference angle.
- [x] The geometry audit confirms a ground pivot and −Y front for each model, zero degenerate triangles, and evaluated budgets of 7,872, 7,652, and 9,392 triangles.
- [x] All nine model files were reimported from isolated copies. Render checks retain facial details, body markings, and silhouette. The measurements confirm matching triangle counts, packed maps, and bounds error below 0.000001 units.
- [x] Catalog paths and both render sheets resolve. Evidence is under `Assets/Pets/ForestEgg/models/`.

**4 / 4 scoped Blender checks passed.** Roblox Studio appearance remains unverified.

### Forest Egg UI portraits — 2026-11-09

Prototype scope covers PNG artwork for Bloom Fox, Moon Owl and Grove Guardian.
The source renders use a front-left camera with both the front and top visible.

- [x] Built-in ImageGen preserved the face, palette and signature shapes in all three portraits. Blender input renders, generated originals, reference and exact prompts are retained.
- [x] Each delivered PNG is 512 × 512 RGBA. The solid black outer contour measures 18 px at all four bounds, with transparent margins of at least 22 px.
- [x] The preview on slate blue and the 150, 100, 64 and 48 px samples on a dark UI color show readable silhouettes, eyes and key accessories.

**3 / 3 scoped artwork checks passed.** Evidence is under
`Assets/UI/Pets/forest-egg-v1/`.

### Forest Egg import and UI — 2026-11-09

- [x] Three Model and three Image assets approved and shared with the target universe, including model dependencies.
- [x] One textured mesh per pet loaded in Play. Verified four angles, follower scale and disabled collisions. Golden retains the baked texture and tint.
- [x] All three portraits loaded in the collection, detail and egg panels, hatch reveal and workshop. Discovery tint and scroll behavior were checked on desktop.
- [x] Exhaustive roll counts match the concept split. Existing Rare and Legendary UIDs, species IDs, discoveries and equipment survive profile normalization.
- [x] Update Log entry and confirmed author checked on desktop. Full project gate passed and Play was stopped after fixture cleanup.

**5 / 5 scoped checks passed.** Results and asset IDs are under
`RojoTest/assets/pets/forest-v1/`.

### Frost Egg models and UI — 2026-11-09

- [x] Five soft square models match the reference silhouettes and use the later saturated palette. Blender front and rear renders and fifteen isolated reimports are saved. Every model stays under 10,000 evaluated triangles.
- [x] Five ImageGen portraits have transparent backgrounds and an equal 24 px black contour at 512 × 512. Their silhouettes and faces were checked at 150, 100, 64 and 48 px.
- [x] All ten Roblox assets are approved and accessible to Ball. The five textures and meshes loaded in Play, with verified orientation, follower scale and collision flags.
- [x] Portraits loaded in Pets, the detail card, both egg views, hatch results and workshop. Checked mystery tint, the Legendary card after scrolling, and the two highest-rarity hatch cards. Golden and Frost variants retain their textures.
- [x] Frost roll counts match 55/30/10/4/1%. Four saved species IDs retain equipment and discoveries. The new Epic can be recycled.
- [x] Update Log entry and author checked on desktop. Project gate passed 151 Lune and five gate tests with zero type errors. Test fixtures were removed and Play stopped.

**6 / 6 scoped checks passed.** Evidence is in
`RojoTest/assets/pets/frost-v1/verify-studio.json`.

### Forest Egg remaining replacements — 2026-11-09

- [x] Both authored Blender models exported as one textured mesh each, 9,988 and 9,678 triangles. Imported geometry, colors and scale checked against the source in Studio.
- [x] All five Forest portraits share transparent RGBA and a 24 px black outline. Native ImageGen sources, prompts and final preview saved in the UI manifest.
- [x] All seven required uploads approved and granted to Ball. Fresh PC Play loaded every portrait and texture; production model/portrait components and the actual inventory page were visually checked.
- [x] Common/Uncommon saved IDs, equipped UID, Golden form and discoveries survive normalization. Real follower components use the new meshes; obsolete Golden mushroom art is no longer referenced.
- [x] Update Log includes all five Forest names and the confirmed author. Full gate passed 151 Lune tests and five gate tests, zero type errors. Temporary fixtures removed, Play stopped, no map rebuild.

**5 / 5 scoped prototype checks passed.** Evidence is in
`RojoTest/assets/pets/forest-v1/verify-completion.json`.

### Magma Egg vibrant concept revision — 2026-11-09

- [x] All five original species, labels and rarity tiers retained in the generated sheet. Cube bodies, tiny paws, horns, wings and tail counts visually checked against the attachment.
- [x] Saturated charcoal/orange/violet/red/gold palette visually checked; soft forms and readable light facial patches preserved.
- [x] Full-size PNG, original attachment and exact ImageGen prompt saved under `Assets/Pets/World1/remaining-eggs-v2/`; catalog points to v2. This is concept art only, with no live game change.

**3 / 3 scoped prototype checks passed.** Image revision awaits user feedback.

### Magma Egg production models and portraits — 2026-11-09

- [x] All five pets use the vibrant reference, a soft square body, tiny paws and the original rarity silhouettes. Front and rear Blender renders visually reviewed.
- [x] Fifteen standalone BLEND/GLB/FBX files reimport with matching geometry and packed textures; all models below 10,000 triangles. All 78 authored mesh parts closed and outward-facing.
- [x] Five separately generated UI portraits retain the model view, colors and appendages, with transparent RGBA and the same 24 px black outline as Forest/Frost. Final preview visually checked.
- [x] Ten approved Roblox assets shared with Ball. Imported front/side/back/underside views, follower scale, no collisions and texture retention on variants checked in PC Play.
- [x] Five portraits loaded in production inventory, egg catalogue, mystery panel, hatch reveal and workshop. Native proximity controller read back correct portraits at the real stand; its capture limitation is recorded in verification.md, with a separate production panel screenshot.
- [x] Four saved species IDs preserve UIDs, equipment, forms and discovery history. Exact 10,000-roll distribution, Update Log interactions/author and the complete project gate checked. Fixtures removed and Play stopped.

**6 / 6 scoped prototype checks passed.** Evidence under
`RojoTest/assets/pets/magma-v1/`. No game publication performed.

### Void Egg models and portraits — 2026-11-09

- [x] Five square bodies, bright colors and reference silhouettes reviewed from the front and rear. Singularity has a separate orbit ring and cyan edges.
- [x] Five standalone BLEND/GLB/FBX sets passed reimport with packed images. Each pet has fewer than 10,000 triangles, with 76 closed parts across the set.
- [x] Five ImageGen portraits from actual Blender renders use transparent RGBA and a 24 px black outline. Final contact sheet and prompts saved.
- [x] Ten approved assets loaded through Rojo in Ball. Desktop Play verified models, followers, variants, inventory, the catalogue and nearby egg panel, hatch, workshop and admin portraits.
- [x] Five saved IDs and existing weights preserved in the roll and profile checks. Update Log verified with Dakemo555's avatar. Project gate passed and Play stopped.

**5 / 5 scoped prototype checks passed.** Evidence in `RojoTest/assets/pets/void-v1/`.

### Solar Crown Egg models and Wins hatch — 2026-11-09

Profile prototype covers five new World1 pets, their portraits and the fifth stand.

- [x] Five soft square bodies, reference silhouettes and vivid gold palette verified in Blender front and rear renders. BLEND, GLB and FBX roundtrips match their geometry and packed textures.
- [x] Five separate ImageGen edits preserve their model views. Final transparent PNGs measure 512×512 with a uniform 24 px black outline. The manifest contains exact prompts and approved asset IDs.
- [x] Each Roblox mesh and atlas loaded in Play, including all five in follower components. The five portraits loaded in the production egg preview, catalogue, inventory, hatch, workshop and admin components.
- [x] Solar Crown uses the existing World1 stand and charges 300K Wins for one and 900K for three. Its rolls and the restricted route matched the displayed odds. The Shop retained the existing Glitched Dragon offer.
- [x] Fresh PC Play confirmed five cards fit the catalogue, both hatch buttons dispatch and the Update Log opens, expands, scrolls and closes with the credited avatar. Gate passed 151 Lune tests, five gate tests and zero type errors. Play fixtures were removed.

Evidence is under `RojoTest/assets/pets/solar-crown-v1/`.

## Egg hatch motion — 2026-11-24

- [x] Rojo served BALL at localhost:34872 and Studio Edit received the animation changes before the desktop Play check.
- [x] Samples 1 ms on either side of takeoff, landing, a queued tap, charge and freeze confirm continuous position, scale and tilt. The takeoff height-scale step fell from 0.2591 to less than 0.0001.
- [x] Isolated desktop Play exercised the HatchTap callback without purchasing an egg. One egg showed 14 cracks and three eggs showed 42. Both runs reached Continue without a profile or purchase request.
- [x] Burst particles and roulette keep their bindings idle before the burst flash. The egg camera is fitted once and rotation alone skips mesh resizing. Verified in source and by successful live completion.
- [x] Full project gate passed after Update Log v0.8.1, including 151 Lune tests, five gate tests, Rojo build and zero type errors. Studio Play confirmed `MMA_AMM19` and the corresponding UserId for the bug-report credit.
- [x] Follow-up desktop pass of VerifyHatchReference and the Update Log panel completed during the ocean hatch optimization.
- [ ] Comparable frame-rate measurements. Studio render cadence varied between runs.

The SecondBrain vault configured in AGENTS.md was unavailable on this machine.

## Ocean egg hatch performance — 2026-11-24

- [x] Rojo HTTP 200 and Studio MCP confirmed World2 station art. Abyss contains 111 CSG parts, and the triple hatch fixture displayed all 333 real parts.
- [x] The desktop Abyss fixture recorded 27,750 shell-part CFrame changes before the optimization and zero after it. The three cameras turned, all 42 cracks appeared, the shell viewports stopped rendering after the burst, and Continue appeared. No purchases or profile writes were triggered by the fixture.
- [x] The desktop hatch verification passed 276 assertions across both worlds, covering crack stages, burst, roulette, badges, repeat opening and Effects off.
- [x] The presentation clock preserves visible motion during stalled frames, covered by the Luau test. The first-world deforming shell and the ocean orbit share the same timing.
- [x] Full project gate passed with 152 Lune tests, five gate tests, a Rojo build and zero type diagnostics. Update Log v0.8.1 shows the Ocean Depths entry and the confirmed profile's thumbnail reference. The desktop panel opened, expanded, collapsed, scrolled and closed.
- [ ] Consistent frame-rate target on player hardware. Studio's measured p95 frame time was approximately 160 ms before and 70 ms after in the triple Abyss fixture. Live hardware was not measured.

## Frost and Solar Crown animation — 2026-11-24

- [x] Rojo HTTP 200 and Studio MCP identified the World1 Glacier and Celestial stand visuals. Their live models contain 29 and 26 parts respectively.
- [x] Desktop stand fixture confirmed per-frame motion for both models on screen. With the camera turned away both auras switched off and the part CFrame changes stopped. On return, motion and effects resumed. Aura property-change events per rendered frame fell from 46 to about 23 for Frost and from 18 to 9 for Solar Crown. Raw FPS was not comparable because the Studio render cadence changed.
- [x] Desktop hatch sampled nine points per turn on the real models. Both cameras turned across all samples, both eggs rose by 101 design pixels, and shell part sizes and transforms stayed fixed. The first landing showed two cracks, then both sequences reached Continue.
- [x] Full project gate passed with 152 Lune tests, five gate tests, a Rojo build and zero type diagnostics. The expanded Update Log v0.8.1 entry rendered on desktop, with open, collapse, scroll and close verified. The author thumbnail reference matched the confirmed account, but image loading was not observed during the check.

## Ocean Depths balls and training lane concepts — 2026-11-24

- [x] Rojo HTTP 200 before the review. Studio MCP confirmed ten ball IDs in the World2 shop and seven training strips with different lengths and existing goal positions.
- [x] Inspected the existing low-poly ball renders and training field lineup. The concept boards preserve the spherical ball bodies, a clear training strip, visible lines and open goal mouths.
- [x] Reviewed the generated boards for ten distinct ball designs and seven distinct lane designs. Revised Jelly Pulse and Vent Obsidian after the first image pass. Saved the final boards and the exact prompts under `Assets/OceanDepths/Concepts/2026-11-24-balls-and-training/`.
- [x] Reviewed the revised ball sheet for ten sculpted constructions, with distinct forms for each concept. Saved the new sheet as v3 and kept v2 for comparison.
- [ ] Model proportions in Studio, ball silhouettes during live rolls and goal clearance in the actual scene. The deliverables are concept boards.

The configured SecondBrain vault was unavailable on this machine.

## Ocean Depths ball prototypes in Blender — 2026-11-24

- [x] Rojo returned HTTP 200 on port 34872 before work and at acceptance.
- [x] Reopened the scene in Blender 5.3 and verified ten independent ball collections with editable meshes, curves and materials. Each centered, closed body measures approximately two Blender units across.
- [x] Compared the 1680×910 lineup render with the concept sheet. Checked the spherical silhouettes, ten distinct ocean motifs and the absence of studs. Verified that the packed reference matches the original image byte for byte.
- [ ] Roblox import and rolling behavior. This pass covers Blender prototypes.

The scene and render are in `Assets/OceanDepths/BallPrototypes/`. The configured SecondBrain script was unavailable on this machine.

## Ocean Depths ball progression concepts — 2026-11-24

- [x] Rojo returned HTTP 200 before work. Reviewed the previous ten-ball sheet, the Ball 3D standard and the SecondBrain rarity ladder by hand. The project lookup still uses the card's old Windows account path.
- [x] Compared the revised 5×2 sheet with the original. Checked ten distinct ocean motifs, consistent round proportions and the shift from shallow relief to recessed assemblies, local emission and an exposed pearl core.
- [x] Verified the versioned PNG against the generated original by hash. The exact ImageGen prompt and row order are in the concept manifest.
- [ ] All-around geometry, rolling and in-game readability. This review covers the concept sheet.

## Ocean Depths v4 reference match in Blender — 2026-11-24

- [x] Rojo returned HTTP 200. Reviewed the Ball 3D standard and SecondBrain concept-matching checklist manually since the Vault card still points to the previous Windows account path.
- [x] Reopened the standalone Blender file, verified ten separately editable ball collections, and confirmed that the packed v4 reference matches the source PNG byte for byte. Each core is closed and centered, and the evaluated pieces had no zero-area faces.
- [x] Compared the front render to the reference at the same layout and inspected rear and oblique views. Corrected overlapping coral fan ribs, doubled jelly trim and the blocked pearl opening during review. The hidden sides use mirrored relief and continuous shell bands.
- [x] Blender Lab confirmed ten models in the active `Ocean Depths v4` scene in the existing window. The original `Scene` retained all three original objects.
- [ ] Performance and appearance in Roblox. This pass covers an editable Blender scene.

## Ocean Depths shop progression reference — 2026-11-24

- [x] Rojo returned HTTP 200. Compared the World1 stand screenshot and the ten configured slot positions. Reviewed the Ball 3D standard manually because the Vault card still points to the previous Windows account.
- [x] Verified five starter models across the front row and five advanced models across the back. Every ball has a distinct motif at a consistent size. The front progresses through grooves, panels and deeper relief. The back adds bronze, gold, contained light and a pearl centerpiece.
- [x] Reviewed the PNG for visual separation, then verified the saved copy against the generated original by hash. The exact ImageGen prompt and display order are in the concept manifest.
- [ ] Blender and Roblox implementation of this reference.

## Читаемость на телефоне — 2026-11-26

Studio Play, place `106456161057435`. iPhone 17 Pro и Samsung Galaxy A06 в LandscapeRight. Размеры ниже измерены в координатах интерфейса Roblox. Область камеры составила 750×381 и 705×338 px, рабочая область HUD — 750×323 и 705×280 px. Использованы карточка `03_Games/ball/card.md` и правило UI-05 из SecondBrain. Карточка найдена вручную, поскольку автоматический поиск привязан к старому пути.

- [x] Сняты HUD, Pets, Eggs, Shop, Pet Workshop и Update Log на обоих телефонах. Дополнительно просмотрены загрузка, Welcome Back, Balls и Settings на iPhone. Основная кнопка Kick, названия разделов и цены Hatch читаются. Кнопки Hatch и Hatch 3 составляют 46 px по высоте на обоих экранах.
- [ ] UI-05. Верхние кнопки перекрывают Auto Kick. На Galaxy в раскладке обычного игрока Daily пересекает кнопку на 44×11 px, Update Log — примерно на 7×11 px. Нижняя кнопка Balls заходит на видимый круг джойстика примерно на 27×9 px. Высота глифов Skill, Multiplier и подсказки удара на iPhone составляет 7–8 px. В отдельном предпросмотре шкалы силы на Galaxy число силы и сама шкала перекрывают Friend Boost и множитель HUD. [Обычный HUD на Galaxy](../RojoTest/.tools/mobile-ui-audit-2026-11-26/galaxy-hud-regular.png) · [Шкала силы](../RojoTest/.tools/mobile-ui-audit-2026-11-26/galaxy-kick-power.png)
- [ ] Pets. Крестик составляет около 29×29 px на iPhone и 25×25 px на Galaxy при принятом в проекте ориентире 44×44 px. Кнопки Recycle и Power на Galaxy составляют около 21×21 px, подписи действий и счётчики обрезаны. [Pets на Galaxy](../RojoTest/.tools/mobile-ui-audit-2026-11-26/galaxy-pets.png)
- [ ] Pet Workshop. На обоих телефонах обрезано предупреждение о том, что питомцы расходуются даже при неудаче. На Galaxy высота кнопки Craft составляет около 17 px, текста на ней — 7 px. [Pet Workshop на Galaxy](../RojoTest/.tools/mobile-ui-audit-2026-11-26/galaxy-workshop.png)
- [ ] Eggs и Shop. Четыре из пяти названий яиц первого мира обрезаются на обоих телефонах. На Galaxy в списке исходов высотой 45 px множитель первой карточки уходит ниже видимой области. В Shop статус `Off Sale` отображается как `Off...`. [Eggs на Galaxy](../RojoTest/.tools/mobile-ui-audit-2026-11-26/galaxy-eggs.png) · [Shop на iPhone](../RojoTest/.tools/mobile-ui-audit-2026-11-26/iphone-shop.png)
- [x] Update Log. Заголовок и текст записи читаются после прокрутки, сделанной через `CanvasPosition` в Play. Первое изменение находится ниже видимой области при открытии. [Начальный экран](../RojoTest/.tools/mobile-ui-audit-2026-11-26/iphone-update-log.png) · [После прокрутки](../RojoTest/.tools/mobile-ui-audit-2026-11-26/iphone-update-log-scrolled.png)
- [ ] Физический телефон и тач-ввод. Для снимков окна открыты штатным обработчиком `Open` из Studio Server, без покупки и получения наград. MCP-клик по карточке Pets в симуляторе не открыл карточку, поэтому её раскрытое состояние не оценивалось. Play остановлен, симулятор вернулся в `default`.

## Предупреждение Pet Workshop — 2026-11-26

- [x] UI-05 для предупреждения Forms. На iPhone 17 Pro (750×381) и Galaxy A06 (705×338) в LandscapeRight обе строки видны над кнопкой в состояниях Craft и Confirm. Roblox сообщает `TextFits=true`. Высота текста составляет 28 и 24 px соответственно. У пояснения о сохранении мутации `TextFits=true` на обоих экранах.
- [x] Кадры до и после сняты в одинаковом состоянии Confirm с одним выбранным Wind Cactus и шансом успеха 20%. Интерфейс использует реальную оболочку Pet Workshop и изолированный инвентарь. Выбор питомца и переход к Confirm не отправили ни одной команды на сервер. Проверка Auto-fill и перехода на Mutations также прошла. [iPhone до](../RojoTest/.tools/workshop-warning-2026-11-26/iphone-before.png) · [iPhone после](../RojoTest/.tools/workshop-warning-2026-11-26/iphone-after.png) · [Galaxy до](../RojoTest/.tools/workshop-warning-2026-11-26/galaxy-before.png) · [Galaxy после](../RojoTest/.tools/workshop-warning-2026-11-26/galaxy-after.png)
- [x] Выпуск `0.8.2` сохранён как черновик Update Log. На ПК в Play проверены открытие журнала, текст и подпись автора, раскрытие и сворачивание записи, прокрутка на 200 px и закрытие. `node RojoTest/tools/check.mjs` прошёл, включая 152 теста Lune, 5 тестов гейта, сборку Rojo и проверку типов.
- [x] Повторная проверка после подключения Rojo к `localhost:34872`. В Edit place `106456161057435` получил Workshop и запись Update Log. В новом Play с обычным HUD выбрали одного Clover Bunny и дошли до Confirm. На iPhone 17 Pro и Galaxy A06 в LandscapeRight обе строки предупреждения и пояснение о мутации помещаются целиком (`TextFits=true`) над кнопкой. Confirm оставили ненажатой. Play остановлен, симулятор возвращён в `default`. [iPhone в синхронизированном Play](../RojoTest/.tools/workshop-warning-2026-11-26/iphone-synced-play.png) · [Galaxy в синхронизированном Play](../RojoTest/.tools/workshop-warning-2026-11-26/galaxy-synced-play.png)

## Перекрытия мобильного HUD — 2026-11-26

- [x] UI-05. Свежий Play синхронизированного place `106456161057435`, iPhone 17 Pro (750×381) и Galaxy A06 (705×338) в LandscapeRight. Auto Kick целиком внутри безопасной области и примерно на 10 px ниже верхней полосы в покое. Расчёт по максимальному масштабу анимации оставляет 5,6 и 5,9 px соответственно. Кубок, заголовок и `Off Sale` помещаются внутри кнопки. [Кадр iPhone](../RojoTest/.tools/mobile-hud-2026-11-26/iphone-17-pro.png) · [Кадр Galaxy](../RojoTest/.tools/mobile-hud-2026-11-26/galaxy-a06.png)
- [x] Balls имеет область нажатия 44×44 px и находится на 55,7 px выше области касания `DynamicThumbstickFrame` на iPhone и на 49,3 px выше на Galaxy. Все семь кнопок меню в покое также вне этой области. Замеры сделаны с включённым `TouchGui` и видимым джойстиком.
- [x] В Play на ПК проверены исходная позиция Auto Kick и двухколоночное меню. В Update Log `0.8.2` проверены автор, раскрытие, сворачивание, прокрутка и закрытие. `node RojoTest/tools/check.mjs` прошёл. Play остановлен, симулятор в `default`.

## Тач-приёмка мобильного HUD — 2026-11-26

Рубрика прототипа по карточке BALL. Область проверки — Auto Kick, Balls и штатный джойстик Roblox. Studio Play, place `106456161057435`, ориентация LandscapeRight. Карточку прочитали вручную, так как её путь относится к прежнему профилю Windows.

- [x] iPhone 17 Pro, 750×381. Auto Kick целиком видна и через `Activated(Touch)` открывает Shop. Отдельное касание Balls открывает My Balls. Движение джойстиком переместило персонажа на 28,6 студов и оставило меню закрытым, даже когда касание закончилось на самой кнопке Balls.
- [x] Galaxy A06, 705×338. Auto Kick целиком видна и через `Activated(Touch)` открывает Shop. Отдельное касание Balls открывает My Balls. Движение джойстиком переместило персонажа на 32,1 студа и оставило меню закрытым, даже когда касание закончилось на самой кнопке Balls.
- [x] UI-05 и тап по кнопкам в рамках проверенного сценария. До верхней полосы от Auto Kick около 10 px на обоих телефонах. Balls расположен выше области касания джойстика на 55,7 и 49,3 px. Входные координаты сверены по событиям ввода эмулятора. [Журнал касаний](../RojoTest/.tools/mobile-hud-2026-11-26/touch-readiness.json)
- [x] Play остановлен, симулятор возвращён в `default`, временные наблюдатели удалены.

## Кат-сцены открытия Solar Crown и Jelly — 2026-11-26

Карточка BALL из SecondBrain сверена вручную. Её регистрация содержит путь прежнего профиля Windows.

- [x] Rojo обслуживает `RojoTest/default.project.json` на порту 34872. Проект собирается с новой клиентской сценой.
- [x] Тесты покрывают буфер пяти нажатий, итоговые цвета вплоть до Secret, точный счётчик из весов, замедление рулетки, оба легендарных тайминга и личные жесты. Серверные пулы и обработчики выдачи сохранены.
- [x] Статическая проверка подтверждает один таймер сцены, шесть частей на пьедестал, ограниченное число эффектов и повторное использование звуковых голосов. Анализ типов и проверка Studio-скрипта в проектном гейте проходят.
- [x] В Studio Edit загружены четыре резервных звука. Стеклянный щелчок — 2.09 с до обрезки, стеклянный разлом — 1.58 с, щелчок пузырька — 0.21 с, подводный выброс пузырьков — 1.45 с. Временные звуковые объекты удалены.
- [x] После синхронизации Rojo пройдена 171 проверка в Studio Play. Одиночные Solar Crown и Jelly, тройное открытие, пять быстрых кликов, Continue, Open again и закрытие до награды проверены на изолированных результатах без покупок или команд, меняющих профиль. Крест удаляет сцену и её звуки. Сохранена запись для каждого легендарного раскрытия.
- [x] Roblox одобрил атлас `96671854724460` и звук `124265016088077`. Оба загрузились в клиенте BALL. Кадры Sky Pegasus доступны в обеих позах, атлас работает на обоих разломах, Play зафиксировал отдельные сигналы стеклянного и подводного раскрытия. У Jelly подтверждены 40 объектов реальной модели и сиренево-бирюзовая вспышка.
- [x] В черновике Update Log `0.9.0` указан вклад подтверждённого игрока MMA_AMM19. На ПК открыли окно, раскрыли и свернули пункт, загрузили аватар, прокрутили список на 100 px и закрыли окно.
- [x] Проектный гейт прошёл. 155 тестов Lune, 5 тестов гейта, сборка Rojo и ноль ошибок типов.
- [ ] Сопоставимый замер FPS на устройствах игроков не проводился.

### Условный счётчик в кат-сцене — 2026-11-26

- [x] 156 тестов Lune и проектный гейт прошли. Для каждого тира проверены разные промежуточные числа, стабильная цель и затухание тряски. Счётчик использует локальные данные показа, реальные шансы остаются в каталоге яйца.
- [ ] Проверить кадры нового счётчика в синхронизированном Studio Play. Rojo вернул HTTP 200, а Studio Edit ещё показывает предыдущий исходник.

### Референс рулетки Pet Workshop — 2026-11-26

Карточка BALL из SecondBrain сверена вручную. Рабочий путь отличается от пути, указанного в карточке. Область проверки — отдельная визуальная проба в Studio Play.

- [x] Rojo ответил на порту 34872. Studio Play использует станок и 3D-модель Honey Bee из BALL. Клик по Confirm fusion запустил пробу на ПК.
- [x] Рулетка замедлилась, приблизилась в 1,158 раза и задрожала. После остановки центр карточки Diamond совпал с центром указателя. Подтверждено записью и логом прогона.
- [x] Спустя 0,46 с после фиксации станок вспыхнул, разлетелись голубые осколки, Honey Bee сделала зигзаг и вернулась на подставку. В кадре видны алмазный окрас и прирост Skill с ×1,15 до ×1,60. Проверено по записи `.tools/hatch-cinematics/workshop/studio/pet-workshop-roulette.mp4`.
- [x] Временный интерфейс и его ресурсы удалены из Play. Запись сделана на демонстрационном результате, без обращения к серверной механике слияния.

### Рулетка Pet Workshop в стиле BALL — 2026-11-26

Профиль прототипа. Карточку BALL и bouncy-motion v4 из SecondBrain сверили вручную. В карточке указан путь прежнего профиля Windows. Эталон оформления — окно Pet Workshop на 00:13–00:17 в предоставленном клипе.

- [x] Проверили Rojo на порту 34872. Для пробы взяли окно, иконки, типографику, кнопки и палитру действующего BALL. Сверили кадры Fail, Diamond и состояния прокрутки с исходным видео.
- [x] На ПК Confirm запустил локальное слияние на тестовом наборе. Запись показывает остановку Fail и раскрытие Diamond Sky Pegasus. В выбранной позиции Diamond центр плашки совпал с указателем. Полное появление 3D-портрета следует за текстом результата.
- [x] В дереве рулетки шесть переиспользуемых плашек. По завершении вращения флаг активности перешёл в false. При выключенных эффектах отдельная проба сразу показала итог без прокрутки.
- [x] Временный интерфейс, камера и настройки показа сброшены. Play остановлен. Исходники игры и игровой журнал для этой визуальной пробы не менялись.
- [ ] Сравнительный замер времени кадра не проводился.

### Совмещённый референс Pet Workshop — 2026-11-26

Карточка BALL и стандарт интерфейса из SecondBrain сверены вручную. Область проверки — отдельный визуальный вариант в Studio Play.

- [x] Rojo ответил на порту 34872. В прототипе используются окно и элементы действующего Pet Workshop. В левой панели видны реальные станок BALL и Honey Bee. Сверено со снимками двух исходных референсов.
- [x] В записи справа прокручиваются шесть переиспользуемых карточек. Приближение и тряска заканчиваются в позиции Diamond. Замер совпадения центра карточки и указателя дал ошибку меньше 0,01 px.
- [x] После паузы 0,40 с станок вспыхивает. Видны бирюзовые осколки, увеличенная Diamond Honey Bee и её короткий зигзаг над подставкой. Отображается прирост ×1,15 → ×1,6. Доказательство — `.tools/hatch-cinematics/workshop/combined/pet-workshop-honey-bee.mp4`.
- [x] Временная сцена удалена, Play остановлен. Крафт проверен на локальном наборе; исходники игры и данные живого игрока не менялись.

### Обновление действующей рулетки Pet Workshop — 2026-11-26

Карточка BALL, палитра и движение из SecondBrain сверены вручную. Область проверки — обновление экрана результата без замены окна мастерской.

- [x] В изолированном Studio Play загружены актуальные файлы с диска. На подходе к указателю у итоговой карточки был знак вопроса и подложка без цвета награды. При остановке Diamond совпал с указателем с ошибкой менее 0,01 px. Замер масштаба у остановки — 1,11. Видны блик и отложенный показ имени питомца. Запись `.tools/hatch-cinematics/workshop/roulette-refresh/pet-workshop-roulette-refresh.mp4`.
- [x] В рулетке шесть плашек. При Effects Off проверены Fail и мутация Storm. Результат и отклик сработали один раз на показ. Уничтожение окна во время прокрутки отменило оставшиеся обновления и отклик.
- [x] `node RojoTest/tools/check.mjs` прошёл. Сборка Rojo, 156 тестов Lune, 5 тестов гейта, ошибок типов нет. Запись внесена в черновик Update Log с подтверждённым игроком MMA_AMM19.
- [ ] Проверка в штатном окне Pet Workshop и визуальная проверка записи Update Log после синхронизации. Rojo отвечает на 34872, Studio в Edit, плагин показывает Connect и открытый place ещё содержит старый контроллер.

### Появление питомца в Pet Workshop — 2026-11-26

Карточка BALL и стандарт интерфейса SecondBrain сверены вручную. Во время прокрутки слева остаётся вопросительный знак. После фиксации появляется маленький силуэт, затем поворот, вспышка, прыжок и мягкий отскок. При вспышке обводка результата реагирует справа. Звук запускается на раскрытии.

- [x] Studio Play с актуальными модулями и изолированным крафтом Diamond Honey Bee. Запись подтверждает силуэт, лучи, искры и прыжок. В прогоне с Diamond замерены 21 активная искра, масштаб питомца около 1,23 и пик обводки около 8 px. Кадры и клип находятся в `.tools/hatch-cinematics/workshop/pet-reveal/`.
- [x] При Effects Off отдельный прогон Frost сразу показал статического питомца, оставил искры и лучи скрытыми и вызвал отклик один раз. Временный интерфейс удалён, Play остановлен.
- [x] `node RojoTest/tools/check.mjs` прошёл. 156 тестов Lune, 5 тестов гейта, сборка Rojo и ноль ошибок типов. Черновик Update Log обновлён в существующей записи Pet Workshop.
- [ ] Синхронизация штатного place с Rojo и визуальная проверка Update Log. На момент проверки модуля в Studio Edit ещё не было. Мобильная проверка отложена по правилам проекта.

### Доработка раскрытия и приземления Pet Workshop — 2026-11-26

Карточка BALL сверена вручную. Для раскрытия применены рекомендации SecondBrain по подготовке и контакту. Оболочка и кнопки используют текущий стиль BALL.

- [x] Изолированный Studio Play, Diamond Honey Bee. По записи и выборкам подтверждены чёрный силуэт, приглушение соседних плашек, цветная вспышка, полёт, сжатие питомца и свет при приземлении. Запись находится в `.tools/hatch-cinematics/workshop/reveal-polish/pet-workshop-reveal-polished.mp4`.
- [x] При выключенных эффектах Frost показал статичного питомца. Свет при приземлении был скрыт, отклик вызван один раз. Временное окно удалено, Play остановлен.
- [x] Гейт прошёл. 156 тестов Lune, 5 проверок гейта, сборка Rojo, ошибок типов нет. В существующей записи Update Log описано итоговое движение.
- [ ] Штатный place ожидает подключения плагина Rojo. Проверка через открытую копию Studio и визуальная проверка Update Log пока не засчитаны.

### Интеграция обновлённого Pet Workshop в BALL — 2026-11-27

Карточка BALL из SecondBrain сверена вручную. Проверка на ПК в штатном place `106456161057435`.

- [x] После подключения Rojo через `localhost:34872` в Studio Edit подтверждены обе новые клиентские зависимости и актуальные исходники рулетки и раскрытия. Новый Play загрузил эти модули через штатный клиент.
- [x] Мастерская открылась по маршруту Pets → Craft, отображался инвентарь и blur дошёл до 22. Результат Diamond сгенерирован изолированным вызовом `PetCrafting.fuse` и передан в обычный `PetCraftResult`. Проверены силуэт, фокус, вспышка рамки, приземление и возврат к инвентарю через Continue. Действующий профиль и валюта не использовались в тестовом крафте.
- [x] В штатном Update Log видна запись Pet Workshop с автором MMA_AMM19. Проверены раскрытие, сворачивание, прокрутка и закрытие окна.
- [x] Сборка, 156 тестов Lune, 5 проверок гейта и проверка типов прошли. Play остановлен. Запись `.tools/hatch-cinematics/workshop/reveal-polish/pet-workshop-in-game.mp4`.
- [ ] Клик по крестику самой мастерской через MCP не подтвердился. Закрытие проверено при переходе к другому окну, возврат к списку проверен через Continue.

### Аудит питомцев и референсы Ocean Depths — 2026-11-27

Область — аудит 25 моделей World1 и 2D-концепты 30 морских питомцев. Автоматическая приёмка SecondBrain не разрешила карточку из-за пути прежнего ПК. Карточка BALL и применимые правила 3D сверены вручную.

- [x] Локальный Rojo на 34872 ответил HTTP 200. В Studio Play проверены пять стендов и пять пулов World1, 25 загруженных шаблонов и размеры. Каждый шаблон содержит один текстурированный `MeshPart` `Body` без коллизий.
- [x] Все 25 моделей сверены по рендерам спереди и сзади, исходникам и каталогу. Куб, фаска, лицо, опоры и характерные придатки описаны в [аудите](world1-pet-audit-2026-11-27.md).
- [x] Для World2 сверены пять физических стендов и четыре обычных пула. В [брифе](../Assets/Pets/World2/turnarounds-v1/README.md) указан отдельный путь Jelly через `AdminEgg`.
- [x] На шести финальных листах проверены номера 01–30 и по три ракурса на строку. Бриф содержит единый язык форм, видовые признаки и указания по согласованию деталей для 3D.
- [x] Листы сохранены в проекте с исходными запросами и ссылками. Второй проход ImageGen уточнил противоречия в хвостах, клешнях и плавниках. Оставшаяся приблизительность проекций отмечена в брифе.

Приёмка живых моделей, их масштаба рядом с аватаром и поведения в Play относится к будущему моделированию и импорту.

### Модели Ocean Depths в Blender — 2026-11-27

- [x] Локальный Rojo ответил HTTP 200. [Файл Blender](../Assets/Pets/World2/models-v1/Ocean-Depths-Pets.blend) повторно открыт. Проверены 30 именованных моделей в шести коллекциях, 984 меша и соответствие номеров исходным листам.
- [x] Замкнутость отдельных мешей и крепление внешних деталей подтверждены проверкой геометрии. Внутренние пузырьки Bubble Jelly учтены как отдельные объёмы. По [фронтальному рендеру](../Assets/Pets/World2/models-v1/preview.png) и контрольным видам в профиль и со спины проверены видовые признаки.
- [x] В открытом Blender активирована сцена `Ocean Depths Pets`. Blender Lab подтвердил 30 корней и по пять питомцев в каждой из шести групп.

Профиль проверки — редактируемая модель в Blender. Импорт, материалы и масштаб в Roblox ещё предстоит проверить при интеграции.

### Питомцы и яйца Ocean Depths — 2026-11-27

- [x] Rojo на 34872 отвечает. Проектная проверка включает 158 Lune-тестов, 5 тестов инструментов, сборку Rojo и проверку типов без ошибок.
- [x] Пять морских пулов содержат 21 вид. Royal Medusa — 22-й вид и гарантированное дополнение к Glitched Dragon. Studio загрузила 25 мешей и общую текстуру без ошибок. Фронт, силуэт и цвет проверены на шести образцах в Studio Edit после исправления разворота.
- [x] Изолированная проверка Studio на копии существующих стендов подтверждает шесть названий, отдельные узлы Pearl и Jelly, табличку Pearl с ценой, неизменный CFrame и размер жемчужины после двух применений. Проверен независимый пул первого мира.
- [x] Изолированный тест серверного обработчика подтвердил оба платных питомца, повтор чека после неудачного сохранения без дубликатов и доставку Royal Medusa из резерва после загрузки сохранения и освобождения места.
- [x] После подключения Rojo свежий Play подтвердил отдельные узлы Pearl Egg и платного Jelly Egg, меши и точки взаимодействия.

Действующий товар 3728591825 возвращается из MarketplaceService со статусом Off Sale. Реальные покупки не выполнялись. [Состав яиц и ассеты](../docs/ocean-eggs.md).

### Разворот океанских питомцев при раскрытии — 2026-11-27

- [x] В Studio Play воспроизведён тройной результат с Royal Orca и двумя Deep Manta. Исправлен поворот 25 частей шаблонов. При центрировании сохраняется поворот импортированного меша.
- [x] В свежем Play лица всех трёх питомцев видны на итоговом кадре. У всех 22 морских моделей игровой клон сохраняет заданную ориентацию. Проверен Clover Bunny первого мира. Кадр находится в `RojoTest/.tools/ocean-pets-v1/hatch-facing.png`.
- [x] Штатный сценарий `VerifyHatchReference` прошёл 200 проверок двух миров. Для тройного океанского открытия проверены три 3D-модели и положение камер.
- [x] В Studio Play проверены запись v0.10.0, аватар MMA_AMM19, раскрытие, сворачивание, читаемость и прокрутка в изолированном Update Log. Временные окна удалены, Play остановлен.

Автоматическая приёмка SecondBrain не сопоставила текущий каталог с карточкой прежнего ПК. Область проверки и доказательства перечислены выше.

### Общий масштаб морских питомцев при раскрытии — 2026-11-27

- [x] Все 22 корпуса имеют одинаковую проекцию при одинаковом размере области просмотра. В контрольной области 200 × 200 разброс меньше 0,1 px. Самые широкие габариты Prism Manta входят в кадр.
- [x] В Studio Play проверены косатка и две манты на итоговом экране. Кадр `RojoTest/.tools/ocean-pets-v1/hatch-uniform-size.png`. `VerifyHatchReference` прошёл 206 проверок.
- [x] Полная сборка и 158 тестов прошли. В Update Log проверены актуальный текст, MMA_AMM19, раскрытие, сворачивание и прокрутка.

### Концепты мячей и тренировочных дорожек Ocean Depths — 2026-11-27

- [x] Сервер Studio Play подтвердил по 10 слотов мячей и 7 дорожек в обоих мирах, состав моделей, ширину 7,8 stud и длины покрытий 20,4–34,8 stud. Мячи World1 сопоставлены с поворотными рендерами Blender, дорожки — с действующим модулем оформления и утверждённым листом. Текущий ряд Ocean Depths проверен кадром Studio.
- [x] На четырёх листах все 17 позиций с читаемыми названиями. Проверены контуры мячей, белые сетки и свободные полосы от входа до ворот. После правки входные эмблемы дорожек 05–07 лежат на плитах. PNG открываются, ссылки и состав промптов сверены.
- [ ] Пропорции новых моделей при вращении и размещение тематических опор в Studio проверяются при реализации по выбранным референсам.

Автоматическая приёмка SecondBrain вернула ошибку сопоставления каталога с карточкой игры. [Комплект и разбор](../Assets/OceanDepths/Concepts/2026-11-27-balls-and-training/README.md).

### 3D-модели мячей и дорожек Ocean Depths в Blender — 2026-11-27

- [x] Повторное открытие `.blend` в Blender 5.3 подтвердило 10 коллекций мячей, семь дорожек, 22 упакованные карты и отдельные корни моделей. У мячей общий максимальный диаметр 1,458 stud. Пять направлений просмотра подтверждают, что рисунки продолжаются вокруг корпуса.
- [x] Габариты полос 7,8 × 20,4–34,8 stud и проёмы ворот сверены с Studio Play. В Blender проверены открытые входы, контраст сетки, отступы семи дорожек и расположение базальтовых труб за плоскостью сетки. Три маркера дыма находятся в жерлах.
- [x] Studio Play подтвердила повтор HD Studs 3,6 stud в World2. На авторских картах в Blender совпали физический шаг 0,9 stud, фаза UV и целые ряды. Рендеры входа и группы полей подтверждают стыки и гладкие дренажные кромки.
- [ ] Игровой импорт, коллизии и анимация частиц проверяются на отдельном этапе Roblox.

Правила 3D, карты и VFX прочитаны из SecondBrain. Автоматическая карточка привязана к пути прежнего ПК. [Blender-комплект и рендеры](../Assets/OceanDepths/TrainingKit/README.md).

### Ревизия прогрессии мячей Ocean Depths — 2026-11-27

- [x] На скриншоте подтверждены четыре выбранные модели. Два новых листа закрывают остальные позиции 03, 04, 06, 07, 09 и 10. Сверены подписи, сферический контур и отличительная крупная деталь каждой позиции.
- [x] Полный порядок и мотивы для обратных сторон описаны в [комплекте референсов](../Assets/OceanDepths/Concepts/2026-11-27-ball-progression/README.md).

Игровой масштаб, поворотные виды и реакция игроков проверяются на этапе новой сборки.

### Уточнение референсов мячей Ocean Depths — 2026-11-27

- [x] Подтверждённый пользователем лист сохранён. №3 получил тёмно-синюю акулью палитру, №4 стал круглым крабом, №6 — батископ.
- [x] Для №7, №9 и №10 проверен новый лист с диско-шаром, кракеном и короной приливов. Основные формы прилегают к сфере и читаются по цвету и неглубокому рельефу. [Оба листа и описание](../Assets/OceanDepths/Concepts/2026-11-27-ball-progression-v2/README.md).
- [x] После согласования все десять мячей собраны в порядке прокачки на одном листе. Сверены полнота силуэтов, номера, подписи и источники. [Финальный лист и перечень](../Assets/OceanDepths/Concepts/2026-11-27-approved-balls/README.md).

### Гранёные модели десяти одобренных мячей — 2026-11-27

- [x] В исходном `.blend` десять коллекций с одобренными формами. У всех мешей реальные треугольники и плоские нормали. На крабе, батископе, кракене и короне использованы пяти- и шестиугольные ячейки на базе схемы Classic Ball.
- [x] Проверены пять направлений, повтор рисунка по корпусу, крупные силуэты и диаметр 1,458 stud. Поворотные рендеры и данные измерений находятся в [описании комплекта](../Assets/OceanDepths/ApprovedBalls/README.md).
- [x] При повторном импорте GLB и FBX в Blender совпали десять корневых групп, число мешей, треугольники и размеры.
- [x] Материалы проверены после импорта в Roblox. Прозрачность оболочки Jelly Core задана в шаблоне Studio и подтверждена в Play.
- [x] Оболочка Jelly Core исправлена в версии 2. На сравнительном рендере пропало зерно на стекле. Повторный импорт GLB подтвердил непрозрачность 24%, Blended и отсечение задних граней. При повторном импорте FBX Blender возвращает режим Dithered. [Рендеры и файлы](../Assets/OceanDepths/ApprovedBalls/README.md).

### Мячи Ocean Depths в игре — 2026-11-27

- [x] Roblox одобрил один пакет. Studio импортировала 11 мешей и общую текстуру. Rojo подключил десять шаблонов World2.
- [x] Studio Play подтвердила все десять названий, места на витрине и подписи покупки. Буёк расположен на первой ступени, корона на десятой. Существующие цены проверены; World1 использует свой каталог моделей. В кадре витрины видно медузу через полупрозрачную оболочку.
- [x] В Play проверены десять клиентских предпросмотров мячей и загрузка ассетов без ошибок. Прозрачность Jelly Core остаётся 0,76 после скрытия и повторного показа мяча.
- [x] В Studio Play на ПК проверены открытие и закрытие Update Log, раскрытие и сворачивание записи о мячах, подпись автора с аватаром и прокрутка журнала.
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 158 тестов, сборку Rojo и проверку типов.

### Масштаб мячей Ocean Depths — 2026-11-27

- [x] В Studio Play максимальный габарит всех десяти слотов обоих миров совпадает: 1,458 stud. Минимальный зазор над пьедесталом в нижней точке анимации — 0,544 stud.
- [x] У всех десяти игровых моделей подтверждён габарит 1,1 stud, у моделей предпросмотра — 2,4 stud. Оболочка Jelly Core сохраняет прозрачность 0,76.
- [x] Прошли `node RojoTest/tools/check.mjs` и проверка Rojo в Studio.

### Разбор входа в Kick Zone и камеры удара — 2026-11-27

- [x] Сверены вход в зону, появление шкалы, вылет стрелы и смена ракурса перед попаданием. Ключевые кадры собраны в `.tools/learning/kick-camera-2026-11-26/shot-camera-frames.jpg`. Ввод игрока по записи не подтверждён.
- [x] По исходникам сверены спавн на Kick Zone, ручной тайминг, повторный Auto Kick, сопровождение мяча и выдача результата на последнем контакте.
- [x] Для варианта 2 собрана и визуально проверена [раскадровка из шести планов](references/kick-camera-variant-2.png). На входе открывается вертикальная POWER, после первого подтверждения на том же ракурсе показана круглая ACCURACY. Второе подтверждение ведёт к контакту, сопровождению и боковому плану последнего отскока. Шкалы сверены с `KickTiming` и `KickAccuracyMeter`.
- [x] Записан [видеореференс на карте BALL в Studio Play](references/kick-camera-variant-2.mp4). В постановочном дубле использованы текущий интерфейс тайминга, позы удара и траектория мяча. Лог подтвердил один вход, оба подтверждения, семь контактов и один переход на боковой план. Проверены кадры всех фаз готового MP4 до возврата к игроку. Запись без слышимого звука.
- [x] Записан [второй дубль в Studio Play](references/kick-camera-variant-2-v2.mp4). На кадрах видны постановка мяча двумя руками, наклон и замах во время POWER, заряд на ACCURACY, замедленный контакт и воздушные линии. Лог подтвердил оба подтверждения, семь контактов, плавный перевод камеры на последний отскок и обратный полёт мяча. Проверены кадры готового MP4 до приёма мяча. Длительность 11 секунд, без звука.
- [x] Комбинация проверена после внедрения. Итоги синхронизированного Play приведены ниже.

Автоматическая приёмка SecondBrain не сопоставила текущий путь проекта с путём в карточке Ball. Доступные правила и исходники сверены напрямую.

### Постановка ручного удара в игре — 2026-11-27

- [x] Полная проверка `node RojoTest/tools/check.mjs` прошла. 160 тестов Lune, 5 тестов Node, Rojo build и проверка типов без диагностик.
- [x] Изолированная проверка обработчика в Studio прошла 24 сценария. Подтверждены обе стадии, одноразовые токены, освобождение стойки и игнорирование запоздавшей отмены предыдущей подготовки.
- [x] В Studio Play временный стенд с текущими клиентскими модулями прошёл постановку мяча, POWER, ACCURACY, контакт, семь отскоков, боковой ракурс и возврат. Камера вернулась в Custom, мяч полёта удалён, ошибок стенда нет. Кадры в `.tools/kick-camera-storyboard/implementation`.
- [x] В Studio Edit на двух картах пройдены 6 084 пробы камеры при расчётных шагах 30, 60 и 120 FPS. Минимальное расстояние от камеры до мяча 5.68 studs. Сглаживание препятствий уменьшило максимальный шаг камеры на заданной траектории с 6.95 до 2.34 studs.
- [x] После синхронизации Rojo пройден обычный ПК Play. Вход снаружи запустил одну POWER. Два нажатия Space привели к одному удару, семи отскокам, одной награде и возврату камеры к FOV 70. Повторный вход снова открыл шкалу. Нажатие D отменило её, освободило стойку и вернуло камеру. Респавн во время подготовки вернул управление новому Humanoid без автостарта внутри зоны. Повтор через E и две шкалы дал второй завершённый удар. Суммарно 14 контактов, две выдачи, два возврата и оба мяча полёта удалены. Награды относятся к профилю Studio.
- [x] Update Log в ПК Play открылся и прокрутился. Пункт выпуска 0.10.0 раскрылся и свернулся, аватар и подпись MMA_AMM19 видны. Окно закрывается обычной кнопкой.
- [ ] Плавность на 60 FPS и других устройствах. Синхронизированный сеанс Studio держал 15 FPS в покое и во время удара. p95 времени кадра 67.94 и 72.57 мс соответственно.

### Вход в Kick Zone при запоздавшей позиции — 2026-11-27

- [x] Изолированный серверный прогон в Studio прошёл 32 проверки. Ранний запрос дождался позиции внутри площадки и создал одну стойку. Просроченный автоматический запрос завершился без предупреждения. Ручной запрос снаружи сохранил подсказку.
- [x] После Rojo-синхронизации в обычном Play игрок вошёл пешком снаружи. Сервер выдал один POWER и один ACCURACY, ложных предупреждений нет. Отмена вернула камеру в Custom и сняла фиксацию стойки.
- [x] Полный `node RojoTest/tools/check.mjs` прошёл. 160 тестов Lune, 5 тестов Node, проверка типов без диагностик. В ПК Play прочитан обновлённый пункт Update Log и подпись MMA_AMM19.

### Перенос веса и контакт ручного удара — 2026-11-27

- [x] В обычном ПК Play вход в Kick Zone дал одну вертикальную POWER. Первое нажатие Space открыло круглую ACCURACY, второе запустило один удар. В кадре видны перенос веса, раскрытие балансирующей руки и резкое разгибание голени. [Запись Studio Play со звуком](references/kick-windup-play.mp4), замах и контакт около 3–4,1 с.
- [x] В проверенном дубле R15 носок опорной стопы сместился не более чем на 0,013 stud от конца подъёма до вылета. На удержании позы зазор от границы бутсы до сферы мяча составил 0,016 stud. Звук запустился через 12 мс после маркера контакта, воздушные линии видны до отрыва мяча.
- [x] Сервер выдал семь отскоков и один результат. В записи камера сопровождает мяч и возвращается в исходный ракурс. Клиентский лог подтвердил `Custom` и удаление мяча полёта без ошибок. Медиана времени кадра составила 16,64 мс, p95 — 18,84 мс в этом дубле.
- [x] `node RojoTest/tools/check.mjs` прошёл. 161 тест Lune, 5 тестов Node, Rojo build, проверка типов без диагностик. Тест поз проверяет непрерывность обеих кривых и последовательность разворота таза и разгибания голени.
- [x] В ПК Play прокручен и раскрыт обновлённый пункт журнала 0.10.0. Текст помещается, подпись и аватар MMA_AMM19 загружены. Пункт сворачивается, окно закрывается.

Автоматическая приёмка SecondBrain `prototype` не сопоставила папку рабочей копии со старым путём в карточке Ball. Критерии опоры, контакта и стыка проверены по локальным заметкам и записи.

### Ловля мяча после ручного удара — 2026-11-27

- [x] В обычном ПК Play на R15 проверены обе шкалы, семь отскоков и одна выдача результата. В записи руки идут навстречу мячу, затем сгибаются и уводят мяч к корпусу. [Фрагмент возвращения из Studio Play](references/kick-catch-play.mp4), ловля около 0:03.
- [x] В 12 отсчётах вокруг ловли виден ровно один мяч. Первый отсчёт после передачи совпал с точкой обычного хвата, камера вернулась в `Custom`. Общая длительность возврата в этом дубле 1,47 с. Время между кадрами около 67 мс, плавность при 60 FPS в этом дубле не измерена.
- [x] `node RojoTest/tools/check.mjs` прошёл. 162 теста Lune, 5 тестов Node, Rojo build и проверка типов. Тест проверяет подвод рук, амортизацию и передачу мяча в рамках прежней длительности на трёх дистанциях возврата.
- [x] В ПК Play журнал прокручивается, обновлённый текст о ловле помещается в раскрытом пункте, отображаются имя MMA_AMM19 и аватар. Пункт сворачивается, окно закрывается.

Скрипт SecondBrain снова не сопоставил текущий путь с карточкой Ball. Приёмка выполнена по записи и тестам проекта.

### Замедление ловли мяча — 2026-11-27

- [x] Подлёт сохраняет прежнюю длительность на трёх дистанциях. Приём мяча к корпусу занимает 235 мс вместо 105 мс, полная сцена дольше на 130 мс. Проверено тестом и записью обычного ПК Play. [Запись Studio](references/kick-catch-slow-play.mp4), ловля около 0:03,5.
- [x] В Play на R15 обе кисти и мяч попали в границы кадра во всех 14 отсчётах фазы приёма. Камера проходит от фронтального к боковому ракурсу до перевода мяча в обычный хват, затем возвращается в `Custom`. Медиана времени кадра 16,58 мс. Дублирования и пропадания мяча в отсчётах нет.
- [x] Обе шкалы, один вылет, семь отскоков и один результат подтверждены игровыми событиями. В журнале прокручен, раскрыт и свёрнут обновлённый пункт. Текст помещается, аватар MMA_AMM19 загружен, окно закрывается.
- [x] `node RojoTest/tools/check.mjs` прошёл, 162 теста Lune, 5 тестов Node, Rojo build и проверка типов. Автоматическая приёмка SecondBrain не сопоставила путь рабочей копии с карточкой BALL, результаты зафиксированы здесь по записи и тестам.

### Видеореференс «Воздушный прорыв» — 2026-11-27

- [x] Записаны два удара в Studio Play на World1. События `Throw` подтвердили 0 и 2 Perfect. В [итоговом ролике](references/kick-air-breakthrough-play.mp4) показаны заряд, раскрытие серпа, две воздушные струи и порыв на последнем отскоке. Двойной Perfect начинается около 0:12, замедленный повтор контакта около 0:24.
- [x] Кадры контакта проверены в крупном плане на светлой зоне удара. На последнем отскоке на голубом поле видны дуга и частицы покрытия. В полёте голубой след мяча местами перекрывает новые струи.
- [x] Временная композиция удалена из игрового сеанса, камера вернулась в `Custom`, Play остановлен. Декодирование итогового MP4 прошло. Приёмка SecondBrain не сопоставила путь рабочей копии с карточкой BALL, проверка выполнена по кадрам и игровым событиям.

### Видеореференс «Удар с весом» — 2026-11-27

- [x] В обычном ПК Play на World1 записан ручной удар, игра подтвердила двойной Perfect и семь отскоков. На кадрах видны выброс крошки у бутсы, свободный полёт мяча и волна пыли с осколками на голубом покрытии. [Ролик и повторы контакта](references/kick-weighted-impact-play.mp4).
- [x] MP4 декодируется, проверены крупный план контакта, последний отскок и возврат. Временная композиция удалена, камера в `Custom`, Play остановлен. Автоматическая приёмка SecondBrain не сопоставила путь с карточкой BALL. Критерии читаемости сверены по записи.
- [x] Отдельный дубль совмещает крошку и пыль «Удара с весом» с экипированным Frost. Событие `Throw` вернуло трейл `Blue`, в кадрах виден морозный след, зарегистрированы семь отскоков. [Ролик «Удар с весом + Frost»](references/kick-weighted-impact-with-trail.mp4).

### Видеореференс стихийного двойного Perfect — 2026-11-27

- [x] В ПК Play получен двойной Perfect с `Blue` (Frost), подтверждены семь отскоков. На кадрах видны ледяные осколки у бутсы, экипированный морозный след и веер шипов на последнем отскоке. [Ролик с повторами](references/kick-frost-double-perfect-play.mp4).
- [x] Обе записи с Frost декодируются, повторы проверены по кадрам. Временные композиции удалены из Play, камера вернулась в `Custom`. Проверена версия Frost, Electric в этот референс не входит.

### Видеореференс суперудара с зарядом на бутсе — 2026-11-27

- [x] В ПК Studio Play получен двойной Perfect с Frost; зарегистрированы семь отскоков. В [видеореференсе](references/kick-perfect-charge-play.mp4) видны две шкалы, растущая аура и искры у бьющей ноги, всплеск при контакте, трейл и волны отскока. Последнее касание видно на боковом плане с ледяными шипами, затем камера следует за мячом к игроку.
- [x] Участок полёта между вылетом и последним отскоком ускорен в монтаже в 1,65 раза. Стык проверен в итоговом MP4, крупный план контакта продублирован в половинной скорости. Нового баланса скорости в игровых исходниках нет.
- [x] Итоговый MP4 декодируется. Временные эффекты удалены, камера в `Custom`, Play остановлен. Автоматическая приёмка SecondBrain не сопоставила путь рабочей копии с карточкой BALL, проверены кадры и события Play.

### Суперудар и позиционный звук трейла — 2026-11-28

- [x] В синхронизированном ПК Studio Play с Frost подтверждены две шкалы, двойной Perfect, семь отскоков и один результат. Сервер передал 4,111 с полёта при базовых 6,784 с. Камера вернулась в `Custom`, мяч полёта удалён, ошибок прогона нет. [Запись реального темпа](references/double-perfect-super-kick-in-game.mp4).
- [x] В Play зафиксированы 17 кадров заряда у бутсы, 55 кадров дополнительных штрихов полёта и 3 кадра затухания у ловли. На последнем контакте виден усиленный акцент Frost. Запись около 15 FPS, при 60 FPS в этом сеансе плавность не измерена.
- [x] Свист и все семь звуков Frost загрузились и проигрались через `SkippingSounds` из движущегося мяча. Источник свиста прошёл 21,74 stud за 0,13 с, источники промежуточных отскоков — от 10,06 до 22,07 stud за тот же интервал. Конечный звук стартует на мяче в момент остановки.
- [x] `node RojoTest/tools/check.mjs` прошёл. 163 теста Lune, пять тестов Node, сборка Rojo и проверка типов без диагностик. Тест проверяет сокращение длительности только при двух Perfect.
- [x] Повторный обычный Play в основном place `106456161057435` подтвердил двойной Perfect с Frost, позиционный свист внутри модели мяча, семь отскоков, один результат и возврат камеры в `Custom`. Полёт 4,122 с при базовых 6,801 с.
- [x] Изолированный клиентский прогон в Play проверил все 10 экипируемых трейлов с двойным Perfect и вариант No Trail. Для каждого экипированного трейла подтвердились тематический эффект отскока, семь контактов с источником звука в мяче и один позиционный свист вылета. У No Trail зарегистрированы семь обычных контактов. В этом прогоне проверялись вызовы эффектов и адреса источников, звуковые файлы и полный ракурс ранее проверены на Frost.
- [ ] Журнал 0.11.0 добавлен в исходники. Studio осталась на прежней копии журнала после Play. Плагину Rojo нужно повторно подключиться к серверу на порту 34872 для проверки окна журнала.

Автоматическая приёмка SecondBrain не сопоставила рабочую копию с карточкой BALL. Результаты выше проверены по кадрам, событиям и тестам.

### Компактные мячи Football City — 2026-11-28

- [x] В Studio Play измерены все 20 игровых моделей. Десять моделей Football City имеют максимальный габарит 0,90 stud, десять моделей Ocean Depths — 1,10 stud. До изменения оба мира использовали 1,10 stud. Меньший габарит в первом мире выбран по видимой разнице на скриншотах, размеры стендов не менялись.
- [x] Обычный ПК Play с Basketball подтвердил габарит 0,90 stud при постановке и в полёте. Нижняя точка мяча оказалась на 0,025 stud выше лицевой поверхности площадки, сфера и габарит бутсы пересеклись на 0,011 stud в фазе контакта. Семь отскоков, один результат и возврат камеры в `Custom` подтверждены.
- [x] `VerifyRandomTraining` в Studio Edit проверил 14 дорожек обоих миров, 2 016 траекторий и 19 451 условие, включая высоту над покрытием и стык с сеткой. `node RojoTest/tools/check.mjs` прошёл с 163 тестами Lune, пятью тестами Node и чистой проверкой типов.
- [x] В ПК Play журнал 0.11.0 синхронизирован, пункт о мяче раскрывается и сворачивается. Текст помещается, аватар автора загружен, журнал прокручивается и закрывается.

Автоматическая приёмка SecondBrain не сопоставила путь рабочей копии с карточкой BALL. Проверки сделаны непосредственно в Studio и локальном наборе.

### Посадка всех мячей на покрытие Kick Zone — 2026-11-28

- [x] Серверный Studio Play проверил 180 постановок. Для каждой из 20 моделей в двух мирах измерены три позиции на площадке и три высоты корпуса. Нижняя граница модели во всех пробах на 0,025 stud выше верха декоративного покрытия.
- [x] В обычном ПК Play DragonSun стоял с зазором 0,025 stud над видимым покрытием. Позиция подготовки совпала с серверной позицией вылета, геометрия бутсы дошла до сферы мяча. Подтверждены семь отскоков, один результат и возврат камеры в `Custom`.
- [x] В ПК Play обновлённое описание посадки раскрывается и помещается в журнале, аватар автора загружен. Пункт сворачивается, список прокручивается, окно закрывается.
- [x] `node RojoTest/tools/check.mjs` прошёл с 163 тестами Lune, пятью тестами Node и чистой проверкой типов. Автоматическая приёмка SecondBrain не сопоставила путь рабочей копии с карточкой BALL, выполнены проверки в Studio Play.

## Проект экономики пяти миров — 2026-11-27

Профиль prototype применяется к дизайн-документу и расчётной модели. Команда SecondBrain accept не сопоставила рабочую копию с карточкой по старому пути. Обязательные базовые правила проверены по доступной локальной копии Vault.

- [x] Сервер Rojo проекта Ball отвечает на порту 34872. Проверен запущенный процесс с проектом из RojoTest.
- [x] Текущая игра и проектная экономика описаны с опорой на `Worlds.luau`, `GameConfig.luau`, `Gameplay/Throw.luau` и документацию по балансу, монетизации и Питомнику.
- [x] Пять миров, две точки завершения, F2P и платный сценарий, крайние результаты гачи и варианты расходов прошли расчёт `node design/economy-model-2026-11-27.mjs`. Медианы входа и финала мира 5 составили 621 и 888 минут.
- [x] В документе указаны формулы для таблицы, допущения, три варианта короткого игрового цикла, Престиж и пределы накопительных бонусов.
- [ ] Плейтест и проверка выдачи в Studio после реализации. Длительность фактического цикла, интервалы микронаград и игровой баланс остаются гипотезами модели.

## Варианты цен каталога — 2026-11-27

Профиль prototype для проектных цен. SecondBrain accept не сопоставил карточку Ball с текущей рабочей копией.

- [x] Rojo проекта Ball отвечает HTTP 200. Проверены каталоги двух миров, подписи и покупка мячей, цены обычных и премиальных яиц, общие трейлы и дополнительные расходы.
- [x] В обоих вариантах проверено строгое возрастание 20 цен мячей и 10 цен яиц внутри миров и по сопоставимым слотам. В B цена первого морского товара выше последней цены Football City в каждой категории. Каждому из 11 трейлов соответствует одна глобальная цена в рамках варианта.
- [x] По действующим формулам проверен эталонный переход при 1 млн Силы. На первый морской мяч и яйцо с пустого кошелька нужно 5 ударов в A или 20 в B.
- [ ] Проверка в Play после выбора шкалы и реализации. Отдельные покупки мячей Ocean, сохранение владения и фактическая доступность базового комплекта на входе.

## Референс футбольных порталов — 2026-11-28

- [x] Исходный клип проверен по всей длительности и по кадрам с шагом 0,125 с вокруг переходов. Подход открывает Worlds около 00:16, а снаряд достигает портала около 00:39, 00:57 и 01:16. Общий обзор и крупные планы находятся в `.tools/learning/portal-reference-2026-11-28/`.
- [x] [Лист концептов](../output/portal-reference/ball-portal-goals.png) показывает вход в Ocean Depths и обратные ворота в Football City. Прямые перекладины, боковые сетки, названия направлений и вид за проёмом различимы в обоих вариантах.
- [x] В [аниматике](../output/portal-reference/ball-portal-transition.mp4) кадрами подтверждены удар, подлёт за мячом, рябь на входе и прибытие персонажа. MP4 полностью декодирован FFmpeg, 7,40 с, 1280×720, 30 кадров/с, звуковая дорожка AAC.
- [x] Действующие условия входа сверены с `Worlds.luau` и `Gameplay/WorldTravel.luau`. Переход по попаданию мяча показан как предложение для BALL.
- [ ] Проверка игровых ворот и возвращения управления в Studio Play относится к будущей реализации. Автоматическая приёмка SecondBrain не сопоставила текущий путь с карточкой BALL.

### Вариант по переходу из видео — 2026-11-28

- [x] За основу взят переход на 00:56–00:58 пользовательского видео. В раскадровке аниматика проверены низкая камера за мячом, вход в центральный вихрь, заполнение кадра и появление игрока с обратным порталом слева.
- [x] Отдельный PNG показывает два варианта футбольных ворот. Бирюзовый вихрь ведёт в Ocean Depths, золотой — в Football City. [Лист ворот](../output/portal-reference/from-source-video/ball-portal-goals.png).
- [x] Проверены подписи и последовательность четырёх кадров, MP4 полностью декодирован. Длительность 5,70 с, 171 кадр, H.264 и AAC. [Раскадровка](../output/portal-reference/from-source-video/ball-portal-storyboard.png) · [Аниматик](../output/portal-reference/from-source-video/ball-portal-transition.mp4).

### Референс портала в BALL Studio — 2026-11-28

- [x] В ПК Play места `106456161057435` записан низкий пролёт за мячом на финише «Сакуры», вход через бирюзовый вихрь и прибытие в текущем лобби Ocean Depths. Золотые обратные ворота видны слева от маршрута, перед полем. [Кадры](../output/portal-reference/roblox-studio/ball-portal-studio-frames.png) · [Запись Studio Play](../output/portal-reference/roblox-studio/ball-portal-studio.mp4).
- [x] Оба портала установлены на ровную опору, проверенную лучами по центрам, углам и кромкам оснований. Ракурс прибытия перенесён за стойку Pearl Egg, чтобы она не закрывала обратные ворота.
- [x] Кнопка DEV → «Карта» и F4 запускают предпросмотр. В Play подтверждены полный цикл, повторный запуск, отмена через F4, восстановление HUD и типа камеры, отсутствие локальных актёров после завершения. Позиция настоящего персонажа и индекс мира сохранились.
- [x] Запись Studio кадрирована по области рендера, фрагмент с обрезанной надписью вырезан. Готовый MP4 полностью декодирован, 4,75 с с исходной звуковой дорожкой.

### Ворота во всю ширину стадиона — 2026-11-28

- [x] В ПК Play измерен входной портал от внешних краёв оснований. 66,70 studs при ширине газона 66,96 studs. Ворота привязаны к дальней линии, точки опор проверяются перед запуском. [Общий вид стадиона](../output/portal-reference/roblox-studio/full-width/stadium-overview.png).
- [x] На двух кадрах видны обе стойки, перекладина и сетка за полупрозрачной поверхностью. [Бирюзовый вариант](../output/portal-reference/roblox-studio/full-width/ocean-depths-cyan-gate.png) · [Золотой вариант](../output/portal-reference/roblox-studio/full-width/ocean-depths-gold-gate.png).
- [x] В Play зафиксированы пролёт, пересечение, прибытие и выход из превью. Тип камеры и позиция игрока восстановлены. `node RojoTest/tools/check.mjs` прошёл.

### Рифовые ворота Ocean Depths — 2026-11-28

- [x] По игровым кадрам проверены силуэт ворот, ступенчатые опоры с кораллами, волны над перекладиной и ракушка с футбольным мячом. Сетка читается за многослойным полупрозрачным вихрем. [Фронтальный кадр](../output/portal-reference/roblox-studio/reef-gate/reef-gate-front.png) · [Эмблема](../output/portal-reference/roblox-studio/reef-gate/reef-gate-crest.png) · [Опора](../output/portal-reference/roblox-studio/reef-gate/reef-gate-coral.png).
- [x] В ПК Play ширина осталась 66,70 studs. Проверки опоры охватывают основные подножия и новые рифовые основания. [Вид со стадиона](../output/portal-reference/roblox-studio/reef-gate/reef-gate-stadium.png).
- [x] Подтверждены все фазы превью до восстановления камеры. Фотографии сохранены в PNG, `node RojoTest/tools/check.mjs` прошёл.

### Рифовые ворота и поток искр в Studio Edit — 2026-11-29

- [x] В Edit места `106456161057435` добавлены `ReefGoal` в `Zone08/Environment` и `GoldenKickZoneEditAura` в `Lobby/KickZone`. Повторное применение переиспользовало модели. KickZoneFloor сохранил CFrame, Size и флаги физики. [Ворота в Edit](../output/kick-zone-and-portal-reference/edit/reef-goal-edit.png).
- [x] Покадровое сравнение одного ракурса в Edit подтвердило движение золотых штрихов. 17 Beam идут от нижней точки к верхней с положительным TextureSpeed, от 4,8 до 6,9 studs над основанием. [Фазы на четырёх кадрах](../output/kick-zone-and-portal-reference/edit/kick-zone-rising-sparks-edit.png).
- [x] В обычном Play у площадки активны 17 восходящих Beam и 34 искры. Высота одной искры за пять замеров выросла с 1,58 до 3,78 studs. На сервере одни рабочие ворота с WaterSurface, при старте ошибок нет. Копия ауры Edit из Play удалена.
- [x] `node RojoTest/tools/check.mjs` прошёл, 170 Lune и 5 Node. В журнале Play проверен выпуск 0.13.1. Кадр с раскрытой карточкой журнала не получен. Рабочая версия места Team Create сохранена как 1190.

## Движение экипированных питомцев — 2026-11-28

Профиль prototype для движения питомцев. Автоматическая приёмка SecondBrain не сопоставила текущую папку с путём в карточке Ball.

- [x] Исходник просмотрен по всей длительности. Отрезок около 0,65–1,4 с показывает покой, около 1,4–4,2 с — бег. Видны короткий подъём и чередующийся наклон корпуса со сдвигом между питомцами. Подготовлены [общий план](../output/pet-motion-references/01-original-idle-and-run.mp4) и [замедленный крупный план](../output/pet-motion-references/02-original-run-half-speed.mp4). Оба MP4 полностью декодированы FFmpeg.
- [x] В обычном Play на ПК три экипированных питомца идут строем за игроком, покачиваются со сдвигом и возвращаются к мягкому парению при остановке. В прогоне с выборкой около 60 кадров/с цикл на полном бегу занял около 0,48 с, размах подъёма — 0,50 stud, поперечный наклон — 8,4°. [Запись движения в BALL](../output/pet-motion-references/03-ball-studio-pet-movement.mp4) экспортирована в 30 кадров/с и полностью декодирована.
- [x] Изолированный прогон в Play с шагами 30, 60 и 120 Гц подтвердил сопоставимую амплитуду, сохранение моделей при повторе того же состава, мгновенный перенос строя при телепорте и скрытие с восстановлением при пропаже корня. Проверены обычный питомец и FlameCat, тестовые объекты удалены.
- [x] `node RojoTest/tools/check.mjs` прошёл. В `v0.11.0` на ПК проверены открытие, раскрытие, сворачивание, прокрутка и закрытие Update Log. Кадр `Ball_PetMotion_UpdateLog_Credit` подтверждает читаемость нового пункта, подписи и аватара MMA_AMM19. Для проверки кнопку Studio временно вернули в видимую область, затем восстановили позицию.

## Редкий футбольный суперудар — 2026-11-28

Приёмка prototype для Football City в ПК Play. SecondBrain проверен вручную по карточке и стандартам. Автоматическая приёмка не сопоставила путь из карточки Ball с рабочей копией.

- [x] Rojo ответил HTTP 200, исходники проверены в Edit после синхронизации. `node RojoTest/tools/check.mjs` прошёл, в том числе 165 тестов Lune, сборка Rojo и Luau без ошибок типов.
- [x] В Play изолированный профиль прошёл серверные этапы POWER и ACCURACY. При одинаковом результате шкал обычный удар дал 794 м, редкий дал 3970 м. На POWER броска не было, повтор токена ACCURACY не дал второго броска. Double Perfect с обычным броском остался в своей ветке. Математика отдельно проверяет шанс 1 из 100, пятикратную стартовую скорость даже при ограничении дальности и обратное преобразование времени отскоков.
- [x] Кадры `Ball_SuperKick_Final_Manga`, `Ball_SuperKick_Final_Aura` и `Ball_SuperKick_Approved_Finish` показывают манга-мимику под чёрным дождём, расходящиеся красно-чёрные ленты и яркий дальний луч с игроком на переднем плане. Две выборки Play подтвердили один и тот же центр мяча, активное свечение и положение камеры за игроком. Движение обратно началось после двухсекундной остановки. За удар зарегистрированы семь отскоков и одна выдача результата.
- [x] После полного цикла и при отдельной отмене в Play камера вернулась в Custom, HUD, уведомления и питомцы восстановились. Временные мяч, градация цвета и эффекты убраны, сервер снял блокировку позы и точку стриминга.
- [x] В ПК Update Log `v0.12.0` проверены открытие, раскрытие и сворачивание строки, прокрутка и закрытие. Текст и подпись MMA_AMM19 поместились, аватар загрузился. Для проверки кнопку Studio временно вернули в видимую область, затем восстановили позицию.

### Лицо в красной вставке — 2026-11-28

- [x] Rojo ответил HTTP 200. Studio Edit прочитала встроенные пиксели и подтвердила EditableImage 1024×1024 с прозрачным фоном. SecondBrain проверен вручную. Автоматическая приёмка не сопоставила путь из карточки Ball с текущей копией.
- [x] Кадр из ПК Play `Ball_SuperKick_HD_Face` показывает новую улыбку, красные радужки и чёткие контуры под дождём. В игровом прогоне подтверждены разрешение 1024×1024, деформация головы, семь отскоков, одна выдача результата и восстановление HUD и камеры.
- [x] При уничтожении катсцены исходная область пикселей перестала читаться. В Update Log `v0.12.0` проверены раскрытие, сворачивание, прокрутка, закрытие, читаемость обновлённого текста и аватар MMA_AMM19. `node RojoTest/tools/check.mjs` прошёл, 165 тестов Lune.

## Аниме-референс суперудара по Blue Lock — 2026-11-28

- [x] Rojo ответил HTTP 200. Исходный фрагмент с 01:26 до конца просмотрен по обзорным кадрам с шагом 0,5 с. Подготовка, контакт и промах вратаря дополнительно проверены с шагом около 0,17 с. Склейки сверены с фактическими таймкодами. [Посекундный разбор](references/ball-first-goal-anime-analysis.md).
- [x] В референсе BALL использованы шкала ANIM-01, опорная поза, единая точка удара для мяча и вспышки и отдельный отклик гола. Карточка Ball и профильные материалы SecondBrain проверены вручную из-за несовпадения пути рабочей копии.
- [x] Просмотрены кадры всех планов, включая оба крупных плана присланного лица. На финальной проверке низкого ракурса в кадре помещаются бьющий игрок, мяч, ворота и бутса соперника. Готовый MP4 полностью декодирован FFmpeg. 18,50 с, 1110 кадров, 1280×720, 60 FPS, стереозвук AAC 48 кГц. [Видео-референс](references/ball-first-goal-anime-reference.mp4).

### Аниме-референс на трассе BALL в Studio Play

- [x] Rojo ответил HTTP 200. В Play места `106456161057435` записаны реальная трасса Football City, аватар MMA_AMM19, его присланное лицо и игровые эффекты суперудара. Сохранились опорная бутса, манга-вставка, вспышка контакта и второй крупный план во время полёта.
- [x] Проверены остановка мяча в точке трассы, дальний луч за спиной игрока на 00:14,12–00:16,12 и последующий возврат мяча. На финишном ракурсе нет ворот и перчатки. Экипированный мяч, интерфейс и питомцы временно скрыты во время постановки.
- [x] Сведены замедленные отрезки захвата и записанные в Studio кадры стыков. По итоговым кадрам проверены полноразмерный рендер, читаемость лица, разнонаправленная аура и чистые склейки. FFmpeg полностью декодировал экспорт, 18,50 с, 1110 кадров, 1600×900, 60 кадров/с и стереозвук AAC. [Видео из BALL Studio](references/ball-super-kick-anime-in-studio.mp4).
- [x] Камера вернулась в Custom, временные эффекты и точки стриминга удалены, Play остановлен. Критерии SecondBrain проверены вручную. Автоматическая приёмка не сопоставила рабочую копию с путём карточки BALL.

### Усиленный VFX суперудара на трассе BALL

- [x] В ПК Play сняты подготовка, контакт и боковой план удара. Перед вылетом штрихи сходятся к бутсе и частицы травы зависают. Проверены три чёрно-белых кадра около 00:07,60–00:07,63, точка контакта, волна по газону и красная дуга с чёрной кромкой. На боковом плане видны опорная стопа и поднятая бьющая нога до склейки на мяч.
- [x] На пролёте проверены бело-розовый след, широкие красные ленты и чёрные ответвления. Ширина и размах лент пульсируют по расчётным таймкодам отскоков. Камера смотрит из-за игрока, пока мяч стоит на трассе в течение двух секунд. Три импульса по земле, жилы внутри луча и его схлопывание привязаны к одной точке остановки мяча.
- [x] Референс собран из кадров BALL Studio Play. FFmpeg полностью декодировал 1110 кадров, 18,50 с, 1600×900, 60 FPS и стереозвук. По кадрам проверены оба крупных плана, начало и конец вспышки, склейки и возврат мяча. Временные эффекты и точки стриминга удалены, камера восстановлена, Play остановлен. [Видео с усиленным VFX](references/ball-super-kick-vfx-studio.mp4).

### Замедленная подводка и манга-вставка

- [x] Rojo ответил HTTP 200. В ПК Play проверены замедленный перенос веса, движение бьющей ноги и отдельный силуэт мяча. В экспортированной вставке 14 кадров на 00:07,90–00:08,13. На кадрах `BALL_Retimed_Mono_QA` и `BALL_Retimed_MonoEnd_QA` просвет между бутсой и мячом сохраняется до вспышки.
- [x] Чёрные линии ускоряются к краям цветного плана. На монтажном листе проверены склейки вокруг вставки, вспышка и резкий вылет мяча на 00:08,20, фаза проводки и переход к пролёту. Анализ звуковой дорожки подтвердил пик удара на 00:08,20. Проверены дальний луч и возврат мяча.
- [x] FFmpeg полностью декодировал 1143 кадра, 19,05 с, 1600×900, 60 кадров/с и стереозвук AAC. Временные эффекты сняты, камера вернулась в Custom, Play остановлен. Автоматическая приёмка SecondBrain недоступна по пути проекта. [Видео с замедленной подводкой](references/ball-super-kick-vfx-retimed-studio.mp4).

### Манга-пролёт во вступлении

- [x] В первых 145 кадрах использован ранее записанный в BALL Studio Play пролёт над Football Field. На кадрах проверены футбольные панели, разметка под мячом, чёрно-белая обработка поля с красной аурой, штрихи по краям и волна по газону. На 00:02,42 после пролёта возвращается крупный план бутсы.
- [x] FFmpeg полностью декодировал 1143 кадра, 19,05 с, 1600×900, 60 кадров/с и стереозвук AAC. Склейка и таймкоды основного удара и двухсекундного дальнего луча сверены с предыдущим референсом. [Референс с манга-пролётом](references/ball-super-kick-manga-flight-studio.mp4).
- [ ] Новая запись в Play. После запуска Play соединение Studio MCP пропало. Для видеореференса использованы существующие игровые кадры и монтаж. Проверка рабочей копии через SecondBrain не сопоставила её с карточкой BALL.

### Манга-пролёт после контакта

- [x] Rojo ответил HTTP 200. Проверена последовательность существующих кадров BALL Studio Play. Ролик открывается планом неподвижного мяча у бутсы. Контакт и вспышка происходят на 00:05,80, а манга-обработка начинается на пролёте после 00:06,33. При возврате цвета сохраняется непрерывное движение камеры и мяча.
- [x] FFmpeg полностью декодировал 999 кадров, 16,65 с, 1600×900, 60 кадров/с и стереозвук AAC. [Референс в хронологическом порядке](references/ball-super-kick-manga-after-kick.mp4).

### Аура на дальнем плане до возврата мяча

- [x] Rojo ответил HTTP 200. Финал переснят в ПК Studio Play. На `BALL_FinalAura_Hold` красно-чёрные ленты движутся вокруг игрока, дальний луч читается поверх трассы. Проверка позиции мяча подтвердила двухсекундную остановку. В 00:14,24 сила ауры 1, в 00:14,30 при начале возврата 0,998, в 00:14,79 — 0,5, в 00:15,32 — 0.
- [x] В итоговом монтаже проверены вход в дальний план, схлопывание луча, затухание лент, возврат мяча, поза персонажа и затемнение. Декодированы 999 кадров, 16,65 с, 1600×900, 60 кадров/с и стереозвук AAC. Камера восстановлена, временные эффекты удалены, Play остановлен. [Видеореференс с обновлённым финалом](references/ball-super-kick-final-aura.mp4).

### Звуковая дорожка суперудара

- [x] В монтаже сопоставлены вспышка на 00:05,80, шесть промежуточных касаний газона и финальное касание на 00:12,27. В экспортированной дорожке у всех семи касаний уровень атаки выше уровня предыдущего окна. Тот же результат подтверждён для удара бутсой. Гул луча развивается во время остановки и затухает вслед за возвратом мяча.
- [x] FFmpeg полностью декодировал 999 кадров и стереодорожку AAC, 48 кГц. Интегральная громкость −17,4 LUFS, истинный пик −1,9 dBTP. Контрольная сумма видеопотока совпала с предыдущим экспортом. Автоматическая приёмка SecondBrain не сопоставила рабочую копию с карточкой. [Видеореференс с тематической озвучкой](references/ball-super-kick-light-speed-sound.mp4).

### Раскрытие редкости «1 К 100»

- [x] Rojo ответил HTTP 200. Вступление записано в ПК Studio Play на трассе BALL. На кадрах и по состоянию счётчика проверены рост знаменателя, фиксация `1 К 100` со звуковым акцентом около 00:00,77, подпись «СУПЕРУДАР» и неподвижность мяча до начала катсцены. Итоговое значение прочитано из `SuperKick.Odds`.
- [x] На 00:01,40 вступление переходит в крупный план бутсы. Проверены склейка, синхронизация последующих вспышек и звука, удаление временного интерфейса и мяча и остановка Play. FFmpeg декодировал 1083 кадра, 18,05 с, 1600×900, 60 кадров/с и стерео AAC. [Видеореференс с раскрытием редкости](references/ball-super-kick-1-in-100.mp4).

### Суперудар из референса в игре

- [x] Rojo ответил HTTP 200. `node RojoTest/tools/check.mjs` прошёл, 169 тестов Lune, 5 тестов проверки, чистые StyLua, Selene и Luau, Rojo build и sourcemap. SecondBrain прочитан вручную по карточке, правилам анимации и VFX и справочнику. Автоматическая приёмка не сопоставила рабочую копию с карточкой.
- [x] В ПК Studio Play изолированный розыгрыш прошёл POWER и ACCURACY через игровые обработчики. Сервер вызвал розыгрыш один раз, отправил семь касаний и выдал итог ровно один раз. Тесты подтверждают шанс 1 из 100 и пятикратную стартовую скорость, включая ограничение дальности.
- [x] На кадрах ПК Play проверены финальное число в раскрытии, крупный план бутсы, присланное лицо под дождём, просвет между бутсой и мячом в манга-вставке и чёрно-белый пролёт после контакта. Мяч сохранял позицию до вылета, а во время дальнего плана оставался в одной точке две секунды при видимом луче и активных лентах.
- [x] После начала возврата исчезли луч и ленты, затем исчезли кинематографический интерфейс и временный мяч. Камера восстановилась в Custom, громкость музыки вернулась к начальной. Клиент подтвердил загрузку и воспроизведение шести ресурсов тематической озвучки. Дорожка игры собрана из доступных Roblox-звуков.
- [x] В ПК Update Log открыт текущий черновик `v0.13.0`. Проверены раскрытие и сворачивание пункта, чтение обновлённого текста, подтверждённый ник и аватар MMA_AMM19, прокрутка и закрытие. Кадр `BALL_Rare_UpdateLog` подтверждает результат. Исходное положение верхней панели восстановлено.
- [x] Повторный прогон свежей сборки подтвердил проводку. Через 0,30 с после удара бьющая стопа находилась на 1,63 stud выше опорной. После возврата мяча камера была в Custom, а временный интерфейс отсутствовал.

### Золотая Kick Zone и переход в Ocean Depths · 2026-11-28

Область проверки — два видеореференса для согласования дизайна. Критерии FX-03, FX-04 и WORLD-06 применены к записи вручную. Автоматический `mem.mjs accept` не сопоставил рабочую копию с сохранённым путём карточки BALL.

- [x] Входная запись проверена от начала до конца. Четыре обзорных листа и детальные кадры находятся в `.tools/learning/kick-zone-portal-2026-11-28`. Rojo ответил HTTP 200, Studio вернула рабочий place 106456161057435.
- [x] В записи ПК Play видны светлая линия, янтарная дымка и блики с подхода и в широком ракурсе. При входе импульс идёт по краям, надпись и шахматка читаются. [Ролик](../output/kick-zone-and-portal-reference/ball-kick-zone-golden-aura.mp4) · [кадр](../output/kick-zone-and-portal-reference/kick-zone.png).
- [x] В портальном превью видны ворота с подхода, мяч и воронка в момент контакта, цветовая склейка и персонаж на дорожке Ocean Depths. Лог фаз подтверждает `Preparing → Chase → Crossing → Arrived → Idle`. [Ролик](../output/kick-zone-and-portal-reference/ball-ocean-depths-portal-transition.mp4) · [кадр](../output/kick-zone-and-portal-reference/reef-goal.png).
- [x] Оба H.264 MP4 полностью декодированы, 1440×810, 223 и 163 видеокадра. Сессия ПК Play остановлена, Studio вернулась в Edit.
- [ ] Серверная проверка попадания, сохранение разблокировки, медленная подгрузка и возврат управления в штатной игре относятся к реализации перехода. Видеореференсы показывают визуальную последовательность в изолированном превью.

### Рифовые ворота Ocean Depths · три ракурса · 2026-11-28

- [x] Rojo ответил HTTP 200. В Studio MCP измерена ширина финишного поля BALL, 66,96 studs. Ширина модели с опорами — 66 studs, проём — около 54 × 16,4 studs.
- [x] Палитра песчаника, синего известняка и бирюзовой керамики взята из одобренного набора Ocean Depths (BALLART-02). SHA-256 исходных карт Color и Normal совпали с картами проекта. Шаг UV — 1,2 studs, повтор 4,8. Вид спереди, сбоку и сзади подтверждает целые ряды на открытых гранях строительных блоков, опоры и глубину сетки. [Лист](../output/reef-goal-turnaround/reef-goal-reference.png).
- [x] Устранены совмещённые поверхности на стыках стоек. После рендера проверены боковой манометр, крепление раскоса, задняя рама и двусторонний герб с одним мячом-жемчужиной.
- [x] Blender, GLB и FBX заново открыты в чистых сценах. Во всех трёх файлах 163 меша, общий габарит 66 × 16,2 × 25,878 и пять карт материалов. Максимум 9 700 треугольников на меш в исходнике. Доказательства в `.tools/reef-goal-turnaround/final.log` и `.tools/reef-goal-turnaround/verify-exports.log`.
- [ ] Посадка на финишную площадку, коллизии и анимация воды относятся к будущей интеграции. Автоматическая приёмка SecondBrain использует прежний путь карточки BALL, профильные правила применены вручную.

### Игровая золотая Kick Zone · 2026-11-28

- [x] Rojo вернул HTTP 200. Модуль и подключение к обычному клиенту подтверждены в Studio Edit. В PC Play у поля шириной 67,2 studs видно золотой контур, янтарную дымку и искры. Надпись и studs читаются. [Кадр из Play](../output/kick-zone-and-portal-reference/kick-zone-in-game.png).
- [x] Два прохода с дорожки в зону подтвердили `inKickZone`, запуск импульса и затухание. У 17 частей эффекта выключены столкновения, касания, запросы и тени. На изолированной фикстуре проверены режим Effects off, отключение декоративных слоёв вдали, перестроение по размеру и снятие эффекта при исчезновении пола. Фикстура удалена.
- [x] `node RojoTest/tools/check.mjs` пройден после записи журнала. 165 Lune, 5 Node, сборка Rojo, ноль диагностик Luau.
- [x] Английская запись в черновике 0.12.0 появилась в штатном окне Update Log. Ник MMA_AMM19 и UserId подтверждены из `Players.LocalPlayer`.
- [ ] Раскрытие, сворачивание и закрытие записи не завершены в общей сессии Studio. Во время проверки сеанс запустили заново для другой работы. Автоматический список SecondBrain использует прежний путь карточки BALL, критерии визуального эффекта проверены вручную.

### Рифовые ворота в City Stadium · интеграция · 2026-11-28

- [x] Штатный запуск ПК Play создаёт `World1/FootballCourse/Zones/Zone08/Environment/ReefGoal`. Rojo доставил модуль, шаблон и клиентскую анимацию в place 106456161057435. Повторный вызов `ReefGoal.apply` вернул ту же модель.
- [x] В Server Play проверены 451 закреплённая деталь, 26 блоков HD Studs, 20 несущих частей с коллизией и 139 элементов сетки без query/collide. По 36 лучам основания проходят проверку полной опоры. Две таблички смотрят по разные стороны. Модель стримится целиком.
- [x] В Client Play проверены движение водяной воронки и фазы F4 Preparing → Chase → Crossing → Arrived → Idle. Демонстрация использовала установленную модель без дубликата. [Кадр](../output/reef-goal-turnaround/reef-goal-in-studio.png) · [запись](../output/reef-goal-turnaround/reef-goal-in-studio.mp4).
- [x] `node RojoTest/tools/check.mjs` прошёл 165 Lune и 5 Node-тестов, Rojo build и Luau type check без диагностик. В ПК Play открыта запись Update Log, прокрутка довела до пункта, раскрылись подробности, имя и аватар MMA_AMM19. Текст помещается в карточке.
- [ ] Сворачивание пункта и закрытие панели через мышь не подтверждены в последнем прогоне. Поверх панели находился отдельный `StudioRarityOverlay`, затем Studio перешла в Edit. Автоматическая рубрика SecondBrain ссылается на прежний путь карточки BALL. Профильные критерии применены вручную.

### Гол через рифовые ворота · 2026-11-28

- [x] Подъём на 1,2 studs оставляет целый ряд HD Studs и прежнее пятно опоры. В Server Play высота полотна 17,6 studs. [Кадр нового портала](../output/reef-goal-turnaround/reef-goal-bright-portal.png).
- [x] В ПК Play зафиксированы левое смещение камеры, плавный подлёт мяча к воронке, бирюзовое перекрытие кадра и появление на стартовой площадке Ocean Depths. [Запись ручного удара](../output/reef-goal-turnaround/reef-goal-gameplay-transition.mp4).
- [x] В изолированном профиле пройдены оба этапа ручного удара, выданы одна награда и один переход. Сервер перенёс персонажа примерно через 2 мс после расчётного контакта при готовом стриминге. На прибытии персонаж разблокирован, результаты основного профиля в фикстуре не менялись. Вызов для закрытого мира отклонён.
- [x] `node RojoTest/tools/check.mjs` прошёл, 169 Lune и 5 Node-тестов, Rojo build и Luau type check без диагностик. Отдельные тесты покрывают короткий удар, промах, полёт с обратной стороны и старт с разных точек площадки.
- [x] Update Log v0.13.0 в ПК Play открывается, прокручивается и закрывается. Подробности раскрываются и сворачиваются, текст помещается, аватар MMA_AMM19 загружается. Play остановлен.
- [ ] Приёмка профиля prototype через mem.mjs использует прежний путь карточки BALL. Медленная сеть и опубликованный сервер в этой проверке не использовались.

### Зависание мяча перед рифовыми воротами · 2026-11-28

Область проверки — ручной гол при открытом Ocean Depths, пауза и вход в портал, переход камеры и возврат управления. Профиль prototype применён вручную к области проверки. Карточка SecondBrain указывает на прежний рабочий каталог.

- [x] В ПК Studio Play мяч затормозил перед воротами и на четырёх замерах фазы зависания не сместился. На восьми замерах втягивания расстояние до центра уменьшалось. Расчётные фазы после остановки занимают 0,34 и 0,60 с. [Запись ручного удара](../output/reef-goal-turnaround/reef-goal-hover-transition.mp4).
- [x] Камера зашла слева за мяч. Бирюзовый слой закрыл момент переноса и плавно открыл Ocean Depths. Игрок прибыл на стартовую площадку и получил управление обратно. На сервере один результат удара и один перенос, примерно через 12 мс после расчётного входа. Проверка закрытого мира отклонила переход.
- [x] Ролик H.264 1600×900 полностью декодирован. `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, Rojo build и проверку типов без диагностик.
- [ ] Обновлённый текст Update Log проходит тесты данных. Отображение именно этой редакции в ПК Play ожидает синхронизации модуля в Studio.

### Сглаживание перехода через рифовые ворота · 2026-11-28

- [x] Покадровый просмотр предыдущего клипа выявил резкое изменение темпа при торможении и одновременное перекрытие экрана. В новой кривой проверены входная скорость, нулевая скорость остановки, неподвижная пауза и монотонная фаза втягивания.
- [x] `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, Rojo build и проверку типов без диагностик.
- [x] В постановочном прогоне Studio Play на карте BALL записаны смещение камеры, зависание, втягивание, усиление воронки, водяная волна и раскрытие Ocean Depths. [Видео 1600×900](../output/reef-goal-turnaround/reef-goal-polished-preview.mp4) полностью декодировано. Превью использовало текущие модули анимации во временном сценарии. После него камера вернулась в Custom, временные объекты убраны, Play остановлен.
- [x] Rojo синхронизировал актуальные скрипты. В ПК Play у стартовой Kick Zone активны четыре стороны обводки, восемь слоёв дымки и двадцать две искры. В Edit клиентской модели нет.
- [x] Ручной удар в изолированном профиле на синхронизированной сборке дал один результат и один переход в Ocean Depths. На одиннадцати замерах втягивания расстояние до центра уменьшалось. Клиент передал камеру стандартному контроллеру под перекрытием. [Запись](../output/reef-goal-turnaround/reef-goal-polished-gameplay.mp4).
- [x] Обновлённый пункт Update Log в ПК Play открывается, разворачивается, помещается в строку подробностей и показывает MMA_AMM19 с аватаром. Проверены прокрутка, сворачивание и закрытие. Play остановлен.
- [ ] Карточка SecondBrain по-прежнему указывает на прежний каталог. Профиль prototype применён вручную к области проверки.

### Storm Summit, ворота Pearl Grotto и Pearl Egg · концепт · 2026-11-28

- [x] [Общий вид мира](../output/storm-summit-concept/storm-summit-overview.png) и [ракурс прибытия](../output/storm-summit-concept/storm-summit-arrival.png) показывают свободную ось поля, отдельную тренировочную зону, крупные studs и янтарное кольцо как ориентир со старта.
- [x] [Три ракурса ворот](../output/storm-summit-concept/pearl-grotto-goal-turnaround.png) показывают проём, опоры, сетку, раскосы и жемчужину над перекладиной. [Кадр в гроте](../output/storm-summit-concept/pearl-grotto-goal-ingame-concept.png) показывает палитру World2 и силуэт мяча на фоне течения.
- [x] [Три ракурса Pearl Egg](../output/storm-summit-concept/pearl-egg-turnaround.png) показывают овальную жемчужину, низкую переднюю створку, шарнир и подставку со studs.
- [x] [Концепт](../output/storm-summit-concept/README.md) связывает восемь предлагаемых зон с точкой прибытия и описывает переход через финишный портал. Область приёмки — эскизы, критерии проверены по пяти изображениям. Автоматическая рубрика SecondBrain использует прежний путь карточки.

### Orbital Station и шлюз в Pearl Grotto · концепт · 2026-11-28

- [x] [Станция](../output/orbital-station-concept/orbital-station.png) показывает прямой открытый вход со старта, сплошное поле, тренировочные боксы в стороне и крупный орбитальный ориентир.
- [x] [Шлюз с трёх сторон](../output/orbital-station-concept/pressure-gate-turnaround.png) показывает широкий проём, боковые опоры, раскосы и пол вровень с линией ворот.
- [x] [Шлюз в Pearl Grotto](../output/orbital-station-concept/pressure-gate-in-pearl-grotto.png) сохраняет палитру и разметку грота. Внутри проёма видна кольцевая планета со станции.
- [x] [Концепт](../output/orbital-station-concept/README.md) описывает восемь секторов и последовательность перехода. Область приёмки — эскизы. Рубрика применена вручную, карточка SecondBrain указывает на прежний рабочий каталог.

### Orbital Station от Нептуна до Солнца · 2026-11-29

- [x] Studio MCP в Edit проверил поля и состав моделей обоих бортов всех восьми зон World1, а также наличие OceanAtmosphere в восьми зонах World2. [Снимок состава](../output/solar-course-concept/world1-studio-audit.json). Для анализа атмосферы сверены проектные документы и клиентский контроллер.
- [x] [Концепт](../output/solar-course-concept/README.md) сопоставляет обе стороны Football City, даёт раскладку всех восьми планет и предлагает пространственные слои, движение, свет и звук по принципу Ocean Depths.
- [x] Проверены шесть концепт-изображений. На [общем виде](../output/solar-course-concept/solar-course-overview.png) видна непрерывная ось поля, четыре парных листа показывают различия боковых площадок, а [солнечный финиш](../output/solar-course-concept/solar-finish.png) читается на фоне яркого диска. Область проверки — эскизы.
- [ ] Движение, смена света, звук и прохождение игрового пространства относятся к будущему Play-прототипу. Карточка SecondBrain ссылается на прежний путь, критерии эскизов сверены вручную.

### Pearl Egg · модель Blender · 2026-11-29

- [x] Спереди, сбоку и сзади проверены жемчужно-белое яйцо, две ребристые створки, шарнир и сине-золотой постамент. Боковых звёздочек и мелких искр в сцене нет. [Основной ракурс](../Assets/OceanDepths/PearlEggStage/work/pearl-egg-preview.png), [боковой](../Assets/OceanDepths/PearlEggStage/work/profile.png), [задний](../Assets/OceanDepths/PearlEggStage/work/hinge.png).
- [x] За 120 кадров яйцо проходит 0,46 единицы по вертикали. По выборке каждые пять кадров пересечений со створками нет. Стенд неподвижен, поза яйца совпадает на стыке цикла. [Четырёхсекундное превью](../Assets/OceanDepths/PearlEggStage/work/pearl-egg-motion.mp4).
- [x] BLEND, GLB и FBX открылись в Blender с материалом белого перламутра. Оба экспорта содержат 11 мешей и 16 520 треугольников с сохранением размеров. GLB содержит движение яйца, FBX задаёт статичную позу. [Отчёт проверки](../Assets/OceanDepths/PearlEggStage/work/verification.json).
- [x] `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов проверки, Rojo build и проверку типов.
- [ ] Импорт и визуальная проверка в Studio не проводились. Результат сохранён как отдельный ассет. Автоматический профиль SecondBrain привязан к прежнему пути карточки, критерии для модели сверены вручную.

### Pearl Egg · установка в Ocean Depths · 2026-11-29

- [x] В Studio подтверждены станция `World2.Lobby.EggShop.PearlEggStand`, отдельные точки подписи и покупки, пол под прежним постаментом на `Y = 20,24` и дальность подсказки 12 studs.
- [x] В ПК Play на временной копии проверены контакт постамента с полом, сохранность точки покупки, перенос прежнего оформления в ServerStorage и повторное применение без смещения. Отдельная клиентская проверка зафиксировала 0,45 studs хода тестового яйца. Фикстуры удалены.
- [x] 2026-12-01 в ПК Play локально проверена геометрия из GLB на месте станции World2. Девять точек пятна контакта находят пол на одной высоте. После замеров временные меши и данные удалены, видимость исходной станции восстановлена.
- [x] 2026-12-02 одобренный ассет `124326936430433` установлен в Studio на прежнее место. Спереди и сбоку проверены пропорции, белый перламутр и опора. После исправления исходных размеров мешей все девять точек подошвы опираются на пол. Точка взаимодействия сохранила CFrame, подпись показывает `Pearl Egg` и `3M Wins`.
- [x] В ПК Play предзагрузка 15 мешей и трёх текстур завершилась без ошибок. Изолированный запуск штатного контроллера показал 0,53 studs хода яйца, неподвижное основание и отсутствие частиц. Штатное окно яйца в изолированной проверке открылось у нового меша и показало 3M и 9M Wins. Покупки не выполнялись.
- [x] В Update Log v0.16.0 проверены открытие, раскрытие и сворачивание пункта о яйцах, аватар MMA_AMM19, прокрутка и закрытие. `node RojoTest/tools/check.mjs` прошёл 176 тестов Lune, 5 проверок Node, Rojo build и проверку типов. Play остановлен.
- [ ] Обычный переход в Ocean Depths и покупка в игровом маршруте не проверены. В проверенном Play-прогоне `WorldRefs.portal(World1)` вернул nil и TravelZone не создалась, хотя портал существует в Edit.

### Orbital Station · первый игровой проход · 2026-11-29

- [x] Серверный Play подтвердил восемь полей по 324 studs с восемью разными цветами и вариант `HDStuds_SmoothPlastic_4p8`. 120 лучей в центре и у стыков попали в физическую поверхность. В корне World3 три категории, тематические объекты принадлежат своим секторам.
- [x] В клиентском Play кадры и замеры зафиксировали все восемь полей и планет, движение кометы, 24 панели звёздного фона, солнечную корону и тёплый свет у финиша. На финише Меркурий скрыт. При выходе клиент восстановил прежний туман и убрал космический слой. [Пролёт](../output/orbital-station-play/orbital-course-play.mp4) · [финиш](../output/orbital-station-play/solar-finish.png).
- [x] Ручной гол в Pearl Grotto на изолированном профиле перенёс игрока на старт World3. Зафиксированы один результат, один перенос, отказ для закрытого Ocean Depths и свободный персонаж после прибытия. После передачи освещения космическое небо видно с первого полного кадра прибытия. Из зоны возврата сервер перенёс обратно в Ocean Depths. Проверены подписи финишного сектора всех трёх миров. [Запись перехода](../output/orbital-station-play/ocean-to-orbital-station.mp4). Play остановлен.
- [x] В ПК Update Log v0.14.0 проверены новый пункт, его раскрытие и сворачивание, имя и аватар MMA_AMM19, прокрутка и закрытие. Текст помещается.
- [x] `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, Rojo build и проверку типов.
- [ ] Проверки опубликованной игры и мобильного режима не проводились. Автоматический профиль SecondBrain использует прежний путь карточки. Критерии карты и визуальных эффектов проверены вручную.

### BALL · референсы боковых локаций трёх миров · 2026-11-29

- [x] В Studio Edit сняты все восемь секторов Football City. Для каждого проверены левый и правый борт, крупные ориентиры, мелкий декор и читаемость поля. [Кадры](../output/world-detail-references/football-city/overview.png) · [данные Studio](../output/world-detail-references/football-city/studio-audit.json).
- [x] На восьми листах просмотрены все 16 эскизов Ocean Depths и Orbital Station. На каждом видны оба борта, тематические группы декора и разметка поля. В океане показаны подводный свет и морские обитатели, в космосе — цветовые сектора планет, звёздный фон и Солнце в конце. [Эскизы и разбор по секторам](../output/world-detail-references/README.md).
- [x] Критерии композиции, читаемости и детализации проверены вручную. Автоматический профиль SecondBrain использует прежний путь карточки проекта. Приёмка относится к референсам.

### Ocean Depths · детализация берегов · 2026-11-29

- [x] Свежий Studio Play после синхронизации Rojo собрал декор обоих бортов восьми полей. На каждый борт пришлось пять тематических групп и четыре фонаря. Повторный вызов сохранил все 144 модели. [Состав по локациям](../output/ocean-shoreline-play/studio-audit.json).
- [x] У всех 144 моделей подтверждена сплошная опора основания. У 1508 новых деталей проверены HD Studs 4,8, отсутствие выхода в габарит полёта и связность деталей с основанием. У 7300 подходящих исходных блоков бокового декора подтверждено покрытие. 264 луча попали во все восемь игровых полей, персонаж прошёл Coral Reef, ворота в конце Pearl Grotto присутствуют.
- [x] На кадрах всех восьми локаций читаются разные силуэты, свободное поле и подводный фон. На крупном кадре видны опора фонаря и рисунок studs на фасадах, торцах и дорожке. Дальний подводный фон подтвердился на клиенте с размером 900 studs и снялся при уходе из Ocean Depths. [Обзор](../output/ocean-shoreline-play/overview.png) · [крупный план](../output/ocean-shoreline-play/09-coral-shore-close.png).
- [x] В ПК Update Log v0.14.0 проверены новый пункт, имя и аватар MMA_AMM19, размеры текста, прокрутка и закрытие при переключении панели. `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, Rojo build и типизацию.
- [ ] Кнопка раскрытия подробностей вручную не проверялась. Автоматический профиль SecondBrain использует прежний путь карточки, критерии WORLD-01…07 и BALLW-10 сверялись с Vault вручную.

### Ocean Depths · свет глубин · 2026-11-29

- [x] Свежий Studio Play собрал 32 точки света в Jellyfish Canyon, Vent Fields, Abyssal Trench и Pearl Grotto. Повторная установка сохранила число точек. Источники стоят по обе стороны поля, не задевают коридор полёта и не участвуют в физике.
- [x] На кадрах и при пролёте читаются сиреневые и голубые колонии, янтарные кольца и искры жерл, свет на тёмных уступах и мятные кристаллы с падающими искрами. Максимум одновременно активны 16 ореолов, 8 локальных светильников и 10 новых эмиттеров. [Обзор](../output/ocean-bioluminescence/overview.png) · [пролёт](../output/ocean-bioluminescence/flythrough.mp4).
- [x] Приманка во время поворота следует исходной точке рига с ошибкой менее 0,001 stud. За цикл яркость изменилась от 0,65 до 4,25. При Reduced Motion свет установился на 2,45, новых частиц было 0. После возврата в Football City активных ореолов было 0. [Приманка](../output/ocean-bioluminescence/05-angler-lure.png) · [замеры](../output/ocean-bioluminescence/studio-audit.json).
- [x] В ПК Update Log открыта карточка и проверены короткий заголовок, кредит и аватар MMA_AMM19, прокрутка и закрытие при переключении панели. `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, Rojo build и типизацию.
- [ ] Кнопка раскрытия подробностей вручную не проверялась. Автоматическая приёмка SecondBrain ссылается на прежний путь карточки. Критерии FX-01, FX-03, FX-04 и WORLD-04…07 сверены напрямую по Vault и кадрам.

### Orbital Station · референс ворот с чёрной дырой · 2026-11-29

- [x] В Studio измерены рифовые ворота World1. Внешний габарит шаблона — 66 × 26,49 × 16,2 studs, проём — 53,95 × 17,6. Рабочая проба уложилась в 66 × 26,4 × 16,2, ширина поля 66,96.
- [x] Просмотрены [референс в Pearl Grotto](../output/orbital-gate-reference/pearl-grotto-gate.png) и [виды спереди, сбоку и сзади](../output/orbital-gate-reference/front-side-back.png). Низкая рама сохраняет узнаваемый силуэт ворот, а тёмный проём и наклонный диск читаются на светлом фоне грота. Мятные метки связаны с кристаллами локации.
- [x] Временная проба в Studio Play показала вращение световых частиц, паузу мяча перед проёмом и усиление ореола при втягивании. Новый корпус не создавал коллизий и существующая модель оставалась на месте. [Запись](../output/orbital-gate-reference/black-hole-vfx-play.mp4). Play остановлен.
- [ ] Рабочий триггер перехода и постоянная модель относятся к будущей сборке ворот. Визуальные критерии сверены напрямую по Vault, карточка автоматической приёмки указывает на прежний путь.

### Orbital Station · крупный план чёрной дыры · 2026-11-29

- [x] В Studio Play сняты покой и активная фаза внутренней части ворот. Светящийся диск читается вокруг тёмного ядра. Сбоку видны направления следов, которые ускоряются и сходятся к центру. На пике работают до 30 следов, их высоты в проходе 2,6–15,95 studs.
- [x] В кадре различимы подлёт, остановка мяча и усиление ауры перед втягиванием. Проверка Play подтвердила паузу по глубине и прохождение мяча за плоскость проёма. Запись длится 11,59 с, Studio завершила её без предупреждений. [Крупный план эффекта](../output/orbital-gate-reference/portal-interior-black-hole.mp4).
- [x] Проба была локальной и временной. Play остановлен. Критерии FX-01, FX-03 и FX-04 сверены по Vault и кадрам.

### Orbital Station · звёздный вихрь с дальнего ракурса · 2026-11-29

- [x] На кадре с расстояния 299 studs различимы три вращающихся спиральных рукава. Их расчётная ширина в проверенном ракурсе 97 px при ширине вьюпорта 1220 px. На крупном плане мягкие рукава отделяются от звёздных следов, тёмное ядро и мяч читаются при усилении эффекта.
- [x] В пробе 84 частицы. При подлёте ярко видны до 76 частиц и до 39 следов одновременно. Мяч задерживается перед проёмом и уходит за его плоскость. [Запись от дальнего плана до втягивания](../output/orbital-gate-reference/stellar-vortex-fly-in.mp4) длится 13,92 с, Studio завершила её без предупреждений.
- [x] Эффект проверен на временной клиентской модели в Studio Play. Play остановлен.

### Orbital Station · меню Worlds и переходы · 2026-12-01

- [x] На ПК в Studio Play одновременно видны три карточки Worlds. У Orbital Station есть собственный фон с Сатурном и цветными секторами. После прибытия текущая карточка показывает YOU ARE HERE.
- [x] Кнопка Teleport в лобби Ocean Depths ведёт на Kick Zone станции. После исправления владения персонажем проверены переход Football City → Orbital Station, положение клиента на площадке через 1,7 с и обратный маршрут Orbital Station → Ocean Depths. Wins при входе на станцию не списываются.
- [x] Сервер отклоняет запрос за пределами лобби-портала. В проверке с изолированным прогрессом World 3 недоступен до разблокировки Ocean Depths.
- [x] В Studio Play серверный обработчик удара с временным прогрессом обнаружил пролёт через OrbitalGate в Pearl Grotto. Через 1,21 с после начала зависания обработчик подтвердил прибытие в Kick Zone World 3. Через 1,7 с после перехода персонаж оставался на площадке и не был закреплён.
- [x] В ПК Update Log проверены открытие и закрытие, раскрытие и сворачивание пункта Orbital Station, прокрутка, подробности и подпись с аватаром MMA_AMM19. Тестовые интерфейсы удалены, Play остановлен.
- [x] `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, сборку Rojo и типизацию с нулём ошибок. Рубрика UI Ball сверена по Vault. Автоматическая приёмка SecondBrain требует совпадения пути игры с устаревшим путём в карточке.

### Orbital Station · концепты яиц и аур · 2026-12-01

Профиль prototype, область — анализ и статичные референсы. Автоматическая приёмка указывает на прежний путь карточки Ball. Применимые визуальные критерии сверены по Vault и справочнику вручную.

- [x] Rojo вернул HTTP 200 для проекта Ball. Studio MCP показал пятёрку World2 на общем стенде, отдельную станцию Pearl и высоту моделей пятёрки около 7,5 studs. Свойства аур подтверждены исходниками и шаблонами частиц в клиентском дереве.
- [x] Просмотрены морская линейка Blender, рендер Pearl и игровой кадр Saturn. На [листе World3](../output/orbital-eggs-concept/orbital-eggs-v1.png) видны шесть подписанных форм с различимыми крупными деталями. Для каждой описана отдельная траектория или последовательность свечения. [Разбор и референсы](../output/orbital-eggs-concept/README.md).
- [x] Копия листа совпадает с исходным PNG по SHA-256. Проверены девять локальных ссылок в описании.
- [ ] Полный чистый цикл аур Ocean Depths в Play закрывало окно Welcome Back. Движение сверено по контроллерам, а новый шаблон Pearl оценён по рендеру.
- [ ] Читаемость новых эффектов в движении, на светлом и тёмном фоне и с игровой камеры в Studio предстоит проверить после сборки (FX-03, FX-04).

### Orbital Station · стартовое лобби · 2026-12-01

Профиль prototype. Автоматическая приёмка SecondBrain указывает на прежний путь карточки Ball. Рубрика карты сверена напрямую с Vault, сборка проверена в Studio Play на ПК.

- [x] [Общий игровой кадр](../output/orbital-lobby-play/orbital-lobby.jpg) показывает компоновку Football City на палубе станции: Kick Zone, центральную развилку, тренировки справа, мячи слева, яйца и рейтинги вдоль задней переборки. Видны цельные клетки покрытия, ступенчатые стены, световые кромки, звёздный фон и шлюз.
- [x] На пяти маршрутах от развилки к станциям и первому полю прошли 330 проб физического пола и вертикального просвета. Стык Kick Zone с Нептуном по Z равен 124,000 studs. Центр витрины мячей совпадает с осью исходного подхода после переноса.
- [x] Проверка структуры World3 в Play подтвердила 8 полей, 7 дорожек, 10 мячей, 4 обычных яйца и отдельное особое яйцо. Перенос тестовой копии витрины сохранил привязки всех десяти мячей, подписей и точек покупки. Полная проверка всех миров останавливается на существующем невидимом `PenaltyLine` без PartRole в третьей тренировке World2.
- [x] Штатный переход привёл с портала Football City на Kick Zone станции. Персонаж дошёл до первой тренировочной дорожки, получил Skill, остановил тренировку штатной командой и вернулся с нового шлюза в Football City.
- [x] Повторная сборка сохраняет экземпляры лобби и курса. На изолированной копии миграция заменила старые Lobby и TrainingArea и сохранила экземпляр FootballCourse.
- [x] Десктопный Update Log показал версию 0.15.0 и аватар MMA_AMM19. Проверены открытие в оболочке журнала, раскрытие и сворачивание описания, прокрутка на 300 px, закрытие. Заголовок занимает 358 из 381 px.
- [x] Финальный `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, сборку Rojo и проверку типов с нулём ошибок. Play остановлен.

### Orbital Station · проба аур яиц · 2026-12-01

Профиль prototype. Область — проверка движения и контраста на временных корпусах, с критериями FX-01, FX-03 и FX-04 из Vault. Автоматическая приёмка ссылается на прежний путь карточки Ball.

- [x] Rojo проекта Ball ответил на порту 34872. В Studio Play собрана временная клиентская витрина из шести корпусов. Подтверждено отсутствие пробной витрины в следующей сессии.
- [x] На тёмном общем плане различимы шесть силуэтов, а на светлом крупном плане подтверждены контраст мятного скана, диагонального хвоста и золотого кольца. Исправленная щель Eclipse видна на тёмном общем плане. [Кадры и покомпонентный разбор](../output/orbital-eggs-concept/studio/README.md).
- [ ] Цельную запись движения подтвердить не удалось. Первая запись получилась с пустым изображением, повторная прервалась при выходе из тестового Play.
- [ ] Проверка чистовых моделей, яркости дуг Helios на близком плане и аур с реальной витрины Orbital Station остаётся на этап сборки.

### Orbital Station · детализация шести яиц · 2026-12-01

Профиль prototype. Область — геометрия, материалы, экспорт и статичная читаемость. Критерии силуэта и эффекта сверены вручную. Автоматическая приёмка SecondBrain использует прежний путь карточки Ball.

- [x] Rojo проекта Ball ответил на порту 34872. В Blender сохранена отдельная сцена из шести коллекций. На общем плане, сзади и в двух крупных планах различимы рельеф и световые акценты. [Модели и рендеры](../Assets/OrbitalStation/Eggs/README.md).
- [x] Открыт итоговый Blender-файл. Все шесть GLB и шесть FBX импортированы обратно с совпадающими треугольниками, материалами и границами с разницей менее 0,000001 единицы Blender. [Отчёт обмена](../Assets/OrbitalStation/Eggs/work/roundtrip.json).
- [x] В PC Studio Play из геометрии экспорта по одному собраны шесть временных мешей высотой примерно 7,2 studs на корпус. Сохранены отдельные кадры. Проверка Eclipse и Jovian Storm после исправления граней прошла. Временная витрина удалена, тестовый Play остановлен. [Кадры Studio](../Assets/OrbitalStation/Eggs/README.md).
- [ ] Постоянный импорт в Orbital Station, работа аур на новых корпусах и вид с реальной позиции игрока относятся к этапу установки.

### Orbital Station · подключение витрины яиц · 2026-12-01

Профиль prototype. Автоматическая приёмка SecondBrain использует прежний путь карточки Ball. Проверки физической опоры и движения выполнены через Studio MCP.

- [x] Сборка Rojo, типизация, 170 тестов Lune и 5 тестов Node прошли.
- [x] Во временной сессии PC Play пять станций с тестовой геометрией заняли места в нужном порядке. Проверены 45 точек опоры, пять существующих точек покупки, неизменность цен и пулов и повторная установка без дублей. Eclipse занял отдельный док без покупки.
- [x] В том же тесте измерено движение всех шести моделей и включение Beam у Comet и Jovian Storm. Временная сессия остановлена.
- [x] Постоянные модели загружены и одобрены. В свежем PC Play клиент загрузил 37 из 37 ссылок на меши, а по 9 лучей на каждом из пяти доков подтвердили опору. Проверены масштаб всех 37 мешей, названия на доках и игровых подсказках, прежние цены и пулы, смена фаз левитации и Beam у Comet и Jovian Storm. Повторный запуск сборщика сохранил шесть архивных визуалов без дублей. [Витрина](../Assets/OrbitalStation/Eggs/work/installed-egg-row.png) · [Eclipse](../Assets/OrbitalStation/Eggs/work/installed-eclipse.png).
- [x] В PC Update Log v0.15.0 раскрыта и свёрнута запись о шести яйцах. Проверены имя и аватар MMA_AMM19, прокрутка до 200 px и закрытие окна. Проверка завершена 2 декабря. Тестовый Play остановлен. [Кадр журнала](../Assets/OrbitalStation/Eggs/work/installed-update-log.png).

### Orbital Station · периметр стартового лобби · 2026-12-01

Профиль prototype. Автоматическая приёмка SecondBrain по-прежнему указывает на прежний путь карточки Ball. Критерии формы, покрытия и опоры сверены по Vault и Studio Play.

- [x] Сравнены 128 конструктивных блоков каждого из первых двух миров с 174 блоками переборок станции. Объёмы совпадают с точностью измерения, блоки World3 не перекрываются. Верх четвёртого яруса на 49,2 studs над палубой.
- [x] [Общий игровой кадр](../output/orbital-lobby-play/orbital-perimeter.jpg) показывает замкнутые задние углы и проход к Нептуну. С уровня игрока видны полки, HD Studs, смотровые секции и опоры радиаторов. Лучи подтвердили опору в 16 точках у четырёх оснований радиаторов.
- [x] В Play игрок прибыл из Football City на Kick Zone, прошёл через лобби к боковой стене и остановился на её внутренней границе. Миграция на отдельной копии сохранила соседние объекты и убрала старые стенки; повторное применение оставило ту же модель периметра.
- [x] На втором обычном запуске периметр собрался снова. В десктопном Update Log проверены открытие, раскрытие и сворачивание пункта, прокрутка, аватар MMA_AMM19, читаемость обновлённого текста и закрытие окна.
- [x] `node RojoTest/tools/check.mjs` прошёл 170 тестов Lune, 5 тестов Node, сборку Rojo и проверку типов с нулём ошибок.

### Orbital Station · восемь планетарных секторов · 2026-12-01

Профиль prototype. Область — трасса World3, её боковые палубы и вид на финиш. Чек-лист собран из SecondBrain для доменов world, 3d и code. Старый путь карточки перенаправлен на текущий AGENTS.md в процессе чтения.

- [x] WORLD-01 и WORLD-02. Проверены 1 556 точек опоры на палубах. На близких ракурсах видны основания гироскопа, лабораторий и теплиц. Траектория шаттла проходит за внешним ограждением. [Кадры и аудит](../output/orbital-course-detail-play/README.md).
- [x] WORLD-03 и BALLW-02. Подтверждены 1 677 деталей с исходным HD Studs MaterialVariant на шаге 1,2. Сохранены 10,8-stud клетки и видимые стыки поля. [Крупный план и замеры](../output/orbital-course-detail-play/README.md).
- [x] WORLD-04, WORLD-05 и WORLD-06. На уменьшенных кадрах восьми зон различаются антенны, гироскоп, кран, штормовые камеры, солнечные панели, теплицы, радиаторы и щиты. Проверены обычная камера на Kick Zone и подход к воротам. [Кадры Play](../output/orbital-course-detail-play/README.md).
- [x] WORLD-07. Персонаж пересёк семь стыков полей и упёрся в оба существующих ограждения. Лучами проверены поверхности и ограждения. Сохранены Gate, Kick Zone, ShotFinish и SolarGoal. [Сырые результаты](../output/orbital-course-detail-play/studio-audit.json).
- [x] RBX-05, WF-03 и WF-11. Rojo синхронизировал модули. Пройдены 170 тестов Lune, 5 проверок Node, сборка и типизация. В отдельной копии проверена смена версии и сохранение соседних моделей. В десктопном журнале проверены открытие, читаемость записи и аватара, раскрытие и сворачивание, прокрутка и закрытие. [Проверка проекта](../docs/verification.md).
- [ ] Общий `VerifyWorldLayout` остановился на неклассифицированной прозрачной детали CrystalSide1 в тренировочной зоне World2. Отдельный аудит World3 прошёл.

### Orbital Station · аура чёрной дыры Eclipse Egg · 2026-12-02

Профиль prototype. Область — постоянная клиентская аура на существующем декоративном доке. Чек-лист собран из SecondBrain для vfx, feel и code с поправленным путём к AGENTS.md во временной копии карточки Ball. Пункты о разовом игровом событии и его звуке вне этой задачи.

- [x] FX-01. В PC Play видны тёмный силуэт, узкий горячий край диска и светящиеся следы, которые загибаются к яйцу. На одном потоке радиус за равные интервалы 0,6 с уменьшился на 0,46, 0,90 и 1,35 studs. Перед следующим циклом след гаснет. [Ролик](../output/eclipse-black-hole-play/eclipse-black-hole.mp4).
- [x] FX-03 и FX-04. Диск остаётся фиолетовым на светлой палубе, а дуги и частицы различимы на тёмной стене. Золотой серп и детали скорлупы видны вблизи и на подходе. [Крупный план](../output/eclipse-black-hole-play/eclipse-close.png) · [На подходе](../output/eclipse-black-hole-play/eclipse-approach.png).
- [x] RBX-05 и WF-11. В Play на удалении активны 0 Beam и скрыты все 14 частиц. При возвращении эффект возобновляется. У его деталей выключены коллизии, касания и запросы. Серверный док сохранился, аура есть только на клиенте, пять других яиц сохранены. Прошли 170 тестов Lune, 5 проверок Node, сборка Rojo и типизация без ошибок.
- [x] В десктопном Update Log запись Eclipse и автор MMA_AMM19 видны. Проверены открытие и закрытие окна, раскрытие и сворачивание пункта, читаемость, аватар и прокрутка до 200 px.

### Orbital Station · корпус Eclipse Egg · 2026-12-02

Профиль prototype. Область — силуэт яйца, движение скорлупы и связь корпуса с аурой. Критерии SecondBrain собраны из 3d, vfx, feel и code через временную копию карточки Ball с актуальным путём.

- [x] Видны чёрное ядро, фиолетовая скорлупа, свет по краям разлома и тёплая дуга вокруг ядра. Проверены [вид спереди](../output/eclipse-body-play/eclipse-front.png), [сбоку](../output/eclipse-body-play/eclipse-side.png), [с противоположного угла](../output/eclipse-body-play/eclipse-opposite.png) и [сзади](../output/eclipse-body-play/eclipse-rear.png). Тонкие кромки и диск видны на светлой палубе и тёмных стенах (FX-01, FX-03, FX-04).
- [x] За цикл расстояние между центрами створок по высоте меняется с 3,06 до 3,82 studs, верхняя створка меняет наклон примерно на 10°. Световая дуга ориентируется на камеру, ядро остаётся в центре, частицы движутся внутрь. [Видео Play](../output/eclipse-body-play/eclipse-black-hole.mp4).
- [x] Подтверждена статичная поза вдали, внешние лучи отключаются и возобновляются при приближении. У деталей корпуса нет столкновений. Существующий док, архив исходных визуалов и пять соседних яиц на месте.
- [x] Rojo доставил новый модуль. Пройдены 170 тестов Lune, 5 проверок Node, сборка и типизация. В desktop Update Log проверены читаемость обновлённой записи, аватар MMA_AMM19, раскрытие, сворачивание, прокрутка и закрытие (RBX-05, WF-11).

### Pet Workshop · две камеры · 2026-12-02

Профиль prototype. Область — кузница форм, реактор мутаций, демонстрационные питомцы и существующий вход в мастерскую. Контекст SecondBrain собран для 3d, vfx, design, feel и code.

- [x] В Blender проверены открытые камеры, контраст силуэтов, опоры и задние вентиляционные панели. BLEND, GLB и FBX совпали по 143 видимым мешам, размерам и 2 948 треугольникам. Два невидимых объёма коллизий есть в шаблоне Roblox. [Спереди](../Assets/PetWorkshop/work/front.png) · [Сзади](../Assets/PetWorkshop/work/back.png) · [Замеры](../Assets/PetWorkshop/work/verification.json).
- [x] В PC Play подтверждены 145 деталей и пять коллизий на станцию в Football City и Orbital Station. По девяти точкам основания в каждом мире поверхность совпала с нижней плоскостью с точностью замера. Координаты prompt сохранились.
- [x] В Football City клавиша E открыла рабочий Pet Workshop с вкладками Forms и Mutations. В Orbital Station у обоих демонстрационных питомцев замерен ход около 0,40 stud. При удалении камеры движение останавливается.
- [x] Пройдены 170 тестов Lune, 5 проверок Node, сборка Rojo и типизация. В Update Log на ПК проверены новая запись, читаемость текста, аватар MMA_AMM19, раскрытие, сворачивание, прокрутка и закрытие.
- [x] Изолированная повторная установка сохранила повёрнутое основание и постороннюю деталь. Получены две камеры, две подписи и один prompt без дубликатов.
- [ ] Визуальная проверка под освещением игры. Studio MCP показал интерфейс без 3D-сцены на кадрах обоих миров и во временной копии модели в Edit. Для оценки формы доступны рендеры Blender.

### Pet Workshop · оформление по мирам · 2026-12-02

Профиль prototype. Область — три тематические станции, их опоры, подходы и вход в существующий крафт. SecondBrain собран по доменам 3d, world, vfx и code. Для Ocean Depths использован одобренный кейс раковин №5 и его сочетание перламутра с синим известняком (BALLART-02).

- [x] Силуэты различаются на кадрах уровня игрока. [Football City](../output/pet-workshop-worlds-play/football-city.png) использует стадионную дугу и табло. [Ocean Depths](../output/pet-workshop-worlds-play/ocean-depths.png) использует раковину и иллюминатор. [Orbital Station](../output/pet-workshop-worlds-play/orbital-station.png) использует раскрытый док и магнитную раму (WORLD-04, WORLD-05, FX-03).
- [x] Пол под каждой станцией проверен в 25 точках, включая края и углы. Зазоров нет в пределах точности измерения, по пять коллизионных деталей на станцию. У морской станции три свободных подхода, персонаж прошёл перед ней по всей ширине (WORLD-01, WORLD-07).
- [x] В Football City вход через E открыл Forms и Mutations. В Ocean Depths и Orbital Station фактические prompt вызвали серверную команду открытия с изолированным состоянием игрока. В Orbital Station электроды повернулись на 27° за 0,55 с и остановились вдали.
- [x] Повторная установка заменила городские камеры на орбитальные на повёрнутой изолированной копии. Основание и посторонняя деталь сохранились, дубликатов подписей и prompt нет.
- [x] Три набора BLEND, GLB и FBX переимпортированы с совпавшими размерами и геометрией. Rojo доставил шаблоны, прошли 170 тестов Lune, 5 проверок Node, сборка и типизация. [Замеры экспорта](../Assets/PetWorkshop/work/verification.json).
- [x] В Update Log на ПК подтверждены читаемость записи и автор MMA_AMM19. Проверены раскрытие, сворачивание, прокрутка и закрытие окна.

## Темп прохождения двух миров · 2026-12-02

Профиль prototype. Область — тренировка AFK, удары, сила трассы и доступ к следующему миру. `mem.mjs accept` не сопоставил рабочий путь с карточкой Ball, где указан каталог другого пользователя. Применимые пункты кода и проверок взяты из локальных файлов рубрики SecondBrain.

- [x] Rojo проекта Ball ответил на порту 34872. Запущен один сервер с проектом `default.project.json` (WF-10).
- [x] Lune подтвердил готовность на 1 140-й и 2 340-й секундах модели стартовой тренировки. Большой запас Wins не обходит порог. Бонус практики ограничен 10%.
- [x] В Ocean Depths стартовая сила равна 0,25% порога, дальность нейтрального удара около 1,27 км из 18 км. Прогресс второго мира не растёт от занятий в первом.
- [x] Сохранение и повторная нормализация удерживают долю трассы и доступ из старых профилей. Dev Reset очищает обе трассы. ProfileStore остаётся серверным (RBX-04).
- [x] StyLua, Selene, 176 тестов Lune, 5 проверок Node, Rojo build и Luau typecheck прошли. Расчёт отделён от кода сцены. Английская запись есть в текущем выпуске Update Log (RBX-03, RBX-05, WF-03).
- [ ] Сверить доставку исходников, реальную тренировку, удары, оба способа перехода, статус в HUD и Update Log в PC Play (WF-11). Studio MCP потерял окно place 106456161057435. Оставшийся `Ball.rbxlx` в Play имел placeId 0 и не содержал новой модели прогрессии.
- [ ] Засечь новые непрерывную и смешанную сессии по реальным часам. Числа выше получены из расчёта и модульного теста.

## Pet Workshop · анимация камер · 2026-12-02

Профиль prototype. Основа — три выбранных игровых кадра и Blender-источник тех же мастерских. Проверки SecondBrain по форме, читаемости движения, стоимости VFX и пути игрока проведены в PC Play.

- [x] Силуэты и подписи видны при обычном освещении лобби. В Football City табло набирает заряд и искры поднимаются из кузницы. В Ocean Depths пузырьки движутся по сторонам питомцев, свет обходит иллюминатор. В Orbital Station док сканирует питомца, а магнитные кольца вращаются в разные стороны (FX-01, FX-03, FX-04). [Football City](../output/pet-workshop-effects-play/football-city.png) · [Ocean Depths](../output/pet-workshop-effects-play/ocean-depths.png) · [Orbital Station](../output/pet-workshop-effects-play/orbital-station.png) · [Ролик Play](../output/pet-workshop-effects-play/orbital-workshop.mp4).
- [x] У питомцев в шести камерах замерен вертикальный ход от 0,43 до 0,55 stud за цикл. Каждая камера переиспользует шесть частиц. На удалении частицы и свет гаснут, поза фиксируется, при возврате цикл возобновляется. Клиентские детали не участвуют в коллизиях, касаниях и запросах.
- [x] Все три основания стоят на полу во всех 25 точках каждой проверки, включая углы. У каждой станции пять коллайдеров и один промпт. Клавиша E в Ocean Depths открыла существующие вкладки Forms и Mutations. Тестовый результат Fusion Fail затемнил только Forms и вызвал реакцию питомца, без расхода материалов (WORLD-01, WF-11).
- [x] BLEND, GLB и FBX переимпортированы с совпавшими размерами и геометрией. Rojo доставил шаблоны и клиентский модуль. Пройдены 176 тестов Lune, 5 проверок Node, сборка и типизация. [Замеры экспорта](../Assets/PetWorkshop/work/verification.json).
- [x] В PC Play подтверждены итоговая запись Update Log, роль и аватар MMA_AMM19. Проверены открытие через штатное событие панели, раскрытие и сворачивание пункта, прокрутка на 200 px и закрытие.
### Orbital Station · плавность переходов планет · 2026-12-02

Профиль prototype. Область — движение планет и звёзд относительно камеры полёта.

- [x] WORLD-04 и WORLD-06. В изолированной сцене Studio Play штатная клиентская камера выполнила быстрый полёт к Меркурию и вернулась к игроку. На всех семи стыках зарегистрированы кадры, где видны обе планеты, в обоих направлениях. Поза дисков и звёзд совпала с позой камеры того же кадра. [Результаты](../output/orbital-course-detail-play/planet-transition-qa.json).
- [x] RBX-05 и WF-11. Пройдены 176 тестов Lune, 5 проверок Node, сборка Rojo, линтер и типизация. В основном place подтверждена синхронизация кода и Update Log, а в Play из Kick Zone видны восемь подготовленных дисков.
- [ ] Полный пролёт и взаимодействия с новым пунктом Update Log в основном place не подтверждены. Первый запуск превысил лимит инициализации в 60 секунд, второй завершился до считывания прогона.

### Worlds · карточка Orbital Station · 2026-12-02

Профиль prototype. Область — изображение третьей карточки. Критерии SecondBrain собраны из временной копии карточки Ball с актуальным путём проекта.

- [x] UI-01. Баннер подготовлен в ImageGen по [кадру лобби из Studio Play](../Assets/UI/Worlds/OrbitalStation-studio.jpg) и двум изображениям из Worlds. PNG 2172 × 724, исходник и промпт сохранены в [каталоге баннеров](../Assets/UI/Worlds/banners.json).
- [x] UI-03. [Сравнение трёх баннеров в размере 696 × 144](../output/orbital-world-banner/world-cards-crop.png) показывает одинаковый верхний ракурс с полем слева и семью тренировками по центру. В кадре Orbital Station сохранились фиолетовая полоса и пьедестал Eclipse.
- [x] UI-04. В основном place портал Football City открыл Worlds. Все три изображения загрузились и отображались в одинаковом размере с `ScaleType.Crop`. Заголовок Orbital Station и кнопка Teleport читаются. [Кадр Studio Play на ПК](../output/orbital-world-banner/worlds-pc-play.jpg).
- [x] RBX-05 и WF-11. Roblox одобрил Image `130456046257826`. Rojo доставил обновлённые исходники в основной place. Пройдены 176 тестов Lune, 5 проверок Node, линтеры, сборка Rojo и типизация.

### Pet Workshop · модели в Studio Edit · 2026-12-02

Профиль prototype. Область проверки — модели мастерской в основной сцене. Автоматическая приёмка SecondBrain не сопоставила рабочую копию с путём в карточке Ball.

- [x] В Studio Edit показаны три тематические модели Pet Workshop. В каждой модели есть обе камеры, два демонстрационных питомца, одна вывеска и один промпт. У основания каждой мастерской подтверждена опора в девяти точках, включая углы. Мастерская Football City сохранила исходную позицию основания.
- [x] Orbital Station собрана штатным генератором в том же месте, где она появляется в Play. `VerifyWorldLayout` подтвердил 3 мира, 24 поля, 30 витрин мячей и 21 тренировочную дорожку. У прозрачных деталей Orbital Station указаны роли.
- [x] Rojo доставил изменение `OrbitalStation`. Пройдены StyLua, Selene, 176 тестов Lune, 5 проверок Node, сборка и типизация.
- [x] В PC Play сервер завершил инициализацию без ошибок, установил орбитальные яйца и сохранил по одной мастерской с включённым промптом в каждом мире. После Stop все три мастерские остались в Edit. Studio сохранила версию места 1252.
- [x] В тестовом окне Update Log на ПК подтверждены новый текст, подпись MMA_AMM19 в деталях и прокрутка до 248 px.
- [ ] Раскрытие и сворачивание пункта, показ аватара и закрытие крестиком в штатном Update Log не подтверждены. Повторные сеансы завершались в режиме Edit до окончания проверки.

## Скорлупа яиц при вылуплении · 2026-12-03

Профиль prototype. Область проверки — разлом скорлупы и переход к питомцу на ПК.

- [x] FX-01, FX-02. Studio Play проверил все 16 открываемых моделей и оформление Admin Egg вне Ocean Depths. Осколки стартуют после тряски, двигаются и исчезают. В каждом мире проверено тройное открытие с отдельной геометрией на каждом пьедестале. [Замеры](../.tools/hatch-orbital/play-geometry.json).
- [x] FX-04. В камере вылупления видны ледяные грани Comet, полосы и кольцо Saturn, голубые полосы двух половин Jelly. Подтверждены геометрия и оригинальная текстура частей Pearl. [Comet](../.tools/hatch-orbital/comet-hatch.jpg), [Saturn](../.tools/hatch-orbital/saturn-triple-hatch.jpg), [Jelly](../.tools/hatch-orbital/jelly-hatch.jpg).
- [x] RBX-05, WF-11. Полная проверка проекта прошла с 176 тестами Lune, 5 проверками Node и без ошибок типов. Studio получила исходники и пять орбитальных наборов. Быстрые пять нажатий E в штатном экране открыли тестового питомца, а замена и закрытие экрана убрали предыдущую скорлупу. При выключенных эффектах показалась награда без скорлупы.
- [x] При двух отказах из-за недогруженной геометрии третий разрез дал 10 частей Kelp за 1.24 с. Update Log открылся, текст поместился, аватар загрузился, пункт раскрылся и свернулся, список прокрутился на 300 px, крест закрыл окно. [Результаты](../.tools/hatch-orbital/play-controls.json).

## Плавность тройного вылупления · 2026-12-03

Профиль prototype. Область проверки — нажатия и разлёт скорлупы в Studio Play на ПК.

- [x] RBX-05, WF-11. Rojo доставил новый разлом, окна рендера и запись журнала. Пройдены 176 тестов Lune, 5 проверок Node, линтеры, сборка и типизация.
- [x] FX-01, FX-02, FX-04. В тройном Abyss видны тёмные пластины и бирюзовые прожилки, у Jelly сохранились две половины. Три окна Abyss остались по 440 × 440 во время разлёта. Видимые осколки исчезают к концу эффекта. Effects off открывает три результата без геометрии скорлупы. [Кадр](../.tools/hatch-performance/abyss-triple.jpg), [замеры](../.tools/hatch-performance/abyss-compare.json).
- [x] Два сравнения тройного Abyss в одном клиенте. P95 разлёта снизился с 182–216 до 99–100 мс, число движущихся деталей с 354 до 120. Отдельные длинные кадры оставались. В этом замере Studio выдавала примерно 15 FPS на фоне. [Замеры](../.tools/hatch-performance/abyss-compare.json).
- [x] Штатный экран принял пять быстрых нажатий и показал три результата Magma. Закрытие во время подготовки убрало окно и осколки. В Update Log новый текст поместился, аватар загрузился, пункт раскрылся и свернулся, список прокрутился на 300 px, окно закрылось. [Проверка управления](../.tools/hatch-performance/desktop-controls.json).

## Система ребитхов · дизайн · 2026-12-04

Профиль prototype. Автоматическая приёмка SecondBrain не сопоставила рабочую копию с путём в карточке Ball. Критерии ниже относятся к предложению, которое обсуждается.

- [x] Rojo обслуживает `RojoTest/default.project.json` на порту 34872. Запрос к `http://localhost:34872` вернул HTTP 200.
- [x] По `SkippingGame`, `Throw`, `CourseProgress`, `Economy` и `GameConfig` сверены текущий сброс Skill, расчёт дальности в трёх мирах, действующие пороги и бонусы дорожек. В Football City и Ocean Depths текущий сброс Skill оставляет дистанцию обычного удара прежней.
- [x] Сверено уточнение порога ребитха с текущим `Economy.MaxLevel = 80`. Для проекта принят рост порога по формуле `80 + 10 × R`, где R — число завершённых ребитхов. Получаются уровни 80, 90, 100, 110, 120. Множитель набора Skill остаётся `1 + R`. Целевой Skill для каждого порога предстоит откалибровать по времени, включая новые дорожки. Требование Skill для текущего ребитха должно быть фиксированным и одинаковым во всех мирах.
- [x] По `ProfileData`, `Training`, `Prompts` и `Worlds` сверены общий каталог и владение мячами, единые требования дорожек и текущая тройная награда в Ocean Depths. В предложении Ocean Depths получает отдельные покупки и доступ к дорожкам, бесплатную стартовую пару, более дорогие платные ступени и отдельную экипировку. Для сравнимых мячей стартовая гипотеза цен ×4 даёт ×4/3 от времени накопления при равной дальности и доходе ×3.
- [ ] В ПК Play открыть дорожку и купить мяч в Football City, затем впервые войти в Ocean Depths. Проверить выдачу стартовой пары, местные цены, закрытые улучшения, местную покупку и открытие следующей дорожки за Wins после упражнения на предыдущей. Вернуться в Football City, снова открыть океан, сделать ребитх и перезайти. Покупки, экипировка и открытые дорожки обоих миров должны сохраниться.
- [ ] Проверить доступность ребитха ровно на уровнях 80, 90 и 100, совпадение порогов в HUD и на сервере и отсутствие скачка порога при переходе между мирами или открытии местной дорожки.
- [ ] В ПК Play на новом и существующем профилях сравнить скорость и дальность обычного удара до ребитха, при Skill = 0 после сброса и после первой тренировки. Проверить все три мира, сохранённый доступ к мирам, тренировочные дорожки, Wins, экипировку, рекорды и загрузку после перезахода.
- [ ] В ПК Play измерить первый цикл с базовой и типичной экипировкой, повторный цикл на открывшейся дорожке и доход Skill за минуту тренировки, ручных ударов и Auto Kick. Проверить, что ручной удар продвигает к ребитху и раннее восстановление мяча заметно быстрее полного цикла.
- [ ] Проверить, что окно ребитха заранее показывает сброс, сохраняемый прогресс и новый множитель. Подтвердить разовую выдачу множителя, единый сброс для обычного и платного ребитха и сохранение награды за завершённый удар при запросе сброса во время полёта.

### Исправление порога уровня

- [x] Пороги 80, 90, 100, 110 и 120 сверены с серверным `Snapshot.build` в Studio Play. На одном Skill до порога сервер сообщает предыдущий уровень и закрытый ребитх, на точном пороге — готовность. Проверки выполнены на отдельных данных без выполнения ребитха в профиле игрока.
- [x] В штатном окне Rebirth на ПК с тремя завершёнными ребитхами показан `Level 110 / Level 110`. В том же компоненте с тестовым состоянием после четырёх ребитхов показаны `Level 1 / Level 120` и `Need Level 120`, оба текста помещаются.
- [x] В Update Log на ПК проверены открытие, раскрытие и сворачивание пункта, автор, аватар и прокрутка. Окончательные короткие тексты проверены в тех же размерах ярлыков.

## Аура Pearl Egg · 2026-12-04

Профиль prototype. Автоматическая приёмка SecondBrain не сопоставила рабочую копию с путём в карточке Ball. Проверки выполнены в Studio Play на ПК.

- [x] FX-01, FX-03, FX-04. Две цветные ленты обходят яйцо в разные стороны, золотые блики и пузырьки видны на светлом фоне. Рябь под яйцом оставляет открытыми раковину и подпись 3M Wins. Проверены прозрачные края пузырьков после переключения на аддитивное смешивание. [Кадр](../output/pearl-egg-aura/pearl-egg.png), [12-секундная запись](../output/pearl-egg-aura/pearl-egg.mp4).
- [x] Все три текстуры загрузились в клиенте. Эффекты выключились при удалении камеры и через Settings → Effects, затем восстановились. При выключенных эффектах левитация сохранилась. Удаление клиентского тега очистило крепление ауры, возврат тега восстановил эффект.
- [x] RBX-05. `node RojoTest/tools/check.mjs` прошла со 176 тестами Lune, пятью проверками Node и без ошибок типов. Studio получила исходники через Rojo.
- [x] Update Log открылся и закрылся, пункт Pearl Egg раскрылся и свернулся, текст поместился, аватар MMA_AMM19 загрузился, прокрутка сработала.

## Кубки и цены в трёх мирах · дизайн · 2026-12-04

Профиль prototype. Автоматическая приёмка SecondBrain не сопоставила рабочую копию с путём в карточке Ball. [Таблицы и расчёт](catalog-pricing-2026-11-27.md#предложение-для-трёх-миров--2026-12-04).

- [x] Сверены фактические множители и начисление Кубков по `Worlds`, `Throw` и `ZoneProgression`, а также цены и каталоги яиц и мячей.
- [x] Рассчитаны 15 цен яиц, 30 цен мячей и стоимость в ударах. Проверены рост цен внутри каталога, рост между соответствующими платными ступенями и стартовые цели 2–3 и 3–5 ударов.
- [ ] В ПК Play измерить доход и время до покупок на старте и в конце каждого мира с чистым профилем, после перехода с накоплениями, с Auto Kick, трейлом и после ребитха.
- [ ] Сверить ценники витрин и магазина с серверным списанием. Проверить сохранение местных открытий и преимущества мячей и новых питомцев. Проверить численные шансы и гарантированный вариант при ограничении покупки яйца.

## Переоценка каталога и цель 25/40 минут · дизайн · 2026-12-04

Профиль prototype. Автоматическая приёмка SecondBrain не сопоставила рабочую копию с путём в карточке Ball. [Таблицы и расчёт](catalog-pricing-2026-11-27.md#цены-и-темп-прохождения-трёх-миров--2026-12-04).

- [x] Сверены фактические пороги и ускорители в `CourseProgress`, `Training` и `Throw`. Текущая механика открытия мира зависит от зачтённой практики, а не от цен.
- [x] Пересчитаны пять платных яиц и девять платных мячей каждого мира. Проверено повышение всех 42 цен относительно предыдущего предложения. Рассчитаны поступления Кубков при 1, 2 и 3 ударах в минуту без бонусов.
- [ ] В ПК Play проверить открытие миров за 25 и 40 минут зачтённой практики для тренировки, ручных ударов и Auto Kick, с экипировкой, бустами или после ребитха. Проверить уже открытые миры и перенос процента трассы.
- [ ] В ПК Play измерить доход и покупки по длительности полного цикла с перемещениями, повторами и меню.

### Реализация темпа и локальных магазинов

- [x] Пороги в 1 500 и 2 400 секунд подтверждены в Lune и синхронизированном Studio. За секунду до порога доступ закрыт, на пороге — открыт. В Studio вычислена длительность контактов всех семи дорожек, сумма по каждому полному циклу равна его штатной длительности.
- [x] Lune подтвердил сохранение процента старых трасс, прежний доступ к завершённому миру, открытие местных дорожек после упражнения и оплату ровно один раз. В Studio при смене мира проверены местный стартовый мяч, запрет покупки без рекорда и восстановление купленного в Football City мяча после возвращения.
- [x] Studio Play подтвердил 30 ценников мячей и 12 промптов покупки дорожек. В компонентах предпросмотра яиц на ПК для всех трёх миров подтверждены цены первого и последнего яиц, доступность стартового яйца и видимый допуск в 15 км для последнего.
- [x] В окне Update Log на ПК подтверждены читаемость записи и авторства, загруженный аватар, раскрытие и сворачивание пункта, прокрутка и закрытие. Временный интерфейс удалён.
- [x] `node RojoTest/tools/check.mjs` прошла со 177 тестами Lune и пятью проверками Node. StyLua, Selene, сборка Rojo, проверка типов и ProfileStore прошли.
- [ ] Полный непрерывный проход с нуля через оба мира в реальном времени и накопление на предметы с разными стилями игры предстоит измерить. Проверки порогов подтверждают серверные секунды, а не среднюю длительность сессии.


## Референсы дорожек Ocean Depths · 2026-12-05

Профиль prototype. `mem.mjs accept` не сопоставил рабочую папку с путём в карточке Ball. Приёмка эскизов проведена по правилам дорожек из карточки и документации проекта.

- [x] Rojo вернул HTTP 200 на порту 34872. В Studio MCP прочитаны узлы Lobby/Paths всех трёх миров. Для визуального сравнения просмотрены актуальный кадр Football City из Studio и сохранённые снимки Ocean Depths и Orbital Station.
- [x] В трёх [эскизах](../Assets/OceanDepths/Concepts/2026-12-05-lobby-paths/README.md) видны развилка, шахматная сетка, контрастная обводка и стрелки к зоне удара. PNG просмотрены рядом с исходным кадром и сохранены с промптами.
- [ ] Стыки плит в реальной геометрии, контакт с опорой и читаемость с камеры игрока подлежат проверке в Studio после переноса выбранного эскиза.

### Реализация «Мозаики прилива»

- [x] Выбранный вариант применён в Edit к существующему лобби World2. Проверены [общий план](../output/ocean-lobby-paths/02-overview.png) и [стыки развилки крупно](../output/ocean-lobby-paths/03-mosaic.png). На мозаике, цветовом стыке и углах видны целые ряды studs.
- [x] В Edit сопоставлены 5 010 ячеек исходной сетки и нового покрытия. Совпали контур, высота и физическая опора. Повторное применение сохранило детали и свойства. Подтверждены 4 вставки канта и 56 деталей мятных шевронов.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune, включая Update Log, и пятью проверками Node. Сборка Rojo, форматирование, lint и типы прошли. Автор MMA_AMM19 подтверждён в Studio Play.
- [ ] Проверка с камеры игрока и открытие новой записи Update Log на ПК. Studio приняла запуск Play, после чего MCP потерял подключение до получения результата.

### Ракушка на развилке

- [x] [Кадр Studio Edit](../output/ocean-lobby-paths/04-seashell.png) подтверждает ракушку в центре развилки, целые studs и сохранение мятных стрелок.
- [x] Edit и сервер Play подтвердили 66 перламутровых и 30 бирюзовых ячеек ракушки. Все 5 010 ячеек дорожек сохранили покрытие, высоту и физическую опору. Повторное применение не добавило деталей.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune и пятью проверками Node.
- [ ] Проверка Update Log в интерфейсе игрока. В первой сессии клиент остановился на ожидании Spawn service. При повторном запуске Studio вернулась в Edit до проверки.

### «Жемчужный причал» по приложенному референсу

- [x] По данным сцены проверены две светлые плитки, синий кант, голубые вставки и стрелки. В центре развилки симметричная ракушка из серо-синего контура и прожилок. [План по фактическим деталям из Studio](../output/ocean-lobby-paths/05-pearl-quay-plan.png).
- [x] В Server Play подтверждены итоговая палитра и рисунок ракушки. Все 5 010 ячеек сохранили покрытие, высоту и физическую опору. Повторное применение не изменило детали.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune и пятью проверками Node.
- [ ] Проверка изображения с игровой камеры и раскрытой записи Update Log. Studio MCP возвращал пустой 3D-кадр в Edit и Play, затем потерял подключение.

## Открытие тренировочных дорожек Ocean Depths · 2026-12-05

Профиль prototype. Автоматическая приёмка SecondBrain не сопоставила рабочую папку с путём в карточке Ball. Проверки выполнены по документации проекта и критерию серверного доступа из Progression Levels and Unlocks.

- [x] Rojo ответил HTTP 200 на порту 34872. В Studio Edit подтверждена синхронизация настроек, серверных модулей и Update Log.
- [x] Серверный цикл в Play с изолированным состоянием подтвердил запуск тренировки на первой дорожке, блокировку за один ребитх до каждого порога и автоматический вход на пороге. Wins и ребитхи при открытии сохранились. В Ocean Depths промптов покупки нет, в Orbital Station их шесть.
- [x] На ПК в Play проверен 91 статус на семи загруженных дорожках Ocean Depths. Таблички показывают значок ребитха и числа 0, 20, 25, 30, 35, 40 и 45. Множители совпали с диапазоном 1x–64x.
- [x] В штатном окне Update Log на ПК подтверждены открытие, раскрытие и сворачивание записи, читаемость текста и автора, загруженный аватар, прокрутка и закрытие.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune и пятью проверками Node. StyLua, Selene, сборка Rojo, типы и целостность ProfileStore проверены.

## Эскизы тренировочной зоны Ocean Depths · 2026-12-05

Профиль prototype. Автоматическая приёмка SecondBrain не сопоставила рабочую папку с путём в карточке Ball. Для эскизов использованы документация проекта и существующий комплект тренировочных дорожек Ocean Depths из Blender.

- [x] Rojo вернул HTTP 200 на порту 34872. В Studio Edit сделаны кадры трёх тренировочных зон с одного относительного ракурса. Во всех мирах по семь полос. В открытой сцене World2 повторяет оформление World1, в World3 ворота одной формы.
- [x] В [трёх вариантах](../output/ocean-training-lane-references/) визуально проверены семь отдельных входов, семь открытых сеток, разметка и свободная игровая поверхность. Вариант A подчёркивает силуэты отдельных биомов, B связывает ворота общей архитектурой с аквариумом, C выделяет последние уровни тёмным рифом и крупной жемчужиной.
- [ ] После выбора варианта проверить его на фактической ширине полос и зазоров, с камеры игрока и с игровыми табличками. Посадка декора, физика и попадания по сетке требуют проверки на собранном участке.

### Вариант A · усиление прогрессии

- [x] [Эскиз](../output/ocean-training-lane-references/a-seven-biomes-v2-progression.png) продолжает выбранный вариант A. В кадре семь входов и семь открытых сеток, декор и свечение сосредоточены у ворот. Ступени различаются формой и эффектом от небольших пузырьков у кораллов до светящегося обвода жемчужной раковины.
- [ ] Темп движения, интенсивность эффектов в игре и читаемость с уровня игрока проверить на собранном участке. PNG показывает один кадр концепта.

### Реализация семи биомов

Профиль prototype. Автоматический `mem.mjs accept` не сопоставил рабочую папку с путём в карточке Ball. Приёмка опирается на размеры игрового участка, проектные правила и одобренный эскиз.

- [x] Rojo вернул HTTP 200 и доставил три модуля и журнал. Обычный запуск в Studio собрал семь дорожек версии 2. Повторный запуск сборщика сохранил семь тех же моделей.
- [x] В Studio Server положения, размеры и физические флаги полос совпали с исходными, семь сеток совпали с целями. Проверены 588 контактов из семи позиций на каждой дорожке. Пороги остались 0, 20, 25, 30, 35, 40 и 45.
- [x] Все семь покрытий кратны шагу HD Studs. Лучи по 28 угловым точкам подтвердили опору под декором. Высоты декора растут от 4,06 до 9,67 stud, семь подписей расположены выше геометрии.
- [x] В Studio Client загрузились семь моделей. Включение Effects активировало 13 эмиттеров и водяную ленту. Два замера подтвердили движение медуз и ленты. Отключение остановило эффекты.
- [x] В штатном Update Log на ПК подтверждены новый текст, раскрытие и сворачивание пункта, автор MMA_AMM19 с загруженным аватаром, прокрутка и закрытие. Версия 0.16.3 остаётся черновиком.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune, пятью проверками Node и без диагностик Luau.
- [ ] Визуальная приёмка с высоты игрока. Studio MCP вернул кадры с чёрным 3D-слоем в Play и Edit, включая контрольный кадр Football City. Временная копия для Edit и Play-сессия закрыты.

## Расстояние между мирами · 2026-12-07

Профиль prototype. `mem.mjs accept` не сопоставил текущую рабочую папку с путём в карточке Ball. Приёмка использует контракт карты проекта и проверки видимости и подгрузки точки прибытия из `Level of Detail and Model Streaming`.

- [x] Rojo вернул HTTP 200 и доставил настройки и журнал в Studio. Кадры в Play с высоты игрока по направлению соседних карт показали только окружение текущего мира. Зазоры между ближайшими краями карт составили 11 709 studs между Football City и Ocean Depths и 12 019 studs между Football City и Orbital Station.
- [x] Сверены положения, размеры, повороты, видимость и физические флаги 93 659 деталей в Edit. Повторный запуск переноса сохранил координаты. `VerifyWorldLayout.moveShop` подтвердил анимационные точки, подписи и точки покупки для 30 слотов в трёх мирах.
- [x] В Play на изолированном состоянии профиля проверены переходы через портал Football City ↔ Ocean Depths и прибытие после финиша Football City → Ocean Depths → Orbital Station. Под персонажем в каждом случае была площадка нового мира. Повторный запуск запустил игру с новыми координатами.
- [ ] Полный `VerifyWorldLayout.run` остановился на существующем отсутствии `TravelZone` у лобби-портала Orbital Station. Перенос сохранил авторскую сцену, а запуск по-прежнему создаёт эту зону только для первых двух миров.
- [x] В окне Update Log на ПК подтверждены новый выпуск, раскрытие и сворачивание пункта, область прокрутки, читаемость записи и аватар MMA_AMM19.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune, пятью проверками Node и без диагностик Luau.

## Аудит Football City, Ocean Depths и механик · 2026-12-08

Профиль prototype. Область — диагностика двух миров и игрового цикла. Для запуска `mem.mjs context` и `mem.mjs accept` путь карточки Ball подставлен в памяти процесса на текущую папку. Карточка и Vault остались в исходном виде. Сформирована рубрика из 62 пунктов. Ниже записаны применимые к аудиту проверки. [Отчёт и доказательства](audit-worlds-gameplay-2026-12-08.md).

- [x] Rojo для `RojoTest/default.project.json` ответил HTTP 200 на порту 34872. В Studio сравнили константы курса 25/40 минут с диском и запустили новую PC Play-сессию (WF-10, WF-11).
- [x] Кадры Play подтвердили читаемость основного направления Kick Zone и финальных ворот обоих миров. Осмотрены оба лобби и Jellyfish Canyon, замерены восемь полей в каждом мире (WORLD-04, WORLD-05 в пределах этих точек).
- [ ] Читаемость подхода к стенду Football City (WORLD-06). `VerifyMapReadability` нашёл четыре перекрывающиеся пары с ракурса `(42, 29, 220)` на каждом из 73 отсчётов. Пересечение видно на кадре Play.
- [ ] Полная визуальная чистота коридора Ocean Depths в полёте (WORLD-04). Проверены восемь зон и 231 контрольная точка. Все 39 замечаний `VerifyOceanLocations` относятся к неколлизионным частям в коридоре. Видимость мяча в движении остаётся открытой.
- [x] Изолированные вызовы серверного модуля подтвердили шесть сценариев удара, включая одинаковые нейтральные результаты Auto и ручного удара, стартовую дальность Ocean Depths и попадание в закрытые ворота. `VerifyTwoStageKick` прошёл 32 проверки, `VerifyMovingTraining` — 71, `VerifyRebirthProgression` — 3 168 (RBX-05).
- [x] Полный `node RojoTest/tools/check.mjs` прошёл со 178 тестами Lune, пятью проверками инструмента и нулём диагностик Luau (RBX-05).
- [ ] Штатное прохождение с нового профиля через покупки, ворота и повторный вход (WORLD-07). Карта океана проверялась из режима просмотра Studio. Темп первых покупок и поведение игроков требуют отдельного замера.

## Стенд мячей, рекорд и первые цели · 2026-12-08

Профиль prototype. Область — читаемость магазина и первые цели в Football City и Ocean Depths. Карточка SecondBrain прочитана с подстановкой актуального пути в памяти процесса. [Доказательства](../docs/verification.md#стенд-мячей-рекорд-и-первые-цели--2026-12-08).

- [x] С бокового подхода в Football City видна общая вывеска. Вблизи показана одна карточка, контур совпадает с выбранным слотом, строка `HIT` убрана из её области. При выходе возвращаются вывеска и строка `HIT`. Server Play подтвердил вывеску, десять карточек и десять штатных точек покупки в каждом из трёх лобби (WORLD-04, WORLD-06).
- [x] `VerifyMapReadability` прошёл четыре подхода, 73 положения анимации, десять привязок карточек, семь тренировочных подписей и восемь ориентиров. Изменения находятся в исходниках Rojo (WF-10, WF-11).
- [x] В PC Play подтверждены 44 недостающих Wins до Classic Ball, местный рекорд 131 м при глобальном 17,9 км, цель первого удара Ocean Depths, переход к Kelp Egg за 350 Wins и исчезновение подсказки после открытия питомца из его пула (UI в пределах проверенных подсказок).
- [x] В штатном Update Log v0.16.5 проверены открытие, раскрытие и сворачивание пункта, прокрутка, закрытие, текст и два загруженных аватара MMA_AMM19 (BALLUI-06).
- [x] `node RojoTest/tools/check.mjs` прошла со 179 Lune-тестами, пятью проверками инструмента и нулём диагностик Luau (RBX-05).
- [x] После подключения Rojo в свежей PC Play-сессии проверены каталог и подсказка `50 more Wins for Forest Egg` (WF-11).

## Производительность входа, Ocean Depths и ударов · 2026-12-08

Профиль prototype. Область включает PC-вход, загрузку зон Ocean Depths, полёт мяча и обновление HUD. `mem.mjs context` и `mem.mjs accept` читались с актуальным путём рабочей копии. [Замеры](../docs/verification.md#производительность-входа-ocean-depths-и-ударов--2026-12-08).

- [x] Обязательный Rojo ответил HTTP 200. Новые исходники подтверждены в Edit, старт и поведение проверены в свежем Play (WF-10, WF-11).
- [x] Интро закрылось после подтверждения спавна. Список предзагрузки сократился с 331 до 15 запросов без обхода дерева карты (RBX-05).
- [x] В Ocean Depths за 75 кадров покоя зарегистрировано 0 повторных обходов. Тестовая часть обновила только индекс `Zone02` примерно за 3 мс. Симуляция 75 групп рыб прошла, исходная геометрия карты использована в Play (WORLD-04, RBX-05).
- [x] Тестовый полёт на 11,4 км пересёк пять границ. Камера вернулась к игроку, временная точка подгрузки удалена. Клиент пропустил чужой удар из другого мира и показал чужой удар в текущем. На пороге 60 секунд появился значок подарка (RBX-05).
- [x] Локальный гейт прошёл, 179 тестов Lune, пять проверок инструмента и ноль диагностик Luau. Запись v0.16.5 читается, раскрывается, сворачивается, прокручивается и закрывается в PC Play (RBX-05, BALLUI-06).
- [ ] Аватар Update Log в этом прогоне. Roblox вернул `AssetFetchStatus.Failure`; имя автора видно (BALLUI-06).
- [ ] Производительность на мобильном устройстве и при полном сервере. Текущий замер относится к PC Studio с одним клиентом.

## Разбор открытия яиц и суперудара · 2026-12-08

Область проверки — текущие постановки Solar Crown и редкого удара в Football City. Рекомендации основаны на исходниках Rojo и изолированных прогонах в ПК Studio. Скрипт `mem.mjs accept` опирается на прежний путь из карточки Ball. Профильные критерии SecondBrain сверены вручную.

- [x] Rojo ответил HTTP 200. Studio MCP подтвердил клиентские модули в place `106456161057435`. По завершении Studio вернулась в Edit.
- [x] В превью Solar Crown после пяти синтетических нажатий кнопка Continue появилась между 7,23 и 7,27 с для Common, между 9,24 и 9,29 с для Legendary. От первого нажатия это около 6,75 и 8,76 с соответственно.
- [x] На кадрах Solar Crown видны постановочный счётчик `1 in 9` с подписью `Cinematic counter`, трещины на скорлупе и итоговая тройка с именами, редкостью и множителями Skill.
- [x] Изолированный редкий удар на 300 м подтвердил вылет на 7,20 с, манга-вставку, семь контактов, одну выдачу, 16,98 с общей длительности и возврат камеры в `Custom`. Для оценки композиции также просмотрены кадры [записи из Studio](references/ball-super-kick-1-in-100.mp4).

## Быстрое раскрытие и новый замах суперудара · 2026-12-08

Профиль prototype. Контекст и чек-лист SecondBrain получены из локальной копии стандарта с путём этой рабочей папки. Для ПК Play использованы модули из отдельной сборки Rojo и текущая карта BALL.

- [x] Быстрый Solar Crown показал три результата через 1,15 с. В финальном кадре нет UI пяти нажатий и трещин поверх питомцев. С выключенными эффектами результат доступен сразу.
- [x] Смешанная тройка Solar Crown после пяти нажатий показала Honey Bee и Dawn Chick одновременно. Solar Seraph раскрылся отдельно в центре. Проверена подпись `NEW` на редком результате и отсутствие постановочного счётчика шансов. [Запись открытия](../output/ball-cinematics-2026-12-08/ball-egg-hatching.mp4).
- [x] Изолированный серверный суперудар на 7 785 м подтвердил замах 3,65 с, семь контактов и одну выдачу. В кадре видны крупный план лица, мяч после контакта, дальний луч и дистанция. Сервер снял блокировку стойки, камера вернулась в `Custom`. [Запись суперудара](../output/ball-cinematics-2026-12-08/ball-super-kick.mp4).
- [x] Обе записи ПК Play полностью декодированы FFmpeg. Контейнер MP4, 1216×704, 30 кадров/с и стереозвук AAC. На роликах проверены кадры раскрытия, вылета и дальнего плана.
- [x] `node RojoTest/tools/check.mjs` прошёл. Подтверждены 178 тестов Lune, пять проверок инструмента, сборка Rojo и ноль диагностик Luau. В окне Update Log v0.16.5 проверены новый текст, ник MMA_AMM19 и прокрутка списка.
- [ ] Штатное подключение Rojo к открытой сцене. HTTP-сервер отвечает, плагин в Studio показывает `Connect`. Обычный путь покупки и получения эффекта через актуальные скрипты place ещё требует проверки после подключения.
- [ ] Проверка графики Jelly остановилась на проверке формы осколков в изолированном Play. В окне журнала аватар автора не загрузился, раскрытие и закрытие через ввод не подтверждены.

## Детализированные дорожки Ocean Depths · 2026-12-09

Профиль prototype. Область включает семь моделей World2, атмосферные эффекты и сохранение тренировочных целей. Контекст и профиль SecondBrain прочитаны с подстановкой пути этой рабочей копии.

- [x] Силуэты, палитры и отделка сверены с одобренными листами. В Play видны все семь тем, входы и сетки. На ракурсе игрока читаются обшивка, фриз и борта. [Общий кадр](../output/ocean-training-lane-references/studio/polished-overview.png) и [вид с уровня игрока](../output/ocean-training-lane-references/studio/polished-player-height.png) (BALLART-02).
- [x] В ПК Play семь дорожек получили 20 мешей. Размеры и положения видимых сеток совпали с целями. Меши не участвуют в коллизиях, касаниях или лучевых запросах. Все 945 контрольных траекторий дали контакт с сеткой, 25 лучей перед каждым проёмом прошли без пересечений, все 28 проверенных углов опор имеют видимое основание.
- [x] У семи дорожек различаются источники и движение эффектов. Пять текстур загрузились. На светлом фоне видны цветные минеральные шлейфы и тонкие бирюзовые дуги. При выключенных Effects и на расстоянии свыше 105 studs активных слоёв 0, при возвращении 31. Оценка числа одновременно живых частиц в замере — 53. [Запись 14,7 с](../output/ocean-training-lane-references/studio/polished-effects.mp4) и [крупный план](../output/ocean-training-lane-references/studio/polished-deep.png) (FX-01, FX-03, FX-04).
- [x] В ПК Play проверены открытие и закрытие Update Log, раскрытие и сворачивание пункта v0.16.6, прокрутка, текст и загрузка аватара MMA_AMM19. Тест использовал временное смещение верхней панели для окна этого размера. При косом ракурсе вдоль ряда дальние игровые подписи накладываются друг на друга.
- [x] `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune, пятью проверками инструмента, сборкой Rojo и нулём диагностик Luau. Актуальные модули подтверждены в Edit через Rojo, затем проверены в свежем Play (RBX-05, WF-11).

## Борта, свет и ауры Ocean Depths · 2026-12-09

Профиль prototype. Область включает отделку бортов семи тренировочных дорожек, движение света вдоль них и ауры над воротами. Контекст SecondBrain прочитан для 3D, мира, VFX и кода.

- [x] На рендерах Blender видны фигурные стойки, многослойный профиль и наружный рельеф. Проверено 21 поддерево геометрии бортов. Цоколи опираются на существующее основание, отдельно стоящие накладки и фигуры находятся вне игровой полосы. [Входы и боковины](../output/ocean-training-lane-references/rail-preview/entry-and-outer-relief.png) и [старшие дорожки](../output/ocean-training-lane-references/rail-preview/deep-railwork.png) (BALLART-02, WORLD-01, WORLD-02).
- [x] Изолированная проверка модуля подтвердила семь профилей и 54 слоя, движение обоих огней в пределах каждой дорожки, очистку частиц, отключение динамического света и удаление созданных точек. В полноэкранном Play вид и яркость зависят от движка (FX-01, FX-03, FX-04).
- [x] `node RojoTest/tools/check.mjs` прошла. 178 тестов Lune, пять проверок инструмента, сборка Rojo и ноль диагностик Luau (RBX-05).
- [ ] Проверка итоговой сборки в ПК Studio Play после подключения плагина Rojo, включая внешний вид аур, вид с высоты игрока и журнал v0.16.6.

## Детали у входов и ворот Ocean Depths · 2026-12-09

Профиль prototype. Область включает семь тренировочных дорожек World2, детали на площадках у входа и ворот, их свечение и текущую запись Update Log. Чек-лист SecondBrain создан после подстановки пути этой рабочей копии во временной копии карточки.

- [x] Семь тем проверены в ПК Play по двум ракурсам с совпадающими положениями камеры и полем зрения. Общий кадр показывает вход и всю полосу. Низкий кадр показывает сетку, опоры и новые детали. Фазы частиц и качество теней различаются между запусками Play. [28 кадров Studio](../output/ocean-training-lane-references/comparison-2026-12-09/28-studio-frames.zip)
- [x] Все 28 оснований лежат на видимом покрытии. В серверном Play проверены 112 углов. Все 236 декоративных деталей закреплены и не участвуют в коллизиях, касаниях и лучевых запросах. Размеры, положение, видимость и физические свойства 21 игровой части совпали до и после (WORLD-01, WORLD-02).
- [x] В клиентском Play светились 28 сердцевин и двигались все четыре новые дуги. Все новые источники погасли при включении ReducedMotion и за пределами дальности, затем включились при возврате. Сетки ворот читаются на семи низких кадрах (FX-01, FX-03).
- [x] Rojo вернул HTTP 200 и доставил новые исходники. `node RojoTest/tools/check.mjs` прошла со 178 тестами Lune, пятью проверками инструмента, сборкой Rojo и нулём диагностик Luau. [Лог](../RojoTest/.tools/ocean-ornaments-check.log)
- [ ] Update Log v0.16.6 открылся в ПК Play после временного смещения панели в видимую часть окна. Подтверждены новый текст, имя MMA_AMM19 и область прокрутки. Place закрылся во время проверки. Раскрытие, сворачивание, аватар и закрытие окна остались непроверенными.

## Вращение мяча при ударе · 2026-12-09

Профиль prototype. Область включает вращение в полёте, остановку перед касанием, возврат к персонажу и запись в Update Log.

- [x] Rojo доставил `ShotSpin`, `FlightVisuals` и запись журнала в place. Полная проверка проекта прошла со 181 тестом Lune, пятью проверками инструмента, сборкой Rojo и нулём диагностик Luau. [Лог](../RojoTest/.tools/shot-spin-check.log)
- [x] Тесты профиля подтвердили стартовые 4.35 оборота в секунду, снижение скорости при каждом отскоке, непрерывный угол у контактов, остановку при обычном полёте и перед зависанием у портала. Отдельно проверены неодинаковые интервалы контактов суперудара.
- [x] Штатный ручной удар в ПК Play прошёл через POWER, ACCURACY и семь контактов. Из 113 кадров полёта в пяти угол был постоянным до приземления. При возврате угол держался до ловли, камера вернулась к персонажу, временный мяч удалился. Удар начислил обычную награду профилю Studio.
- [x] Угол рассчитывается в существующем обновлении полёта, а расписание торможения строится один раз на удар. Замер вычисления угла и CFrame в Studio дал медиану 0.23 мкс на вызов по семи сериям по 5000 вызовов. Это замер расчёта поворота мяча.
- [x] В Update Log проверены открытие, раскрытие и сворачивание записи, прокрутка, автор MMA_AMM19 с аватаром и закрытие окна. Сокращённая строка помещается в доступную ширину и синхронизирована через Rojo.

Первый запуск Play столкнулся с тайм-аутом загрузки карты. Полная проверка удара выполнена на следующем успешном запуске.

## Референс входа в Ocean Depths · 2026-12-09

Профиль prototype. Область проверки — статичный кадр и описание движения. Чек-лист SecondBrain получен из локальной копии стандарта для текущего пути BALL.

- [x] Rojo вернул HTTP 200 и имя проекта Ball. Читающая проверка в Studio Play подтвердила расположение текущего `WorldPortal` в Football City и наличие четырёх исходных слоёв эффекта.
- [x] [На кадре](../Assets/OceanDepths/Concepts/2026-12-09-lobby-portal/ocean-depths-lobby-portal.png) портал стоит на исходном месте. Читаются тёмный водяной проём, бело-бирюзовый край, два завитка, пузырьки и название Ocean Depths. Вход выделяется с подхода (FX-01, FX-03 и WORLD-06 для этого кадра).
- [x] [Описание цикла](../Assets/OceanDepths/Concepts/2026-12-09-lobby-portal/README.md) сопоставлено с вращением, сжатием спирали и восходящим слоем в `LobbyClubDecor.luau`. PNG успешно открыт, 1312 × 1199.
- [ ] Цикл водяного эффекта с игровой камеры и переход в Ocean Depths после переноса в игру требуют проверки в Play (FX-04 и маршрут).

## Установка порталов лобби · 2026-12-10

Профиль prototype. Область проверки — входы в Ocean Depths и Orbital Station, маршруты между лобби и запись журнала.

- [x] Rojo доставил исходники в открытый place. В Edit оригинальная модель из World1 перенесена в World2, а водная копия сохранила CFrame, Size и коллизии всех 13 исходных частей. Люк батискафа перенесён в ServerStorage. Повторный запуск миграции сохранил обе модели без дубликатов.
- [x] Опоры каждого из трёх лобби-порталов попадают в поверхность на девяти точках, включая углы и середины кромок. Посадка на 0,05 stud проверена лучами и [видом сбоку](../output/lobby-portals-play/ocean-depths-side.jpg) (WORLD-01). Корневые зоны трёх миров сохранены.
- [x] В ПК Play видны сине-бирюзовый проём, светлая кромка, две водяные ленты и пузырьки. Проверены фазы поворота, исходная скорость обода 400°/с и спирали 250°/с, сжатие 14 → 5 и шесть восходящих частиц в секунду. Фиолетовый портал сохранил исходные эффекты. [Ocean Depths](../output/lobby-portals-play/ocean-depths.jpg) · [Orbital Station](../output/lobby-portals-play/orbital-station.jpg) (FX-03, FX-04, WORLD-06).
- [x] Штатные кнопки Worlds провели игрока из Football City в Ocean Depths, затем в Orbital Station и обратно в Football City. В финальном прогоне дополнительно пройдены Football City → Ocean Depths → Football City. Изолированная проверка отклонила закрытый второй мир и прямой переход World1 → World3. Тестовые состояния не использовали профиль (WORLD-07).
- [x] Выпуск v0.16.7 проверен в ПК Play. Подтверждены открытие, читаемая строка и версия, раскрытие и сворачивание, имя и источник аватара MMA_AMM19, прокрутка и закрытие. Полная статическая проверка прошла с 181 тестом Lune, пятью проверками инструмента, сборкой Rojo и нулём диагностик Luau (RBX-05, BALLUI-06).
- [x] В Team Create сохранена рабочая версия 1334. Studio оставлена в Edit у входа в Ocean Depths.
- [ ] Полный `VerifyWorldLayout.run()` остановился на прежней детали `World2.TrainingArea.Lanes.TrainingLane2.BiomeReferenceVisuals.PalmFrond2`, которую скрывает `OceanTrainingLanes`. Деталь не имеет `PartRole`. Результат общего аудита не засчитан.

## Эффекты на финишных воротах и плавность удара · 2026-12-10

Профиль prototype. Область проверки — City Stadium, Pearl Grotto, ручной удар и переход между мирами.

- [x] [Водные ворота](../output/goal-portal-references/ocean-depths.jpg) повторяют глубину, светлый контур и две бегущие ленты лобби-портала. [Фиолетовые ворота](../output/goal-portal-references/orbital-station.jpg) повторяют тёмное ядро, светлый обод и вкручивающиеся слои исходного портала. Оба кадра сняты в ПК Play. Плоскости сохраняют CFrame и размеры 53,95 × 17,6 и 48,6 × 15,6 studs. Проверены 1224 точки водяных лент за полный цикл, минимальный отступ от проёма 2,12 stud (FX-03, FX-04, WORLD-06).
- [x] Замер одинакового водного проёма в Studio. Потомков стало 33 вместо 566, p95 обновления за 240 шагов снизилось с 501 до 35 мкс. Подготовка линий скорости на p95 снизилась с 1088 до 28 мкс за восемь вызовов. Семь повторов использовали тот же экземпляр.
- [x] Обычный удар прошёл две стадии и вернул камеру. В раннем прогоне около контакта p95 составил 18,3 мс, максимум 21,1 мс. В финальном прогоне после переноса подгрузки за замах штатные удары на 17 897 и 17 978 м прошли через оба портала. Сервер подтвердил прибытие в миры 2 и 3, камера вернулась в `Custom` (WORLD-07).
- [x] Записи v0.16.7 проверены в ПК Play. Подтверждены открытие, ширина двух финальных строк, раскрытие и сворачивание, аватар и имя MMA_AMM19, прокрутка и закрытие. Полная проверка проекта прошла с 181 тестом Lune, пятью проверками инструмента, сборкой Rojo и нулём диагностик. Place сохранён в Team Create как версия 1340 (RBX-05, BALLUI-06).
- [ ] Полное отсутствие просадок кадров не подтверждено. В повторной сессии Studio медиана кадра в покое была около 66,6 мс в обоих мирах назначения. В длинных ударах в этой же сессии оставались более долгие кадры. Компонентный замер выше относится к эффектам, а не всему рендеру игры.

## Усиление вихрей финишных ворот · 2026-12-10

Профиль prototype. Область проверки — обод, частицы и движение к центру на обеих финишных плоскостях.

- [x] Сохранены текстуры обода, спирали и восходящих частиц маленьких порталов. В ПК Play видны более яркие обод и вода, пузырьки у основания и фиолетовые искры. [City Stadium](../output/goal-portal-references/ocean-depths-inward.jpg) · [Pearl Grotto](../output/goal-portal-references/orbital-station-inward.jpg) (FX-03, FX-04).
- [x] В 240 фазах на каждом проёме проверены сходящиеся блики, усиление при заряде и отсутствие выхода штрихов за проём. Нормализованное расстояние проверенного блика до центра уменьшается с 0,367 до 0,075 у воды и с 0,424 до 0,093 у космоса. Существующие CFrame и размеры сохранены. Повторное применение оставляет один комплект из 70 или 62 потомков. Компонентный p95 составил 81 и 38 мкс (FX-04, WORLD-06).
- [x] Два ручных удара на 17 897 и 17 978 м показали усиление перед втягиванием, пиковый заряд 0,996, подтверждение прибытия в миры 2 и 3 и возврат камеры в `Custom` (WORLD-07).
- [x] Прошли 181 тест Lune, пять проверок инструмента, сборка Rojo и проверка типов. В журнале v0.16.7 проверены читаемость записи, раскрытие и сворачивание, имя и аватар MMA_AMM19, прокрутка и закрытие. Team Create сохранила версию 1343 (RBX-05, BALLUI-06).

## Премиальные яйца и тренировочные дорожки · 2026-12-10

Профиль prototype. Область проверки — статичные концепты. `mem.mjs accept` выдал 73 пункта для всей игры после подстановки актуального пути BALL во временную копию карточки. Ниже проверки для этой задачи.

- [x] Rojo отвечает HTTP 200 на `localhost:34872`, API опознаёт проект Ball. Рабочий сервер использован повторно (WF-10).
- [x] Два листа показывают целый держатель и три различимые фазы раскрытия с узнаваемыми деталями исходных яиц. [Moonwake Pearl](../output/premium-offer-references/01-moonwake-pearl.png) · [Gilded Sun Vault](../output/premium-offer-references/02-sun-vault.png).
- [x] Для каждого из трёх миров из `Worlds.luau` есть два отдельных тематических поля. На всех шести кадрах видны вход, обе границы поля, мяч и сетка. У каждого поля характерный мотив вдоль бортов и финальный акцент за воротами. Верхние детали Gravity Rift, Lantern Catacombs и Garden of Giants местами касаются края кадра. [Все шесть дорожек](../output/premium-offer-references/README.md#тренировочные-дорожки).
- [x] Для каждого товара описано, что видно в демо, при раскрытии яйца или при голе. Предлагаемое содержимое яйца и право доступа к дорожке описаны в [каталоге концептов](../output/premium-offer-references/README.md).
- [ ] Габариты в сцене, пятна опор, движение, эффекты, читаемость с камеры игрока и звук проверяются после сборки в Studio.
- [ ] Выдача, цены и спрос проверяются после согласования состава и подключения товаров.

## Garden of Giants · предпросмотр · 2026-12-10

Профиль prototype. Область проверки — локальный Blender-прототип и эскиз из игровой камеры. `mem.mjs accept` вернул 73 общих пункта. Материалы предпросмотра сохранены вне исходников BALL.

- [x] Rojo Ball отвечает HTTP 200 на `localhost:34872` (WF-10).
- [x] Локальные рендеры спереди, сзади и у входа показывают непрерывное поле, две клумбы с видимой опорой и сетку перед аркой-подсолнухом. Орбита камеры экспортирована в MP4, 48 кадров за 4 секунды.
- [x] Blender повторно открыл `.blend` и импортировал GLB и FBX. Границы, 863 меша и 79 688 треугольников совпали во всех трёх форматах. В локальной модели упакованы исходная normal-карта HD Studs и цветовые карты покрытия.
- [x] Макет с камеры игрока показывает дорожку на фоне лобби Orbital Station. Он создан по снимку существующего лобби и утверждённому референсу.
- [ ] Посадка на палубу, игровой масштаб, коллизии и анимация дорожки в Play подлежат проверке после установки. Превью выполнено без установки модели в place.

## Загрузка карты и удары · 2026-12-10

Профиль prototype. `mem.mjs accept` вернул 73 общих пункта с локальной копией карточки, в которой указан текущий путь BALL. Ниже проверки для этой задачи. [Замеры Studio](../docs/verification.md#удар-и-загрузка-карты--2026-12-10)

- [x] Rojo отвечает на порту 34872. Новые исходники загружены в Studio, в Edit в каждом из трёх миров сохранено прежнее число объектов (WF-10, WF-11).
- [x] Два ПК Play запустили игровые сервисы за 4,0–4,6 с. Проверены поле и коллизионный пол при входе, `SpawnReady`, закрытие интро и фоновая подготовка всех 47 шаблонов питомцев (RBX-05).
- [x] В трёх мирах выполнены штатные ручные удары, подтверждены семь отскоков и результат. В 177 выборках поле под мячом было загружено. Подтверждены оба финишных перехода, возврат из Orbital Station через портал лобби и освобождение центра стриминга после полёта (WORLD-07).
- [x] Проверены форматирование, Selene, 181 тест Lune, пять проверок инструмента, сборка Rojo, типы Luau и интерфейс Update Log на ПК (RBX-05, BALLUI-06).
- [ ] Замеры под нагрузкой нескольких игроков, на медленном соединении и на мобильном клиенте.

После отклонения первого концепта показаны два новых эскиза на фоне Orbital Station. На обоих кадрах с уровня игрока видны мяч, центральная часть поля и сетка. В Sunflower Canopy растения собраны в отдельные клумбы с крупным живым подсолнухом у ворот. В Seed Vault показаны три стадии раскрытия капсул вдоль бортов. Оба PNG открыты и проверены. Выбор концепта и проверки в Play остаются открытыми.

## Paper Dragon · эскиз · 2026-12-10

- [x] По новой задаче Garden of Giants заменён в каталоге концептов на [Paper Dragon](../output/premium-offer-references/08-orbital-station-paper-dragon.png). На эскизе видны три фазы складывания бумаги вдоль поля, читаемая сетка и отдельная книга с драконом за воротами.
- [ ] Габариты относительно соседней дорожки, ход шарниров и читаемость птиц в движении подлежат проверке в игровом прототипе.

## Paper Dragon · видеореференс · 2026-12-10

Профиль prototype. Область проверки — локальная постановка в Blender. Rojo Ball ответил HTTP 200. Рубрика `mem.mjs accept` вернула 73 общих пункта.

- [x] В экспортированном видео проверены контакт ноги с мячом, полёт, попадание в сетку, раскрытые крылья и возврат в исходное состояние. Контакт приходится на 2,46 с, пересечение линии ворот на 3,63 с, полное раскрытие на 5,13 с.
- [x] Таймлайн Blender и финальный экспорт используют 60 кадров/с. MP4 повторно декодирован. В нём 600 кадров, 10 секунд видео H.264 и дорожка AAC со звуками шагов, удара, бумаги и раскрытия (ANIM-01).
- [x] На кадрах после контакта видна волна журавликов вдоль игровых границ. После гола за сеткой раскрываются книга и крылья. Порядок событий подтверждён рендером и замерами ключей камеры, мяча и шарниров.
- [ ] Габариты, игровые триггеры и поведение в Play относятся к будущей установке. Ролик собран локально без импорта в Studio.

## Candy Conveyor · фото-референс · 2026-12-10

- [x] [Фото-референс](../output/premium-offer-references/09-ocean-depths-candy-conveyor.png) показывает цельную дорожку в Ocean Depths, в том же ракурсе и масштабе персонажа, что предыдущие концепты. Видны ворота, разметка, оба конвейера и светящиеся трубы вдоль поля. Проверен PNG 1536 × 1024.

## Candy Conveyor · видеореференс · 2026-12-10

Профиль prototype. Область проверки — локальный Blender-предпросмотр по принятому фото-референсу и ритму BALL. Rojo Ball ответил HTTP 200. Рубрика `mem.mjs accept` вернула 73 общих пункта.

- [x] В начале, в середине и в конце готового ролика видны обе ленты, движущиеся конфеты и светящийся сироп. На восьми проверенных фазах на лентах одновременно видны от 15 до 16 конфет. Сироп в обеих трубах излучает свет на протяжении всего ролика.
- [x] В предпросмотре пять ударов с интервалом 1,2 с и полётом по 0,65 с с четырьмя контактами, по таймингу `GameConfig` и `TrainingMotion`. На декодированных кадрах видны вход, обе ленты и белая сетка перед дозатором.
- [x] Blender повторно прочитал MP4. В нём 384 кадра H.264 за 6,4 с, 60 FPS и звуковая дорожка AAC (ANIM-01).
- [ ] Посадка относительно существующих дорожек, эффекты и механика в Play относятся к будущей установке. Ролик собран локально без импорта в Studio.

## Премиальные дорожки и яйца · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Ниже проверки для этой задачи.

- [x] Rojo Ball отвечает HTTP 200 на `localhost:34872`. В ПК Play на седьмых дорожках загружены Glitch Arcade, Candy Conveyor и Gravity Rift. У всех трёх дорожек сохранилась игровая цель. Под четырьмя углами каждой опоры есть непрерывная площадка. Два яйца загружены в своих лобби.
- [x] По замерам клиента Candy Conveyor между ударами перемещает конфеты и сохраняет Neon у сиропа. На Glitch Arcade стрелки движутся по бортам и на табло. В Orbital Station плавают расколотые камни, а у чёрной дыры вращаются светящиеся дуги.
- [x] В Football City створка Gilded Sun Vault за цикл отходит примерно на один студ, а яркость солнца меняется от 0,42 до 1,92. Moonwake Pearl поворачивается и парит над перламутровой раковиной. Обычное Pearl Egg остаётся на соседнем стенде.
- [x] ПК Play показал товары Football City в Shop и открыл Update Log v0.17.0. Проверены имя и аватар MMA_AMM19, раскрытие и сворачивание пункта, прокрутка и закрытие. Сервер не активирует Glitch Arcade для игрока без пропуска.
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 184 теста Lune, форматирование, Selene, сборку Rojo и типы Luau. Тесты подтверждают отдельное право для каждого мира, +25% к лучшей обычной дорожке, сохранение ×64 в обычной прогрессии и резервирование одного гарантированного питомца.
- [ ] Проверка реального платежа и восстановления нового Game Pass требует созданных записей в Roblox и подключённых ID. Пять товаров отображаются как Off Sale.

## Gilded Sun Vault и Glitch Arcade · доработка · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Ниже проверки для этой задачи.

- [x] ПК Play показал закрытую и открытую фазу яйца. По замерам клиента цикл длится 6,4 с, створка отходит на 1,29 stud, у раскрытия есть выдержка, а яркость источника плавно меняется от 0,48 до 1,81. На кадре раскрытия видны оранжевая поверхность солнца, дуги короны, янтарное кольцо и гравировка.
- [x] У входа Glitch Arcade читаются два эквалайзера и две пары стрелок. Клиент подтвердил изменение высоты полос, движение стрелок и подъём пикселей при неактивной тренировке. Игровая цель `GF_Goal_Net.001` по-прежнему принимает штатную траекторию. Подсветка использует существующее обновление до 30 Гц вблизи камеры.
- [x] Blender собрал референс Sunforge Phoenix. Модель и световые перья вместе содержат 1 052 треугольника. В Play модель загрузилась как два MeshPart, показалась в карточке яйца и уместилась рядом с надписями `Sunforge Phoenix ×30` и `Off Sale`.
- [x] Изолированная проверка чека в Studio выдала один Sunforge Phoenix ×30 и не повторила выдачу при повторе чека. Lune проверил сохранение резерва при заполненном инвентаре. Реальный Shop остался Off Sale.
- [x] Update Log открылся на ПК, показал MMA_AMM19 с аватаром и новую запись о Phoenix. Проверены читаемость, раскрытие и сворачивание пункта, прокрутка и закрытие. `node RojoTest/tools/check.mjs` прошёл, включая 184 теста Lune, форматирование, Selene, сборку Rojo и типы Luau.

## Glitch Arcade и Gilded Sun Vault · автомат и смыкание · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Ниже проверки для этой задачи.

- [x] В ПК Play видны каскадный корпус, утопленный экран, монетоприёмники, вентиляционные рёбра и сетка. Сервер подтвердил создание штатной траектории удара в существующие ворота. Опора автомата целиком находится над площадкой дорожки.
- [x] Проверены все направления стрелок. Клиент подтвердил ход вперёд по бортам, подъём по обеим стойкам и встречное движение двух рядов к центру. В кадре над полем и по краям видны поднимающиеся пиксели, они работают между ударами. Четырнадцать стрелок автомата используют копии одного меша.
- [x] ПК Play показал горячую фактуру солнца, короткие языки пламени и светящуюся гравировку створок. Клиент измерил три обратных движения при смыкании за цикл 7,8 с и полный разлёт одной створки на 1,41 stud. Яркость растёт во время сопротивления. В Play загружены все четыре пары золотых створок и inlay-мешей.
- [x] Проверены открытие и закрытие Update Log, читаемость, аватар автора, раскрытие, сворачивание и прокрутка. `node RojoTest/tools/check.mjs` прошёл, включая 184 теста Lune, сборку Rojo, Selene и типы Luau.

## Candy Conveyor · подача конфет · 2026-12-10

Профиль prototype. Область проверки — подача конфет на двух лентах и связанная запись в Update Log. Второе подключение SecondBrain использовало локальную карточку с актуальным путём и вернуло 73 общих пункта.

- [x] Rojo ответил HTTP 200. В Edit через Studio MCP подтверждены новые исходники сервера, клиента и Update Log (WF-10, WF-11).
- [x] На сервере в Play все 16 конфет скрыты до анимации, стоят у дозатора и используют собственную опорную деталь. Их движение не участвует в физике.
- [x] В 984 выборках ПК-клиента видны плавное появление, подъём до 0,35 студов, движение по обеим лентам и исчезновение в конце. За 23 зарегистрированных старта цикла не было конфет за пределами ленты или скачков, видимых при повторе. Кадр Play показывает чистые проходы рядом с полем.
- [x] Update Log v0.17.0 на ПК открывается и закрывается. Пункт раскрывается и сворачивается, текст и подпись MMA_AMM19 помещаются, аватар загрузился, прокрутка работает (BALLUI-06).
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 184 Lune-теста, 5 проверок инструмента, StyLua, Selene, сборку Rojo и проверку типов (RBX-05).

## Candy Conveyor и Moonwake Pearl · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта с локальной карточкой на актуальный путь. Ниже проверки для этой задачи.

### Вход Candy Conveyor

- [x] Кадр ПК Play показывает площадку с рисунком конфеты, две боковые стойки и свободный центр с разметкой. Конфеты продолжают двигаться по обеим лентам.
- [x] На верхней площадке и нижней ступени все 9 из 9 точек опираются на пол. Проход штатной клавишей W поднял персонажа с уровня лобби на дорожку без прыжка. Проверены 66 выборок движения.

### Витрина Moonwake Pearl

- [x] На кадре Moonwake Pearl справа у портала. Его центр и высота совпадают с прежним Pearl Egg. Разница по ширине и глубине менее 0,09 студов. У подставки 9 из 9 точек опоры, а у обеих витрин нет анимации, источников света и частиц.
- [x] Слева сохранились станция Pearl Egg, поле взаимодействия, подпись и цена 235K Wins. Платная витрина передаёт ключ MoonwakePearl и показывает гарантированную Royal Medusa. Повторное применение оставляет одну витрину в той же позиции. Покупки в проверке не выполнялись.

### Проверки проекта

- [x] Studio получила исходники через Rojo. `node RojoTest/tools/check.mjs` прошёл, включая 184 Lune-теста, 5 проверок инструмента, StyLua, Selene, сборку Rojo и проверку типов.
- [x] В ПК Play проверены обе записи v0.17.0, раскрытие и сворачивание, аватары, прокрутка и закрытие. Укороченные финальные подписи после синхронизации занимают 369 и 374 из доступных 483 пикселей по замеру в Studio.

## Moonwake Pearl · одна витрина · 2026-12-10

Профиль prototype. Из 73 общих пунктов SecondBrain ниже перечислены проверки для замены витрины.

- [x] Кадр ПК Play показывает единственную Moonwake Pearl справа у портала и свободную площадку слева. Размер выставленного яйца 4,338 × 5,625 × 4,338 студов совпадает с предыдущей версией. Подставка сохранилась, яйцо неподвижно, эффекты отсутствуют.
- [x] На сервере бывшая станция целиком находится в ServerStorage, а Pearl Egg отсутствует в списке доступных яиц. Все четыре прежних питомца по-прежнему разрешаются по ID. Витрина Moonwake Pearl сохраняет свой ключ покупки. Повторный запуск установки не создаёт дубликат.
- [x] Update Log v0.17.0 на ПК описывает замену. Проверены открытие, раскрытие и сворачивание пункта, читаемость, аватар автора, прокрутка и закрытие.
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 184 Lune-теста, 5 проверок инструмента, StyLua, Selene, сборку Rojo и проверку типов.

## Moonwake Pearl и питомцы премиальных яиц · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Ниже проверки для этой задачи.

### Анимация Moonwake Pearl

- [x] ПК Play подтвердил подготовку, дрожь, раскрытие и затухание. За 579 выборок клиент прошёл две границы цикла. На пике зазор между крайними частями вырос на 0,88 студов, угол дрожи достиг 5,5°, яркость источника выросла с 0,10 до 1,55. Видны две световые ленты, частицы и волна.
- [x] Кадр на пике показывает яркую бирюзовую жемчужину и читаемые перламутровые полосы. Обычная витрина Pearl Egg отсутствует, размер Moonwake Pearl в покое сохранился.
- [x] При удалении камеры эффекты снялись, материал жемчужины восстановился. При возвращении появился один набор эффектов.

### Референсы питомцев

- [x] Проверены шесть листов ImageGen 1536 × 1024, по два для Gilded Sun Vault, Moonwake Pearl и Eclipse. На каждом фронтальный ракурс и профиль одного питомца. У всех округлые корпуса, характерные для BALL глаза и короткие лапы или плавники. Мелкие световые детали сохраняют читаемость силуэта.
- [x] Отдельные листы, обзор и промпты сохранены в `Assets/Pets/PremiumEggReferences`.

### Проверки проекта

- [x] Rojo доставил исходники, Studio Play проверил отображение и раскрытие записи v0.17.0, подпись, аватар, прокрутку и закрытие.
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 184 Lune-теста, 5 проверок инструмента, StyLua, Selene, сборку Rojo и проверку типов.

## Питомцы премиальных яиц · референсы v2 · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Ниже проверки для референсов.

- [x] Сверены пропорции с Solar Crown, Void и Jelly. На шести листах один кубический корпус с плоскими гранями и небольшим скруглением, узнаваемая мордочка BALL и короткие лапы или плавники.
- [x] У каждого питомца своя аура. Проверены читаемость корпуса, контраст световых деталей и совпадение основных частей спереди и в профиль. Вид Pulsar Beetle уточнён по расположению лап.
- [x] Открыты шесть PNG 1536 × 1024, обзорный лист и промпты ImageGen в `Assets/Pets/PremiumEggReferences/v2/`. Референсы готовы для моделирования.

## Питомцы премиальных яиц в игре · 2026-12-10

Профиль prototype. Ниже проверки для моделей и трёх наборов.

- [x] В Blender просмотрены фронтальный ракурс и профиль всех шести моделей. Сохранились плоские грани корпуса со скруглениями, крупные глаза и отдельный силуэт каждого питомца. Все шесть исходников `.blend` открыты повторно. В GLB и FBX сохранены размеры, число треугольников и материалы. Отчёт находится в `Assets/Pets/PremiumEggReferences/work/roundtrip.json`.
- [x] В ПК Play сервер загрузил 18 мешей. Клиент показал шесть питомцев с неоновыми аурами, светящимися деталями и частицами. Проверены движение аур, всплеск при ударе, отключение эффектов, скрытие при исчезновении персонажа и снятие экипировки.
- [x] ПК Play показал две модели и полный список гарантированных наград в карточке каждого яйца. Три витрины имеют свои ключи покупки. Списки помещаются в карточки. У яиц с нулевым Developer Product ID отображается Off Sale. Все шесть моделей с аурами открылись на экране вылупления.
- [x] Тестовые чеки на сервере Studio выдали 3, 3 и 2 питомцев соответственно и не продублировали награду при повторной обработке. При полном инвентаре награды восстанавливаются из резерва. Имена и сохранение резерва проверены в `PremiumOffers.spec.luau`.
- [x] Update Log v0.17.0 на ПК показал новый состав, подтверждённые ник MMA_AMM19 и аватар. Проверены раскрытие и сворачивание пункта, прокрутка и закрытие.
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 185 Lune-тестов, 5 проверок инструмента, StyLua, Selene, сборку Rojo и проверку типов.

## Тематические эффекты премиальных питомцев · 2026-12-10

Профиль prototype. Постоянные эффекты экипированного питомца дают лёгкий пульс и орбитальные блики. При ударе у света короткий пик, а при вылуплении подсветка появляется за фигурой и затухает после показа питомца.

- [x] ПК Play показал шесть отдельных аур. У золотой пары видны солнечные искры и янтарные грани, у морской пары пузырьки и бирюзовые блики, у космической пары звёздные вспышки и неоновые орбиты. Кадр `output/premium-pet-vfx/all-six-play.jpg` показывает эффекты рядом с читаемыми мордочками. PreloadAsync подтвердил загрузку всех трёх текстур.
- [x] Две последовательные тройки в контроллере экипировки сохранили эффекты при слежении за персонажем. Вспышка усилила яркость как минимум на 1,6 и затухла. Постоянные слои дают до 8,8 частиц в секунду на питомца, при ударе добавляется до 11. Effects, пропажа персонажа и снятие экипировки останавливают эффекты.
- [x] В трёх сценах вылупления проверены подготовка, пик и затухание. Мерцание начинается с раскрытия, цвета отличаются у соседних питомцев, после перехода источник прозрачен. Effects выключает дополнительную подсветку вылупления. Кадр `output/premium-pet-vfx/moonwake-hatch-play.jpg` показывает пик морской пары.
- [x] Update Log v0.17.0 на ПК показал новые эффекты. Проверены открытие, раскрытие и сворачивание пункта, ник MMA_AMM19, аватар, прокрутка, читаемость и закрытие.
- [x] `node RojoTest/tools/check.mjs` прошёл, включая 185 Lune-тестов, 5 проверок инструмента, сборку Rojo и проверку типов.

## Стрелки у входа Glitch Arcade · 2026-12-10

- [x] В ПК Play четыре входные и четырнадцать движущихся стрелок проверены в 200 выборках. Углы всех частей оставались внутри белых линий на всём цикле, включая возврат к началу. Максимальная координата у стартовой линии — 16,65 студов при пределе 16,95. Кадр `output/arcade-arrow-entry-play.jpg` показывает зазор до белой линии у входа.
- [x] Запись v0.17.0 читается, раскрывается и сворачивается. Проверены аватар MMA_AMM19, прокрутка и закрытие окна. `node RojoTest/tools/check.mjs` прошёл.

## Цены премиальных дорожек и яиц · 2026-12-10

- [x] В каталоге BALL указаны утверждённые базовые цены. Glitch Arcade — 199, Candy Conveyor — 299, Gravity Rift — 399, Gilded Sun Vault — 59, Moonwake Pearl — 79 и Eclipse Egg — 99 Robux. `node RojoTest/tools/check.mjs` прошёл.
- [x] После включения доступа созданы три Game Pass и три Developer Product. Повторное чтение Open Cloud подтвердило все шесть ID, цены и статус Off Sale. В ПК Play сервер связал каждый ID с нужной витриной, а клиент получил статус Off Sale от Roblox для всех шести товаров.
- [x] В ПК Play магазин показал Off Sale у Gilded Sun Vault и Owned у уже доступной дорожки Glitch Arcade. Изолированные тестовые чеки с новыми ID яиц выдали 3, 3 и 2 питомцев. Повтор тех же чеков не продублировал награды.

## Видеореференсы открытия яиц · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Область проверки — четыре локальные 3D-постановки на моделях BALL.

- [x] Использованы действующие модели Forest Egg, Gilded Sun Vault, Moonwake Pearl и Eclipse Egg. Сверены составы наград и бонусы показанных питомцев. Декодированные финальные кадры показывают Clover Bunny, золотую тройку, морскую тройку и двух питомцев Eclipse.
- [x] Проверены исходная поза, заряд, раскрытие и финальная выдержка в каждом MP4. Акценты приходятся на 1,14, 2,24, 2,20 и 2,45 с соответственно. В морском финале Royal Medusa развёрнута к камере и поднята над кромкой раковины.
- [x] Все ролики экспортированы при 960 × 540 и 60 кадрах/с. Проверены 177, 261, 261 и 273 кадра H.264, дорожки AAC из звуков открытия BALL и повторное декодирование ключевых кадров.
- [ ] Проверка нового открытия в Studio Play относится к внедрению выбранного варианта.

## Единое открытие яиц · видеореференс · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Область проверки — локальная 3D-постановка на четырёх моделях BALL.

- [x] Сравнение поз покадрово подтвердило одинаковые перемещение, поворот и масштаб Forest Egg, Gilded Sun Vault, Moonwake Pearl и Eclipse Egg на всех 80 кадрах до разлома включительно. Нажатие на кадре 19, приземление на 44, разлом на 80. Для всех яиц задана одна последовательность движения осколков и появления награды.
- [x] Декодированные кадры общего ролика показывают общий прыжок, сжатие о подставку, паузу в воздухе и тематические эффекты раскрытия. Для четырёх яиц использованы листья, солнечные искры, пузырьки и звёзды. Отдельный крупный план показывает тот же цикл на Gilded Sun Vault.
- [x] Проверены два MP4, каждый содержит 172 кадра H.264 при 60 FPS и звуковую дорожку AAC с сигналами нажатия, приземления, разлома и появления питомцев.
- [ ] Проверка тайминга в Studio Play, сокращённого режима и повторных открытий относится к внедрению анимации.

## Раскрытие по редкости · видеореференсы · 2026-12-10

Профиль prototype. SecondBrain вернул 73 общих пункта. Область проверки — локальные видеореференсы на моделях BALL.

- [x] Во всех семи сценах совпадают первые 80 поз яйца, приземление и кадр разлома. Common–Legendary показаны на Forest Egg, Mythic на Gilded Sun Vault и Secret на Void Egg.
- [x] Декодированные кадры показывают подскок Uncommon, выдержку осколков Rare, стягивание частиц Epic, выдержку и веер Legendary, полёт Phoenix с аурой Mythic и силуэт Singularity с возвратом цвета Secret. Сверены модели и подписи наград.
- [x] Проверены семь отдельных MP4 и сравнительный ролик на 1479 кадров. Видео закодированы в H.264 при 60 FPS, звуковые дорожки AAC собраны из банка открытия BALL. Итоговые кадры всех семи ступеней повторно декодированы из общего ролика.
- [ ] Проверка нового раскрытия в Studio Play относится к внедрению выбранного варианта.

## Суперудар · два видеореференса · 2026-12-12

Профиль prototype. Из 62 общих пунктов применимы семь проверок видео. Карточку BALL прочитали с поправкой на локальный путь пользователя в памяти процесса. Vault не меняли. [Планы и кадры](references/super-kick-2026-12-12/README.md) · [Синхронное сравнение](references/super-kick-2026-12-12/ball-duet.mp4).

- [x] ANIM-01. Обе исходные шкалы и три MP4 используют 60 кадров/с. FFmpeg декодировал в каждом по 384 кадра за 6,40 с. Все 384 контрольные суммы уменьшенных кадров различаются.
- [x] FEEL-03. В [«Грозе»](references/super-kick-2026-12-12/ball-storm.mp4) и [«Формуле»](references/super-kick-2026-12-12/ball-formula.mp4) бутса касается мяча на кадре 219. На этом же кадре максимальный RMS звука. Пики декодированного AAC составили −2,94 и −3,37 dBFS соответственно. До касания на кадре 218 зазор до несжатой сферы равен 0,158, на 223 он снова положительный.
- [x] FX-01. Кадры 112 и 181 показывают разветвлённые молнии и отдельную тему лент с цифрами без титров.
- [x] FX-01. В кадрах 219, 242 и 285 заряженная бутса, вылет и шлейф связаны по форме и цвету. В обеих дорожках слышен отдельный акцент на ударе.
- [x] FX-02. На кадрах 220–221 видны контрастные силуэты бутсы и мяча. За ними раскрываются лучи и расходящиеся разряды, переходящие в шлейф до кадра 256.
- [x] FX-03. Синие и розовые следы сохраняют цвет после выхода на дневное поле, кадры 350–365.
- [x] FX-04. Проверены крупный план глаз, ленты при облёте, швы мяча вблизи и след в полёте на декодированных кадрах. Прямоугольных фонов вокруг эффектов нет.

Проверка выполнена по кадрам, звуку и измерениям экспорта. Персонаж и стадион созданы для видеопроб. Внедрение, возврат управления, повторный запуск и проверка кат-сцены в Studio Play в эту приёмку не входят.

## Суперудар · усиленная аура и запись в BALL · 2026-12-12

Профиль prototype. Область проверки — [видеореференсы](references/super-kick-2026-12-12/charged/README.md) и локальная постановка в Studio Play на ПК. Применимы семь проверок из 62.

- [x] ANIM-01. В четырёх MP4 по 384 разных контрольных суммы декодированных кадров, по 6,40 с при 60 кадрах/с. В [игровом ролике](references/super-kick-2026-12-12/charged/ball-studio.mp4) шкала собрана из трёх замедленных дублей без пропусков. Из третьего взяты кадры 198–254.
- [x] FEEL-03. В Play расстояние от границы правой стопы R15 до сферы на кадрах 218, 219 и 223 составило +0,023, −0,020 и +0,025 studs. В обеих внешних версиях на тех же кадрах +0,158, −0,023 и +0,034 единицы модели. Максимум RMS во всех четырёх MP4 на кадре 219. Пики AAC от −3,49 до −3,40 dBFS. Звук игровой записи добавлен при монтаже.
- [x] FX-01. В [кадрах из Play](references/super-kick-2026-12-12/charged/studio.jpg) на 20-м видны синие дуги, на 115-м и 132-м розовая аура и цифры. Во внешних версиях средняя доля ярких пикселей выросла с 9,73 до 20,57 % и с 8,00 до 14,18 % соответственно для «Грозы» и «Формулы». Сравнивались первые 196 кадров, 480 × 270, порог по серому 210 из 255.
- [x] FX-01. В Play на 218-м кадре вокруг бутсы 52 элемента Beam, на 219-м их 77, на 221-м 298, на 233-м 362. Контакт подчёркнут отдельным разрядом и низким ударом. Синие и розовые дуги продолжаются в следе за мячом.
- [x] FX-02. На кадре 219 видно место касания, на кадрах 220–222 видны силуэты бутсы и мяча с расходящимися лучами. За вспышкой на кадре 223 следует боковой план вылета. Проверены [оба варианта](references/super-kick-2026-12-12/charged/frames.jpg) и Studio.
- [x] FX-03. В игровом ролике на кадрах 333 и 361 видны голубые кольца и цветные следы на светлом поле. В «Грозе» и «Формуле» сохранились разные цвета шлейфа.
- [x] FX-04. Проверены глаза и волосы в движении, швы мяча при приближении, контуры стопы и спираль на вылете. На экспортированных кадрах нет служебной полосы, интерфейса награды и прямоугольных фонов вокруг эффектов.

После повторного запуска и окончания просмотра в отдельной сессии Play проверены камера Custom с FOV 70, видимая SafeArea, время освещения 14,1 и экспозиция −0,18. Временная группа и ScreenGui исчезли. Play остановлен, исходник пробы сохранён в design. В Edit через Studio MCP подтверждено отсутствие временного модуля и наличие штатного SuperKickCinematic. Включение в обычный игровой удар и нагрузка на устройства в эту проверку не входят.

## Пробуждение · замедленная кат-сцена · 2026-12-12

Профиль prototype. Из 62 общих проверок семь относятся к [двум видеореференсам](references/super-kick-2026-12-12/awakening/README.md). Отдельно проверены данные локальной пробы на ПК.

- [x] ANIM-01. Оба MP4 декодируются целиком, 582 кадра за 9,70 с, 60 кадров/с. В полностью отрисованной версии 582 разных уменьшенных кадра, в монтаже 581. Последние два кадра затемнения совпадают.
- [x] FEEL-03. Временные акценты приходятся на пробуждение глаз, появление тени и удар. В обоих файлах максимум RMS совпадает с кадром 402, на 6,70 с. Пик AAC −3,51 dBFS. В Play зазор от границы стопы до сферы на кадрах 401, 402 и 408 составил +0,0321, −0,0202 и +0,0249 studs.
- [x] FX-01. На [кадрах монтажа](references/super-kick-2026-12-12/awakening/mix.jpg) видны закрытые веки, свечение глаз, чёрные отметины и рогатая тень. Крупный план длится 120 кадров.
- [x] FX-01. Цветные разряды тянутся от ноги до мяча, при вылете переходят в бирюзовую спираль. Синтезированный звук удара выделен паузой перед контактом.
- [x] FX-02. Кадры 402–411 на обеих шкалах показывают касание, контрастные силуэты и расходящиеся лучи. После сокращения вспышки на кадрах 418–435 снова различим рисунок мяча.
- [x] FX-03. На светлом поле сохраняется голубой след, кадры 541 и 559 обоих MP4.
- [x] FX-04. На [отрисованных кадрах](references/super-kick-2026-12-12/awakening/frames.jpg) проверены зрачки, отметины, края лент, швы мяча и стыки при переходе к игровым планам в монтаже. Границ прямоугольных подложек не видно.

В Studio Play проверены 22 позиции шкалы. В шести точках крупного плана обе проекции глаз внутри экрана. После исправления камеры центр тени на кадрах 280, 300 и 318 находится на 31, 29 и 28 % высоты кадра. После полного прогона камера снова Custom с FOV 70 и Humanoid, SafeArea видима, экспозиция −0,18, время 14,1. Игровая группа и ScreenGui удалены. Исходник проходит StyLua с конфигурацией проекта, временный модуль убран из Rojo, штатный SuperKickCinematic на месте.

- [ ] Визуальная приёмка именно новой пробы в Play. Захват Studio MCP показал только интерфейс без 3D-сцены. Новые MP4 представляют собой отдельный рендер и монтаж с использованием предыдущей записи BALL.

## Striker10 · Пробуждение на поле BALL · 2026-12-12

Профиль prototype. Семь применимых проверок для [кат-сцены с моделью Striker10](references/super-kick-2026-12-12/striker10/README.md). Эта версия имеет собственную запись основной 3D-сцены в Play. Для итогового видео использованы три отрезка по 194 кадра с карты World1, без тестового ViewportFrame.

- [x] ANIM-01. Оба MP4 декодируются в 582 разных кадра с последовательными метками 0–581 при 60 кадрах/с. В повторно открытой сцене Blender шкала 1–582, частота 60, на проверенных позах и камерах ошибка матриц меньше 0,000002. Текстура и звук упакованы.
- [x] FEEL-03. Звук в обоих MP4 достигает максимума RMS на кадре 402, в 6,70 с, пик −3,51 dBFS. В Play расстояние от ближайшей вершины бутсы до поверхности игрового мяча меняется от +0,2029 до −0,0631 studs с кадра 401 на 402. Опорная подошва в 0,002 studs от поверхности. В локальном модуле звук не предусмотрен.
- [x] FX-01. На [записи с карты](references/super-kick-2026-12-12/striker10/StudioStriker10.mp4) закрытые веки скрывают зрачки на кадре 174, вспышка в глазах видна на 190, отметины и улыбка на 227, рогатая тень за игроком на 312–328.
- [x] FX-01. В [игровых кадрах](references/super-kick-2026-12-12/striker10/StudioStriker10.jpg) малиновые ленты переходят в голубой след мяча. На 402–410 видны задержка, контрастная фаза и выброс энергии. У контакта отдельный звуковой акцент в монтаже.
- [x] FX-02. На кадрах 404–407 [кинематографического рендера](references/super-kick-2026-12-12/striker10/Striker10.mp4) видны силуэты бутсы и мяча, графический акцент и расходящиеся штрихи. На 421 снова видны швы и панели мяча.
- [x] FX-03. На светлом поле читаются цветные полосы и голубые дуги. Проверены кадры 534 и 558 игры и 541 и 559 рендера.
- [x] FX-04. В [отрисованных кадрах](references/super-kick-2026-12-12/striker10/Striker10.jpg) и записи с карты проверены форма № 10, стык лица с волосами, глаза, бутсы и мяч. В Play детализация отметин ниже на предельно крупном плане из-за уменьшенной текстуры. Прямоугольных подложек вокруг глаз и тени в финальной записи нет.

В Play проверены 15 закреплённых MeshPart с текстурой, 21 716 треугольников, совпадение Size с MeshSize и отключённые столкновения. На четырёх крупных планах проекции обоих глаз внутри кадра. После полного прогона и через 2,5 с совпали исходные состояние камеры Scriptable, FOV 70, Humanoid, видимость SafeArea, 12 элементов PlayerGui, экспозиция −0,18 и время 14,1. Проба вернулась в idle. После остановки Play временный модуль отсутствует в Rojo и в Edit, штатный SuperKickCinematic сохранён.

## Striker10 · новая текстура лица · 2026-12-12

Профиль prototype. Семь применимых пунктов для [обновлённого референса](references/super-kick-2026-12-12/striker10/face-hd/README.md). Лицо проверено на модели Striker10 в локальном клиенте BALL на ПК.

- [x] ANIM-01. Оба MP4 прошли декодирование, 1920 × 1080, 60 кадров/с, 582 разных уменьшенных кадра за 9,70 с. У записи Play проверены все номера 0–581. Пропущенный фрагмент 373–387 снят повторно. В Blender шкала 1–582, 60 кадров/с, максимальное отклонение проверенных матриц 0,0000012.
- [x] FEEL-03. В записи и рендере пик RMS на 402-м кадре, 6,70 с. В Play расчётная величина зазора меняется с +0,2029 до −0,0139 studs при переходе от 401 к 402. Звук присутствует в монтаже и файле анимации Blender.
- [x] FX-01. На [кадрах Play](references/super-kick-2026-12-12/striker10/face-hd/StudioStriker10_HD.jpg) видны закрытые веки, короткая вспышка, взгляд с бирюзовым следом и тень над игроком. В новой версии лицо сохраняет выражение с картинки без прежнего рисунка поверх рта.
- [x] FX-01. Цвет вспышки в глазах повторяют линии вылета мяча. Контакт сопровождается отдельным звуковым акцентом в обоих роликах.
- [x] FX-02. На [отрисованных кадрах](references/super-kick-2026-12-12/striker10/face-hd/Striker10_HD.jpg) видны касание и объёмный выброс с расходящимися лучами. В Play мяч остаётся видимым в момент удара.
- [x] FX-03. Бирюзовые дуги и след сохраняют цвет после перехода к солнечному полю на кадрах 493 и 563.
- [x] FX-04. На [крупном плане из Studio](references/super-kick-2026-12-12/striker10/face-hd/Portrait.png) проверены ресницы, штриховка бровей, блики, рот и края волос. Новая текстура головы 1024 × 1024 отделена от формы. В Play чтение пикселей на кадрах 185, 225, 250, 315 и 220 после перемотки совпало с загруженной текстурой лица за пределами полоски палитры. На кадрах 120 и 170 проверено состояние закрытых век.

Оба файла Blender повторно открыты. В каждом проверены отдельный материал головы, привязка UV на 914 полигонах и побайтовое совпадение встроенного PNG 1450 × 1438 с присланным. В Play подтверждены 15 текстурированных частей, 21 716 треугольников и четыре положения головы в кадре. После остановки пробы состояние idle, FOV 70, SafeArea видима, экспозиция −0,18, часы 14,1, временных объектов сцены и интерфейса нет.

## Редкий удар Striker10 в игре · 12 декабря 2026

Профиль prototype. Область проверки — ручной суперудар и новая запись в журнале на ПК. [Игровая запись](references/super-kick-2026-12-12/striker10/face-hd/BALL-Gameplay.mp4) · [Кадры](references/super-kick-2026-12-12/striker10/face-hd/Gameplay.jpg) · [Данные Play](references/super-kick-2026-12-12/striker10/face-hd/Gameplay-check.json) · [Проверки](../docs/verification.md)

- [x] FEEL-03. В журнале воспроизведения видны акценты при пробуждении на 3,09 и 3,16 с, появлении тени на 4,80 с и ударе на 6,71, 6,74 и 6,80 с. В итоговой записи есть звуковая дорожка с пиком −3,9 dBFS.
- [x] FX-01, FX-02. На кадрах видны глаза, силуэт за спиной и лучи, расходящиеся от мяча при контакте. Бирюзовый цвет из глаз повторяется при вылете. Шлейф уходит за мяч, отдельный удар синхронизирован с касанием.
- [x] FX-03, FX-04. Проверены портрет, цветные дуги на дневном поле и видимость мяча в 12 кадрах с боковой камеры после перехода. Во время вставки размытие меню приостановлено, затем восстановлено.
- [x] RBX-05. Сборка, линтер, форматирование, тесты, типы и Studio Play проверены. В Edit совпали 10 модулей и 21 блок данных. Сработали обычная и запасная сцены. После прерывания модель, временный мяч и GUI удалены.
- [x] WF-03. Время и условия запуска описаны в [kick-timing](../docs/kick-timing.md), ход и ограничения проверки приведены в [verification](../docs/verification.md). Журнал v0.18.0 раскрыт и свёрнут, просмотрены аватар, подпись, прокрутка и закрытие окна.
- [ ] ANIM-01. Анимация содержит 582 отсчёта при 60 Гц. [Основной референс](references/super-kick-2026-12-12/striker10/face-hd/StudioStriker10_HD.mp4) воспроизводится в 60 FPS. Дополнительная запись реального прохождения в Play имеет переменную частоту в среднем 28,14 кадра/с. Стабильные 60 FPS в игре не подтверждены.

## Продолжение Striker10 с 9,70 с · 12 декабря 2026

Профиль prototype. Область — полёт, последнее касание, возврат, ловля и освобождение камеры в ПК Play.

- [x] ANIM-01. [Полная версия](references/super-kick-2026-12-12/striker10/face-hd/flight/Striker10-Flight-60.mp4) декодирована до конца. 1920 × 1080, 934 кадра, 60 Гц, 15,57 с. В продолжении по маркерам проверены отсчёты 0–351. Отдельная [игровая запись](references/super-kick-2026-12-12/striker10/face-hd/flight/BALL-Gameplay.mp4) имеет переменную частоту, в среднем 28,54 кадра/с.
- [x] FX-01, FX-02. На [кадрах](references/super-kick-2026-12-12/striker10/face-hd/flight/Flight.jpg) видны бирюзовые дуги у поля, розовый след, тень с глазами и выброс с осколками. На 13,17 с камера облетает место остановки. Во время обратного пролёта возвращается бирюзовый цвет.
- [x] FX-03, FX-04. В [игровых кадрах](references/super-kick-2026-12-12/striker10/face-hd/flight/Gameplay.jpg) видны швы и панели мяча при приближении. У светлой разметки сохранился цвет шлейфа. Между 9,72 и 14,91 с проверены 304 положения мяча, центр всегда в пределах кадра.
- [x] FEEL-03. [Запись событий](references/super-kick-2026-12-12/striker10/face-hd/flight/Play.json) содержит звуки пролёта, тени и последнего касания на 9,72, 11,37 и 13,19 с. Пик итоговой дорожки референса −3,5 dBFS.
- [x] RBX-05, WF-03. Проектная проверка прошла, 186 тестов Lune. В Play проверены восстановление камеры и освещения после отмены и изменение эффектов во время полёта. [Подробности проверки](../docs/verification.md) и [тайминг](../docs/kick-timing.md) обновлены.

## Алая луна · 12 декабря 2026

Профиль prototype. Область — финал суперудара владельца на ПК.

- [x] ANIM-01. [Референс](references/super-kick-2026-12-12/striker10/face-hd/scarlet/Scarlet-Moon-60.mp4) декодирован до конца. 934 кадра, 60 Гц, 1920 × 1080. Покадрово проверены номера отсчётов 209–351 завершающего участка. Запись в Play в реальном времени имеет переменную частоту в среднем 29,39 кадра/с.
- [x] FX-01–04. [Кадр](references/super-kick-2026-12-12/striker10/face-hd/scarlet/Scarlet.jpg) показывает читаемый номер 10 слева, алую луну, всплеск и дистанцию справа. На промежуточной версии проверен ракурс на 300, 1405 и 17969 м. В [финальном прогоне](references/super-kick-2026-12-12/striker10/face-hd/scarlet/BALL-Gameplay.mp4) на 1405 м проверены светлая сердцевина, разлёт искр, переход от зелёного поля к алому и скрытие мяча при возврате.
- [x] FEEL-03. В [логе](references/super-kick-2026-12-12/striker10/face-hd/scarlet/Play.json) отмечены касание на 13,18 с и дальний удар на 13,41 с. Пик звука в референсе −1,9 dBFS.
- [x] RBX-05, WF-03, WF-11. Сборка, типы и тесты прошли. Модули в Edit совпали с Rojo, ручная сцена сохранена. [Протокол](../docs/verification.md) и [описание](../docs/kick-timing.md) обновлены.

## Замедленная стойка под луной · 12 декабря 2026

Профиль prototype. Область — длительность и плавность финального плана на ПК.

- [x] ANIM-01. [Фрагмент](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/Finale.mp4) и [полный референс](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/Scarlet-Moon-60.mp4) декодированы до конца, 238 и 979 кадров при 60 Гц. Все 188 отсчётов 209–396 найдены при сборке.
- [x] FX-01–04. [Запись из игры](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/BALL-Gameplay.mp4) в среднем 29,30 кадра/с. Проверены всплеск, замедление искр и приближение камеры к плечу. Номер 10, луна и дистанция читаются раздельно.
- [x] FEEL-03. В [замерах Play](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/Play.json) звук касания на 13,18 с, всплеск на 13,41 с, последний кадр стойки на 16,29 с. В референсе пик −2,0 dBFS.
- [x] RBX-05, WF-03, WF-11. Прошли 186 тестов, сборка, сверка Edit, проверка отключения эффектов и отмены во время добавленной паузы. Обновлены [протокол](../docs/verification.md) и [тайминг](../docs/kick-timing.md).

## Звук ролика Striker10 · 12 декабря 2026

Профиль prototype. Область — монтаж видео, без изменений клиента и сервера.

- [x] FEEL-03, FX-01. В [видеореференсе](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/cinema/Striker10-Cinema.mp4) сверены пробуждение глаз на 3,16 с, удар на 6,70 с, касания на 10,14, 11,43 и 13,17 с, всплеск на 13,34 с. Прослушаны микс и [заключительные 6,92 с](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/cinema/Grass-and-Moon.mp4). Оба MP4 декодированы полностью, 979 и 415 кадров при 60 Гц. Полный микс −14,6 LUFS, пиковый уровень −1,6 dBTP.
- [x] ANIM-01. На кадрах 846 и 919 русские субтитры находятся ниже дистанции. [Кадр с репликой](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/cinema/Moon.jpg).
- [ ] Совпадение с голосом и отскоками из записи 18-54-54 проверить нельзя. Все 4 229 088 отсчётов единственной звуковой дорожки равны нулю. Использованы два предыдущих ролика и синтезированные эффекты.

## Striker10 · английские субтитры и звук в игре · 12 декабря 2026

Профиль prototype. Область — суперудар владельца в Studio Play на ПК.

- [x] FEEL-03, FX-01. В [игровой записи](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/cinema/BALL-Gameplay.mp4) с облачным ID слышны удар, контакты, дальний всплеск и японская реплика. После удаления повторной перемотки измерено расхождение с исходными фрагментами до 11 мс для удара и касаний, 37 мс для реплики. В профиле музыка выключена, в [ролике 60 FPS](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/cinema/Striker10-EN.mp4) присутствует полная музыка.
- [x] ANIM-01. У [обеих строк](references/super-kick-2026-12-12/striker10/face-hd/scarlet/linger/cinema/AudioPlay.json) TextFits=true, расстояние до показателя дальности на тестовом экране не меньше 59 пикселей. Начало читаемого текста на 13,73 и 14,59 с.
- [x] RBX-05, WF-03, WF-11. Одобрение аудио подтверждено Open Cloud. Проверены отключение, повторное включение, отмена и восстановление громкости. После Play сверены 13 модулей и 21 блок данных. [Протокол](../docs/verification.md) и [тайминг](../docs/kick-timing.md) обновлены.

## DEV · выбор тестовой катсцены · 12 декабря 2026

Профиль prototype. Область — отдельная вкладка администратора на ПК.

- [x] UI-03, UI-04, UI-08. [Вкладка](references/super-kick-2026-12-12/DevSuperKicks.jpg) использует окно и кнопки DEV. Все шесть вкладок видны, заголовок, название и подсказка помещаются.
- [x] FEEL-03. В Play проверены выбор, отмена и ручной удар. [Замеры](references/super-kick-2026-12-12/DevSuperKicks.json) подтверждают реплику, разовый выбор и отсутствие начислений.
- [x] RBX-05, WF-03. Проверены серверная авторизация, отклонение неверного ввода, изоляция от автоматических ударов и [сброс после одной попытки](../docs/verification.md).

## Striker10 · нагрузка на клиент и видимость · 12 декабря 2026

Профиль prototype. Проверка на ПК.

- [x] FEEL-03, FX-01–04. На [кадрах Play](references/super-kick-2026-12-12/Striker10Perf.jpg) проверены аура, глаза, удар, полёт, вспышка и силуэт под луной. Запись сопоставлена со звуками действия, отскока и реплики, проверены английские субтитры.
- [x] RBX-05. [Протокол](references/super-kick-2026-12-12/Striker10Perf.json) содержит два сопоставимых прогона до и после. Обычный удар, эффекты выключены, наблюдатель, ранняя отмена, позднее событие, отключение эффектов и прерывание в финале оставили камеру Custom, видимый аватар и HUD, штатное освещение, без катсцены и летящего мяча.
- [x] WF-03, WF-11. [Проверки](../docs/verification.md) и [описание подготовки](../docs/kick-timing.md) обновлены. Сверены 18 модулей и 21 блок данных. Ручная карта не перестраивалась.
- [ ] ANIM-01. Таймлайн задан в 60 отсчётах/с. Стабильные 60 кадров/с в записи Studio не подтверждены.

## 12.12.2026 · Дорожки World1

Профиль prototype. Область — оформление тренировочных дорожек первого мира, ПК.

- [x] WORLD-04–06. В Play проверены общий план без интерфейса, входы, соседние силуэты и свободный центр каждой дорожки.
- [x] RBX-05, WF-03, WF-11. Синхронизация Rojo подтверждена исходниками в Studio, повторный запуск и [проверки](../docs/verification.md) пройдены.
- [x] FX-01, FX-03 (визуальная часть). На дневном фоне различимы темы и световые акценты. Проверены фазы на клиенте и отключение эффектов.
- [ ] WORLD-07. Реальные тренировки проведены на 1 и 7. Открытие 2–6 проверено на копиях, полный маршрут игрока не пройден.
- [ ] FX-01 (звук). Отдельное прослушивание контактов не проводилось.

### Геометрия и эффекты · ревизия 4

- [x] WORLD-04–06. На ПК в Play проверены общий план, цветы у входа, профиль волны, грани льда и аметиста, лава, свободный центр.
- [x] RBX-05, WF-03, WF-11. Ревизия 4 в Edit, повторное применение, проверка физики в Play и сборки на диске. См. [результаты](../docs/verification.md).
- [x] FX-01, FX-03 (визуальная часть). На записи реального удара видны эквалайзер, свет на бортах, сердце и искры. На локальных копиях проверены отсутствие частиц у обычных полей и очистка при отключении эффектов.
- [ ] WORLD-07. Прохождение 2–6 на реальном прогрессе не проверено.
- [ ] FX-01 (звук). Отдельная звуковая приёмка не проводилась.

### Открытие обычных яиц во всех трёх мирах · 2026-12-12

- [x] В Play на ПК доступны 14 копий моделей из стендов (5 + 4 + 5). Проверена работа вдали от стендов океана и орбиты, когда StreamingEnabled выгружает оригиналы.
- [x] 56 проверок экрана HatchScreen в Play. Для каждого яйца проверены три закрытые скорлупы, взгляд из щели, три модели наград в финале и одиночный результат при Reduced с гарантированной выдачей. Отдельно проверено исключение AdminDragon.
- [x] Тестовые сообщения Effect/Hatch в Play без списания Wins. Проверены поворот двух питомцев к центру, приближение, имя, редкость, бонус, отметка открытия, ускорение, быстрый повтор, Continue и очистка экрана и звука. После закрытия HatchScreen и HatchCinematicsSound отсутствуют. В логе клиента отсутствуют ошибки Hatch.
- [x] Нагрузка в Play. При тройном открытии Abyss замерено 4 окна ViewportFrame в начале и конце. В финале одиночного Frost число BasePart внутри HatchPresentation снизилось с 730 до 294. FPS на других устройствах не оценивался.
- [x] Запись themed-egg-hatching. На ПК проверены открытие и закрытие журнала, раскрытие и сворачивание описания, прокрутка, автор и TextFits.
- [x] node RojoTest/tools/check.mjs прошёл, 187 тестов проекта и 5 проверок верификатора, сборка Rojo, 0 ошибок Luau.
- [ ] Прослушивание звуков отдельно и платное повторное открытие с реальным расходом Wins не проводились. Публикация не выполнялась.

### Темп открытия по редкости · 2026-12-12

- [x] В Play на ПК повторное открытие без ввода. По последнему обновлению камеры питомца Common 3,00 с, Uncommon 3,98 с, Rare 5,00 с, Epic 5,98 с, Legendary 8,00 с. Первые два прогона одиночные, остальные тройные. У Glacier Dragon глаза видны на 3,41–4,31 с, раскрытие на 4,56 с. У четырёх младших редкостей подглядывания нет.
- [x] Начало подготовки модели за 0,38–0,40 с до раскрытия во всех пяти прогонах. После размонтирования нет HatchCinematicsSound и ошибок Hatch в клиентском логе.
- [x] 56 проверок HatchScreen на 14 сценах, включая Reduced, гарантированную выдачу и проверку порядка. 84 проверки параметров HatchRhythm для сочетаний редкостей и позиций. Платная награда AdminDragon не попала в эти сцены.
- [x] Проверены обновлённый текст и автор в Update Log, TextFits, сворачивание, прокрутка и закрытие. Штатный check.mjs прошёл, 187 + 5 тестов, 0 ошибок Luau.

### Предзагрузка питомцев при вылуплении · 2026-12-12

- [x] Studio Play на ПК. В первом мире загружено 25 из 25 моделей и 25 текстур. При вызове предзагрузки второго мира в тестовом клиенте число готовых моделей выросло с 0 до 17 из 17, текстура общая. Профиль игрока и выдачу наград не меняли.
- [x] В первом видимом кадре основного питомца MeshId и TextureID имели статус Success в 7 из 7 прогонов. По последнему движению камеры в мире 1 получено 3,39 / 4,14 / 5,50 / 6,60 / 7,97 с от Common до Legendary. Три старшие редкости проверялись в тройном открытии. В мире 2 Kelp Guppy 3,09 с, Treasure Octopus 4,30 с. Повторный Snow Pup после загрузки 3,01 с. Кэш диска не очищали. Без ограничения скорости сети.
- [x] 56 проверок HatchScreen на 14 сценах. Ошибок в клиентском логе нет. Update Log на ПК открывается, детали и автор помещаются, сворачивание, прокрутка и закрытие работают. check.mjs прошёл, 187 + 5 тестов и 0 ошибок Luau.

### Парение на экране результата · 2026-12-12

- [x] Studio Play на ПК. После появления Continue в Forest (3), Kelp (1) и Comet (3, легендарный финал) все питомцы меняли высоту и угол, частицы двигались. Камера фона, горизонтальные координаты питомцев, подпись и кнопка сохраняли положение. В Reduced высота, угол и частицы оставались неизменны.
- [x] Классическая сцена с тестовым Glitched Dragon после пяти нажатий. В финале двигался только PetPreview. Проверены 56 состояний 14 тематических сцен. Тестовые показы без выдачи наград.
- [x] В лесной сцене Continue закрыл экран, звуковая папка удалена, ошибок клиента нет. Проверены раскрытие, автор, TextFits, сворачивание, прокрутка и закрытие Update Log. check.mjs прошёл, 187 + 5 тестов, 0 ошибок Luau.

### Наборы Skill · 2026-12-13

- [x] Studio Play на ПК. Слева направо +500K, +1M, +2M на HUD и те же награды в Shop. TextFits для всех шести надписей. Проверены открытие, автор, раскрытие и сворачивание записи Update Log, прокрутка и закрытие.
- [x] На изолированных данных Receipts.process начислил 500000, 1000000 и 2000000 Skill соответственно. Повтор каждого чека не изменил баланс. Проверки check.mjs прошли, 188 + 5 тестов. Реальные покупки и публикация не выполнялись.
- [ ] Перед включением продаж сверить карточки Roblox. Сейчас все три товара Off Sale со старыми названиями и описаниями.

### Створки Gilded Sun Vault · 2026-12-13

- [x] Воспроизведено в Studio Play на ПК. До правки смещение SunPlate1 относительно оси створки достигало 1,20 студа. После правки за 511 измерений в течение 8,5 с при периоде 7,8 с для всех четырёх створок смещение равно 0. Изменение относительных координат накладок и двух половин замка меньше 0,00004 студa.
- [x] В игровом кадре проверены открытый и закрытый вид. На клиенте нет ошибок. Проверены текст, автор и раскрытие записи Update Log. check.mjs прошёл, 188 + 5 тестов. Игра не публиковалась.

### Эскизы питомцев двух премиальных яиц · 2026-12-13

- [x] В Studio Play сверены 54 шаблона PetTemplates и слои Body, Luminous details, PremiumAura у Helio Griffin, Citrine Pangolin, Moonlace Sea Bunny и Tideglass Otter.
- [x] Проверены [Moonwake Pearl](../Assets/Pets/PremiumEggReferences/concepts-2026-12-13/moonwake-pearl.png) и [Gilded Sun Vault](../Assets/Pets/PremiumEggReferences/concepts-2026-12-13/gilded-sun-vault.png). По пять разных силуэтов с читаемыми подписями, кубическим корпусом и отдельными световыми акцентами. Переливы показаны в статике. Игровые модели и состав наград не менялись.

### Candy Conveyor · 2026-12-13 · prototype

Область приёмки — декор одной дорожки в World2. [Кадры и проверка Play](../docs/verification.md).

- [x] WORLD-01/02. Проверены пятна 12 ножек арок и двух башен, стыки барабана, посадка колёс и вид сбоку.
- [x] WORLD-03. Поле 34,8 × 7,8 и основание 9,6 × 38,4 сохранили HDStuds_SmoothPlastic_2p4. Видны studs вокруг эмблемы.
- [x] WORLD-04/06. Проверены подход, вид вдоль поля, читаемость ворот и таблички, вращение колёс и движение конфет.
- [x] WORLD-07. Персонаж дошёл до штрафной и вернулся через вход, семь точек MoveTo. У нового декора нет коллизий, касаний и запросов. Границы доступа не менялись.
- [x] RBX-03/05. Существующие PremiumOfferParts и PremiumOfferVisuals. Проверены сборка, линтер, типы, тесты и 240 расчётных ударов.
- [x] WF-01/03/04/11. Источник, перечень мешей и процедура пересборки в Assets/PremiumOffers, документация и снимки в проекте. Синхронизация проверена в Edit и двух запусках Play.
- [x] Update Log 0.18.1 на ПК. Открытие, раскрытие и сворачивание пункта (высота 0 → 89,59 → 0), аватар MMA_AMM19, TextFits, прокрутка до Y=200 и закрытие.

### Драже Candy Conveyor · 13.12.2026 · prototype

- [x] WORLD-02/04. Вращение 14 драже и зазоры внутри стекла проверены численно в Play. [Крупный план](../output/candy-conveyor-play/CandyDrum.jpg), [вид с поля](../output/candy-conveyor-play/CandyGoal.jpg) и [от входа](../output/candy-conveyor-play/CandyLane.jpg).
- [x] RBX-05, WF-03/04/11. Источники и экспорт в Assets/PremiumOffers, проверка версии через Rojo и новый Play, 189 + 5 тестов. Подробности в docs/verification.md.
- [x] В том же пункте Update Log на ПК проверены автор, TextFits, раскрытие и сворачивание (0 → 106,75 → 0), прокрутка до Y=100 и закрытие.

### Новые наборы Gilded Sun Vault и Moonwake Pearl · 13.12.2026 · prototype

- [x] В Play на ПК загружены 64 шаблона, включая десять новых. Кадры игровых моделей с активной подсветкой на тестовом фоне — [солнечные](../Assets/Pets/PremiumEggReferences/concepts-2026-12-13/GildedSunVault-play.jpg) и [морские](../Assets/Pets/PremiumEggReferences/concepts-2026-12-13/MoonwakePearl-play.jpg).
- [x] В обоих стендах проверено появление при раскрытии. На изолированных копиях в Play проверены 10 смен модели, смена цвета источника света и вставок, очистка при закрытии и восстановление ядра.
- [x] Изолированный Receipts.process, два вызова с одним чеком для каждого из четырёх товаров. Пять уникальных наград в каждом новом наборе, две в Eclipse и AdminEgg. На экране HatchStage проверен результат из пяти моделей. Lune проверяет резерв при переполнении, загрузку профиля и старые резервы.
- [x] Update Log на ПК — раскрытие, автор MMA_AMM19, TextFits, сворачивание, прокрутка до Y=320, закрытие. check.mjs прошёл, 189 + 5 тестов, 0 ошибок типов.
- [ ] Реальные платежи не проверялись. Товары Off Sale. Перед включением продаж сверить карточки товаров с составом в docs/monetization.md.

### Масштаб питомцев двух наборов · 13.12.2026

- [x] [Сравнение в Studio Play](../Assets/Pets/PremiumEggReferences/concepts-2026-12-13/SizeMatch-play.jpg). В U.PetView 188 × 188 проекция ребра куба у десяти новых моделей, OceanPrismManta и OceanRoyalOrca составила 63,34 px. В HatchStage обеих пятёрок при PreviewTime=16 все десять проекций равны 48,18 px.
- [x] Visuals.follower выдаёт ширину 2,35514 студa для десяти новых моделей и HoneyBee. Проверены открытые стенды с Dawn Stag и Bloom Anemone, сохранены крылья и ауры. Веер Zenith Peacock сужен под ширину Prism Manta.
- [x] Update Log на ПК — раскрытие и сворачивание, MMA_AMM19, TextFits описания и автора, прокрутка до Y=320, закрытие. check.mjs прошёл, 189 + 5 тестов, 0 ошибок типов.

### Донат и Roblox Funnels · 14.12.2026

Профиль prototype. Область — серверные покупки, цены, воронки, запись Update Log. Рубрика code/design/feel получена через mem.mjs с копией карточки в .tools и фактическим путём проекта. Подробные результаты в [verification.md](../docs/verification.md).

- [x] RBX-03. Состояние воронок на сервере, чистая логика отделена от AnalyticsService. Контракты Net и четыре теста Funnels.spec проверяют команды, порядок, повтор, отмену и срок действия.
- [x] RBX-04. check.mjs проверил SHA-256 и маршруты ProfileStore. Тестовые чеки изолированы от профиля игрока.
- [x] RBX-05. StyLua, Selene, Rojo, 193 + 5 тестов, ноль ошибок типов. Studio MCP подтвердил ShopOpened, шесть этапов обучения и все 11 маршрутов чеков в фикстуре.
- [x] WF-01, WF-03, WF-11. Исходники и тесты на диске, временная копия стандарта в .tools. Проверены Rojo и наличие изменений в Edit и Play. Документация, проверки и backlog обновлены. Сцена не перестраивалась.
- [x] ПК. Проверены статусы цен, прокрутка магазина и журнала, раскрытие, автор и TextFits. Cloud GET подтвердил тексты и сохранение цен и статуса Off Sale.
- [ ] WF-02. Внешняя карточка привязана к прежнему пути dakem. Путь исправлен только в рабочей копии для чтения. Vault не изменялся.
- [ ] Реальное оформление, звук и визуальный отклик платной выдачи (FEEL-03), View Events и замена общих иконок яиц остаются непроверенными. Мобильный тест отложен по AGENTS.md.

Новый проект, новый UI, поставка ассетов, утилиты запуска, анимация магазина и повышение уровня (RBX-01/02, WF-04/09/10, FEEL-01/02) вне области проверки.

### Ocean Depths · невидимый барьер Kick Zone · 14.12.2026

Профиль prototype, область — коллизия у полосы удара World2 и запись журнала. Для context и accept старый путь карточки Ball сопоставлен с текущей папкой только в памяти. [Лог Studio и проверок](../docs/verification.md).

- [x] WF-11, WORLD-01. Rojo доставил изменения в Edit. Одна невидимая деталь с PartRole=Collision, без дубликатов при повторном применении, 375 попаданий из 375 в Play.
- [x] RBX-05. Ходьба, прыжок и полёт мяча проверены в Studio. Проверка барьера на копии распознаёт удаление и повторное создание. check.mjs прошёл, 193 + 5 тестов.
- [x] WF-03, BALLUI-06. В журнале v0.18.2 проверены запись, автор и вклад, TextFits, раскрытие, сворачивание, прокрутка и закрытие на ПК.
- [ ] Общая проверка VerifyWorldLayout.run. В TrainingArea обнаружены посторонние детали без PartRole, перечислены в docs/verification.md.

### Силуэты над яйцами · 14.12.2026 · prototype

Область — клиентский показ двух наборов и запись журнала. По mem.mjs accept (62 пункта до отбора, путь карточки dakem → USER сопоставлен в памяти, без записи в Vault). Остальные домены и проверка подключения Vault не оценивались.

- [x] WF-11. Rojo, исходники обоих контроллеров и журнала в Edit, результат в Play.
- [x] RBX-05. check.mjs, 193 + 5 тестов, 0 ошибок типов. В Play на 10 моделях проверены форма, чёрная заливка, размер, отсутствие физики, очистка и скрытие при взгляде сверху.
- [x] Отделение от скорлупы и видимое ядро на двух стендах — [Sun](../output/egg-silhouettes-play/Sun.png), [Pearl](../output/egg-silhouettes-play/Pearl.png).
- [x] Update Log на ПК, существующее окно и аватар, раскрытие и сворачивание, TextFits, прокрутка, закрытие.
- [x] WF-03. Поведение описано в docs/monetization.md, тесты — в docs/verification.md.

## 2026-12-14 — Звуковой эскиз открытия яиц, профиль prototype

Область проверки — монтаж на двух записях. Исходная игровая сцена и код остались без изменений.

- [x] В исходном видео 11-18-40 FFmpeg astats подтвердил тишину в обоих каналах за все 25,1 с. Звуки эскиза синтезированы отдельно.
- [x] FEEL-03 в монтаже BALL. По кадрам и звуку проверены пять толчков, разлом боковых яиц на 4,41 с, центрального на 6,43 с, остановка силуэта на 8,11 с и аккорд Solar Seraph на 8,38 с. Использован фрагмент ball-egg-hatching.mp4 от 08.12 начиная с 2,73 с.
- [x] Проверены экспорт и воспроизведение. BALL длится 9,67 с при −19 LUFS и пике −2,1 dBTP, Reference длится 14,50 с при −18 LUFS и пике −1,9 dBTP. Отдельно прослушан короткий повтор 1,22 с. В архиве 16 WAV.
- [ ] Воспроизведение новой дорожки в Studio Play не проверено. Это эскиз для прослушивания, звуки в игру не подключены.

## 2026-12-14 — Forms и Mutations перед яйцами, профиль prototype

Карточка BALL в SecondBrain привязана к прежнему пути. Контекст и пункты проверки сверены вручную по карточке и правилам.

- [x] WORLD-01/02. В Edit и Play проверена опора шести оснований, по 936 точек на диск. До края дорожки остаётся около 1,15 studs. Осмотр сбоку и повторный вызов install без дублей. Старые модели вне Workspace.
- [x] WORLD-04/06. Подход к яйцам, вид с обратной стороны, разворот подписей и питомцев. Слева Forms, справа Mutations. Сундук Free и дорожки сохранили свои места.
- [x] FEEL-03. В Play проверены смена трёх пар, переход от силуэта к цвету, движение стрелок и спирали, вспышки и частицы. Записи по мирам — [Football City](../output/pet-workshop-path-play/football-city.mp4), [Ocean Depths](../output/pet-workshop-path-play/ocean-depths.mp4), [Orbital Station](../output/pet-workshop-path-play/orbital-station.mp4).
- [x] В Play сработали обе подсказки в каждом мире. В первом проверены окна Craft и Spin, во втором и третьем после DEV-телепорта проверены соответствующие вкладки Forms и Mutations.
- [x] Update Log на ПК. Запись workshop-path-previews открывается и сворачивается, TextFits и Avatar.IsLoaded вернули true, прокрутка до 480 и закрытие проверены.
- [x] WF-03. Обновлён docs/pet-workshop.md. node RojoTest/tools/check.mjs завершён успешно, 193 теста Lune и 5 проверок анализатора, сборка и типы без ошибок.
- [ ] Не проверены расход ресурсов на реальном профиле и отклик подиумов на фактическую успешную или неудачную попытку крафта.

## 2026-12-14 — Звук из записи 11-36-28, профиль prototype

- [x] WF-04. В Assets/UI/Pets/hatch-sfx сохранены исходные интервалы и один OGG. На декодированной дорожке проверены все семь звуков, 48 кГц, 6,00 с, без перегрузки.
- [x] RBX-05. Проверены 14 комбинаций ранга и числа яиц через HatchSequence.spec, 194 теста Lune прошли.
- [x] WF-11. Через Studio MCP сверены размеры пяти модулей с диском. В Play проверены резервный звук, группа громкости и очистка. Подробности в docs/verification.md.
- [x] FEEL-03. Аудио 88763618551254 загружено и проверено в Studio Play на кадрах раскрытия. См. итоговую проверку звука ниже.
- [x] Сверка с основной анимацией Solar Crown. Для Sun Lion записаны реальная сцена и события Play, по расписанию Lune собран и прослушан отдельный монтаж. Три хруста, разделение половин и появление имени совпадают с движениями. В тесте всех семи рангов подтверждена исходная скорость звуков.

## 2026-12-14 — Внешний вид форм питомцев, профиль prototype

Карточка Second Brain содержит старый путь. Проверки выбраны вручную по правилам проекта и VFX.

- [x] WF-11. До правки Play показывал Diamond:nil на DawnChick и отказ CreateEditableMeshAsync для Diamond и Golden. После правки на сохранённом спутнике найдены FormOutline и FormHalo.
- [x] FX-01/03/04. В Play на ПК сопоставлены обычный питомец, Golden, Diamond и Rainbow. Проверены [DawnChick](../output/pet-forms-play/followers.jpg), [BloomFox](../output/pet-forms-play/fox.jpg) и [портреты трёх видов](../output/pet-forms-play/portraits.jpg) через игровой PetView.
- [x] VerifyPetFormLooks в Play. Для 64 шаблонов проверено 192 варианта спутников, 192 портрета и 192 сочетания со Storm. Движение отключается через Effects Off, обводка сохраняется, оригиналы не перекрашены.
- [x] Update Log на ПК. Проверены раскрытие и сворачивание pet-form-looks, аватар, TextFits, прокрутка до 300 и закрытие.
- [x] node RojoTest/tools/check.mjs. 194 теста Lune и 5 проверок анализатора, сборка и проверка типов без ошибок.
- [ ] Фактический крафт с расходованием питомцев и повторное выпадение формы на профиле не проверялись.

## Палитра по записи · 14.12.2026

Профиль prototype, только изменение цветов. Выборка из `mem.mjs accept` для Ball.
В локальном SecondBrain карточка указывает на старый каталог dakem. При чтении
AGENTS.md использован текущий путь USER. Vault не изменялся.

- [x] UI-03. [54 цвета](palette.html) сопоставлены с HEX в Shared.Palette, все встречаются в игре. Проверены обработчики копирования с имитацией clipboard и [описание ролей](../docs/ui-style.md).
- [x] WORLD-06, BALLW-05, в пределах смены цвета. На ПК сохранена шахматка и читаются дорожки, стойки и зона удара в [городе](../output/palette-play/City.jpg), [океане](../output/palette-play/Ocean.jpg) и [на орбите](../output/palette-play/Orbit.jpg). Исходное размещение и размер деталей не менялись.
- [x] UI-01, UI-03. [Шесть точек шкалы удара](../output/palette-play/Power.jpg) сверены с ColorSequence. [Инвентарь](../output/palette-play/Pets.jpg) проверен с питомцами и иконками.
- [x] BALLUI-06. [Журнал](../output/palette-play/Log.jpg) проверен с раскрытием, аватаром, автором, прокруткой, сворачиванием и закрытием. Порядок верхних кнопок и арт сохранены.
- [x] RBX-05. Сборка, StyLua, Selene, Lune 194/194, Node 5/5 и анализ типов без ошибок. Последний алгоритм для дополнительных оттенков проверен на 1294 записях цветов в памяти через Studio MCP.
- [x] WF-03. Результаты и ограничения внесены в docs/verification.md, оставшаяся проверка указана в docs/backlog.md.
- [ ] WF-11. Основная палитра и журнал подтверждены в Edit и Play. Полный повторный запуск после последней коррекции вторичных оттенков и небольших элементов UI не выполнен, поскольку Studio занята другим сеансом Play.

6 из 7 проверок по задаче. Мобильное тестирование исключено по AGENTS.md.

## 2026-12-14 · Glitched Dragon · prototype

Объём проверки — [лист концепта с двумя ракурсами](../Assets/Pets/PremiumEggReferences/GlitchedDragon/glitched-dragon.png). Профиль SecondBrain prototype, применимые к статичному эскизу пункты.

- [x] UI-01. Сравнение с Glacier Dragon и Rift Wyrm по [рендерам проекта](../Assets/Pets/PremiumEggReferences/GlitchedDragon/README.md) — один куб, короткие лапки, светлая маска, парные рога и крылья.
- [x] FX-01. Цифровой сбой виден по ступенчатым кромкам, оторванному кончику рога и пикселям даже без названия.
- [x] В профиль виден розовый глаз со стороны разрезанного рога. Силуэт обеих деталей согласован с основным ракурсом.
- [ ] FX-03 и FX-04. Цвет на светлом игровом фоне и чёткость в движении требуют будущей модели в Play. По статичному листу не оценивались.

## 2026-12-14 — Тряска и трещины при открытии яйца, профиль prototype

- [x] FEEL-03. В записи Play для Sun Lion три удара совпадают с движением скорлупы. В `HatchSequence.spec.luau` проверены моменты наклона, вспышки, сохранения трещин и остановки при разломе для семи редкостей.
- [x] FX-03 и FX-04. На светлом фоне Solar Crown по кадрам проверены контраст линий, рост ветвей и чистый силуэт питомца после разлома.
- [x] WF-11. В [журнале проверок](../docs/verification.md) приведены измерения подготовки фона, времени кадров одиночного и тройного показа, проверка Update Log и результаты тестов.
- [x] FEEL-03. Приватный банк 88763618551254 прошёл модерацию. В записи Play при сравнении с исходным OGG подтверждено совпадение всех трёх хрустов и раскола. Подробности в [журнале проверок](../docs/verification.md).
- [x] FEEL-03. В одиночном и тройном открытии и быстром повторе подтверждены события Played с ненулевой громкостью. Используется только звук из записи.
- [x] WF-11. В чистом клиенте после синхронизации одна папка HatchSoundStandby, все девять регионов загружены и молчат в покое. Проверка проекта прошла.

## 2026-12-14 — Glitched Dragon и донатные яйца, профиль prototype

- [x] UI-01. В Play на ПК у [Gilded Sun Vault](../Assets/Pets/PremiumEggReferences/GlitchedDragon/GildedSunVault-play.jpg) пять цветных портретов, 100%, цена и кнопка. После отхода вывеска возвращается. Отдельно проверены четыре панели с данными Marketplace и выбор товара на тестовых кнопках.
- [x] FX-01, FX-03. На [кадре из Play](../Assets/Pets/PremiumEggReferences/GlitchedDragon/GlitchedDragon-play.jpg) различимы глаза, края крыльев и парящий кончик рога. На копии модели подтверждены цикл 2,4 с, смещение рога и сброс ауры при Effects Off.
- [x] RBX-05. На клиенте у частей дракона отключены коллизии, касания и запросы. Повтор тестового чека каждого из четырёх товаров не дублирует награды.
- [x] WF-11. Результаты проверок кода, журнала и ограничений зафиксированы в [журнале проверок](../docs/verification.md).
- [ ] Физический подход к остальным трём стендам, покупка через E и системное окно оплаты не проверены. Продажа отключена. Телефон отложен до подготовки релиза.

## 2026-12-14 — Три видеореференса прокрутки, prototype

Только автономные макеты. Карточка BALL в Second Brain указывает прежний путь, правила сверены вручную.

- [x] UI-06. На [колесе](../output/workshop-spin-concepts/01-mutation-wheel-check.jpg) секторы и рисунки двигаются вместе. Суммарная ширина 55 / 28 / 12 / 4,5 / 0,5 процента соответствует Balance.Mutations.
- [x] FEEL-03. На [шкале](../output/workshop-spin-concepts/02-upgrade-dial-check.jpg) три обычных питомца дают 60 процентов успеха. Видны перелёт за границу и обратный ход. На [ленте](../output/workshop-spin-concepts/03-mutation-reel-check.jpg) после паузы Wind сменяется Storm.
- [x] Все три файла декодированы FFmpeg. В каждом 444 кадра 1280×720 при 60 кадрах/с и звук AAC 48 кГц, длительность 7,40 с. Пики от −5,2 до −5,1 dB.
- [ ] Встраивание в игру и проверка прокрутки в Play не входили в запрос на референсы.

## 2026-12-14 — Плавность при открытии яиц, профиль prototype

- [x] FEEL-03. В Play зарегистрированы звуки хруста, раскола и награды для семи редкостей. Наклон непрерывен на звуковых событиях, темп проверен тестами от 15 до 144 Гц.
- [x] FX-01, FX-02. На записи Solar Crown видны наклоны, трещины, разделение половин и появление питомца. Проверены одиночное и тройное открытие.
- [x] FX-03, FX-04. На светлом фоне видны края трещин и контур скорлупы. При раскрытии Sun Lion и Solar Seraph на записи Play нет прямоугольных подложек.
- [x] WF-11. Через Studio MCP сверены десять модулей после синхронизации, серверные шансы и ручная карта не менялись. [Замеры до и после](../docs/verification.md) и 201 тест.
- [ ] Постоянные 60 FPS у захвата Studio не подтверждены. В разных сеансах даже в покое отмечены 15 и 60 FPS.

## 2026-12-14 — Круговые рулетки Pet Workshop, prototype

- [x] UI-06, FEEL-03. Сопоставлены движение по часовой стрелке и длинное торможение на 3–8,5 с записи пользователя. Записи ПК в Play — [Forms](../output/workshop-wheels-play/forms.mp4) и [Mutations](../output/workshop-wheels-play/mutation.mp4). На тестовых данных проверены 60% успеха, раскрытие Rainbow и Cosmic, поворот объёмной модели.
- [x] Effects Off. Fail при трёх питомцах остановился на 316,22° в красной зоне. Frost показал цветной портрет без движущихся частиц. Проверены открытие и закрытие журнала, раскрытие и сворачивание, аватар, TextFits и прокрутка до 480.
- [x] WF-11. node RojoTest/tools/check.mjs прошёл, 196 тестов Lune и 5 проверок анализатора, типы без ошибок.
- [ ] Точное покадровое совпадение с сайтом не подтверждено. Тестовые исходы задавались отдельно от профиля без списания питомцев.

### 2026-12-14 — Pet Workshop, точные сектора и витрина
- [x] UI-06, FEEL-03. [Шесть тестовых прокрутов в Play на ПК](../output/workshop-wheels-play/spins.mp4). Обычная остановка, недокрут и возврат после перелёта. Относительные углы для трёх Normal по данным клиента — Golden 211,182°, Fail 260,173°, Diamond 214,790°, Rainbow 215,901°. Все внутри своих интервалов.
- [x] У пяти наград менялся поворот 3D-модели между 6,7 и 8,4 с. Effects Off на Rainbow — поза постоянна, частиц RewardFacet нет.
- [x] Update Log открылся и закрылся, карточка раскрылась и свернулась, TextFits и Avatar.IsLoaded истинны, прокрутка до 480.
- [x] WF-11. node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка и типы прошли.
- [ ] Частоты на живых профилях не измерялись. В двух фрагментах записи исходы заданы для демонстрации, профиль не расходуется.

### 2026-12-14 — Pet Workshop, плавное торможение без реверса
- [x] FEEL-03. [Три прокрута в Play](../output/workshop-wheels-play/smooth.mp4) с заданными исходами на временной клиентской копии. Golden 5,67 с, Storm 6,01 с, Rainbow 6,17 с. Обратных шагов 0 из 637 измерений RenderStepped. За последнюю секунду пройдено около 14,6°, 13,9° и 9,5°.
- [x] UI-06. На записи видны деления, стрелка с кристаллом и статус до остановки, затем название и 3D-приз. Обновлённые модули в Edit совпали со снимком Rojo. После перезапуска Play клиент получил оба изменения. Журнал открывается и закрывается, карточка раскрывается и сворачивается, TextFits и IsLoaded истинны, прокрутка до 480.
- [x] WF-11. node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, типы без ошибок.
- [ ] Автоматический профиль prototype недоступен из-за прежнего пути в карточке SecondBrain. Проверки выше выполнены отдельно.

### 2026-12-14 — жемчужные колёса, капсула и Cosmic
- [x] UI-06, FEEL-03. [Запись Play, 41,8 с](../output/workshop-wheels-play/opal.mp4). Golden и Rainbow для Forms, Frost и Cosmic для Mutations. Видны жемчужный обод, салатовая стрелка, подсветка шансов, нейтральная капсула до результата и парящий 3D-приз. В конце золотое кольцо проходит за моделью, звёзды отображаются без шрифтовых символов.
- [x] По 390, 377, 391 и 391 замеру углов в клиенте. Ни одного обратного шага. Модель меняла поворот после каждого выигрыша. Остановки Forms на 151,737° и 215,908° относительно начала шкалы. Результаты для двух записей заданы тестом без изменения профиля.
- [x] Update Log в Play — открытие и закрытие, раскрытие и сворачивание, аватар и TextFits, прокрутка до 480. Сверены исходники Rojo и Studio. WF-11 — node RojoTest/tools/check.mjs, 196 тестов Lune, 5 проверок анализатора, типы без ошибок.
- [ ] Профиль prototype не подключён из-за старого пути в карточке SecondBrain. Использована ручная проверка в Play.

### 2026-12-14 — равномерная раскладка сил
- [x] UI-06. [Кадр](../output/workshop-wheels-play/dial.png) и [два прокрута](../output/workshop-wheels-play/mutation-dial.mp4). В Play проверены 12 центров в локальных координатах колеса. Отклонение от шагов 30° менее 0,000006°, отклонение радиуса от 100 менее 0,000008. Направление каждого значка внутри своего сектора. Суммы секторов по типам 55, 28, 12, 4,5 и 0,5 процента.
- [x] FEEL-03. Тестовые Frost и Cosmic в Play без списания питомцев. 785 замеров без обратного хода. Журнал на ПК открылся и закрылся, карточка раскрылась и свернулась, текст поместился, аватар загружен, прокрутка до 480.
- [x] WF-11. node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка и типы прошли. Снимок Rojo проверен в Studio.
- [ ] Автоматический профиль prototype не подключён из-за прежнего пути в карточке. Выполнены ручные проверки.

### 2026-12-15 — эффекты витрины питомца
- [x] UI-06, FEEL-03. [Крупные планы всех восьми наград в Play на ПК](../output/workshop-wheels-play/prize-showcase.mp4), [кадры](../output/workshop-wheels-play/showcase.jpg). Отдельно проверены облака и потоки Wind, снег Frost, угли Flame, молнии Storm, орбита Cosmic, монеты Golden, кристаллы Diamond и ленты Rainbow. До остановки видна нейтральная капсула. После выпадения поза каждой модели меняется. Результаты заданы на тестовых данных.
- [x] Effects Off на Diamond — неподвижный питомец, фон сохранён, RewardFacet отсутствует. Update Log 0.18.3 открылся и закрылся, карточка раскрылась и свернулась, аватар загрузился, TextFits истина, прокрутка до 480.
- [x] WF-11. Снимок Rojo проверен в Studio. node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка и типы прошли.
- [ ] Профиль prototype не подключён из-за старого пути в карточке SecondBrain. Проверено вручную в Play.

### 2026-12-15 — вращающийся диск Pet Workshop
- [x] UI-06. [Кадр](../output/workshop-wheels-play/sky-preview.png) и [запись Play на ПК](../output/workshop-wheels-play/sky-wheel.mp4). Фон с облаками, перламутровый обод, символы на секторах, неподвижная верхняя стрелка, подсветка ODDS, капсула и Continue. Центры символов сдвигаются от узких границ для зазора.
- [x] FEEL-03. В записи результаты заданы на тестовых данных. Угол под стрелкой Wind 221,029°, Golden 52,304°, Rainbow 215,903°, Cosmic 0,815° внутри своих интервалов. 1565 замеров без реверса и без поворота стрелки. После остановки питомцы вращаются. На отдельном тестовом инвентаре нажатия вызвали FusePets и MutatePet, видна смена угла у обоих дисков, Continue вернул выбор.
- [x] WF-11. Снимок Rojo проверен в Studio. Проверены открытие и закрытие журнала, раскрытие и сворачивание пункта, TextFits, аватар и прокрутка до 480. node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка и типы прошли.
- [ ] Профиль prototype не подключён из-за старого пути в карточке SecondBrain. Визуальная проверка выполнена в Play. Пиксельное совпадение с иллюстрациями не заявляется.

### 2026-12-15 — сигнал неудачного апгрейда
- [x] FEEL-03. Изолированная мастерская на ПК в Play со снимком Rojo. Три события Played через 0,051, 0,170 и 0,315 с от тестового результата. На всех трёх IsLoaded=true, исходный клип 0,118 с. Скорости 1,12 / 0,89 / 0,667, громкость 0,19 / 0,16 / 0,13.
- [x] При звуке 0 новых стартов нет. Golden использует прежний 91735091370012. Панель журнала проверена на открытие, закрытие, раскрытие и сворачивание, аватар и TextFits, прокрутку до 480. Временная копия удалена, исходная Play-сессия оставлена запущенной.
- [x] WF-11. node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка и типы прошли.
- [ ] Профиль prototype не подключён из-за старого пути в карточке. Проверены события и параметры воспроизведения, субъективная оценка звучания не проводилась.

## 2026-12-15 — портреты мутаций в Pet Workshop

- [x] Studio MCP, Play на ПК, временная копия окна из исходников с 12 тестовыми питомцами. В кадре Honey Bee с Wind, Frost, Flame, Storm, Cosmic, Sky Pegasus, Dawn Chick и обычный Sun Lion. Цветовые плашки и знаки различимы.
- [x] Выбор Storm Honey Bee через Select_4. На кадре зелёный контур, крупный портрет с молниями и Current: Storm.
- [x] UpdateLogView в тестовой панели. Пункт раскрыт и свёрнут, TextFits для заголовка, подробностей и MMA_AMM19, прокрутка до 320. Временный ScreenGui удалён.
- [x] node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка, линтер и типы прошли.
- [ ] mem.mjs accept --profile prototype не нашёл привязку проекта. Полная оболочка журнала и все сочетания форм с мутациями отдельно не проверены.

## 2026-12-15 — полные облики мутаций

- [x] Studio MCP, Play на ПК. output/Workshop-ElementalPets.jpg показывает пять вариантов Dawn Chick, Honey Bee и Sky Pegasus без карточек. На Ocean Bubble Jelly проверен разворот креплений.
- [x] output/Workshop-InventoryFrost.jpg — тестовый InventoryPages.Pets, набор из 8 питомцев. FrostSkin присутствует в Pet_1 и PetDetailSurface. Для снимка отключены HUD, blur и AlwaysOnTop тестовой плоскости. Временные окна удалены, HUD и blur включены.
- [x] Проверка клонов в Play. 47 шаблонов × 5 мутаций для обычного портрета и Rainbow follower. По 235 сборок с объёмными глазами, проверкой неизменности TextureID исходника и FormOutline у спутника.
- [x] Тестовый UpdateLogView открыт и закрыт, раскрытие и сворачивание пункта, TextFits описания и автора MMA_AMM19, прокрутка до 320.
- [x] node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка, линтер и типы прошли.
- [ ] mem.mjs accept не определил проект. Визуально не проверены все 235 сочетаний, Play использовал свежие копии модулей без перезапуска текущей сессии.

## 2026-12-15 — оформление карточек мутаций и форм

- [x] ПК, Studio Play, тестовая копия InventoryPages.Pets. output/Workshop-VariantCards.jpg — пять мутаций, Golden, Diamond, Rainbow и большая Frost с отдельной редкостью. Для кадра скрывались HUD, blur и AlwaysOnTop тестовой плоскости. Временная панель удалена.
- [x] Проверка React-элементов в Play — 15 сочетаний сохраняют фон мутации и внутренний градиент формы. Отдельных снимков каждой комбинации нет.
- [x] UpdateLogView — открытие и закрытие тестовой панели, раскрытие и сворачивание пункта, TextFits для описания и автора MMA_AMM19, прокрутка до 320.
- [x] node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка, линтер и типы прошли.
- [ ] Профиль prototype не подключён. Отдельного визуального прогона мастерской в этой итерации не было.

## 2026-12-15 — постоянные эффекты карточек питомцев

- [x] Studio MCP, Play на ПК, временные копии InventoryPages и PetWorkshop. Запись output/LivePetCards.mp4, 6,265 с, 95 кадров, 0 пропусков по манифесту. На тестовой сетке пять мутаций и три улучшения, большая карточка Frost. Для захвата временно менялись HUD, blur и AlwaysOnTop тестового портала.
- [x] Play, мастерская. При смене settings.effects true → false → true за 0,31 с координата снежинки и высота разряда соответственно менялись → оставались постоянными → менялись.
- [x] UpdateLogView, ПК — открытие, раскрытие и сворачивание пункта, TextFits для описания и автора MMA_AMM19, прокрутка до 320, закрытие. Временные панели удалены.
- [x] node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка, линтер и типы прошли.
- [ ] Профиль prototype не подключён. Отдельное профилирование производительности не выполнялось.

## 2026-12-15 — эффекты мутаций у экипированных питомцев

- [x] Studio MCP, Play после синхронизации, output/LivePetFollowers.mp4 — 10,641 с, 317 кадров, без пропусков по манифесту. Две тестовые тройки PetFollowers за локальной копией аватара в лобби. Профиль игрока не менялся.
- [x] 14 и 16 активных компонентов эффектов в двух составах. При Effects Off и отсутствии корня — 0, после восстановления включены, при снятии всех питомцев папка пуста. Отдельно проверены все пять мутаций с Rainbow на Grove Guardian, сохранение FormHalo и выключение исходных языков пламени.
- [x] Тестовые объекты удалены, камера Custom, HUD включён, три исходных спутника. UpdateLogView — открытие, раскрытие и сворачивание пункта, TextFits для описания и автора MMA_AMM19, прокрутка до 320, закрытие.
- [x] node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка, линтер и типы прошли.
- [ ] mem.mjs accept не определил проект. Визуально не проверены все сочетания видов питомцев и форм.

## 2026-12-15 — Unequip и названия улучшений

- [x] Studio MCP, Play на ПК после синхронизации. Нажатия на карточке Diamond Dawn Chick переключили Unequip → Equip → Unequip, число спутников 3 → 2 → 3.
- [x] output/PetNameShimmer.mp4, 10,39 с, 303 кадра. Тестовые Diamond, Golden и Rainbow в сетке и на выбранной карточке. Для каждой формы TextFits и изменение текста за 410 мс подтверждены. При отключении эффектов Rainbow статичен. Камера и HUD восстановлены.
- [x] UpdateLogView в тестовом окне на ПК. Раскрытие и сворачивание, текст и автор MMA_AMM19 помещаются, прокрутка до 320, окно удалено.
- [x] node RojoTest/tools/check.mjs — 196 тестов Lune, 5 проверок анализатора, сборка, линтер и типы прошли.
- [ ] Отдельный кадр мастерской не проверен. mem.mjs accept не определил проект.

## 2026-12-15 — неподвижные вывески мастерской

- [x] Studio MCP, Play в World1. Камера прошла 180° вокруг стендов, 796 сравнений. CFrame четырёх табличек неизменен, максимальное изменение LookVector питомцев равно 0. Кадры со стороны спавна и яиц, output/FixedWorkshopStands.mp4.
- [x] Камера и интерфейс восстановлены. UpdateLogView на ПК открыт и закрыт, пункт раскрыт и свёрнут, TextFits для описания и автора MMA_AMM19, прокрутка до 320.
- [x] node RojoTest/tools/check.mjs прошёл, включая 196 тестов Lune и проверку типов.
- [ ] Другие миры отдельно не просмотрены. mem.mjs accept не определил проект.

## 2026-12-15 — надписи по дуге борта

- [x] Studio MCP, World1, Play на ПК. Все 28 граней входят в Drum, минимальное заглубление боковых кромок по радиусу 0,118 студов. Ракурсы сбоку и сверху в output/CurvedWorkshopRims.mp4.
- [x] Камера Custom и HUD восстановлены. Тестовое окно журнала открыто и закрыто, пункт раскрыт и свёрнут, автор и описание помещаются, прокрутка до 320.
- [x] node RojoTest/tools/check.mjs прошёл, включая типы и сборку.
- [ ] Ocean и Orbital визуально не проверены. mem.mjs accept не определил проект.

## 2026-12-15 — индивидуальные стили и мордочки

- [x] Studio MCP, World1, Play. В output/WorkshopPetStyles.mp4 цикл из пяти мутаций и трёх форм, 4–6 активных компонентов на модель. Убраны чёрные силуэты.
- [x] У 8 образов Bloom Fox совпали PetStyleSeed и VariantKey в сетке и на карточке. В output/BloomFoxCards.mp4 есть пропуски кадров при захвате. Для двух Diamond Frost Dawn Chick с разными UID получены разные значения стиля.
- [x] Крупные планы Bloom Fox и сравнение Storm для Shadow Kitten, Sun Lion, Aurora Lynx, Acorn Squirrel и Clover Bunny. Проверены центры мордочек и расположение глаз.
- [x] Изолированная копия стенда в Play, тестовый результат AutumnCat → Pet_BloomFox, Diamond + Storm. Стиль 879204868 как у того же экземпляра в инвентаре, 9 → 0 → 9 активных компонентов при переключении Effects. Профиль не использовался для улучшения.
- [x] UpdateLogView на ПК открыт и закрыт, пункт раскрыт и свёрнут, TextFits для описания и автора, прокрутка до 320. node RojoTest/tools/check.mjs прошёл, включая 196 тестов и проверку типов.
- [ ] Все сочетания моделей и мутаций во всех мирах не отсмотрены. mem.mjs accept не определил проект.

## 2026-12-15 — звуки колёс мастерской

- [x] Три Audio ID в WorkshopAudio одобрены Roblox. Play, IsLoaded для всех трёх, длительности 4,493 / 1,800 / 2,182 с. Проверено на ПК с изолированной PreviewPetWorkshop.
- [x] output/WorkshopWheelAudio.mp4, 22,746 с, аудиодорожка 48 кГц. Storm — вращение 6,018 с, звук 6,019 с, затем фанфары. Fail — 6,042 и 6,046 с, затем сигнал проигрыша. Наложений нет. При отключённых эффектах Golden без вращения с фанфарами.
- [x] node RojoTest/tools/check.mjs — 198 тестов, 5 проверок анализатора, сборка и типы. Все исходы проверены тестом выбора звука. UpdateLogView открыт и закрыт, пункт раскрыт и свёрнут, автор и описание помещаются, прокрутка до 320.
- [ ] mem.mjs accept не определил проект. В опубликованной игре не проверялось.

## 2026-12-15 — Pet Teams & Collection

- [x] node RojoTest/tools/check.mjs прошёл. 203 теста, 5 проверок анализатора, сборка Rojo, 0 ошибок типов. PetProgress.spec проверяет пороги уровней, лимит, защиту, загрузку профиля, все пять синергий, устаревшие замены, сетевые аргументы и одноразовые награды.
- [x] Studio Play на ПК, изолированное окно 728×432. На кадре Rainbow Honey Bee Lv 25, XP 4/54, ×8.316, две звезды, Frost 3/3 и потеря Frost при замене. Клики отправили в тестовый обработчик PetLock 4 false и ReplacePet 4 1.
- [x] Pet Index в Play. Переход на Ocean Depths и возврат, силуэты, 25/42, активные 25% и 50%, заблокированные 75% и 100%. Обработчик получил ClaimPetIndex 25.
- [x] Play с тремя Storm. Две связи меняют ширину между двумя кадрами, три знака ранга, один LEVEL UP. После смены одной мутации на Wind связи удалены.
- [x] UpdateLogView смонтирован и закрыт, пункт раскрыт и свёрнут, TextFits для описания и автора, прокрутка до 320. После удаления тестового UI нет ошибок клиента.
- [ ] mem.mjs accept не определил проект без карточки 03_Games. Сквозная проверка от удара до перезахода в сохранённый профиль не проводилась.

## 2026-12-15 — Perfect Kicks & Pet Teams

- [x] node RojoTest/tools/check.mjs — 205 тестов, 5 проверок анализатора, сборка и 0 ошибок типов. StrikeStyle.spec проверяет пороги, сброс, автоудары, приоритет стихии.
- [x] Studio Play на ПК, локальная проверка пяти стихий. В StrikeWake соответственно 24, 7, 16, 42 и 46 дочерних объектов с учётом вложений для Frost, Flame, Storm, Wind, Cosmic с разными сериями. Отключение эффекта удаляет контейнер каждой стихии.
- [x] output/CosmicStrike.mp4 — фрагмент тестового полёта с заданной серией ×10 и Cosmic. Проверены вспышка, надпись, полёт, отскоки, воронка, анимация NEW BEST и загрузка басового звука. После возврата StrikeWake удалён, клиент без ошибок.
- [x] UpdateLogView смонтирован и закрыт, perfect-strikes раскрыт и свёрнут, TextFits для описания и автора MMA_AMM19, прокрутка до 320.
- [ ] mem.mjs accept не определил проект без карточки 03_Games. Серию из десяти ручных ударов в обычном игровом сеансе не воспроизводил.

## 2026-12-15 — усиленная анимация тройки

- [x] Studio Play на ПК, изолированное превью output/MutationTrios.mp4, 14,7 с. Для Frost, Flame, Wind, Storm, Cosmic при 3/3 включены 18 сегментов колец у питомцев и 6 у мяча. При 2/3 каждый раз 0 и 0. После удаления превью StrikeWake отсутствует, ошибок клиента нет.
- [x] В UpdateLogView проверены открытие и закрытие, раскрытие и сворачивание perfect-strikes, TextFits для описания и автора, прокрутка до 320.
- [x] node RojoTest/tools/check.mjs — 205 тестов, 5 проверок анализатора, сборка Rojo, 0 ошибок типов.
- [ ] mem.mjs accept не определил проект без карточки 03_Games. На видео мяч зафиксирован для сравнения стихий, полёт с реальным профилем не проверялся.

## 2026-12-15 — оптимизация полёта

- [x] Studio Play ПК. Изолированный FlightVisuals.start над Ocean Depths, тестовый мяч World1, Storm 3/3, Perfect ×2, серия 5, 540 studs за 4,5 с. Два запуска до и после. Между приоритетами рендера 200 и 202 медиана на кадрах контакта до 3,01 / 3,51 мс, после 0,85 / 0,57 мс. Это время участка кадра, не весь кадр. Медиана интервала кадров в этих сеансах около 66,7 мс, в покое 66,3 мс. Стриминг реального серверного удара не проверялся.
- [x] В Play VerifyTrailEffects — 542 проверки, 11 трейлов. VerifyImpactEffects обновлён под размеры частиц, FrostSpike и RainbowStar, 100 проверок, две поверхности. После теста в Workspace нет ImpactRing, PitchImpact, StrikeWake, мяча полёта и BallEffectBurst. Камера Custom.
- [x] node RojoTest/tools/check.mjs — 204 теста, 5 проверок анализатора, сборка, 0 ошибок типов. FlightPace.spec проверяет равномерный ход при 15/30/60/144 кадрах в секунду и время семи касаний. UpdateLogView открыт и закрыт, perfect-strikes раскрыт и свёрнут, TextFits для автора и описания, прокрутка до 320.
- [ ] mem.mjs accept не определил проект без карточки 03_Games.

## 2026-12-15 · Egg portraits
- [x] Studio Play ПК, изолированные компоненты Solar Crown и Kelp Egg. В output/EggGlow.mp4 видны пять цветных портретов и четыре 3D-модели. Проверены углы Rays в обоих окнах, рост 114→117 и 65→69 градусов, Chance остаётся 0.
- [x] node RojoTest/tools/check.mjs — 204 теста, 5 проверок анализатора, сборка и 0 ошибок типов.
- [x] UpdateLogView на ПК, прокрутка до 332, TextFits заголовка, описания и автора.
- [ ] Раскрытие, сворачивание и закрытие журнала не подтверждены до отключения Studio. mem.mjs accept не нашёл карточку проекта.
- [x] Повторная проверка в Play на ПК. Solar Crown, BrightRays — прозрачность лучей 0,02, угол 29,25° → 38,25° за 0,3 с, Chance 0°. UpdateLogView открыт, прокрутка до 332, раскрытие и сворачивание workshop-mutation-cards, TextFits заголовка, описания и автора, закрытие. node RojoTest/tools/check.mjs прошёл.

## 2026-12-16 · Egg hatching · prototype

The installed memory helper reported no game card for this checkout. This checklist covers the local project requirements.

- [x] Studio Play on PC, Epic Forest at 4.74 s. The shell opens along the boundaries of its 3D fragments.
- [x] Triple Frost with Legendary at 6.14 s. The wider viewport keeps the rising pieces inside the frame.
- [x] Live triple Forest with Epic. Fragments appeared around 1.30 s and result controls unlocked around 7.51 s.
- [x] HatchSequence tests cover monotonic time, rarity-dependent slowdown and cues from 15 to 144 FPS.
- [x] Desktop UpdateLogView in an isolated scrolling frame. Checked the author, text fit, expansion, collapse and scrolling.
- [ ] Full HUD opening and closing of the update log was blocked by the offline reward window. No reward was claimed.
- [ ] The classic fallback reference suite was not run in Studio.

### Follow-up · White fissures and Legendary reveal
- [x] Studio Play video Epic-Legendary-v2.mp4 shows a short central fissure branching across Forest and Frost. The lit paths use the egg surface depth. Fragment boundaries are independent of those paths.
- [x] Frost Legendary replay shows a centered color reveal, outward launch and no partial face. Controls unlocked after 9.30 s. Forest Epic took 7.50 s.
- [x] HatchSequence growth test covers tiers 1–7. All 206 Lune tests and check.mjs passed.

### Physical shell seams · supersedes the separate illuminated paths
- [x] Studio MCP capture wob-27132000015, Forest Epic and Frost Legendary. Light is visible in openings between separating parts. No drawn branches remain.
- [x] Client inspection of all 14 HatchVisuals. Checked the same instances before separation and 0.32 s after launch. Forest 59/59 parts moved, Frost 65/65. All 14 prepared successfully.
- [x] Physical cracks can narrow in projection as Epic turns. The interior stays inside the egg.

### Constant shell colors and reveal previews
- [x] Tested 14 HatchVisuals on the Studio client. For every moving part, Color remained identical from the first split through the launch. The nine multicolor union models use the neutral MeshPart tint returned by FragmentAsync. Five orbital models retain their authored tints.
- [x] Reviewed Forest and Frost on desktop in captures 00023–00025. White seams have less contrast against the Frost highlights.
- [x] Three alternative pet motions were recorded only in Play. MP4 exports verified with audio, 1440 × 900. No alternative was selected for the runtime.
- [x] 206 Lune tests and check.mjs passed. The project's Rojo build supplied only the three hatch modules and UpdateLog to Studio because the full plugin sync also proposed unrelated asset replacements.

### Eclipse · selected reveal
- [x] Studio Play PC recording wob-27132000028, Epic Moon Owl and Legendary Glacier Dragon. Checked silhouette contrast, contracting rings, color restoration, readable titles and result controls at 7.47 s / 9.20 s. No edits to shell materials or cuts.
- [x] Isolated desktop HatchStage previews. Rare had zero effects. Triple Epic at 5.92 / 6.52 s and Legendary at 6.55 / 7.44 s had one lead effect with pet tint 0b0b0b then ffffff. No orbit remained at 9.37 s or in reduced motion.
- [x] Isolated desktop log view opened, expanded, collapsed, scrolled and closed. Checked shortened summary, contributor and description with TextFits. Confirmed MMA_AMM19 in Play.
- [x] 207 Lune tests including timing and reward sound checks. check.mjs passed, zero type errors. Selected modules from the Rojo build verified against Studio.
- [ ] No new game card was available from the local acceptance helper. No full HUD log navigation in this pass.

## 2026-12-16 · Rolling hatch odds

- [x] Desktop Studio HatchStage with CollectorUI sibling ordering, Glacier Dragon. See output/hatch-counter/Roll70.jpg and Gold100.jpg for carry, scale, silhouette and final value.
- [x] Play before the digit styling pass. One counter for triple Epic and Legendary, none for reduced motion or guaranteed. Legendary reached 100 and cleared. Playing voices included CountTick (up to 2.284x), CountHit (1.335x) and Reward.
- [x] Isolated desktop UpdateLogView, confirmed MMA_AMM19 in Play, checked details expansion, TextFits, avatar, collapse, scroll and removal before final wording adjustment.
- [x] 208 Lune tests including timeline continuity, one shared reveal marker and result reachability. Project check passed.
- [ ] No SecondBrain game card available. Full HUD navigation and listening comparison against the source audio were not tested.

## 2026-12-17 · Tap to Hatch · desktop prototype
- [x] Rojo HTTP 200. Synced the five modules from the Rojo build through Studio MCP. Checked client MMA_AMM19 (11792184677).
- [x] Isolated HatchStage in Play using Frost pet definitions, no currency spent. Idle held COMMON 55%. One tap revealed Snow Pup. Four taps reached LEGENDARY and the fifth revealed Glacier Dragon, 1 in 100. Played events included Press, Crack2, Spin, Split and Reward.
- [x] Triple test with tiers 2, 4, 3. Snowy Penguin appeared while the counter showed Rare. Final frame showed three names, odds, NEW and boosts with Aurora Lynx in the centre.
- [x] Remount, reduced motion immediate result, unmount and absence of the test GUI and HatchCinematicsSound after cleanup.
- [x] UpdateLogView isolated desktop mount, expand, author, TextFits, collapse (1610 to 1480), scroll to 800, remove.
- [x] node RojoTest/tools/check.mjs passed, 210 Lune tests and clean type check.
- [ ] No SecondBrain card. No actual purchase or server repeat transaction, full HUD navigation, controller or listening test.
