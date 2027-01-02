param(
 [string]$ProjectPath = (Split-Path -Parent $PSScriptRoot),
 [string]$GodotExe = 'D:/tmp/bellroot-godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe',
 [switch]$SkipFullRegression,
 [int]$SmokeTimeoutSeconds = 180,
 [int]$SelftestTimeoutSeconds = 1200
)
# Native-only certification evidence; never upgrades owner/device acceptance.
$ErrorActionPreference='Continue'
if(-not(Test-Path $GodotExe)){throw "Godot missing: $GodotExe"}
$out=Join-Path $ProjectPath 'build/audit/m1-m25'
New-Item -ItemType Directory -Force -Path $out|Out-Null
# m15_touch exits 2 without a QA save root (proof-run.yml sets one; certify too).
$env:BELLROOT_QA_SAVE_ROOT=Join-Path $out 'qa-save'
New-Item -ItemType Directory -Force -Path $env:BELLROOT_QA_SAVE_ROOT|Out-Null
# One hung smoke must fail by name, never eat the whole job budget and
# cancel certification (travel_stability hung 36+ min in run 50955345102,
# so the visual group and full selftest never ran). Returns exit code,
# or -2 on timeout. Stdout/stderr land in $Log / $Log.err for the scan.
function Invoke-GodotTimed([string[]]$GodotArgs,[string]$Log,[int]$TimeoutSeconds){
 $quoted=@($GodotArgs|ForEach-Object{if($_ -match '\s'){'"'+$_+'"'}else{$_}})
 $proc=Start-Process -FilePath $GodotExe -ArgumentList $quoted -NoNewWindow -PassThru `
  -RedirectStandardOutput $Log -RedirectStandardError "$Log.err"
 if(-not $proc.WaitForExit($TimeoutSeconds*1000)){
  try{$proc.Kill($true)}catch{try{$proc.Kill()}catch{}}
  $proc.WaitForExit()
  return -2
 }
 return $proc.ExitCode
}
$groups=@{
 'pre11'=@('cloudgrove_patrol','cloudgrove_echo','cloudgrove_content','cloudgrove_expansion','travel_stability','tower_route')
 'M11'=@('world_moments')
 'M12'=@('fieldwork','world_visual')
 'M13'=@('marsh_record','reedmarsh_npc')
 'M14'=@('marsh_care')
 'M15'=@('save_recovery','m15_touch','m15_lite')
 'M16'=@('m16_amber','m16_npc')
 'M17'=@('m17_glasswater','m17_npc')
 'M18'=@('m18')
 'M19'=@('m19')
 'M20'=@('m20')
 'M21'=@('m21_professions','m21_journal')
 'M22'=@('m22_dungeon')
 'M23'=@('m23_ally')
 'M24'=@('m24_finale','story_convergence')
 'M25'=@('m25_save_contract')
 'visual'=@('visual_ui','ui_fieldjournal','environment_visual')
 'combat-depth'=@('skills_tiers_vfx','skills_talent_panel')
}
$records=@()
foreach($group in $groups.Keys|Sort-Object){
 foreach($name in $groups[$group]){
  $script="tools/$($name)_smoke.gd"
  $log=Join-Path $out "$($name).log"
  if(-not(Test-Path (Join-Path $ProjectPath $script))){
   $records += [pscustomobject]@{milestone=$group;test=$name;pass=$false;exit_code=-1;reason='script absent'}
   Write-Output "AUDIT_FAIL $group $name absent"
   continue
  }
  $watch=[Diagnostics.Stopwatch]::StartNew()
  $exit=Invoke-GodotTimed @('--headless','--path',$ProjectPath,'--script',"res://$script") $log $SmokeTimeoutSeconds
  $watch.Stop()
  $lines=@(Get-Content $log -ErrorAction SilentlyContinue)+@(Get-Content "$log.err" -ErrorAction SilentlyContinue)
  $bad=@($lines|Where-Object{$_ -match 'SCRIPT ERROR|Parse Error|(^|\s)[A-Z0-9_]+_FAIL:|ERROR:.*(Invalid|Failed)'})
  $positive=@($lines|Where-Object{$_ -match '(^|\s)[A-Z0-9_]+_PASS:'})
  $ok=($exit -eq 0 -and $bad.Count -eq 0 -and $positive.Count -gt 0)
  $reason=if($exit -eq -2){"timeout after ${SmokeTimeoutSeconds}s"}elseif($exit -ne 0){"exit=$exit"}elseif($bad.Count -gt 0){($bad|Select-Object -First 2)-join ' | '}elseif($positive.Count -eq 0){'no success marker'}else{'native success marker'}
  $records += [pscustomobject]@{milestone=$group;test=$name;pass=$ok;exit_code=$exit;seconds=[math]::Round($watch.Elapsed.TotalSeconds,1);reason=$reason}
  $status=if($ok){'PASS'}else{'FAIL'}
  Write-Output "AUDIT_$status $group $name $reason"
 }
}
if(-not $SkipFullRegression){
 $log=Join-Path $out 'full-selftest.log'
 $exit=Invoke-GodotTimed @('--headless','--path',$ProjectPath,'--','--selftest') $log $SelftestTimeoutSeconds
 $lines=@(Get-Content $log -ErrorAction SilentlyContinue)+@(Get-Content "$log.err" -ErrorAction SilentlyContinue)
 $ok=($exit -eq 0 -and @($lines|Where-Object{$_ -match 'selftest failures:\s*0'}).Count -gt 0)
 $records += [pscustomobject]@{milestone='cross-cutting';test='full-selftest';pass=$ok;exit_code=$exit;reason='zero-failure regression'}
 Write-Output "AUDIT_FULL_SELFTEST exit=$exit pass=$ok"
}
$sha=(& git -C $ProjectPath rev-parse HEAD).Trim()
$summary=[ordered]@{source_commit=$sha;checked_utc=(Get-Date).ToUniversalTime().ToString('o');tested=$records.Count;passed=@($records|Where-Object{$_.pass}).Count;failed=@($records|Where-Object{-not $_.pass}).Count;limit='Native automation only; physical device and owner approval are separate.';tests=$records}
$summary|ConvertTo-Json -Depth 6|Set-Content (Join-Path $out 'results.json') -Encoding UTF8
Write-Output "AUDIT_TOTAL $($summary.passed)/$($summary.tested) sha=$sha"
if($summary.failed -gt 0){exit 1}else{exit 0}
