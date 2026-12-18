# CRÉATION ARBORESCENCE D: - Phase B préparation
# Ne supprime/écrase rien, crée seulement les dossiers manquants

$targets = @(
    "D:\Archives\Backups",
    "D:\Archives\Techniques",
    "D:\Archives\Installateurs",
    "D:\Documents\Perso",
    "D:\Documents\Professionnel\Comptabilité",
    "D:\Documents\Professionnel\Projets",
    "D:\Documents\Professionnel\Formation",
    "D:\Vidéo\Films_Series",
    "D:\Vidéo\Projets",
    "D:\Vidéo\Sauvegardes_13C",
    "D:\Jeux\Installateurs",
    "D:\Jeux\Saves",
    "D:\Jeux\Mods_Skins",
    "D:\Logiciels\Installateurs",
    "D:\Logiciels\Drivers\HP",
    "D:\Logiciels\ISOs_Systeme",
    "D:\Logiciels\Portables",
    "D:\Projets_Informatiques",
    "D:\Temp"
)

Write-Host "=== CRÉATION ARBORESCENCE D: ===" -ForegroundColor Cyan
$created = 0
$existing = 0
foreach ($path in $targets) {
    if (-not (Test-Path $path)) {
        try {
            New-Item -ItemType Directory -Path $path -Force | Out-Null
            Write-Host "✅ CRÉÉ : $path" -ForegroundColor Green
            $created++
        } catch {
            Write-Host "❌ ÉCHEC : $path - $($_.Exception.Message)" -ForegroundColor Red
        }
    } else {
        Write-Host "ℹ️  EXISTE : $path" -ForegroundColor Yellow
        $existing++
    }
}
Write-Host "`nTotal : $created créés, $existing existants" -ForegroundColor Cyan