[CmdletBinding()]
param([string]$ScratchRoot = [IO.Path]::GetTempPath())

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
if ($env:OS -ne 'Windows_NT') { throw 'Run the Windows updater test on Windows.' }

$scratch = [IO.Path]::TrimEndingDirectorySeparator((Resolve-Path -LiteralPath $ScratchRoot).ProviderPath)
$fixture = Join-Path $scratch ('halalfrfr-scheduler-test-' + [Guid]::NewGuid().ToString('N'))
$repo = Split-Path -Parent $PSScriptRoot
$updaterSource = Join-Path $repo 'scripts/windows/updater'
$git = (Get-Command git.exe -CommandType Application | Select-Object -First 1).Source
$powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$upstream = Join-Path $fixture 'upstream'
$fixtureProfile = Join-Path $fixture 'profile'
$target = Join-Path $fixtureProfile '.agents\skills'
$runtime = Join-Path $fixture 'local-app-data\HalalFrFrSkillsUpdater'
$manifestPath = Join-Path $target '.halalfrfr-skills.json'
$reportPath = Join-Path $runtime 'last-update.txt'

function Write-FixtureFile([string]$Path, [string]$Content) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force | Out-Null
    [IO.File]::WriteAllText($Path, $Content)
}

function Invoke-TestGit {
    $result = & $git -C $upstream @args
    if ($LASTEXITCODE -ne 0) { throw "Fixture Git command failed: $args" }
    $result
}

function Set-FixtureInventory([string[]]$Names) {
    $catalog = @{
        canonicalSkillCount = $Names.Count
        skills = @($Names | ForEach-Object { @{name = $_} })
    } | ConvertTo-Json -Depth 4
    Write-FixtureFile (Join-Path $upstream 'config/skill-set.json') $catalog
}

function Invoke-FixtureUpdater([int]$ExpectedCode) {
    $outputPath = Join-Path $fixture 'worker-output.txt'
    & $powershell -NoProfile -NonInteractive -File (Join-Path $runtime 'Update-HalalFrFrSkills.ps1') *> $outputPath
    if ($LASTEXITCODE -ne $ExpectedCode) {
        Get-Content -LiteralPath $outputPath | Write-Host
        throw "Expected updater exit $ExpectedCode, received $LASTEXITCODE."
    }
}

$originalEnvironment = @{}
foreach ($key in 'USERPROFILE', 'GIT_CONFIG_COUNT', 'GIT_CONFIG_KEY_0', 'GIT_CONFIG_VALUE_0') {
    $originalEnvironment[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
}

try {
    New-Item -ItemType Directory -Path $upstream, $runtime -Force | Out-Null
    Copy-Item -Path (Join-Path $updaterSource '*') -Destination $runtime
    Write-FixtureFile (Join-Path $runtime 'settings.json') (@{gitPath = $git} | ConvertTo-Json)

    Invoke-TestGit init --quiet --initial-branch=main
    Set-FixtureInventory @('fixture-existing')
    Write-FixtureFile (Join-Path $upstream 'skills/fixture-existing/SKILL.md') 'previous'
    Invoke-TestGit add -- config skills
    Invoke-TestGit -c 'user.name=Fixture' -c 'user.email=fixture@example.invalid' commit --quiet -m 'Initial skill'
    $previous = Invoke-TestGit rev-parse HEAD
    $manifest = @{
        package = 'halalfrfr-skills'
        mode = 'Copy'
        target = 'AgentsUser'
        canonicalSkillCount = 1
        skills = @('fixture-existing')
        source = $upstream
        commit = $previous
    } | ConvertTo-Json
    Write-FixtureFile $manifestPath $manifest
    Write-FixtureFile (Join-Path $target 'fixture-existing/SKILL.md') 'previous'
    Write-FixtureFile (Join-Path $target 'fixture-unmanaged/SKILL.md') 'independent'

    Set-FixtureInventory @('fixture-existing', 'fixture-new')
    Write-FixtureFile (Join-Path $upstream 'skills/fixture-existing/SKILL.md') 'updated'
    Write-FixtureFile (Join-Path $upstream 'skills/fixture-new/SKILL.md') 'added'
    Invoke-TestGit add -- config skills
    Invoke-TestGit -c 'user.name=Fixture' -c 'user.email=fixture@example.invalid' commit --quiet -m 'Update and add skills'
    $expected = Invoke-TestGit rev-parse HEAD
    $env:USERPROFILE = $fixtureProfile
    $env:GIT_CONFIG_COUNT = '1'
    $env:GIT_CONFIG_KEY_0 = "url.$($upstream.Replace('\', '/')).insteadOf"
    $env:GIT_CONFIG_VALUE_0 = 'https://github.com/Asdmir786/halalfrfr-skills.git'

    $collision = Join-Path $target 'fixture-new/SKILL.md'
    Write-FixtureFile $collision 'private'
    Invoke-FixtureUpdater 1
    if ((Get-Content -LiteralPath $collision -Raw) -ne 'private' -or
        (Get-Content -LiteralPath (Join-Path $target 'fixture-existing/SKILL.md') -Raw) -ne 'previous' -or
        (Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json).commit -ne $previous -or
        (Test-Path -LiteralPath $reportPath)) {
        throw 'The first refresh modified an installation with an unmanaged collision.'
    }

    # Move the fixture collision aside so the updater can retry the same revision.
    $resolvedCollision = (Resolve-Path -LiteralPath (Split-Path -Parent $collision)).ProviderPath
    if ($resolvedCollision -ne (Join-Path $target 'fixture-new')) { throw 'Unexpected collision fixture path.' }
    [IO.Directory]::Move($resolvedCollision, (Join-Path $fixture 'saved-collision'))

    Invoke-FixtureUpdater 10
    $installed = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $report = Get-Content -LiteralPath $reportPath -Raw
    if ($installed.commit -ne $expected -or $installed.canonicalSkillCount -ne 2 -or
        (Get-Content -LiteralPath (Join-Path $target 'fixture-existing/SKILL.md') -Raw) -ne 'updated' -or
        (Get-Content -LiteralPath (Join-Path $target 'fixture-new/SKILL.md') -Raw) -ne 'added' -or
        (Get-Content -LiteralPath (Join-Path $target 'fixture-unmanaged/SKILL.md') -Raw) -ne 'independent' -or
        $report -notmatch 'Updated\s+fixture-existing' -or $report -notmatch 'Added\s+fixture-new') {
        throw 'The successful refresh did not install and report the expected update.'
    }

    $reportTimestamp = (Get-Item -LiteralPath $reportPath).LastWriteTimeUtc
    Invoke-FixtureUpdater 0
    if ((Get-Item -LiteralPath $reportPath).LastWriteTimeUtc -ne $reportTimestamp) {
        throw 'An unchanged refresh rewrote the update report.'
    }
} finally {
    foreach ($key in $originalEnvironment.Keys) {
        [Environment]::SetEnvironmentVariable($key, $originalEnvironment[$key], 'Process')
    }
    if (Test-Path -LiteralPath $fixture -PathType Container) {
        $resolvedFixture = [IO.Path]::TrimEndingDirectorySeparator((Resolve-Path -LiteralPath $fixture).ProviderPath)
        if ($resolvedFixture -ne $fixture -or [IO.Path]::GetDirectoryName($resolvedFixture) -ne $scratch) {
            throw 'Unexpected Windows test fixture directory.'
        }
        Remove-Item -LiteralPath $resolvedFixture -Recurse -Force
    }
}

Write-Host 'PASS: Windows refresh updates the managed snapshot, protects unmanaged paths, and reports only material changes.'
