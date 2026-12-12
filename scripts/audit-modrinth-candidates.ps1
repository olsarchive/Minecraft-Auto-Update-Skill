[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InstancePath,

    [string]$MinecraftVersion,
    [switch]$Offline,

    [ValidateSet('neoforge', 'forge', 'fabric', 'quilt')]
    [string]$Loader,

    [string]$OutputPath,

    [string]$WorldPath
)

$ErrorActionPreference = 'Stop'
if (!$Offline -and (!$Loader -or $MinecraftVersion -notmatch '^[\w.+-]+$')) {
    throw 'Confirm -MinecraftVersion and -Loader before online lookup, or use -Offline.'
}
function Local-Directory([string]$Path) {
    $dir = Get-Item -LiteralPath $Path -Force
    if (!$dir.PSIsContainer -or $dir.PSProvider.Name -ne 'FileSystem') { throw "Expected directory: $Path" }
    for ($p = $dir; $p; $p = $p.Parent) {
        if ($p.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Review linked path: $p" }
    }
    $dir.FullName
}
$InstancePath = Local-Directory $InstancePath
if ($WorldPath) { $WorldPath = Local-Directory $WorldPath }
if ($OutputPath) {
    $out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
    $parent = Local-Directory ([IO.Path]::GetDirectoryName($out))
    if ([IO.Path]::GetFileName($out) -match ':' -or [IO.Path]::GetExtension($out) -ne '.json') { throw 'Use a new JSON file' }
    $out = Join-Path $parent ([IO.Path]::GetFileName($out))
    foreach ($root in @($InstancePath, $WorldPath)) {
        if ($root -and $out.StartsWith($root.TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
            throw 'Report must be outside all inputs'
        }
    }
    if (Test-Path -LiteralPath $out) { throw 'Report already exists' }
}

$headers = @{ 'User-Agent' = 'Codex-Minecraft-Instance-Update-Audit/1.1' }

function Get-InstanceContent {
    param([string]$Root, [string]$Type, [string]$Filter)
    if (-not (Test-Path -LiteralPath $Root)) { return @() }
    $Root = Local-Directory $Root
    Get-ChildItem -LiteralPath $Root -Force | ForEach-Object {
        $manual = $_.PSIsContainer -or $_.Name -notlike $Filter -or ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
        [pscustomobject]@{ File = $_; ContentType = $Type; Manual = $manual }
    }
}

$content = @()
$content += Get-InstanceContent -Root (Join-Path $InstancePath 'mods') -Type 'mod_or_library' -Filter '*.jar'
$content += Get-InstanceContent -Root (Join-Path $InstancePath 'resourcepacks') -Type 'resource_pack' -Filter '*.zip'
$content += Get-InstanceContent -Root (Join-Path $InstancePath 'shaderpacks') -Type 'shader_pack' -Filter '*.zip'
if ($WorldPath) {
    $content += Get-InstanceContent -Root (Join-Path $WorldPath 'datapacks') -Type 'world_datapack' -Filter '*.zip'
}

$results = foreach ($entry in $content | Sort-Object ContentType, @{ Expression = { $_.File.Name } }) {
    $file = $entry.File
    $sha1 = if (!$entry.Manual) { (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA1).Hash.ToLowerInvariant() }
    $base = [ordered]@{
        content_type = $entry.ContentType
        file = $file.Name
        path = $file.FullName
        sha1 = $sha1
        status = 'lookup_error'
        installed_version = $null
        project = $null
        latest_version = $null
        latest_file = $null
        project_id = $null
        version_id = $null
        error = $null
    }

    if ($entry.Manual -or $Offline) {
        $base.status = if ($entry.Manual) { 'manual_verification_required' } else { 'offline_unverified' }
        [pscustomobject]$base
        continue
    }
    try {
        $installed = Invoke-RestMethod -TimeoutSec 20 -Headers $headers -Uri "https://api.modrinth.com/v2/version_file/${sha1}?algorithm=sha1"
        if (!$installed.id -or !$installed.project_id) { throw 'Incomplete version metadata' }
        $base.installed_version = $installed.version_number
        $base.project_id = $installed.project_id
        $base.version_id = $installed.id

        $project = Invoke-RestMethod -TimeoutSec 20 -Headers $headers -Uri "https://api.modrinth.com/v2/project/$($installed.project_id)"
        $base.project = $project.title

        $query = "https://api.modrinth.com/v2/project/$($installed.project_id)/version?game_versions=%5B%22$MinecraftVersion%22%5D"
        if ($entry.ContentType -eq 'mod_or_library') {
            $query += "&loaders=%5B%22$Loader%22%5D"
        }
        # Invoke-RestMethod can return the JSON version array as one nested object.
        # Force one PowerShell object per version before sorting or comparing it.
        $versions = @(Invoke-RestMethod -TimeoutSec 20 -Headers $headers -Uri $query | ForEach-Object { $_ })
        if ($versions.Count -gt 0) {
            # Modrinth version objects use date_published. Sorting on the old
            # nonexistent `published` field could silently select a stale file.
            $latest = $versions | Sort-Object { [DateTimeOffset]$_.date_published } -Descending | Select-Object -First 1
            if (!$latest.id -or !$latest.files -or !$latest.date_published) { throw 'Incomplete release metadata' }
            $base.latest_channel = $latest.version_type
            $base.latest_version = $latest.version_number
            $primary = $latest.files | Where-Object primary | Select-Object -First 1
            if (-not $primary) { $primary = $latest.files | Select-Object -First 1 }
            $base.latest_file = $primary.filename
            if ($latest.id -eq $installed.id) { $base.status = 'no_actual_update' }
            elseif (!$installed.date_published -or [DateTimeOffset]$latest.date_published -le [DateTimeOffset]$installed.date_published) { $base.status = 'manual_verification_required' }
            else { $base.status = 'candidate' }
        } else {
            $base.status = 'no_matching_loader_or_game_version'
        }
    } catch {
        if (!$base.version_id -and $_.Exception.Response.StatusCode -eq 404) { $base.status = 'not_identified_by_modrinth' }
        $base.error = $_.Exception.Message
    }

    [pscustomobject]$base
}

$scriptAndDirectoryInventory = @('kubejs', 'scripts', 'defaultconfigs', 'global_packs', 'datapacks', 'config') | ForEach-Object {
    $path = Join-Path $InstancePath $_
    if (Test-Path -LiteralPath $path) {
        [pscustomobject]@{ content_type = 'custom_content'; file = $_; path = $path; status = 'manual_verification_required' }
    }
}
$allResults = @($results) + @($scriptAndDirectoryInventory | Where-Object { $_ })
$json = ConvertTo-Json -InputObject $allResults -Depth 5
if (!$OutputPath) { $json; return }
$stream = [IO.File]::Open($out, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
try {
    $bytes = [Text.Encoding]::UTF8.GetBytes($json)
    $stream.Write($bytes, 0, $bytes.Length)
} finally { $stream.Dispose() }
Write-Host "Wrote audit report: $out"
