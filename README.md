# 🎮 Minecraft Crash Log Analyzer

> A comprehensive PowerShell-based solution for analyzing Minecraft server and client crash logs, identifying root causes, and generating detailed diagnostic reports.

[![PowerShell 7.0+](https://img.shields.io/badge/PowerShell-7.0+-blue)](https://github.com/PowerShell/PowerShell)
[![Platform](https://img.shields.io/badge/Windows%20%7C%20macOS%20%7C%20Linux-brightgreen)]()  
[![Status](https://img.shields.io/badge/Status-Active-success)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

---

## 📋 Table of Contents

- [Quick Start](#-quick-start)
- [Features](#-features)
- [Project Structure](#-project-structure)
- [Installation](#-installation)
- [Usage](#-usage)
- [Log Type Support](#-log-type-support)
- [Report Format](#-report-format)
- [Error Categories](#-error-categories)
- [Examples](#-examples)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)
- [License](#-license)

---

## ⚡ Quick Start

```powershell
# Analyze a crash log and display results
.\Analyze-MinecraftLog.ps1 -LogPath "crash.txt"

# Generate a detailed crash report
.\Generate-CrashReport.ps1 -CrashLogPath "crash.txt"

# Export analysis to JSON
.\Analyze-MinecraftLog.ps1 -LogPath "crash.txt" -ExportJson "output.json"
```

---

## ✨ Features

This project provides automated tools to:

- 🔍 **Analyze crash logs** from Minecraft servers and clients
- 🐛 **Detect common issues** including mod failures, Java exceptions, and configuration problems
- 📊 **Generate professional reports** with recommendations and action plans
- 🔄 **Support multiple log formats** from Discord, Java, and NeoForge environments

## 📁 Project Structure

```
├── 🔧 Analyze-MinecraftLog.ps1       # Universal log analyzer
├── 🔧 Generate-CrashReport.ps1       # Detailed crash report generator
├── 🧪 test-debug.ps1                 # Debug testing script
├── 🧪 test-params.ps1                # Parameter testing script
├── 📂 LogAnalyse/                    # Sample crash logs and analysis output
│   ├── 📄 crash-*.txt               # Raw crash log files
│   ├── 📋 ANALYSE_*.md              # Generated analysis reports
│   └── 📑 RAPPORT_*.md              # Comprehensive diagnostic reports
└── 📂 ResponseAnalyse/               # Exported analysis data
    ├── 📊 *.json                     # Structured analysis output
    └── 📑 RAPPORT_*.md               # Additional reports
```

### 🔍 Analyze-MinecraftLog.ps1

- 🎯 **Automatic log type detection** (Minecraft, Discord, Java)
- 💻 **System information extraction** (Java version, Minecraft version, OS, memory)
- 🔎 **Error pattern recognition** for:
  - Mod dependency failures
  - Mod loading errors
  - Java exceptions
  - Discord/JDA errors
- 📤 **Optional JSON export** for programmatic analysis
- 🎨 **Color-coded console output** for easy reading

### 📋 Generate-CrashReport.ps1

- ⚙️ **Detailed crash analysis** with categorization
- 🚨 **Severity assessment** (CRITICAL, HIGH, MEDIUM, LOW)
- 🔧 **Root cause identification** and troubleshooting steps
- 📄 **Professional Markdown reports** with structured sections
- ⏰ **Automatic file naming** based on crash timestamp
- 📦 **Batch processing** support for multiple crash logs

## 📋 Requirements

| Component              | Requirement                                |
| ---------------------- | ------------------------------------------ |
| **PowerShell**         | 7.0+ (cross-platform support)              |
| **OS**                 | Windows, macOS, or Linux (PowerShell Core) |
| **File Permissions**   | Read access to log files                   |
| **Output Permissions** | Write access to output directories         |

## 🚀 Installation

```powershell
# 1. Set execution policy (if needed)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 2. Clone or download this repository
# 3. Navigate to the project folder
cd Analyse_log

# 4. Verify installation
Test-Path .\Analyze-MinecraftLog.ps1
Test-Path .\Generate-CrashReport.ps1
```

## 🎯 Usage

### 📖 Basic Log Analysis

Analyze a single log file and display results in the console:

```powershell
.\Analyze-MinecraftLog.ps1 -LogPath ".\LogAnalyse\crash-2026-03-17_23.08.06-server.txt"
```

### 📊 Export Analysis to JSON

Analyze and export findings to a JSON file for further processing:

```powershell
.\Analyze-MinecraftLog.ps1 -LogPath ".\LogAnalyse\crash.txt" `
    -ExportJson ".\ResponseAnalyse\analysis.json"
```

### 📝 Generate Professional Crash Report

Create a comprehensive Markdown report from a crash log:

```powershell
.\Generate-CrashReport.ps1 -CrashLogPath ".\LogAnalyse\crash-2026-03-17_23.03.04-server.txt"
```

Generate report to a specific location:

```powershell
.\Generate-CrashReport.ps1 -CrashLogPath ".\LogAnalyse\crash.txt" `
    -OutputPath ".\rapports\custom-analysis.md"
```

## 🔄 Log Type Support

### 🎮 Minecraft Logs

| Aspect        | Details                                                            |
| ------------- | ------------------------------------------------------------------ |
| **Detection** | "Minecraft Crash Report", "NeoForge", "ModLauncher", "Mod loading" |
| **Analysis**  | Mod dependencies, loading failures, Java exceptions                |
| **Output**    | System info, error categorization, recommendations                 |

### 💬 Discord Logs

| Aspect        | Details                                              |
| ------------- | ---------------------------------------------------- |
| **Detection** | JDA, Discord API, or ErrorResponseException patterns |
| **Analysis**  | API errors, permission issues, connection failures   |
| **Output**    | Error classification, resolution steps               |

### ☕ Java Logs

| Aspect        | Details                                      |
| ------------- | -------------------------------------------- |
| **Detection** | Generic Java exception handling              |
| **Analysis**  | Exception types, stack traces, error context |
| **Output**    | Technical diagnosis, debugging information   |

## 📄 Report Format

Generated reports include:

- 📌 **Header** with crash timestamp and type
- 💻 **System Information** (Java, Minecraft, OS, memory)
- 🚨 **Error Summary** with severity levels
- 🔍 **Root Cause Analysis** identifying primary issues
- 📦 **Affected Mods/Components** (if applicable)
- ✅ **Recommendations** with prioritized action items
- 📋 **Detailed Error Breakdown** for each identified issue

Example report structure:

```
# Crash Report Analysis
## Time: 2026-03-17 23:03:04
## Type: ServerHangWatchdog
## Severity: CRITICAL

### Summary
[Overview of crash causes]

### System Information
- Java Version: 21.0.0
- Minecraft Version: 1.20.1
- OS: Windows 10
- Memory: 8GB

### Identified Issues
1. [Issue 1]
2. [Issue 2]

### Recommendations
1. [Action 1]
2. [Action 2]
```

## 🚨 Error Categories

The analyzer uses the following severity levels:

| Severity    | Icon | Description                                    | Action                 | Impact          |
| ----------- | ---- | ---------------------------------------------- | ---------------------- | --------------- |
| 🔴 CRITICAL | 🔴   | Server/client crash, immediate action required | Address immediately    | Game-breaking   |
| 🟠 HIGH     | 🟠   | Significant errors preventing normal operation | Fix before use         | Major issues    |
| 🟡 MEDIUM   | 🟡   | Warnings or minor issues                       | Review and fix         | Moderate impact |
| 🟢 LOW      | 🟢   | Non-critical information or suggestions        | Review when convenient | Minor info      |

## 📚 Examples

### 🔍 Example 1: Analyze a Recent Crash

```powershell
# Analyze the latest crash
.\Analyze-MinecraftLog.ps1 -LogPath ".\LogAnalyse\crash-2026-03-17_23.08.06-server.txt"

# Console Output:
# === Log Analyzer ===
# Type: Minecraft | Lines: 1547
# 🔍 Analyzing errors...
# ✅ Analysis complete
```

### 📦 Example 2: Batch Analysis

Process multiple crash logs automatically:

```powershell
# Process all crash logs in a folder
Get-ChildItem ".\LogAnalyse\crash-*.txt" | ForEach-Object {
    Write-Host "Processing: $($_.Name)" -ForegroundColor Cyan
    .\Generate-CrashReport.ps1 -CrashLogPath $_.FullName
}
```

### 💾 Example 3: Analyze and Export

Save analysis in both human-readable and machine-readable formats:

```powershell
# Analyze and export to JSON
.\Analyze-MinecraftLog.ps1 -LogPath "crash.txt" -ExportJson "analysis.json"

# Import and process the JSON data
$data = Get-Content "analysis.json" | ConvertFrom-Json
$data | Format-Table -AutoSize
```

## 📂 Output Files

| Directory               | Purpose                                | Formats        |
| ----------------------- | -------------------------------------- | -------------- |
| 📁 **LogAnalyse/**      | Source crash logs and initial analysis | `.txt`, `.md`  |
| 📁 **ResponseAnalyse/** | Detailed analysis in multiple formats  | `.json`, `.md` |

**Naming Convention:**

- Analysis reports: `ANALYSE_[timestamp].md`
- Full reports: `RAPPORT_[type].md`
- JSON exports: `[descriptor].json`

## 🔧 Troubleshooting

### ❌ Script won't run

**Symptoms:** "cannot be loaded because running scripts is disabled"

**Solutions:**

```powershell
# Check PowerShell version
$PSVersionTable.PSVersion

# Update execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Verify policy
Get-ExecutionPolicy
```

### 🐛 No errors detected

**Symptoms:** Analysis runs but finds no issues

**Checklist:**

- ✓ Verify the log file format matches expected patterns
- ✓ Check that critical error keywords are present in the log
- ✓ Review the console output for detected log type
- ✓ Compare with sample logs in `LogAnalyse/`

### ⚠️ JSON export fails

**Symptoms:** Export file not created or empty

**Solutions:**

- ✓ Verify the output directory exists: `Test-Path ".\.\ResponseAnalyse"`
- ✓ Check file permissions: `Get-Item ".\.\ResponseAnalyse" | Select-Object -Property UnixMode`
- ✓ Validate JSON structure in output file
- ✓ Ensure disk has free space

## 🤝 Contributing

Ways to improve the analyzer:

- 🔍 Add new error patterns to the pattern detection sections
- ⚙️ Enhance categorization logic for better diagnosis
- 🌍 Expand support for additional log formats
- 📝 Submit test logs for new crash types and scenarios
- 📚 Improve documentation and examples

## 📜 Version History

| Version  | Date       | Changes                                                |
| -------- | ---------- | ------------------------------------------------------ |
| **v1.0** | 2026-03-18 | Initial release with Minecraft and Discord log support |
| **v1.1** | 2026-03-19 | Enhanced formatting and UX improvements                |

## 📄 License

This project is licensed under the **MIT License**. See below for details.

**Summary:** You are free to use, modify, and distribute this software for any purpose, personal or commercial, as long as you include the original copyright notice and license.

## 💬 Support & Resources

**Getting Started:**

- 📖 Review the [Quick Start](#-quick-start) section above
- 📂 Check sample reports in `LogAnalyse/` and `ResponseAnalyse/`
- 🧪 Test with the provided sample crash logs

**Requirements:**

- ✅ PowerShell 7.0+ installed: `$PSVersionTable.PSVersion`
- ✅ Read/Write permissions on project folders
- ✅ Valid Minecraft/Discord/Java log files

**Still stuck?**

- Review the [Troubleshooting](#-troubleshooting) section
- Check the Markdown reports for detailed analysis examples
- Verify file paths and permissions

---

<div align="center">

**Last Updated:** March 2026  
**Author:** Log Analyzer Project  
**Status:** ✅ Active Development

[⬆ Back to Top](#-minecraft-crash-log-analyzer)

</div>
