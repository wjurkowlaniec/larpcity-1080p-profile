# Agent guide for optimizing the 1080p profile

Use this workflow when asked to tune, benchmark or update this profile. Start from the [README](README.md) and read the [optimization log](docs/OPTIMIZATION-LOG.md) before choosing an experiment. Treat `preset/settings.ini` as the shipped reference. Use the user's resolution, refresh rate and priorities as the acceptance criteria. For the reference PC, target a consistent 30 rendered FPS with headroom in difficult scenes, then assess delivery at 60 Hz with Frame Generation (FG) 2× and the user's preferred image quality.

## Set up a fair comparison

1. Identify the runtime's version, executable SHA-256, game build, driver, GPU, CPU, display and current profile. Record the active saves and settings location, mods, command-line options and effective `LARP_*` variables. Check each option against the chosen build and verify important settings in the launch log. Check official release notes and relevant issues for new candidates when beginning a new optimization pass.
2. Before starting a benchmark, confirm the player has finished their session. Use one game instance at a time. Take an idle snapshot of `saves`, `storage` and `settings.ini` outside the active profile. Restore the same snapshot into a new test profile for each run. Keep candidate builds and their caches separate. Record first-start compilation separately and warm each build to a comparable state before timing it.
3. Use a short prologue run to verify launch, input and logging. Choose a repeatable route in a busy street and at least one route in an interior or at an open waterfront. Use the same save, start position, camera and inputs for both builds. A save title alone cannot identify the scene. Verify the scene by sight and check log timestamps and draw counts for comparable work.

## Run the optimization loop

1. **Measure A.** Run the current reference settings, beginning with FG off to establish the rendered frame rate. Record the scene interval and the cache state. Exclude menus, loading and shader compilation from the gameplay interval. Mark real traversal or autosave hitches separately and retain them in the gameplay result when they occur within that interval.
2. **Choose B.** Form one hypothesis from logs, a known issue or a controlled observation. Change one variable. Candidates include Series S versus X, DLSS scale, a single graphics option such as object detail distance, frame-rate target, a documented scheduling option or a different runtime release. Test a new renderer or backend as its own comparison. A different launcher can run the same renderer. Treat CPU power, PCIe and RAM changes as separate machine experiments when the user requests them, and record the original settings.
3. **Repeat and check.** Repeat A and B on the same route, alternating their order when practical. Collect enough gameplay after warm-up to cover the same interval on both. Use the same instrumentation. Review the worst windows and recheck any apparent win in a second scene. For the leading variant, try a longer session, including an autosave or scene transition. When the scripted input diverges, record the run as incomparable and rerun it on a verified route. If the build never reaches the scene, record the failing stage and exit code.
4. **Test FG separately.** Hold the winning settings and route fixed while comparing FG off and 2×. Confirm the actual backend in the log, particularly when a build can fall back to another generator. Report rendered FPS and FG output separately. On a 60 Hz screen, assess camera motion, artifacts and controller response in motion. Identify any latency measurement explicitly and label subjective feedback as such.
5. **Decide and take notes.** Compare frame times and slow windows alongside average FPS. Check for crashes, artifacts, input issues, audio loss and save behavior. Accept a change only when the improvement holds across repeats and the trade-offs fit the user's goal. Keep the existing preset if the evidence is mixed. Append the result, reason, rollback and next hypothesis to the [optimization log](docs/OPTIMIZATION-LOG.md), including failures and ties. Continue with the next useful option while the session and test budget permit.

## Launch and collect evidence

From the repository root, prepare a new test directory with the existing launcher. `-LarpRoot` points to the chosen runtime. `-DataRoot` points to the parent of `7952987A`, and `-GameDirectory` can be supplied if the runtime lacks `game-dir.txt`.

```powershell
$runtime = 'D:\Larp-builds\reference\Larp'
$runId = '{0:yyyyMMdd-HHmmssfff}-baseline' -f (Get-Date)
$dataRoot = Join-Path $PWD.Path ".local/benchmarks/$runId/data"
pwsh -NoProfile -File ./Start-Larp.ps1 -LarpRoot $runtime -DataRoot $dataRoot -PrepareOnly
```

Copy the frozen `saves` and `storage` into `$dataRoot/7952987A` when the test uses a saved scene. Edit only that run's `settings.ini` to match A or B. The launcher retains an existing settings file. Run the same command without `-PrepareOnly` to start the game. Use a separate PowerShell process for each run because the launcher sets process environment variables and returns the game exit code. The launcher prints the session log path under `.local/logs` and uses the selected runtime's cache.

The original harness launched a tracked process tree, pressed **A** with [LarpCity's timed pad script](https://github.com/larpcity/larp/blob/a6a5cf9279acb4074f829c5f505d0dfc183cb930/crates/larp-hle/src/modules/gameinput/script.rs), identified the loaded scene in the log and played a short stick sequence. It polled for fresh telemetry, kept roughly five-second sample windows and wrote the settings, inputs and results for each run. This repository's normal launcher clears `LARP_INPUT_SCRIPT`. To automate input, use an isolated runner with the chosen build's verified support, enable the input script only for that child process and verify acceptance in its log. If input automation is unavailable, drive the route with the controller and note the start and end times. Use a bounded timeout. Prefer a normal quit and wait for exit. If a test process hangs, end only the tracked tree launched against the isolated profile, then verify it is gone before a retry.

Save raw logs, settings, timed inputs, screenshots and measurements under `.local/benchmarks/<run-id>/`. Write compact results and relevant sanitized evidence to the tracked log. Larp's periodic `p95`/`p99` values describe individual windows. Report their range or label any average across windows. Use per-frame capture for a run-level percentile or 1% low and label its source. If capture is unavailable, report the window statistics you actually collected. Include the number of windows, median or mean rendered FPS, slowest window, frame-time tails and any errors.

Back up the active profile before any approved rollout. Keep game files, saves, binaries and raw logs out of commits. Update the shipped preset and README together only after a repeatable regression check and record how to restore the previous preset. During a documentation task, prepare examples and validate them without starting gameplay.
