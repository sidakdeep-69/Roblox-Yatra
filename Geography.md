# Cota-1 • Kedarnath valley

The terrain uses the 1,025 × 1,025 elevation grid from the supplied CotaMap model. Gaurikund is the lower end of the blue line, Kedarnath is marker 1, and the summit is on the marked high ridge. The route is an interpretation of the screenshot, with a compressed lower drainage, terraced paths, a hanging lake and two climbable pitches. It is unsuitable for navigation.

[Terrain views from the offline renderer](assets/CotaViews.jpg) show the ground and water only. Buildings, roads, vegetation, clouds and Roblox lighting are absent from this preview.

## First play

1. Stop Play. Save a backup. Use an **unbaked** place with empty Terrain and no template floor or additional spawn. A Mandakini bake is incompatible. Keep your previous place for rollback.
2. Stop the old Rojo process with Ctrl+C. Run the following commands on Linux Mint.

```bash
cd ~/YatraDev
git pull --ff-only
mkdir -p ~/Documents
cp assets/YatraValley.glb assets/YatraBazaar.glb ~/Documents/
bash serve.sh 34873
```

3. Connect Studio to 127.0.0.1 port 34873. Import each GLB separately, with Merge Meshes off and the original axes and mesh names preserved. Keep the two imported models directly in ReplicatedStorage. Workspace is also supported for valid packs, which the server moves at runtime. The two packs can look small or overlap in Edit mode. The game places the individual pieces at runtime.
4. Run [CheckRanges](tools/CheckRanges.luau) in the Edit-mode Command Bar to check the names. The expected models are **YatraValley** with Cota01–Cota39 and **YatraBazaar** with Shop01–Shop12. Keep old Mandakini models out of Workspace. Do not import the raw terrain or the individual stall and tree files on top.
5. Press F5. Look for YatraValley ready 39 and the Cota-1 summit landing, route and Kedar Dome messages. With neither GLB, the native route, chai and gola counters still work. The client attempts a lower-detail preview and leaves weather visibility unchanged if its editable mesh budget runs out. Some distant peaks may be missing in Clear weather.
6. For faster repeat starts, use Save As to make a **separate** unbaked copy. While stopped run the full contents of [BakeTerrain](tools/BakeTerrain.luau) in the Command Bar, wait for the completion line, then save that copy. On the next F5 the server should report that it skipped voxel generation. Retain the clean original for future terrain updates.

## Review in Studio

- At Gaurikund, try the tea and gola prompts, walk the registration lane and check the stall fronts, tree colors and collisions. Check the waterfall, timber crossing and first forest stop.
- From Kedarnath, check the temple court, Bhim Shila, eastern branch and west gate. Walk west to the outfitter and turn north. Check the ladder, lake edge, fixed ropes, camp respawns and return. The existing stage IDs and rewards are retained.
- Orbit at both zoom extremes at the lake, high camp and summit. Check for holes or floating surfaces. Stamp at the cairn to face down the valley. The camera turns once. The low cloud bank should obscure the temple while the flanking terrain remains visible. Test both clear weather and a storm.
- Compare cold and baked startup on PC and mobile. Check streaming and multiplayer separately. Offline tests cannot measure Studio frame time, asset permissions, physics or cloud opacity.

## Asset and source notes

The two meshes in the library for the market area supplied a textured tea stall and a compressed ice gola cart. The new bazaar pack also includes a simplified maple. Its opaque leaf clusters are reconstructed from the original leaf distribution because no leaf alpha texture was supplied. The second tree OBJ remains in the source library. Check original creator licenses and attribution for the CotaMap export and downloaded models before commercial release.

The original CotaMap GLB stays outside this checkout. For an offline rebuild, use Python with NumPy, SciPy and Pillow, a C++17 compiler, Lua 5.4, and Blender 4.3. Run from the repository root. The old atlas and perimeter entry points regenerate obsolete terrain and should be skipped.

```bash
python -B tools/cota.py ../heightmaps_20261229_162926.glb /tmp/survey.npy
python -B tools/cota_rim.py /tmp/survey.npy
texlua tools/sample.lua /tmp/field.bin
python -B tools/groves.py /tmp/field.bin
python -B tools/cota_views.py /tmp/survey.npy /tmp/field.bin /tmp/review
blender -b --python-exit-code 1 -P tools/check_cota.py -- "$PWD/assets/YatraValley.glb"
LUA=texlua bash tests/run.sh
```

For the optional market rebuild, decode assets/library/41655b2373c147868f0a3d1bc1ca00eb.glb with a Draco-capable Assimp build and export GLB 2.0 to /tmp/gola.glb. Run `blender -b --python-exit-code 1 -P tools/bazaar.py -- assets/library /tmp/gola.glb`. Keep the per-mesh bounds in Market aligned with the export if the source changes.

## Historical terrain credit

The older MandakiniRanges and MandakiniRim assets are derived from Copernicus DEM GLO-30. Keep their original credit with distributions of those assets.

[Copernicus DEM GLO-30](https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM)

produced using Copernicus WorldDEM-30 © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved.
