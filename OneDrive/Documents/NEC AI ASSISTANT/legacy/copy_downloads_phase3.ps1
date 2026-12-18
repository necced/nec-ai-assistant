<#
.SYNOPSIS
Phase B Étape 3 - Copie vérifiée des dossiers restants (HP Downloads, FM26)
#>

$ErrorActionPreference = "Stop"

$logFile = "C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT\phase_b_step3_log.txt"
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

    if (-not (Test-Path $DestPath)) {
        New-Item -ItemType Directory -Path $DestPath -Force | Out-Null
    }

    $srcInfo = Get-FolderSize $SourcePath
    Write-Log "    Source : $($srcInfo.Count) éléments, $($srcInfo.SizeGB) Go"

    $robocopyArgs = @(
        $SourcePath, $DestPath,
        "/E", "/COPY:DAT", "/R:2", "/W:5", "/MT:8", "/V", "/NP", "/LOG+:$logFile"
    )

    Write-Log "    Démarrage copie..."
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $result = & robocopy @robocopyArgs
    $sw.Stop()
    $exitCode = $LASTEXITCODE

    if ($exitCode -ge 8) {
        Write-Log "    ❌ ERREUR ROBOCOPY (code $exitCode) - Durée: $($sw.Elapsed.TotalSeconds) s"
        return $false
    }

    Write-Log "    ✅ Copie terminée - Durée: $($sw.Elapsed.TotalSeconds) s"

    $destInfo = Get-FolderSize $DestPath
    Write-Log "    Cible  : $($destInfo.Count) éléments, $($destInfo.SizeGB) Go"

    $sizeMatch = [math]::Abs($srcInfo.Size - $destInfo.Size) -lt 1024
    $countMatch = $srcInfo.Count -eq $destInfo.Count

    if ($sizeMatch -and $countMatch) {
        Write-Log "    ✅ VÉRIFICATION TAILLE/COUNT : OK"
    } else {
        Write-Log "    ❌ VÉRIFICATION ÉCHOUÉE : Source($($srcInfo.Count)/$($srcInfo.SizeGB)GB) vs Dest($($destInfo.Count)/$($destInfo.SizeGB)GB)"
        return $false
    }

    $files = Get-ChildItem -Path $DestPath -Recurse -File -ErrorAction SilentlyContinue
    $fileCount = $files.Count

    if ($fileCount -gt 0) {
        Write-Log "    SHA256 : $fileCount fichier(s) à vérifier..."
        $sampleFiles = if ($fileCount -le 50) { $files } else { $files | Get-Random -Count 50 }
        $shaErrors = 0

        foreach ($f in $sampleFiles) {
            try {
                $relPath = $f.FullName.Substring($DestPath.Length + 1)
                $srcFile = Join-Path $SourcePath $relPath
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

function Copy-VerifyFile {
    param(
        [string]$Name,
        [string]$SourcePath,
        [string]$DestPath
    )

    Write-Log ">>> COPIE FICHIER : $Name"
    Write-Log "    Source : $SourcePath"
    Write-Log "    Cible  : $DestPath"

    if (-not (Test-Path $SourcePath)) {
        Write-Log "    ⚠️  MANQUANT : $SourcePath"
        return $false
    }

    $srcSize = (Get-Item $SourcePath).Length
    $srcSizeGB = [math]::Round($srcSize / 1GB, 2)
    Write-Log "    Source : 1 élément, $srcSizeGB Go"

    $destDir = Split-Path $DestPath -Parent
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    Write-Log "    Démarrage copie..."
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Copy-Item -Path $SourcePath -Destination $DestPath -Force
    $sw.Stop()
    Write-Log "    ✅ Copie terminée - Durée: $($sw.Elapsed.TotalSeconds) s"

    if (Test-Path $DestPath) {
        $dstSize = (Get-Item $DestPath).Length
        $dstSizeGB = [math]::Round($dstSize / 1GB, 2)
        Write-Log "    Cible  : 1 élément, $dstSizeGB Go"

        if ($srcSize -eq $dstSize) {
            Write-Log "    ✅ VÉRIFICATION TAILLE : OK"
        } else {
            Write-Log "    ❌ TAILLE DIFFÈRE"
            return $false
        }

        Write-Log "    SHA256 : vérification..."
        $srcHash = (Get-FileHash -Path $SourcePath -Algorithm SHA256).Hash
        $dstHash = (Get-FileHash -Path $DestPath -Algorithm SHA256).Hash
        if ($srcHash -eq $dstHash) {
            Write-Log "    ✅ SHA256 OK : $Name"
        } else {
            Write-Log "    ❌ SHA256 DIFFÈRE"
            return $false
        }
    } else {
        Write-Log "    ❌ FICHIER CIBLE INTROUVABLE"
        return $false
    }

    return $true
}

# ===== DÉBUT =====
Write-Log "=== PHASE B ÉTAPE 3 - DÉBUT $(Get-Date -Format 'MM/dd/yyyy HH:mm:ss') ==="

$results = @{}

# 1. HP Downloads (avec espace) → D:\Logiciels\HP_Drivers
$results["HP_Downloads"] = Copy-VerifyFolder `
    -Name "HP Downloads" `
    -SourcePath "$sourceRoot\HP Downloads" `
    -DestPath "$destRoot\Logiciels\HP_Drivers"

# 2. 08_FM26 → D:\Jeux\FM26\08_FM26
$results["08_FM26"] = Copy-VerifyFolder `
    -Name "08_FM26" `
    -SourcePath "$sourceRoot\08_FM26" `
    -DestPath "$destRoot\Jeux\FM26\08_FM26"

# 3. FM26_BepInEx_Compare
$results["FM26_BepInEx_Compare"] = Copy-VerifyFolder `
    -Name "FM26_BepInEx_Compare" `
    -SourcePath "$sourceRoot\FM26_BepInEx_Compare" `
    -DestPath "$destRoot\Jeux\FM26\FM26_BepInEx_Compare"

# 4. FM26_Cam_Mod_Temp
$results["FM26_Cam_Mod_Temp"] = Copy-VerifyFolder `
    -Name "FM26_Cam_Mod_Temp" `
    -SourcePath "$sourceRoot\FM26_Cam_Mod_Temp" `
    -DestPath "$destRoot\Jeux\FM26\FM26_Cam_Mod_Temp"

# 5. FM26_Commentary_Docs
$results["FM26_Commentary_Docs"] = Copy-VerifyFolder `
    -Name "FM26_Commentary_Docs" `
    -SourcePath "$sourceRoot\FM26_Commentary_Docs" `
    -DestPath "$destRoot\Jeux\FM26\FM26_Commentary_Docs"

# 6. FM26_Commentary_Install
$results["FM26_Commentary_Install"] = Copy-VerifyFolder `
    -Name "FM26_Commentary_Install" `
    -SourcePath "$sourceRoot\FM26_Commentary_Install" `
    -DestPath "$destRoot\Jeux\FM26\FM26_Commentary_Install"

# 7. fm26-essential-views
$results["fm26-essential-views"] = Copy-VerifyFolder `
    -Name "fm26-essential-views" `
    -SourcePath "$sourceRoot\fm26-essential-views" `
    -DestPath "$destRoot\Jeux\FM26\fm26-essential-views"

# 8. TSO.v4.2.5 FM26 - WIN
$results["TSO_FM26"] = Copy-VerifyFolder `
    -Name "TSO.v4.2.5 FM26 - WIN" `
    -SourcePath "$sourceRoot\TSO.v4.2.5 FM26 - WIN" `
    -DestPath "$destRoot\Jeux\FM26\TSO.v4.2.5_FM26_WIN"

# 9. FM26 Transfers zip
$results["FM26_Transfers_Zip"] = Copy-VerifyFile `
    -Name "FM26 Transfers & Data Update Final Pack" `
    -SourcePath "$sourceRoot\FM26 Transfers & Data Update Final Pack (TheNotoriousPr0 & FMTU).zip" `
    -DestPath "$destRoot\Jeux\FM26\FM26_Transfers_Final_Pack.zip"

# 10. FM26NEW.zip
$results["FM26NEW_Zip"] = Copy-VerifyFile `
    -Name "FM26NEW.zip" `
    -SourcePath "$sourceRoot\FM26NEW.zip" `
    -DestPath "$destRoot\Jeux\FM26\FM26NEW.zip"

# ===== RÉSUMÉ =====
Write-Log ""
Write-Log "=== RÉSUMÉ PHASE B ÉTAPE 3 ==="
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
Write-Log "=== PHASE B ÉTAPE 3 TERMINÉE $(Get-Date -Format 'MM/dd/yyyy HH:mm:ss') ==="