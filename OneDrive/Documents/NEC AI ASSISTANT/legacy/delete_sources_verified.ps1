<#
.SYNOPSIS
    Suppression contrôlée des dossiers source vérifiés sur C:\Users\cedri\Downloads
    Règle: re-vérification SHA256 finale → suppression → log complet
#>

$ErrorActionPreference = "Stop"
$logFile = "C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT\delete_sources_log.txt"
$downloadsPath = "C:\Users\cedri\Downloads"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $Message"
    Add-Content -Path $logFile -Value $line
    Write-Host $line
}

function Get-SHA256 {
    param([string]$FilePath)
    try {
        $hash = Get-FileHash -Path $FilePath -Algorithm SHA256
        return $hash.Hash.ToLower()
    } catch {
        return $null
    }
}

function Verify-And-Delete {
    param(
        [string]$SourcePath,
        [string]$DestPath,
        [string]$Label
    )

    Write-Log ">>> VÉRIFICATION FINALE : $Label"
    Write-Log "    Source : $SourcePath"
    Write-Log "    Cible  : $DestPath"

    if (-not (Test-Path $SourcePath)) {
        Write-Log "    ⚠️  SOURCE MANQUANTE (déjà supprimée ou déplacée) : $SourcePath"
        return @{Result="MISSING"; Deleted=$false}
    }

    if (-not (Test-Path $DestPath)) {
        Write-Log "    ❌ CIBLE MANQUANTE - ANNULATION SUPPRESSION : $DestPath"
        return @{Result="DEST_MISSING"; Deleted=$false}
    }

    # Comparer les fichiers (récursif pour dossiers)
    $srcFiles = Get-ChildItem -Path $SourcePath -Recurse -File | Sort-Object FullName
    $dstFiles = Get-ChildItem -Path $DestPath -Recurse -File | Sort-Object FullName

    if ($srcFiles.Count -ne $dstFiles.Count) {
        Write-Log "    ❌ COUNT MISMATCH - Source:$($srcFiles.Count) vs Dest:$($dstFiles.Count) - ANNULATION"
        return @{Result="COUNT_MISMATCH"; Deleted=$false}
    }

    $mismatch = 0
    foreach ($i in 0..($srcFiles.Count-1)) {
        $srcFile = $srcFiles[$i]
        $dstFile = $dstFiles[$i]
        $relSrc = $srcFile.FullName.Substring($SourcePath.Length).TrimStart('\')
        $relDst = $dstFile.FullName.Substring($DestPath.Length).TrimStart('\')

        if ($relSrc -ne $relDst) {
            Write-Log "    ❌ PATH MISMATCH: $relSrc vs $relDst - ANNULATION"
            return @{Result="PATH_MISMATCH"; Deleted=$false}
        }

        # SHA256 sur échantillon (tous si < 50, sinon 50 aléatoires)
        $checkAll = $srcFiles.Count -le 50
        if ($checkAll) {
            $indices = 0..($srcFiles.Count-1)
        } else {
            $indices = @()
            while ($indices.Count -lt 50) {
                $r = Get-Random -Maximum $srcFiles.Count
                if ($indices -notcontains $r) { $indices += $r }
            }
        }

        foreach ($idx in $indices) {
            $sf = $srcFiles[$idx]
            $df = $dstFiles[$idx]
            $srcHash = Get-SHA256 $sf.FullName
            $dstHash = Get-SHA256 $df.FullName
            if ($srcHash -ne $dstHash) {
                Write-Log "    ❌ SHA256 MISMATCH: $($sf.Name) - ANNULATION"
                return @{Result="HASH_MISMATCH"; Deleted=$false}
            }
        }

        if ($checkAll) {
            Write-Log "    ✅ SHA256 TOUS OK ($($srcFiles.Count) fichiers)"
        } else {
            Write-Log "    ✅ SHA256 OK (échantillon 50/$($srcFiles.Count))"
        }
    }

    # Suppression
    Write-Log "    🗑️  SUPPRESSION EN COURS..."
    try {
        Remove-Item -Path $SourcePath -Recurse -Force -ErrorAction Stop
        Write-Log "    ✅ SUPPRIMÉ : $SourcePath"
        return @{Result="DELETED"; Deleted=$true}
    } catch {
        Write-Log "    ❌ ERREUR SUPPRESSION : $($_.Exception.Message)"
        return @{Result="DELETE_ERROR"; Deleted=$false}
    }
}

# === DÉBUT ===
Write-Log "=== SUPPRESSION SOURCES VÉRIFIÉES - DÉBUT $(Get-Date) ==="

$items = @(
    @{Source="$downloadsPath\01_Archives"; Dest="D:\Archives\Generales"; Label="01_Archives"},
    @{Source="$downloadsPath\02_Installateurs"; Dest="D:\Logiciels\Installateurs"; Label="02_Installateurs"},
    @{Source="$downloadsPath\03_Documents"; Dest="D:\Documents\Divers"; Label="03_Documents"},
    @{Source="$downloadsPath\07_Fichiers-Techniques"; Dest="D:\Archives\Techniques"; Label="07_Fichiers-Techniques"},
    @{Source="$downloadsPath\08_FM26"; Dest="D:\Jeux\FM26\08_FM26"; Label="08_FM26"},
    @{Source="$downloadsPath\09_Backups"; Dest="D:\Archives\Backups"; Label="09_Backups"},
    @{Source="$downloadsPath\HP Downloads"; Dest="D:\Logiciels\HP_Drivers"; Label="HP Downloads"},
    @{Source="$downloadsPath\FM26_BepInEx_Compare"; Dest="D:\Jeux\FM26\FM26_BepInEx_Compare"; Label="FM26_BepInEx_Compare"},
    @{Source="$downloadsPath\FM26_Cam_Mod_Temp"; Dest="D:\Jeux\FM26\FM26_Cam_Mod_Temp"; Label="FM26_Cam_Mod_Temp"},
    @{Source="$downloadsPath\FM26_Commentary_Docs"; Dest="D:\Jeux\FM26\FM26_Commentary_Docs"; Label="FM26_Commentary_Docs"},
    @{Source="$downloadsPath\FM26_Commentary_Install"; Dest="D:\Jeux\FM26\FM26_Commentary_Install"; Label="FM26_Commentary_Install"},
    @{Source="$downloadsPath\fm26-essential-views"; Dest="D:\Jeux\FM26\fm26-essential-views"; Label="fm26-essential-views"},
    @{Source="$downloadsPath\TSO.v4.2.5 FM26 - WIN"; Dest="D:\Jeux\FM26\TSO.v4.2.5_FM26_WIN"; Label="TSO.v4.2.5 FM26 - WIN"},
    @{Source="$downloadsPath\FM26 Transfers & Data Update Final Pack (TheNotoriousPr0 & FMTU).zip"; Dest="D:\Jeux\FM26\FM26_Transfers_Final_Pack.zip"; Label="FM26 Transfers Final Pack.zip"; IsFile=$true},
    @{Source="$downloadsPath\FM26NEW.zip"; Dest="D:\Jeux\FM26\FM26NEW.zip"; Label="FM26NEW.zip"; IsFile=$true}
)

$results = @()
$totalDeleted = 0
$totalSizeFreed = 0

foreach ($item in $items) {
    # Calculer taille avant suppression
    if (Test-Path $item.Source) {
        if ($item.IsFile) {
            $size = (Get-Item $item.Source).Length
        } else {
            $size = (Get-ChildItem $item.Source -Recurse -File | Measure-Object -Property Length -Sum).Sum
        }
        $sizeMB = [math]::Round($size / 1MB, 2)
    } else {
        $sizeMB = 0
    }

    $result = Verify-And-Delete -SourcePath $item.Source -DestPath $item.Dest -Label $item.Label
    $result.Label = $item.Label
    $result.SizeMB = $sizeMB
    $results += $result

    if ($result.Deleted) {
        $totalDeleted++
        $totalSizeFreed += $sizeMB
    }
}

# === RÉSUMÉ ===
Write-Log ""
Write-Log "=== RÉSUMÉ SUPPRESSION ==="
foreach ($r in $results) {
    $status = switch ($r.Result) {
        "DELETED" { "✅" }
        "MISSING" { "⚠️" }
        "DEST_MISSING" { "❌" }
        "COUNT_MISMATCH" { "❌" }
        "PATH_MISMATCH" { "❌" }
        "HASH_MISMATCH" { "❌" }
        "DELETE_ERROR" { "❌" }
        default { "?" }
    }
    Write-Log "$status $($r.Label) : $($r.Result) $($r.SizeMB) MB"
}
Write-Log ""
Write-Log "Total supprimés : $totalDeleted / $($results.Count)"
Write-Log "Espace libéré   : $([math]::Round($totalSizeFreed,2)) MB ($([math]::Round($totalSizeFreed/1024,2)) GB)"
Write-Log "=== FIN $(Get-Date) ==="