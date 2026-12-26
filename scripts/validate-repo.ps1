$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$configPath = Join-Path $repoRoot "config/skill-set.json"

$validationErrors = @()

function Add-ValidationError {
    param([string]$Message)

    $script:validationErrors += $Message
}

function Get-NormalizedTextFingerprint {

    param(
        [string]$Path
    )

    $text = [IO.File]::ReadAllText($Path)

    $normalized = $text.Replace(
        "`r`n",
        "`n"
    ).Replace(
        "`r",
        "`n"
    )

    $encoding = [System.Text.UTF8Encoding]::new($false)
    $bytes = $encoding.GetBytes($normalized)

    $sha256 = [System.Security.Cryptography.SHA256]::Create()

    try {
        $hashBytes = $sha256.ComputeHash($bytes)
    }
    finally {
        $sha256.Dispose()
    }

    return [PSCustomObject]@{
        Bytes = $bytes.Length
        SHA256 = [Convert]::ToHexString($hashBytes)
    }
}

if (-not (Test-Path $configPath)) {
    throw "Missing config/skill-set.json"
}

$config = Get-Content `
    $configPath `
    -Raw |
    ConvertFrom-Json

$expectedSkills = @(
    $config.skills |
    ForEach-Object {
        $_.name
    }
)

# Keep bundled official instructions intact, including upstream descriptions.
$upstreamLockPath = Join-Path $repoRoot "config/upstream-gsap.json"
$upstreamSkillsLockPath = Join-Path $repoRoot "config/upstream-skills.json"
$upstreamCategories = @(
    "official-gsap",
    "official-anthropic",
    "official-impeccable",
    "official-prisma",
    "official-vercel",
    "official-shadcn",
    "companion"
)
$upstreamSkillNames = @(
    $config.skills |
    Where-Object { $_.category -in $upstreamCategories } |
    ForEach-Object { $_.name } |
    Sort-Object
)

if (Test-Path $upstreamLockPath) {
    $upstreamLock = Get-Content $upstreamLockPath -Raw | ConvertFrom-Json
    $gsapSkillNames = @(
        $config.skills |
        Where-Object { $_.category -eq "official-gsap" } |
        ForEach-Object { $_.name } |
        Sort-Object
    )
    $lockedSkillPaths = @(
        $upstreamLock.files |
        Where-Object { $_.path -like "skills/*/SKILL.md" } |
        ForEach-Object { $_.path } |
        Sort-Object
    )
    $expectedUpstreamPaths = @(
        $gsapSkillNames | ForEach-Object { "skills/$_/SKILL.md" }
    )

    if (($lockedSkillPaths -join "`n") -ne ($expectedUpstreamPaths -join "`n")) {
        Add-ValidationError "GSAP provenance does not match the configured official skill inventory."
    }

    foreach ($file in $upstreamLock.files) {
        $filePath = Join-Path $repoRoot $file.path
        if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
            Add-ValidationError "Missing upstream file: $($file.path)"
            continue
        }
        $fingerprint = Get-NormalizedTextFingerprint -Path $filePath
        if ($fingerprint.SHA256 -ne $file.sha256) {
            Add-ValidationError "Upstream content differs from pinned source: $($file.path)"
        }
    }

    if ("third-party/gsap-skills/LICENSE" -notin @($upstreamLock.files.path)) {
        Add-ValidationError "GSAP upstream license is not covered by provenance."
    }
}
else {
    Add-ValidationError "Missing config/upstream-gsap.json"
}

if (Test-Path $upstreamSkillsLockPath) {
    $upstreamSkillsLock = Get-Content $upstreamSkillsLockPath -Raw | ConvertFrom-Json
    $lockedExtraNames = @(
        foreach ($source in @($upstreamSkillsLock.sources)) {
            foreach ($skill in @($source.skills)) {
                $skill.name
            }
        }
    ) | Sort-Object
    $configuredExtraNames = @(
        $config.skills |
        Where-Object { $_.category -in @("official-anthropic", "official-impeccable", "official-prisma", "official-vercel", "official-shadcn", "companion") } |
        ForEach-Object { $_.name } |
        Sort-Object
    )
    if (($lockedExtraNames -join "`n") -ne ($configuredExtraNames -join "`n")) {
        Add-ValidationError "upstream-skills provenance does not match the configured third-party skill inventory."
    }

    foreach ($source in @($upstreamSkillsLock.sources)) {
        $noticePath = Join-Path $repoRoot "third-party/$($source.id)/NOTICE.md"
        if (-not (Test-Path -LiteralPath $noticePath -PathType Leaf)) {
            Add-ValidationError "Missing third-party notice: third-party/$($source.id)/NOTICE.md"
        }
        $licensePath = Join-Path $repoRoot "third-party/$($source.id)/LICENSE"
        if (-not (Test-Path -LiteralPath $licensePath -PathType Leaf)) {
            Add-ValidationError "Missing third-party license: third-party/$($source.id)/LICENSE"
        }

        foreach ($skill in @($source.skills)) {
            if ($source.preserveBytes) {
                $snapshot = "skills/$($skill.name)"
                if ($skill.referenceEntry) { $snapshot += "/references/upstream" }
                $snapshotRoot = Join-Path $repoRoot $snapshot
                $actualPaths = @(
                    Get-ChildItem -LiteralPath $snapshotRoot -Recurse -Force -File |
                    ForEach-Object {
                        "$snapshot/" + ([IO.Path]::GetRelativePath($snapshotRoot, $_.FullName) -replace '\\', '/')
                    } | Sort-Object
                )
                $lockedPaths = @($skill.files.path | Sort-Object)
                if (($actualPaths -join "`n") -cne ($lockedPaths -join "`n")) {
                    Add-ValidationError "Upstream package file inventory differs from pin: $snapshot"
                }
            }
            foreach ($file in @($skill.files)) {
                $filePath = Join-Path $repoRoot $file.path
                if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
                    Add-ValidationError "Missing upstream-skills file: $($file.path)"
                    continue
                }
                $actualHash = if ($source.preserveBytes) {
                    (Get-FileHash -Algorithm SHA256 -LiteralPath $filePath).Hash
                }
                else {
                    (Get-NormalizedTextFingerprint -Path $filePath).SHA256
                }
                if ($actualHash -ne $file.sha256) {
                    Add-ValidationError "Upstream-skills content differs from pin: $($file.path)"
                }
            }
        }
    }
}
else {
    Add-ValidationError "Missing config/upstream-skills.json"
}

$actualSkills = @(
    Get-ChildItem `
        (Join-Path $repoRoot "skills") `
        -Directory |
    Select-Object -ExpandProperty Name |
    Sort-Object
)

$missingSkills = @(
    $expectedSkills |
    Where-Object {
        $_ -notin $actualSkills
    }
)

$extraSkills = @(
    $actualSkills |
    Where-Object {
        $_ -notin $expectedSkills
    }
)

$missingSkills |
    ForEach-Object {
        Add-ValidationError "Missing canonical skill: $_"
    }

$extraSkills |
    ForEach-Object {
        Add-ValidationError "Unexpected skill directory: $_"
    }

if ($expectedSkills.Count -ne $config.canonicalSkillCount) {
    Add-ValidationError "Expected canonical inventory to contain $($config.canonicalSkillCount) skills."
}

$skillRows = @()
$totalDescriptionCharacters = 0

foreach ($skillName in $expectedSkills) {

    $skillDir = Join-Path `
        $repoRoot `
        "skills/$skillName"

    $skillFile = Join-Path `
        $skillDir `
        "SKILL.md"

    if (-not (Test-Path $skillFile)) {
        continue
    }

    $content = Get-Content `
        $skillFile `
        -Raw

    $nameMatch = [regex]::Match(
        $content,
        '(?m)^name:\s*(.+?)\s*$'
    )

    $descriptionMatch = [regex]::Match(
        $content,
        '(?m)^description:\s*(.+?)\s*$'
    )

    if (-not $nameMatch.Success) {
        Add-ValidationError "Missing frontmatter name: $skillName"
        continue
    }

    if ($nameMatch.Groups[1].Value.Trim() -ne $skillName) {
        Add-ValidationError "Frontmatter name mismatch: $skillName"
    }

    if (-not $descriptionMatch.Success) {
        Add-ValidationError "Missing description: $skillName"
        continue
    }

    $description = $descriptionMatch.Groups[1].Value.Trim().Trim('"')
    $descriptionLength = $description.Length

    $isUpstreamSkill = $skillName -in $upstreamSkillNames
    if (-not $isUpstreamSkill) {
        $totalDescriptionCharacters += $descriptionLength
    }

    $descriptionLimit = if ($isUpstreamSkill) { 800 } else { 360 }
    if ($descriptionLength -gt $descriptionLimit) {
        Add-ValidationError "Description exceeds $descriptionLimit chars: $skillName"
    }

    if ($content -match '(?mi)^disable-model-invocation:\s*true\s*$') {
        Add-ValidationError "disable-model-invocation true is not allowed: $skillName"
    }

    $referenceMatches = @(
        [regex]::Matches(
            $content,
            '(?<![A-Za-z0-9./-])(?:references|languages|infrastructure)/[A-Za-z0-9._/-]+\.md'
        ) |
        ForEach-Object {
            $_.Value
        } |
        Sort-Object -Unique
    )

    foreach ($relativeReference in $referenceMatches) {

        $referencePath = Join-Path `
            $skillDir `
            ($relativeReference.Replace(
                "/",
                [IO.Path]::DirectorySeparatorChar
            ))

        if (-not (Test-Path $referencePath)) {
            Add-ValidationError "Missing referenced file: $skillName/$relativeReference"
        }
    }

    $skillRows += [PSCustomObject]@{
        Skill = $skillName
        DescriptionLength = $descriptionLength
        References = $referenceMatches.Count
    }
}

if ($totalDescriptionCharacters -gt 12000) {
    Add-ValidationError "Total description budget exceeds 12000 characters: $totalDescriptionCharacters"
}

$gitkeeps = @(
    Get-ChildItem `
        (Join-Path $repoRoot "skills") `
        -Filter ".gitkeep" `
        -File `
        -Recurse
)

if ($gitkeeps.Count -gt 0) {
    Add-ValidationError "Canonical skill folders contain .gitkeep files."
}

$requiredFiles = @(
    ".gitattributes",
    ".gitignore",
    "README.md",
    "LICENSE",
    "NOTICE.md",
    "CONTRIBUTING.md",
    "config/skill-set.json",
    "config/upstream-gsap.json",
    "config/upstream-skills.json",
    "config/skill-ownership.json",
    "docs/SKILL-REGISTRY.md",
    "skills/software-change-planning/references/generated-skill-registry.md",
    "third-party/gsap-skills/LICENSE",
    "third-party/gsap-skills/NOTICE.md",
    ".github/workflows/validate.yml",
    ".github/workflows/update-upstream-skills.yml",
    "scripts/check.ps1",
    "scripts/install.ps1",
    "scripts/setup.ps1",
    "scripts/uninstall.ps1",
    "scripts/sync-all.ps1",
    "scripts/sync-upstream-skills.ps1",
    "scripts/lib/upstream-common.ps1",
    "scripts/sync-resource-intelligence.ps1",
    "scripts/sync-skill-registry.ps1",
    "scripts/audit-description-overlap.ps1",
    "tests/routing-cases.csv",
    "skills/frontend-master/references/generated-skill-registry.md",
    "skills/fullstack-master/references/generated-skill-registry.md"
)

foreach ($relativeFile in $requiredFiles) {

    $fullPath = Join-Path `
        $repoRoot `
        $relativeFile

    if (-not (Test-Path $fullPath)) {
        Add-ValidationError "Missing required repository file: $relativeFile"
    }
}

$routingPath = Join-Path `
    $repoRoot `
    "tests/routing-cases.csv"

if (Test-Path $routingPath) {

    $routingCases = @(
        Import-Csv $routingPath
    )

    if ($routingCases.Count -lt 28) {
        Add-ValidationError "Routing suite should contain at least 28 cases."
    }

    $duplicateIds = @(
        $routingCases |
        Group-Object ID |
        Where-Object {
            $_.Count -gt 1
        }
    )

    if ($duplicateIds.Count -gt 0) {
        Add-ValidationError "Routing cases contain duplicate IDs."
    }

    foreach ($case in $routingCases) {

        if ($case.ExpectedPrimarySkill -notin $expectedSkills) {
            Add-ValidationError "Routing case references invalid skill: $($case.ExpectedPrimarySkill)"
        }
    }
}

$resourceCsvPath = Join-Path `
    $repoRoot `
    "resources/catalog.csv"

$resourceJsonPath = Join-Path `
    $repoRoot `
    "resources/catalog.json"

$resourceCount = 0

if (
    (Test-Path $resourceCsvPath) -and
    (Test-Path $resourceJsonPath)
) {

    $resourceCsv = @(
        Import-Csv $resourceCsvPath
    )

    $resourceJson = @(
        Get-Content `
            $resourceJsonPath `
            -Raw |
        ConvertFrom-Json
    )

    $resourceCount = $resourceCsv.Count

    if ($resourceCsv.Count -ne $resourceJson.Count) {
        Add-ValidationError "Resource CSV/JSON counts differ."
    }

    if ($resourceCsv.Count -eq 0) {
        Add-ValidationError "Resource catalog is empty."
    }
}

$resourceReferences = Join-Path `
    $repoRoot `
    "skills/frontend-resource-intelligence/references"

$resourceManifestPath = Join-Path `
    $resourceReferences `
    "MANIFEST.csv"

if (Test-Path $resourceManifestPath) {

    $manifestRows = @(
        Import-Csv $resourceManifestPath
    )

    foreach ($manifestRow in $manifestRows) {

        $filePath = Join-Path `
            $resourceReferences `
            $manifestRow.RelativePath

        if (-not (Test-Path $filePath)) {
            Add-ValidationError "Manifest file missing: $($manifestRow.RelativePath)"
            continue
        }

        $fingerprint = Get-NormalizedTextFingerprint `
            -Path $filePath

        if ([long]$manifestRow.Bytes -ne $fingerprint.Bytes) {
            Add-ValidationError "Manifest byte mismatch: $($manifestRow.RelativePath)"
        }

        if ($manifestRow.SHA256 -ne $fingerprint.SHA256) {
            Add-ValidationError "Manifest hash mismatch: $($manifestRow.RelativePath)"
        }
    }
}

Write-Host ""
Write-Host "=== Skill Validation ==="
Write-Host ""

$skillRows |
    Sort-Object Skill |
    Format-Table -AutoSize

Write-Host ""
Write-Host "Skill count: $($expectedSkills.Count)"
Write-Host "Description characters: $totalDescriptionCharacters"
Write-Host "Resource records: $resourceCount"
Write-Host "Validation errors: $($validationErrors.Count)"
Write-Host ""

if ($validationErrors.Count -gt 0) {

    $validationErrors |
        ForEach-Object {
            Write-Host "ERROR: $_"
        }

    throw "Repository validation failed."
}

Write-Host "PASS: Repository validation passed."
