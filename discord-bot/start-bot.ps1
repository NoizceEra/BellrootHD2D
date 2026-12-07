$ErrorActionPreference='Stop'
$dir=Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $dir
$target=Join-Path $env:LOCALAPPDATA 'Bellroot/discord-bot.log'
New-Item -ItemType Directory -Path (Split-Path $target) -Force|Out-Null
$node=(Get-Command node -ErrorAction Stop).Source
& $node 'bot.js' *>> $target
