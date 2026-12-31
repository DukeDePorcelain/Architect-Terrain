# Installs ArchitectTerrainAlpha14.asi and disables ASIs that hook the same render slot.
param(
  [Parameter(Mandatory=$true)][string]$Asi,
  [string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO'
)
$ErrorActionPreference = 'Stop'
if (Get-Process -Name 'KingdomCome' -ErrorAction SilentlyContinue) { throw 'Close the game first.' }
if (-not (Test-Path -LiteralPath $GameBin)) { throw "Game folder not found: $GameBin" }
if (-not (Test-Path -LiteralPath $Asi)) { throw "ASI not found: $Asi" }
$conflicts = 'ArchitectTerrainAlpha13.asi','ArchitectTerrainLabStream.asi','ArchitectTerrainLifecycleRev5.asi','ArchitectTerrainLab.asi'
foreach ($name in $conflicts) {
  $path = Join-Path $GameBin $name
  if (Test-Path -LiteralPath $path) {
    Move-Item -LiteralPath $path -Destination "$path.disabled" -Force
    Write-Host "Disabled $name"
  }
}
Copy-Item -LiteralPath $Asi -Destination (Join-Path $GameBin 'ArchitectTerrainAlpha14.asi') -Force
Write-Host 'Installed ArchitectTerrainAlpha14.asi'
