# Phase E — Outfitters

> Archived setup. For the current build, follow [Geography.md](Geography.md). Do not reuse a C-Massif bake.


## Try the build

Stop Play, save a backup and sync the latest main with Rojo. Terrain and the C-Massif bake stay unchanged. Look for [Yatra E] in Output. Sales start disabled. The free kit and coin unlocks work without Roblox product IDs.

1. Register at Gaurikund. Open the kit counter, choose Basic and equip it. Reopen it and switch between Kits and Styles. The search box filters the current tab.
2. Select a locked card. A coin unlock takes a second confirmation. Insufficient coins should leave your balance intact. For test funds use an isolated Studio admin preview at the Dome outfitters. Preview progress does not save. To verify actual persistence, earn coins on a staging profile with saving enabled.
3. Unlock a style, equip it, switch kits, then rejoin. The saved style should return. Equip the same style again to remove it. One style can be worn at a time. Tools show on the danda or ice axe. Tent colours are personal, on Dome flysheets. VIP changes appearance only.
4. In two clients, register, form a party and stand within 12 studs. Give a hungry teammate a hot meal. It costs 35 earned coins, restores up to 45 food and 20 warmth, and cannot revive anyone. No pass or Robux is transferred.
5. Check narrow mobile layout, search and tab switching while prices load. Walk away before confirming. No off-site grant should occur. Test duplicate taps and verify free camp recovery remains available after an ordinary fall. Fatal crevasses skip checkout.

## Creator Dashboard

Use the intended published experience at https://create.roblox.com/dashboard/creations. Create permanent passes in Monetization → Passes and repeatable products in Monetization → Developer Products. Use that experience's pass and product IDs, never image IDs. Supply original icons and check sale status. These are proposed base prices. Live cards request the current Roblox price on the client.

| CommerceConfig key | Offer | Robux | Earned coins |
|---|---|---:|---:|
| No pass | Basic yellow | Free | Free |
| passes[2] | Red Expedition | 80 | 1600 |
| passes[3] | Black Summit | 149 | 3000 |
| passes[4] | Green Explorer | 39 | 780 |
| passes[5] | Blue Alpine | 59 | 1180 |
| passes[6] | White Glacier | 109 | 2180 |
| passes[7] | Buransh pack | 49 | 980 |
| passes[8] | Tamba tool grips and Copper danda | 39 | Pass only (previous ownership retained) |
| passes[9] | Glacier Mist shell | 79 | 1580 |
| passes[10] | Summit Club VIP | 299 | — |
| recoveryProduct | One last-footing credit | 16 | — |
| products[1], [2], [3] | Optional creator support | 10, 50, 100 | — |

Use distinct IDs in src/server/CommerceConfig.luau. Leave unavailable entries at 0. Start in a separate staging experience with its own IDs. Set enabled=true only after reviewing the mappings. Sync and publish to staging. Actual purchases can spend real Robux. Test cancellation, confirmation, delayed ownership, rejoin, repeated receipts and outages before enabling production. A recovery quote other than exactly 16 is hidden. Support funds development only. No temple or charity receives these purchases. Darshan and all routes remain free.

Disable new prompts with enabled=false while retaining IDs for existing ownership and pending receipts. Never reassign a recovery product. Retired support IDs go in retiredProducts. Keep the single existing ProcessReceipt callback. Protect saved profiles by retaining Phase E's optional fields when rolling back. Older builds may reject newer saved profiles.

## Studio script map

| Location | Type | Purpose |
|---|---|---|
| ServerScriptService.Trail | Script | Counter distance, coin confirmation, equip and access checks |
| ServerScriptService.CommerceConfig | ModuleScript | Sales switch and ID mapping |
| ServerScriptService.Commerce | ModuleScript | Pass ownership, prices, coin unlocks and existing receipt handling |
| ServerScriptService.Progress | ModuleScript | Optional cosmetic ownership and preferred style |
| ServerScriptService.Outfit and ServerScriptService.Alpine | ModuleScripts | Gear appearance and tagged tent panels |
| ServerScriptService.Party | ModuleScript | Gift validation |
| StarterPlayer.StarterPlayerScripts.HUD | LocalScript | Store, previews and personal tent colours |
| StarterPlayer.StarterPlayerScripts.PartyPanel | LocalScript | Meal gift button |

References: https://create.roblox.com/docs/production/monetization/passes and https://create.roblox.com/docs/production/monetization/developer-products
