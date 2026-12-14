# Turns Glow ON on this PC and every PC listed in peers.txt (handy for a desktop shortcut).
$dir=Split-Path -Parent $MyInvocation.MyCommand.Path
$hosts=@('localhost'); if(Test-Path "$dir\peers.txt"){ $hosts+=@(Get-Content "$dir\peers.txt" | %{ $_.Trim() } | ?{ $_ -and -not $_.StartsWith('#') }) }
foreach($h in $hosts){ Start-Job -ScriptBlock { param($u) try{ Invoke-RestMethod $u -TimeoutSec 2 | Out-Null }catch{} } -ArgumentList "http://$($h):8765/set?on=1" | Out-Null }
Get-Job | Wait-Job -Timeout 3 | Out-Null
