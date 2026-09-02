[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$InstancePath,

    [string]$MinecraftVersion = '1.21.1',

    [ValidateSet('neoforge', 'forge', 'fabric', 'quilt')]
    [string]$Loader = 'neoforge',

    [string]$OutputPath,

    [string]$WorldPath
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $InstancePath)) { throw "Instance directory not found: $InstancePath" }

if (-not $OutputPath) {
    $OutputPath = Join-Path $InstancePath ("codex_instance_update_audit_{0}.json" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))
}

$headers = @{ 'User-Agent' = 'Codex-Minecraft-Instance-Update-Audit/1.1' }

function Get-InstanceContent {
    param([string]$Root, [string]$Type, [string]$Filter)
    if (-not (Test-Path -LiteralPath $Root)) { return @() }
    Get-ChildItem -LiteralPath $Root -Filter $Filter -File | ForEach-Object {
        [pscustomobject]@{ File = $_; ContentType = $Type }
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
    $sha1 = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA1).Hash.ToLowerInvariant()
    $base = [ordered]@{
        content_type = $entry.ContentType
        file = $file.Name
        path = $file.FullName
        sha1 = $sha1
        status = 'not_identified_by_modrinth'
        installed_version = $null
        project = $null
        latest_version = $null
        latest_file = $null
        project_id = $null
        version_id = $null
        error = $null
    }

    try {
        $installed = Invoke-RestMethod -Headers $headers -Uri "https://api.modrinth.com/v2/version_file/${sha1}?algorithm=sha1"
        $base.status = 'identified'
        $base.installed_version = $installed.version_number
        $base.project_id = $installed.project_id
        $base.version_id = $installed.id

        $project = Invoke-RestMethod -Headers $headers -Uri "https://api.modrinth.com/v2/project/$($installed.project_id)"
        $base.project = $project.title

        $query = "https://api.modrinth.com/v2/project/$($installed.project_id)/version?game_versions=%5B%22$MinecraftVersion%22%5D"
        if ($entry.ContentType -eq 'mod_or_library') {
            $query += "&loaders=%5B%22$Loader%22%5D"
        }
        # Invoke-RestMethod can return the JSON version array as one nested object.
        # Force one PowerShell object per version before sorting or comparing it.
        $versions = @(Invoke-RestMethod -Headers $headers -Uri $query | ForEach-Object { $_ })
        if ($versions.Count -gt 0) {
            # Modrinth version objects use date_published. Sorting on the old
            # nonexistent `published` field could silently select a stale file.
            $latest = $versions | Sort-Object date_published -Descending | Select-Object -First 1
            $base.latest_version = $latest.version_number
            $primary = $latest.files | Where-Object primary | Select-Object -First 1
            if (-not $primary) { $primary = $latest.files | Select-Object -First 1 }
            $base.latest_file = $primary.filename
            if ($latest.id -eq $installed.id) { $base.status = 'no_actual_update' } else { $base.status = 'candidate' }
        } else {
            $base.status = 'no_matching_loader_or_game_version'
        }
    } catch {
        $base.error = $_.Exception.Message
    }

    [pscustomobject]$base
}

$scriptAndDirectoryInventory = @('kubejs', 'scripts', 'defaultconfigs') | ForEach-Object {
    $path = Join-Path $InstancePath $_
    if (Test-Path -LiteralPath $path) {
        [pscustomobject]@{ content_type = 'custom_content'; file = $_; path = $path; sha1 = $null; status = 'manual_verification_required'; installed_version = $null; project = $null; latest_version = $null; latest_file = $null; project_id = $null; version_id = $null; error = 'Custom scripts/config content must be reviewed with dependent updates.' }
    }
}
if ($WorldPath -and (Test-Path -LiteralPath (Join-Path $WorldPath 'datapacks'))) {
    $scriptAndDirectoryInventory += [pscustomobject]@{ content_type = 'world_datapack_directory'; file = 'datapacks'; path = (Join-Path $WorldPath 'datapacks'); sha1 = $null; status = 'manual_verification_required'; installed_version = $null; project = $null; latest_version = $null; latest_file = $null; project_id = $null; version_id = $null; error = 'Directory datapacks require source and pack.mcmeta review.' }
}

$allResults = @($results) + @($scriptAndDirectoryInventory)
$allResults | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $OutputPath -Encoding UTF8
$allResults | Group-Object content_type, status | Sort-Object Name | Select-Object Name, Count | Format-Table -AutoSize
Write-Host "Wrote audit report: $OutputPath"
