function Get-SkillUpdateReport(
    [string]$PreviousRevision,
    [string]$Revision,
    [string[]]$PreviousSkills,
    [string[]]$CurrentSkills,
    [DateTimeOffset]$InstalledAt
) {
    $changes = @()
    $added = @($CurrentSkills | Where-Object { $_ -notin $PreviousSkills } | Sort-Object)
    $removed = @($PreviousSkills | Where-Object { $_ -notin $CurrentSkills } | Sort-Object)
    $existing = @($CurrentSkills | Where-Object { $_ -in $PreviousSkills } | Sort-Object)

    $hasPreviousCommit = $false
    if ($PreviousRevision -match '^[0-9a-f]{40}$') {
        & $git -C $mirror cat-file -e "$PreviousRevision^{commit}" 2>$null
        $hasPreviousCommit = $LASTEXITCODE -eq 0
    }
    if ($hasPreviousCommit) {
        $paths = Invoke-Git -C $mirror diff --name-only --no-renames $PreviousRevision $Revision '--' skills
        $changedNames = @($paths | ForEach-Object { ($_ -split '/')[1] } | Sort-Object -Unique)
        $changes += @($existing | Where-Object { $_ -in $changedNames } | ForEach-Object { "  Updated  $_" })
    } else {
        $changes += @($existing | ForEach-Object { "  Refreshed  $_" })
    }
    $changes += @($added | ForEach-Object { "  Added    $_" })
    $changes += @($removed | ForEach-Object { "  Removed  $_" })
    if ($changes.Count -eq 0) { return }

    'HalalFrFr skills updated'
    ''
    "Installed  $($InstalledAt.ToString('yyyy-MM-dd HH:mm zzz'))"
    "Revision   $($Revision.Substring(0, 7))"
    ''
    $changes
}
