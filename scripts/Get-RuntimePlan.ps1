#requires -Version 5.1
<#
.SYNOPSIS
Join runtime inventory to an explicit policy by family, major.minor and architecture.
.DESCRIPTION
The CSV freezes a historical example. It cannot establish current support.
A newer runtime in another directory does not erase the old finding.
#>
[CmdletBinding()]
param([string]$Inventory="$PSScriptRoot/../examples/runtimes.csv",
      [string]$Policy="$PSScriptRoot/../configurations/floors.csv")
$ErrorActionPreference='Stop'
$rules=@{}
foreach ($p in (Import-Csv -LiteralPath $Policy)) {
    $key="$($p.Family)|$($p.Channel)|$($p.Architecture)"
    if ($rules.ContainsKey($key) -or $p.Mode -notin 'Patch','Migration' -or
        $p.Channel -notmatch '^\d+\.\d+$' -or $p.Architecture -notin 'x64','x86','arm64' -or !$p.Family) {
        throw 'Invalid or duplicate policy.'
    }
    if ($p.Mode -eq 'Patch' -and ($p.Floor -notmatch '^\d+\.\d+\.\d+$' -or
        ([version]$p.Floor).ToString(2) -ne $p.Channel)) { throw 'Floor outside this channel.' }
    $rules[$key]=$p
}
$items=@(Import-Csv -LiteralPath $Inventory)
if (!$items.Count) { throw 'Missing inventory.' }
foreach ($r in $items) {
    $decision='Review version'
    if ($r.Version -match '^\d+\.\d+\.\d+$') {
        $v=[version]$r.Version
        $rule=$rules["$($r.Family)|$($v.ToString(2))|$($r.Architecture)"]
        $decision=if (!$rule) {'No policy'}
            elseif ($rule.Mode -eq 'Migration') {'Dependency review'}
            elseif ($v -lt [version]$rule.Floor) {'Below floor'}
            else {'Meets floor'}
    }
    [pscustomobject]@{Family=$r.Family;Version=$r.Version;Arch=$r.Architecture;Decision=$decision}
}
