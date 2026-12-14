param(
    [switch]$Update,
    [string[]]$Only,
    [switch]$CheckOnly
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot "lib/upstream-common.ps1")

$lock = Read-UpstreamLock -RepoRoot $repoRoot
$workRoot = Join-Path ([IO.Path]::GetTempPath()) ("halalfrfr-upstream-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $workRoot -Force | Out-Null

$onlyFilter = @()
if ($Only) {
    $onlyFilter = @($Only | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

$changed = @()
$checked = @()

try {
    foreach ($source in @($lock.sources)) {
        if ($onlyFilter.Count -gt 0 -and $source.id -notin $onlyFilter) { continue }

        $checked += $source.id
        Write-Host "Processing upstream source: $($source.id)"

        if ($source.kind -eq "seeded") {
            foreach ($skill in @($source.skills)) {
                $skillRoot = Join-Path $repoRoot "skills/$($skill.name)"
                if (-not (Test-Path -LiteralPath (Join-Path $skillRoot "SKILL.md"))) {
                    throw "Seeded skill missing: $($skill.name)"
                }
                $skill.files = @(Get-FileFingerprints -SkillRoot $skillRoot -SkillName $skill.name)
            }
            continue
        }

        if ($source.kind -ne "github") {
            throw "Unsupported upstream kind: $($source.kind) ($($source.id))"
        }

        $targetRef = if ($source.pin) { $source.pin } else { Resolve-SourceTargetRef -Source $source }
        $resolved = $null
        $sourceNeedsSync = -not $Update

        if ($Update -or $CheckOnly) {
            $latestRef = Resolve-SourceTargetRef -Source $source
            $latestSha = Get-LatestGitHubSha -Repository $source.repository -Ref $latestRef
            $current = if ($source.resolvedSha) { $source.resolvedSha } else { $source.pin }
            if ($latestSha -ne $current -or ($source.releaseTagPrefix -and $latestRef -ne $source.pin)) {
                Write-Host "  Update available for $($source.id): $current ($($source.pin)) -> $latestSha ($latestRef)"
                $changed += $source.id
                if ($Update) {
                    $targetRef = $latestRef
                    $source.pin = $latestRef
                    $resolved = $latestSha
                    $sourceNeedsSync = $true
                }
            }
            else {
                Write-Host "  Up to date: $($source.id)"
            }
        }

        if ($CheckOnly) {
            continue
        }

        if (-not $sourceNeedsSync) {
            continue
        }

        if (-not $resolved) {
            $resolved = Get-LatestGitHubSha -Repository $source.repository -Ref $targetRef
        }
        $extractRoot = Join-Path $workRoot $source.id
        $checkout = Get-GitHubTarball -Repository $source.repository -Ref $resolved -DestinationDirectory $extractRoot
        $source.resolvedSha = $resolved

        $exclude = @($source.exclude)
        if (-not $exclude) { $exclude = @() }

        foreach ($skill in @($source.skills)) {
            $dest = Join-Path $repoRoot "skills/$($skill.name)"
            $copied = Copy-UpstreamTree `
                -SourceRoot $checkout `
                -SourceSubPath $skill.sourcePath `
                -DestinationRoot $dest `
                -ExcludePatterns $exclude

            if (-not (Test-Path -LiteralPath (Join-Path $dest "SKILL.md"))) {
                throw "Upstream skill $($skill.name) is missing SKILL.md after sync"
            }

            if ($skill.licenseSource) {
                $licenseSrc = Join-Path $checkout ($skill.licenseSource -replace '/', [IO.Path]::DirectorySeparatorChar)
                if (Test-Path -LiteralPath $licenseSrc) {
                    $thirdPartyDir = Join-Path $repoRoot "third-party/$($source.id)"
                    if (-not (Test-Path -LiteralPath $thirdPartyDir)) {
                        New-Item -ItemType Directory -Path $thirdPartyDir -Force | Out-Null
                    }
                    Copy-Item -LiteralPath $licenseSrc -Destination (Join-Path $thirdPartyDir "LICENSE") -Force
                }
            }

            $skill.files = @(Get-FileFingerprints -SkillRoot $dest -SkillName $skill.name)
            Write-Host "  Synced $($skill.name) ($($copied.Count) files)"
        }

        if ($source.notice) {
            $noticePath = Join-Path $repoRoot "third-party/$($source.id)/NOTICE.md"
            Write-Utf8LfFile -Path $noticePath -Content $source.notice
        }
    }

    if (-not $CheckOnly) {
        Save-UpstreamLock -RepoRoot $repoRoot -Lock $lock
        Write-Host "Updated config/upstream-skills.json"
    }
}
finally {
    if (Test-Path -LiteralPath $workRoot) {
        Remove-Item -LiteralPath $workRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Write-Host ""
Write-Host "Checked: $($checked -join ', ')"
if ($changed.Count -gt 0) {
    Write-Host "Changed: $($changed -join ', ')"
    exit 2
}
Write-Host "No upstream changes."
exit 0
