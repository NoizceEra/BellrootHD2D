param(
    [string]$Godot = "godot_console.exe",
    [string]$Project = (Split-Path -Parent $PSScriptRoot),
    [switch]$Lite
)
$ErrorActionPreference = "Stop"
$projectPath = (Resolve-Path -LiteralPath $Project).Path
$godotPath = (Get-Command $Godot -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$run = Join-Path ([IO.Path]::GetTempPath()) ("bellroot-earned-" + [guid]::NewGuid().ToString("N"))
$env:APPDATA = Join-Path $run "profile"
$env:BELLROOT_QA_SAVE_ROOT = Join-Path $run "saves"
$env:BELLROOT_WORLD_URL = ""
[void](New-Item -ItemType Directory -Force $env:APPDATA,$env:BELLROOT_QA_SAVE_ROOT)
$profileArgs = @()
if ($Lite) { $profileArgs = @("--lite") }
function Run-Step([string]$script, [string]$expected, [string]$prepared) {
    $env:BELLROOT_QA_PREPARED = $prepared
    $log = Join-Path $run ($expected + ".log")
    if (!(Test-Path "$projectPath/.godot/global_script_class_cache.cfg")) { throw "Run a complete isolated Godot import first" }
    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $godotPath
    $info.Arguments = "--headless --path `"$projectPath`" --log-file `"$log`" --script res://tools/$script -- $($profileArgs -join ' ')"
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $process = [Diagnostics.Process]::Start($info)
    try {
        if (!$process.WaitForExit(125000)) {
            $process.Kill()
            $process.WaitForExit()
            throw "$expected timed out; logs: $run"
        }
        $code = $process.ExitCode
    } finally { $process.Dispose() }
    if ($code -ne 0 -or !(Test-Path -LiteralPath $log)) { throw "$expected did not complete (exit $code); logs: $run" }
    $result = Select-String -LiteralPath $log -Pattern ("^" + $expected + " [1-9][0-9]* checks, 0 failures$")
    if (!$result -or (Select-String -LiteralPath $log -Pattern '^SCRIPT ERROR:|Failed to load script' -Quiet)) { throw "$expected failed acceptance; logs: $run" }
    $result.Line
}
Run-Step "chimecross_earned_opening_smoke.gd" "CHIMECROSS_EARNED_OPENING" "0"
$save = Join-Path $env:BELLROOT_QA_SAVE_ROOT "underroot-wave03.json"
if (!(Test-Path -LiteralPath $save -PathType Leaf)) { throw "Opening did not write the expected earned save" }
Run-Step "chimecross_earned_bellsmith_smoke.gd" "CHIMECROSS_EARNED_BELLSMITH" "0"
"BELLSMITH_CHAIN_PASS"
