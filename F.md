# Phase F | The living trail

Keep the existing Cota-2 terrain. Restart Rojo with the updated project file, reconnect in Edit mode and start a new play session. Look for `[Yatra F]` in Output. No new terrain bake or stall import is required. Previously installed shop models are reused when available.

## Sound setup

Copy the original sound effects reel with `cp assets/audio/YatraFoley.ogg ~/Documents/`. Upload it once as audio in Creator Hub under the experience owner. Grant the experience access. Leave timing intact, as TrailLife plays individual regions of the reel. In Studio Edit mode replace 123456789 with the audio asset ID, run this in the Command Bar and save the place.

```lua
workspace:SetAttribute("YatraFoley", 123456789)
```

Generic effects are used until the reel loads. The mule call requires the reel or a standalone replacement. The temple bell is an original effect, not a field recording. Wind and market crowd use separate stock IDs. Check Output for permission failures. To override any effect, add a Sound under ReplicatedStorage/YatraAudio with the exact name Temple, Stop, MuleBell, MuleCall, Danda, Hoof, Axe, Wind or Crowd and an authorized SoundId. Wind and Crowd should loop cleanly.

## Studio checks

- Walk the Gaurikund market. Try the gola cart and roadside chai. Equip the danda with Q, walk, stop and jump. Taps should follow grounded steps.
- Listen at each of the seven bell frames, then walk away. Check headphone direction and falloff as a pair of mules passes. Walkers, animals and four-carrier palkis are cosmetic and nonblocking.
- Test both walls with the free expedition kit. Use G, gamepad Y or the axe prompt, then repeatedly tap Plant or Left Shift. Pause to regain stamina. Repeat with the E rope prompt. Rappel on descent.
- Enter the last tenth of the ridge. Expect a five-second snow warning, then recurring 15 seconds of lower wind, six seconds of warning and four seconds of strong gusts. Late entrants skip an incomplete warning cycle. Clip to gold before impact. Staying close matters because the tether releases beyond 13 studs. Check the protected crossing and summit, then return to the temple and check clear visibility.
- Repeat with two clients and on mobile. Check audio permissions in the published experience, touch prompts, clipping, frame time and actual gust displacement under latency.
