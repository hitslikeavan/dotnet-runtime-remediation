#requires -Version 5.1
# Check an approved SHA-512 and the Microsoft publisher. No installs.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Installer,
      [Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{128}$')][string]$Sha512)
$ErrorActionPreference='Stop'
$pkg=Get-Item -LiteralPath $Installer -Force
if ($pkg.PSIsContainer -or $pkg.Extension -ne '.exe' -or
    ($pkg.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Expected a regular EXE.' }
$actual=(Get-FileHash -Algorithm SHA512 -LiteralPath $pkg.FullName).Hash
if ($actual -ne $Sha512) { throw 'Hash mismatch.' }
$signature=Get-AuthenticodeSignature -LiteralPath $pkg.FullName
if ($signature.Status -ne 'Valid' -or !$signature.SignerCertificate -or
    $signature.SignerCertificate.Subject -notmatch '(^|,\s*)O=Microsoft Corporation(,|$)') {
    throw 'The Microsoft publisher could not be verified.'
}
[pscustomobject]@{File=$pkg.Name;Digest='Match';Signature='Valid';Action='Staged only'}
