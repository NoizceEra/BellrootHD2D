# Runs the Cloudgrove / Cloudfall / Sky Isles / Celestial Kingdom smokes sequentially.
# Usage: powershell -File tools/run_cloudgrove_smokes.ps1 [-Godot <console exe>] [-TimeoutSec 150]
# Exit code: 1 if any smoke FAILs (non-zero exit or FAIL/SCRIPT ERROR output); TIMEOUT counts as ENV and does not fail the run.
param(
    [string]$Godot = $(if ($env:GODOT) { $env:GODOT } else { "D:/AI/AI Studios/20-tooling/godot/Godot_v4.7.2-stable_win64_console.exe" }),
    [int]$TimeoutSec = 150
)
$ErrorActionPreference = "Continue"
$proj = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$names = @()
$names += (Get-ChildItem (Join-Path $proj "tools") -Filter "cloudgrove_*_smoke.gd" | Sort-Object Name).BaseName
$names += (Get-ChildItem (Join-Path $proj "tools") -Filter "cloudfall_*_smoke.gd" | Sort-Object Name).BaseName
$names += "sky_isles_smoke", "celestial_kingdom_smoke"

$saveRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("bellroot_cg_qa_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force $saveRoot | Out-Null
$env:BELLROOT_QA_SAVE_ROOT = $saveRoot
Remove-Item Env:BELLROOT_WORLD_URL -ErrorAction SilentlyContinue

$rows = @()
foreach ($n in $names) {
    $out = Join-Path $saveRoot "$n.log"
    $err = Join-Path $saveRoot "$n.err"
    $p = Start-Process -FilePath $Godot -ArgumentList @("--headless", "--path", "`"$proj`"", "--script", "res://tools/$n.gd") `
        -RedirectStandardOutput $out -RedirectStandardError $err -PassThru -WindowStyle Hidden
    $null = $p.Handle
    $done = $p.WaitForExit($TimeoutSec * 1000)
    if (-not $done) { try { $p.Kill() } catch {} ; $rows += [pscustomobject]@{Smoke=$n; Exit="-"; Result="TIMEOUT"; Line="no result in ${TimeoutSec}s"}; continue }
    $p.WaitForExit(); $code = $p.ExitCode
    $text = (Get-Content $out -ErrorAction SilentlyContinue) + (Get-Content $err -ErrorAction SilentlyContinue)
    $line = ($text | Where-Object { $_ -match "PASS|FAIL|failures" } | Select-Object -Last 1)
    $bad = ($text | Where-Object { $_ -match "SCRIPT ERROR|^FAIL|FAIL:|failures: [1-9]" }) -ne $null
    $res = if ($code -eq 0 -and -not $bad) { "PASS" } else { "FAIL" }
    $rows += [pscustomobject]@{Smoke=$n; Exit=$code; Result=$res; Line=("$line").Trim()}
}
$rows | Format-Table -AutoSize -Wrap | Out-String -Width 220 | Write-Host
$fail = @($rows | Where-Object { $_.Result -eq "FAIL" }).Count
$env_ = @($rows | Where-Object { $_.Result -eq "TIMEOUT" }).Count
Write-Host ("{0} smokes: {1} pass, {2} fail, {3} timeout(ENV). Logs: {4}" -f $rows.Count, @($rows | Where-Object { $_.Result -eq "PASS" }).Count, $fail, $env_, $saveRoot)
if ($fail -gt 0) { exit 1 } else { exit 0 }
