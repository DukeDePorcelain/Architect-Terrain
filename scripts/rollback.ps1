param([string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO')
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$backups = @(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha14Rev2-backup.*' | Sort-Object Name -Descending)
$previous = @($backups | ForEach-Object { Join-Path $_.FullName 'ArchitectTerrainAlpha14.asi.disabled' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1)
if ($previous.Count -ne 1) { throw 'No original Alpha14 backup found; nothing changed.' }
$rev2 = Join-Path $GameBin 'ArchitectTerrainAlpha14Rev2.asi'
$old = Join-Path $GameBin 'ArchitectTerrainAlpha14.asi'
if (Test-Path -LiteralPath $old) { throw 'Original Alpha14 already exists; inspect ASIs first.' }
if (Test-Path -LiteralPath $rev2) { Move-Item -LiteralPath $rev2 -Destination ($rev2 + '.disabled.' + [guid]::NewGuid().ToString('N')) }
Copy-Item -LiteralPath $previous[0] -Destination $old
Write-Host 'Alpha14 restored.' -ForegroundColor Green
