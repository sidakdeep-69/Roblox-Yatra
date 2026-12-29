# Cota-2 • Kedarnath valley

The terrain uses the 1,025 × 1,025 elevation grid from the supplied CotaMap model. Gaurikund is the lower end of the blue line, Kedarnath is marker 1, and the summit is on the marked high ridge. The route is an interpretation of the screenshot, with a compressed lower drainage, terraced paths, a hanging lake and two climbable pitches. It is unsuitable for navigation.

All 28,672 native terrain tiles share one continuous height field. The full source extent is resampled to 513 × 897 heights at 16 studs. Outer slopes are compressed to fit around the registered route. The previous YatraValley and Mandakini meshes are obsolete. Keep those models out of Workspace.

## First play

1. Stop Play. Save a backup. Use an **unbaked** place with empty Terrain and no template floor or additional spawn. A Mandakini bake is incompatible. Keep your previous place for rollback.
2. Stop the old Rojo process with Ctrl+C. Run the following commands on Linux Mint.

```bash
cd ~/YatraDev
git pull --ff-only
mkdir -p ~/Documents
cp assets/YatraBazaar.glb ~/Documents/
bash serve.sh 34873
```

3. Connect Studio to 127.0.0.1 port 34873. No terrain import is required. Optional YatraBazaar goes in ReplicatedStorage with Shop01–Shop12.
4. Press F5. Wait for the Cota-2 Kedar Dome ready 28672 message before inspecting distant terrain. Spawn, camps and the route build first.
5. For faster repeat starts, use Save As to make a **separate** unbaked copy. While stopped run the full contents of [BakeTerrain](tools/BakeTerrain.luau) in the Command Bar, wait for the completion line, then save that copy. On the next F5 the server should report that it skipped voxel generation. Retain the clean original for future terrain updates.

## Review in Studio

- At Gaurikund, try the tea and gola prompts, walk the registration lane and check the stall fronts, tree colors and collisions. Check the waterfall, timber crossing and first forest stop.
- From Kedarnath, check the temple court, Bhim Shila, eastern branch and west gate. Walk west to the outfitter and turn north. Check the ladder, lake edge, fixed ropes, camp respawns and return. The existing stage IDs and rewards are retained.
- Orbit at both zoom extremes at the lake, high camp and summit. Check for holes or floating surfaces. Stamp at the cairn to face down the valley. The camera turns once. The low cloud bank should obscure the temple while the flanking terrain remains visible. Test both clear weather and a storm.
- Compare cold and baked startup on PC and mobile. Check streaming and multiplayer separately. Offline tests cannot measure Studio frame time, asset permissions, physics or cloud opacity.

## Asset and source notes

The two meshes in the library for the market area supplied a textured tea stall and a compressed ice gola cart. The new bazaar pack also includes a simplified maple. Its opaque leaf clusters are reconstructed from the original leaf distribution because no leaf alpha texture was supplied. The second tree OBJ remains in the source library. Check original creator licenses and attribution for the CotaMap export and downloaded models before commercial release.

Regenerate from the original model using Python with NumPy and SciPy. Run `python tools/cota.py /path/to/heightmaps_20261229_162926.glb /tmp/survey.npy` from the repository root.
