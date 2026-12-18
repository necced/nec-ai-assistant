# PHASE B - COPIE DOWNLOADS → D: (ÉTAPE 1: ISOs JEUX + VIDÉOS)
# Copie + vérification intégrité (taille, count, SHA256 gros fichiers)
# NE SUPPRIME PAS LA SOURCE

$src = "C:\Users\cedri\Downloads"
$logFile = "C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT\phase_b_log.txt"
"=== PHASE B - DÉBUT $(Get-Date) ===" | Out-File $logFile -Encoding UTF8

function Log($msg) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $msg"
    Write-Host $line
    $line | Out-File $logFile -Encoding UTF8 -Append
}

function Get-FileHashSafe($path) {
    try {
        return (Get-FileHash -Path $path -Algorithm SHA256).Hash
    } catch { return "ERREUR" }
}

function Copy-Verify($srcPath, $dstPath, $description) {
    Log ">>> COPIE : $description"
    Log "    Source : $srcPath"
    Log "    Cible  : $dstPath"

    if (-not (Test-Path $srcPath)) {
        Log "    ❌ SOURCE MANQUANTE"
        return $false
    }

    # Créer dossier cible
    $dstDir = Split-Path $dstPath -Parent
    if (-not (Test-Path $dstDir)) {
        New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
    }

    # Infos source
    $srcItems = Get-ChildItem -Path $srcPath -Recurse -Force -ErrorAction SilentlyContinue
    $srcCount = $srcItems.Count
    $srcSize = ($srcItems | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    Log "    Source : $srcCount éléments, {0:N2} Go" -f ($srcSize/1GB)

    # Copie
    try {
        Copy-Item -Path $srcPath -Destination $dstPath -Recurse -Force -ErrorAction Stop
        Log "    ✅ Copie terminée"
    } catch {
        Log "    ❌ ÉCHEC COPIE : $($_.Exception.Message)"
        return $false
    }

    # Vérification
    $dstItems = Get-ChildItem -Path $dstPath -Recurse -Force -ErrorAction SilentlyContinue
    $dstCount = $dstItems.Count
    $dstSize = ($dstItems | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    Log "    Cible  : $dstCount éléments, {0:N2} Go" -f ($dstSize/1GB)

    $sizeMatch = [math]::Abs($srcSize - $dstSize) -lt 1024  # tolérance 1 Ko
    $countMatch = $srcCount -eq $dstCount

    if ($sizeMatch -and $countMatch) {
        Log "    ✅ VÉRIFICATION TAILLE/COUNT : OK"
    } else {
        Log "    ⚠️  ÉCART : Taille source={0:N2} Go cible={1:N2} Go | Count source=$srcCount cible=$dstCount" -f ($srcSize/1GB), ($dstSize/1GB)
    }

    # SHA256 pour gros fichiers (>100 Mo)
    $bigFiles = $srcItems | Where-Object {$_.Length -gt 100MB}
    foreach ($f in $bigFiles) {
        $relPath = $f.FullName.Substring($srcPath.Length + 1)
        $dstFile = Join-Path $dstPath $relPath
        if (Test-Path $dstFile) {
            $hashSrc = Get-FileHashSafe $f.FullName
            $hashDst = Get-FileHashSafe $dstFile
            if ($hashSrc -eq $hashDst) {
                Log "    ✅ SHA256 OK : $($f.Name)"
            } else {
                Log "    ❌ SHA256 DIFFÈRE : $($f.Name)"
            }
        }
    }

    return $true
}

# === COPIES PRIORITAIRES ===

# 1. ISOs Jeux (Pro Cycling Manager 13 GB + Sage 2 GB)
Copy-Verify "$src\Pro.Cycling.Manager.2024-SKIDROW" "D:\Jeux\Installateurs\Pro.Cycling.Manager.2024-SKIDROW" "ISO Pro Cycling Manager 2024"
Copy-Verify "$src\07_Fichiers-Techniques\ISO\sage100-8.01.iso" "D:\Archives\Techniques\sage100-8.01.iso" "ISO Sage 100"

# 2. Vidéos racine (7 films ~9 GB)
$videoFiles = @(
    "The.Odyssey.2026.Multi.Vfq.BDRIP.mp4",
    "How.To.Rob.A.Bank.2026.Proper.Multi.Vf2.WEBRIP.mp4",
    "Practical.Magic.2.2026.Multi.Vf2.WEBRIP.mp4",
    "Tombe.Du.Ciel.2026.French.WEBRIP.mp4",
    "Tony.2026.Multi.Ca.WEBRIP.mp4",
    "Miss.Mermaid.2026.French.WEBRIP.mp4",
    "La.Bataille.De.Gaulle.2026.FRENCH.WEBRip.x264.mp4"
)
foreach ($vf in $videoFiles) {
    $srcFile = "$src\$vf"
    $dstFile = "D:\Vidéo\Films_Series\$vf"
    if (Test-Path $srcFile) {
        Copy-Verify $srcFile $dstFile "Vidéo : $vf"
    } else {
        Log "    ⚠️  MANQUANT : $vf"
    }
}

# 3. FM23 Basic Sound Pack
Copy-Verify "$src\FM23 Basic Sound Pack.rar" "D:\Jeux\Mods_Skins\FM23 Basic Sound Pack.rar" "Mod FM23 Sound Pack"

Log "`n=== PHASE B ÉTAPE 1 TERMINÉE $(Get-Date) ==="