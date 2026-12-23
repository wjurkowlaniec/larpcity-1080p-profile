# Optimization log

## December 23 Vodka v0.9.1 upgrade

Installed the [v0.9.1 portable Windows release](https://git.vodka.build/skuza/vodka/releases/tag/v0.9.1) alongside v0.8.1. Verified the package against the published SHA-256, checked the copied D3D12 and NVIDIA components with the release's runtime installer, and verified all 42 files in the copied profile against their originals. The player keeps the previously configured PS5 Pro values. This upgrade does not reapply the redesigned graphics preset.

Verified the new executable, the desktop launcher's profile path, and the binding stage with zero missing imports. Gameplay and FPS were not measured. The two versions share the existing cache through a directory junction. Copies of the previous launch script and pipeline indexes are in the local upgrade backup. Each version has a separate save directory. Before rolling back and resuming play, transfer any newer saves from the active profile.

## December 20 Vodka v0.8.1 upgrade

Installed the [v0.8.1 Windows portable release](https://github.com/skuza-oss/vodka/releases/tag/v0.8.1) alongside v0.7.5. Verified the ZIP against GitHub's SHA-256 digest and copied the previous cache. Verified the migrated settings, save and storage files by hash before launch. The D3D12, DLSS and Streamline components already matched the release's runtime versions.

The first run still showed shader preparation at 70% after 145 seconds, with 68,665 of 97,741 pipelines ready. The retry set `LARP_LAZY_PIPELINES=1`, loaded the Full House snapshot and completed the timed walk and camera sweep. The log confirmed a 1920×1080 swap chain, VSync on, Neural Rendering active and zero queued pipelines across the sampled route. The preset requested DLAA, 125% draw distance and Frame Generation off. The route ended without a GPU device error.

| City route | Rendered FPS across windows | Mean window FPS | Window p95 range | Longest frame |
| --- | ---: | ---: | ---: | ---: |
| v0.7.5, December 15 | 58.9–60.0 | 59.9 | 16.8–18.0 ms | 23.7 ms |
| v0.8.1 with selective startup, December 20 | 52.2–60.0 | 56.5 | 17.2–23.5 ms | 29.5 ms |

Each row covers 13 sampled windows on the same scripted city route. The v0.8.1 result is one short run. On request, the desktop shortcut was set to v0.8.1 with selective startup. The old runtime, cache and pre-upgrade saves remain in the v0.7.5 directory. To roll back, first close the game and back up the active v0.8.1 `saves` and `storage`. Migrate those directories before continuing on v0.7.5 so any progress after the upgrade follows the player.

## December 15 build and image-quality comparison

See the [December 15 comparison](DECEMBER-15-BUILD-COMPARISON.md) for the archived reference build, newly verified candidates and benchmark results.

See the [60 FPS Vodka quality comparison](VODKA-QUALITY-2026-12-15.md) for the evening tests with VSync and Neural Rendering.

## December 15 Vodka movement check

Vodka v0.7.5 ran at 1920×1080 with Series S, DLSS Ultra Quality, DLSS 5 Neural Rendering active and FG off. The Full House run `20261215-motion-vodka-full-house` used the [movement benchmark](MOVEMENT-BENCHMARK.md) with screenshots. The before/after images show Jason walking from the mural wall to the crossing. Images 120–127 seconds show the mural circling out of view and returning at the same crossing, which confirms a full camera turn.

| Full House phase | Whole windows | Rendered FPS range | Window p95 range | Longest frame |
| --- | ---: | ---: | ---: | ---: |
| Forward walk | 2 | 60.0 | 17.0 ms | 17.5 ms |
| Camera sweep | 2 | 58.7–59.9 | 18.4–23.3 ms | 27.0 ms |
| Walk and pan | 3 | 59.0–60.0 | 16.9–19.8 ms | 24.3 ms |

The walk-to-sweep window had one pipeline pending and 58.8 FPS. The first city window included a 633.3 ms frame before the measured route. The user-facing save was copied and checked by hash. All motion runs use separate working copies. The existing LarpCity build and warm cache are the rollback reference.

| Fixture | Rendered FPS across route windows | Window p95 range | Longest frame on route | Verification |
| --- | ---: | ---: | ---: | --- |
| Full House | 58.7–60.0, 13 windows | 16.9–23.3 ms | 27.0 ms | Walk to the crossing, full camera turn, then walk to the storefront. |
| Waterfront | 60.0, 13 windows | 17.0–17.2 ms | 26.4 ms | Short walk on the terrace and full turn past the house, trees and water. |
| Leonida Keys | 60.0, 13 windows | 17.0–17.3 ms | 21.7 ms | Camera turn confirmed. Movement remained by the bathroom doorway, so this is a limited interior check. |

The table includes windows overlapping adjacent phases. Waterfront had a 62.0 ms frame at scene entry. Leonida Keys had a 659.4 ms frame at entry and a short pipeline compilation indicator during its sweep, between the periodic queue samples. These runs cover about one minute of timed checks per fixture. They support trying the 60 FPS Vodka profile and retaining the LarpCity fallback for longer sessions.

The import check `20261215-motion-vodka-migrated-progress` loaded a working copy of the playing save. Screenshots confirmed movement across the room and a full camera turn. All 13 route windows reported 60.0 rendered FPS and 17.0 ms p95, with a longest frame of 19.4 ms. A 670.6 ms frame occurred before the route during scene entry. The runtime confirmed Neural Rendering at 1920×1080, the log contained no matching GPU or audio endpoint error lines, and the process closed. Audio playback and long-session stability were outside this check.

After the run, all 12 save files and three storage files still matched the pre-import SHA-256 checks in both live profiles. The desktop `GTA6` shortcut now targets Vodka. `GTA6 - LarpCity` points to the original launcher and its warm cache. Progress from later sessions is written to the profile used for that session.

The player reported a horizontal split during 60 FPS play at 1920×1080 and 60 Hz and liked Vodka's controller response with VSync off. The latest preference is to enable VSync. The play launcher sets `LARP_VSYNC=1` alongside `LARP_NO_TEARING=1`. Controller latency and the effect of enabling VSync were unmeasured. [Vodka v0.7.5 presentation code](https://github.com/skuza-oss/vodka/blob/v0.7.5/crates/larp-gpu/src/host.rs#L14785-L14815)

### Image quality options reviewed on December 15

- **More distant detail.** Vodka v0.7.5 offers `draw_scale` at 100%, 125% and 150% in F10. A 100% to 125% trial would test object and grass detail in the city and at the waterfront with crowd density, traffic and DLSS held fixed. [Vodka settings](https://github.com/skuza-oss/vodka/blob/v0.7.5/crates/larp-game/src/settings.rs#L665-L674)
- **Sharper image.** Native / DLAA at 1080p is an experimental Series S option. Test it independently and verify effective resolution in F9 because the runtime can fall back to Quality. [Vodka documentation](https://github.com/skuza-oss/vodka/blob/v0.7.5/README.md#native-dlss-frame-generation-on-rtx-20304050-built-in-mfg-unlocker)
- **No Filter v1.0.0.** Open-source Luau script for game build 1.0.2.1 using VISE. It removes the warm yellow-green tint and vignette. This is a color and post-processing change. [No Filter](https://github.com/keiranross/nofilter) · [VISE v0.6.0](https://github.com/letilav0/VISE/releases/tag/v0.6.0)
- **HDR Larp v1.3.0.** ReShade add-on for HDR10 and RenoDX tone mapping on D3D12 Larp forks. Test Vodka's built-in HDR first on an HDR-capable output. Compatibility of the add-on with this exact 1080p Vodka profile is unverified. [HDR Larp](https://github.com/sov87/hdr-larp/releases/tag/v1.3.0)
- **Ultimate Leonida 1.0.1.** The creator lists Vodka support and combines OptiScaler DLSS 5 with a ReShade preset. The reference profile already runs Vodka's native Neural Rendering. [Author's release](https://www.patreon.com/UltimateGraphics/posts/gta-6-ultimate-1-178017576)
- **Vodka PRO v0.7.0-pro.2.** An unmaintained fork from the older Vodka 0.7.0 base. The author describes changes to ray-traced shadows, reflection reconstruction and clouds. This would require its own runtime and a matched route benchmark. [Project and maintenance status](https://github.com/GCSC666/VODKA-PRO) · [Release](https://github.com/GCSC666/VODKA-PRO/releases/tag/v0.7.0-pro.2)

## Reference sessions, December 2026

The tests used Windows, an RTX 5090, driver 621.47, a Core Ultra 9 285K and 128 GB RAM. The reference output was 1920×1080 at 60 Hz. The LarpCity build comparison below used Series S, DLSS Performance, FG off and warmed caches in Full House. Each run started from the same copy of the save with a timed walking sequence. Traffic and collisions could change the end position. The reported p95 in this table is the mean of the per-window p95 values across 20 gameplay windows.

| LarpCity Windows NVIDIA build | Scenario and outcome | Rendered FPS | Mean window p95 |
| --- | --- | ---: | ---: |
| [v1.2.6-rc.2](https://github.com/larpcity/larp/releases/tag/v1.2.6-rc.2) | Separate prologue run after warm-up, including the first gameplay window. Excluded from the Full House comparison. | 13.44 | — |
| [v1.3.0-rc.1](https://github.com/larpcity/larp/releases/tag/v1.3.0-rc.1), `a6a5cf9` | Full House baseline and selected reference runtime. | 44.69 | 36.87 ms |
| [v1.3.0 stable](https://github.com/larpcity/larp/releases/tag/v1.3.0) | Full House candidate. | 39.61 | 40.98 ms |
| [v1.3.1-rc.2](https://github.com/larpcity/larp/releases/tag/v1.3.1-rc.2) | Full House candidate. | 39.19 | 41.29 ms |
| [v1.3.1-rc.3-test1](https://github.com/larpcity/larp/releases/tag/v1.3.1-rc.3-test1) | Full House candidate. | 31.82 | 49.10 ms |

Other runs on v1.3.0-rc.1 with FG off reached 51.14 rendered FPS in a five-minute prologue run, 47.53 in the Leonida Keys house and 44.77 around Starlet Motel. The slow waterfront view reached 33.7–34.2 FPS. A short drive and a water transition were also observed. A longer city drive and rural route would expand coverage.

| Other candidate | How far the test got |
| --- | --- |
| Vodka v0.4.6, v0.4.8 and v0.4.9 | Isolated starts ended with exception `0x80000003` before a valid gameplay window. The [v0.4.9](https://github.com/skuza-oss/vodka/releases/tag/v0.4.9) cold-cache retry also failed. |
| kilo-nvidia landing11 | Reached a 3D scene on a cold cache. The warm retry hit `0x80000003` after an audio endpoint warning. No comparable gameplay score. |
| VIctory-RTX v4.2.2 | Isolated startup check. No comparable gameplay score was recorded. |
| AmericasLauncher v2.5.5 and v2.6.2 | Launcher versions evaluated separately from the LarpCity runtime. No independent rendering score. |
| LarpCity v1.3.1-rc.4 and [v1.3.1 stable](https://github.com/larpcity/larp/releases/tag/v1.3.1) | Release notes reviewed. Neither build has a result in the recorded Full House series. |
| Local v1.3.0-rc.1 with a Windows display power request | Live-session check. Windows reported `ES_DISPLAY_REQUIRED` active. Gameplay continued after two manual display power cycles and Windows recorded zero HDMI endpoint changes in that interval. Recovery after actual endpoint loss remained unverified. [Audio issue and related upstream patch](https://github.com/larpcity/larp/issues/5095) · [PR #919](https://github.com/larpcity/larp/pull/919) |

## Decisions and follow-up

- **Retain v1.3.0-rc.1 as the measured reference.** It led the recorded Full House comparison. A fair next release test pairs it with a newer official NVIDIA build on warmed caches, using a city route and the slow waterfront view.
- **Check CPU power before lowering image quality.** On this PC, a prologue control measured 30.19 rendered FPS. Changing only AC CPU energy preference on the test plan produced 49.50 and 49.80 FPS on repeats, then 49.90 on the active plan. The result is specific to that machine and power configuration. The Gen4 telemetry did not establish a bandwidth bottleneck. A Gen4 versus Gen5 test would require the same RAM and power settings.
- **Keep FG trade-offs visible.** On Full House, Streamline DLSS FG 2× went from 44.69 to 44.29 rendered FPS and about the same average window p95. Taco Bomb fell from 52.05 to 46.73 rendered FPS. The later gameplay preset in this repository uses DLSS Ultra Quality and DLSS FG 2×, with about 30 rendered FPS and about 60 with FG reported by the player. Those later figures describe a play session. Use the controlled FG-off runs for build comparisons. Input latency was not instrumented.
- **Separate visual issues from throughput.** Default GI avoided the purple and green speckles seen with GI Ultra. Raising object detail distance from 0.25 to 0.5 was a later local setting change without a recorded matched A/B. The shipped 0.25 remains the reference. [GI issue](https://github.com/larpcity/larp/issues/4952)
- **Label experimental mods.** The OptiScaler-DLSS5 1.3.0 neural-rendering test reached Full House. NR on and off measured 37.23 and 35.85 rendered FPS respectively, with different draw counts. Treat that as a feature check. Use matched scenes and repeat runs to estimate performance cost.

## Append an entry after each comparison

Copy the template into this log. Add the test date and run IDs so another agent can recover the local files. Record unknowns explicitly. Keep machine-specific file paths, account identifiers and saved game data in the ignored local run folder.

```markdown
### YYYY-MM-DD — change under test

- Goal and hypothesis
- A / B and the single variable changed
- Runtime version and executable SHA-256, game version, OS, driver and hardware
- Effective profile, output and render size, FG mode/backend, mods and environment overrides
- Save label, start position, camera/input route and scene verification
- Cache state, warm-up, measurement interval and repeat count
- A / B rendered FPS, measured FG output, slowest window, p95/p99 and measurement source
- Stutters, artifacts, responsiveness, audio, crashes and save behavior
- Local run IDs, relevant timestamps and sanitized log excerpts
- Decision, previous value for rollback and next useful experiment
```
