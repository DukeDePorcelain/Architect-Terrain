param([string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO')
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$backups = @(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha17-backup.*' | Sort-Object Name -Descending)
$previous = @($backups | ForEach-Object { Join-Path $_.FullName 'ArchitectTerrainAlpha16.asi.disabled' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1)
if ($previous.Count -ne 1) { throw 'No Alpha16 backup found; nothing changed.' }
$alpha17 = Join-Path $GameBin 'ArchitectTerrainAlpha17.asi'
$old = Join-Path $GameBin 'ArchitectTerrainAlpha16.asi'
if (Test-Path -LiteralPath $old) { throw 'Alpha16 already exists; inspect ASIs first.' }
$other = @(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object { $_.Name -notin @('ArchitectTerrain.asi','ArchitectTerrainAlpha17.asi') })
if ($other.Count -gt 0) { throw 'Other terrain experimental ASI active; inspect game folder before rollback.' }
$stamp = [guid]::NewGuid().ToString('N')
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha16.rollback." + $stamp)
$disabled = $alpha17 + '.disabled.' + $stamp
try {
  Copy-Item -LiteralPath $previous[0] -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $previous[0]).Hash) { throw 'Rollback hash mismatch' }
  if (Test-Path -LiteralPath $alpha17) { Move-Item -LiteralPath $alpha17 -Destination $disabled }
  Move-Item -LiteralPath $staged -Destination $old
} catch {
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  if ((Test-Path -LiteralPath $disabled) -and !(Test-Path -LiteralPath $alpha17) -and !(Test-Path -LiteralPath $old)) {
    Move-Item -LiteralPath $disabled -Destination $alpha17
  }
  throw
}
$tpvBackup = Join-Path (Split-Path -Parent $previous[0]) 'KCD2_TPVCamera.asi.disabled'
$tpv = Join-Path $GameBin 'KCD2_TPVCamera.asi'
if ((Test-Path -LiteralPath $tpvBackup -PathType Leaf) -and !(Test-Path -LiteralPath $tpv)) {
  $tpvStage = $tpv + '.rollback.' + $stamp
  Copy-Item -LiteralPath $tpvBackup -Destination $tpvStage
  if ((Get-FileHash -LiteralPath $tpvStage).Hash -ne (Get-FileHash -LiteralPath $tpvBackup).Hash) {
    Remove-Item -LiteralPath $tpvStage
    Write-Warning 'TPV rollback hash mismatch; Alpha16 restored, TPV not restored.'
  } else { Move-Item -LiteralPath $tpvStage -Destination $tpv }
}
Write-Host 'Alpha16 restored. Terrain profiles unchanged.' -ForegroundColor Green
