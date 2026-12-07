param(
    [string]$ProjectPath = (Split-Path -Parent $PSScriptRoot),
    [string]$GodotExe = 'D:/tmp/bellroot-godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe',
    [string]$StartAt = 'save_recovery'
)
$ErrorActionPreference = 'Continue'
if(-not (Test-Path $GodotExe)){ throw "Godot runtime missing: $GodotExe" }
$tests = @(
    'save_recovery','m15_touch','m15_lite',
    'm16_amber','m16_npc','m17_glasswater','m17_npc',
    'm18','m19','m20','m21_professions','m21_journal',
    'm22_dungeon','m23_ally',
    'story_convergence','reedmarsh_npc','visual_ui','ui_fieldjournal'
)
$reports = @()
$logDir = Join-Path $ProjectPath 'pre_m24_qa_logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$startIndex = [array]::IndexOf($tests, $StartAt)
if($startIndex -lt 0){ throw "Unknown starting test: $StartAt" }
foreach($name in $tests[$startIndex..($tests.Count - 1)]){
    $script = "res://tools/${name}_smoke.gd"
    $log = Join-Path $logDir ($name+'.log')
    $stopwatch = [Diagnostics.Stopwatch]::StartNew()
    & $GodotExe --headless --path $ProjectPath --script $script *> $log
    $status = $LASTEXITCODE
    $stopwatch.Stop()
    $errors = @(Get-Content $log -ErrorAction SilentlyContinue | Where-Object {$_ -match 'PASS|FAIL|ERROR|Parse Error|SCRIPT ERROR'} | Select-Object -Last 6)
    $report = [ordered]@{test=$name;exit=$status;duration_seconds=[Math]::Round($stopwatch.Elapsed.TotalSeconds,1);signals=($errors -join ' | ')}
    $reports += $report
    Write-Output ("${name}: exit=${status} " + $report.signals)
}
$reports | ConvertTo-Json -Depth 8 | Set-Content -Encoding UTF8 (Join-Path $logDir 'results.json')
$failed = @($reports | Where-Object { $_.exit -ne 0 -or $_.signals -match 'SCRIPT ERROR|Parse Error' })
Write-Output ("PRE_M24_GATE: $($reports.Count - $failed.Count)/$($reports.Count) passed")
if($failed.Count -gt 0){ exit 1 } else { exit 0 }
