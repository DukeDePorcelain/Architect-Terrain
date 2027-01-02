param(
  [string]$Asi,
  [switch]$DisableTpvCamera,
  [switch]$UseBundledBuilder,
  [string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO'
)
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
if (!(Test-Path -LiteralPath (Join-Path $GameBin 'WHGame.dll'))) { throw "WHGame.dll not found in $GameBin" }
$expectedDll = 'B5C529279C73950B5F53A30B5554F94EBE176A5A551823BFDFD6FD74425148A2'
if ((Get-FileHash -LiteralPath (Join-Path $GameBin 'WHGame.dll') -Algorithm SHA256).Hash -ne $expectedDll) { throw 'Unsupported WHGame.dll hash; no ASI changed.' }
if (!$Asi) {
  $root = Split-Path -Parent $PSScriptRoot
  $items = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter 'ArchitectTerrainAlpha18Rev7.asi')
  if ($items.Count -ne 1) { throw 'Specify -Asi with the path to ArchitectTerrainAlpha18Rev7.asi.' }
  $Asi = $items[0].FullName
}
if (!(Test-Path -LiteralPath $Asi -PathType Leaf)) { throw "ASI not found: $Asi" }
if ([IO.Path]::GetFileName($Asi) -ne 'ArchitectTerrainAlpha18Rev7.asi') { throw 'Wrong ASI name; expected Alpha18 Rev7.' }
$bytes = [IO.File]::ReadAllBytes($Asi)
if ($bytes.Length -lt 4096 -or $bytes[0] -ne 77 -or $bytes[1] -ne 90) { throw 'Invalid PE.' }
$pe = [BitConverter]::ToInt32($bytes,60)
if ($pe -lt 64 -or $pe -gt ($bytes.Length-24) -or [BitConverter]::ToUInt32($bytes,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes,$pe+4) -ne 0x8664) { throw 'Expected a Windows x64 ASI.' }
if (Test-Path -LiteralPath (Join-Path $GameBin 'ArchitectTerrainAlpha18Rev7.asi')) { throw 'Rev7 already installed. Roll back to Rev6 before reinstalling, to preserve a valid rollback.' }
if (!(Test-Path -LiteralPath (Join-Path $GameBin 'ArchitectTerrainAlpha18Rev6.asi') -PathType Leaf)) { throw 'Active Alpha18 Rev6 baseline required for this upgrade and rollback.' }
$stamp = (Get-Date -Format yyyyMMddHHmmss) + '.' + [guid]::NewGuid().ToString('N').Substring(0,8)
$backup = Join-Path $GameBin ("ArchitectAlpha18Rev7-backup." + $stamp)
New-Item -ItemType Directory -Path $backup | Out-Null
$target = Join-Path $GameBin 'ArchitectTerrainAlpha18Rev7.asi'
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha18Rev7.staging." + $stamp)
$files = @(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object { $_.Name -ne 'ArchitectTerrain.asi' })
# The old Cleanup TEST hook can patch the same decoded buffers. Keep the
# binary and its INI in place/backed up, but do not load both hooks.
$grass = Join-Path $GameBin 'ArchitectGrass.asi'
if (Test-Path -LiteralPath $grass -PathType Leaf) { $files += (Get-Item -LiteralPath $grass) }
$tpv = Join-Path $GameBin 'KCD2_TPVCamera.asi' 
if (Test-Path -LiteralPath $tpv -PathType Leaf) {
  if ($DisableTpvCamera) { $files += (Get-Item -LiteralPath $tpv) }
  else { Write-Warning 'TPV Camera is active. Alpha18 freecam will refuse; rerun installer with -DisableTpvCamera or disable TPV manually.' }
}
. (Join-Path $PSScriptRoot 'patch_builder.ps1')
$builder = New-ArchitectBuilderStage -GameBin $GameBin -StageTag $stamp -UseBundledBuilder:$UseBundledBuilder
$pakBackup = Join-Path $backup 'architect.pak.original'
$pakInstalled = $false
$newModFiles = @()
$moved = @()
try {
  Copy-Item -LiteralPath $Asi -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $Asi).Hash) { throw 'Stage hash mismatch' }
  foreach ($file in $files) {
    Move-Item -LiteralPath $file.FullName -Destination (Join-Path $backup ($file.Name + ".disabled"))
    $moved += $file.Name
  }
  if ($builder.Original) {
    [IO.File]::Replace($builder.Stage,$builder.Destination,$pakBackup)
  } else {
    Move-Item -LiteralPath $builder.Stage -Destination $builder.Destination
  }
  $pakInstalled = $true
  if (!$builder.Original) {
    foreach ($name in @('mod.manifest','mod.cfg')) {
      $destFile=Join-Path $builder.Mod $name
      if (!(Test-Path -LiteralPath $destFile)) {
        Copy-Item -LiteralPath (Join-Path (Split-Path -Parent $PSScriptRoot) ("construction\backend\"+$name)) -Destination $destFile
        $newModFiles += $destFile
      }
    }
  }
  if ((Get-FileHash -LiteralPath $builder.Destination).Hash -ne $builder.Hash){throw 'Installed PAK hash mismatch'}
  @{destination=$builder.Destination;original=$builder.Original;installedHash=$builder.Hash;newFiles=@($newModFiles)} | ConvertTo-Json -Compress | Set-Content -LiteralPath (Join-Path $backup 'builder-install.json') -Encoding UTF8
  Move-Item -LiteralPath $staged -Destination $target
} catch {
  if ($pakInstalled) {
    if ($builder.Original -and (Test-Path -LiteralPath $pakBackup)) {
      [IO.File]::Copy($pakBackup,$builder.Destination,$true)
    } elseif (!$builder.Original -and (Test-Path -LiteralPath $builder.Destination)) {
      Remove-Item -LiteralPath $builder.Destination -Force
    }
    foreach ($f in $newModFiles){if(Test-Path -LiteralPath $f){Remove-Item -LiteralPath $f -Force}}
  }
  if (Test-Path -LiteralPath $builder.Stage) {Remove-Item -LiteralPath $builder.Stage -Force}
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  foreach ($name in $moved) {
    $from = Join-Path $backup ($name + ".disabled")
    $to = Join-Path $GameBin $name
    if (!(Test-Path -LiteralPath $to)) { Move-Item -LiteralPath $from -Destination $to }
  }
  throw
}
Write-Host "ALPHA18 REV7 INSTALLED" -ForegroundColor Green
Write-Host "Previous ASIs saved in $backup"
Write-Host 'ArchitectTerrain.asi and terrain profiles untouched. Previous ArchitectGrass.asi backed up/disabled if active; Rev7 owns vegetation. Builder PAK patched.'
Get-ChildItem -LiteralPath $GameBin -File -Filter '*.asi' | Select-Object Name
