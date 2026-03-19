[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$LogPath,
    [string]$ExportJson
)

Write-Host "LogPath: $LogPath"
Write-Host "ExportJson: $ExportJson"
