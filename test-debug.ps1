[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$LogPath,
    [string]$ExportJson
)

Write-Host "Script started"
Write-Host ("LogPath: {0}" -f $LogPath)
Write-Host ("ExportJson: {0}" -f $ExportJson)
Write-Host "Done"
