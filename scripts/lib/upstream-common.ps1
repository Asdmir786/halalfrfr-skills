$ErrorActionPreference = "Stop"

function Get-NormalizedTextFingerprint {
    param([string]$Path)

    $text = [IO.File]::ReadAllText($Path)
    $normalized = $text.Replace("`r`n", "`n").Replace("`r", "`n")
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
        Bytes  = $bytes.Length
        SHA256 = [Convert]::ToHexString($hashBytes)
    }
}

function Write-Utf8LfFile {
    param(
        [string]$Path,
        [string]$Content
    )

    $normalized = $Content.Replace("`r`n", "`n").Replace("`r", "`n")
    if (-not $normalized.EndsWith("`n")) {
        $normalized += "`n"
    }
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [IO.File]::WriteAllText($Path, $normalized, [Text.UTF8Encoding]::new($false))
}

function Get-UpstreamLockPath {
    param([string]$RepoRoot)
    Join-Path $RepoRoot "config/upstream-skills.json"
}

function Read-UpstreamLock {
    param([string]$RepoRoot)

    $path = Get-UpstreamLockPath -RepoRoot $RepoRoot
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Missing config/upstream-skills.json"
    }
    return Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
}

function Save-UpstreamLock {
    param(
        [string]$RepoRoot,
        [object]$Lock
    )

    $path = Get-UpstreamLockPath -RepoRoot $RepoRoot
    $json = $Lock | ConvertTo-Json -Depth 20
    Write-Utf8LfFile -Path $path -Content $json
}

function Test-PathExcluded {
    param(
        [string]$RelativePath,
        [string[]]$ExcludePatterns
    )

    foreach ($pattern in $ExcludePatterns) {
        if ([string]::IsNullOrWhiteSpace($pattern)) { continue }
        if ($RelativePath -like $pattern) { return $true }
        # Also match path segments for **/bin/** style
        if ($pattern.Contains("**")) {
            $regex = '^' + [regex]::Escape($pattern).Replace('\*\*', '.*').Replace('\*', '[^/\\]*') + '$'
            if ($RelativePath -replace '\\', '/' -match $regex) { return $true }
        }
    }
    return $false
}

function Get-GitHubTarball {
    param(
        [string]$Repository,
        [string]$Ref,
        [string]$DestinationDirectory
    )

    if (Test-Path -LiteralPath $DestinationDirectory) {
        Remove-Item -LiteralPath $DestinationDirectory -Recurse -Force
    }
    New-Item -ItemType Directory -Path $DestinationDirectory -Force | Out-Null

    $archive = Join-Path $DestinationDirectory "source.tar.gz"
    $token = (& gh auth token).Trim()
    if (-not $token) {
        throw "gh auth token is required to download $Repository@$Ref"
    }
    $url = "https://api.github.com/repos/$Repository/tarball/$Ref"
    Invoke-WebRequest -Uri $url -OutFile $archive -UserAgent "halalfrfr-skills-sync" -Headers @{
        Authorization = "Bearer $token"
        Accept = "application/vnd.github+json"
    }
    if (-not (Test-Path -LiteralPath $archive) -or (Get-Item -LiteralPath $archive).Length -lt 100) {
        throw "Failed to download tarball for $Repository@$Ref"
    }

    tar -xzf $archive -C $DestinationDirectory
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to extract tarball for $Repository@$Ref"
    }

    $extracted = Get-ChildItem -LiteralPath $DestinationDirectory -Directory | Select-Object -First 1
    if (-not $extracted) {
        throw "Tarball for $Repository@$Ref did not contain a root directory"
    }
    return $extracted.FullName
}

function Copy-UpstreamTree {
    param(
        [string]$SourceRoot,
        [string]$SourceSubPath,
        [string]$DestinationRoot,
        [string[]]$ExcludePatterns,
        [switch]$IncludeHidden
    )

    $sourcePath = if ([string]::IsNullOrWhiteSpace($SourceSubPath)) {
        $SourceRoot
    }
    else {
        Join-Path $SourceRoot ($SourceSubPath -replace '/', [IO.Path]::DirectorySeparatorChar)
    }

    if (-not (Test-Path -LiteralPath $sourcePath)) {
        throw "Missing upstream path: $sourcePath"
    }

    $sourceItems = @(Get-ChildItem -LiteralPath $sourcePath -Recurse -Force:$IncludeHidden)
    if ($IncludeHidden -and ($sourceItems | Where-Object { $_.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint) })) {
        throw "Linked files in upstream package: $sourcePath"
    }

    if (Test-Path -LiteralPath $DestinationRoot) {
        Remove-Item -LiteralPath $DestinationRoot -Recurse -Force
    }
    New-Item -ItemType Directory -Path $DestinationRoot -Force | Out-Null

    $copied = @()
    $sourceItems | Where-Object { -not $_.PSIsContainer } | ForEach-Object {
        $rel = $_.FullName.Substring($sourcePath.Length).TrimStart('\', '/')
        $relUnix = $rel -replace '\\', '/'
        if (Test-PathExcluded -RelativePath $relUnix -ExcludePatterns $ExcludePatterns) {
            return
        }
        $dest = Join-Path $DestinationRoot $rel
        $destDir = Split-Path -Parent $dest
        if (-not (Test-Path -LiteralPath $destDir)) {
            New-Item -ItemType Directory -Path $destDir -Force | Out-Null
        }
        Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
        $copied += $relUnix
    }

    return $copied
}

function Get-FileFingerprints {
    param(
        [string]$SkillRoot,
        [string]$PathPrefix,
        [switch]$PreserveBytes
    )

    $files = @()
    Get-ChildItem -LiteralPath $SkillRoot -Recurse -File -Force:$PreserveBytes | ForEach-Object {
        $rel = "$PathPrefix/" + ($_.FullName.Substring($SkillRoot.Length).TrimStart('\', '/') -replace '\\', '/')
        $hash = if ($PreserveBytes) {
            (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash
        }
        else {
            (Get-NormalizedTextFingerprint -Path $_.FullName).SHA256
        }
        $files += [PSCustomObject]@{
            path   = $rel
            sha256 = $hash
        }
    }
    return @($files | Sort-Object path)
}

function Get-LatestGitHubSha {
    param(
        [string]$Repository,
        [string]$Ref = "HEAD",
        [string]$TrackPath
    )

    if ($TrackPath) {
        $sha = & gh api -X GET "repos/$Repository/commits" -f "sha=$Ref" -f "path=$TrackPath" -F "per_page=1" --jq '.[0].sha // empty'
        if ($LASTEXITCODE -ne 0 -or $sha -cnotmatch '^[0-9a-f]{40}$') {
            throw "Unable to resolve $Repository/$TrackPath at $Ref"
        }
        return $sha
    }

    if ($Ref -eq "HEAD" -or $Ref -eq "main" -or $Ref -eq "master") {
        return (& gh api "repos/$Repository/commits/HEAD" --jq .sha).Trim()
    }

    $refJson = & gh api "repos/$Repository/git/ref/tags/$Ref" 2>$null
    if ($LASTEXITCODE -eq 0 -and $refJson) {
        $obj = $refJson | ConvertFrom-Json
        if ($obj.object.type -eq "tag") {
            $tag = & gh api "repos/$Repository/git/tags/$($obj.object.sha)" --jq .object.sha
            return $tag.Trim()
        }
        return $obj.object.sha.Trim()
    }

    return (& gh api "repos/$Repository/commits/$Ref" --jq .sha).Trim()
}

function Get-LatestReleaseTag {
    param(
        [string]$Repository,
        [string]$Prefix
    )

    $tags = & gh api "repos/$Repository/releases" --jq "[.[] | select(.tag_name|startswith(`"$Prefix`")) | .tag_name]" | ConvertFrom-Json
    if (-not $tags -or $tags.Count -eq 0) {
        throw "No releases with prefix $Prefix on $Repository"
    }

    # Prefer highest semver-ish skill-vX.Y.Z ordering via Version parse of stripped prefix
    $best = $null
    $bestVersion = $null
    foreach ($tag in @($tags)) {
        $raw = $tag.Substring($Prefix.Length)
        try {
            $ver = [version]$raw
        }
        catch {
            continue
        }
        if ($null -eq $bestVersion -or $ver -gt $bestVersion) {
            $bestVersion = $ver
            $best = $tag
        }
    }
    if (-not $best) {
        return @($tags)[0]
    }
    return $best
}

function Resolve-SourceTargetRef {
    param([object]$Source)

    if ($Source.releaseTagPrefix) {
        return Get-LatestReleaseTag -Repository $Source.repository -Prefix $Source.releaseTagPrefix
    }
    if ($Source.track) {
        return $Source.track
    }
    return "HEAD"
}
