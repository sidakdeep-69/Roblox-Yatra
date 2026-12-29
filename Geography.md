# Mandakini-2 terrain release

If you already installed all 25 Garhwal meshes under ReplicatedStorage.MandakiniRanges, keep them. Stop Play, save a backup and sync the new code into the unbaked place. F5 should print `[Yatra Mandakini-2] Imported skyline ready • 25 tiles`. This confirms cloning, not asset permissions or visual quality. A missing or late pack gets a short replication wait, a bounded preview attempt and a recovery window. If mesh allocation fails, local haze limits the view of exposed terrain edges.

Mandakini-1 bakes must be regenerated from the unbaked backup. Do not remove the bake attribute on a place containing old voxels. The prior source version is 37734a2. Trail, station and save identifiers are unchanged.

Inspect the bend behind Gaurikund, rapids upstream of the gorge, temple side slopes, lake headwall and both sides of the summit. The revised ridges are part of the physical terrain. The existing GLB provides the farther skyline. The overview below predates the new ridge accents.

This is an original, compressed game geography. It is unsuitable for navigation. The reference screenshots guided the layout. No Google Earth mesh, imagery or elevation was extracted.

![Sixteen offline relief studies](assets/Overview.jpg)

## Safe Studio setup

1. Stop Play with Shift+F5. Save the current Studio place as a separate backup, including its Terrain. The source checkpoint is [Phase E at c9368ef](https://github.com/sidakpahuja/Roblox-Yatra/tree/c9368efc487fd34c9266f60785439e9164eed386). Git cannot restore locally edited Studio terrain.
2. Use an **unbaked copy** with an empty Terrain service, or a new place without the template floor and spawn. Remove obsolete scenery from that copy. If an old bake or manual terrain flag exists, the server stops to protect the old world. Clearing the flag alone would leave old voxels behind. The scripts never clear the whole place. Do not point both copies at production data while testing.
3. In the terminal running this project's Rojo server, press Ctrl+C once. In the project run the following commands. If another server is using 34873, choose another port in both places.

```bash
cd ~/YatraDev
git pull --ff-only
bash serve.sh 34873
```

4. Leave that terminal open. Connect the Studio Rojo plugin to 127.0.0.1 port 34873. Confirm ServerScriptService has Drainage, Garhwal and Relief and StarterPlayer → StarterPlayerScripts has Groves and CloudSea. Enable Workspace.StreamingEnabled in Properties. Save a fresh unbaked version.
5. For the full skyline, use Studio's 3D importer on [MandakiniRanges.glb](assets/MandakiniRanges.glb). Import as one model with **Merge Meshes off**, standard axes and Studs. Keep the 25 MeshParts separate, with vertex colors and their original names Garhwal01 through Garhwal25. Move the entire model from Workspace to **ReplicatedStorage** and rename that model **MandakiniRanges**. Run [CheckRanges](tools/CheckRanges.luau) in the Edit command bar. The file is deliberately imported at 1/16 scale. CloudSea restores exact world transforms and sizes. Publish the meshes under the experience owner before testing a published version. Check asset permissions and visible colors there.
6. Without the import, a lower-detail embedded grid is available if the client can allocate editable meshes. It stops on the first denied allocation. If that happens the horizon can be incomplete. It never changes gameplay collisions. Importing the pack skips all mountain EditableMesh calls. Figure and cedar renderers have separate memory requirements.
7. For fast startup, **Save As a second copy**, stay in Edit mode, then run the full [BakeTerrain](tools/BakeTerrain.luau) contents once in the command bar after syncing and reopening Studio. Wait for the Mandakini-2 bake complete message and save that copy. This writes real terrain into the place. Revert to the unbaked copy if interrupted. Rojo does not transfer these voxels. Without a bake, F5 builds the terrain each server session and stopping Play discards those voxels.
8. Press F5. Look for Mandakini-2 and either the prebuilt acknowledgement or the summit landing, route and Kedar Dome ready messages. The Phase E gameplay ready message alone does not confirm terrain is ready. Studio temporary sessions do not prove saves work on live servers.

To roll back, reopen the original place backup and sync a separate checkout of c9368ef. To try another terrain revision, start again from the clean unbaked copy. Never overwrite a shared place during this review.

## Architecture and visual review

The former opening, path-relative highlands and summit calculators disagreed about the river, slopes and height beyond the route. The old background also tiled three repeating shapes. The replacement takes an elevation field first, sets the drainage and glacial section, then cuts local walking benches into it. East is X, north is minus Z. Progress continues to use 144 main intervals of 36 studs plus the existing westward expedition distance and eight station IDs. No player data migration is required.

- References 1 and 2 informed the steep V-shaped lower catchment, eroded tributary waterfall, forest clearings and compact market shelf. Elevation, slope, water and the route exclusion zone select 2,511 hillside trees. The client pools up to 145, 330 or 530 distant crowns by detail setting. Local forest detail uses the existing cedar template when available.
- References 3 and 4 guided the river crossing, switchbacks, widening outwash plain, broad temple floor, Bhim Shila and the east branch. The channel flows down toward spawn from the moraine below the court. The game retains the original bank crossing and village order.
- References 5 and 6 guided the turn into the upper basin, climbing across the moraine, five fractured crossings, ladder, cirque lake, two fixed rope pitches, long sideways traverse, narrowing crest and 6,831 m stamp. The path is a game interpretation of the red line. It preserves the eight progression gates and both directions of travel.
- Surface normals sampled across neighboring tiles control rock, slate, ice and snow. The relief grid uses a 16-stud pitch, sampled into four-stud terrain voxels. The fixed 10,240 by 10,240 stud distant field uses 32-stud spacing in the GLB or 128 in the preview. Both share the same world coordinates. Only the cloud layer moves. The GLB has 25 tiles of 8,192 triangles each. The fallback has 12,800 triangles in total.
- Offline studies were viewed before and after integration. The first camera started underground. The first crest was too sharp. The third inspection exposed a rectangular seam at the far-field boundary. The revised blend lowers distant faces only within the playable footprint. A later check caught a high far tile and river overlap at the southern edge. These were corrected and the final sheet was rendered again.

The views use a software heightfield renderer with approximate shading, water masks, test noise and a sampled far field. They omit trees, buildings, NPCs, road parts, props, particles and UI. The full regional view includes survey outside the rendered game footprint. Small shore steps, smooth lower slopes and the narrow glacial traverse deserve particular Studio review. The sheet is not a screenshot of the game.

## Checks and release limits

The portable tests include a cell-by-cell comparison of the optimized column writer with the former material and occupancy rules. A headless run wrote 3,516 unique tiles and 25,516,544 voxel entries through a mock writer. One run reached the summit landing in 0.17 CPU seconds, route tiles in 2.74 and all terrain in 11.04. These are local texlua CPU timings with no real Roblox writes, streaming or networking. The larger footprint costs more tiles than the previous 2,869. Use the bake for production. No device FPS, real memory or join-time improvement is claimed.

Tests include 53,352 high road checks, 15,096 lower paving checks, 5,113 consecutive wet and downhill channel samples, 145 timber samples, 18,203 court checks, branch clearance, camp footprints, both ladder and wall logic, all six kit round trips, parties, purchases, saves and recovery. The stub uses synthetic noise and cannot validate Roblox physics. Blender 4.3 reimport verified 25 distinct mesh names, triangle counts, dimensions and vertex colors.

### Still required in Studio

- Test a clean F5 build and the baked copy. Compare join, teleport, render and memory behavior using a low-memory phone and a PC. Pan and zoom at Rambara, the lake and summit. Check for gaps, flat color, pop-in and background overlap. Test the no-mesh-permission case.
- Walk the full pilgrimage including timber, stone, gorge, each settlement, spring, falls, altar, east shrine and west outfitter. Check foot contact and signs. Run [StudioFloorScan](tools/StudioFloorScan.luau) in the server command bar during Play. Verify movement in both directions around the lake, both fixed lines, ladder, ice, gusts, shelters, summit stamp and descent. Test falling, camp recovery and restored stages.
- Test with two to four players, including simultaneous travel to separate zones, party supplies, rescue tasks and storms. Validate saving in a separate published test experience. Keep sales disabled during map review. No monetisation, revive, rope-sharing or save-schema changes are included.

## File map

| Location | Change |
|---|---|
| ServerScriptService → Trail (Script) | Bake protection, shared summit origin, bank-aware dressing and camps |
| ServerScriptService → Garhwal, Drainage (ModuleScripts) | New absolute elevation field and new channel table |
| ServerScriptService → Relief, Dome (ModuleScripts) | Unified surface, tile order, route geometry, crest and ice |
| ServerScriptService → A1Environment, Summit, Alpine (ModuleScripts) | Remove competing surfaces, reconnect falls and constrain debris |
| StarterPlayer → StarterPlayerScripts → MarketLife (LocalScript), Groves and CloudSea (ModuleScripts) | Pooled forest, new placement data, fixed horizon and import support |
| default.project.json | Rojo maps Drainage and Groves |
| assets | New GLB import and preview sheet |
| tools | Updated BakeTerrain, added CheckRanges, atlas.py, horizon.py, groves.py, sample.lua, views.py, lookout.cpp, check_import.py |
| tests | Updated CloudSea, Dome, Garhwal and World specs, added Geography |
| Docs | Geography.md, README, C7, D and E setup notices |
| Removed | C7-import/Divide1.obj through Divide3.obj, tools/c7_dem.py, c7_preview.py, c7_sample.lua and c7_survey.py |

## Rebuild from elevation data

Use Python with NumPy, SciPy and Pillow, Lua 5.4 with string.pack, a C++17 compiler, DejaVu Sans and optional Blender. Run from the repository root. The DEM projection is warped and compressed around measured valley lows and an authored glacial longitudinal section. The resulting elevations and directions are illustrative. The source tiles are [N30 E078](https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N30_00_E078_00_DEM/Copernicus_DSM_COG_10_N30_00_E078_00_DEM.tif) and [N30 E079](https://copernicus-dem-30m.s3.amazonaws.com/Copernicus_DSM_COG_10_N30_00_E079_00_DEM/Copernicus_DSM_COG_10_N30_00_E079_00_DEM.tif). Save them as west.tif and east.tif outside the repository. Use the same test runner version for reproducible scatter.

```bash
python -B tools/atlas.py ../west.tif ../east.tif
texlua tools/sample.lua /tmp/surface.bin
python -B tools/groves.py /tmp/surface.bin
python -B tools/horizon.py ../west.tif ../east.tif assets/MandakiniRanges.glb
python -B tools/views.py ../west.tif ../east.tif /tmp/yatra-views /tmp/surface.bin
cp /tmp/yatra-views/Overview.jpg assets/Overview.jpg
blender -b --python-exit-code 1 -P tools/check_import.py -- assets/MandakiniRanges.glb
LUA=texlua bash tests/run.sh
```

The GLB and the code grids are derivatives of Copernicus DEM GLO-30. Retain the following credit with distributions and in the experience description.
## Credit for the experience description and redistributed derivatives

[Copernicus DEM GLO-30](https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM)

produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved.
