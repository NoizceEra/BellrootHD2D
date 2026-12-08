param(
    [string]$GodotExe = $env:BELLROOT_GODOT_CONSOLE
)
$ErrorActionPreference = 'Stop'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$ServerDir = Join-Path $Repo 'multiplayer/server'
if (-not (Test-Path (Join-Path $ServerDir 'node_modules/ws'))) {
    throw 'Missing Node dependencies. Run npm ci in multiplayer/server first.'
}
if ([string]::IsNullOrWhiteSpace($GodotExe)) {
    $binary = Get-Command godot_console -ErrorAction SilentlyContinue
    if (-not $binary) { throw 'Provide -GodotExe pointing to the Godot 4.7.2 console executable.' }
    $GodotExe = $binary.Source
}
if (-not (Test-Path $GodotExe)) { throw "Godot executable missing: $GodotExe" }
if ((& $GodotExe --version) -notmatch '^4\.7\.2') { throw 'This test requires Godot 4.7.2.' }
$busy = Get-NetTCPConnection -LocalPort 3000 -State Listen -ErrorAction SilentlyContinue
if ($busy) { throw 'Port 3000 is occupied: stop that server before running a controlled test.' }
$NodeExe = (Get-Command node).Source
$env:BELLROOT_BIND = '127.0.0.1' # never expose test listener to the local network
$server = Start-Process -FilePath $NodeExe -ArgumentList 'index.js' -WorkingDirectory $ServerDir -WindowStyle Hidden -PassThru
try {
    $healthy = $false
    for ($i=0; $i -lt 50; $i++) {
        try {
            $health = Invoke-RestMethod -Uri 'http://127.0.0.1:3000/health' -TimeoutSec 1
            if ($health.status -eq 'ok') { $healthy = $true; break }
        } catch {}
        Start-Sleep -Milliseconds 200
    }
    if (-not $healthy) { throw 'Node server failed to start.' }
    Write-Output 'NETWORK_LOCAL_SERVER_PASS: isolated localhost bind, healthy process'
    foreach ($file in @('network_smoke.gd','network_pair_smoke.gd','network_cell_smoke.gd','network_combat_smoke.gd','network_chat_smoke.gd','network_resume_smoke.gd')) {
        $log = & $GodotExe --headless --path $Repo --script "res://tools/$file" 2>&1
        $marker = switch ($file) {
            'network_smoke.gd' { 'NETWORK_SMOKE_PASS' }
            'network_pair_smoke.gd' { 'PAIR_SMOKE_PASS' }
            'network_cell_smoke.gd' { 'CELL_SMOKE_PASS' }
            'network_combat_smoke.gd' { 'COMBAT_SMOKE_PASS' }
            'network_chat_smoke.gd' { 'CHAT_SMOKE_PASS' }
            'network_resume_smoke.gd' { 'RESUME_SMOKE_PASS' }
        }
        if ($LASTEXITCODE -ne 0 -or -not ($log | Select-String -SimpleMatch $marker)) {
            $log | Select-Object -Last 25
            throw "Network smoke failed: $file"
        }
        Write-Output "NETWORK_LOCAL_PASS: $file"
    }
    Write-Output 'BELLROOT_MULTIPLAYER_LOCAL_PASS'
} finally {
    if ($server -and -not $server.HasExited) { Stop-Process -Id $server.Id -Force }
    Remove-Item Env:BELLROOT_BIND -ErrorAction SilentlyContinue
}
