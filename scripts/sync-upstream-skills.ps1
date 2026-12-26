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

        if ($Update -and $onlyFilter.Count -eq 0 -and $source.kind -eq "github" -and $source.autoUpdate -eq $false) { continue }

        $checked += $source.id
        Write-Host "Processing upstream source: $($source.id)"

        if ($source.kind -eq "seeded") {
            foreach ($skill in @($source.skills)) {
                $skillRoot = Join-Path $repoRoot "skills/$($skill.name)"
                if (-not (Test-Path -LiteralPath (Join-Path $skillRoot "SKILL.md"))) {
                    throw "Seeded skill missing: $($skill.name)"
                }
                $skill.files = @(Get-FileFingerprints -SkillRoot $skillRoot -PathPrefix "skills/$($skill.name)")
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
            $latestSha = Get-LatestGitHubSha -Repository $source.repository -Ref $latestRef -TrackPath $source.trackPath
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
            if ($skill.name -cnotmatch '^[a-z0-9][a-z0-9-]*$') {
                throw "Invalid upstream skill name: $($skill.name)"
            }

            $pathPrefix = "skills/$($skill.name)"
            $entryPoint = "SKILL.md"
            if ($skill.referenceEntry) {
                $pathPrefix += "/references/upstream"
                $entryPoint = $skill.referenceEntry
            }
            $dest = [IO.Path]::GetFullPath((Join-Path $repoRoot $pathPrefix))
            $sourcePath = Join-Path (Join-Path $checkout $skill.sourcePath) $entryPoint
            if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
                throw "Upstream package $($source.id) is missing $entryPoint"
            }
            # The fixed destination below must stay under the known skill root.
            $destinationAncestor = $dest
            while ($destinationAncestor -and $destinationAncestor -ne $repoRoot) {
                if ((Test-Path -LiteralPath $destinationAncestor) -and
                    (Get-Item -LiteralPath $destinationAncestor -Force).Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
                    throw "Upstream destination contains a linked path: $destinationAncestor"
                }
                $destinationAncestor = Split-Path -Parent $destinationAncestor
            }
            if ($destinationAncestor -ne $repoRoot) {
                throw "Upstream destination escapes the repository: $dest"
            }

            $copied = Copy-UpstreamTree `
                -SourceRoot $checkout `
                -SourceSubPath $skill.sourcePath `
                -DestinationRoot $dest `
                -ExcludePatterns $exclude `
                -IncludeHidden:([bool]$source.preserveBytes)

            if (-not (Test-Path -LiteralPath (Join-Path $dest $entryPoint) -PathType Leaf)) {
                throw "Synced package $($source.id) is missing $entryPoint"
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

            $skill.files = @(Get-FileFingerprints -SkillRoot $dest -PathPrefix $pathPrefix -PreserveBytes:([bool]$source.preserveBytes))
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
