param([string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO')
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$backups = @(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha16-backup.*' | Sort-Object Name -Descending)
$previous = @($backups | ForEach-Object { Join-Path $_.FullName 'ArchitectTerrainAlpha15.asi.disabled' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1)
if ($previous.Count -ne 1) { throw 'No Alpha15 backup found; nothing changed.' }
$alpha16 = Join-Path $GameBin 'ArchitectTerrainAlpha16.asi'
$old = Join-Path $GameBin 'ArchitectTerrainAlpha15.asi'
if (Test-Path -LiteralPath $old) { throw 'Alpha15 already exists; inspect ASIs first.' }
$other = @(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object { $_.Name -notin @('ArchitectTerrain.asi','ArchitectTerrainAlpha16.asi') })
if ($other.Count -gt 0) { throw 'Other terrain experimental ASI active; inspect game folder before rollback.' }
$stamp = [guid]::NewGuid().ToString('N')
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha15.rollback." + $stamp)
$disabled = $alpha16 + '.disabled.' + $stamp
try {
  Copy-Item -LiteralPath $previous[0] -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $previous[0]).Hash) { throw 'Rollback hash mismatch' }
  if (Test-Path -LiteralPath $alpha16) { Move-Item -LiteralPath $alpha16 -Destination $disabled }
  Move-Item -LiteralPath $staged -Destination $old
} catch {
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  if ((Test-Path -LiteralPath $disabled) -and !(Test-Path -LiteralPath $alpha16) -and !(Test-Path -LiteralPath $old)) {
    Move-Item -LiteralPath $disabled -Destination $alpha16
  }
  throw
}
Write-Host 'Alpha15 restored.' -ForegroundColor Green
