param([string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO')
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$backups = @(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha15-backup.*' | Sort-Object Name -Descending)
$previous = @($backups | ForEach-Object { Join-Path $_.FullName 'ArchitectTerrainAlpha14Rev4.asi.disabled' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1)
if ($previous.Count -ne 1) { throw 'No Alpha14 Rev4 backup found; nothing changed.' }
$alpha15 = Join-Path $GameBin 'ArchitectTerrainAlpha15.asi'
$old = Join-Path $GameBin 'ArchitectTerrainAlpha14Rev4.asi'
if (Test-Path -LiteralPath $old) { throw 'Alpha14 Rev4 already exists; inspect ASIs first.' }
$stamp = [guid]::NewGuid().ToString('N')
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha14Rev4.rollback." + $stamp)
$disabled = $alpha15 + '.disabled.' + $stamp
try {
  Copy-Item -LiteralPath $previous[0] -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $previous[0]).Hash) { throw 'Rollback hash mismatch' }
  if (Test-Path -LiteralPath $alpha15) { Move-Item -LiteralPath $alpha15 -Destination $disabled }
  Move-Item -LiteralPath $staged -Destination $old
} catch {
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  if ((Test-Path -LiteralPath $disabled) -and !(Test-Path -LiteralPath $alpha15) -and !(Test-Path -LiteralPath $old)) {
    Move-Item -LiteralPath $disabled -Destination $alpha15
  }
  throw
}
Write-Host 'Alpha14 Rev4 restored.' -ForegroundColor Green
