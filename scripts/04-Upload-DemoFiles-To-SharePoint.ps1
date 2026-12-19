<#
Uploads synthetic demo files to the AI Playground SharePoint document library.
Run 01-Create-DemoFiles.ps1 first.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$SiteUrl,

    [string]$SourcePath = "../sample-data/generated"
)

$ErrorActionPreference = "Stop"
Import-Module PnP.PowerShell -ErrorAction Stop

$sourceRoot = Resolve-Path -Path (Join-Path $PSScriptRoot $SourcePath)
Connect-PnPOnline -Url $SiteUrl -Interactive

$files = Get-ChildItem -Path $sourceRoot -File -Recurse
foreach ($file in $files) {
    $relativeDir = $file.DirectoryName.Substring($sourceRoot.Path.Length).TrimStart([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    $targetFolder = "Shared Documents"
    if ($relativeDir) {
        $targetFolder = "Shared Documents/$($relativeDir -replace '\\','/')"
    }

    Write-Host "Uploading $($file.FullName) -> $targetFolder"
    Add-PnPFile -Path $file.FullName -Folder $targetFolder | Out-Null
}

Write-Host "Upload complete."
