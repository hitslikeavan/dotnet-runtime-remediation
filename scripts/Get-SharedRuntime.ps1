#requires -Version 5.1
# Check only the standard shared framework folders. A directory does
# not prove an app loads a particular runtime.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
if (![Environment]::Is64BitProcess -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { throw 'Run in native x64 PowerShell.' }
$roots=@{x64=$env:ProgramFiles;x86=[Environment]::GetEnvironmentVariable('ProgramFiles(x86)')}
foreach ($arch in $roots.Keys) {
    $root=Join-Path $roots[$arch] 'dotnet\shared'
    foreach ($family in 'Microsoft.NETCore.App','Microsoft.AspNetCore.App','Microsoft.WindowsDesktop.App') {
        $path=Join-Path $root $family
        if (!(Test-Path -LiteralPath $path -PathType Container)) { continue }
        foreach ($item in (Get-ChildItem -LiteralPath $path -Directory)) {
            [pscustomobject]@{Family=$family;Version=$item.Name;Architecture=$arch}
        }
    }
}
