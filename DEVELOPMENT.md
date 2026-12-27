# Historical A1.1 design review

For the live A1.2 playtest and actual script layout, see [A1.md](A1.md). A1.2 includes an opt-in preview of packing and passport play for the opening only. The following is the earlier planning snapshot.

## 1. Baseline

Reviewed GitHub main at 25543bed. Rojo maps a server Script (Trail), a server ModuleScript (A1Environment) and the client HUD LocalScript. The server builds 144 path segments and seven checkpoint gates. Gaurikund to Jungle Chatti occupies the first 24 segments. The terrain generator writes 1,330 tiles per server. The 17 km indicator scales forward Z progress. It is an artistic interpretation, with no surveyed locations or heights. District Rudraprayag describes a 17 km approach from Gaurikund and the Mandakini setting. Uttarakhand Tourism describes 16 km. The game keeps the 17 km convention.

- https://rudraprayag.gov.in/kedarnath-yatra-2/
- https://uttarakhandtourism.gov.in/destination/kedarnath

## 2. Keep and move

Preserve the stepped trail, bridge, atmospheric weather, mules, shops, sprint toggle, checkpoint recovery, Studio-only travel, local rain and thunder, and later prototype. Keep optional stamina challenges until playtests show otherwise. Move opening architecture and seating into TrailVillages. Leave terrain generation and stall geometry in A1Environment. Keep the existing server distance check and shop reward in Trail. Retain the existing HUD until A2.

## 3. Gaps

The old six solid houses gave no reason to step indoors. The shelter had a decorative tea stall, and railing blocked access. The river faded near the bridge. A1.1 replaces the six buildings, adds two forest buildings, gives the shelter seats and chai, extends the river channel and adds downstream foam. Upper floors and shopkeepers remain scenery. No animated crowd, conversation, registration, inventory or stamp is claimed. Later locations still reuse the basic visual kit. The temple and Bhim Shila need reference work in B.

## 4. Environmental and gameplay risks

Inspect long sightlines at avatar height. Check repeated silhouettes, foreground foliage, water at bends, gaps in rails, shop access, daylight and rain. Test the walk from spawn rather than skipping with Admin. The present sprint system only tracks motion and a rain multiplier. It has no pack, food meter, altitude effect or grip. Existing proximity checkpoints are session-only. The challenge rewards and kilometer readout cannot establish proof of a legitimate run. Stamps, timing and records will need validated route progress.

## 5. Technical limitations

The procedural scene uses many anchored parts. The full terrain still generates at server start. Streaming can reduce client residency, but generation and replication must be profiled on real devices. The game has no DataStore, purchase ledger or production admin system. ToggleSprint is a rate-limited server request. StudioTravel exists only in Studio. The UI reads replicated attributes. Future rewards and trades must use server-owned state and validate distance, ownership, limits and duplicate requests. Keep credentials out of the public repository.

## 6–7. Roadmap, dependencies and complexity

| Phase | Work and acceptance gate | Dependencies | Complexity |
|---|---|---|---|
| A1 | Opening look, density and rest stops. Approve ground-level screenshots and mobile performance before copying the style. | Rojo, runtime terrain, Studio sound permissions | High |
| A2 | Weight and slot limits, visible bag, food, water if useful, danda grip, slope-sensitive stamina, checkpoint and compact bottom-left HUD clear of touch controls. | Approved path, item definitions and validated actions | High |
| B | Research the remaining stages and elevations, settlement and glacier detail, Bhim Shila behind the temple and respectful free darshan. | A1 visual review and reliable landmark references | Very high |
| C | Weather, hazard warnings, collapse and free rescue, day/night, NPC memories, quests, passport stamps, seva, viewpoint collection and transport. | Route IDs, inventory and checkpoint state | Very high |
| D | Four-person parties, sharing, ledge assistance, rescue, challenge modes and records. | Solo fallback, route validation and multi-client testing | High |
| E | Persistence, badges, daily gifts, coin unlocks, cosmetics, optional revives and VIP. Test durable receipt deduplication before enabling any purchases. | Published test universe, current platform rules and configured IDs | Very high |
| F | Configurable cultural events, release moderation, animations, performance and stress testing. | Permission checks, device matrix and operational testing | High |

Keep stable IDs in A2 so C can use the same data model before E adds durable storage. All routes, story and worship remain free. No paid mechanics are enabled.

## 8. Next gate

Run A1.1 following A1.md. Capture the entry street, waterfall turnout and forest rest. Check the first and last in rain as well as clear conditions. Record device and frame rate if available. Fix visual regressions before A2. The market architecture is original and stylised. Screenshots are required to judge the result.
