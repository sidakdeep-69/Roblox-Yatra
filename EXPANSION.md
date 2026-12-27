# Expansion plan — pilgrimage, expeditions and revenue
Updated 28 December 2026. [B and B2](B.md) and [Phase C](C.md) are ready for Studio testing. Later expansions remain proposals. No live Robux purchases or ads are enabled.

## Core direction

Keep the original free Gaurikund–Kedarnath journey, its passport, coin economy, rescue, weather, NPCs and temple. Add voluntary side journeys and an advanced mountaineering endgame. The maps are compressed fictional interpretations, not real-world navigation or mountaineering guidance.

| Branch | Gameplay and reward |
| --- | --- |
| Gaurikund shrine and hot spring | Optional rest and refill point with journal discovery |
| Bhairavnath Temple | Stairs and narrow ridge, optional side stamp, village panorama, free return walk |
| Bhim Shila | Existing rear courtyard landmark; add discovery and a memory |
| Chorabari Tal | Rocky glacial basin, weather decision and a scenic collectible |
| Vasuki Tal | Longer high-altitude side trek, camp and supply planning |
| Kedar Dome | Fictional expedition branch from the summit town, glacier traverse, fixed ropes, two camps and summit flag |
| Kedarnath Peak | Harder optional expedition, steeper ice, exposed ridges, weather windows and a distinct summit reward |

Keep optional trails free and separate from the required story stamps. Give each one a distinct route ID, distance/altitude progress, safe checkpoints and visible direction signs. The two expedition routes should use a separate zone beyond Kedarnath courtyard. Replace Trail's global Z/X bounds with route-aware bounds before building side trails. Do not reuse the courtyard's immunity to cold, stamina drain or falls for expeditions. No automatic completion based purely on position or teleport. Provide Studio-only travel for each test route.

## Summit gear shop

Players can choose ordinary yatra gear or expedition weight/temperature/loadout tradeoffs. Proposed values, to be balanced after testing.

| Item | Coin unlock | Illustrative Robux price | Benefit |
| --- | ---: | ---: | --- |
| Standard crampons | Free on expedition tutorial | — | Makes ice route viable |
| Insulated boots | 350 | 39 | Reduced slipping and cold |
| Thermal suit | 650 | 79 | Reduced warmth loss; adds weight |
| Large expedition pack | 900 | 99 | More load capacity; weight affects stamina |
| Lightweight ice axe | 750 | 69 | Lower climbing stamina drain |
| Expedition tent | 1000 | 129 | Improved recovery in designated camp zones |

Robux can buy access sooner while coin progression offers the same functional upgrades. Free starter kit and free rescue remain available. Competitive unassisted times use standardized gear or separate leaderboards. Paid items cannot automatically finish a route, grant a spiritual benefit or bypass a required story interaction.

## Developer support boxes and Robux

At temple exits and expedition lodges, add optional boxes with a clearly labelled creator-support menu, using repeatable Developer Products at proposed prices 5, 15, 25, 50 and 100 Robux. Explain that purchases support development of the Roblox experience and are paid to the creator through Roblox, not to a physical temple or religious trust. No simulated coins, forced prompts, disguised fees, claim of blessings or special worship access. A small cosmetic supporter acknowledgement can be granted once and kept private by default. No donation leaderboard or pressure mechanics.

Keep 15/26 Robux optional revives per the approved pricing, after the free checkpoint option and receipt validation are implemented. Prices are illustrative until products exist and real pricing is read from Roblox. Before enabling, create products in Creator Dashboard, configure IDs server-side, handle receipts through one server ProcessReceipt handler and make persisted grants replay-safe by purchase ID. Receipt processing and rewards must be durable even if a server crashes or a player leaves. Unknown IDs must not be silently granted. Test duplicate receipts and retries in an isolated published test experience. All transactions require deliberate user choice and the official purchase prompt.

## Advertising

Use small designated ad locations in non-sacred areas: bazaar wall, rest lodge noticeboard, base-camp supply building. No real ads inside worship areas, on temple facades, or in hazard warnings. The default content should be useful fictional trail/rescue signage. Use official immersive ad units if the experience qualifies. Reserve slots without showing ads until eligible. If we later accept a direct sponsorship, register and disclose the integration and respect Roblox audience eligibility. Advertising Standards restrict religious content in ads, including promotion of religious practices and organizations. Do not assume we can run a paid ad promoting this religious experience; obtain platform approval before any campaign. Official banner ads inside the experience are subject to publisher and user eligibility. The game is intended for younger audiences too, so never make ad watching a condition for progression or rescue.

## Revised build order

1. B (in playtest) — persistent profile, passport, completed route flags, coins, gear ownership and future receipt ledger. Safe session loading, retry and shutdown tests. Retain A2.3 crossings and rescue.
2. B2 (in playtest) — route registry and first optional branch (Bhairavnath and Bhim Shila). Verify branch checkpoint recovery, signs, returning to the main route and session reload.
3. C (in playtest) — weather fronts, night, trail hazards, Asha, postcards and lake routes.
4. D — co-op and transport.
5. F1 — summit town and Kedar Dome expedition vertical slice, followed by harder Kedarnath Peak. Add climbing gear shop and test entirely free completion.
6. E — real Robux support products, gear, cosmetic items and optional revives using the verified persistence layer. No product IDs are invented.
7. F/G — remaining world, art, performance, seasonal events and approved ad slots. There is no fixed launch date.

Official references checked 28 December 2026:
- https://create.roblox.com/docs/production/monetization/developer-products
- https://create.roblox.com/docs/production/monetization/immersive-ads
- https://create.roblox.com/docs/production/promotion/ad-integrations
- https://en.help.roblox.com/hc/en-us/articles/13722260778260-Advertising-Standards
- https://en.help.roblox.com/hc/en-us/articles/47965051378324-Presenting-Experience-Items-and-Subscriptions
- https://www.indmount.org/IMF/kedardome2006
