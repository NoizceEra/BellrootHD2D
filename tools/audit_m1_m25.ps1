param(
 [string]$ProjectPath = (Split-Path -Parent $PSScriptRoot),
 [string]$GodotExe = 'D:/tmp/bellroot-godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe',
 [switch]$SkipFullRegression
)
# Native-only certification evidence; never upgrades owner/device acceptance.
$ErrorActionPreference='Continue'
if(-not(Test-Path $GodotExe)){throw "Godot missing: $GodotExe"}
$out=Join-Path $ProjectPath 'build/audit/m1-m25'
New-Item -ItemType Directory -Force -Path $out|Out-Null
$groups=@{
 'pre11'=@('cloudgrove_patrol','cloudgrove_echo','cloudgrove_content','cloudgrove_expansion','travel_stability')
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
  & $GodotExe --headless --path $ProjectPath --script "res://$script" *> $log
  $exit=$LASTEXITCODE
  $watch.Stop()
  $lines=@(Get-Content $log -ErrorAction SilentlyContinue)
  $bad=@($lines|Where-Object{$_ -match 'SCRIPT ERROR|Parse Error|(^|\s)[A-Z0-9_]+_FAIL:|ERROR:.*(Invalid|Failed)'})
  $positive=@($lines|Where-Object{$_ -match '(^|\s)[A-Z0-9_]+_PASS:'})
  $ok=($exit -eq 0 -and $bad.Count -eq 0 -and $positive.Count -gt 0)
  $reason=if($exit -ne 0){"exit=$exit"}elseif($bad.Count -gt 0){($bad|Select-Object -First 2)-join ' | '}elseif($positive.Count -eq 0){'no success marker'}else{'native success marker'}
  $records += [pscustomobject]@{milestone=$group;test=$name;pass=$ok;exit_code=$exit;seconds=[math]::Round($watch.Elapsed.TotalSeconds,1);reason=$reason}
  $status=if($ok){'PASS'}else{'FAIL'}
  Write-Output "AUDIT_$status $group $name $reason"
 }
}
if(-not $SkipFullRegression){
 $log=Join-Path $out 'full-selftest.log'
 & $GodotExe --headless --path $ProjectPath -- --selftest *> $log
 $exit=$LASTEXITCODE
 $lines=@(Get-Content $log -ErrorAction SilentlyContinue)
 $ok=($exit -eq 0 -and @($lines|Where-Object{$_ -match 'selftest failures:\s*0'}).Count -gt 0)
 $records += [pscustomobject]@{milestone='cross-cutting';test='full-selftest';pass=$ok;exit_code=$exit;reason='zero-failure regression'}
 Write-Output "AUDIT_FULL_SELFTEST exit=$exit pass=$ok"
}
$sha=(& git -C $ProjectPath rev-parse HEAD).Trim()
$summary=[ordered]@{source_commit=$sha;checked_utc=(Get-Date).ToUniversalTime().ToString('o');tested=$records.Count;passed=@($records|Where-Object{$_.pass}).Count;failed=@($records|Where-Object{-not $_.pass}).Count;limit='Native automation only; physical device and owner approval are separate.';tests=$records}
$summary|ConvertTo-Json -Depth 6|Set-Content (Join-Path $out 'results.json') -Encoding UTF8
Write-Output "AUDIT_TOTAL $($summary.passed)/$($summary.tested) sha=$sha"
if($summary.failed -gt 0){exit 1}else{exit 0}
