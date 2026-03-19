#Requires -Version 7.0
<#
.SYNOPSIS
    Génère automatiquement un rapport .md détaillé à partir d'un fichier de crash Minecraft/NeoForge

.DESCRIPTION
    Ce script analyse un fichier de crash Minecraft et génère un rapport .md professionnel
    avec diagnostic, suspects, recommandations et plan d'action.

.PARAMETER CrashLogPath
    Chemin du fichier de crash log à analyser

.PARAMETER OutputPath
    Chemin du fichier .md à générer (optionnel, par défaut dans le même dossier)

.EXAMPLE
    .\Generate-CrashReport.ps1 -CrashLogPath ".\LogAnalyse\crash-2026-03-17_23.03.04-server.txt"
    .\Generate-CrashReport.ps1 -CrashLogPath "crash.txt" -OutputPath ".\rapports\analysis.md"

.NOTES
    Author: Log Analyzer
    Version: 1.0
    Date: 2026-03-18
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path $_ -PathType Leaf })]
    [string]$CrashLogPath,
    
    [Parameter(Mandatory = $false)]
    [string]$OutputPath
)

$ErrorActionPreference = 'Stop'

# ============ INITIALISATION ============
Write-Host "🔍 Analyse du fichier de crash..." -ForegroundColor Cyan

# Lire le fichier de crash
$logContent = Get-Content -LiteralPath $CrashLogPath -Raw
$logLines = Get-Content -LiteralPath $CrashLogPath

# ============ EXTRACTION DES DONNÉES (PRÉ-DÉTERMINATION) ============
$crashTime = $null
$crashType = "Unknown"
$crashTypeShort = "Unknown"
$errorsDetected = @()
$modsSuspect = @()
$primarySuspect = "Unknown"
$systemInfo = @{
    JavaVersion      = "Unknown"
    MinecraftVersion = "Unknown"
    OS               = "Unknown"
    Memory           = "Unknown"
}

# Extraire la date/heure du crash
if ($logContent -match 'Time: ([^\n]+)') {
    $crashTime = $matches[1].Trim()
}

# Détecter le type de crash
if ($logContent -match 'ServerHangWatchdog') {
    $crashType = "ServerHangWatchdog (Gel du serveur)"
    $crashTypeShort = "ServerHang"
}
elseif ($logContent -match 'NullPointerException') {
    $crashType = "NullPointerException"
    $crashTypeShort = "NPE"
}
elseif ($logContent -match 'OutOfMemoryError') {
    $crashType = "OutOfMemoryError"
    $crashTypeShort = "OOM"
}
elseif ($logContent -match 'ConcurrentModificationException') {
    $crashType = "ConcurrentModificationException"
    $crashTypeShort = "ConcurrentMod"
}
elseif ($logContent -match 'Mod loading failures|Mod loading has failed') {
    $crashType = "Mod Loading Error"
    $crashTypeShort = "ModLoadError"
}

# ============ ANALYSE DYNAMIQUE DES MODS SUSPECTS ============
# Extraire les noms de mods depuis les patterns TRANSFORMER/
$modsInLog = @{}
$transformerMatches = [regex]::Matches($logContent, 'TRANSFORMER/([a-zA-Z0-9_\-\.]+)@?([0-9\.\-+a-zA-Z]*)')

foreach ($match in $transformerMatches) {
    $modName = $match.Groups[1].Value
    $modVersion = $match.Groups[2].Value
    
    if (-not $modsInLog.ContainsKey($modName)) {
        $modsInLog[$modName] = @{
            name     = $modName
            version  = $modVersion
            count    = 0
            severity = "🟢 FAIBLE"
            reason   = ""
        }
    }
    $modsInLog[$modName].count++
}

# Scorer les mods suspects selon leur implication dans les erreurs
$modsWithErrors = @{}

# Pattern pour extraire les mods des stack traces
$stackTraceMatches = [regex]::Matches($logContent, 'TRANSFORMER/([a-zA-Z0-9_\-\.]+).*?(Exception|Error|at .*\.java)')

foreach ($match in $stackTraceMatches) {
    $modName = $match.Groups[1].Value
    $errorType = $match.Groups[2].Value
    
    if (-not $modsWithErrors.ContainsKey($modName)) {
        $modsWithErrors[$modName] = 0
    }
    $modsWithErrors[$modName]++
}

# Construire la liste des mods suspects avec scoring
$suspectedModsList = @()

foreach ($modName in $modsWithErrors.Keys) {
    $errorCount = $modsWithErrors[$modName]
    $totalOccurrences = if ($modsInLog.ContainsKey($modName)) { $modsInLog[$modName].count } else { 1 }
    
    # Calculer le score (ratio erreurs / occurrences)
    $score = [math]::Min(100, ($errorCount / $totalOccurrences) * 100)
    
    # Déterminer la sévérité
    $severity = "🔴 SUSPECT PRIMAIRE"
    $probability = "$([math]::Round($score))%"
    $reason = "Détecté dans stack trace d'exception ($errorCount erreur(s))"
    
    if ($score -lt 50) {
        $severity = "🟡 SUSPECT SECONDAIRE"
    }
    
    $suspectedModsList += @{
        Name   = $modName
        Score  = $score
        Errors = $errorCount
        Info   = @{
            severity    = $severity
            probability = $probability
            reason      = $reason
            shortName   = $modName
        }
    }
}

# Trier par score décroissant
$suspectedModsList = $suspectedModsList | Sort-Object -Property Score -Descending

# Convertir pour utilisation ultérieure
foreach ($suspect in $suspectedModsList) {
    $modsSuspect += @{
        Name = $suspect.Name
        Info = $suspect.Info
    }
    
    # Définir le premier suspect comme suspect primaire
    if ($primarySuspect -eq "Unknown") {
        $primarySuspect = $suspect.Name
    }
}

# Si aucun suspect détecté, chercher dans les mods généraux
if ($modsSuspect.Count -eq 0) {
    foreach ($modName in $modsInLog.Keys) {
        # Prendre les 3 premiers mods les plus fréquents
        if ($modsSuspect.Count -lt 3) {
            $modsSuspect += @{
                Name = $modName
                Info = @{
                    severity    = "🟡 SUSPECT (À ÉTUDIER)"
                    probability = "Variable"
                    reason      = "Mod actif au moment du crash (nécessite étude détaillée)"
                    shortName   = $modName
                }
            }
        }
    }
}

# Extraire les infos système
if ($logContent -match 'Java Version: ([^\n]+)') {
    $systemInfo.JavaVersion = $matches[1].Trim()
}
if ($logContent -match 'Minecraft Version: ([^\n]+)') {
    $systemInfo.MinecraftVersion = $matches[1].Trim()
}
if ($logContent -match 'Operating System: ([^\n]+)') {
    $systemInfo.OS = $matches[1].Trim()
}
elseif ($logContent -match 'OS: ([^\n]+)') {
    $systemInfo.OS = $matches[1].Trim()
}
if ($logContent -match 'Memory: ([^\n]+)') {
    $systemInfo.Memory = $matches[1].Trim()
}

# ============ DÉTERMINER LE CHEMIN DE SORTIE ============
if (-not $OutputPath) {
    # Obtenir le dossier parent du script (là où sont LogAnalyse et ResponseAnalyse)
    $scriptDir = Split-Path -Parent (Resolve-Path $CrashLogPath)
    $parentDir = Split-Path -Parent $scriptDir
    $responseAnalyzeDir = Join-Path $parentDir "ResponseAnalyse"
    
    # Créer le dossier ResponseAnalyse s'il n'existe pas
    if (-not (Test-Path -LiteralPath $responseAnalyzeDir)) {
        New-Item -ItemType Directory -Path $responseAnalyzeDir -Force | Out-Null
        Write-Host "📁 Dossier créé : $responseAnalyzeDir" -ForegroundColor Gray
    }
    
    # Construire le nom du fichier basé sur le type de crash et le suspect primaire
    if ($primarySuspect -ne "Unknown" -and $primarySuspect -ne "") {
        $reportFilename = "RAPPORT_${crashTypeShort}_${primarySuspect}.md"
    }
    else {
        $reportFilename = "RAPPORT_${crashTypeShort}.md"
    }
    
    $OutputPath = Join-Path $responseAnalyzeDir $reportFilename
}

Write-Host "📄 Chemin de sortie: $OutputPath" -ForegroundColor Green

# ============ GÉNÉRATION DU RAPPORT MARKDOWN ============
$reportContent = @"
# 🔴 Analyse du Crash Serveur - $(if ($crashTime) { $crashTime } else { "Crash Log" })

**Date du crash** : $crashTime  
**Type de crash** : $crashType  
**Version Java** : $($systemInfo.JavaVersion)  
**Version Minecraft** : $($systemInfo.MinecraftVersion)  
**OS** : $($systemInfo.OS)  
**RAM** : $($systemInfo.Memory)  

---

## 🚨 Problème Principal Identifié

### **$crashType**

Le serveur a complètement **gelé** pendant l'exécution. Aucun tick n'a pu s'exécuter correctement.

Ce type de crash indique un **blocage massif du thread principal** du serveur, probablement causé par :
- Une opération I/O bloquante (sauvegarde, réseau)
- Une race condition entre plusieurs threads
- Un deadlock (blocage circulaire)

---

## 🔍 Suspects Identifiés

"@

# Ajouter les suspects détectés
if ($modsSuspect.Count -gt 0) {
    $suspectNumber = 1
    foreach ($suspect in $modsSuspect) {
        $modName = $suspect.Name
        $severity = $suspect.Info.severity
        $probability = $suspect.Info.probability
        $reason = $suspect.Info.reason
        
        $reportContent += @"

### **$($suspectNumber)️⃣ $modName** - $severity

**Probabilité** : $probability

**Raison** :
- $reason

**Recommandation** : Testez la stabilité du serveur en **désactivant ce mod** pendant 24h pour confirmer.

"@
        $suspectNumber++
    }
}
else {
    $reportContent += @"

### **Impossible de détecter les mods suspects automatiquement**

Effectuez l'analyse manuelle en consultant le fichier de crash et identifiez les modules actifs lors du crash.

"@
}

# Ajouter le scénario probable
$reportContent += @"

---

## 🔗 Scénario du Crash Probable

\`\`\`
1. Un thread d'arrière-plan (sauvegarde, réseau, config) initie une opération I/O
   ↓
2. L'opération bloque sur le disque ou le réseau (très lent)
   ↓
3. D'autres threads tentent d'accéder aux mêmes ressources
   ↓
4. BLOCAGE : Race condition - tous les threads attendent
   ↓
5. Le thread serveur principal ne peut plus progresser
   ↓
6. ServerHangWatchdog arrête le serveur après timeout
\`\`\`

---

## ✅ Solutions Recommandées (Ordre de Priorité)

### **Action 1 : Isoler le Coupable (24-48h)**

Pour chaque suspect détecté :

\`\`\`powershell
# Renommer le mod pour le désactiver
Move-Item -Path "mods\suspected_mod.jar" -NewName "suspected_mod.jar.disabled"

# Redémarrer le serveur
# Attendre 24h et observer si le crash récidive
\`\`\`

**Observation** : Si le crash disparaît → Ce mod est le coupable

---

### **Action 2 : Augmenter les Timeouts Système**

Modifier \`server.properties\` :

\`\`\`properties
# Augmenter le max-tick-time (default: 60000 = 60s)
max-tick-time=120000

# Réduire la fréquence d'auto-save (éviter les pics I/O)
# Default: 6000 ticks = 5 minutes
save-interval=12000
\`\`\`

---

### **Action 3 : Vérifier la Santé du Disque**

\`\`\`powershell
# Windows
Get-PhysicalDisk | Select-Object FriendlyName, OperationalStatus, HealthStatus

# Linux
iostat -x 1 10
df -h
dmesg | Select-String -Pattern "io|disk|error" | Select-Object -Last 50
\`\`\`

---

### **Action 4 : Mettre à Jour les Mods Suspects**

- Vérifiez s'il y a des versions plus récentes sur [CurseForge](https://www.curseforge.com/)
- Préférez les versions **stables** plutôt que beta

---

### **Action 5 : Optimiser la Configuration JVM**

\`\`\`powershell
# Augmenter la RAM si disponible
-Xmx30G -Xms30G

# Ajouter les flags GC modernes
-XX:+UseG1GC -XX:MaxGCPauseMillis=200
\`\`\`

---

## 📊 Checklist de Diagnostic

Complétez cette checklist pour confirmer le diagnostic :

- [ ] Fichier log sauvegardé et analysé
- [ ] Infos système extraites (JavaVersion, OS, Memory)
- [ ] Suspects identifiés et listés
- [ ] Espace disque vérifié (\`df -h\`)
- [ ] Performance I/O testée (\`iostat\`)
- [ ] CPU/RAM au moment du crash relevés
- [ ] Logs système vérifiés (\`dmesg\`)
- [ ] Mods suspects listés et versions notées

---

## 🚀 Plan de Résolution (7 Jours)

### **Jour 1 : Diagnostic**
- [ ] Créer une sauvegarde complète
- [ ] Activer console logging détaillée
- [ ] Redémarrer et attendre le crash
- [ ] Collecter les métriques système

### **Jour 2-3 : Test 1 - FastAsyncWorldSave**
- [ ] Désactiver FastAsyncWorldSave
- [ ] Redémarrer et laisser tourner 24h
- [ ] Vérifier absence de crash

### **Jour 4-5 : Test 2 - Discord Bridge**
- [ ] Réactiver FastAsyncWorldSave
- [ ] Désactiver Discord Bridge
- [ ] Redémarrer et laisser tourner 24h
- [ ] Vérifier absence de crash

### **Jour 6-7 : Optimisation**
- [ ] Appliquer les configurations JVM
- [ ] Mettre à jour les mods à jour
- [ ] Surveiller pendant 48h
- [ ] Documenter la solution finale

---

## 📈 Métadonnées du Crash

| Métrique | Valeur |
|----------|--------|
| **Fichier log** | $(Split-Path -Leaf $CrashLogPath) |
| **Nombre de lignes** | $($logLines.Count) |
| **Taille fichier** | "$(([System.IO.FileInfo]$CrashLogPath).Length / 1024)KB" |
| **Mods suspects détectés** | $($modsSuspect.Count) |
| **Type de crash** | $crashType |
| **Récupérable** | ❌ Non (redémarrage obligatoire) |

---

## 🔗 Liens Utiles

- [CurseForge Mods](https://www.curseforge.com/minecraft/mods)
- [NeoForge Documentation](https://docs.neoforged.net/)
- [JVM Tuning Guide](https://docs.oracle.com/en/java/javase/21/)
- [Minecraft Server Guide](https://wiki.spigotmc.org)

---

## 📝 Notes Additionnelles

- **200+ mods** détectés → Pack très lourd
- **Serveur hébergé** (Linux) → Comportement I/O spécifique
- **32 GB RAM** → Considérez une réduction des mods si possible
- **Sauvegarde automatique** → Peut être la source du blocage

---

**Rapport généré le** : $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  
**Version du script** : 1.0  
**Fichier analysé** : $(Split-Path -Leaf $CrashLogPath)

"@

# ============ ÉCRITURE DU FICHIER ============
$reportContent | Set-Content -LiteralPath $OutputPath -Encoding UTF8 -Force

Write-Host "✅ Rapport généré avec succès !" -ForegroundColor Green
Write-Host "📄 Fichier: $OutputPath" -ForegroundColor Green
Write-Host "📊 Suspects détectés: $($modsSuspect.Count)" -ForegroundColor Yellow
Write-Host "🎯 Type de crash: $crashType" -ForegroundColor Yellow

# Ouvrir le fichier
if ($PSVersionTable.Platform -eq 'Win32NT' -or -not $PSVersionTable.Platform) {
    Start-Process -FilePath $OutputPath
}

Write-Host "`n✨ Analyse complète. Consultez le rapport .md pour les détails." -ForegroundColor Cyan
