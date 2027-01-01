param(
  [ValidateSet('List','Select','Backup','Recover')]
  [string]$Action = 'List',
  [string]$Name = 'default',
  [string]$GameBin = 'D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO',
  [string]$BackupFile = 'terrain.atp.bak'
)
$ErrorActionPreference = 'Stop'
if ($Name -cnotmatch '^[a-z0-9_-]{1,32}$') { throw 'Profile name: 1-32 lowercase ASCII letters, numbers, - or _.' }
if (!(Test-Path -LiteralPath (Join-Path $GameBin 'WHGame.dll') -PathType Leaf)) { throw 'Wrong game folder.' }
if (Get-Process -Name 'KingdomCome','KingdomComeDeliverance2' -ErrorAction SilentlyContinue) { throw 'Close KCD2 first.' }
$root = Join-Path $GameBin 'ArchitectTerrainAlpha16Profiles'
$selector = Join-Path $GameBin 'ArchitectTerrainAlpha16.profile'
function Safe-Path([string]$p) {
  if (Test-Path -LiteralPath $p) {
    $i = Get-Item -LiteralPath $p -Force
    if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Reparse point refused: $p" }
  }
}
function Copy-Checked([string]$from,[string]$to) {
  Safe-Path $from
  if (!(Test-Path -LiteralPath $from -PathType Leaf)) { throw "File not found: $from" }
  if (Test-Path -LiteralPath $to) { throw "Destination already exists: $to" }
  [IO.File]::Copy($from,$to,$false)
  if ((Get-FileHash -LiteralPath $from).Hash -ne (Get-FileHash -LiteralPath $to).Hash) { throw 'Backup verification failed.' }
}
function Replace-Staged([string]$from,[string]$to) {
  Safe-Path $to
  if ([IO.File]::Exists($to)) { [IO.File]::Replace($from,$to,$null) }
  else { [IO.File]::Move($from,$to) }
}
function Check-Header([string]$path) {
  if (-not ('Architect16ProfileValidation' -as [type])) {
    Add-Type -TypeDefinition @'
public static class Architect16ProfileValidation {
    public static bool ValidChecksum(byte[] b) {
        if (b == null || b.Length < 8) return false;
        unchecked {
            ulong h = 14695981039346656037UL;
            for (int i = 0; i < b.Length - 8; ++i) h = (h ^ b[i]) * 1099511628211UL;
            return h == System.BitConverter.ToUInt64(b, b.Length - 8);
        }
    }
}
'@
  }
  # The engine independently verifies all records and sector fingerprints
  # before it ever writes to terrain.
  $i=Get-Item -LiteralPath $path
  if ($i.Length -lt 102 -or $i.Length -gt 8388608) { throw 'Invalid profile size.' }
  $b=[IO.File]::ReadAllBytes($path)
  if (![Architect16ProfileValidation]::ValidChecksum($b)) { throw "Profile checksum mismatch: $path" }
  if ([Text.Encoding]::ASCII.GetString($b,0,8) -cne 'AT16MAP1' -or
      [BitConverter]::ToUInt32($b,8) -ne 1 -or
      [Text.Encoding]::ASCII.GetString($b,12,64) -cne 'b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2') { throw 'Incompatible profile header.' }
  $n=[int]$b[76]
  if ($n -lt 1 -or $n -gt 32 -or 77+$n+24 -gt $b.Length -or [Text.Encoding]::ASCII.GetString($b,77,$n) -cne $Name) { throw 'Backup belongs to another profile.' }
}
Safe-Path $root
Safe-Path $selector
if ($Action -eq 'List') {
  if (Test-Path -LiteralPath $selector) { Write-Host "Selected: $([IO.File]::ReadAllText($selector).Trim())" } else { Write-Host 'Selected: default' }
  if (Test-Path -LiteralPath $root) { Get-ChildItem -LiteralPath $root -Directory -Filter 'p_*' | Select-Object Name,LastWriteTime }
  return
}
$stamp=(Get-Date -Format yyyyMMddHHmmss)+'.'+[guid]::NewGuid().ToString('N')
if ($Action -eq 'Select') {
  $staged=$selector+'.select.'+$stamp
  [IO.File]::WriteAllText($staged,$Name+[Environment]::NewLine,[Text.Encoding]::ASCII)
  Replace-Staged $staged $selector
  Write-Host "PROFILE SELECTED: $Name (next game launch)" -ForegroundColor Green
  return
}
$folder = Join-Path $root ('p_'+$Name)
Safe-Path $folder
if (!(Test-Path -LiteralPath $folder -PathType Container)) { throw 'Profile does not exist yet.' }
$lockPath=Join-Path $folder 'session.lock'
Safe-Path $lockPath
$lock=[IO.File]::Open($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try {
  $primary=Join-Path $folder 'terrain.atp'
  Safe-Path $primary
  if ($Action -eq 'Backup') {
    Check-Header $primary
    $dest=Join-Path $folder ('terrain.atp.backup.'+$stamp)
    Copy-Checked $primary $dest
    Write-Host "BACKUP: $dest" -ForegroundColor Green
  } else {
    if ($BackupFile -cnotmatch '^terrain\.atp\.(bak|session\.bak|backup\.[0-9]{14}\.[0-9a-f]{32})$') { throw 'Use terrain.atp.bak, terrain.atp.session.bak or an exact manual backup filename.' }
    $source=Join-Path $folder $BackupFile
    Safe-Path $source
    Check-Header $source
    if (Test-Path -LiteralPath $primary -PathType Leaf) {
      Copy-Checked $primary (Join-Path $folder ('terrain.atp.before-recovery.'+$stamp))
    }
    $staged=Join-Path $folder ('terrain.atp.recovery.'+$stamp)
    Copy-Checked $source $staged
    Replace-Staged $staged $primary
    Write-Host "RECOVERY STAGED: $Name. Alpha16 validates the complete profile on next launch." -ForegroundColor Green
  }
} finally { $lock.Dispose() }
