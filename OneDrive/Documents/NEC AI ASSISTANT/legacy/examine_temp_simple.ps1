# EXAMEN DOSSIERS TEMP - Version simplifiée

function Get-SizeStr($bytes) {
    if ($bytes -gt 1GB) { return "{0:N2} Go" -f ($bytes/1GB) }
    if ($bytes -gt 1MB) { return "{0:N2} Mo" -f ($bytes/1MB) }
    return "{0:N2} Ko" -f ($bytes/1KB)
}

Write-Host "=== EXAMEN C:\Temp ===" -ForegroundColor Cyan
if (Test-Path "C:\Temp") {
    $items = Get-ChildItem -Path "C:\Temp" -Force -ErrorAction SilentlyContinue
    $count = $items.Count
    $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    Write-Host "Total : $count éléments, $(Get-SizeStr $size)"

    # Top 20 par taille
    $top = $items | Sort-Object Length -Descending | Select-Object -First 20
    $top | ForEach-Object { Write-Host "  $($_.Name) - $(Get-SizeStr $_.Length) - $($_.LastWriteTime)" }

    # Par extension
    $byExt = @{}
    foreach ($f in $items) {
        $ext = if ($f.Extension) { $f.Extension } else { "(sans extension)" }
        if (-not $byExt.ContainsKey($ext)) { $byExt[$ext] = @{Count=0; Size=0} }
        $byExt[$ext].Count++
        $byExt[$ext].Size += $f.Length
    }
    $sortedExt = $byExt.GetEnumerator() | Sort-Object {$_.Value.Size} -Descending
    Write-Host "`nPar extension :"
    foreach ($e in $sortedExt) {
        Write-Host "  $($e.Key) : $($e.Value.Count) fichiers, $(Get-SizeStr $e.Value.Size)"
    }

    # Fichiers verrouillés (échantillon 50)
    Write-Host "`nTest fichiers verrouillés (échantillon 50) :"
    $locked = 0
    $sample = $items | Select-Object -First 50
    foreach ($f in $sample) {
        try {
            $stream = [System.IO.File]::Open($f.FullName, 'OpenOrCreate', 'ReadWrite', 'None')
            $stream.Close()
        } catch {
            $locked++
            Write-Host "  🔒 VERROUILLÉ : $($f.Name)"
        }
    }
    Write-Host "Verrouillés dans l'échantillon : $locked / 50"
} else {
    Write-Host "C:\Temp n'existe pas"
}

Write-Host "`n=== EXAMEN %TEMP% (User) ===" -ForegroundColor Cyan
$userTemp = $env:TEMP
if (Test-Path $userTemp) {
    $items = Get-ChildItem -Path $userTemp -Force -ErrorAction SilentlyContinue
    $count = $items.Count
    $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    Write-Host "Total : $count éléments, $(Get-SizeStr $size)"

    # Top 20
    $top = $items | Sort-Object Length -Descending | Select-Object -First 20
    $top | ForEach-Object { Write-Host "  $($_.Name) - $(Get-SizeStr $_.Length) - $($_.LastWriteTime)" }

    # Par extension
    $byExt = @{}
    foreach ($f in $items) {
        $ext = if ($f.Extension) { $f.Extension } else { "(sans extension)" }
        if (-not $byExt.ContainsKey($ext)) { $byExt[$ext] = @{Count=0; Size=0} }
        $byExt[$ext].Count++
        $byExt[$ext].Size += $f.Length
    }
    $sortedExt = $byExt.GetEnumerator() | Sort-Object {$_.Value.Size} -Descending | Select-Object -First 15
    Write-Host "`nPar extension (Top 15) :"
    foreach ($e in $sortedExt) {
        Write-Host "  $($e.Key) : $($e.Value.Count) fichiers, $(Get-SizeStr $e.Value.Size)"
    }

    # Fichiers verrouillés
    Write-Host "`nTest fichiers verrouillés (échantillon 50) :"
    $locked = 0
    $sample = $items | Select-Object -First 50
    foreach ($f in $sample) {
        try {
            $stream = [System.IO.File]::Open($f.FullName, 'OpenOrCreate', 'ReadWrite', 'None')
            $stream.Close()
        } catch {
            $locked++
            Write-Host "  🔒 VERROUILLÉ : $($f.Name)"
        }
    }
    Write-Host "Verrouillés dans l'échantillon : $locked / 50"
}

Write-Host "`n=== EXAMEN C:\Windows\Temp ===" -ForegroundColor Cyan
if (Test-Path "C:\Windows\Temp") {
    $items = Get-ChildItem -Path "C:\Windows\Temp" -Force -ErrorAction SilentlyContinue
    $count = $items.Count
    $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    Write-Host "Total : $count éléments, $(Get-SizeStr $size)"
    if ($count -gt 0) {
        $items | Sort-Object Length -Descending | Select-Object -First 10 | ForEach-Object {
            Write-Host "  $($_.Name) - $(Get-SizeStr $_.Length)"
        }
    }
}