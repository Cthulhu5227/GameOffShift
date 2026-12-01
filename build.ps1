# Builds a Windows .exe of the game for playtesters.
# Usage:
#   .\build.ps1          # release build -> build\windows\FateShifter.exe, plus a zip to share
#   .\build.ps1 -Debug   # debug build that also opens a console window showing errors/prints
#
# The first run downloads Godot's export templates (~1.3 GB) if they aren't installed
# for your Godot version. Later runs skip that and just build.
param(
    [switch]$Debug
)

$ErrorActionPreference = "Stop"
$project = Join-Path $PSScriptRoot "shift"
$outDir = Join-Path $PSScriptRoot "build\windows"
$exe = Join-Path $outDir "FateShifter.exe"
$preset = "Windows Desktop" # must match the name in shift/export_presets.cfg

# Refresh PATH so godot is found even in terminals opened before it was installed
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')

$godot = Get-Command godot_console -ErrorAction SilentlyContinue
if (-not $godot) {
    Write-Error "godot_console not found. Install with: winget install --id GodotEngine.GodotEngine --exact"
    exit 1
}

# --- Export templates ---------------------------------------------------------
# Godot needs templates that exactly match the editor version, e.g. 4.7.2.stable.
$fullVersion = (& $godot.Source --version).Trim()          # e.g. 4.7.2.stable.official.ed1daf0bf
$parts = $fullVersion.Split('.')
$templateVersion = ($parts[0..($parts.Length - 3)] -join '.') # e.g. 4.7.2.stable
$templateDir = Join-Path $env:APPDATA "Godot\export_templates\$templateVersion"

if (-not (Test-Path (Join-Path $templateDir "windows_release_x86_64.exe"))) {
    $number = $parts[0..($parts.Length - 4)] -join '.'      # e.g. 4.7.2
    $status = $parts[$parts.Length - 3]                     # e.g. stable
    $url = "https://github.com/godotengine/godot/releases/download/$number-$status/Godot_v$number-${status}_export_templates.tpz"
    $cache = Join-Path $env:TEMP "godot_export_templates_$templateVersion.zip"

    if (-not (Test-Path $cache)) {
        Write-Host "Downloading export templates for Godot $templateVersion (~1.3 GB, one time only)..."
        Write-Host "  $url"
        & curl.exe -L --fail -o "$cache.part" $url
        if ($LASTEXITCODE -ne 0) { Write-Error "Download failed."; exit 1 }
        Move-Item "$cache.part" $cache -Force
    }

    Write-Host "Installing export templates to $templateDir..."
    $unpack = Join-Path $env:TEMP "godot_templates_unpack"
    if (Test-Path $unpack) { Remove-Item $unpack -Recurse -Force }
    Expand-Archive -Path $cache -DestinationPath $unpack -Force
    New-Item -ItemType Directory -Force $templateDir | Out-Null
    Copy-Item (Join-Path $unpack "templates\*") $templateDir -Recurse -Force
    Remove-Item $unpack -Recurse -Force
}

# --- Export -------------------------------------------------------------------
New-Item -ItemType Directory -Force $outDir | Out-Null
if (Test-Path $exe) { Remove-Item $exe -Force }

$mode = if ($Debug) { "--export-debug" } else { "--export-release" }
Write-Host "Building ($mode) with Godot $fullVersion..."
# Godot prints warnings to stderr; don't let PowerShell treat those as fatal.
$ErrorActionPreference = "Continue"
& $godot.Source --headless --path $project $mode $preset $exe 2>&1 | ForEach-Object { Write-Host "$_" }
$ErrorActionPreference = "Stop"

if (-not (Test-Path $exe)) {
    Write-Error "Export failed: $exe was not created. Check the Godot output above."
    exit 1
}

# --- Zip for sharing ----------------------------------------------------------
$stamp = Get-Date -Format "yyyy-MM-dd_HHmm"
$zip = Join-Path $PSScriptRoot "build\FateShifter_$stamp.zip"
Compress-Archive -Path (Join-Path $outDir "*") -DestinationPath $zip -Force

Write-Host ""
Write-Host "Done!"
Write-Host "  Game:  $exe"
Write-Host "  Share: $zip"
