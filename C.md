# Phase C · Night crossing and the glacier lakes

This update keeps the seven-stamp route, B profiles, Bhairavnath, shop economy and free rescue. The two western lake paths are optional. The geography, altitude and hazards are fictional game design. There are no paid prompts. Kedar Dome and Kedarnath Peak are separate planned expeditions.

## Install in the same place

1. Stop Play with Shift+F5, disconnect the Rojo plugin, save a separate backup of the place and stop the old server with Ctrl+C. Place backups do not back up Roblox DataStores.
2. In your existing Git clone, run `git pull --ff-only && bash serve.sh`. Check your remote if the project has a different name. A ZIP extraction will not update through Git.
3. In Studio Edit mode reconnect Rojo at `127.0.0.1:34872`. Review the sync for 17 server scripts and 5 client scripts. Keep Workspace.StreamingEnabled on. Test on a copy and leave the YatraManualTerrain attribute absent or false. Manual terrain mode skips the new basins and water.
4. Save the test place and press F5. Look for `[Yatra C] Field journal, weather and lake trails ready` followed by `[Yatra] Snow basin complete 1330`. The earlier market messages are expected. Rojo syncs source. Play generates the terrain, lake water, stairs, bridge, stalls, shrine and prompts. Stop removes that runtime scene.
5. Use an unpublished copy or set the Workspace boolean YatraLocalOnly to true for a local playtest. For persistent Studio testing, use a separate published private test experience with Studio API access enabled and YatraLocalOnly absent or false. Look for **Studio saved**. See [B setup](B.md#choose-a-test-mode) and [Roblox data stores](https://create.roblox.com/docs/cloud-services/data-stores).

## Two-minute inspection

| Studio Admin | What to check |
| --- | --- |
| Asha | Start at Rambara, use the help booth and sprint. She follows your footsteps. Slow down or wait briefly for her. Ring the orange beacon at 9.9 km and meet Tara after the Linchauli gate. |
| Night | Jump to Linchauli. Toggle the torch with F or Bag. Check the lamp trail, battery and campfire. |
| Slide | Landslide below Rambara. Wait at the sign or pass on the left. The right lane can cost 17 HP. |
| Avalanche | Snow slide below Base Camp. The right lane stays clear. The left lane can cost 24 HP. |
| Chora | Walk out on the first left path to Chorabari Tal. Check the shelter, blue ice and camera tripod. |
| Vasuki | Walk out on the second left path to Vasuki Tal. Cross the ice bridge at a walk. Check the viewpoint and free return. |
| Fog / Rain / Snow / Clear | Override the server front for 30 seconds. On lower terrain Snow turns to fog. At high altitude Rain produces a blizzard. |
| Ridge / Top / Resume | Check Bhairavnath, the main temple and the original checkpoint. Resume leaves the unsaved admin travel copy. |

These are shortcuts for inspection. Admin travel uses a temporary copy. Weather overrides affect the test server. For a real save test, walk the route on a normal profile.

## Normal trek and acceptance checks

1. At Gaurikund visit the small shrine and spring behind spawn. Use the sign on the left before registering to cycle Standard, Night and Hardcore. Register to lock in a mode. The harder choices keep all free rescues. Night covers the whole trail. Hardcore adds quicker battery drain, exhaustion and chill. Standard has a night section between Linchauli and the approach to Base Camp.
2. Get the free pack. Press J or tap Bag → Journal. Check the next weather front, battery, rescue stage and postcards. P still opens the passport. Lower storms bring rain and thunder. The same front can bring a blizzard above Linchauli. The HUD warns before changes. A raincoat helps in rain, a jacket in cold, and a danda on slippery ground.
3. Use the tripod at the waterfall and later at Base Camp. Expect 25 and 35 coins respectively on the first visit. The journal stores illustrated postcards. Journal → Photo → Take photo requests a separate Roblox screenshot of the current view. The player chooses whether to save it. A capture failure leaves all progression intact. No gallery reading, upload or sharing is requested. [CaptureService](https://create.roblox.com/docs/reference/engine/classes/CaptureService)
4. Collect the wrappers at Bheembali, Rambara and Linchauli for 90 coins once per profile. Check that the wrappers disappear only for their collector. Asha's optional three-stop rescue awards 120 coins once per trek. Her follow animation is local and cosmetic. The server checks quest order, distance, pace and rewards.
5. Test both new hazard lanes. Each wave warns for six seconds, lasts three seconds and can hit once. Late arrivals with insufficient warning and unregistered visitors are protected. Cold, falls and thirst can still trigger the free checkpoint rescue. A fire restores heat, stamina and torch charge. Rest with the torch off at a checkpoint to recharge. Check depleted batteries switch off the lamp.
6. Finish the main trek with darshan. Facing the main temple, take either left gate for the lakes. The original right gate leads to Bhairavnath. Stop by a lake shelter and use Passport → Back to checkpoint. Check the respawn, save status and rejoin at the same shelter. Finish at the tripod and use the free return sign or walk back. Check the 70-coin Chorabari and 100-coin Vasuki rewards only apply once. Both are independent of the seven main stamps.
7. Use Trek Again. Check your postcard collection, completed clean-up, wallet, equipment and mode win counts remain. Asha, the lake checkpoint and selected difficulty reset. Test a phone emulator, two players at different elevations, a save and rejoin, and red Output errors.

## Save compatibility and rollback

The existing Studio and live stores keep their original names and independent profiles. The data payload now writes version 2. A valid B version 1 profile loads with defaults for new fields. The next successful save upgrades it. Unknown and malformed versions are rejected. Run a private test first and avoid mixing old and new servers during rollout. B cannot load upgraded profiles. For a visual rollback disconnect Rojo, reopen the backup and serve a separate checkout created with `git worktree add --detach ../Yatra-B fe2bac20f622c4e04354913c87044e08bf4cdfd2`. Use YatraLocalOnly in that old Studio copy. Keep the C reader for any service handling upgraded saves.

## Rojo script map

| Source | Exact Studio location | Type | Role |
| --- | --- | --- | --- |
| src/server/Trail.server.luau | ServerScriptService/Trail | Script | Server integration, survival and travel |
| src/server/Field.luau | ServerScriptService/Field | ModuleScript | New encounters, modes and rewards |
| src/server/Climate.luau | ServerScriptService/Climate | ModuleScript | New forecast, night, charge and exposure |
| src/server/Slides.luau | ServerScriptService/Slides | ModuleScript | New shared hazard warnings and motion |
| src/server/Lakes.luau | ServerScriptService/Lakes | ModuleScript | New lake geometry and checkpoint logic |
| src/server/Highlands.luau | ServerScriptService/Highlands | ModuleScript | New scenery and world prompts |
| src/server/Summit.luau | ServerScriptService/Summit | ModuleScript | Western gates and terrain integration |
| src/server/Progress.luau | ServerScriptService/Progress | ModuleScript | Profile compatibility and replay |
| src/server/TrailVillages.luau | ServerScriptService/TrailVillages | ModuleScript | Asha model template |
| src/client/HUD.client.luau | StarterPlayer/StarterPlayerScripts/HUD | LocalScript | Controls, warnings, mode and progress |
| src/client/MarketLife.client.luau | StarterPlayer/StarterPlayerScripts/MarketLife | LocalScript | Personal escort animation |
| src/client/Journal.luau | StarterPlayer/StarterPlayerScripts/Journal | ModuleScript | New journal, postcards and optional camera |
| src/client/Sky.luau | StarterPlayer/StarterPlayerScripts/Sky | ModuleScript | New altitude-specific lighting and weather |

The remaining nine mappings are unchanged from [B](B.md#rojo-script-map). No manual script placement is required. From the repository root run all four offline suites with the following command.

```bash
for suite in tests/*.spec.lua; do texlua "$suite" || exit 1; done
```

Offline tests exercise rules and simulated storage. Studio is required to verify movement, streaming, replication, real persistence, camera support and frame rate.
