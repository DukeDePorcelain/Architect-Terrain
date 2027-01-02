param(
 [string]$Asi,
 [string]$GameBin='D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO'
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'patch_builder.ps1')
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
if(Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue){throw 'Close KCD2 first.'}
$GameBin=(Resolve-Path -LiteralPath $GameBin).Path
$newName='ArchitectTerrainAlpha19Scene.asi'
$target=Join-Path $GameBin $newName
$dll=Join-Path $GameBin 'WHGame.dll'
if(!(Test-Path -LiteralPath $dll -PathType Leaf) -or (Hash $dll) -ne 'B5C529279C73950B5F53A30B5554F94EBE176A5A551823BFDFD6FD74425148A2'){throw 'Unsupported WHGame.dll. Nothing changed.'}
$previous=@(Get-ChildItem -LiteralPath $GameBin -File -Filter '*.asi' | Where-Object {$_.Name -in @('ArchitectTerrainAlpha18Rev7.asi','ArchitectTerrainAlpha19_1.asi')})
if($previous.Count -ne 1){throw 'Exactly one active Rev7 or Alpha19.1 baseline required.'}
$oldName=$previous[0].Name;$old=$previous[0].FullName
$conflicts=@(Get-ChildItem -LiteralPath $GameBin -File -Filter '*.asi' | Where-Object {
 ($_.Name -like 'ArchitectTerrain*.asi' -and $_.Name -notin @('ArchitectTerrain.asi',$oldName)) -or
 $_.Name -in @('ArchitectGrass.asi','KCD2_TPVCamera.asi')
})
if($conflicts.Count){throw ('Disable conflicting modules before installing: '+($conflicts.Name -join ', '))}
if(!$Asi){
 $files=@(Get-ChildItem -LiteralPath (Split-Path -Parent $PSScriptRoot) -Recurse -File -Filter $newName)
 if($files.Count -ne 1){throw "Specify -Asi with the path to $newName"}
 $Asi=$files[0].FullName
}
if(!(Test-Path -LiteralPath $Asi -PathType Leaf) -or [IO.Path]::GetFileName($Asi) -ne $newName){throw 'Wrong or missing Alpha19 Scene ASI.'}
$bytes=[IO.File]::ReadAllBytes($Asi)
if($bytes.Length -lt 4096 -or $bytes[0] -ne 77 -or $bytes[1] -ne 90){throw 'Invalid PE.'}
$pe=[BitConverter]::ToInt32($bytes,60)
if($pe -lt 64 -or $pe -gt ($bytes.Length-24) -or [BitConverter]::ToUInt32($bytes,$pe) -ne 0x4550 -or [BitConverter]::ToUInt16($bytes,$pe+4) -ne 0x8664){throw 'Expected Windows x64 ASI.'}
$tag=(Get-Date -Format yyyyMMddHHmmss)+'.'+[guid]::NewGuid().ToString('N').Substring(0,8)
$backup=Join-Path $GameBin ("ArchitectAlpha19Scene-backup."+$tag)
$stage=Join-Path $GameBin ("ArchitectTerrainAlpha19Scene.stage."+$tag)
$saved=Join-Path $backup ($oldName+'.disabled')
$pakBackup=Join-Path $backup 'architect.pak.original'
$pak=Join-Path (Split-Path -Parent (Split-Path -Parent $GameBin)) 'Mods\architect\Data\architect.pak'
$oldHash=Hash $old;$newHash=Hash $Asi;$oldPakHash=Hash $pak
$builder=$null;$swapped=$false;$oldMoved=$false;$newMoved=$false
New-Item -ItemType Directory -Path $backup | Out-Null
try{
 $builder=New-ArchitectBuilderStage -GameBin $GameBin -StageTag $tag -RequireRev7
 if(!$builder.Original -or $builder.Destination -ne $pak -or (Hash $pak) -ne $oldPakHash){throw 'PAK changed during staging.'}
 Copy-Item -LiteralPath $Asi -Destination $stage
 if((Hash $stage) -ne $newHash){throw 'Staged ASI hash mismatch.'}
 # Backup both components, verify before switching anything.
 Copy-Item -LiteralPath $pak -Destination $pakBackup
 if((Hash $pakBackup) -ne $oldPakHash){throw 'PAK backup mismatch.'}
 $m=@{old=$oldName;new=$newName;oldHash=$oldHash;newHash=$newHash;pakOriginalHash=$oldPakHash;pakInstalledHash=$builder.Hash}
 $m | ConvertTo-Json -Compress | Set-Content -LiteralPath (Join-Path $backup 'install.json') -Encoding UTF8
 if((Hash $old) -ne $oldHash -or (Hash $pak) -ne $oldPakHash -or (Hash $builder.Stage) -ne $builder.Hash -or (Test-Path -LiteralPath $target)){throw 'Files changed during staging.'}
 if(Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue){throw 'Game launched during staging.'}
 Move-Item -LiteralPath $old -Destination $saved;$oldMoved=$true
 [IO.File]::Replace($builder.Stage,$pak,[NullString]::Value);$swapped=$true
 if((Hash $pak) -ne $builder.Hash){throw 'Installed PAK hash mismatch.'}
 Move-Item -LiteralPath $stage -Destination $target;$newMoved=$true
 if((Hash $target) -ne $newHash){throw 'Installed ASI hash mismatch.'}
}catch{
 $installError=$_
 # Only restore our files, never overwrite a newly installed foreign ASI.
 if($newMoved -and (Test-Path -LiteralPath $target)){Move-Item -LiteralPath $target -Destination (Join-Path $backup ($newName+'.failed'))}
 $currentPakHash=if(Test-Path -LiteralPath $pak -PathType Leaf){Hash $pak}else{''}
 if($builder -and ($swapped -or $currentPakHash -eq $builder.Hash -or !$currentPakHash)){
  $restore=$pak+'.restore.'+$tag
  Copy-Item -LiteralPath $pakBackup -Destination $restore
  if(Test-Path -LiteralPath $pak){[IO.File]::Replace($restore,$pak,[NullString]::Value)}else{[IO.File]::Move($restore,$pak)}
  if((Hash $pak) -ne $oldPakHash){throw "PAK recovery failed. Backup: $backup"}
 }
 if($oldMoved -and ((Hash $pak) -ne $oldPakHash)){throw "PAK has unexpected contents. Previous ASI remains disabled; backup: $backup"}
 if($oldMoved -and !(Test-Path -LiteralPath $old)){Move-Item -LiteralPath $saved -Destination $old}
 if(Test-Path -LiteralPath $stage){Remove-Item -LiteralPath $stage}
 if($builder -and (Test-Path -LiteralPath $builder.Stage)){Remove-Item -LiteralPath $builder.Stage}
 throw $installError
}
Write-Host 'ALPHA19 SCENE TOOLS INSTALLED (surface painting remains read-only)' -ForegroundColor Green
Write-Host "Rollback backup: $backup"
Write-Host 'Existing terrain profiles, saved scenes, game saves and stable ASI unchanged.'
Get-ChildItem -LiteralPath $GameBin -File -Filter '*.asi' | Select-Object Name
