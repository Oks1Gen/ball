# Robux purchases

Universe **10770268214**, place **106456161057435**. Created 5 November 2026,
connected and verified locally on 6 November (Europe/Moscow).

**All 7 passes and 11 products are OFF SALE pending publication of their handlers.**
The code is synced through Rojo. The old published build has no configured IDs.
Publish the verified authored place before enabling sales. AGENTS.md requires a
separate explicit publishing instruction. Do not publish the standalone Rojo
build over the authored map.

## Catalog

The three Skill pack keys retain their original names for compatibility.
On 14 December 2026 the Roblox names and descriptions were reconciled with
the new amounts. The three lightning icons contain no amounts. Premium Egg,
Gilded Sun Vault and Moonwake Pearl now list their current guaranteed pets.

Runtime source: RojoTest/src/shared/CommerceCatalog.luau.
Cloud readback: Creator Dashboard or Open Cloud creator listings for this universe.
Prices below are base prices. The client reads current Roblox prices, including
personal discounts, from GetProductInfoAsync. Managed and regional pricing were
left disabled. Off-sale items can omit PriceInRobux; this is a valid Off Sale
state, not a failed request or a reason to display a guessed price.

| Key | Type | ID | Base Robux | Reward |
| --- | --- | --- | ---: | --- |
| AutoThrow | Game Pass | 2070553162 | 25 | Permanent Auto Kick; also earnable for 2,500 Wins |
| DoubleSkill | Game Pass | 2070002509 | 5 | Permanent 2x earned Skill |
| DoubleWins | Game Pass | 2067146709 | 59 | Permanent 2x kick Wins |
| StarterPack | Game Pass | 2071564747 | 99 | 10,000 Wins once and permanent DoubleSkill |
| Skill10M | Developer Product | 3728591695 | 25 | 500,000 Skill |
| Skill100M | Developer Product | 3728591727 | 95 | 1,000,000 Skill |
| Skill1B | Developer Product | 3728591755 | 185 | 2,000,000 Skill |
| SkipRebirth | Developer Product | 3728591793 | 49 | One rebirth without the Skill requirement |
| AdminEgg | Developer Product | 3728591825 | 175 | Guaranteed Glitched Dragon ×25 and Royal Medusa ×8 |
| TrainingBoost67 | Developer Product | 3728591855 | 5 | One complete training kick at x67 |
| TrainingBoost69 | Developer Product | 3728591889 | 5 | One complete training kick at x69 |
| TrainingBoost144 | Developer Product | 3728591926 | 9 | One complete training kick at x144 |

The eight repeatable IDs are the current API productId values, confirmed through
GetDeveloperProductsAsync and GetProductInfoAsync. Do not substitute the legacy
DeveloperProductId/TargetId fields.

## Premium training lanes and eggs

The following offers appear in the in-game Shop and at their stands. Their
Roblox IDs and base prices were verified on 10 December 2026 and are recorded
in `premiumListings` in `CommerceCatalog.luau`. All six listings are Off Sale.

| Key | Type | World | Roblox ID | Base Robux | Reward |
| --- | --- | --- | ---: | ---: | --- |
| GlitchArcade | Game Pass | Football City | 2116776908 | 199 | Glitch Arcade with a fixed ×24 Skill multiplier |
| CandyConveyor | Game Pass | Ocean Depths | 2117784858 | 299 | Candy Conveyor with a fixed ×64 Skill multiplier |
| GravityRift | Game Pass | Orbital Station | 2117136851 | 399 | Gravity Rift lane and 25% more training Skill on that lane |
| GildedSunVault | Developer Product | Football City | 3742482093 | 59 | Ember Panda, Dawn Stag, Forge Rhino, Solar Cobra and Zenith Peacock |
| MoonwakePearl | Developer Product | Ocean Depths | 3742482258 | 79 | Lunar Seal, Prism Betta, Bloom Anemone, Glacier Hammerhead and Opal Sea Angel |
| Eclipse | Developer Product | Orbital Station | 3742482285 | 99 | Umbra Fennec and Pulsar Beetle |

Only Gravity Rift scales from the best regular lane unlocked in its world.
The previous ×64 tier remains available on lane six at its prior progression
requirement. Every pet listed for an egg is guaranteed. All three eggs use the
paid-pet reservation path if the player's inventory is full.

On the Gilded Sun Vault and Moonwake Pearl stands, the open shell shows one
black silhouette above the lid per cycle. `PremiumEggPet` uses only a local
copy of the body mesh, with a depth-tested rim. The core stays visible.
From steep angles and beyond 55 studs the preview disappears. The signs
still list the full guaranteed sets. This preview does not select a reward.

## Checkout and fulfillment

- Action Product(key, optional "Shop") is an intent. Gameplay/Commerce validates the key, rate
  limits requests and checks pass ownership. Effect PurchasePrompt({ key, token }) tells
  that player's client to open the correct native checkout.
- Client Modules/MarketplaceCatalog retrieves prices and opens
  PromptGamePassPurchase or PromptProductPurchase. Prompt-finished events only
  release its local checkout lock; they never fulfill Developer Products.
- Gameplay/Commerce requires GetPassOwnershipAsync(player, passId).Owned after profile
  load and on a successful pass-purchase event. Trial access alone grants no permanent perk. Failed
  ownership checks retry and are never cached as false.
- Core/PassRewards writes Starter Pack's Wins and passGrants.StarterPack
  synchronously into the same ProfileStore progress table. Its permanent
  DoubleSkill uses the same boolean perk as the separate pass and never stacks.
  Flat Skill purchases and gifts are not multiplied.
- The single ProcessReceipt callback serializes processing per player. Missing
  players, unknown IDs, failed saves and archive errors defer the receipt.
  Developer Products alone are routed to receipt rewards.
- The grant and PurchaseId persist together in ProfileStore before the
  independent archive is written. Its durable marker survives archive failure,
  so retries cannot duplicate the reward. Old boolean archive entries remain
  supported. New records store player/product IDs, actual receipt Robux and time.
- The Shop's Premium Egg uses the existing repeatable `AdminEgg` product.
  New receipts include Glitched Dragon and Royal Medusa. Each undelivered
  pet stays reserved across rejoining if storage fills. Old reservations
  still deliver their Glitched Dragon. Boost charges survive rejoining and
  are spent by a complete training kick. Paid rebirth waits for an active kick.
- Donate totals use actual Developer Product CurrencySpent. Pass ownership does
  not expose historical paid prices, so restoring a pass does not invent spending
  from its base or personalized list price.

## Wins eggs and player policy

Starter Pack makes Wins purchasable with Robux. The server queries
PolicyService.GetPolicyInfoForPlayerAsync with retries. Egg purchases wait until
the result is known. Restricted players see only the first configured pet at
100%, and the server grants it deterministically for the existing Wins price.
Other players see the complete normal pool and numeric odds. Guaranteed regional
reveals show only the delivered pet. Football City's fifth stand sells Solar
Crown Egg for Wins through the same policy gate. Glitched Dragon is a separate
guaranteed offer in the Shop and at Ocean Depths' Jelly Egg stand.
The separately authorized Studio admin hatch is a development path.

## Reset Progress

The confirmed Dev-panel reset clears progress, donated, all perks, paid training
charges and pending paid pets. Settings, receipt markers and the one-time
Starter Pack fulfillment record remain. This prevents a delayed receipt or
restored ownership from granting previously delivered currency again.

Reset is blocked during receipt fulfillment. Old ownership requests are
invalidated by purchaseGeneration. Roblox account ownership cannot be revoked by
resetting game data: owned passes restore on next join or a later ownership check.
Starter Pack's permanent perk restores, but its 10,000 Wins do not repeat.

## Roblox funnels

The server adapter in Gameplay/Funnels sends AnalyticsService events in live
servers. Studio prints `[Ball funnels]` instead. FunnelTracker keeps transient
state outside saved progress and snapshots. No client command grants a purchase.

| Funnel | Steps in order | Unit |
| --- | --- | --- |
| Onboarding | ProfileReady → TrainingGoal → ManualKick → BallEquipped → EggHatched → PetEquipped | First ProfileStore session starting at stage 0. No load-time measurement or replay of saved progress. |
| RobuxShop | ShopOpened → OfferSelected → PurchaseGranted | One opening, throttled to one per two seconds. First eligible selection and first grant per visit. A selection must occur within ten minutes of opening. |
| RobuxCheckout | OfferRequested → PromptRequested → PurchaseGranted | One server-accepted intent, including direct buttons and stands. Field 01 is the catalog key, field 02 is Shop, Direct or Stand. |

ShopOpened is a client UI signal. CheckoutPrompt echoes the server GUID and
whether the native call returned without an error. It cannot prove the dialog
rendered. A cancellation discards that attempt. An unavailable offer can stop
at OfferRequested. A pass requires confirmed permanent ownership. A product
requires a matching same-place receipt and confirmed profile save. Retries,
restores and external grants do not start a funnel. Only the current attempt
is matched, for up to 180 seconds. A reconnect or slow receipt can lose attribution
without losing rewards. Roblox receipts do not carry the local checkout GUID.

After authorized publication, inspect Analytics → Funnel → View Events in
Creator Dashboard. Compare step 1 cohorts for the same sale status. Test two
visits, cancellation, and a separate authorized purchase before interpreting
conversion. See [Roblox funnel events](https://create.roblox.com/docs/production/analytics/funnel-events).

## Verification and deployment

- 14 December 2026 readback: 7 passes and 11 products match the IDs, base
  prices and OFF SALE state. The three world eggs share a placeholder icon.
- Engine readback: all 18 IDs resolved in Studio.
- PC Play: pass ownership and player policy loaded; existing passes restored.
  Shop opened, scrolled through all offers, displayed Owned/Off Sale and closed.
- Project gate: 193 Lune tests, formatting, Selene, Rojo build, require routes,
  ProfileStore integrity and Luau types pass.
- 71 isolated server checks cover all products, repeated receipts, failed
  profile saves, archive read/write failures, full pet storage and paid rebirth
  interruption. Nine further isolated checks cover reset, rollback, receipt
  locking and stale ownership requests. No real profile writes or paid tests.
- Native successful/cancelled checkout and real paid receipts remain untested
  while offers are off sale. After separately authorized publication, enable
  sales, rejoin, check live prices and test cancellation. A real paid test needs
  an explicit purchase/budget instruction. Public access is a separate setting.

References: [passes](https://create.roblox.com/docs/production/monetization/passes),
[developer products](https://create.roblox.com/docs/production/monetization/developer-products),
[MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService).
