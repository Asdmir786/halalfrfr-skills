$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$remote = 'https://github.com/Asdmir786/halalfrfr-skills.git'
$settingsPath = Join-Path $root 'settings.json'
$target = Join-Path $env:USERPROFILE '.agents\skills'
$manifest = Join-Path $target '.halalfrfr-skills.json'
$mirror = Join-Path $root 'repository.git'
$work = Join-Path (Split-Path -Parent $target) '.halalfrfr-updater-refresh'
$incoming = Join-Path $work 'snapshot\skills'
$backup = Join-Path $work 'backup'
$journal = Join-Path $work 'transaction.json'
$log = Join-Path $root 'update.log'
$report = Join-Path $root 'last-update.txt'
. (Join-Path $root 'Get-SkillUpdateReport.ps1')
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'Never'

function Write-Log([string]$Message) {
    if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).Length -gt 262144) {
        Move-Item -LiteralPath $log -Destination "$log.previous" -Force
    }
    Add-Content -LiteralPath $log -Encoding UTF8 -Value ('{0:o} {1}' -f (Get-Date), $Message)
}

function Invoke-Git {
    $result = & $git @args
    if ($LASTEXITCODE -ne 0) { throw "Git failed ($LASTEXITCODE): $($args -join ' ')" }
    $result
}

function Assert-LocalPath([string]$Path) {
    $candidate = [IO.Path]::GetFullPath($Path)
    while ($candidate) {
        if ((Test-Path -LiteralPath $candidate) -and
            ((Get-Item -LiteralPath $candidate -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unexpected linked path: $candidate"
        }
        $candidate = Split-Path -Path $candidate -Parent
    }
}

function Assert-SkillNames($Names) {
    foreach ($name in $Names) {
        if ($name -cnotmatch '^[a-z0-9][a-z0-9-]*$' -or $name -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') {
            throw "Invalid skill name: $name"
        }
    }
    if (@($Names | Sort-Object -Unique).Count -ne @($Names).Count) { throw 'Duplicate skill names' }
}

function Clear-Work {
    if (-not (Test-Path -LiteralPath $work)) { return }
    if ((Resolve-Path -LiteralPath $work).ProviderPath -ne $work) {
        throw "Unexpected staging directory: $work"
    }
    Assert-LocalPath $work
    Remove-Item -LiteralPath $work -Recurse -Force
}

function Undo-PendingInstall($Installed) {
    if (-not (Test-Path -LiteralPath $journal)) { return }
    $pending = Get-Content -LiteralPath $journal -Raw | ConvertFrom-Json
    if ($Installed.commit -eq $pending.revision) { return }
    Assert-SkillNames @($pending.names)
    Assert-SkillNames @($pending.newNames)
    foreach ($name in $pending.names) {
        $previous = Join-Path $backup $name
        $candidate = Join-Path $incoming $name
        $destination = Join-Path $target $name
        Assert-LocalPath $previous
        Assert-LocalPath $candidate
        Assert-LocalPath $destination
        if (($name -in $pending.newNames) -and -not (Test-Path -LiteralPath $candidate) -and (Test-Path -LiteralPath $destination)) {
            [IO.Directory]::Move($destination, $candidate)
        }
        if (Test-Path -LiteralPath $previous) {
            [IO.Directory]::Move($previous, $destination)
        }
    }
    Write-Log "Restored the previous installation after an interrupted refresh."
}

$lock = $null
try {
    Assert-LocalPath $root
    Assert-LocalPath $target
    Assert-LocalPath $manifest
    Assert-LocalPath $settingsPath
    Assert-LocalPath $mirror
    Assert-LocalPath $work
    $lockPath = Join-Path $root 'update.lock'
    Assert-LocalPath $lockPath
    try {
        $lock = [IO.File]::Open($lockPath, 'OpenOrCreate', 'ReadWrite', 'None')
    } catch [System.IO.IOException] {
        # Another process holding the updater lock will finish this refresh.
        if (($_.Exception.HResult -band 0xFFFF) -eq 32) { return }
        throw
    }
    $settings = Get-Content -LiteralPath $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $git = $settings.gitPath
    if (-not [IO.Path]::IsPathRooted($git) -or (Split-Path -Leaf $git) -ne 'git.exe' -or
        -not (Test-Path -LiteralPath $git -PathType Leaf)) {
        throw 'Git for Windows was not found. Run the scheduler installer again.'
    }
    $installed = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($installed.package -ne 'halalfrfr-skills' -or $installed.mode -ne 'Copy' -or $installed.target -ne 'AgentsUser') {
        throw 'The existing HalalFrFr global copy installation was not found.'
    }
    Assert-SkillNames @($installed.skills)
    if (@($installed.skills).Count -eq 0 -or @($installed.skills).Count -ne $installed.canonicalSkillCount) {
        throw 'Invalid installed skill inventory.'
    }
    Undo-PendingInstall $installed
    Clear-Work

    if (-not (Test-Path -LiteralPath $mirror)) {
        Invoke-Git init --quiet --bare $mirror
    }
    Invoke-Git -C $mirror -c credential.helper= fetch --quiet --no-tags $remote 'refs/heads/main:refs/heads/main'
    $revision = Invoke-Git -C $mirror rev-parse refs/heads/main
    if ($revision -notmatch '^[0-9a-f]{40}$') { throw 'Invalid revision reported for main.' }

    if ($installed.commit -eq $revision) {
        Write-Log "Already current at $($revision.Substring(0, 7))."
        return
    }

    $links = Invoke-Git -C $mirror ls-tree -r $revision -- skills config/skill-set.json |
        Where-Object { $_ -match '^(120000|160000) ' }
    if ($links) { throw 'The snapshot contains a symbolic link or submodule in the skill package.' }

    New-Item -ItemType Directory -Path $work, $backup | Out-Null
    $zip = Join-Path $work 'snapshot.zip'
    Invoke-Git -C $mirror archive --format=zip "--output=$zip" $revision -- skills config/skill-set.json
    $snapshot = Join-Path $work 'snapshot'
    Expand-Archive -LiteralPath $zip -DestinationPath $snapshot
    $config = Get-Content -LiteralPath (Join-Path $snapshot 'config\skill-set.json') -Raw | ConvertFrom-Json
    $names = @($config.skills | ForEach-Object { $_.name })
    Assert-SkillNames $names
    if ($names.Count -eq 0 -or $names.Count -ne $config.canonicalSkillCount) { throw 'Invalid skill inventory on main.' }
    $reportLines = @(Get-SkillUpdateReport $installed.commit $revision @($installed.skills) $names ([DateTimeOffset]::Now))
    $managed = @(@($installed.skills) + $names | Sort-Object -Unique)
    foreach ($name in $managed) {
        $destination = Join-Path $target $name
        Assert-LocalPath $destination
        if ((Test-Path -LiteralPath $destination) -and
            (($name -notin $installed.skills) -or -not (Test-Path -LiteralPath $destination -PathType Container))) {
            throw "Existing unmanaged or invalid skill path: $destination"
        }
        if ((Test-Path -LiteralPath $destination) -and
            (Get-ChildItem -LiteralPath $destination -Force -Recurse -Attributes ReparsePoint | Select-Object -First 1)) {
            throw "Managed skill contains a linked file or directory: $destination"
        }
        if (($name -in $names) -and -not (Test-Path -LiteralPath (Join-Path $incoming "$name\SKILL.md") -PathType Leaf)) {
            throw "Missing SKILL.md for $name"
        }
    }

    @{ revision = $revision; names = $managed; newNames = $names } | ConvertTo-Json |
        Set-Content -LiteralPath "$journal.new" -Encoding UTF8
    Move-Item -LiteralPath "$journal.new" -Destination $journal
    foreach ($name in $managed) {
        $destination = Join-Path $target $name
        if (Test-Path -LiteralPath $destination) {
            [IO.Directory]::Move($destination, (Join-Path $backup $name))
        }
        if ($name -in $names) {
            [IO.Directory]::Move((Join-Path $incoming $name), $destination)
        }
    }

    $next = [ordered]@{
        package = $installed.package
        target = $installed.target
        mode = $installed.mode
        canonicalSkillCount = $names.Count
        skills = $names
        installedAt = (Get-Date).ToString('o')
        source = $installed.source
        commit = $revision
    }
    $nextManifest = Join-Path $work 'manifest.json'
    $next | ConvertTo-Json | Set-Content -LiteralPath $nextManifest -Encoding UTF8
    [IO.File]::Replace($nextManifest, $manifest, (Join-Path $work 'previous-manifest.json'))
    Write-Log "Installed $($names.Count) skills at $revision."
    Clear-Work
    if ($reportLines.Count -gt 0) {
        try {
            $reportLines | Set-Content -LiteralPath $report -Encoding ASCII
        } catch {
            Write-Log "Installed the update but could not write the report: $($_.Exception.Message)"
            return
        }
        exit 10
    }
} catch {
    $failure = $_
    if ($lock) {
        try {
            if (Test-Path -LiteralPath $journal) {
                $current = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json
                Undo-PendingInstall $current
                Clear-Work
            }
        } catch {
            Write-Log "Recovery will be retried: $($_.Exception.Message)"
        }
        Write-Log "Update failed: $($failure.Exception.Message)"
    }
    throw $failure
} finally {
    if ($lock) { $lock.Dispose() }
}
