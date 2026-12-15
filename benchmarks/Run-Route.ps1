[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$RuntimeRoot,
    [Parameter(Mandatory)] [string]$GameDirectory,
    [Parameter(Mandatory)] [string]$Snapshot,
    [Parameter(Mandatory)] [string]$RunDirectory,
    [ValidateSet('Vodka', 'Larp')] [string]$Runtime = 'Vodka',
    [ValidateRange(45, 600)] [int]$RouteStartSeconds = 95,
    [ValidateRange(5, 590)] [int]$ContinueSeconds = 30,
    [string]$Route = (Join-Path $PSScriptRoot 'walk-and-spin.json'),
    [string]$DlssDirectory,
    [string]$CacheRoot,
    [switch]$Capture
)

$ErrorActionPreference = 'Stop'
if (Get-Process -Name larp, vodka, darner, victory, game_scarlett_master -ErrorAction SilentlyContinue) {
    throw 'Close the existing game session before starting the benchmark.'
}
if ($ContinueSeconds -ge $RouteStartSeconds) { throw 'Continue must occur before the route.' }

$runtimePath = (Resolve-Path -LiteralPath $RuntimeRoot).Path
$bin = if ($Runtime -eq 'Vodka') { $runtimePath } else { Join-Path $runtimePath 'bin' }
$exe = Join-Path $bin ($Runtime.ToLowerInvariant() + '.exe')
$game = Join-Path (Resolve-Path -LiteralPath $GameDirectory).Path 'game_scarlett_master.exe'
$source = (Resolve-Path -LiteralPath $Snapshot).Path
foreach ($required in @($exe, $game, $Route, (Join-Path $source 'settings.ini'), (Join-Path $source 'saves'))) {
    if (-not (Test-Path -LiteralPath $required)) { throw "Missing required path: $required" }
}
$runPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RunDirectory)
if (Test-Path -LiteralPath $runPath) { throw 'Choose a new run directory.' }
$data = Join-Path $runPath 'data'
$title = Join-Path $data '7952987A'
New-Item -ItemType Directory -Path $title | Out-Null
foreach ($name in @('saves', 'storage', 'settings.ini')) {
    $item = Join-Path $source $name
    if (Test-Path -LiteralPath $item) { Copy-Item -LiteralPath $item -Destination $title -Recurse }
}
$settingsPath = Join-Path $title 'settings.ini'
$settingsHash = (Get-FileHash -LiteralPath $settingsPath).Hash
$initialSaveHash = @(Get-ChildItem -LiteralPath (Join-Path $title 'saves') -Recurse -File | Get-FileHash | ForEach-Object Hash)

$steps = @("${ContinueSeconds}s press A 500")
$phaseStart = $RouteStartSeconds
$phases = foreach ($phase in (Get-Content -LiteralPath $Route -Raw | ConvertFrom-Json)) {
    if ($phase.seconds -lt 2) { throw "Route phase must last at least two seconds: $($phase.name)" }
    foreach ($inputStep in $phase.inputs) {
        if ($inputStep[0] -lt 0 -or $inputStep[0] -ge $phase.seconds) { throw "Input is outside phase: $($phase.name)" }
        $steps += '{0}s {1}' -f ($phaseStart + $inputStep[0]), $inputStep[1]
    }
    [pscustomobject]@{ name = $phase.name; start = $phaseStart; end = $phaseStart + $phase.seconds }
    $phaseStart += $phase.seconds
}
$inputPath = Join-Path $runPath 'input.txt'
[IO.File]::WriteAllLines($inputPath, [string[]]$steps)
if ($Capture) {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $captureTimes = @(foreach ($phase in $phases) {
        if ($phase.name -eq 'camera-sweep') { $phase.start..($phase.end - 1) }
        else { $phase.start + [int][math]::Floor(($phase.end - $phase.start) / 2) }
    })
    $captureIndex = 0
}

$env:LARP_DATA_DIR = $data
$env:LARP_CACHE_DIR = if ($CacheRoot) { (Resolve-Path -LiteralPath $CacheRoot).Path } else { Join-Path $runtimePath 'cache' }
$env:LARP_DLSS_PATH = if ($DlssDirectory) { (Resolve-Path -LiteralPath $DlssDirectory).Path } else { Join-Path $bin 'dlss' }
$env:LARP_SHADER_REPLACE = Join-Path $bin 'shader-replace'
if ($Runtime -eq 'Vodka') { $env:LARP_STREAMLINE_DIR = Join-Path $runtimePath 'streamline' }
$env:LARP_CONTROLS = 'pad'
$env:LARP_PROMPTS = 'xbox'
$env:LARP_KEYBOARD_DRIVING = '0'
$env:LARP_DISPLAY_MODE = 'borderless'
$env:LARP_RESOLUTION = '1920x1080'
$env:LARP_PRELOAD_THREADS = 'high'
$env:LARP_CORES = 'free'
$env:LARP_NO_TEARING = '1'
$env:LARP_WAIT_SPIN_US = '50'
$env:LARP_NO_MODS = '1'
$env:LARP_PERF_OVERLAY = 'off'
$env:LARP_INPUT_SCRIPT = $inputPath
$env:LARP_LOG = 'info'
$env:RUST_LOG = 'info'

$out = Join-Path $runPath 'stdout.log'
$err = Join-Path $runPath 'stderr.log'
$report = [ordered]@{
    runtime = $runtimePath
    executableSha256 = (Get-FileHash -LiteralPath $exe).Hash
    snapshot = $source
    settingsSha256 = $settingsHash
    initialSaveSha256 = $initialSaveHash
    requestedVSync = $env:LARP_VSYNC
    dlssDirectory = $env:LARP_DLSS_PATH
    cacheRoot = $env:LARP_CACHE_DIR
    phases = $phases
    captureEnabled = [bool]$Capture
}
$process = $null
try {
    $process = Start-Process -FilePath $exe -WorkingDirectory $runtimePath -ArgumentList ('run "{0}" --console series-s --execute' -f $game) -RedirectStandardOutput $out -RedirectStandardError $err -PassThru
    $start = $process.StartTime.ToUniversalTime()
    $report.startUtc = $start.ToString('o')
    Write-Output "Started PID $($process.Id). Route starts after $RouteStartSeconds seconds. Logs: $runPath"
    do {
        Start-Sleep -Milliseconds 250
        $elapsed = ([datetime]::UtcNow - $start).TotalSeconds
        if ($Capture -and $captureIndex -lt $captureTimes.Count -and $elapsed -ge $captureTimes[$captureIndex]) {
            try {
                $bounds = [Windows.Forms.Screen]::FromHandle($process.MainWindowHandle).Bounds
                $bitmap = [Drawing.Bitmap]::new($bounds.Width, $bounds.Height)
                try {
                    $graphics = [Drawing.Graphics]::FromImage($bitmap)
                    try { $graphics.CopyFromScreen($bounds.Location, [Drawing.Point]::Empty, $bounds.Size) }
                    finally { $graphics.Dispose() }
                    $bitmap.Save((Join-Path $runPath ('capture-{0:000}.jpg' -f $captureTimes[$captureIndex])), [Drawing.Imaging.ImageFormat]::Jpeg)
                } finally { $bitmap.Dispose() }
            } catch {
                $report.captureError = $_.Exception.Message
            }
            $captureIndex++
        }
    } until ($process.HasExited -or $elapsed -ge $phaseStart + 6)
    if ($process.HasExited) { $report.naturalExitCode = $process.ExitCode }
} finally {
    if ($process -and -not $process.HasExited) {
        $null = $process.CloseMainWindow()
        if (-not $process.WaitForExit(6000)) {
            Stop-Process -InputObject $process -Force
            $null = $process.WaitForExit(4000)
        }
    }
    $report.processClosed = -not ($process -and -not $process.HasExited)
    if ($process -and (Test-Path -LiteralPath $err)) {
        $lines = @(Get-Content -LiteralPath $err)
        $frameTimes = $null
        $previousSample = 0.0
        $report.samples = @(foreach ($line in $lines) {
            if ($line -match '95th percentile ([\d.]+), 99th ([\d.]+), longest ([\d.]+)') {
                $frameTimes = @{ p95 = [double]$Matches[1]; p99 = [double]$Matches[2]; longest = [double]$Matches[3] }
            }
            if ($line -match '^(?<utc>\S+).*? (?<fps>[\d.]+) fps, .*? (?<draws>\d+) draws/frame;.*?\((?<queue>[\d,]+) being made\)') {
                $time = ([datetimeoffset]::Parse($Matches.utc).UtcDateTime - $start).TotalSeconds
                $samplePhase = $phases | Where-Object { $time -gt $_.start -and $previousSample -lt $_.end } | ForEach-Object name
                [pscustomobject]@{ from = [math]::Round($previousSample,2); to = [math]::Round($time,2); phase = @($samplePhase); fps = [double]$Matches.fps; draws = [int]$Matches.draws; queue = [int]($Matches.queue -replace ',',''); p95 = $frameTimes.p95; p99 = $frameTimes.p99; longest = $frameTimes.longest }
                $previousSample = $time
                $frameTimes = $null
            }
        })
        $report.inputAccepted = [bool]($lines -match 'input script: played')
        $report.output1080p = [bool]($lines -match 'swap chain 1920x1080|swap chain: presenting to a window width=1920 height=1080')
        $report.presentationEvidence = @($lines -match 'swap chain: presenting to a window')
        $report.neuralEvidence = @($lines -match 'neural rendering: the first frame was evaluated')
        $report.frameGenerationEvidence = @($lines -match 'DLSS frame generation:' | Select-Object -Unique -First 12)
        $report.errors = @($lines -match 'DXGI_ERROR_DEVICE_(HUNG|REMOVED)|0x887A000[56]|0x80000003|title found no audio output')
    }
    $report | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath (Join-Path $runPath 'result.json')
}
