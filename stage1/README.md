# Solo wall — Stage 1 only

This branch is a lab, not an update to YATRA. Do not sync it into the existing place, and do not publish over it. The earlier One Rope prototype is separate and is not loaded by this project.

## Start on a PC
From the existing repository, on Linux:

    cd ~/YatraDev
    git fetch origin lab/stage-1-solo
    git worktree add --detach ../YatraSoloLab FETCH_HEAD
    cd ../YatraSoloLab
    rojo build stage1/wall.project.json -o SoloWall.rbxlx

Open SoloWall.rbxlx in Studio and F5. For iterations, stop the old Rojo server and use:

    rojo serve stage1/wall.project.json --port 34872

Connect only the **SoloWall** Studio window. The separate project loads three code instances. No production modules, saved progress, purchases, reward systems, party logic, audio, terrain or analytics services. No main branch merge.

## Real phone
Publish the lab as a NEW private Roblox experience, using the creator account that will play on the phone (or grant the tester play access). Confirm that the destination is the new lab before publishing. Set the place maximum players to one. The script rejects additional players as a fallback. Open the private experience on the phone with the eligible account. For independent testers, give them access to this lab only.

Controls: tap three hold buttons; keyboard A/W/D. Rest takes 1.8 seconds and restores 43 grip. Each new ledge restores all grip. Red means insufficient grip and tapping it causes a deterministic fall. The avatar slides back to the previous ledge and can move after 1.7 seconds. The route has 30 moves, every non-ledge row has a rock, ice, and edge hold. Rock is slower and uses less grip; edges are fast and costly. Faster strategic runs may finish under 60 seconds. UI shows exact grip and move duration. Restart is available after completion with a new layout and no reward. Waiting is safe, and inputs during movement are ignored. Falls use scripted motion, not physics. Movement is server-authoritative with local tap feedback and no speculative movement. Climbing pose is basic avatar movement in this grey-box trial.

## Test in order
1. F5: verify spawn, wall, camera, touch buttons (Studio device emulator), and A/W/D. Reach row 6 using safe holds.
2. Choose expensive holds until the next one turns red. Confirm a slip explicitly reports the missing grip cost. Confirm recovery and accepted input within five seconds. Rest before a red move, then try again.
3. Finish, inspect final time, restart. Compare layouts. No reward, no prompt.
4. On a budget Android, use mobile data as well as Wi-Fi, landscape and portrait. Check thumb reach, default Roblox controls absent, clipping, frame pacing, delayed input, time from fall to next accepted move, and whether the avatar is readable. The lab uses 91 locally drawn grey-box parts (30 rows x 3 plus wall) and a server spawn. No effects or dynamic meshes. Target stable 30 FPS; not measured here.
5. Server Output / developer console server logs: [SoloWall] fields run, seed, event, row, grip, elapsed, cost, moves, falls, rests. First move records join_seconds. A second run is counted only upon an accepted climbing attempt (including a slip), not pressing Restart. Client logs are diagnostic only. No telemetry is sent outside Roblox logs.

Automated checks: cd stage1 && texlua test.lua (Lua runtime). Five thousand layouts tested; every row includes a guaranteed safe option. Tested pure state transitions, not Roblox engine behavior. No Roblox Studio/device tests performed.

## Gate and short observer sheet
First Sidak plays without rewards. Stop here until he explicitly approves Stage 2. For each subsequent round recruit 10 strangers with eligible access on phones, including budget Android devices. Use anonymous seat numbers, say only "Try this as you normally would. Stop whenever you want." Watch silently; do not teach, suggest replay, or offer rewards. Give each player up to five minutes including a quiet period after finishing. Record device and network, seconds to first climb, finish time or quit row, slips and recovery time, laughter/confusion, and voluntary second climb. Count all ten, including early exits. Count a replay only if unprompted and the first move happened. Ask after observation what caused frustration. After two rounds of targeted fixes use fresh participants. Fewer than 6/10 replaying means stop; 6/10 or more is only a rough signal. Do not implement Stage 2 or Stage 3 before approval.
