# DIAGNOSTIC RAPIDE CIBLÉ - PowerShell natif, lecture seule
Write-Host "=== DIAGNOSTIC DISQUES C: et D: ===" -ForegroundColor Cyan

# 1. Espace disques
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

# 2. Analyse ciblée dossiers utilisateur (profondeur 1 uniquement, puis top dossiers)
Write-Host "`n=== C:\Users\cedri - PREMIER NIVEAU ===" -ForegroundColor Yellow
$cedri = "C:\Users\cedri"
if (Test-Path $cedri) {
    $subs = Get-ChildItem -Path $cedri -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $size = 0
        try {
            $items = Get-ChildItem -Path $_.FullName -ErrorAction SilentlyContinue -Force
            $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
            $subdirs = Get-ChildItem -Path $_.FullName -Directory -ErrorAction SilentlyContinue
            if ($subdirs.Count -le 20) {
                foreach ($sd in $subdirs) {
                    try {
                        $sdItems = Get-ChildItem -Path $sd.FullName -Recurse -ErrorAction SilentlyContinue -Force
                        $size += ($sdItems | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
                    } catch {}
                }
            }
        } catch {}
        [PSCustomObject]@{
            Name = $_.Name
            Path = $_.FullName
            "Size(GB)" = '{0:N2}' -f ($size/1GB)
            "Size(MB)" = '{0:N0}' -f ($size/1MB)
        }
    } | Sort-Object {[double]($_.'Size(GB)')} -Descending
    $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
}

# 3. Top dossiers dans Downloads, Documents, Desktop, Pictures, Videos
$keyDirs = @("Downloads", "Documents", "Desktop", "Pictures", "Videos", "Music", "OneDrive")
foreach ($kd in $keyDirs) {
    $path = Join-Path $cedri $kd
    if (Test-Path $path) {
        Write-Host "`n=== $kd (Top 15 dossiers) ===" -ForegroundColor Green
        $subs = Get-ChildItem -Path $path -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            $size = 0
            try {
                $items = Get-ChildItem -Path $_.FullName -Recurse -ErrorAction SilentlyContinue -Force
                $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
            } catch {}
            [PSCustomObject]@{
                Name = $_.Name
                Path = $_.FullName
                "Size(GB)" = '{0:N2}' -f ($size/1GB)
                "Size(MB)" = '{0:N0}' -f ($size/1MB)
            }
        } | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 15
        $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
    }
}

# 4. AppData (Local et Roaming) - premiers niveaux
Write-Host "`n=== AppData\Local (Top 15) ===" -ForegroundColor Yellow
$appLocal = "$cedri\AppData\Local"
if (Test-Path $appLocal) {
    $subs = Get-ChildItem -Path $appLocal -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $size = 0
        try {
            $items = Get-ChildItem -Path $_.FullName -Recurse -ErrorAction SilentlyContinue -Force
            $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        } catch {}
        [PSCustomObject]@{
            Name = $_.Name
            Path = $_.FullName
            "Size(GB)" = '{0:N2}' -f ($size/1GB)
            "Size(MB)" = '{0:N0}' -f ($size/1MB)
        }
    } | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 15
    $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
}

Write-Host "`n=== AppData\Roaming (Top 15) ===" -ForegroundColor Yellow
$appRoam = "$cedri\AppData\Roaming"
if (Test-Path $appRoam) {
    $subs = Get-ChildItem -Path $appRoam -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $size = 0
        try {
            $items = Get-ChildItem -Path $_.FullName -Recurse -ErrorAction SilentlyContinue -Force
            $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        } catch {}
        [PSCustomObject]@{
            Name = $_.Name
            Path = $_.FullName
            "Size(GB)" = '{0:N2}' -f ($size/1GB)
            "Size(MB)" = '{0:N0}' -f ($size/1MB)
        }
    } | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 15
    $subs | Select-Object Name, "Size(GB)", "Size(MB)" | Format-Table -AutoSize
}

# 5. Dossiers temporaires
Write-Host "`n=== DOSSIERS TEMPORAIRES ===" -ForegroundColor Red
$temps = @("$env:TEMP", "$env:TMP", "C:\Windows\Temp", "C:\Temp")
foreach ($t in $temps) {
    if (Test-Path $t) {
        $size = 0
        try {
            $items = Get-ChildItem -Path $t -Recurse -ErrorAction SilentlyContinue -Force
            $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        } catch {}
        Write-Host "$t : $('{0:N2}' -f ($size/1GB)) Go ($('{0:N0}' -f ($size/1MB)) Mo)"
    }
}

# 6. D: structure déjà connue
Write-Host "`n=== D:\ STRUCTURE (relevé précédent) ===" -ForegroundColor Cyan
$dSubs = @(
    @{Name="Logiciels"; SizeGB=15.48}, @{Name="Games"; SizeGB=13.39}, @{Name="Musique"; SizeGB=9.79},
    @{Name="13C"; SizeGB=4.89}, @{Name="Applications"; SizeGB=4.13}, @{Name="Vidéo"; SizeGB=3.41},
    @{Name="Prof"; SizeGB=2.98}, @{Name="12C"; SizeGB=0.55}, @{Name="TGM"; SizeGB=0.46},
    @{Name="Tutoriels"; SizeGB=0.22}, @{Name="Jeux"; SizeGB=0.15}, @{Name="Image"; SizeGB=0.01},
    @{Name="Temp"; SizeGB=0.00}, @{Name="LogSageReportsExtra"; SizeGB=0.00}
)
$dSubs | Sort-Object SizeGB -Descending | Format-Table Name, @{Name="Size(GB)";Expression={"{0:N2}" -f $_.SizeGB}} -AutoSize

# 7. Fichiers volumineux individuels (>500Mo) dans zones clés
Write-Host "`n=== FICHIERS >500Mo (zones clés) ===" -ForegroundColor Magenta
$searchDirs = @("$cedri\Downloads", "$cedri\Documents", "$cedri\Desktop", "$cedri\Videos", "$cedri\Pictures", "D:\")
foreach ($sd in $searchDirs) {
    if (Test-Path $sd) {
        try {
            $bigFiles = Get-ChildItem -Path $sd -Recurse -File -ErrorAction SilentlyContinue | Where-Object {$_.Length -gt 500MB} | Select-Object -First 20 Name, FullName, @{Name="Size(GB)";Expression={"{0:N2}" -f ($_.Length/1GB)}}, LastWriteTime
            if ($bigFiles) {
                Write-Host "`n--- $sd ---"
                $bigFiles | Format-Table -AutoSize
            }
        } catch {}
    }
}

# 8. Projets informatiques (détection .git, node_modules, venv)
Write-Host "`n=== PROJETS INFORMATIQUES DÉTECTÉS ===" -ForegroundColor Blue
$projDirs = @("$cedri\Documents", "$cedri\OneDrive", "$cedri\Desktop", "D:\")
foreach ($pd in $projDirs) {
    if (Test-Path $pd) {
        try {
            $gitDirs = Get-ChildItem -Path $pd -Recurse -Directory -ErrorAction SilentlyContinue | Where-Object {$_.Name -eq ".git"} | Select-Object -First 10 FullName
            foreach ($gd in $gitDirs) {
                $projPath = $gd.FullName.Replace("\.git","")
                $size = 0
                try { $items = Get-ChildItem -Path $projPath -Recurse -ErrorAction SilentlyContinue -Force; $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum } catch {}
                Write-Host "$projPath : $('{0:N2}' -f ($size/1GB)) Go"
            }
        } catch {}
    }
}

Write-Host "`n=== DIAGNOSTIC TERMINÉ ===" -ForegroundColor Cyan