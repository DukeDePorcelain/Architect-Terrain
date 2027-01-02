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
   if ([regex]::Matches($s,'ARCHITECT_ALPHA18_BRIDGE_V1').Count -ne 1 -or !$s.Contains('1.4 Estate loaded:') -or !$s.Contains('function B:grassPoll()') -or !$s.Contains('local function checksum(epoch,serial,rev,total,offset,rows)') -or !$s.Contains('-- ARCHITECT_ALPHA18_REV7') -or !$s.Contains('function B:record(t)') -or !$s.Contains('-- ARCHITECT_ALPHA19_SCENE_V2') -or !$s.Contains('function B:prepareGroup(move)')){throw 'Wrong staged script'}
   if (!$zip.GetEntry('Scripts/Entities/ArchitectDraw.lua')){throw 'HUD missing'}
 }finally{$zip.Dispose()}
 # A release installer must not re-patch an already-upgraded bridge.
 $refused=$false
 try {$bad=New-ArchitectBuilderStage -GameBin $bin -StageTag 'reject' -RequireRev7}catch{$refused=$true}
 if(!$refused -or (Get-FileHash -LiteralPath $one.Destination).Hash -ne $originalHash){throw 'Expected strict baseline refusal.'}
 # Simulate the prior bridge marker and an unrelated ZIP entry, then check
 # the installer gate and its preservation of the untouched entry.
 $zip=[IO.Compression.ZipFile]::Open($one.Destination,[IO.Compression.ZipArchiveMode]::Update)
 try{
  $entry=$zip.GetEntry('Scripts/mods/architect.lua')
  $r=[IO.StreamReader]::new($entry.Open());try{$s=$r.ReadToEnd()}finally{$r.Dispose()}
  $entry.Delete();$q=$zip.CreateEntry('Scripts/mods/architect.lua')
  $w=[IO.StreamWriter]::new($q.Open());try{$w.Write($s.Replace('-- ARCHITECT_ALPHA19_SCENE_V2',''))}finally{$w.Dispose()}
  $q=$zip.CreateEntry('untouched-test.txt');$w=[IO.StreamWriter]::new($q.Open());try{$w.Write('do not alter')}finally{$w.Dispose()}
 }finally{$zip.Dispose()}
 $beforeHash=(Get-FileHash -LiteralPath $one.Destination).Hash
 $three=New-ArchitectBuilderStage -GameBin $bin -StageTag 'strict' -RequireRev7
 if ((Get-FileHash -LiteralPath $one.Destination).Hash -ne $beforeHash){throw 'Original PAK changed during strict staging.'}
 $zip=[IO.Compression.ZipFile]::OpenRead($three.Stage)
 try{
  $r=[IO.StreamReader]::new($zip.GetEntry('untouched-test.txt').Open())
  try{if($r.ReadToEnd() -ne 'do not alter'){throw 'Unrelated entry changed.'}}finally{$r.Dispose()}
 }finally{$zip.Dispose()}
 Write-Host 'PASS: fresh PAK, strict prior-marker gate, no duplicate bridge, original and unrelated entries preserved' 
}finally{Remove-Item -LiteralPath $root -Recurse -Force}
