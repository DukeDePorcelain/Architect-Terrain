param(
  [string]$Asi,
  [string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO'
)
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
if (!(Test-Path -LiteralPath (Join-Path $GameBin 'WHGame.dll'))) { throw "WHGame.dll not found in $GameBin" }
if (!$Asi) {
  $root = Split-Path -Parent $PSScriptRoot
  $items = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter 'ArchitectTerrainAlpha14Rev2.asi')
  if ($items.Count -ne 1) { throw 'Specify -Asi with the path to ArchitectTerrainAlpha14Rev2.asi.' }
  $Asi = $items[0].FullName
}
if (!(Test-Path -LiteralPath $Asi -PathType Leaf)) { throw "ASI not found: $Asi" }
if ([IO.Path]::GetFileName($Asi) -ne 'ArchitectTerrainAlpha14Rev2.asi') { throw 'Wrong ASI name; expected Alpha14Rev2.' }
$bytes = [IO.File]::ReadAllBytes($Asi)
if ($bytes.Length -lt 4096 -or $bytes[0] -ne 77 -or $bytes[1] -ne 90) { throw 'Invalid PE.' }
$pe = [BitConverter]::ToInt32($bytes,60)
if ($pe -lt 64 -or $pe -gt ($bytes.Length-24) -or [BitConverter]::ToUInt32($bytes,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes,$pe+4) -ne 0x8664) { throw 'Expected a Windows x64 ASI.' }
$stamp = (Get-Date -Format yyyyMMddHHmmss) + '.' + [guid]::NewGuid().ToString('N').Substring(0,8)
$backup = Join-Path $GameBin ("ArchitectAlpha14Rev2-backup." + $stamp)
New-Item -ItemType Directory -Path $backup | Out-Null
$target = Join-Path $GameBin 'ArchitectTerrainAlpha14Rev2.asi'
$staged = Join-Path $GameBin ("ArchitectTerrainAlpha14Rev2.staging." + $stamp)
$files = @(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object { $_.Name -ne 'ArchitectTerrain.asi' })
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
Write-Host "ALPHA14 REV2 INSTALLED" -ForegroundColor Green
Write-Host "Previous ASIs saved in $backup"
Write-Host 'ArchitectTerrain.asi / ArchitectGrass.asi untouched.'
Get-ChildItem -LiteralPath $GameBin -File -Filter '*.asi' | Select-Object Name
