# YATRA Phase H — submission candidate

Use the existing Studio place with its saved terrain and material imports. This release preserves the Cota geography and route; it does not require another terrain import.

## Sync and test

1. Stop Play, save a local backup of your place, then pull main.
2. Run `bash serve.sh 34872` and connect Rojo in Studio to 127.0.0.1:34872. Accept the sync. Save the place in Edit mode.
3. F5, wait for generation to finish. Check spawn/registry, Bag → Goals, journal, party, routes and summit. Check daily and weekly objectives, reward progress, and checkpoint respawn. Use Clear and the upper-ridge wind tests. Confirm no new red errors in Output.
4. Test with two players (party bonus and invitations), mobile emulation, and a private published session (data saves/rejoins). Set Workspace.YatraLocalOnly to true for session-only Studio progression. The new goal bonuses and pins are gameplay rewards.
5. The Foley defaults to the supplied asset 78571645220388; confirm that the experience can play it. Set the YatraFoley Workspace attribute to 0 in Edit mode to disable it, or to a permitted asset ID.
6. Optional material pack: follow Stone.md in Edit mode. Keep the previously installed materials if already working. If using a blank place instead, allow the terrain generator to finish and follow Geography.md for terrain baking; do not overwrite an already tested bake simply to update scripts.

## Phase H playtest

1. Look for `[Yatra H] Trail hub, summit and shared weather ready` in Output. The arrival screen still waits for a safe landing. A new player sees four steps through the first stamp. Collect Basic · Yellow at the kit desk, read the waterfall note and stamp at Jungle Chatti.
2. Open Bag → Hub → Gear. The forest pack and jade danda unlock at three stamps. Icefall and Frost unlock at seven stamps or one Dome summit. Select them in the valley with a kit equipped. They change appearance only. An earned finish can unequip a conflicting paid accent. Check that choices persist after rejoining a saved session.
3. In a normal registered run, reach Mirror Lake and Upper Pitch on the way up and stamp Kedar Dome. Bag → Hub → Week should show three checks and award 250 coins once, on top of the ordinary summit reward. The reset is Monday at 00:00 UTC. Studio admin travel is a disposable preview and cannot earn the weekly bonus.
4. Test with two people. Walk within 48 studs to check overhead titles. Bag → Hub → Summits shows the current server in Studio. In a published experience the world top five use saved summit counts, refreshed every 90 seconds. A player who leaves before the next index update can catch up by rejoining. Service errors fall back to the server list.
5. Look for two roaming merchants, Meera and Dev across the four sections of the valley. One slot can move every 35 seconds when nobody is within 45 studs. Supplies cost coins. Tea and advice share a one-minute cooldown. Try both optional boardwalks on the Bhairavnath trail. Each reconnects to the main steps before the next ridge checkpoint.
6. Stamp Kedar Dome in third person for a brief look toward Kedarnath. Move to interrupt it. Tap the gold banner to see the postcard. Open Bag → Journal → Photo and check that prompts and panels disappear. Cancel, capture, respawn and test a fall. The HUD should always return. Gallery saves are optional.
7. Test Low scenery on a phone. Distant trail traffic drops out beyond 125 studs, while nearby calls and bells keep their usual ranges. Check audio and frame times in the market and at the suspension bridge.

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

- Walk around the summit cairn and both sides of its shelf. The exposed final ridge uses a 28-second shared cycle with six seconds of warning and twelve seconds of gust. The cairn is sheltered.
- Watch a fall through impact, check the menu, and test free camp plus Studio last-footing preview. No purchase is required to respawn. For live recovery configure CommerceConfig.recoveryProduct with a dedicated 16 Robux developer product and verify the other commerce configuration before enabling sales. An unsafe landing suppresses paid recovery.
- Import assets/audio/Yatra-Dawn.ogg as audio owned by or authorized for this experience. In Edit mode set the numeric Workspace attribute YatraMusic to its asset ID and save. Zero stops the loop. The Foley ID stays separate.
- Set the numeric Workspace attribute YatraPalki to the uploaded Hindi clip ID for a spatial call. Otherwise palkis use any available Palki1, Palki2 or Palki3 Sound under ReplicatedStorage/YatraAudio. With none, Roblox Hindi voice 601 speaks the call. Test pronunciation, volume, and playback on device. Check that two players at different stops see night together.
- Existing Cota bakes refresh summit tiles at runtime. Keep the current YatraStone import. Check the cliff map and snow size at close range and the village roofs at Bheembali and Rambara.
