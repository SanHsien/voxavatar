#Requires -Version 7.2
# Run only after check-installed-windows.ps1 in the disposable Windows job in ci.yml.
# Never install on a developer's PC.
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $IsWindows -or $env:GITHUB_ACTIONS -cne 'true' -or
    $env:GITHUB_REPOSITORY -ine 'SanHsien/voxavatar' -or
    $env:GITHUB_REF -cne 'refs/heads/main' -or
    $env:GITHUB_EVENT_NAME -cne 'workflow_dispatch' -or
    $env:VOX_SMOKE_RUNNER -cne 'github-hosted' -or
    $env:VOX_TEST_INTERACTIVE -ine 'true') {
    throw 'Only an opted-in manual main run on a disposable GitHub-hosted Windows runner may use the interactive installer.'
}
if ($env:VOX_TEST_UPGRADE -ieq 'true') {
    throw 'interactive_installer cannot be combined with upgrade_v107.'
}

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

$root = Split-Path -Parent $PSScriptRoot
$package = Get-Content -LiteralPath (Join-Path $root 'package.json') -Raw | ConvertFrom-Json
$version = $package.version
if ($package.build.nsis.oneClick -ne $false -or
    $package.build.nsis.allowToChangeInstallationDirectory -ne $true) {
    throw 'The package is not configured as the expected interactive NSIS wizard.'
}

$setup = Join-Path $root "release\VoxAvatar-$version-windows-x64-setup.exe"
$unpacked = Join-Path $root 'release\win-unpacked'
$defaultDir = Join-Path $env:LOCALAPPDATA 'Programs\VoxAvatar'
$data = Join-Path $env:APPDATA 'VoxAvatar'
$marker = Join-Path $data 'installer-smoke.txt'
$scheme = 'HKCU:\Software\Classes\voxavatar'
$command = "$scheme\shell\open\command"
$shortcuts = @(
    (Join-Path ([Environment]::GetFolderPath('Programs')) 'VoxAvatar.lnk'),
    (Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'VoxAvatar.lnk')
)
$runId = [guid]::NewGuid().ToString('N')

if (-not (Test-Path -LiteralPath $setup -PathType Leaf) -or
    -not (Test-Path -LiteralPath $unpacked -PathType Container)) {
    throw 'The fresh-runner package outputs are missing.'
}

function Get-AppRegistration {
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall'
    if (-not (Test-Path -LiteralPath $key)) { return @() }
    @(Get-ChildItem -LiteralPath $key |
        Where-Object { $_.GetValue('DisplayName') -match '^VoxAvatar(?: |$)' })
}

function Get-AppProcess {
    @(Get-Process -Name 'VoxAvatar', 'voxavatar-audio-listener' -ErrorAction SilentlyContinue)
}

function Wait-Condition([string]$label, [scriptblock]$test, [int]$seconds = 60) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    do {
        if (& $test) { return }
        Start-Sleep -Milliseconds 500
    } while ($timer.Elapsed.TotalSeconds -lt $seconds)
    throw "Timed out after $seconds seconds waiting for $label."
}

function Get-ProcessPath([System.Diagnostics.Process]$process) {
    try {
        $process.Refresh()
        return $process.Path
    } catch {
        throw "Could not inspect process $($process.Id) without widening the UI test scope."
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

function Get-InstallerWindow([System.Diagnostics.Process]$process) {
    if ($process.HasExited) { return $null }
    $process.Refresh()
    $handle = $process.MainWindowHandle
    if ($handle -eq [IntPtr]::Zero) { return $null }
    $window = [System.Windows.Automation.AutomationElement]::FromHandle($handle)
    if ($window.Current.ProcessId -ne $process.Id) {
        throw "Installer window PID $($window.Current.ProcessId) did not match installer PID $($process.Id)."
    }
    $window
}

# NSIS uses control 1 on the parent dialog for Next, Install and Finish.
# Off-screen UIA results on a runner do not establish Win32 visibility.
Add-Type -TypeDefinition @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class WizardDialog {
    [DllImport("user32.dll")] static extern IntPtr GetDlgItem(IntPtr dialog, int id);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint pid);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll")] static extern bool IsWindowEnabled(IntPtr window);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int GetClassName(IntPtr window, StringBuilder text, int length);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern IntPtr SendMessageTimeout(IntPtr window, uint msg, UIntPtr length, StringBuilder text, uint flags, uint ms, out UIntPtr result);
    public static IntPtr Primary(IntPtr dialog, uint process) {
        uint owner;
        GetWindowThreadProcessId(dialog, out owner);
        if (owner != process || !IsWindowVisible(dialog) || !IsWindowEnabled(dialog)) return IntPtr.Zero;
        var cls = new StringBuilder(64);
        if (GetClassName(dialog, cls, 64) == 0 || cls.ToString() != "#32770") return IntPtr.Zero;
        var button = GetDlgItem(dialog, 1);
        if (button == IntPtr.Zero || !IsWindowVisible(button) || !IsWindowEnabled(button)) return IntPtr.Zero;
        GetWindowThreadProcessId(button, out owner);
        if (owner != process || GetClassName(button, cls, 64) == 0 || cls.ToString() != "Button") return IntPtr.Zero;
        return button;
    }
    [DllImport("user32.dll", EntryPoint = "PostMessageW")]
    static extern bool PostMessage(IntPtr window, uint message, UIntPtr wParam, IntPtr lParam);
    public static void Click(IntPtr dialog, uint process, IntPtr button, string caption) {
        if (button == IntPtr.Zero || Primary(dialog, process) != button || Caption(button) != caption)
            throw new InvalidOperationException("Wizard changed before invocation; no click.");
        if (!PostMessage(button, 0x00F5, UIntPtr.Zero, IntPtr.Zero)) // BM_CLICK
            throw new InvalidOperationException("The NSIS button did not accept the request.");
    }
    public static string Caption(IntPtr button) {
        var text = new StringBuilder(96);
        UIntPtr count;
        // WM_GETTEXT with SMTO_ABORTIFHUNG. No unbounded cross-process waits.
        if (SendMessageTimeout(button, 13, (UIntPtr)96, text, 2, 1500, out count) == IntPtr.Zero)
            throw new InvalidOperationException("Unable to read the wizard button.");
        if (count.ToUInt64() >= 95) throw new InvalidOperationException("Unexpected wizard caption length.");
        return text.ToString();
    }
}
"@

function Assert-NoAgreementPage([System.Windows.Automation.AutomationElement]$window) {
    $elements = @($window.FindAll(
        [System.Windows.Automation.TreeScope]::Descendants,
        [System.Windows.Automation.Condition]::TrueCondition))
    $names = @($elements | ForEach-Object { $_.Current.Name } | Where-Object { $_ })
    $agreement = @($names | Where-Object { $_ -match '(?i)(license|licence|eula|terms|accept|agree)' })
    if ($agreement.Count -gt 0) {
        throw "Installer presented an agreement or license control; no consent was automated: $($agreement -join ', ')"
    }
}

function Get-WizardAction([string]$caption) {
    $name = ($caption -replace '&', '').Trim()
    switch -CaseSensitive ($name) {
        'Next >' { return 'Next' }
        'Next' { return 'Next' }
        'Install' { return 'Install' }
        'Finish' { return 'Finish' }
        default { throw "Unrecognized primary button. No click: $name" }
    }
}

function Get-KnownButton([System.Diagnostics.Process]$process, $window) {
    $handle = $process.MainWindowHandle
    if ($window.Current.NativeWindowHandle -ne $handle.ToInt64() -or
        $window.Current.ProcessId -ne $process.Id -or $window.Current.Name -notmatch 'VoxAvatar') {
        throw 'Unexpected installer window. No click.'
    }
    $control = [WizardDialog]::Primary($handle, $process.Id)
    if ($control -eq [IntPtr]::Zero) { return $null }
    $caption = [WizardDialog]::Caption($control)
    $action = Get-WizardAction $caption
    if ([WizardDialog]::Primary($handle, $process.Id) -ne $control -or
        [WizardDialog]::Caption($control) -cne $caption) {
        throw 'Native installer action changed. No click.'
    }
    return [pscustomobject]@{ Action = $action; Name = $caption; Control = $control; Dialog = $handle }
}

function Assert-InstalledArtifacts {
    foreach ($name in @('VoxAvatar.exe', 'resources\app.asar', 'resources\native\win32\voxavatar-audio-listener.exe')) {
        $expectedPath = Join-Path $unpacked $name
        $actualPath = Join-Path $defaultDir $name
        if (-not (Test-Path -LiteralPath $expectedPath -PathType Leaf) -or
            -not (Test-Path -LiteralPath $actualPath -PathType Leaf)) {
            throw "Missing installed artifact: $name"
        }
        $expected = Get-FileHash -LiteralPath $expectedPath
        $actual = Get-FileHash -LiteralPath $actualPath
        if ($actual.Hash -cne $expected.Hash) { throw "Installed file mismatch: $name" }
    }
}

function Assert-InstalledRegistration {
    $exe = Join-Path $defaultDir 'VoxAvatar.exe'
    Assert-Protocol ('"{0}" "%1"' -f $exe)
    $entry = @(Get-AppRegistration)
    $expectedUninstall = '"{0}\Uninstall VoxAvatar.exe" /currentuser' -f $defaultDir
    if ($entry.Count -ne 1 -or $entry[0].GetValue('DisplayVersion') -ne $version -or
        $entry[0].GetValue('UninstallString') -ine $expectedUninstall) {
        throw 'Missing, duplicate or incorrect interactive-install uninstall entry.'
    }
}

function Start-InstalledProduct {
    $exe = Join-Path $defaultDir 'VoxAvatar.exe'
    $processes = @(Get-Process -Name 'VoxAvatar' -ErrorAction SilentlyContinue)
    foreach ($process in $processes) {
        if ((Get-ProcessPath $process) -ine $exe) {
            throw "An unexpected VoxAvatar process was present: PID $($process.Id)."
        }
    }
    if ($processes.Count -eq 0) {
        Start-Process -FilePath $exe -ArgumentList '--background' -WindowStyle Hidden | Out-Null
    }
    Wait-Condition 'installed product loopback bridge' {
        $listeners = @(Get-NetTCPConnection -State Listen -LocalPort 47831 -ErrorAction SilentlyContinue)
        if ($listeners.Count -eq 0) { return $false }
        if ($listeners.Count -ne 1) { throw 'Unexpected number of loopback bridge listeners.' }
        $owner = Get-Process -Id $listeners[0].OwningProcess -ErrorAction Stop
        if ((Get-ProcessPath $owner) -ine $exe -or $listeners[0].LocalAddress -ne '127.0.0.1') {
            throw 'Unexpected loopback bridge owner or address.'
        }
        return $true
    }
    $health = Invoke-RestMethod 'http://127.0.0.1:47831/health' -NoProxy -MaximumRedirection 0 -TimeoutSec 5
    if ($health.ok -isnot [bool] -or -not $health.ok) { throw 'Installed product health check failed.' }
    Assert-Protocol ('"{0}" "%1"' -f $exe)
}

function Stop-InstalledProduct {
    $exe = Join-Path $defaultDir 'VoxAvatar.exe'
    $quit = Start-Process -FilePath $exe -ArgumentList '--quit' -WindowStyle Hidden -PassThru
    if (-not $quit.WaitForExit(30000) -or $quit.ExitCode -ne 0) { throw 'Installed product did not accept the bounded quit request.' }
    Wait-Condition 'installed product to stop before removal' { return (@(Get-AppProcess).Count -eq 0) } 60
}

function Remove-InstalledProduct {
    $uninstaller = Join-Path $defaultDir 'Uninstall VoxAvatar.exe'
    $stub = Start-Process -FilePath $uninstaller -ArgumentList '/S' -WindowStyle Hidden -PassThru
    if (-not $stub.WaitForExit(240000) -or $stub.ExitCode -ne 0) { throw 'Uninstaller stub failed or timed out.' }
    Wait-Condition 'interactive-install cleanup' {
        return (-not (Test-Path -LiteralPath $defaultDir) -and
            @(Get-AppRegistration).Count -eq 0 -and
            @(Get-AppProcess).Count -eq 0 -and
            -not ($shortcuts | Where-Object { Test-Path -LiteralPath $_ }))
    } 240
    if (Test-Path -LiteralPath $scheme) {
        throw 'Interactive install removal left the protocol registration before fixture restoration.'
    }
    Assert-Marker
}

# The prior gate intentionally keeps an owner with a different command.
# Accept only that exact fixture before exercising the installer's replacement.
$originalProtocolCommand = '"{0}\VoxAvatar.exe" "%1" --different-owner' -f $defaultDir
Assert-Protocol $originalProtocolCommand

if (@(Get-AppRegistration).Count -ne 0 -or @(Get-AppProcess).Count -ne 0 -or
    (Get-NetTCPConnection -State Listen -LocalPort 47831 -ErrorAction SilentlyContinue) -or
    (Test-Path -LiteralPath $defaultDir)) {
    throw 'The silent gate did not leave a clean install state for the interactive test.'
}

[void][IO.Directory]::CreateDirectory($data)
Set-Content -LiteralPath $marker -Value $runId -NoNewline
Write-Host "Installer SHA256 $((Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash)"

$installer = Start-Process -FilePath $setup -PassThru
$actions = [System.Collections.Generic.List[string]]::new()
$finished = $false
$sawDialog = $false
$deadline = [DateTimeOffset]::UtcNow.AddSeconds(120)
while (-not $finished) {
    if ([DateTimeOffset]::UtcNow -gt $deadline) {
        throw "Wizard timed out after 120 seconds. PID window found: $sawDialog. Actions: $($actions.Count)."
    }
    if ($installer.HasExited) {
        throw "Interactive installer exited before Finish with code $($installer.ExitCode)."
    }
    $window = Get-InstallerWindow $installer
    if ($null -eq $window) {
        Start-Sleep -Milliseconds 500
        continue
    }
    if (!$sawDialog) {
        Write-Host "Installer dialog class $($window.Current.ClassName), PID verified"
        $sawDialog = $true
    }
    Assert-NoAgreementPage $window
    $button = Get-KnownButton $installer $window
    if ($null -eq $button) {
        Start-Sleep -Milliseconds 350
        continue
    }
    if ($actions.Count -ge 8) { throw 'Interactive installer exceeded the bounded known-button action count.' }
    if (($actions.Count -gt 0 -and $actions[-1] -like 'Install:*' -and $button.Action -ne 'Finish') -or
        ($button.Action -eq 'Finish' -and ($actions.Count -eq 0 -or $actions[-1] -notlike 'Install:*'))) {
        throw 'Unexpected installer page sequence.'
    }
    Assert-NoAgreementPage $window
    [WizardDialog]::Click($button.Dialog, $installer.Id, $button.Control, $button.Name)
    $actions.Add("$($button.Action):$($button.Name)")
    Write-Host "Invoked wizard action $($button.Action)"
    if ($button.Action -eq 'Finish') { $finished = $true }
    Start-Sleep -Milliseconds 350
}
if (-not ($actions | Where-Object { $_ -like 'Install:*' })) {
    throw "The NSIS wizard never exposed its known Install button. Actions: $($actions -join ', ')"
}
if (-not $installer.WaitForExit(120000) -or $installer.ExitCode -ne 0) {
    throw "Interactive installer failed or timed out after Finish: $($installer.ExitCode)"
}
Write-Host "PASS interactive NSIS wizard buttons: $($actions -join ', ')"

Wait-Condition 'interactive installation artifacts' { Test-Path -LiteralPath (Join-Path $defaultDir 'VoxAvatar.exe') } 60
Assert-InstalledArtifacts
Assert-InstalledRegistration
Write-Host 'PASS interactive installation artifacts, protocol and uninstall registration'
Start-InstalledProduct
Write-Host 'PASS product launched from the interactive installation and passed loopback health'
Stop-InstalledProduct
Remove-InstalledProduct
Write-Host 'PASS interactive installation removed cleanly and retained the test user-data marker'

New-Item -Path $scheme -Force | Out-Null
New-ItemProperty -Path $scheme -Name 'URL Protocol' -Value '' -PropertyType String -Force | Out-Null
New-Item -Path $command -Force | Out-Null
Set-Item -LiteralPath $command -Value $originalProtocolCommand
Assert-Protocol $originalProtocolCommand
Write-Host 'PASS restored the known disposable-runner protocol fixture'
