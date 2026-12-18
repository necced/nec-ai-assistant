$targets = @(
    'D:\Jeux\Installateurs',
    'D:\Vidéo\Films_Series'
)

Write-Host "=== VÉRIFICATION PHASE 1 (emplacements réels) ==="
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

# Vérifier aussi Jeux\FM26 pour l'ISO Pro Cycling
$fm26 = 'D:\Jeux\FM26'
if (Test-Path $fm26) {
    $files = Get-ChildItem $fm26 -Recurse -File
    $count = $files.Count
    $size = [math]::Round(($files | Measure-Object Length -Sum).Sum/1GB,2)
    Write-Host "✅ $fm26 : $count fichiers, $size GB"
}