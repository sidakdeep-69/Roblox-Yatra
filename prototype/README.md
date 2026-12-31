# YATRA / One Rope
Isolated prototype. Open a NEW blank baseplate in a separate experience. Never sync this project to the live place. Stop your existing Rojo process first.

    cd ~/YatraDev
    git pull --ff-only
    rojo serve prototype/wall.project.json --port 34872

Connect the blank Studio window to that port. Review the sync list. Expect WallRules, WallLab and WallView only. Set the test server capacity to four for friend sessions. No production modules, saves, rewards, passes, purchase prompts, support boxes or registration. Everyone uses identical stats. Main game tier and support changes are deferred.

## Studio checks in order
1. F5 solo. First input should be available within 60 seconds. Tap the left, middle or right hold (A/W/D). Green rock is slower, blue ice and amber cracks cost more. Changing lanes costs grip. Space or Brace recovers grip. Ledges refill automatically every six moves. Drain grip on purpose, then try ice during a gust. Expect a short swing and return to the last ledge. Check a 120-move finish, then restart and compare layouts.
2. Run Server & Clients with two, then four. Everyone presses Rope up before moving. This joins the first available open team, without a friend filter. The leader can move four steps ahead. Slip five moves above a ledge. An adjacent teammate within four moves with 20+ grip can brace before the 1.65 second swing ends. A catch loses one move. Repeat unbraced to check a one-step drag for a nearby teammate off a ledge. Test Detach and disconnect while dangling.
3. Both reach row 6. Ask for lift, then accept on the other phone with at least 60 grip. Expect 15 upfront, 9 extra per move and 0.8s extra per hold. Verify release at next ledge, on fall and detach.
4. Try delayed input, repeated taps, reset and disconnect. Server checks row, seed, grip and time. Button feedback is local. Movement waits for server acknowledgement. Check late taps near gust changes and if a catch feels unfair. No client prediction or rewind yet. The rope constrains rows and draws beams. Falls are scripted on anchored roots. Check overlapping avatars and poses on R6 and R15.
5. Studio Output prints events. In the separate published test experience verify AnalyticsService custom events prefixed Wall_ with team size in field 01. Join, LeftBeforeClimb, FirstClimbSeconds, Start, Fall, Catch, Carry, Finished and Abandoned (elapsed seconds for both), SecondRun (first move of second attempt this session). Abandonment relies on disconnect and can miss abrupt shutdown. SecondRun cannot tell if a friend prompted a replay. Use observer notes.

Run texlua test.lua from this directory to test the pure rules. No Studio or device tests have been run by the author here. Real Android validation is required. Do not lengthen cooldowns to force a 15-minute run.
