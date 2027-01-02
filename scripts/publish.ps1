# Publish the complete source on a new branch based on the confirmed Rev7 branch.
param(
 [string]$Repo='C:\Users\User\OneDrive\Desktop\Architect-Terrain',
 [string]$Branch='architect-terrain-alpha19-scene'
)
$ErrorActionPreference='Stop'
$source=Split-Path -Parent $PSScriptRoot
function Git { & git.exe -C $Repo @args; if($LASTEXITCODE -ne 0){throw "git $args failed"} }
if(!(Test-Path (Join-Path $Repo '.git'))){throw "Not a git repository: $Repo"}
if($Branch -ne 'architect-terrain-alpha19-scene'){throw 'Only the Alpha19 Scene branch is supported.'}
if(& git.exe -C $Repo status --porcelain){throw 'Commit or stash existing changes first.'}
Git fetch origin
& git.exe -C $Repo show-ref --verify --quiet "refs/heads/$Branch"
if($LASTEXITCODE -eq 0){Git switch $Branch}else{
 & git.exe -C $Repo show-ref --verify --quiet "refs/remotes/origin/$Branch"
 if($LASTEXITCODE -eq 0){Git switch --track "origin/$Branch"}else{
  & git.exe -C $Repo show-ref --verify --quiet 'refs/remotes/origin/architect-terrain-alpha18-rev7'
  if($LASTEXITCODE -ne 0){throw 'Rev7 remote branch missing. Publish the confirmed Rev7 first.'}
  Git switch -c $Branch origin/architect-terrain-alpha18-rev7
 }
}
$items=@('alpha18','labstream','scripts','construction','research','.github\workflows\alpha19-scene.yml','README_ALPHA19_SCENE_RU.txt','ALPHA19_SCENE_REPORT_RU.txt','ALPHA19_SCENE_SHA256.txt','REV2_EVIDENCE_RU.txt','REV2_CHECKPOINT_SHA256.txt','SURFACE_EVIDENCE_RU.txt')
foreach($item in $items){
 $from=Join-Path $source $item;$to=Join-Path $Repo $item
 New-Item -ItemType Directory -Path (Split-Path -Parent $to) -Force | Out-Null
 if(Test-Path -LiteralPath $from -PathType Container){
  New-Item -ItemType Directory -Path $to -Force | Out-Null
  Copy-Item -Path (Join-Path $from '*') -Destination $to -Recurse -Force
 }else{Copy-Item -LiteralPath $from -Destination $to -Force}
}
Git add -- @items
# The previous workflow is branch-specific and expects the old ASI target.
foreach($previous in @('.github/workflows/alpha18-rev7.yml','.github/workflows/alpha19-1.yml','.github/workflows/alpha19-1-rev2-offline.yml')){
 if(Test-Path -LiteralPath (Join-Path $Repo $previous)){Git rm -- $previous}
}
& git.exe -C $Repo diff --cached --quiet
if($LASTEXITCODE -ne 0){Git commit -m 'Architect Alpha19 Scene: compatible group operations, prop planting and path segments'}
Git push -u origin $Branch
Write-Host 'Pushed. Actions: https://github.com/DukeDePorcelain/Architect-Terrain/actions'
