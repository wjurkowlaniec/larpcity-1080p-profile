# Movement benchmark after loading a save

Use a copy of a known save for each run. Keep the original save profile outside the run directory and use a separate run directory for every attempt. Close any running game before starting the benchmark.

## Save fixtures

| Fixture | Start and route | Source archive |
| --- | --- | --- |
| `full-house` | Jason by the murals on a city street. Walk toward the pedestrian crossing, sweep the camera and continue into view of traffic. This is the city fixture. | [After Full House, chapter 3](https://libertycity.net/files/gta-6/248575-after-the-full-house-mission-chapter-3.html), SHA-256 `433E20DDB44B463BA1889111B8DF66605D500507F84104F0A543B026585D05F9` |
| `waterfront` | Community slot `SARC0004`, with an open view of water, vegetation and islands. Use the shoreline as a reference and keep the walk on accessible ground. | [LarpCity community saves](https://github.com/larpcity/larp/discussions/916), SHA-256 `FFFD65D4FD6F9186A9198ABCD4D392F36AC3193AA1AF6F4506A9C07290AE753F` |
| `leonida-keys` | `SARC0000`, inside the house. Walk across the room, spin and continue toward the doorway. Record any collision that cuts the path short. | [Leonida Keys starter save](https://libertycity.net/files/gta-6/249341-starter-save-with-40000-v1-0.html), SHA-256 `E7DEAE24D490ECDF68FF1ACCF1D0523814D444995BB0E74928205B0CB0F4B54E` |

Extract or import the fixture into an isolated `7952987A` directory. Preserve the save's Xbox profile layout. For single-slot cases keep all three files of that slot together with the compatible profile records. Supply `storage` from your local test profile if the archive lacks it. Copy the runtime-specific preset to `settings.ini` in the fixture. The three historical scene locations were checked under LarpCity. Report the scene that actually loads under the runtime being tested. On the reference PC, the ready-to-run fixtures are under `.local/test-saves/` in this checkout. Git tracks the source links, expected hashes and route instructions.

## Run and score

```powershell
.\benchmarks\Run-Route.ps1 -Runtime Vodka -RuntimeRoot 'D:\Vodka' `
  -GameDirectory 'D:\MyGame' -Snapshot 'D:\TestSaves\full-house\7952987A' `
  -RunDirectory '.local/benchmarks/vodka-full-house-01' -Capture
```

The runner clones the fixture, presses Continue at 30 seconds and starts the route at 95 seconds. It holds the same camera and character inputs for each replay. Adjust `-ContinueSeconds` and `-RouteStartSeconds` after observing a different boot sequence. If the scene has not loaded before movement starts, record the attempted load and rerun with corrected timing. Compare A and B with the same input timings relative to gameplay and the same camera sensitivity. For the preferred Vodka profile, set `$env:LARP_VSYNC = '1'` in the benchmark shell. The runner keeps local stdout, stderr, the input schedule, executable and fixture hashes, timing per window and optional screenshots from the display with the game window. It records both the requested VSync and the presentation mode reported by the runtime. Disable `-Capture` for a telemetry-only performance repeat after verifying the route.

`-DlssDirectory` selects an isolated directory of verified DLSS components when a candidate requires an additional optional DLL. `-CacheRoot` accepts an existing cache directory for an identical runtime executable, such as a separate test copy with a mod. Use a separate cache for a different build.

The [input schedule](../benchmarks/walk-and-spin.json) is 10 seconds stationary, 15 seconds of forward movement, 15 seconds of camera sweep, then 20 seconds combining walking and panning. A long right-stick input requests a sweep. A complete turn is confirmed when a visible landmark cycles through the view and returns, or from the heading in a video. In tight interiors, pass `-Route` with a copy of the input schedule adjusted for the room and use it in both runs. If the camera is obstructed, the character stays still, or a cinematic starts, record the affected phase and exclude the run from a validated movement comparison.

Record load timing and first-scene hitches separately. During movement keep slow windows and single long frames, including streaming or new pipeline work. Quote rendered FPS, minimum window FPS, the range of window p95 values, the longest frame, and the number of windows per phase. Label windows that straddle two phases. Explain if screenshots were captured during timing and record whether audio, saves and the controller behaved normally. Confirm the actual FG backend and DLSS model in the log.
