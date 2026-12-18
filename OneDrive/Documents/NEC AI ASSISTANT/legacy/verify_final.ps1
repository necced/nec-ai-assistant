$targets = @(
    'D:\Archives\ISOs',
    'D:\Archives\Generales',
    'D:\Archives\Techniques',
    'D:\Archives\Backups',
    'D:\Documents\Divers',
    'D:\Logiciels\Installateurs',
    'D:\Logiciels\HP_Drivers',
    'D:\Vidéo\Downloads',
    'D:\Jeux\FM26'
)

Write-Host "=== VÉRIFICATION CIBLES D: ==="
foreach ($t in $targets) {
    if (Test-Path $t) {
        $files = Get-ChildItem $t -Recurse -File
        $count = $files.Count
        $size = [math]::Round(($files | Measure-Object Length -Sum).Sum/1GB,2)
        Write-Host "✅ $t : $count fichiers, $size GB"
    } else {
        Write-Host "❌ $t : MANQUANT"
    }
}

Write-Host ""
Write-Host "=== VÉRIFICATION SOURCES C: (doivent être ABSENTES) ==="
$sources = @(
    'C:\Users\cedri\Downloads\01_Archives',
    'C:\Users\cedri\Downloads\02_Installateurs',
    'C:\Users\cedri\Downloads\03_Documents',
    'C:\Users\cedri\Downloads\07_Fichiers-Techniques',
    'C:\Users\cedri\Downloads\08_FM26',
    'C:\Users\cedri\Downloads\09_Backups',
    'C:\Users\cedri\Downloads\HP Downloads',
    'C:\Users\cedri\Downloads\FM26_BepInEx_Compare',
    'C:\Users\cedri\Downloads\FM26_Cam_Mod_Temp',
    'C:\Users\cedri\Downloads\FM26_Commentary_Docs',
    'C:\Users\cedri\Downloads\FM26_Commentary_Install',
    'C:\Users\cedri\Downloads\fm26-essential-views',
    'C:\Users\cedri\Downloads\TSO.v4.2.5 FM26 - WIN',
    'C:\Users\cedri\Downloads\FM26 Transfers & Data Update Final Pack (TheNotoriousPr0 & FMTU).zip',
    'C:\Users\cedri\Downloads\FM26NEW.zip'
)

$allGone = $true
foreach ($s in $sources) {
    if (Test-Path $s) {
        Write-Host "❌ $s : ENCORE PRÉSENT"
        $allGone = $false
    } else {
        Write-Host "✅ $s : ABSENT (supprimé)"
    }
}

if ($allGone) {
    Write-Host ""
    Write-Host "✅ TOUTES LES SOURCES SUPPRIMÉES CONFORMÉMENT"
}