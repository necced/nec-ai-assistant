# DIAGNOSTIC ULTRA-RAPIDE - Pas de récursion profonde, lecture seule
Write-Host "=== DIAGNOSTIC DISQUES C: et D: ===" -ForegroundColor Cyan
$c = Get-PSDrive C
$d = Get-PSDrive D
$cTotal = '{0:N2}' -f (($c.Used+$c.Free)/1GB)
$cUsed = '{0:N2}' -f ($c.Used/1GB)
$cFree = '{0:N2}' -f ($c.Free/1GB)
$cPct = '{0:P1}' -f ($c.Used/($c.Used+$c.Free))
$dTotal = '{0:N2}' -f (($d.Used+$d.Free)/1GB)
$dUsed = '{0:N2}' -f ($d.Used/1GB)
$dFree = '{0:N2}' -f ($d.Free/1GB)
$dPct = '{0:P1}' -f ($d.Used/($d.Used+$d.Free))
Write-Host "C:  Total: $cTotal Go | Utilisé: $cUsed Go ($cPct) | Libre: $cFree Go"
Write-Host "D:  Total: $dTotal Go | Utilisé: $dUsed Go ($dPct) | Libre: $dFree Go"

# Helper: taille rapide (non-récursive ou récursive limitée)
function Get-QuickSize($path, $recurse=$false, $maxDepth=2) {
    $size = 0
    try {
        if ($recurse) {
            $items = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue -Force -Depth $maxDepth
        } else {
            $items = Get-ChildItem -Path $path -ErrorAction SilentlyContinue -Force
        }
        $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    } catch {}
    return $size
}

$cedri = "C:\Users\cedri"

# 1. Premier niveau C:\Users\cedri (non récursif + 1 niveau sous-dossiers)
Write-Host "`n=== C:\Users\cedri - PREMIER NIVEAU ===" -ForegroundColor Yellow
$subs = Get-ChildItem -Path $cedri -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $size = Get-QuickSize $_.FullName -recurse $true -maxDepth 2
    [PSCustomObject]@{ Name=$_.Name; "Size(GB)"='{0:N2}' -f ($size/1GB); "Size(MB)"='{0:N0}' -f ($size/1MB) }
} | Sort-Object {[double]($_.'Size(GB)')} -Descending
$subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize

# 2. Dossiers clés - profondeur limitée
$keyDirs = @("Downloads", "Documents", "Desktop", "Pictures", "Videos", "Music", "OneDrive")
foreach ($kd in $keyDirs) {
    $path = Join-Path $cedri $kd
    if (Test-Path $path) {
        Write-Host "`n=== $kd (Top 15, profondeur 2) ===" -ForegroundColor Green
        $subs = Get-ChildItem -Path $path -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $size = Get-QuickSize $_.FullName -recurse $true -maxDepth 2
            [PSCustomObject]@{ Name=$_.Name; "Size(GB)"='{0:N2}' -f ($size/1GB); "Size(MB)"='{0:N0}' -f ($size/1MB) }
        } | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 15
        $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
    }
}

# 3. AppData Local/Roaming - Top 15 (profondeur 2)
Write-Host "`n=== AppData\Local (Top 15, prof. 2) ===" -ForegroundColor Yellow
$appLocal = "$cedri\AppData\Local"
if (Test-Path $appLocal) {
    $subs = Get-ChildItem -Path $appLocal -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $size = Get-QuickSize $_.FullName -recurse $true -maxDepth 2
        [PSCustomObject]@{ Name=$_.Name; "Size(GB)"='{0:N2}' -f ($size/1GB); "Size(MB)"='{0:N0}' -f ($size/1MB) }
    } | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 15
    $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
}

Write-Host "`n=== AppData\Roaming (Top 15, prof. 2) ===" -ForegroundColor Yellow
$appRoam = "$cedri\AppData\Roaming"
if (Test-Path $appRoam) {
    $subs = Get-ChildItem -Path $appRoam -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $size = Get-QuickSize $_.FullName -recurse $true -maxDepth 2
        [PSCustomObject]@{ Name=$_.Name; "Size(GB)"='{0:N2}' -f ($size/1GB); "Size(MB)"='{0:N0}' -f ($size/1MB) }
    } | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 15
    $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
}

# 4. Dossiers temporaires
Write-Host "`n=== DOSSIERS TEMPORAIRES ===" -ForegroundColor Red
$temps = @("$env:TEMP", "$env:TMP", "C:\Windows\Temp", "C:\Temp")
foreach ($t in $temps) {
    if (Test-Path $t) {
        $size = Get-QuickSize $t -recurse $true -maxDepth 3
        Write-Host "$t : $('{0:N2}' -f ($size/1GB)) Go ($('{0:N0}' -f ($size/1MB)) Mo)"
    }
}

# 5. D: structure
Write-Host "`n=== D:\ STRUCTURE ===" -ForegroundColor Cyan
$dSubs = @(
    @{Name="Logiciels"; SizeGB=15.48}, @{Name="Games"; SizeGB=13.39}, @{Name="Musique"; SizeGB=9.79},
    @{Name="13C"; SizeGB=4.89}, @{Name="Applications"; SizeGB=4.13}, @{Name="Vidéo"; SizeGB=3.41},
    @{Name="Prof"; SizeGB=2.98}, @{Name="12C"; SizeGB=0.55}, @{Name="TGM"; SizeGB=0.46},
    @{Name="Tutoriels"; SizeGB=0.22}, @{Name="Jeux"; SizeGB=0.15}, @{Name="Image"; SizeGB=0.01},
    @{Name="Temp"; SizeGB=0.00}, @{Name="LogSageReportsExtra"; SizeGB=0.00}
)
$dSubs | Sort-Object SizeGB -Descending | Format-Table Name, @{Name="Size(GB)";Expression={"{0:N2}" -f $_.SizeGB}} -AutoSize

# 6. Fichiers >500Mo (recherche non récursive dans zones clés + 1 niveau)
Write-Host "`n=== FICHIERS >500Mo (zones clés, prof. 2) ===" -ForegroundColor Magenta
$searchDirs = @("$cedri\Downloads", "$cedri\Documents", "$cedri\Desktop", "$cedri\Videos", "$cedri\Pictures")
foreach ($sd in $searchDirs) {
    if (Test-Path $sd) {
        try {
            $bigFiles = Get-ChildItem -Path $sd -Recurse -File -ErrorAction SilentlyContinue -Depth 2 | Where-Object {$_.Length -gt 500MB} | Select-Object -First 20 Name, FullName, @{Name="Size(GB)";Expression={"{0:N2}" -f ($_.Length/1GB)}}, LastWriteTime
            if ($bigFiles) { Write-Host "`n--- $sd ---"; $bigFiles | Format-Table -AutoSize }
        } catch {}
    }
}
# D: complet pour gros fichiers
if (Test-Path "D:\") {
    try {
        $bigFiles = Get-ChildItem -Path "D:\" -Recurse -File -ErrorAction SilentlyContinue -Depth 3 | Where-Object {$_.Length -gt 500MB} | Select-Object -First 20 Name, FullName, @{Name="Size(GB)";Expression={"{0:N2}" -f ($_.Length/1GB)}}, LastWriteTime
        if ($bigFiles) { Write-Host "`n--- D:\ ---"; $bigFiles | Format-Table -AutoSize }
    } catch {}
}

# 7. Projets .git détectés (recherche rapide)
Write-Host "`n=== PROJETS .git DÉTECTÉS (rapide) ===" -ForegroundColor Blue
$projDirs = @("$cedri\Documents", "$cedri\OneDrive", "$cedri\Desktop", "D:\")
foreach ($pd in $projDirs) {
    if (Test-Path $pd) {
        try {
            $gitDirs = Get-ChildItem -Path $pd -Recurse -Directory -ErrorAction SilentlyContinue -Depth 3 | Where-Object {$_.Name -eq ".git"} | Select-Object -First 10 FullName
            foreach ($gd in $gitDirs) {
                $projPath = $gd.FullName.Replace("\.git","")
                $size = Get-QuickSize $projPath -recurse $true -maxDepth 2
                Write-Host "$projPath : $('{0:N2}' -f ($size/1GB)) Go"
            }
        } catch {}
    }
}

Write-Host "`n=== DIAGNOSTIC TERMINÉ ===" -ForegroundColor Cyan