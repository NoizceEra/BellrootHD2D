@echo off
setlocal
cd /d "%~dp0..\.."
set "BELLROOT_STUDIO_PORT=4177"
echo Bellroot Studio - private local workspace
echo Open http://127.0.0.1:4177 in your browser.
echo Keep this window open while using Studio. Ctrl+C stops it.
node tools\studio\server.js
pause
