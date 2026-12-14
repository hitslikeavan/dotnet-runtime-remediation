Describe 'Shared framework policy' {
    It 'flags the old directory even with a newer patch installed' {
        $r=& "$PSScriptRoot/../scripts/Get-RuntimePlan.ps1"
        if ($r[0].Decision -ne 'Below floor' -or $r[4].Decision -ne 'Meets floor') { throw 'Side-by-side loss' }
    }
    It 'does not cross architecture or treat prereleases as stable' {
        $r=& "$PSScriptRoot/../scripts/Get-RuntimePlan.ps1"
        if ($r[3].Decision -ne 'No policy' -or $r[5].Decision -ne 'Review version') { throw 'Unexpected target' }
    }
    It 'sends a migration channel to the application owner' {
        $r=& "$PSScriptRoot/../scripts/Get-RuntimePlan.ps1"
        if ($r[2].Decision -ne 'Dependency review') { throw 'Unsafe removal' }
    }
    It 'rejects a package when the hash is wrong' {
        $path=Join-Path (Get-Item TestDrive:\).FullName 'fixture.exe'
        [IO.File]::WriteAllText($path,'inert test text')
        $held=$false
        try { & "$PSScriptRoot/../scripts/Test-RuntimeInstaller.ps1" -Installer $path -Sha512 ('0'*128) }
        catch { $held=$_.Exception.Message -match 'Hash mismatch' }
        if (!$held) { throw 'Unverified package' }
    }
}


Describe 'Approved patch pilot' {
    It 'only returns a plan without explicit opt-in' {
        $plan=& "$PSScriptRoot/../scripts/Invoke-RuntimePilot.ps1" -Installer 'dotnet-runtime-8.0.33-win-x64.exe' -Current '8.0.27' -Target '8.0.33' -Sha512 ('0'*128)
        if ($plan.Action -ne 'Plan only') { throw 'Expected plan only' }
    }
    It 'refuses a major version change' {
        $held=$false
        try {
            & "$PSScriptRoot/../scripts/Invoke-RuntimePilot.ps1" -Installer 'dotnet-runtime-8.0.33-win-x64.exe' -Current '6.0.36' -Target '8.0.33' -Sha512 ('0'*128)
        } catch { $held=$_.Exception.Message -match 'forward patch' }
        if (!$held) { throw 'Wrong channel' }
    }
}
