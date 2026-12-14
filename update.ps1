# Glow updater: pulls the latest Glow from GitHub and restarts Glow if anything changed.
# install.ps1 runs it hidden at every login; "Update Glow.bat" runs it by hand.
# Works only when %USERPROFILE%\Glow is a git clone of this repo.
param([switch]$Verbose)
$ErrorActionPreference='Continue'
$dir=Split-Path -Parent $MyInvocation.MyCommand.Path
$log=Join-Path $dir 'update.log'
function Say($m){ Add-Content $log "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $m"; if($Verbose){ Write-Host $m } }
Set-Location $dir
if(-not (Get-Command git -EA SilentlyContinue)){ Say 'git is not installed - skipping update'; exit 1 }
if(-not (Test-Path (Join-Path $dir '.git'))){ Say 'this Glow folder is not a git clone - skipping update'; exit 1 }
# after login, wait up to ~60 s for the network
for($i=0;$i -lt 12;$i++){ git ls-remote --heads origin *> $null; if($LASTEXITCODE -eq 0){ break }; Start-Sleep 5 }
$before=git rev-parse HEAD
git pull --ff-only --quiet *> $null
if($LASTEXITCODE -ne 0){ Say 'update failed (offline, or files were edited on this PC)'; exit 1 }
$after=git rev-parse HEAD
if($before -eq $after){ Say "already up to date ($($after.Substring(0,7)))"; exit 0 }
Say "updated $($before.Substring(0,7)) -> $($after.Substring(0,7)); restarting Glow"
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | ?{ $_.CommandLine -match 'Glow\\(agent|server)\.ps1' } | %{ Stop-Process -Id $_.ProcessId -Force }
$startup=[Environment]::GetFolderPath('Startup')
Start-Sleep 1
foreach($v in 'GlowServer','GlowAgent'){ $f=Join-Path $startup "$v.vbs"; if(Test-Path $f){ Start-Process wscript.exe "`"$f`""; Start-Sleep 2 } }
Say 'Glow restarted'
