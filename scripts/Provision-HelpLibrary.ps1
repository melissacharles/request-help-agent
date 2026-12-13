<#
.SYNOPSIS
    Creates the "Request Help" document library and uploads the help articles the agent uses as knowledge.

.DESCRIPTION
    Safe to rerun. Creates the library only if it doesn't exist, and overwrites each article
    with the current copy from knowledge/. Supports -WhatIf.

.EXAMPLE
    ./Provision-HelpLibrary.ps1 -SiteUrl https://contoso.sharepoint.com/sites/requests-dev -ClientId 00000000-0000-0000-0000-000000000000
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)] [string] $SiteUrl,
    [Parameter(Mandatory)] [string] $ClientId,
    [string] $LibraryTitle = 'Request Help',
    [string] $LibraryUrl = 'RequestHelp'
)

$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot -Parent
$files = Get-ChildItem (Join-Path $root 'knowledge') -Filter '*.docx'
if (-not $files) { throw 'No .docx files in knowledge/. Run scripts/build_knowledge_docs.py first.' }

Connect-PnPOnline -Url $SiteUrl -ClientId $ClientId -Interactive

$library = Get-PnPList -Identity $LibraryTitle -ErrorAction SilentlyContinue
if (-not $library) {
    if ($PSCmdlet.ShouldProcess($LibraryTitle, 'Create document library')) {
        New-PnPList -Title $LibraryTitle -Url $LibraryUrl -Template DocumentLibrary -EnableVersioning | Out-Null
        Write-Host "Created library $LibraryTitle"
    }
}
else {
    Write-Host "Library $LibraryTitle already exists"
}

foreach ($file in $files) {
    if ($PSCmdlet.ShouldProcess($file.Name, "Upload to $LibraryTitle")) {
        Add-PnPFile -Path $file.FullName -Folder $LibraryUrl | Out-Null
        Write-Host "Uploaded $($file.Name)"
    }
}

$list = Get-PnPList -Identity $LibraryTitle -ErrorAction SilentlyContinue
if ($list) {
    Write-Host "Library ID: $($list.Id)"
    Write-Host "Library URL: $($SiteUrl.TrimEnd('/'))/$LibraryUrl"
}
