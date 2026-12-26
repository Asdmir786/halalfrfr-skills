param(
    [string]$InstalledRoot,
    [string]$InstalledReportPath
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$config = Get-Content (Join-Path $repoRoot "config/skill-set.json") -Raw | ConvertFrom-Json
$ownership = Get-Content (Join-Path $repoRoot "config/skill-ownership.json") -Raw | ConvertFrom-Json

function Write-Utf8Lf([string]$Path, [string[]]$Lines) {
    [IO.File]::WriteAllText($Path, ($Lines -join [char]10).TrimEnd() + [char]10, [Text.UTF8Encoding]::new($false))
}

$marks = [string][char]96
$ownersBySkill = @{}
foreach ($entry in $ownership.owners.PSObject.Properties) {
    $ownersBySkill[$entry.Value] = $entry.Name
}

$records = foreach ($entry in $config.skills) {
    $content = Get-Content -LiteralPath (Join-Path $repoRoot "skills/$($entry.name)/SKILL.md") -Raw
    $description = [regex]::Match($content, '(?m)^description:\s*(.+?)\s*$')
    if (!$description.Success) { throw "Missing description for $($entry.name)" }
    $origin = switch ($entry.category) {
        "official-gsap" { "Pinned upstream GSAP" }
        "official-anthropic" { "Pinned upstream Anthropic" }
        "official-impeccable" { "Pinned upstream Impeccable" }
        "official-prisma" { "Pinned upstream Prisma" }
        "official-vercel" { "Pinned upstream Vercel" }
        "official-shadcn" { "Pinned upstream shadcn" }
        "companion" { "Seeded companion" }
        default { "Package-owned" }
    }
    $name = $entry.name
    [pscustomobject]@{
        Name = $name
        Layer = $entry.layer
        Category = $entry.category
        Origin = $origin
        Owner = $ownersBySkill[$name]
        Description = $description.Groups[1].Value.Trim().Replace("|", "\|")
    }
}

function Get-Registry([string]$Title, [object[]]$Items) {
    "# $Title"
    ""
    "Generated from config/skill-set.json, config/skill-ownership.json, and the skill frontmatter. Scope is the HalalFrFr source package."
    ""
    "| Skill | Layer | Category | Provenance | Ownership | Description |"
    "| --- | --- | --- | --- | --- | --- |"
    foreach ($item in $Items) {
        "| $marks$($item.Name)$marks | $($item.Layer) | $($item.Category) | $($item.Origin) | $($item.Owner) | $($item.Description) |"
    }
}

Write-Utf8Lf (Join-Path $repoRoot "skills/software-change-planning/references/generated-skill-registry.md") (Get-Registry "Skill Registry" $records)
Write-Utf8Lf (Join-Path $repoRoot "docs/SKILL-REGISTRY.md") @(
    "# Skill Registry",
    "",
    "See the [generated package registry](../skills/software-change-planning/references/generated-skill-registry.md)."
)
Write-Utf8Lf (Join-Path $repoRoot "skills/frontend-master/references/generated-skill-registry.md") (
    Get-Registry "Frontend Skill Registry View" @($records | Where-Object Layer -eq "frontend")
)
Write-Utf8Lf (Join-Path $repoRoot "skills/fullstack-master/references/generated-skill-registry.md") @(
    "# Skill Registry",
    "",
    "This compatibility path points to the [authoritative generated package registry](../../software-change-planning/references/generated-skill-registry.md)."
)

if ($InstalledRoot -or $InstalledReportPath) {
    if (!$InstalledRoot -or !$InstalledReportPath) { throw "Provide both InstalledRoot and InstalledReportPath." }
    $manifest = Get-Content -LiteralPath (Join-Path $InstalledRoot ".halalfrfr-skills.json") -Raw | ConvertFrom-Json
    $installed = @(Get-ChildItem -LiteralPath $InstalledRoot -Directory | Where-Object {
        Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md") -PathType Leaf
    } | Select-Object -ExpandProperty Name | Sort-Object)
    $candidate = @($records.Name)
    $lines = @("# Installed and candidate skill scopes", "",
        "Observed local installation has $($installed.Count) entries. Source package has $($candidate.Count).",
        "", "| Skill | Installed scope | Source package scope |", "| --- | --- | --- |")
    $lines += foreach ($name in @($installed + $candidate | Sort-Object -Unique)) {
        $installedScope = if ($name -in $manifest.skills) { "Manifest-managed" } elseif ($name -in $installed) { "Outside package" } else { "Absent" }
        $candidateScope = if ($name -in $candidate) { "Package" } else { "Outside package" }
        "| $marks$name$marks | $installedScope | $candidateScope |"
    }
    Write-Utf8Lf $InstalledReportPath $lines
}

Write-Host "Generated $($records.Count) package records and compatibility views."
