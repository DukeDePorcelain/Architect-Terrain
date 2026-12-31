param([string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO')
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$backups = @(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha14Rev4-backup.*' | Sort-Object Name -Descending)
$previous = @($backups | ForEach-Object { Join-Path $_.FullName 'ArchitectTerrainAlpha14Rev3.asi.disabled' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1)
if ($previous.Count -ne 1) { throw 'No Alpha14 Rev3 backup found; nothing changed.' }
$rev4 = Join-Path $GameBin 'ArchitectTerrainAlpha14Rev4.asi'
$old = Join-Path $GameBin 'ArchitectTerrainAlpha14Rev3.asi'
if (Test-Path -LiteralPath $old) { throw 'Alpha14 Rev3 already exists; inspect ASIs first.' }
$stamp = [guid]::NewGuid().ToString('N')
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha14Rev3.rollback." + $stamp)
$disabled = $rev4 + '.disabled.' + $stamp
try {
  Copy-Item -LiteralPath $previous[0] -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $previous[0]).Hash) { throw 'Rollback hash mismatch' }
  if (Test-Path -LiteralPath $rev4) { Move-Item -LiteralPath $rev4 -Destination $disabled }
  Move-Item -LiteralPath $staged -Destination $old
} catch {
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  if ((Test-Path -LiteralPath $disabled) -and !(Test-Path -LiteralPath $rev4) -and !(Test-Path -LiteralPath $old)) {
    Move-Item -LiteralPath $disabled -Destination $rev4
  }
  throw
}
Write-Host 'Alpha14 Rev3 restored.' -ForegroundColor Green
