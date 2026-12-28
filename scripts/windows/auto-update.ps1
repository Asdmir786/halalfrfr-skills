[CmdletBinding()]
param([switch]$Remove)

$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'This installer requires Windows Task Scheduler.' }

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$root = Join-Path $env:LOCALAPPDATA 'HalalFrFrSkillsUpdater'
$taskLabel = 'HalalFrFr Skills Auto Update'
$launcher = Join-Path $root 'Run-HalalFrFrSkillsUpdater.vbs'
$launcherArguments = '//B //NoLogo "{0}"' -f $launcher
$scriptHost = Join-Path $env:SystemRoot 'System32\wscript.exe'

function Test-OwnedTask($Task) {
    if (-not $Task -or @($Task.Actions).Count -ne 1 -or $Task.Actions[0].Execute -ne $scriptHost -or
        $Task.Actions[0].Arguments -ne $launcherArguments) { return $false }

    $owner = $Task.Principal.UserId
    if ($owner -eq $identity.User.Value -or $owner -eq $identity.Name) { return $true }
    try {
        return ([Security.Principal.NTAccount]::new($owner).Translate([Security.Principal.SecurityIdentifier])).Value -eq $identity.User.Value
    } catch [Security.Principal.IdentityNotMappedException] {
        return $false
    }
}

$legacy = Get-ScheduledTask -TaskPath '\' -TaskName $taskLabel -ErrorAction SilentlyContinue
$taskName = if (Test-OwnedTask $legacy) { $taskLabel } else { "$taskLabel - $($identity.User.Value)" }
$existing = Get-ScheduledTask -TaskPath '\' -TaskName $taskName -ErrorAction SilentlyContinue
if ($existing -and -not (Test-OwnedTask $existing)) { throw "A different task already uses $taskName." }

if ($Remove) {
    if ($existing) { Unregister-ScheduledTask -TaskPath '\' -TaskName $taskName -Confirm:$false }
    Write-Host 'HalalFrFr scheduling is disabled for this account. Installed skills and updater logs are still available.'
    return
}

$skillRoot = Join-Path $env:USERPROFILE '.agents\skills'
$manifest = Join-Path $skillRoot '.halalfrfr-skills.json'
if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) {
    throw 'Install the global HalalFrFr copy first with pwsh ./scripts/setup.ps1.'
}
$installed = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
if ($installed.package -ne 'halalfrfr-skills' -or $installed.target -ne 'AgentsUser' -or $installed.mode -ne 'Copy') {
    throw 'The scheduler requires a HalalFrFr AgentsUser installation in Copy mode.'
}
$git = (Get-Command git.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
if (-not (Test-Path -LiteralPath $scriptHost -PathType Leaf)) { throw 'Windows Script Host is required.' }

function Assert-PlainPath([string]$Path) {
    for ($candidate = [IO.Path]::GetFullPath($Path); $candidate; $candidate = Split-Path -Parent $candidate) {
        if ((Test-Path -LiteralPath $candidate) -and
            (Get-Item -LiteralPath $candidate -Force).Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
            throw "Unexpected linked path: $candidate"
        }
    }
}

function Write-UpdaterFile([string]$Name, [byte[]]$Bytes) {
    $destination = Join-Path $root $Name
    $temporary = Join-Path $root ('stage-' + [Guid]::NewGuid().ToString('N'))
    Assert-PlainPath $destination
    try {
        [IO.File]::WriteAllBytes($temporary, $Bytes)
        if (Test-Path -LiteralPath $destination) {
            $backup = "$destination.previous"
            Assert-PlainPath $backup
            [IO.File]::Replace($temporary, $destination, $backup)
        } else {
            [IO.File]::Move($temporary, $destination)
        }
    } finally {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
}

$lockPath = Join-Path $root 'update.lock'
Assert-PlainPath $lockPath
New-Item -ItemType Directory -Path $root -Force | Out-Null
$lock = [IO.File]::Open($lockPath, 'OpenOrCreate', 'ReadWrite', 'None')
try {
    if (Test-Path -LiteralPath (Join-Path $root 'refresh\transaction.json')) {
        throw 'The previous updater has a pending recovery. Run the existing scheduled task before reinstalling.'
    }
    $settings = @{ gitPath = $git } | ConvertTo-Json
    Write-UpdaterFile 'settings.json' ([Text.Encoding]::UTF8.GetBytes($settings))
    foreach ($name in 'Get-SkillUpdateReport.ps1', 'Update-HalalFrFrSkills.ps1', 'Show-HalalFrFrUpdate.cmd', 'Run-HalalFrFrSkillsUpdater.vbs') {
        $source = Join-Path $PSScriptRoot "updater/$name"
        Write-UpdaterFile $name ([IO.File]::ReadAllBytes($source))
    }

    $action = New-ScheduledTaskAction -Execute $scriptHost -Argument $launcherArguments -WorkingDirectory $root
    $triggers = @(
        New-ScheduledTaskTrigger -AtLogOn -User $identity.Name
        New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(15) -RepetitionInterval (New-TimeSpan -Minutes 15)
    )
    $principal = New-ScheduledTaskPrincipal -UserId $identity.Name -LogonType Interactive -RunLevel Limited
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 10) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    Register-ScheduledTask -TaskPath '\' -TaskName $taskName -Action $action -Trigger $triggers -Principal $principal -Settings $settings -Description 'Refresh HalalFrFr Codex skills for the current user from GitHub main.' -Force | Out-Null
} finally {
    $lock.Dispose()
}

Start-ScheduledTask -TaskPath '\' -TaskName $taskName
Write-Host "Enabled $taskName. Updates check now, at sign-in, and every 15 minutes while signed in."
Write-Host "Updater log: $(Join-Path $root 'update.log')"
