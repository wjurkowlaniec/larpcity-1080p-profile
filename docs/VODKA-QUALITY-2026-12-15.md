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

The second run applied `draw_scale=125%`. Both Ultra Quality passes evaluated Neural Rendering at 1920×1080 with depth and motion vectors at 1472×832. The Native pass created a DLSS feature at 1920×1080 input and output and evaluated Neural Rendering with depth and motion vectors at 1920×1080. Traffic differed across takes. Mean draw counts were 6,223 for the reference, 5,724 at 125%, and 6,183 for Native. The reference had a 661.5 ms frame during scene entry before the timed route.
