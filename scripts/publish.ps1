# Publishes this source tree to branch architect-terrain-alpha18-rev6. main is not touched.
param(
  [string]$Repo = 'C:\Users\User\OneDrive\Desktop\Architect-Terrain',
  [string]$Branch = 'architect-terrain-alpha18-rev6'
)
$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $PSScriptRoot
function Git { & git.exe -C $Repo @args; if ($LASTEXITCODE -ne 0) { throw "git $args failed" } }
if (-not (Test-Path (Join-Path $Repo '.git'))) { throw "Not a git repository: $Repo" }
if (& git.exe -C $Repo status --porcelain) { throw 'Repository has uncommitted changes. Commit or stash them first.' }
Git fetch origin
& git.exe -C $Repo show-ref --verify --quiet "refs/heads/$Branch"
if ($LASTEXITCODE -eq 0) { Git switch $Branch }
else {
  & git.exe -C $Repo show-ref --verify --quiet "refs/remotes/origin/$Branch"
  if ($LASTEXITCODE -eq 0) { Git switch --track "origin/$Branch" } else {
    & git.exe -C $Repo show-ref --verify --quiet "refs/remotes/origin/architect-terrain-alpha18-rev5"
    if ($LASTEXITCODE -eq 0) { Git switch -c $Branch origin/architect-terrain-alpha18-rev5 } else { throw "Rev5 remote branch missing. Publish the confirmed Rev5 baseline first." }
  }
}
$items = 'alpha18','labstream','scripts','.github\workflows\alpha18-rev6.yml','README_ALPHA18_REV6_RU.txt','REV6_EVIDENCE_RU.txt','REV6_CHECKLIST_RU.txt','BASELINE_ALPHA18_REV3_SHA256.txt','BASELINE_REV6_RU.txt','BASELINE_REV6_SHA256.txt','BASELINE_REV5_RU.txt','BASELINE_REV5_SHA256.txt','BASELINE_ALPHA15_RU.txt','BASELINE_ALPHA15_SHA256.txt','BASELINE_ALPHA16_RU.txt','BASELINE_ALPHA16_SHA256.txt','BASELINE_ALPHA17_RU.txt','BASELINE_ALPHA17_SHA256.txt','construction','BASELINE_ALPHA18_RU.txt','BASELINE_ALPHA18_SHA256.txt'
foreach ($item in $items) {
  $from = Join-Path $source $item
  $to = Join-Path $Repo $item
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
  if (Test-Path $from -PathType Container) {
    New-Item -ItemType Directory -Force -Path $to | Out-Null
    Copy-Item -Path (Join-Path $from '*') -Destination $to -Recurse -Force
  } else { Copy-Item -Path $from -Destination $to -Force }
}
Git add -- @items
& git.exe -C $Repo diff --cached --quiet
if ($LASTEXITCODE -ne 0) { Git commit -m 'Architect Terrain Alpha18 Rev6: unified history, confirmed placement preview, owned selection, session rollback' }
Git push -u origin $Branch
Write-Host "Pushed. Actions: https://github.com/DukeDePorcelain/Architect-Terrain/actions"
