# What GitHub already contained

The main-game observations below refer to [main at b5dba55](https://github.com/sidakpahuja/Yatra-Survival-RPG/tree/b5dba55df725d4a51a92c7f854aaea175bd37a84). The Studio tests in this review used local places, never the public experience.

- [Merged PR 31](https://github.com/sidakpahuja/Yatra-Survival-RPG/pull/31) already added One Rope. It contains a separate 120-move wall, hold choices, grip, wind, ledges, a shared rope, catches, drag, carrying and event hooks. The default project does not load it.
- [The later solo lab](https://github.com/sidakpahuja/Yatra-Survival-RPG/tree/lab/stage-1-solo/stage1) has a separate 30-move route with rests and replay. Its instructions ask for the owner's solo playtest before expanding it. This review keeps it separate.
- [The GitHub job on main](https://github.com/sidakpahuja/Yatra-Survival-RPG/actions/runs/53058315296) failed at `tests/Bells.spec.lua:57`. That result says nothing about the wall. The local checkout had nine pre-existing test edits, including the bell test. Local suite results include those edits.

## Five claims about the main game

| Verdict | What the code actually says |
|---|---|
| **1. Confirmed for the clipped climb** | [Climb.luau, lines 14-73](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Climb.luau#L14) anchors the root. The standard rope advances automatically and pauses below one energy. The axe consumes seven energy per plant and recovers while idle. Neither has a bad-hold slip. [Trail.server.luau, lines 1604-1616](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Trail.server.luau#L1604) skips ordinary landing damage on rope. Health can still collapse. |
| **2. Partly** | [Dome.luau, lines 5-18](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Dome.luau#L5) spans route marks 43 to 5,020. The two vertical rises are 136 and 122 studs. At [4.4 studs/s](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Climb.luau#L53) that is 58.6 seconds of upward motion before rests, on the basic automatic rope. Route marks are not measured walking distance. [Trail.server.luau, lines 1505-1511 and 1573-1593](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Trail.server.luau#L1505) caps walking at 8.5 and running at 14. Obstacles and exposure change speed. |
| **3. Partly** | [Party.luau, lines 38-72 and 114-162](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Party.luau#L38) also shares warmth, meals, oxygen and mission progress. Supply actions require both climbers off rope. No one can belay, carry or arrest a partner's fall on the main walls. |
| **4. Confirmed** | [Dome.luau, lines 19-26 and 328-346](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Dome.luau#L19), [Climb.luau, line 53](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Climb.luau#L53) and [Trek.luau, line 8](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Trek.luau#L8) give black 20% less oxygen drain, 20% faster automatic climbing, 35% less cold loss, six slots and 300 seconds of torch charge. The axe stroke is separate. [CommerceConfig.luau, lines 6-10](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/CommerceConfig.luau#L6) disables sales. |
| **5. Partly** | [Progress.luau, lines 11-18, 38-49 and 321-340](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Progress.luau#L11) and [Commerce.luau, lines 57-58](https://github.com/sidakpahuja/Yatra-Survival-RPG/blob/b5dba55df725d4a51a92c7f854aaea175bd37a84/src/server/Commerce.luau#L57) contain the listed systems. Their commits precede PR 31. Commit dates cannot tell us whether anyone enjoyed a prior build. No voluntary replay sample was available in the reviewed materials. |

## Test results • 1 January 2027

| Check | Evidence |
|---|---|
| Local regression suite | 40 files passed under Lua 5.4. Both Rojo projects built. The wall contains just WallRules, WallLab and WallView. |
| Earlier solo lab | 30 moves, 38 simulated touches, 95.86 seconds to finish, 1.92 seconds to recover. A second route started. |
| One Rope solo in Studio | 142 simulated touches, 4.58 seconds from server join to the first move, 3.05 seconds to recover, 17 rests and 346.68 seconds from the test clock to the summit. The new seed and the second accepted start were verified. The final run used touch only. An earlier run used one mouse retry. |
| Two Studio clients | 39 simulated touches through the camera and rope check. Catch, consent, carry cost, automatic release, drag and detach passed. First moves at 10.34 and 7.70 seconds. |
| Four members | One client plus three simulated partners passed tension, three links, camera clearance, regrouping and local tap feedback with 180 ms added input delay. The separate attempt to launch four independent clients exhausted the test's memory allowance before gameplay. |
| Layout | Controls fit and did not overlap at 320×536, 650×278, 360×720 and 800×312 in Studio. Hardware frame rate, heat and network loss remain untested. |
| Saves and sales | 4,424 synthetic round trips using the previous profile code preserved ownership, inventory, receipts and remaining torch charge. The support UI opened and closed with five simulated touches against three disabled mock offers. The first UI attempt missed Settings. Server tests covered disabled sales, invalid selections and expired menus. |

### Design conclusion

Across 500 seeds with a scripted 300 ms decision time, choosing rock and resting as needed finished every route in a median 291.5 seconds. Spending spare grip on faster holds also finished every route, in 277.7 seconds. Repeated middle taps finished zero within 900 seconds. The safer strategy gave up only 13.8 seconds. Watch whether players notice a reason to risk a faster hold. Avoid extending waits to reach 15 minutes.

Scripted replays provide no evidence of demand. Live event delivery, four phones, enjoyment and voluntary replay remain untested. Use the [observer protocol](PLAYTEST.md) and stop the project if fewer than six of the final ten choose another climb after two rounds of fixes.

## Next expedition test

Keep the 120 moves in the lab. For the expedition trial, start with a proposed 12–15 moves on the first wall and 18–22 on the second. Those lengths have not been integrated or playtested. Time the walking, climbing and other active play separately. Exclude loading and idle time. Aim for at least 60% walking, with 65–70% as a trial range. On a 15-minute active run, the minimum is nine minutes of walking.

Test the shorter walls in a separate copy before changing the main route. Record the time spent actually walking and ask whether players felt the climbing interrupted the trek. Keep the temple visit free and unhurried.

## Main-game changes on this branch

All six colors retain their IDs, grade and ownership. Every entry now uses `cold=1, air=1, speed=1, charge=150, capacity=4`. This includes the server's recharge, restart, inventory and pass checks and the displayed limits. Existing oversized bags can be used down to four items before changing kits. Old excess torch charge stays on disk while the torch is full. After use, only the playable charge is saved so rejoining cannot restore a spent battery. The support menu moves to Bag → Settings and says it funds game development. This removes both physical prompts and leaves sales off.

In a disposable copy, check the free and owned colors against the same rope, weather and shop. Load a synthetic old six-item profile, consume two items and switch. Open Settings away from any counter, inspect the disabled offers and walk the former box locations. Do not connect this build to player data.

## Audience and safeguards

[Roblox's rollout rules](https://create.roblox.com/docs/production/publishing/kids-and-select) start ordinary new public games with age-checked 16+ players. Broader reach requires the creator and game to qualify, including evaluation, age-appropriate content and review. The standard engagement benchmark is 100 unique plays by highly engaged age-checked users in 60 days. [Publishing and early testing](https://en.help.roblox.com/hc/en-us/articles/203313890-How-to-Publish-Games-on-Roblox) has separate access rules. Check Creator Hub eligibility before inviting testers. This ten-person study is a design test.

Keep the expedition first and the temple a quiet, free midpoint. Keep unrelated progression, rewards, shops, scenery and promotions frozen until players choose another climb.
