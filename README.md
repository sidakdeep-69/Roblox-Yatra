# Roblox-Yatra

**Phase C · Night crossing and the glacier lakes** · [Update instructions, script locations and tests](C.md)

Press J or open Bag → Journal. Pick a trek mode before registration. Meet Asha at Rambara and look for the lake signs to the left of Kedarnath. For quick Studio previews use Admin → Asha, Night, Slide, Avalanche, Chora or Vasuki. Check save compatibility before publishing.

**Phase B + B2 · Passport and Bhairavnath** · [Setup, save modes, script locations, rollback and playtests](B.md)

Press P or open Bag → Passport. Register in Gaurikund, collect seven stamps, and visit Bhim Shila and Bhairavnath for two optional memories. Test saves only in a separate private experience. Studio travel uses an unsaved copy. Admin → Resume restores the original run.

## Earlier features

**A2.3 · Crossing playtest** — Use the same Rojo mappings. Register at Gaurikund, then use Studio Admin → Boards or Ice. Sprint over the dark right half of the bridge or icy left half above Base Camp after the warning. Expect one stamina penalty per crossing, 18 without a danda or 6 with one. Walking on the marked safe side avoids it. The weak planks are a visual warning and remain intact. Admin → Pass tests the rockfall with late-arrival protection. Rescue cancels active timed challenges.


**A2.2 · Summit and rockfall** · [A2.1 survival and shops](A2.md)

Restart Rojo after pulling. Check the new ModuleScript ServerScriptService/Summit from src/server/Summit.luau alongside the existing Trail Script, Trek ModuleScript and StarterPlayer/StarterPlayerScripts/HUD LocalScript. The summit builds during Play. Keep a separate backup of your Studio place.

- Wait for Snow basin complete 1330. Use T in Studio. Check the steps, enter through the blue doorway, use Darshan at the inner doors and open Bag to see the memory. Walk around the outside to Bhim Shila. Check that you stay in the courtyard. Trek Again on the right restarts the route and keeps your belongings.
- Register at Gaurikund for survival. Admin → Pass starts a five-second rockfall warning above Bheembali. Left is safe. Stand on the right beneath the rocks during the two-second fall to test one 22 HP hit. Move away after CLEAR. The pass can repeat after 20 seconds.
- Darshan is free. This is an original stylised scene. Temple artwork, sound, aarti and the surrounding town remain subject to further development. · [Update, rollback, script locations and Studio tests](A1.md)

A free cooperative trek from Gaurikund to Kedarnath. The prototype represents 17 km on a compressed fictional trail. The distance readout tracks forward progress. This is a game map and has no navigation accuracy.

## Run with Rojo 7

1. Clone the project with `git clone https://github.com/sidakdeep-69/Roblox-Yatra.git` and enter the directory with `cd Roblox-Yatra`.
2. On Linux x86_64, run `bash install-rojo.sh` if Rojo 7 is missing. Install the [Studio plugin](https://create.roblox.com/store/asset/13916111004).
3. Stop any other Rojo server holding port 34872. Run `bash serve.sh` here.
4. In Studio, save a backup of the existing Yatra place, stop Play and connect to 127.0.0.1 on port 34872. Check the 22 scripts against the [Phase C guide](C.md). A new empty place also works if you remove the template floor and spawn first.
5. Save the place and press F5. The world builds during Play. Wait for the Snow basin complete message before judging distant scenery.

## Playtest

- Use Shift or Sprint to toggle running. Register on the left for the optional opening story. Pick up the free pack at the next shop and stock it at the third shop on the right. The pack mules beside them are stationary.
- A storm slows walking and sprinting by 15% without a danda and 5% with it during rain at lower elevations. Thunder references [Creator Store SFX 9120017499](https://create.roblox.com/store/asset/9120017499). If Studio denies playback, check asset access for the experience.
- Optional challenges restore stamina. There is no penalty for skipping them.
- In Studio use T for Kedarnath or Admin for checkpoint travel and a rain preview. The travel remote only exists in Studio. Rain affects the test server.
- Test a fall, the bridge, all seven checkpoint gates, temple arrival and the return prompt. Check the passport footer for the save status.

## Contribute

Edit src/server/Trail.server.luau for terrain, shops and gameplay. Edit src/client/HUD.client.luau for controls and effects. Changes to these scripts inside Studio can be overwritten on sync. Keep place backups separately.

To receive updates, stop Play and run `git pull --ff-only` in a second terminal in this clone. Optionally run `bash watch-remote.sh` to pull every 20 seconds when the working tree is clean. Use the watcher only on a branch you trust. Stop it before developing locally.

For your own changes create a branch with `git switch -c improve-shops`, edit and test, then stage the relevant files with `git add src`, commit with `git commit -m "Improve trail shops"` and push with `git push -u origin improve-shops`. Open a pull request into main. Keep personal information and credentials out of this public repository.
