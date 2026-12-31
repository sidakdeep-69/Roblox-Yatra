# YATRA Phase G — submission candidate

Use the existing Studio place with its saved terrain and material imports. This release preserves the Cota geography and route; it does not require another terrain import.

## Sync and test

1. Stop Play, save a local backup of your place, then pull main.
2. Run `bash serve.sh 34872` and connect Rojo in Studio to 127.0.0.1:34872. Accept the sync. Save the place in Edit mode.
3. F5, wait for generation to finish. Check spawn/registry, Bag → Goals, journal, party, routes and summit. Check daily and weekly objectives, reward progress, and checkpoint respawn. Use Clear and the upper-ridge wind tests. Confirm no new red errors in Output.
4. Test with two players (party bonus and invitations), mobile emulation, and a private published session (data saves/rejoins). Set Workspace.YatraLocalOnly to true for session-only Studio progression. The new goal bonuses and pins are gameplay rewards.
5. The Foley defaults to the supplied asset 78571645220388; confirm that the experience can play it. Set the YatraFoley Workspace attribute to 0 in Edit mode to disable it, or to a permitted asset ID.
6. Optional material pack: follow Stone.md in Edit mode. Keep the previously installed materials if already working. If using a blank place instead, allow the terrain generator to finish and follow Geography.md for terrain baking; do not overwrite an already tested bake simply to update scripts.

## What to check on the trail

- Join once on desktop and once in mobile emulation. The dawn screen waits for the route, player, HUD and solid landing. A delayed join should show a recovery message after 30 seconds. Respawning should skip the dawn screen.
- In Bag → Sound settings change effects and music independently. Settings last until you leave. Music is optional and the screen works without it.
- Walk from the Gaurikund market to the first bell. Hold Ring bell, then zoom all the way out. Repeat at the Kedarnath courtyard and Bhairavnath entrance. Check Darshan, the ridge stamp and Asha’s rescue signal. Manual rings play for the interacting player.
- Studio prints [Yatra G] Bell playback on the first successful start per streamed bell. [Yatra G] Bell unavailable identifies a source that failed to load or was too short. Check audio permissions for the experience. To replace the bell sounds independently, import assets/audio/Temple-Bell.ogg and Wayside-Bell.ogg as needed. Set numeric Workspace attributes YatraTempleBell and YatraWaysideBell to the corresponding Roblox IDs in Edit mode. Leave YatraFoley in place for other effects.
- Check the registration lane, Jungle Chatti plaza, Bheembali vendor frontages, Rambara balconies, Linchauli bunkhouses and Base Camp porches. Use Night to check the window lighting. Ascend through the new pilgrim lodges to the temple. Approach plots are skipped if their ground is underwater or unsuitable.
- The three alpine huts are exterior landmarks on the existing shelves at High Camp, Blue Wall and Upper Pitch. Use the nearby refill prompts as before. The summit lookout stays open. Check graphics settings and frame time while turning the camera in each settlement.

## Publish

Use File → Publish to Roblox (or Publish to Roblox As for a new experience). Confirm the experience owner and target before replacing any existing place. From Creator Dashboard, finish the audience/content questionnaire and access settings required by the event. Verify the actual Roblox link in a normal client, not just Studio. Check the submission form and submit the link yourself before the deadline.

Suggested title: YATRA — Kedarnath Expedition
Suggested description: Trek from Gaurikund through the Mandakini valley to Kedarnath, collect passport stamps, explore living settlements, and take on a challenging Himalayan summit expedition. Prepare your gear, watch the weather, and return safely.

Original launch artwork: assets/launch/Icon.png (512 square), assets/launch/Thumbnail.png (1920 × 1080). Artwork is illustrative, not an in-game screenshot.

Commerce and badge IDs are not configured here: leave disabled until actual products, prices, permissions, and receipts have been verified in the target experience. Do not enable purchases simply to meet the deadline.

This is a release candidate, not a claim of a completed live-device test.

## Phase G verification

- Look for [Yatra G] in Output. Walk around the summit cairn and both sides of its shelf. The exposed final ridge uses a 28-second shared cycle with six seconds of warning and twelve seconds of gust. The cairn is sheltered.
- Watch a fall through impact, check the menu, and test free camp plus Studio last-footing preview. No purchase is required to respawn. For live recovery configure CommerceConfig.recoveryProduct with a dedicated 16 Robux developer product and verify the other commerce configuration before enabling sales. An unsafe landing suppresses paid recovery.
- Import assets/audio/Yatra-Dawn.ogg as audio owned by or authorized for this experience. In Edit mode set the numeric Workspace attribute YatraMusic to its asset ID and save. Zero stops the loop. The Foley ID stays separate.
- Set the numeric Workspace attribute YatraPalki to the uploaded Hindi clip ID for a spatial call. Otherwise palkis use any available Palki1, Palki2 or Palki3 Sound under ReplicatedStorage/YatraAudio. With none, Roblox Hindi voice 601 speaks the call. Test pronunciation, volume, and playback on device. Check that two players at different stops see night together.
- Existing Cota bakes refresh summit tiles at runtime. Keep the current YatraStone import. Check the cliff map and snow size at close range and the village roofs at Bheembali and Rambara.
