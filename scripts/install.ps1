param(
  [string]$Asi,
  [switch]$DisableTpvCamera,
  [string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO'
)
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
if (!(Test-Path -LiteralPath (Join-Path $GameBin 'WHGame.dll'))) { throw "WHGame.dll not found in $GameBin" }
$expectedDll = 'B5C529279C73950B5F53A30B5554F94EBE176A5A551823BFDFD6FD74425148A2'
if ((Get-FileHash -LiteralPath (Join-Path $GameBin 'WHGame.dll') -Algorithm SHA256).Hash -ne $expectedDll) { throw 'Unsupported WHGame.dll hash; no ASI changed.' }
if (!$Asi) {
  $root = Split-Path -Parent $PSScriptRoot
  $items = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter 'ArchitectTerrainAlpha17.asi')
  if ($items.Count -ne 1) { throw 'Specify -Asi with the path to ArchitectTerrainAlpha17.asi.' }
  $Asi = $items[0].FullName
}
if (!(Test-Path -LiteralPath $Asi -PathType Leaf)) { throw "ASI not found: $Asi" }
if ([IO.Path]::GetFileName($Asi) -ne 'ArchitectTerrainAlpha17.asi') { throw 'Wrong ASI name; expected Alpha17.' }
$bytes = [IO.File]::ReadAllBytes($Asi)
if ($bytes.Length -lt 4096 -or $bytes[0] -ne 77 -or $bytes[1] -ne 90) { throw 'Invalid PE.' }
$pe = [BitConverter]::ToInt32($bytes,60)
if ($pe -lt 64 -or $pe -gt ($bytes.Length-24) -or [BitConverter]::ToUInt32($bytes,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes,$pe+4) -ne 0x8664) { throw 'Expected a Windows x64 ASI.' }
$stamp = (Get-Date -Format yyyyMMddHHmmss) + '.' + [guid]::NewGuid().ToString('N').Substring(0,8)
$backup = Join-Path $GameBin ("ArchitectAlpha17-backup." + $stamp)
New-Item -ItemType Directory -Path $backup | Out-Null
$target = Join-Path $GameBin 'ArchitectTerrainAlpha17.asi'
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha17.staging." + $stamp)
$files = @(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object { $_.Name -ne 'ArchitectTerrain.asi' })
$tpv = Join-Path $GameBin 'KCD2_TPVCamera.asi'
if (Test-Path -LiteralPath $tpv -PathType Leaf) {
  if ($DisableTpvCamera) { $files += (Get-Item -LiteralPath $tpv) }
  else { Write-Warning 'TPV Camera is active. Alpha17 freecam will refuse; rerun installer with -DisableTpvCamera or disable TPV manually.' }
}
$moved = @()
try {
  Copy-Item -LiteralPath $Asi -Destination $staged
  if ((Get-FileHash -LiteralPath $staged).Hash -ne (Get-FileHash -LiteralPath $Asi).Hash) { throw 'Stage hash mismatch' }
  foreach ($file in $files) {
    Move-Item -LiteralPath $file.FullName -Destination (Join-Path $backup ($file.Name + ".disabled"))
    $moved += $file.Name
  }
  Move-Item -LiteralPath $staged -Destination $target
} catch {
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged }
  foreach ($name in $moved) {
    $from = Join-Path $backup ($name + ".disabled")
    $to = Join-Path $GameBin $name
    if (!(Test-Path -LiteralPath $to)) { Move-Item -LiteralPath $from -Destination $to }
  }
  throw
}
Write-Host "ALPHA17 INSTALLED" -ForegroundColor Green
Write-Host "Previous ASIs saved in $backup"
Write-Host 'ArchitectTerrain.asi / ArchitectGrass.asi untouched.'
Get-ChildItem -LiteralPath $GameBin -File -Filter '*.asi' | Select-Object Name
