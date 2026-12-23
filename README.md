# GTA VI 1080p profiles for Windows NVIDIA

## Preferred launch with Vodka

The GTA6 shortcut on the reference PC launches **Vodka v0.9.1 at 1920×1080 with a 60 FPS target, DLAA, 125% draw distance, DLSS 5 Neural Rendering and VSync**. Frame Generation is off. The shortcut uses the existing PS5 Pro graphics overrides and starts the title in Series X mode. [December 23 upgrade notes](docs/OPTIMIZATION-LOG.md#december-23-vodka-v091-upgrade)

For a new installation, install [Vodka v0.9.1](https://git.vodka.build/skuza/vodka/releases/tag/v0.9.1) and use **System → Runtimes** to install NVIDIA DLSS and Neural Rendering. Run the launcher from PowerShell 7 with your own paths. The reference PC shortcut enables selective pipeline loading to avoid replaying the entire imported pipeline list on startup. If you've already applied the PS5 Pro graphics settings in Vodka, pass `-ConsoleModel series-x` to select the corresponding console model.

```powershell
$env:LARP_LAZY_PIPELINES = '1'
.\Start-Vodka.ps1 -VodkaRoot 'D:\Vodka' -GameDirectory 'D:\MyGame'
```

Use `-PrepareOnly` to create the profile. For a first import, copy `saves` and `storage` from a closed, backed-up installation into `Vodka\data\7952987A`. The launcher uses Vodka's own cache and writes logs to `.local/logs`.

## LarpCity fallback profile

The earlier story session on the RTX 5090 reported **about 30 rendered FPS and about 60 FPS with DLSS Frame Generation 2×** at 1920×1080 on a 60 Hz display. On the reference PC, use the desktop shortcut **GTA6 - LarpCity** for this profile.

| Component | Reference setup |
| --- | --- |
| LarpCity | [v1.3.0-rc.1 Windows NVIDIA](https://github.com/larpcity/larp/releases/tag/v1.3.0-rc.1) |
| Hardware | RTX 5090, driver 621.47, Core Ultra 9 285K, 128 GB RAM, PCIe Gen4 ×16 |
| Output | 1920×1080 at 60 Hz, borderless |
| Console profile | Xbox Series S |
| Upscaling | DLSS Ultra Quality |
| Frame generation | DLSS 2× |
| Global illumination | Game default (Medium on the reference profile) |
| Object detail distance | 0.25 |
| NVIDIA shader heap | 2048 MiB for `larp.exe` |

### LarpCity setup

1. Install LarpCity from its [official releases](https://github.com/larpcity/larp/releases) and configure your own lawfully obtained game files. The reference release is an **UPDATE** package. Follow its release notes for the required base installation.
2. Set the target display to **1920×1080 at 60 Hz** in Windows.
3. Clone or download this repository, then run the following from its folder in PowerShell 7 (`pwsh`). Use your actual Larp and game directories.

```powershell
.\Start-Larp.ps1 -LarpRoot 'D:\Larp' -GameDirectory 'D:\MyGame'
```

If the installation already has a configured `game-dir.txt`, omit `-GameDirectory`. Add `-PrepareOnly` to validate the paths and install the preset without starting the game.

### LarpCity profiles and saves

The launcher creates `.local/data/7952987A/settings.ini` on first use and reuses that profile on later starts. Saves stay under `.local/data/7952987A/saves`. Existing settings in that profile take precedence so changes from F10 persist. Back up the entire profile before moving it. Use `-DataRoot 'D:\Larp\data'` to reuse an existing Larp data folder and its saves and settings.

The script uses the installed runtime's cache. Logs from this launcher go to `.local/logs`. **F10** opens settings and **F9** controls the performance overlay.

### Returning to LarpCity after playing in Vodka

To roll back after playing, back up both profiles with the game closed. Transfer the latest `saves` and `storage` together into a fresh LarpCity profile before opening it. Keep the two runtime caches with their respective builds. Each launcher retains the progress from its own profile between sessions.

## Agent-driven optimization

Use the [agent guide](AGENTS.md) to reproduce the optimization loop with copied saves, fresh test profiles and controlled A/B comparisons. The [movement benchmark](docs/MOVEMENT-BENCHMARK.md) includes sample save sources and a repeatable route. The [optimization log](docs/OPTIMIZATION-LOG.md) records the builds tested, measured results, limits and a template for future runs.

## Stability notes

- Keep Global Illumination at the game's default. Ultra produced green and purple speckles on interior surfaces in the reference setup. The same issue was reproduced upstream. [LarpCity #4952](https://github.com/larpcity/larp/issues/4952)
- The reference RTX 5090 uses LarpCity's documented 2048 MiB shader heap setting. If you need it, apply it separately from an administrator PowerShell using your installed `larp.exe`. [LarpCity troubleshooting guide](https://github.com/larpcity/larp/blob/v1.3.0-rc.1/docs/troubleshooting-and-crashes.md#2-detailed-fixes-for-common-errors)

```powershell
& 'D:\Larp\bin\larp.exe' nv-profile --mb 2048
& 'D:\Larp\bin\larp.exe' nv-profile
```

This repository contains the launcher and configuration. LarpCity, game files, drivers, cache and saves come from your own installation.
