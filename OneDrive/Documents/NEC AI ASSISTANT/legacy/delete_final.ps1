<#
.SYNOPSIS
    Suppression des derniers éléments (dossier vide + 2 zips)
#>

$ErrorActionPreference = "Stop"
$logFile = "C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT\delete_final_log.txt"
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
        [string]$Label,
        [bool]$IsFile = $false
    )

    Write-Log ">>> VÉRIFICATION : $Label"
    Write-Log "    Source : $SourcePath"
    Write-Log "    Cible  : $DestPath"

    if (-not (Test-Path $SourcePath)) {
        Write-Log "    ⚠️  SOURCE MANQUANTE : $SourcePath"
        return @{Result="MISSING"; Deleted=$false; SizeMB=0}
    }

    if (-not (Test-Path $DestPath)) {
        Write-Log "    ❌ CIBLE MANQUANTE - ANNULATION : $DestPath"
        return @{Result="DEST_MISSING"; Deleted=$false; SizeMB=0}
    }

    # Calculer taille
    if ($IsFile) {
        $size = (Get-Item $SourcePath).Length
        $srcFiles = @(Get-Item $SourcePath)
        $dstFiles = @(Get-Item $DestPath)
    } else {
        $srcFiles = Get-ChildItem -Path $SourcePath -Recurse -File | Sort-Object FullName
        $dstFiles = Get-ChildItem -Path $DestPath -Recurse -File | Sort-Object FullName
        $size = ($srcFiles | Measure-Object -Property Length -Sum).Sum
    }
    $sizeMB = [math]::Round($size / 1MB, 2)

    # Dossier vide : vérifier que la cible est aussi vide
    if (-not $IsFile -and $srcFiles.Count -eq 0) {
        if ($dstFiles.Count -eq 0) {
            Write-Log "    ✅ DOSSIERS VIDES CONFIRMÉS"
        } else {
            Write-Log "    ❌ SOURCE VIDE MAIS CIBLE NON VIDE ($($dstFiles.Count) fichiers) - ANNULATION"
            return @{Result="EMPTY_MISMATCH"; Deleted=$false; SizeMB=$sizeMB}
        }
    } else {
        # Vérification count
        if ($srcFiles.Count -ne $dstFiles.Count) {
            Write-Log "    ❌ COUNT MISMATCH - Source:$($srcFiles.Count) vs Dest:$($dstFiles.Count) - ANNULATION"
            return @{Result="COUNT_MISMATCH"; Deleted=$false; SizeMB=$sizeMB}
        }

        # Vérifier chemins
        for ($i = 0; $i -lt $srcFiles.Count; $i++) {
            $relSrc = $srcFiles[$i].FullName.Substring($SourcePath.Length).TrimStart('\')
            $relDst = $dstFiles[$i].FullName.Substring($DestPath.Length).TrimStart('\')
            if ($relSrc -ne $relDst) {
                Write-Log "    ❌ PATH MISMATCH: $relSrc vs $relDst - ANNULATION"
                return @{Result="PATH_MISMATCH"; Deleted=$false; SizeMB=$sizeMB}
            }
        }

        # SHA256
        $checkCount = [math]::Min(50, $srcFiles.Count)
        $indices = if ($srcFiles.Count -le 50) { 0..($srcFiles.Count-1) } else {
            $indices = @()
            while ($indices.Count -lt 50) {
                $r = Get-Random -Maximum $srcFiles.Count
                if ($indices -notcontains $r) { $indices += $r }
            }
            $indices
        }

        foreach ($idx in $indices) {
            $srcHash = Get-SHA256 $srcFiles[$idx].FullName
            $dstHash = Get-SHA256 $dstFiles[$idx].FullName
            if ($srcHash -ne $dstHash) {
                Write-Log "    ❌ SHA256 MISMATCH: $($srcFiles[$idx].Name) - ANNULATION"
                return @{Result="HASH_MISMATCH"; Deleted=$false; SizeMB=$sizeMB}
            }
        }

        if ($srcFiles.Count -le 50) {
            Write-Log "    ✅ SHA256 TOUS OK ($($srcFiles.Count) fichiers)"
        } else {
            Write-Log "    ✅ SHA256 OK (échantillon 50/$($srcFiles.Count))"
        }
    }

    # Suppression
    Write-Log "    🗑️  SUPPRESSION..."
    try {
        Remove-Item -Path $SourcePath -Recurse -Force -ErrorAction Stop
        Write-Log "    ✅ SUPPRIMÉ : $SourcePath ($sizeMB MB)"
        return @{Result="DELETED"; Deleted=$true; SizeMB=$sizeMB}
    } catch {
        Write-Log "    ❌ ERREUR : $($_.Exception.Message)"
        return @{Result="DELETE_ERROR"; Deleted=$false; SizeMB=$sizeMB}
    }
}

# === DÉBUT ===
Write-Log "=== SUPPRESSION FINAUX - DÉBUT $(Get-Date) ==="

$items = @(
    @{Source="$downloadsPath\TSO.v4.2.5 FM26 - WIN"; Dest="D:\Jeux\FM26\TSO.v4.2.5_FM26_WIN"; Label="TSO.v4.2.5 FM26 - WIN"},
    @{Source="$downloadsPath\FM26 Transfers & Data Update Final Pack (TheNotoriousPr0 & FMTU).zip"; Dest="D:\Jeux\FM26\FM26_Transfers_Final_Pack.zip"; Label="FM26 Transfers Final Pack.zip"; IsFile=$true},
    @{Source="$downloadsPath\FM26NEW.zip"; Dest="D:\Jeux\FM26\FM26NEW.zip"; Label="FM26NEW.zip"; IsFile=$true}
)

$results = @()
$totalDeleted = 0
$totalSizeFreed = 0

foreach ($item in $items) {
    $isFile = $item.IsFile -eq $true
    $result = Verify-And-Delete -SourcePath $item.Source -DestPath $item.Dest -Label $item.Label -IsFile $isFile
    $result.Label = $item.Label
    $results += $result

    if ($result.Deleted) {
        $totalDeleted++
        $totalSizeFreed += $result.SizeMB
    }
}

# === RÉSUMÉ ===
Write-Log ""
Write-Log "=== RÉSUMÉ ==="
foreach ($r in $results) {
    $status = switch ($r.Result) {
        "DELETED" { "✅" }
        "MISSING" { "⚠️" }
        default { "❌" }
    }
    Write-Log "$status $($r.Label) : $($r.Result) $([math]::Round($r.SizeMB,2)) MB"
}
Write-Log ""
Write-Log "Total supprimés : $totalDeleted / $($results.Count)"
Write-Log "Espace libéré   : $([math]::Round($totalSizeFreed,2)) MB ($([math]::Round($totalSizeFreed/1024,2)) GB)"
Write-Log "=== FIN $(Get-Date) ==="