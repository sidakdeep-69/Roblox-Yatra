# Roblox-Yatra

**[Pre-release test log](prototype/REVIEW.md)** · [Open the One Rope lab](output/OneRope.rbxlx) · [Phone playtest sheet](output/pdf/Yatra-phone-playtest.pdf)

The expedition still uses the existing trek and two ice walls. The separate One Rope lab has 120 moves for testing grip, falls and team rescues. Download the raw place file and open it in Roblox Studio. The next route test should measure whether at least 60% of active play is walking.

**[Phase H · Trail Hub, weekly ascent, travelers and summit photos](Release.md#phase-h-playtest)**

**[Phase G · Village upgrades, alpine huts, bells and arrival screen](Release.md)**

**[Phase F · Markets, trail traffic, sound setup and summit weather](F.md)**

**[Current terrain · CotaMap setup, asset import, baking and rollback](Geography.md)**

Use a clean unbaked copy. The old C-Massif terrain is incompatible. Earlier phase notes describe historical builds.

**[Phase E · Storefront, pricing and activation](E.md)**

**[Phase D · Party controls, missions and multiplayer tests](D.md)**

**[Phase C · Garhwal terrain, icefall and Studio test guide](C7.md)**

**[C5.6 · Fixed ranges, recovery test and optional product setup](C56.md)**

**[C5.5 · Terrain, summit, loading tests and optional baking](C55.md)**

**[C5.4 · Phase C test build, diagnostics and rollback](C5.md)**

**[Phase C4 · World review, setup, Studio test route and Robux configuration](C4.md)**

Previous build · **[Phase C3 · Field counters, gusts and summit tests](C3.md)**

Previous build · **Phase C2 · Kedar Dome** · [Setup, all script locations, test route and rollback notes](C2.md)

Start at the expanded Gaurikund entrance. Walk to recover stamina and sprint to spend it. Press P for your passport or J for the journal. At Kedarnath take the west gate on your left for the free yellow expedition kit. Reach the glacier lake, use both fixed ropes, stamp the summit and descend. The two old lake paths have been retired.

The free yellow kit and every other color have identical stats. Existing unlocks are preserved. Optional game development support is under Bag → Settings. Sales are disabled. Studio travel runs on a temporary copy. Admin → Resume restores the original run.

The [B](B.md) and [C](C.md) guides are historical. C2 reads their saves and writes a newer format.

A free trek from Gaurikund to Kedarnath. The prototype represents 17 km on a compressed fictional trail. The distance readout tracks forward progress. This is a game map and has no navigation accuracy.

## Run with Rojo 7

1. Clone the project with `git clone https://github.com/sidakpahuja/Roblox-Yatra.git` and enter the directory with `cd Roblox-Yatra`.
2. On Linux x86_64, run `bash install-rojo.sh` if Rojo 7 is missing. Install the [Studio plugin](https://create.roblox.com/store/asset/13916111004).
3. Run `bash serve.sh` here or choose another port with `bash serve.sh 34873`.
4. In Studio, save a backup of the existing Yatra place, stop Play and connect to 127.0.0.1 on the selected port (default 34872). Check the new script paths against the [Mandakini guide](Geography.md). A new empty place also works if you remove the template floor and spawn first.
5. Save the place and press F5. The world builds during Play. Wait for the Kedar Dome ready message before judging distant scenery.

## Playtest

- Use Shift or Sprint to toggle running. Register on the left for the optional opening story. Pick up the free pack at the next shop and stock it at the third shop on the right. Pack mules rest by the shops. Moving caravans and palkis pass on the trail.
- A storm slows walking and sprinting by 15% without a danda and 5% with it during rain at lower elevations. Thunder references [Creator Store SFX 9120017499](https://create.roblox.com/store/asset/9120017499). If Studio denies playback, check asset access for the experience.
- Optional challenges restore stamina. There is no penalty for skipping them.
- In Studio use T for Kedarnath or Admin for checkpoint travel and a rain preview. The travel remote only exists in Studio. Rain affects the test server.
- Test a fall, the bridge, all seven checkpoint gates, temple arrival and the return prompt. Check the passport footer for the save status.

## Contribute

Edit src/server/Trail.server.luau for terrain, shops and gameplay. Edit src/client/HUD.client.luau for controls and effects. Changes to these scripts inside Studio can be overwritten on sync. Keep place backups separately.

To receive updates, stop Play and run `git pull --ff-only` in a second terminal in this clone. Optionally run `bash watch-remote.sh` to pull every 20 seconds when the working tree is clean. Use the watcher only on a branch you trust. Stop it before developing locally.

For your own changes create a branch with `git switch -c improve-shops`, edit and test, then stage the relevant files with `git add src`, commit with `git commit -m "Improve trail shops"` and push with `git push -u origin improve-shops`. Open a pull request into main. Keep personal information and credentials out of this public repository.
