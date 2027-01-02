param(
 [string]$GameBin='D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO',
 [string]$Backup
)
$ErrorActionPreference='Stop'
function Hash([string]$p){(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash}
if(Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue){throw 'Close KCD2 first.'}
$GameBin=(Resolve-Path -LiteralPath $GameBin).Path
$newName='ArchitectTerrainAlpha19Scene.asi'
$new=Join-Path $GameBin $newName
$pak=Join-Path (Split-Path -Parent (Split-Path -Parent $GameBin)) 'Mods\architect\Data\architect.pak'
if(!(Test-Path -LiteralPath $new -PathType Leaf)){throw 'Expected active Alpha19 Scene ASI.'}
$activeHash=Hash $new;$activePakHash=Hash $pak
if(!$Backup){
 $candidates=@(Get-ChildItem -LiteralPath $GameBin -Directory -Filter 'ArchitectAlpha19Scene-backup.*' | Sort-Object LastWriteTime -Descending | Where-Object{
  try{
   $meta=Get-Content -LiteralPath (Join-Path $_.FullName 'install.json') -Raw | ConvertFrom-Json
   $meta.new -eq $newName -and $meta.newHash -eq $activeHash -and $meta.pakInstalledHash -eq $activePakHash -and
    $meta.old -in @('ArchitectTerrainAlpha18Rev7.asi','ArchitectTerrainAlpha19_1.asi') -and
    (Test-Path -LiteralPath (Join-Path $_.FullName ($meta.old+'.disabled'))) -and (Test-Path -LiteralPath (Join-Path $_.FullName 'architect.pak.original'))
  }catch{$false}
 })
 if(!$candidates.Count){throw 'No matching rollback backup found; supply -Backup.'}
 $Backup=$candidates[0].FullName
}
$m=Get-Content -LiteralPath (Join-Path $Backup 'install.json') -Raw | ConvertFrom-Json
if($m.old -notin @('ArchitectTerrainAlpha18Rev7.asi','ArchitectTerrainAlpha19_1.asi') -or $m.new -ne $newName){throw 'Unexpected backup metadata.'}
$old=Join-Path $GameBin $m.old;$saved=Join-Path $Backup ($m.old+'.disabled')
$pakSaved=Join-Path $Backup 'architect.pak.original'
if((Test-Path -LiteralPath $old) -or (Hash $saved) -ne $m.oldHash -or (Hash $pakSaved) -ne $m.pakOriginalHash -or $activeHash -ne $m.newHash -or $activePakHash -ne $m.pakInstalledHash){throw 'Backup or active ASI/PAK mismatch. Nothing changed.'}
$conflicts=@(Get-ChildItem -LiteralPath $GameBin -File -Filter 'ArchitectTerrain*.asi' | Where-Object {$_.Name -notin @('ArchitectTerrain.asi',$newName)})
if($conflicts.Count){throw 'Conflicting active ASI; nothing changed.'}
$tag=[guid]::NewGuid().ToString('N')
$oldStage=Join-Path $GameBin ('ArchitectAlpha19Rollback.stage.'+$tag)
$pakStage=$pak+'.rollback.'+$tag
$disabled=Join-Path $Backup ($newName+'.disabled.'+$tag)
$pakNew=Join-Path $Backup ('architect.pak.scene.'+$tag)
$swapped=$false;$newMoved=$false;$oldMoved=$false
try{
 Copy-Item -LiteralPath $saved -Destination $oldStage
 Copy-Item -LiteralPath $pakSaved -Destination $pakStage
 Copy-Item -LiteralPath $pak -Destination $pakNew
 if((Hash $oldStage) -ne $m.oldHash -or (Hash $pakStage) -ne $m.pakOriginalHash -or (Hash $pakNew) -ne $activePakHash -or (Hash $new) -ne $activeHash -or (Hash $pak) -ne $activePakHash){throw 'Rollback stage hash mismatch.'}
 if(Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue){throw 'Game launched during staging.'}
 Move-Item -LiteralPath $new -Destination $disabled;$newMoved=$true
 [IO.File]::Replace($pakStage,$pak,[NullString]::Value);$swapped=$true
 if((Hash $pak) -ne $m.pakOriginalHash){throw 'Restored PAK hash mismatch.'}
 Move-Item -LiteralPath $oldStage -Destination $old;$oldMoved=$true
 if((Hash $old) -ne $m.oldHash){throw 'Restored ASI hash mismatch.'}
}catch{
 $rollbackError=$_
 if($oldMoved -and (Test-Path -LiteralPath $old)){Move-Item -LiteralPath $old -Destination (Join-Path $Backup ($m.old+'.failed.'+$tag))}
 $currentPakHash=if(Test-Path -LiteralPath $pak -PathType Leaf){Hash $pak}else{''}
 if($newMoved -and ($swapped -or $currentPakHash -eq $m.pakOriginalHash -or !$currentPakHash)){
  $recover=$pak+'.recover.'+$tag
  Copy-Item -LiteralPath $pakNew -Destination $recover
  if(Test-Path -LiteralPath $pak){[IO.File]::Replace($recover,$pak,[NullString]::Value)}else{[IO.File]::Move($recover,$pak)}
  if((Hash $pak) -ne $activePakHash){throw "PAK recovery failed. Backup: $Backup"}
 }
 if($newMoved -and ((Hash $pak) -ne $activePakHash)){throw "PAK has unexpected contents. Scene ASI remains disabled; backup: $Backup"}
 if($newMoved -and !(Test-Path -LiteralPath $new)){Move-Item -LiteralPath $disabled -Destination $new}
 foreach($p in @($oldStage,$pakStage)){if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p}}
 throw $rollbackError
}
Write-Host "Previous ASI and PAK restored: $($m.old). Existing saved edits were NOT reset." -ForegroundColor Green
