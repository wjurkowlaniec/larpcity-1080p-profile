[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$LarpRoot,
    [string]$GameDirectory,
    [string]$DataRoot = (Join-Path $PSScriptRoot '.local/data'),
    [switch]$PrepareOnly
)

$ErrorActionPreference = 'Stop'
$runtime = (Resolve-Path -LiteralPath $LarpRoot).Path
$larp = Join-Path $runtime 'bin/larp.exe'
if (-not (Test-Path -LiteralPath $larp -PathType Leaf)) {
    throw "Select the installed Larp folder containing bin/larp.exe: $runtime"
}

if (-not $GameDirectory) {
    $hint = Join-Path $runtime 'game-dir.txt'
    if (-not (Test-Path -LiteralPath $hint -PathType Leaf)) {
        throw 'Pass -GameDirectory or configure the game directory in LarpCity first.'
    }
    $GameDirectory = (Get-Content -LiteralPath $hint -Encoding utf8 -Raw).Trim().Trim('"')
}
$game = Join-Path (Resolve-Path -LiteralPath $GameDirectory).Path 'game_scarlett_master.exe'
if (-not (Test-Path -LiteralPath $game -PathType Leaf)) {
    throw "The selected game directory is missing game_scarlett_master.exe: $GameDirectory"
}

if (-not $PrepareOnly -and
    (Get-Process -Name larp, vodka, darner, victory, game_scarlett_master -ErrorAction SilentlyContinue)) {
    throw 'Close the existing game session before starting this profile.'
}

$data = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($DataRoot)
$profile = Join-Path $data '7952987A'
$settings = Join-Path $profile 'settings.ini'
New-Item -ItemType Directory -Path $profile -Force | Out-Null
if (-not (Test-Path -LiteralPath $settings)) {
    $preset = Join-Path $PSScriptRoot 'preset/settings.ini'
    [IO.File]::Copy($preset, $settings, $false)
    Write-Host "Installed preset: $settings"
} else {
    Write-Host "Using existing settings: $settings"
}
Write-Host "Save directory: $(Join-Path $profile 'saves')"
if ($PrepareOnly) { return }

$logs = Join-Path (Join-Path $PSScriptRoot '.local') 'logs'
New-Item -ItemType Directory -Path $logs -Force | Out-Null
$log = Join-Path $logs ('play-{0}-{1}.log' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $PID)

$env:LARP_DATA_DIR = $data
$env:LARP_CACHE_DIR = Join-Path $runtime 'cache'
$env:LARP_DLSS_PATH = Join-Path $runtime 'bin/dlss'
$env:LARP_FSR_PATH = Join-Path $runtime 'bin/fsr'
$env:LARP_SHADER_REPLACE = Join-Path $runtime 'bin/shader-replace'
$env:LARP_CORES = 'free'
$env:LARP_NO_TEARING = '1'
$env:LARP_CONTROLS = 'pad'
$env:LARP_PROMPTS = 'xbox'
$env:LARP_KEYBOARD_DRIVING = '0'
$env:LARP_DISPLAY_MODE = 'borderless'
$env:LARP_PRELOAD_THREADS = 'high'
$env:LARP_PERF_OVERLAY = 'mini'
$env:LARP_WAIT_SPIN_US = '50'
$env:LARP_INPUT_SCRIPT = $null

Write-Host "Session log: $log"
Push-Location -LiteralPath $runtime
try {
    # LarpCity writes informational messages to stderr as well as stdout.
    $ErrorActionPreference = 'Continue'
    & $larp run $game --console series-s --execute 2>&1 | Tee-Object -FilePath $log
    $gameExit = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $gameExit
