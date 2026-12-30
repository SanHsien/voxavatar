#Requires -Version 7.2
# Run only in the disposable Windows job in ci.yml. Never install on a developer's PC.
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (-not $IsWindows -or $env:GITHUB_ACTIONS -cne 'true' -or
    $env:GITHUB_REPOSITORY -ine 'SanHsien/voxavatar' -or
    $env:GITHUB_REF -cne 'refs/heads/main' -or
    $env:GITHUB_EVENT_NAME -cne 'workflow_dispatch' -or
    $env:VOX_SMOKE_RUNNER -cne 'github-hosted') {
    throw 'Only a manual main run on a disposable GitHub-hosted Windows runner may install.'
}

$root = Split-Path -Parent $PSScriptRoot
$version = (Get-Content -LiteralPath (Join-Path $root 'package.json') -Raw | ConvertFrom-Json).version
$setup = Join-Path $root "release\VoxAvatar-$version-windows-x64-setup.exe"
$unpacked = Join-Path $root 'release\win-unpacked'
$defaultDir = Join-Path $env:LOCALAPPDATA 'Programs\VoxAvatar'
$customDir = Join-Path $env:RUNNER_TEMP 'VoxAvatar CI install'
$data = Join-Path $env:APPDATA 'VoxAvatar'
$marker = Join-Path $data 'installer-smoke.txt'
$scheme = 'HKCU:\Software\Classes\voxavatar'
$command = "$scheme\shell\open\command"
$shortcuts = @(
    (Join-Path ([Environment]::GetFolderPath('Programs')) 'VoxAvatar.lnk'),
    (Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'VoxAvatar.lnk')
)
$runId = [guid]::NewGuid().ToString('N')

function Get-AppRegistration {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall'
    if (-not (Test-Path -LiteralPath $key)) { return }
    Get-ChildItem -LiteralPath $key |
        Where-Object { $_.GetValue('DisplayName') -match '^VoxAvatar(?: |$)' }
}
function Get-AppProcess {
    Get-Process -Name 'VoxAvatar', 'voxavatar-audio-listener' -ErrorAction SilentlyContinue
}
function Wait-Condition([string]$label, [scriptblock]$test, [int]$seconds = 60) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        if (& $test) { return }
        Start-Sleep -Milliseconds 500
    } while ($timer.Elapsed.TotalSeconds -lt $seconds)
    throw "Timed out after $seconds seconds waiting for $label."
}
function Invoke-Setup([string]$path, [string]$options) {
    $job = Start-Process -FilePath $path -ArgumentList $options -WindowStyle Hidden -PassThru
    if (-not $job.WaitForExit(240000) -or $job.ExitCode -ne 0) {
        throw "Installer failed or timed out: $(Split-Path -Leaf $path)"
    }
}
function Assert-Protocol([string]$expected) {
    $key = Get-Item -LiteralPath $scheme
    if ($key.GetValueNames() -notcontains 'URL Protocol' -or
        $key.GetValueKind('URL Protocol') -ne 'String' -or
        (Get-Item -LiteralPath $command).GetValue('') -ine $expected) {
        throw 'Unexpected protocol registration.'
    }
}
function Assert-Marker {
    if ((Get-Content -LiteralPath $marker -Raw) -cne $runId) {
        throw 'Test user data was not preserved.'
    }
}
function Install-Candidate([string]$directory) {
    $options = '/S /currentuser'
    if ($directory -eq $customDir) { $options += " /D=$directory" }
    Invoke-Setup $setup $options
    Wait-Condition 'installer to leave the application stopped' { -not (Get-AppProcess) }
    Assert-Protocol ('"{0}\VoxAvatar.exe" "%1"' -f $directory)
    $entry = @(Get-AppRegistration)
    if ($entry.Count -ne 1 -or $entry[0].GetValue('DisplayVersion') -ne $version -or
        $entry[0].GetValue('UninstallString') -ine ('"{0}\Uninstall VoxAvatar.exe" /currentuser' -f $directory)) {
        throw 'Missing, duplicate or incorrect uninstall entry.'
    }
    foreach ($name in @('VoxAvatar.exe', 'resources\app.asar', 'resources\native\win32\voxavatar-audio-listener.exe')) {
        $expected = Get-FileHash -LiteralPath (Join-Path $unpacked $name)
        $actual = Get-FileHash -LiteralPath (Join-Path $directory $name)
        if ($actual.Hash -cne $expected.Hash) { throw "Installed file mismatch: $name" }
    }
    Write-Host 'PASS installed file hashes and protocol before first launch'
}
function Start-Candidate([string]$directory) {
    $exe = Join-Path $directory 'VoxAvatar.exe'
    $app = Start-Process -FilePath $exe -ArgumentList '--background' -WindowStyle Hidden -PassThru
    Wait-Condition 'installed bridge' {
        if ($app.HasExited) { throw 'Installed application exited before startup.' }
        $listener = @(Get-NetTCPConnection -State Listen -LocalPort 47831 -ErrorAction SilentlyContinue)
        if ($listener.Count -eq 0) { return $false }
        if ($listener.Count -ne 1 -or $listener[0].OwningProcess -ne $app.Id -or
            $listener[0].LocalAddress -ne '127.0.0.1') { throw 'Unexpected bridge owner or address.' }
        return $true
    }
    $health = Invoke-RestMethod 'http://127.0.0.1:47831/health' -NoProxy -MaximumRedirection 0 -TimeoutSec 5
    if ($health.ok -isnot [bool] -or -not $health.ok) { throw 'Bridge health check failed.' }
    Assert-Protocol ('"{0}" "%1"' -f $exe)
    Write-Host 'PASS installed process owns the loopback bridge, health and protocol'
}
function Remove-Candidate([string]$directory, [string]$preserve = '') {
    Invoke-Setup (Join-Path $directory 'Uninstall VoxAvatar.exe') '/S'
    # Un_A.exe continues after the original process returns. Check actual state.
    Wait-Condition 'uninstaller cleanup' {
        -not (Test-Path -LiteralPath $directory) -and -not (Get-AppRegistration) -and
        -not (Get-AppProcess) -and -not ($shortcuts | Where-Object { Test-Path -LiteralPath $_ }) -and
        ($preserve -or -not (Test-Path -LiteralPath $scheme))
    } 240
    if ($preserve) { Assert-Protocol $preserve }
    Assert-Marker
    Write-Host 'PASS removed directory, uninstall registration and shortcuts, retained user data'
}

foreach ($path in @($scheme, $data, $defaultDir, $customDir) + $shortcuts) {
    if (Test-Path -LiteralPath $path) { throw 'Expected a clean disposable runner.' }
}
if ((Get-AppRegistration) -or (Get-AppProcess) -or
    (Get-NetTCPConnection -State Listen -LocalPort 47831 -ErrorAction SilentlyContinue)) {
    throw 'An existing installation, process or listener was detected.'
}
Write-Host "Installer SHA256 $((Get-FileHash -LiteralPath $setup).Hash)"
Install-Candidate $defaultDir
Start-Candidate $defaultDir
Set-Content -LiteralPath $marker -Value $runId -NoNewline
node (Join-Path $PSScriptRoot 'check-installed-mcp.cjs')
if ($LASTEXITCODE -ne 0) { throw 'Installed MCP and protocol checks failed.' }

# Exercise both the clean quit request and the installer path with the app running.
Invoke-Setup (Join-Path $defaultDir 'VoxAvatar.exe') '--quit'
Wait-Condition 'normal quit' { -not (Get-AppProcess) }
Install-Candidate $defaultDir
Assert-Marker
Start-Candidate $defaultDir
Install-Candidate $defaultDir
Assert-Marker
Start-Candidate $defaultDir
Remove-Candidate $defaultDir
Write-Host 'PASS silent reinstall while stopped and running, live uninstall'

Install-Candidate $customDir
Start-Candidate $customDir
Remove-Candidate $customDir
Write-Host 'PASS custom location with spaces'

# This fixture belongs solely to the disposable account. Never invoke its URI.
Install-Candidate $defaultDir
$foreign = '"{0}\VoxAvatar.exe" "%1" --different-owner' -f $defaultDir
Set-Item -LiteralPath $command -Value $foreign
Remove-Candidate $defaultDir $foreign
Write-Host 'PASS refused to remove a different protocol registration'
