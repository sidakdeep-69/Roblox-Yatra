# YatraStone · Cota-3 surface pass

Pull main, then run `cp assets/YatraStone.glb ~/Documents/` and `bash serve.sh 34872`. Connect Rojo. The script alone gives cooler native colours. Freshly generated tiles also have tilted slate seams in dry rock. Existing bakes keep their original material boundaries. No terrain deletion or rebake is required.

## Once per place

1. Stop Play and save a backup. Use Studio Import 3D on YatraStone.glb. Enable asset uploading under the experience owner and import as one model with separate meshes. Keep textures and original names. These four small squares carry materials only.
2. In Workspace the model must be named YatraStone. Its MeshParts should be YatraRock, YatraCliff, YatraPebble and YatraSnow, each with a SurfaceAppearance. Wait for texture uploads. If maps are missing, check upload permissions and the import settings before continuing.
3. In Edit mode paste the entire contents of tools/InstallStone.luau into the Studio Command Bar and run once. The installer moves the model into ServerStorage and creates three MaterialVariants in MaterialService. Save the place. These objects live in the place, outside Rojo.
4. F5 should print [YatraStone] 3/3 overrides. This confirms assignments only. Check for asset permission errors. Existing overrides take priority. Inspect the Bheembali cliff from the bridge, gravel along the river, and snow on the summit ridge at boot level and maximum zoom in Clear weather. Check desktop and mobile.
5. For comparison set workspace:SetAttribute("YatraStoneOff", true) in Edit, then run again. Set it to false to restore. This disables runtime colours and overrides. Shading bands in newly generated terrain remain. Global overrides also change parts made of Rock, Pebble and Snow. Slate, Ice, Glacier and distant imported meshes retain their original textures.

## Texture credits

Poly Haven [CC0](https://polyhaven.com/license). Colour maps desaturated to match stone, OpenGL normal maps resized, roughness packed into glTF green with zero metalness. Each set uses 1024, 512 and 256 px respectively.

- [Rock Face 03](https://polyhaven.com/a/rock_face_03) by Dario Barresi and Rico Cilliers, rock ledges
- [Rock Face 04](https://polyhaven.com/a/rock_face_04) by Dimitrios Savva, vertical faces
- [River Small Rocks](https://polyhaven.com/a/river_small_rocks) by Rob Tuytel and Rico Cilliers, gravel
- [Snow 02](https://polyhaven.com/a/snow_02) by Rob Tuytel, snowfields

## Passport album

Take pictures on two passport pages. Tap either photo to enlarge it. Arrows skip empty pages and Done returns to the same page. Shots last only for this session.
