# YATRA • One Rope

Open [the local wall](../output/OneRope.rbxlx) in Studio and press F5. To rebuild from the repository root, use `rojo build prototype/wall.project.json -o output/OneRope.rbxlx` after creating the output directory. For a phone test, publish this file as a **new private experience** with a maximum of four players. Keep the lab separate from the main experience.

Only WallRules, WallLab and WallView are included. The wall has identical stats for everyone and no saves, purchases, rewards or registration. [The code review](REVIEW.md) covers the main game's kit and support changes.

## Studio checks

1. **Solo.** Start timing at join. Tap a hold or press A, W or D. Rock is slow. Ice and cracks trade more grip for speed. Sideways moves cost extra. Test a red choice, a gust, waiting until grip runs out and bracing with Space. Expect a swing, a return to a ledge and control within five seconds. Ledges refill grip every six moves. Finish at row 120. Restart and check the new seed.
2. **Rope.** In Server & Clients, have two or four players tap Rope up before moving. This matches the first open team in the server, with no friend filter. Check three links with four people. Try moving five steps ahead. The rope should hold. Detach the middle player and check the remaining links.
3. **Rescue.** Slip at least three moves above a ledge. An adjacent teammate within four rows can catch by bracing through the 1.65 second swing with 20 grip available. A catch costs one row. Repeat without bracing while the teammate is off a ledge. Check for a one-row drag. Falls use scripted movement of anchored roots.
4. **Carry.** Meet on row six. Ask for a lift, then accept with at least 60 grip. Check the 15 grip pickup cost, nine extra grip and 0.8 extra seconds per move. Confirm release on the next ledge, fall or disconnect.
5. **Phones.** Try poor reception, rapid taps, both orientations and a full four-person run. Tap feedback appears locally. The server controls movement. Check text, thumb reach, missed catches, camera visibility, heat and sustained frame rate on a budget Android. Use the [silent playtest sheet](../output/pdf/Yatra-phone-playtest.pdf).

## Repeat the tests

Run `bash tests/run.sh` with Lua 5.4. This includes the rules, server callbacks and 500-route pacing comparison. It uses simulated players and clocks.

For an engine run, use [Studio CLI RunScript](https://create.roblox.com/docs/studio/cli) with a fresh local wall. [The Studio test](../tests/studio/OneRope.luau) defaults to one player. Set `seats` to 2 for rescues or 4 for rope tension and relinking. It injects temporary drivers into the local session. The test file is outside both Rojo projects.

```text
RobloxStudioBeta.exe --task RunScript --localPlaceFile "<absolute path to OneRope.rbxlx>" --runScriptFile "<absolute path to OneRope.luau>" --outputFile "<absolute path to results.log>" --quitAfterExecution
```

## Analytics

Studio prints events to Output. [Roblox accepts custom events from published servers only](https://create.roblox.com/docs/production/analytics/custom-events). In the private experience, open Creator Hub → Analytics → [View Events](https://create.roblox.com/docs/production/analytics/event-types). Compare a deliberate exit, a completed run and a second start with the observed actions.

| Event suffix after `Wall_` | Expected signal |
|---|---|
| Join, LeftBeforeClimb | Join and departure before any move |
| FirstClimbSeconds | Seconds from joining the server to the first accepted move |
| Start, Fall, Catch, Carry | One count per action, credited to the acting player |
| Finished, Abandoned | Seconds since the first accepted move. Finish requires landing |
| SecondRun | First accepted move on the second run in this session. Restart alone does not count |

CustomField01 records team size at run start for run events. A crash can lose the final exit event. Server events cannot tell whether a friend suggested replaying. Use the observer's score for the decision.
