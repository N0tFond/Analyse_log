[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$LogPath,
    [string]$ExportJson
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $LogPath)) {
    throw "Log file not found: $LogPath"
}

$lines = Get-Content -LiteralPath $LogPath
$findings = New-Object System.Collections.Generic.List[object]

$logContent = $lines -join '
'
$logType = 'Unknown'
$systemInfo = @{}

# Déterminer le type de log
if ($logContent -match 'Minecraft Crash Report|Mod loading failures|NeoForge|ModLauncher') { 
    $logType = 'Minecraft' 
}
elseif ($logContent -match 'jda|discord|Discord|JDA|ErrorResponseException') { 
    $logType = 'Discord' 
}
elseif ($logContent -match 'Exception|at java\.|java\.lang') { 
    $logType = 'Java' 
}

Write-Host "
=== Log Analyzer ===" -ForegroundColor Cyan
Write-Host "Type: $logType | Lines: $($lines.Count)"

# ============ ANALYSE MINECRAFT ============
if ($logType -eq 'Minecraft') {
    # Extraire les infos système
    if ($logContent -match 'Minecraft Version: ([^\n]+)') { 
        $systemInfo.MinecraftVersion = $matches[1].Trim() 
    }
    if ($logContent -match 'Java Version: ([^\n]+)') { 
        $systemInfo.JavaVersion = $matches[1].Trim() 
    }
    if ($logContent -match 'Operating System: ([^\n]+)') { 
        $systemInfo.OS = $matches[1].Trim() 
    }
    if ($logContent -match 'Memory: ([^\n]+)') { 
        $systemInfo.Memory = $matches[1].Trim() 
    }
    
    # Patterns pour Minecraft/NeoForge
    $i = 0
    foreach ($line in $lines) {
        $i++
        
        # Erreurs de dépendances de mods
        if ($line -match 'requires .+ or above|not installed') {
            $findings.Add(@{
                Severity='CRITICAL'
                Category='Mod Dependency'
                Line=$i
                Message=$line.Trim()
                Recommendation='Installez le mod manquant ou mettez à jour les dépendances'
            }) | Out-Null
        }
        # Échecs de chargement de mods
        elseif ($line -match 'Mod loading failures|Mod loading has failed|Failure message') {
            $findings.Add(@{
                Severity='CRITICAL'
                Category='Mod Loading Error'
                Line=$i
                Message=$line.Trim()
                Recommendation='Vérifiez la compatibilité des mods avec cette version'
            }) | Out-Null
        }
        # Exceptions Java
        elseif ($line -match 'Exception|Error:|at [a-z]') {
            $findings.Add(@{
                Severity='HIGH'
                Category='Java Exception'
                Line=$i
                Message=$line.Trim()
                Recommendation='Consultez la stack trace complète'
            }) | Out-Null
        }
    }
}

# ============ ANALYSE DISCORD ============
elseif ($logType -eq 'Discord') {
    [regex]$errorPattern = 'ErrorResponseException|ERROR|Exception|denied|Forbidden|Unauthorized'
    $i = 0
    foreach ($line in $lines) {
        $i++
        if ($line -match $errorPattern.Pattern) {
            $findings.Add(@{
                Severity='HIGH'
                Category='Discord'
                Line=$i
                Message=$line.Trim()
            }) | Out-Null
        }
    }
}

# ============ RÉSULTATS ============
Write-Host "
Findings: $($findings.Count) issues detected" -ForegroundColor Yellow

if ($findings.Count -gt 0) {
    $findings | Select-Object @{n='Sev';e='Severity'}, Category, Line, Message | 
        Format-Table -AutoSize | Out-Host
}

if ($systemInfo.Count -gt 0) {
    Write-Host "
System Info:" -ForegroundColor Cyan
    $systemInfo.GetEnumerator() | ForEach-Object { Write-Host "  $($_.Key): $($_.Value)" }
}

# ============ EXPORT JSON ============
if ($ExportJson) {
    $payload = @{
        LogPath     = $LogPath
        TotalLines  = $lines.Count
        Type        = $logType
        SystemInfo  = $systemInfo
        Findings    = $findings
        GeneratedAt = (Get-Date).ToString('s')
    }
    $payload | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $ExportJson -Encoding UTF8
    Write-Host "
JSON exported to: $ExportJson" -ForegroundColor Green
}
