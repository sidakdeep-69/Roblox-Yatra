# Phase B and B2 · Passport, saves and Bhairavnath

This build preserves the A2.3 route, shops, clothing, survival rules, deliveries, bridge, ice and rockfall. It adds a seven-stop passport, two optional discoveries, a daily coin gift, four achievements and a playable ridge. No Robux requests, ads or paid gates are in this build.

## Update the same place

1. Stop Play with Shift+F5, disconnect Rojo and save a backup of the place as a separate file. Keep the original and the backup apart. Stop the previous Rojo server with Ctrl+C in its terminal.
2. From the existing Git clone containing `default.project.json`, run the following commands. Stop on a conflict and preserve local edits. An old extracted ZIP has no Git history.

```bash
git pull --ff-only && bash serve.sh
```

3. In Edit mode, connect Plugins → Rojo to `127.0.0.1:34872`. Review the sync against the list below. Leave Workspace.StreamingEnabled on. Keep the Workspace attribute YatraManualTerrain absent or false for the generated mountain. If the place contains hand-built terrain, test on a copy. Manual mode skips terrain generation, including the ridge cut.
4. Save a test copy and press F5. Expect `[Yatra B] Passport and Bhairavnath ready` and eventually `[Yatra] Snow basin complete 1330`. Rojo delivers scripts. The server generates terrain, the opening in the boundary, stairs, trail flags, shelter and shrine during Play. The client builds the passport. No terrain import, toolbox model or command-bar installer is needed.
5. To roll back, disconnect Rojo, stop the server and reopen the backup. From the updated clone run `git worktree add --detach ../Yatra-A23 7ac5e5a1f51903d2e16057603e004eac05e8ba3d` and serve that separate checkout. A place backup does not include DataStore records. A2.3 does not read B profiles.

## Choose a test mode

- For a quick visual check, use an unpublished copy or set the Workspace boolean attribute YatraLocalOnly to true in Studio. The passport says **Local test • unsaved**. Claims, gear and stamps reset after Stop. Simulated players with nonpositive user IDs also use this mode.
- For a real save test, publish a separate private **experience** for testing. In that test experience only, open File → Experience Settings → Security, enable **Enable Studio Access to API Services** and save. Leave YatraLocalOnly absent or false. Use F5 with your own account. Wait for **Studio saved** in the passport. If Studio cannot access storage it can fall back to local mode. Inspect Output and check the status before relying on saves.
- Studio and Roblox clients use different stores, even within one experience. Test rejoins using the same account, experience and mode. Do not enable Studio API access on the live experience. [Roblox data store guidance](https://create.roblox.com/docs/cloud-services/data-stores)
- Studio Admin travel, including T, runs on a temporary copy marked **Admin preview • unsaved**. Admin → Resume restores the original checkpoint and items. Rain, Cold and Rescue simulate conditions in the currently selected run. Travel controls are absent outside Studio.

## Acceptance tests

1. **Start and claim.** On a fresh profile, press P or tap Bag → Passport. Claim the gift twice. The wallet should go from 250 to 300 once. Register at the first shop on the left. Expect 1/7 and First Steps. Collect the free kit, buy one water for 15 and a raincoat for 120. Expect 165 coins with the coat on.
2. **First rejoin.** Walk to the waterfall lookout, read the note and use the Jungle Chatti stamp desk on the left before crossing. Expect 2/7. Wait for Studio saved, stop and press F5. Check the spawn, coins, bottle, gear, stamp and disabled gift. Admin travel cannot be used for this test.
3. **Journey.** Repair the rope, take Meena’s parcel, deliver to Hari and report to Dr Tara for Seva. Walk through the Bheembali, Rambara, Linchauli and Base Camp gates in sequence. The passport should read 6/7. The server checks intermediate trail sections. If you missed one, use Passport → Back to checkpoint and follow the marked path again.
4. **Final stamp.** Walk through the Kedarnath gate and take darshan inside the hall. Expect 7/7, Homecoming and one completion. A second darshan must leave the completion count unchanged. Unregistered exploration and darshan are free but do not award a completed trek.
5. **Optional route.** Visit Bhim Shila behind the hall. Facing the temple from the entrance, leave through the right wall by the ridge sign. Climb to the tea shelter, stop for chai and check for the halfway notice. Use Back to checkpoint or rejoin after saving. Expect the shelter spawn. Continue to the shrine and interact to collect Bhairavnath and Explorer. Use the free return by the upper sign or descend on foot. For a quick visual inspection only, use Admin → Ridge, then Resume.
6. **Replay.** Use Trek Again in the courtyard. Expect 0/7 this run, the previous best, memories, achievements, completed trek count, coins and remaining gear. Registration, repair, parcel, current stamps and checkpoints reset. Check the gift stays claimed. Rejoin once more.
7. **Device checks.** Repeat the passport and return controls on a small phone emulator. With two test players, check separate gifts, purchases, checkpoints and rescue. Send the open passport, the halfway shelter and red Output errors if anything looks wrong.

## What persists

The server uses `Yatra_Studio_v1` or `Yatra_Live_v1` with key `p_<UserId>`. Profile schema 1 retains the current checkpoint and branch, quest flags, provisions, worn gear, coins, highest stamp album, discoveries, achievement flags, completion count and last gift day. Gift reset is midnight UTC (05:30 India). Timed challenges, health, stamina, food and water meters reset on rejoin. Your position resumes at a checkpoint. A2.3 had no persistent profile to migrate.

An UpdateAsync session token expires after 150 seconds. The server refreshes it every 45 seconds, groups changes between writes and retries transient errors up to four attempts. It attempts a final release on leave and shutdown. If a live profile is busy, invalid or unavailable, joining fails safely. After an interrupted session allow the lock to expire before retrying. A failed or pending save can lose recent changes during an outage. The receipts field is reserved for a later phase.

First Steps, Seva, Homecoming and Explorer work inside the passport. For Roblox account badges, create enabled badges in the correct experience, replace the four zeros in BadgeIds with their numeric IDs, sync and publish. The server checks awards after a successful save or on the next join outside Studio. [Roblox BadgeService](https://create.roblox.com/docs/reference/engine/classes/BadgeService)

## Rojo script map

| Source | Studio location | Type | Change |
|---|---|---|---|
| src/server/Trail.server.luau | ServerScriptService/Trail | Script | Session, prompt and route integration |
| src/server/Progress.luau | ServerScriptService/Progress | ModuleScript | New schema and progression rules |
| src/server/ProfileStore.luau | ServerScriptService/ProfileStore | ModuleScript | New storage, retries and ownership |
| src/server/Sessions.luau | ServerScriptService/Sessions | ModuleScript | New join, autosave, previews and shutdown |
| src/server/BadgeIds.luau | ServerScriptService/BadgeIds | ModuleScript | New optional platform badge settings |
| src/server/Routes.luau | ServerScriptService/Routes | ModuleScript | New side trail, shelter and shrine |
| src/server/Summit.luau | ServerScriptService/Summit | ModuleScript | Ridge terrain and access |
| src/server/Trek.luau | ServerScriptService/Trek | ModuleScript | Registration and reusable kit |
| src/server/Market.luau | ServerScriptService/Market | ModuleScript | Unchanged |
| src/server/A1Environment.luau | ServerScriptService/A1Environment | ModuleScript | Unchanged |
| src/server/TrailVillages.luau | ServerScriptService/TrailVillages | ModuleScript | Unchanged |
| src/server/Outfit.luau | ServerScriptService/Outfit | ModuleScript | Unchanged |
| src/client/HUD.client.luau | StarterPlayer/StarterPlayerScripts/HUD | LocalScript | Passport, progress and Studio controls |
| src/client/Passport.luau | StarterPlayer/StarterPlayerScripts/Passport | ModuleScript | New touch and keyboard passport |
| src/client/MarketLife.client.luau | StarterPlayer/StarterPlayerScripts/MarketLife | LocalScript | Unchanged |

## Offline regression checks

Run from the repository root with Lua 5.4 or texlua. These tests use no Roblox credentials or services. They cover gameplay rules, simulated DataStore conflicts and outages, delayed writes, preview isolation and shutdown. They do not check Studio rendering, replication, controller feel or real service access.

```bash
texlua tests/Trek.spec.lua
texlua tests/Progress.spec.lua
texlua tests/Sessions.spec.lua
```
