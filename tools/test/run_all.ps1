# Runs all 15 absurd decrees headlessly.
param([string]$Godot = "godot", [switch]$KeepLogs)
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$dir = Join-Path $PSScriptRoot "out"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$failed = @()
for ($d = 1; $d -le 15; $d++) {
    $env:DECREE = "$d"
    $log = Join-Path $dir "decree_$d.log"
    & $Godot --headless --path $root "res://tools/test/DecreeTest.tscn" *> $log
    $code = $LASTEXITCODE
    $line = (Select-String -Path $log -Pattern '\[DECREE\]' | Select-Object -Last 1).Line
    Write-Output "D$d (exit $code): $line"
    if ($code -ne 0 -or $line -notmatch '\[DECREE\] PASS') { $failed += $d }
    if (-not $KeepLogs) { Remove-Item $log -Force }
}
Remove-Item Env:DECREE -ErrorAction SilentlyContinue
if ($failed.Count -gt 0) { throw "Failing decrees: $($failed -join ', ')" }
Write-Output "[DECREE] ALL 15 DECREES PASS"
