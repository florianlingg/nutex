# Publish the NuTex AI dashboard to https://dashboardise.de/nutex/ (user: nutex, password protected).
# Uses Windows OpenSSH. Run from anywhere:  powershell -File deploy\deploy.ps1
# The /nutex route lives in the ALLIQ project's Caddy (/opt/alliq on the same server);
# this script only replaces the dashboard files, no restart needed.
$ErrorActionPreference = 'Stop'
$Server = 'root@2.29.174.210'
$Key    = Join-Path $env:USERPROFILE '.ssh\id_ed25519'
$Root   = Split-Path -Parent $PSScriptRoot
$Tgz    = Join-Path $env:TEMP 'nutex.tgz'

Push-Location $Root
tar -czf $Tgz index.html styles.css js
Pop-Location

scp -i $Key -o BatchMode=yes $Tgz "${Server}:/tmp/nutex.tgz"
ssh -i $Key -o BatchMode=yes $Server "set -e; cd /opt/alliq; mkdir -p nutex; find nutex -mindepth 1 -delete; tar -xzf /tmp/nutex.tgz -C nutex; rm -f /tmp/nutex.tgz; ls nutex"
Remove-Item $Tgz
Write-Host 'Done: https://dashboardise.de/nutex/'
