$ErrorActionPreference='Stop'
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts\patch_builder.ps1')
$root=Join-Path ([IO.Path]::GetTempPath()) ('Architect18-test-'+[guid]::NewGuid().ToString('N'))
$bin=Join-Path $root 'Bin\Win64'
New-Item -ItemType Directory -Force -Path $bin,(Join-Path $root 'Mods\mercenaries') | Out-Null
try {
 $one=New-ArchitectBuilderStage -GameBin $bin -StageTag 'one' -UseBundledBuilder
 if ($one.Original -or !(Test-Path -LiteralPath $one.Stage)){throw 'Fresh stage failed'}
 Move-Item -LiteralPath $one.Stage -Destination $one.Destination
 $originalHash=(Get-FileHash -LiteralPath $one.Destination).Hash
 $two=New-ArchitectBuilderStage -GameBin $bin -StageTag 'two'
 if (!$two.Original -or (Get-FileHash -LiteralPath $one.Destination).Hash -ne $originalHash){throw 'Reinstall changed source PAK'}
 $zip=[IO.Compression.ZipFile]::OpenRead($two.Stage)
 try {
   $r=[IO.StreamReader]::new($zip.GetEntry('Scripts/mods/architect.lua').Open())
   try {$s=$r.ReadToEnd()}finally{$r.Dispose()}
   if ([regex]::Matches($s,'ARCHITECT_ALPHA18_BRIDGE_V1').Count -ne 1 -or !$s.Contains('1.4 Estate loaded:') -or !$s.Contains('function B:grassPoll()') -or !$s.Contains('local function checksum(epoch,serial,rev,total,offset,rows)') -or !$s.Contains('-- ARCHITECT_ALPHA18_REV7') -or !$s.Contains('function B:record(t)')){throw 'Wrong staged script'}
   if (!$zip.GetEntry('Scripts/Entities/ArchitectDraw.lua')){throw 'HUD missing'}
 }finally{$zip.Dispose()}
 Write-Host 'PASS: fresh PAK, current PAK staging, no duplicate bridge, original unchanged'
}finally{Remove-Item -LiteralPath $root -Recurse -Force}
