# December 15, 2026 build and image-quality comparison

The play target is 1920×1080 at 60 Hz with Series S and DLSS Frame Generation 2×. The reference PC has an RTX 5090 and uses DLSS Ultra Quality. Compare the rendered frame rate, the slowest windows of the city route and the actual FG backend. The test profiles start from copies of the same Full House save.

## Rollback

Before opening a newer build, the existing v1.3.0-rc.1 `Larp` directory was copied locally with the executable, configuration, saves, storage, mods and its shader and pipeline cache. The archive contains 101,459 cache files totaling 11,575,591,799 bytes. A read-only directory comparison found no differences at the time of copying. The executable and settings hashes also matched. Each candidate gets a separate runtime and cache. The archive is retained as a ready-to-copy folder so the reference build can be restored with its warm cache.

## Candidates checked against upstream releases

| Candidate | Reason to test | Evidence at preparation |
| --- | --- | --- |
| [LarpCity v1.3.1 stable](https://github.com/larpcity/larp/releases/tag/v1.3.1) | NVIDIA mesh rendering and sun-shadow fixes. Useful stable comparison. | NVIDIA FULL asset verified with the upstream SHA-256. |
| [LarpCity v1.4-rc.1](https://github.com/larpcity/larp/releases/tag/v1.4-rc.1) | Test build with ray-tracing fixes and changes relevant to shadow, smoke and fire rendering. The first run needs a full shader rebuild. | NVIDIA FULL asset verified with the upstream SHA-256. |
| [Vodka v0.7.5](https://github.com/skuza-oss/vodka/releases/tag/v0.7.5) | Alternative runtime with experimental DLSS Neural Rendering and optional Reflex 2 Frame Warp. | Portable asset verified with the upstream SHA-256. |
| [Darner v2026.12.14.08](https://github.com/tyr0nsur/Darner/releases/tag/v2026.12.14.08) | Adds supersampling for a sharper image. The release notes list a compatibility limitation with NVIDIA Streamline FG. | Release reviewed. |

The archived reference is separate from the reproducible settings preset in this repository. For the controlled build comparisons, the test launcher disables external mods and sets object detail distance to 0.5. The 0.75 test changes only that setting. Neural Rendering is evaluated separately and requires an execution log showing that the model actually ran.

## Measured reference

| Local run ID | Output and FG | Mean rendered FPS | Slowest window | Window p95 range |
| --- | --- | ---: | ---: | ---: |
| `reference-050`, v1.3.0-rc.1 | 1080p, DLSS Ultra Quality at 1472×832, DLSS FG 2× confirmed | 30.0 | 30.0 FPS | 33.4–33.5 ms |
| `reference-075`, v1.3.0-rc.1 | Same output and FG, object detail distance 0.75 | 30.0 | 30.0 FPS | 33.4–33.5 ms |
| `reference-native`, v1.3.0-rc.1 | 1080p, DLSS Native at a reported 1920×1072 after alignment, DLSS FG 2× confirmed, object detail distance 0.5 | 30.0 | 30.0 FPS | 33.4–33.5 ms |
| `rc14-050`, v1.4-rc.1 | 1080p, DLSS Ultra Quality at 1472×832, DLSS FG 2× confirmed, object detail distance 0.5 | 29.97 | 29.8 FPS | 33.5–33.6 ms |
| `stable131-050`, v1.3.1 stable | Same settings as `reference-050`, FG 2× confirmed. Five qualifying windows, below the six-window threshold. | 30.0 | 30.0 FPS | 33.5 ms |
| `vodka075-neural`, Vodka v0.7.5 | 1080p, DLSS Neural Rendering confirmed. Streamline reported one presented frame per game frame. | 60.0 | 60.0 FPS | 16.9–17.1 ms |

Each reference run contributed seven approximately five-second route windows. The reference executable matched the archived hash. The frame measurements are from the game's presentation log and the FG mode is from its creation log. The 0.75 launch logged that the game applied the higher value. Mean draw calls rose from 5,403 to 5,518 per frame, with some scene variation. Object detail distance 0.75 is a reasonable trial on this PC. Longer gameplay and a visual comparison of distant objects are still open.

DLSS Native kept the average and the window p95 range, with a longest frame of 41.5 ms in the measured route (reference 33.6 ms). This is a separate image-quality option from the higher distance setting. The two were not combined in the measured trials.

## First v1.4-rc.1 start

`rc14-warmup` used a fresh cache. It verified the 1080p launch, scripted controller and 2,048 MiB NVIDIA driver shader heap. After more than four minutes the loading sequence still showed 80,286 pending pipelines and one draw per frame. The test stopped there, preserving its partial cache for another attempt. The 60 FPS logged during loading is excluded from gameplay results.

`rc14-warmup-retry` reused the partial cache and completed the initial pipeline queue. The subsequent warm route (`rc14-050`) contributed seven windows. Its average matched the reference to rounding and its longest frame in the route was 95.8 ms. Mean draw calls were 4,597 versus 5,403 in the reference, so the scripted runs did not match frame for frame. Keep the existing play profile for now, and test the release candidate separately if its rendering fixes address a specific scene.

The v1.3.1 stable test uses its own cache with a copy of the translated shaders from the previously tested v1.3.1-rc.3-test1. It starts with a fresh pipeline directory. Release notes document changes to some shader programs since that candidate, so the stable runtime still validates the copied artifacts and rebuilds what it needs. [v1.3.1-rc.4 cache notes](https://github.com/larpcity/larp/releases/tag/v1.3.1-rc.4)

`stable131-warmup` stayed in the front end for more than four minutes. The last pre-stop log showed 57,678 pending pipelines and 14 draws per frame. The controlled stop left the cache in its separate runtime directory. The run produced no valid gameplay FPS window.

`stable131-warmup-retry` completed the menu and city pipeline queues. In the warmed `stable131-050` pass, two route windows still had one pipeline in progress and were omitted from the table. Both of those windows also reported 30.0 rendered FPS. One frame took 915.7 ms before the scripted route, in a city window ending 84.9 seconds after launch. The five ranked-window candidates show normal pacing on the route but the run falls short of a full comparison by the preset sampling rule.

## First Vodka v0.7.5 start

`vodka075-warmup` used the official portable package, checked runtime components and a local NVIDIA-signed Neural Rendering model. The log selected `route=SignedNgx` on driver 621.47. That line identifies the runtime path. Successful model execution needs a later gameplay log or capture. The first run made faster progress after about four minutes and still had 5,914 pending pipelines at the last sample, around seven minutes after launch. The partial cache was retained for another start. The log showed an unset shader heap profile for `vodka.exe`. The Windows driver profile was kept as configured.

On `vodka075-warmup-retry`, the remaining queue reached zero and the game entered Full House. At `10:41:52.095 UTC` the log confirmed the first evaluated Neural Rendering frame at 1920×1080 with depth and motion vectors at 1472×832. Several gameplay windows reached 60 rendered FPS during this warm-up check.

On the warm `vodka075-neural` pass, the log confirmed model evaluation again at `11:04:28.460 UTC`. All seven timed route windows had an empty pipeline queue and reported 60.0 rendered FPS. The longest frame in those windows was 18.2 ms. An earlier city-entry window included a 771.6 ms frame. The route showed no matching crash or GPU device error lines and the test process closed at the end.

The profile requested FG 2× and Streamline repeatedly logged `presented_each=1`. The harness marks this run ineligible for the matched FG 2× comparison. The valid observation is the engine's 60 rendered FPS with Neural Rendering active in this Vodka profile. Runtime defaults, rendering paths and draw workloads varied across candidates, so the results cannot isolate the cost of Neural Rendering. No longer session, matched visual captures or input-latency measurement was made in this comparison.

## Decision

Keep the current 1080p playing profile. A read-only check after the tests confirmed that the active data directory still matched the archived configuration and saves and that the executable SHA-256 remained identical. The test cache rebuilds stayed in the candidate directories.

For greater draw distance, trial object detail distance 0.75 on the reference profile. For a sharper image, test DLSS Native as a separate change. The stable LarpCity build is worth a visual check where its NVIDIA shadow and geometry fixes apply. Vodka v0.7.5 is the strongest candidate for a longer 60 FPS session with Neural Rendering given its warm-route result. Test repeated scene transitions and watch for long frames like the one at city entry before switching the playing profile.
