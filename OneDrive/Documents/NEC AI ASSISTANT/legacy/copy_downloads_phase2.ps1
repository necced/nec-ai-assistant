<#
.SYNOPSIS
Phase B Étape 2 - Copie vérifiée des gros dossiers Downloads vers D:
Copie → Vérification taille/count → SHA256 → Log
.DESCRIPTION
Copie les dossiers volumineux : 02_Installateurs, HP Downloads, 07_Fichiers-Techniques,
01_Archives, 09_Backups, 03_Documents, FM26
#>

$ErrorActionPreference = "Stop"

$logFile = "C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT\phase_b_step2_log.txt"
$sourceRoot = "C:\Users\cedri\Downloads"
$destRoot = "D:\"

function Write-Log {
    param([string]$message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $message"
    Add-Content -Path $logFile -Value $line
    Write-Host $line
}

function Get-FolderSize {
    param([string]$Path)
    if (-not (Test-Path $Path)) { return @{Count=0; Size=0; SizeGB=0} }
    $items = Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue
    $count = $items.Count
    $sizeBytes = ($items | Measure-Object -Property Length -Sum).Sum
    $sizeGB = if ($sizeBytes -gt 0) { [math]::Round($sizeBytes / 1GB, 2) } else { 0 }
    return @{Count=$count; Size=$sizeBytes; SizeGB=$sizeGB}
}

function Copy-VerifyFolder {
    param(
        [string]$Name,
        [string]$SourcePath,
        [string]$DestPath,
        [bool]$Recurse = $true
    )

    Write-Log ">>> COPIE DOSSIER : $Name"
    Write-Log "    Source : $SourcePath"
    Write-Log "    Cible  : $DestPath"

    if (-not (Test-Path $SourcePath)) {
        Write-Log "    ⚠️  MANQUANT : $SourcePath"
        return $false
    }

    # Créer le dossier cible
    if (-not (Test-Path $DestPath)) {
        New-Item -ItemType Directory -Path $DestPath -Force | Out-Null
    }

    # Info source avant copie
    $srcInfo = Get-FolderSize $SourcePath
    Write-Log "    Source : $($srcInfo.Count) éléments, $($srcInfo.SizeGB) Go"

    # Copie avec Robocopy pour robustesse et vitesse
    $robocopyArgs = @(
        $SourcePath, $DestPath,
        "/E",           # Sous-dossiers (y compris vides)
        "/COPY:DAT",    # Données, attributs, timestamps
        "/R:2",         # 2 tentatives
        "/W:5",         # Attente 5s entre tentatives
        "/MT:8",        # 8 threads parallèles
        "/V",           # Verbose
        "/NP",          # Pas de progression %
        "/LOG+:$logFile"
    )

    Write-Log "    Démarrage copie..."
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $result = & robocopy @robocopyArgs
    $sw.Stop()
    $exitCode = $LASTEXITCODE

    # Robocopy codes: 0=no change, 1=success, 2=extra files, 3=success+extra, 4=failed
    if ($exitCode -ge 8) {
        Write-Log "    ❌ ERREUR ROBOCOPY (code $exitCode) - Durée: $($sw.Elapsed.TotalSeconds) s"
        return $false
    }

    Write-Log "    ✅ Copie terminée - Durée: $($sw.Elapsed.TotalSeconds) s"

    # Vérification taille/count
    $destInfo = Get-FolderSize $DestPath
    Write-Log "    Cible  : $($destInfo.Count) éléments, $($destInfo.SizeGB) Go"

    $sizeMatch = [math]::Abs($srcInfo.Size - $destInfo.Size) -lt 1024  # tolérance 1 Ko
    $countMatch = $srcInfo.Count -eq $destInfo.Count

    if ($sizeMatch -and $countMatch) {
        Write-Log "    ✅ VÉRIFICATION TAILLE/COUNT : OK"
    } else {
        Write-Log "    ❌ VÉRIFICATION ÉCHOUÉE : Source($($srcInfo.Count)/$($srcInfo.SizeGB)GB) vs Dest($($destInfo.Count)/$($destInfo.SizeGB)GB)"
        return $false
    }

    # SHA256 sur chaque fichier (échantillon si > 50 fichiers)
    $files = Get-ChildItem -Path $DestPath -Recurse -File -ErrorAction SilentlyContinue
    $fileCount = $files.Count

    if ($fileCount -gt 0) {
        Write-Log "    SHA256 : $fileCount fichier(s) à vérifier..."
        $sampleFiles = if ($fileCount -le 50) { $files } else { $files | Get-Random -Count 50 }
        $shaErrors = 0

        foreach ($f in $sampleFiles) {
            try {
                $srcFile = Join-Path $SourcePath $f.FullName.Substring($DestPath.Length + 1)
                if (Test-Path $srcFile) {
                    $srcHash = (Get-FileHash -Path $srcFile -Algorithm SHA256).Hash
                    $dstHash = (Get-FileHash -Path $f.FullName -Algorithm SHA256).Hash
                    if ($srcHash -ne $dstHash) {
                        Write-Log "    ❌ SHA256 DIFFÈRE : $($f.Name)"
                        $shaErrors++
                    } else {
                        Write-Log "    ✅ SHA256 OK : $($f.Name)"
                    }
                }
            } catch {
                Write-Log "    ⚠️  SHA256 ERREUR sur $($f.Name) : $($_.Exception.Message)"
            }
        }

        if ($shaErrors -eq 0) {
            Write-Log "    ✅ SHA256 TOUS OK (échantillon $($sampleFiles.Count)/$fileCount)"
        } else {
            Write-Log "    ❌ $shaErrors ERREUR(S) SHA256"
            return $false
        }
    }

    return $true
}

# ===== DÉBUT =====
Write-Log "=== PHASE B ÉTAPE 2 - DÉBUT $(Get-Date -Format 'MM/dd/yyyy HH:mm:ss') ==="

$results = @{}

# 1. 02_Installateurs (3.8 GB) → D:\Logiciels\Installateurs
$results["02_Installateurs"] = Copy-VerifyFolder `
    -Name "02_Installateurs" `
    -SourcePath "$sourceRoot\02_Installateurs" `
    -DestPath "$destRoot\Logiciels\Installateurs"

# 2. HP Downloads (2.8 GB) → D:\Logiciels\HP_Drivers
$results["HP_Downloads"] = Copy-VerifyFolder `
    -Name "HP_Downloads" `
    -SourcePath "$sourceRoot\HP_Downloads" `
    -DestPath "$destRoot\Logiciels\HP_Drivers"

# 3. 07_Fichiers-Techniques (2.7 GB, ISO déjà copié) → D:\Archives\Techniques
$results["07_Fichiers-Techniques"] = Copy-VerifyFolder `
    -Name "07_Fichiers-Techniques" `
    -SourcePath "$sourceRoot\07_Fichiers-Techniques" `
    -DestPath "$destRoot\Archives\Techniques"

# 4. 01_Archives (0.85 GB) → D:\Archives\Generales
$results["01_Archives"] = Copy-VerifyFolder `
    -Name "01_Archives" `
    -SourcePath "$sourceRoot\01_Archives" `
    -DestPath "$destRoot\Archives\Generales"

# 5. 09_Backups (0.39 GB) → D:\Archives\Backups
$results["09_Backups"] = Copy-VerifyFolder `
    -Name "09_Backups" `
    -SourcePath "$sourceRoot\09_Backups" `
    -DestPath "$destRoot\Archives\Backups"

# 6. 03_Documents (0.34 GB) → D:\Documents\Divers
$results["03_Documents"] = Copy-VerifyFolder `
    -Name "03_Documents" `
    -SourcePath "$sourceRoot\03_Documents" `
    -DestPath "$destRoot\Documents\Divers"

# 7. FM26 dossiers → D:\Jeux\FM26
$fm26Folders = @("FM26", "FM26_Data", "FM26_Mods", "FM26_Skins", "FM26_Tactics")
foreach ($fm in $fm26Folders) {
    $src = "$sourceRoot\$fm"
    if (Test-Path $src) {
        $key = "FM26_$fm"
        $results[$key] = Copy-VerifyFolder `
            -Name "FM26/$fm" `
            -SourcePath $src `
            -DestPath "$destRoot\Jeux\FM26\$fm"
    }
}

# ===== RÉSUMÉ =====
Write-Log ""
Write-Log "=== RÉSUMÉ PHASE B ÉTAPE 2 ==="
$success = 0
$failed = 0
$missing = 0

foreach ($key in $results.Keys) {
    $r = $results[$key]
    if ($r -eq $true) {
        Write-Log "✅ $key"
        $success++
    } elseif ($r -eq $false) {
        Write-Log "❌ $key"
        $failed++
    } else {
        Write-Log "⚠️  $key (non traité)"
        $missing++
    }
}

Write-Log "Succès: $success | Échecs: $failed | Manquants: $missing"
Write-Log "=== PHASE B ÉTAPE 2 TERMINÉE $(Get-Date -Format 'MM/dd/yyyy HH:mm:ss') ==="