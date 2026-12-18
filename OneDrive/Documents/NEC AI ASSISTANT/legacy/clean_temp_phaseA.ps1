<#
.SYNOPSIS
Phase A - Nettoyage fichiers temporaires C:
Nettoie C:\Temp, %TEMP%, C:\Windows\Temp (fichiers non verrouillés)
#>

$ErrorActionPreference = "Continue"

$logFile = "C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT\phase_a_log.txt"

function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $message"
    Add-Content -Path $logFile -Value $line
    Write-Host $line
}

function Clean-TempFolder {
    param(
        [string]$Name,
        [string]$Path
    )

    Write-Log "=== NETTOYAGE : $Name ($Path) ==="

    if (-not (Test-Path $Path)) {
        Write-Log "  ⚠️  DOSSIER INEXISTANT"
        return @{Deleted=0; FreedMB=0; Errors=0; Locked=0}
    }

    $files = Get-ChildItem -Path $Path -Recurse -File -Force -ErrorAction SilentlyContinue
    $totalCount = $files.Count
    $totalSize = ($files | Measure-Object -Property Length -Sum).Sum
    $totalSizeMB = [math]::Round($totalSize / 1MB, 2)

    Write-Log "  Total : $totalCount fichiers, $totalSizeMB Mo"

    if ($totalCount -eq 0) {
        Write-Log "  Rien à nettoyer"
        return @{Deleted=0; FreedMB=0; Errors=0; Locked=0}
    }

    $deleted = 0
    $freed = 0
    $errors = 0
    $locked = 0

    foreach ($f in $files) {
        try {
            # Test si fichier verrouillé en essayant d'ouvrir en écriture
            $stream = $null
            try {
                $stream = [System.IO.File]::Open($f.FullName, 'Open', 'ReadWrite', 'None')
                $stream.Close()
                $stream.Dispose()

                # Pas verrouillé - supprimer
                $size = $f.Length
                Remove-Item -Path $f.FullName -Force -ErrorAction Stop
                $deleted++
                $freed += $size
            } catch {
                # Verrouillé
                $locked++
                if ($stream) { $stream.Close(); $stream.Dispose() }
            }
        } catch {
            $errors++
            Write-Log "  ❌ Erreur sur $($f.Name) : $($_.Exception.Message)"
        }
    }

    $freedMB = [math]::Round($freed / 1MB, 2)
    Write-Log "  ✅ Supprimés : $deleted fichiers ($freedMB Mo)"
    Write-Log "  🔒 Verrouillés (ignorés) : $locked"
    Write-Log "  ❌ Erreurs : $errors"

    return @{Deleted=$deleted; FreedMB=$freedMB; Errors=$errors; Locked=$locked}
}

# ===== DÉBUT =====
Write-Log "=== PHASE A - NETTOYAGE TEMP - DÉBUT $(Get-Date -Format 'MM/dd/yyyy HH:mm:ss') ==="

$results = @{}

# 1. C:\Temp
$results["C_Temp"] = Clean-TempFolder -Name "C:\Temp" -Path "C:\Temp"

# 2. %TEMP% (User)
$userTemp = $env:TEMP
$results["User_Temp"] = Clean-TempFolder -Name "%TEMP%" -Path $userTemp

# 3. C:\Windows\Temp
$results["Windows_Temp"] = Clean-TempFolder -Name "C:\Windows\Temp" -Path "C:\Windows\Temp"

# ===== RÉSUMÉ =====
Write-Log ""
Write-Log "=== RÉSUMÉ PHASE A ==="
$totalDeleted = 0
$totalFreed = 0
$totalLocked = 0
$totalErrors = 0

foreach ($key in $results.Keys) {
    $r = $results[$key]
    $totalDeleted += $r.Deleted
    $totalFreed += $r.FreedMB
    $totalLocked += $r.Locked
    $totalErrors += $r.Errors
    Write-Log "$key : $($r.Deleted) supprimés, $($r.FreedMB) Mo libérés, $($r.Locked) verrouillés, $($r.Errors) erreurs"
}

Write-Log "TOTAL : $totalDeleted fichiers supprimés, $([math]::Round($totalFreed,2)) Mo libérés, $totalLocked verrouillés, $totalErrors erreurs"
Write-Log "=== PHASE A TERMINÉE $(Get-Date -Format 'MM/dd/yyyy HH:mm:ss') ==="