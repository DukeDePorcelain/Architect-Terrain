# Functions used by install.ps1. Do not execute separately.
function New-ArchitectBuilderStage {
 param([string]$GameBin,[string]$StageTag,[switch]$UseBundledBuilder,[switch]$RequireRev7)
 Add-Type -AssemblyName System.IO.Compression
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $root = Split-Path -Parent $PSScriptRoot
 $gameRoot = Split-Path -Parent (Split-Path -Parent $GameBin)
 $mod = Join-Path $gameRoot 'Mods\architect'
 $dest = Join-Path $mod 'Data\architect.pak'
 $merc = Join-Path $gameRoot 'Mods\mercenaries'
 if (!(Test-Path -LiteralPath $merc -PathType Container)) { throw "Mercenaries required: $merc" }
 $patch = [IO.File]::ReadAllText((Join-Path $root 'construction\alpha18.lua'))
 $marker = '-- ARCHITECT_ALPHA18_BRIDGE_V1'
 $original = Test-Path -LiteralPath $dest -PathType Leaf
 if (!$original -and !$UseBundledBuilder) { throw 'Existing Architect 1.4/1.5 PAK not found. Use -UseBundledBuilder only for a new installation.' }
 $stage = $dest + '.stage.' + $StageTag
 New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
 try {
   if ($original) {
     Copy-Item -LiteralPath $dest -Destination $stage
   } else {
     $backend = Join-Path $root 'construction\backend'
     $zip = [IO.Compression.ZipFile]::Open($stage,[IO.Compression.ZipArchiveMode]::Create)
     try {
       foreach ($pair in @(@('architect.lua','Scripts/mods/architect.lua'),@('ArchitectDraw.lua','Scripts/Entities/ArchitectDraw.lua'),@('ArchitectDraw.ent','Entities/ArchitectDraw.ent'))) {
         [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,(Join-Path $backend $pair[0]),$pair[1]) | Out-Null
       }
     } finally {$zip.Dispose()}
   }
   $zip = [IO.Compression.ZipFile]::Open($stage,[IO.Compression.ZipArchiveMode]::Update)
   try {
     $entries = @($zip.Entries | Where-Object { $_.FullName -ceq 'Scripts/mods/architect.lua' })
     if ($entries.Count -ne 1 -or $entries[0].Length -gt 4194304) { throw 'Unexpected Architect script entry.' }
     $entry = $entries[0];$reader = [IO.StreamReader]::new($entry.Open())
     try {$lua = $reader.ReadToEnd()}finally{$reader.Dispose()}
     if ($RequireRev7 -and (!$lua.Contains('-- ARCHITECT_ALPHA18_REV7') -or $lua.Contains('-- ARCHITECT_ALPHA19_SCENE_V2'))) {throw 'Expected active Rev7 bridge in the original PAK; nothing changed.'}
     # Allow reinstall: remove only our complete suffix from first marker.
     $cut = $lua.IndexOf($marker,[StringComparison]::Ordinal)
     if ($cut -ge 0) {
       $start = $lua.LastIndexOf('-- Architect Alpha18: append to the user',[Math]::Max(0,$cut),[StringComparison]::Ordinal)
       if ($start -lt 0) {throw 'Inconsistent Alpha18 patch marker.'}
       $lua=$lua.Substring(0,$start)
     }
     foreach ($required in @('1.4 Estate loaded:','local arch14Data=','function A:arch133Fallback','function A:spawn','function A:level','function A:armNative','function A:lineGeometry','function A:ensureHUD','function A:installInputGuard','function A:OnGameplayStarted')) {
       if (!$lua.Contains($required)) {throw "Unsupported installed Builder backend (missing $required); original PAK unchanged."}
     }
     $entry.Delete()
     $new = $zip.CreateEntry('Scripts/mods/architect.lua',[IO.Compression.CompressionLevel]::Optimal)
     $w = [IO.StreamWriter]::new($new.Open(),[Text.UTF8Encoding]::new($false))
     try {$w.Write($lua.TrimEnd()+"`n`n"+$patch+"`n")}finally{$w.Dispose()}
   } finally {$zip.Dispose()}
   # Validate exact marker and unchanged ZIP entry count except new branch.
   $verify=[IO.Compression.ZipFile]::OpenRead($stage)
   try {
     $entry=$verify.GetEntry('Scripts/mods/architect.lua');$reader=[IO.StreamReader]::new($entry.Open())
     try {$s=$reader.ReadToEnd()}finally{$reader.Dispose()}
     if ([regex]::Matches($s,[regex]::Escape($marker)).Count -ne 1 -or !$s.Contains('function B:grassPoll()') -or !$s.Contains('local function checksum(epoch,serial,rev,total,offset,rows)') -or !$s.Contains('function B:drain()') -or !$s.Contains('function B:cancelEdit(epoch)') -or !$s.Contains('-- ARCHITECT_ALPHA18_REV7') -or !$s.Contains('function B:record(t)') -or !$s.Contains('local function samePreview(a,b)') -or !$s.Contains('-- ARCHITECT_ALPHA19_SCENE_V2') -or !$s.Contains('function B:prepareGroup(move)')) {throw 'Stage patch marker validation failed.'}
     if (!$verify.GetEntry('Scripts/Entities/ArchitectDraw.lua') -or !$verify.GetEntry('Entities/ArchitectDraw.ent')) {throw 'Builder HUD files missing.'}
   }finally{$verify.Dispose()}
   return [pscustomobject]@{Stage=$stage;Destination=$dest;Original=[bool]$original;Mod=$mod;Hash=(Get-FileHash -LiteralPath $stage).Hash}
 }catch{
   if (Test-Path -LiteralPath $stage) {Remove-Item -LiteralPath $stage -Force}
   throw
 }
}
