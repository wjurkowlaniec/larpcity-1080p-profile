# Vodka 1080p quality comparison, December 15, 2026

The play target is 60 rendered FPS at 1920×1080 and 60 Hz with VSync and DLSS 5 Neural Rendering. Frame Generation is off. The reference starts Vodka v0.7.5 with Series S and DLSS Ultra Quality. [Vodka release](https://github.com/skuza-oss/vodka/releases/tag/v0.7.5)

Each run restores its own copy of an established save. The same controller script captures a stationary view, forward movement, a camera sweep and walking while panning. A separate backup preserves the original playing profile. Test logs and captures are local under `.local/benchmarks/20261215-evening-vodka/`.

The render log confirmed `tearing=false vsync=true sync_interval=1` for the reference. These measurements describe the renderer. The tests use still captures of the game window and do not measure display scanout or input latency.

## First city passes

| Run | Mean FPS | Lowest window | Window p95 range | Longest frame during route | Gameplay windows |
| --- | ---: | ---: | ---: | ---: | ---: |
| `01-city-reference` | 59.88 | 59.2 FPS | 16.9–19.3 ms | 44.0 ms | 13 |
| `02-city-draw125` | 59.95 | 59.3 FPS | 16.7–17.4 ms | 23.9 ms | 13 |
| `03-city-native` | 59.95 | 59.4 FPS | 16.7–17.9 ms | 23.3 ms | 13 |
| `04-city-draw150` | 60.00 | 60.0 FPS | 16.7–17.3 ms | 22.8 ms | 13 |

The logs confirmed `draw_scale=125%` and `150%` in the respective trials. The Ultra Quality passes evaluated Neural Rendering at 1920×1080 with depth and motion vectors at 1472×832. The Native pass created a DLSS feature at 1920×1080 input and output and evaluated Neural Rendering with depth and motion vectors at 1920×1080. Traffic differed across takes. Mean draw counts were 6,223 for the reference, 5,724 at 125%, 6,183 for Native, and 5,582 at 150%. The reference had a 661.5 ms frame during scene entry before the timed route.

## Waterfront and visual options

| Run | Mean FPS | Lowest window | Window p95 range | Longest frame during route | Gameplay windows |
| --- | ---: | ---: | ---: | ---: | ---: |
| `05-waterfront-reference` | 60.00 | 60.0 FPS | 16.7–17.2 ms | 17.8 ms | 13 |
| `06-waterfront-draw125` | 60.00 | 60.0 FPS | 16.8–17.2 ms | 19.3 ms | 13 |
| `07-waterfront-native` | 60.00 | 60.0 FPS | 16.8–17.2 ms | 19.0 ms | 13 |
| `08-waterfront-rr` | 60.00 | 60.0 FPS | 17.0–17.2 ms | 19.3 ms | 13 |

All four runs held VSync and evaluated Neural Rendering while turning from the terrace toward the islands. Native processed the full 1920×1080 render and produced better-defined distant foliage in the sampled frames. The camera angles varied slightly during the sweep. Scene-entry frames of 763.5–768.1 ms occurred before the timed routes in the first three runs.

Ray Reconstruction used the NVIDIA-signed `nvngx_dlssd.dll` in an isolated DLSS directory. The log shows preset F creation, the Ray Reconstruction color-bias path and the regular DLSS fallback being prepared. The longest scene-entry frame was 1,091.3 ms. Still captures showed a different reflection resolve, with camera angle and lighting variation limiting the comparison. Its frame timings and image observations did not justify adding it to the preferred profile. [Vodka Ray Reconstruction notes](https://github.com/skuza-oss/vodka/blob/v0.7.5/CHANGELOG.md)

`09-city-nofilter` ran No Filter v1.0.0 with VISE v0.6.0 in a separate copy of the stock runtime. The mod log confirmed all 11 vignette overrides and both color-filter overrides. The city looked brighter and paler in the sampled frames. Across 13 gameplay windows this profile averaged 57.72 FPS, with a 53.0 FPS minimum, 16.9–26.0 ms window p95 and a 30.2 ms longest frame on the route. The test measures the VISE and No Filter combination. [No Filter release](https://github.com/keiranross/nofilter/releases/tag/v1.0.0) · [VISE release](https://github.com/letilav0/VISE/releases/tag/v0.6.0)

## Combined settings and alternative renderer

| Run | Mean FPS | Lowest window | Window p95 range | Longest frame during route | Gameplay windows |
| --- | ---: | ---: | ---: | ---: | ---: |
| `11-waterfront-native150` | 60.02 | 60.0 FPS | 17.0–21.1 ms | 37.2 ms | 13 |
| `12-city-native150` | 59.65 | 57.2 FPS | 16.9–20.2 ms | 25.0 ms | 13 |
| `13-interior-native150` | 60.00 | 60.0 FPS | 16.8–17.1 ms | 22.8 ms | 13 |
| `14-city-pro-retry` | 57.93 | 51.0 FPS | 17.0–20.9 ms | 72.9 ms | 13 |
| `15-waterfront-native125` | 60.00 | 60.0 FPS | 16.7–17.2 ms | 18.9 ms | 13 |
| `16-city-native125` | 59.92 | 58.9 FPS | 16.8–18.0 ms | 23.7 ms | 13 |
| `17-waterfront-native150-repeat` | 60.00 | 60.0 FPS | 16.8–16.9 ms | 18.1 ms | 13 |

`10-city-pro-cold` used the Vodka PRO v0.7.0-pro.2 renderer and its shader pack in a separate installation. The released archive matched its published SHA-256. The test used the verified Direct3D and DLSS libraries from the reference suite, with the fork's bundled post-processing wrappers omitted. At 482.6 seconds the startup queue still had 8,361 pipelines pending. The timed input never reached gameplay in this attempt. [Vodka PRO release](https://github.com/GCSC666/VODKA-PRO/releases/tag/v0.7.0-pro.2)

On retry the fork drained the remaining startup queue and entered Full House. Its own Ray Reconstruction path logged a successful preset F evaluation. This renderer comparison had Neural Rendering off. Five windows fell below 58 FPS and two sampled windows still had pipelines pending. The reference Vodka held a higher floor with Neural Rendering active.

DLAA with 150% draw distance kept 60 FPS over the waterfront route and in the Leonida Keys interior check. The interior camera sweep stayed near the terrarium because movement met nearby geometry. In the city the 150% combination had a 57.2 FPS window during the sweep. The higher draw-distance setting is therefore compared against 125% with the same DLAA setting and a waterfront repeat.

DLAA with 125% draw distance passed both short routes. The logs confirm full-resolution input, Neural Rendering and VSync. The 150% waterfront repeat improved from 37.2 to 18.1 ms at 60 FPS. The city route had a better frame-rate floor at 125%, so the longer trial uses 125%, the 1080p target and default global illumination.

## Longer session

`18-city-soak` began with the timed movement route and repeated camera sweeps through the surrounding city scene. The player returned during the test and asked to stop it after approximately 29 minutes, then selected the look of that profile. Across 314 gameplay windows, the average was 59.66 FPS and the minimum was 49.9 FPS. Two long frames occurred near the end within a second of each other and the largest was 329.9 ms. The log recorded no GPU device loss or audio endpoint error. The scheduled 45-minute duration and follow-up reference comparisons were cut short.

The active play profile now uses DLAA and 125% draw distance. A read-only comparison after the test verified the 15 save files and three storage files against the pre-test backup. The same Vodka v0.7.5 executable and its warm cache start through the `GTA6` shortcut. The original playing profile is backed up locally. Restoring `upscaler_mode = ultra quality` and setting `draw_scale = 100%` reproduces the previous image settings.
