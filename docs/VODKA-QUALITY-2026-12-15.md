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
