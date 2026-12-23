[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$VodkaRoot,
    [Parameter(Mandatory)] [string]$GameDirectory,
    [string]$DataRoot,
    [switch]$PrepareOnly,
    [ValidateSet('series-s', 'series-x')] [string]$ConsoleModel = 'series-s'
)

$ErrorActionPreference = 'Stop'
$runtime = (Resolve-Path -LiteralPath $VodkaRoot).Path
$vodka = Join-Path $runtime 'vodka.exe'
$game = Join-Path (Resolve-Path -LiteralPath $GameDirectory).Path 'game_scarlett_master.exe'
foreach ($required in @($vodka, $game, (Join-Path $runtime 'dlss/nvngx_dlss.dll'), (Join-Path $runtime 'dlss/nvngx_dlssnr.dll'))) {
    if (-not (Test-Path -LiteralPath $required -PathType Leaf)) {
        throw "Missing required file: $required"
    }
}

if (-not $DataRoot) { $DataRoot = Join-Path $runtime 'data' }
$data = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($DataRoot)
$profile = Join-Path $data '7952987A'
$settings = Join-Path $profile 'settings.ini'
if (-not (Test-Path -LiteralPath $settings -PathType Leaf)) {
    New-Item -ItemType Directory -Path $profile -Force | Out-Null
    [IO.File]::Copy((Join-Path $PSScriptRoot 'preset/vodka.ini'), $settings, $false)
}
Write-Host "Profile: $profile"
if ($PrepareOnly) { return }

if (Get-Process -Name larp, vodka, darner, victory, game_scarlett_master -ErrorAction SilentlyContinue) {
    throw 'Close the existing game session before starting Vodka.'
}

$env:LARP_DATA_DIR = $data
$env:LARP_CACHE_DIR = Join-Path $runtime 'cache'
$env:LARP_DLSS_PATH = Join-Path $runtime 'dlss'
$env:LARP_STREAMLINE_DIR = Join-Path $runtime 'streamline'
$env:LARP_SHADER_REPLACE = Join-Path $runtime 'shader-replace'
$env:LARP_CONTROLS = 'pad'
$env:LARP_PROMPTS = 'xbox'
$env:LARP_KEYBOARD_DRIVING = '0'
$env:LARP_DISPLAY_MODE = 'borderless'
$env:LARP_RESOLUTION = '1920x1080'
$env:LARP_PRELOAD_THREADS = 'high'
$env:LARP_CORES = 'free'
$env:LARP_NO_TEARING = '1'
$env:LARP_VSYNC = '1'
$env:LARP_WAIT_SPIN_US = '50'
$env:LARP_NO_MODS = '1'
$env:LARP_PERF_OVERLAY = 'off'
$env:LARP_INPUT_SCRIPT = $null

$logs = Join-Path $PSScriptRoot '.local/logs'
New-Item -ItemType Directory -Path $logs -Force | Out-Null
$log = Join-Path $logs ('vodka-{0:yyyyMMdd-HHmmss}-{1}.log' -f (Get-Date), $PID)
Write-Host "Session log: $log"
Push-Location -LiteralPath $runtime
try {
    $ErrorActionPreference = 'Continue'
    & $vodka run $game --console $ConsoleModel --execute 2>&1 | Tee-Object -FilePath $log
    $gameExit = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $gameExit
