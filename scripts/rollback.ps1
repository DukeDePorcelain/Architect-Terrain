param([string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO')
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$backups = @(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha18Rev2-backup.*' | Sort-Object Name -Descending)
$previous = @($backups | ForEach-Object { Join-Path $_.FullName 'ArchitectTerrainAlpha18.asi.disabled' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1)
if ($previous.Count -ne 1) { throw 'No Alpha18 backup found; nothing changed.' }
$alpha18 = Join-Path $GameBin 'ArchitectTerrainAlpha18Rev2.asi'
$old = Join-Path $GameBin 'ArchitectTerrainAlpha18.asi'
if (Test-Path -LiteralPath $old) { throw 'Alpha18 already exists; inspect ASIs first.' }
$other = @(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object { $_.Name -notin @('ArchitectTerrain.asi','ArchitectTerrainAlpha18Rev2.asi') })
if ($other.Count -gt 0) { throw 'Other terrain experimental ASI active; inspect game folder before rollback.' }
$folder=Split-Path -Parent $previous[0]
$metaPath=Join-Path $folder 'builder-install.json'
if (!(Test-Path -LiteralPath $metaPath)) {throw 'Builder rollback metadata missing; no files changed.'}
$meta=Get-Content -LiteralPath $metaPath -Raw | ConvertFrom-Json
$expectedPak=Join-Path (Split-Path -Parent (Split-Path -Parent $GameBin)) 'Mods\architect\Data\architect.pak'
if ($meta.destination -ne $expectedPak -or !(Test-Path -LiteralPath $expectedPak) -or (Get-FileHash -LiteralPath $expectedPak).Hash -ne $meta.installedHash) {throw 'Builder PAK changed after install; manual rollback required, no files changed.'}
$pakBackup=Join-Path $folder 'architect.pak.original'
if ($meta.original -and !(Test-Path -LiteralPath $pakBackup)) {throw 'Original Builder PAK backup missing.'}
$stamp = [guid]::NewGuid().ToString('N')
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha18.rollback." + $stamp)
$disabled = $alpha18 + '.disabled.' + $stamp
try {
  Copy-Item -LiteralPath $previous[0] -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $previous[0]).Hash) { throw 'Rollback hash mismatch' }
  if (Test-Path -LiteralPath $alpha18) { Move-Item -LiteralPath $alpha18 -Destination $disabled }
  Move-Item -LiteralPath $staged -Destination $old
  if ($meta.original) {
    $pakStage=$expectedPak+'.rollback.'+$stamp
    Copy-Item -LiteralPath $pakBackup -Destination $pakStage
    [IO.File]::Replace($pakStage,$expectedPak,(Join-Path $folder ("architect.alpha18rev2."+ $stamp +".pak.disabled")))
  } else {
    Move-Item -LiteralPath $expectedPak -Destination (Join-Path $folder ("architect.alpha18rev2."+ $stamp +".pak.disabled"))
    # New empty manifest/cfg are safe to leave; PAK removed.
  }
} catch {
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  if ((Test-Path -LiteralPath $old) -and (Test-Path -LiteralPath $disabled)) {Remove-Item -LiteralPath $old -Force}
  if ((Test-Path -LiteralPath $disabled) -and !(Test-Path -LiteralPath $alpha18) -and !(Test-Path -LiteralPath $old)) {
    Move-Item -LiteralPath $disabled -Destination $alpha18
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
    Write-Warning 'TPV rollback hash mismatch; Alpha18 restored, TPV not restored.'
  } else { Move-Item -LiteralPath $tpvStage -Destination $tpv }
}
$grassBackup = Join-Path $folder 'ArchitectGrass.asi.disabled'
$grass = Join-Path $GameBin 'ArchitectGrass.asi'
if ((Test-Path -LiteralPath $grassBackup -PathType Leaf) -and !(Test-Path -LiteralPath $grass)) {
  $grassStage = $grass + '.rollback.' + $stamp
  Copy-Item -LiteralPath $grassBackup -Destination $grassStage
  if ((Get-FileHash -LiteralPath $grassStage).Hash -ne (Get-FileHash -LiteralPath $grassBackup).Hash) {
    Remove-Item -LiteralPath $grassStage
    Write-Warning 'Grass rollback hash mismatch; old Grass not restored.'
  } else { Move-Item -LiteralPath $grassStage -Destination $grass }
}
Write-Host 'Alpha18 restored. Terrain profiles unchanged. Alpha18 buildings and Rev2 manual grass profile data retained; base Alpha18 ignores grass profile.' -ForegroundColor Green
