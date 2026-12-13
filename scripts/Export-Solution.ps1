<#
.SYNOPSIS
    Exports the RequestHelpAgent solution from Dev and unpacks it for source control.

.DESCRIPTION
    Exports the unmanaged and managed packages, unpacks the unmanaged one into solution/src,
    and leaves both zips in out/. Then checks that no environment variable values were exported,
    so Dev addresses never end up in the package.
    Commit solution/src after running this.

.EXAMPLE
    ./Export-Solution.ps1 -EnvironmentUrl https://contoso-dev.crm.dynamics.com
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $EnvironmentUrl,
    [string] $SolutionName = 'RequestHelpAgent',
    # Optional, for example 1.1.0.0. Leave off to keep the current version.
    [string] $Version
)

$ErrorActionPreference = 'Stop'

$root   = Split-Path $PSScriptRoot -Parent
$outDir = Join-Path $root 'out'
$srcDir = Join-Path $root 'solution/src'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

pac auth create --environment $EnvironmentUrl
if ($LASTEXITCODE -ne 0) { throw 'pac auth failed' }

if ($Version) {
    pac solution online-version --solution-name $SolutionName --solution-version $Version
    if ($LASTEXITCODE -ne 0) { throw 'Version update failed' }
}

$unmanaged = Join-Path $outDir "$SolutionName.zip"
$managed   = Join-Path $outDir "${SolutionName}_managed.zip"

pac solution export --name $SolutionName --path $unmanaged --overwrite
if ($LASTEXITCODE -ne 0) { throw 'Unmanaged export failed' }

pac solution export --name $SolutionName --path $managed --managed --overwrite
if ($LASTEXITCODE -ne 0) { throw 'Managed export failed' }

if (Test-Path $srcDir) { Remove-Item $srcDir -Recurse -Force }
pac solution unpack --zipfile $unmanaged --folder $srcDir --packagetype Unmanaged
if ($LASTEXITCODE -ne 0) { throw 'Unpack failed' }

# Variable values stay in each environment. If any came through, they were added to the solution by mistake.
$values = Get-ChildItem $srcDir -Recurse -Filter 'environmentvariablevalues.json' -ErrorAction SilentlyContinue
if ($values) {
    Write-Warning "Environment variable values were exported. Remove them from the solution before committing:"
    $values | ForEach-Object { Write-Warning "  $($_.FullName)" }
}

Write-Host "Exported to $outDir and unpacked to $srcDir"
