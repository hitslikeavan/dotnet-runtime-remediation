#requires -Version 5.1
<#
.SYNOPSIS
Plan one approved x64 runtime patch. Both -Apply and confirmation are
required to run the installer. The default action returns a plan only.
.DESCRIPTION
Use a protected local staging folder in a disposable pilot. Never use a
digest supplied by an untrusted download. Does not uninstall other versions.
#>
[CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
param([Parameter(Mandatory)][string]$Installer,
      [Parameter(Mandatory)][ValidatePattern('^[0-9a-fA-F]{128}$')][string]$Sha512,
      [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Current,
      [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Target,
      [switch]$Apply)
$ErrorActionPreference='Stop'
if (([version]$Current).ToString(2) -ne ([version]$Target).ToString(2) -or
    [version]$Current -ge [version]$Target) { throw 'Expected a forward patch in the same channel.' }
$filename=[IO.Path]::GetFileName($Installer)
if ($filename -cne "dotnet-runtime-$Target-win-x64.exe") { throw 'Expected the approved x64 .NET Runtime filename.' }
if (!$Apply) { return [pscustomobject]@{Action='Plan only';From=$Current;To=$Target;Package=$filename} }
$file=Get-Item -LiteralPath $Installer
if ($file.FullName -notmatch '^[a-zA-Z]:\\' -or $file.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Use a protected local folder.' }
$installed=@(& "$PSScriptRoot/Get-SharedRuntime.ps1" | Where-Object {
    $_.Family -eq 'Microsoft.NETCore.App' -and $_.Architecture -eq 'x64'
})
if ($installed.Version -notcontains $Current) { throw 'Baseline runtime not present.' }
foreach ($r in $installed) {
    if ($r.Version -match '^\d+\.\d+\.\d+$' -and
        ([version]$r.Version).ToString(2) -eq ([version]$Target).ToString(2) -and
        [version]$r.Version -ge [version]$Target) { throw 'Target or newer patch already present. Review side-by-side state.' }
}
if (!$PSCmdlet.ShouldProcess($file.FullName,'Verify and install one preapproved patch without automatic restart')) { return }
$verified=& "$PSScriptRoot/Test-RuntimeInstaller.ps1" -Installer $file.FullName -Sha512 $Sha512
if ($verified.Signature -ne 'Valid' -or $verified.Digest -ne 'Match') { throw 'Package was not verified.' }
$p=Start-Process -FilePath $file.FullName -WorkingDirectory $file.DirectoryName -ArgumentList '/install /quiet /norestart' -PassThru -Wait
if ($p.ExitCode -notin 0,3010) { throw "Installer failed with code $($p.ExitCode)." }
$after=@(& "$PSScriptRoot/Get-SharedRuntime.ps1" | Where-Object {
    $_.Family -eq 'Microsoft.NETCore.App' -and $_.Architecture -eq 'x64' -and $_.Version -eq $Target
})
[pscustomobject]@{ExitCode=$p.ExitCode;RestartPending=($p.ExitCode -eq 3010);TargetObserved=($after.Count -gt 0)}
