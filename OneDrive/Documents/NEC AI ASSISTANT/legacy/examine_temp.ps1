# EXAMEN DOSSIERS TEMP - Phase A (LECTURE SEULE)
Write-Host "=== EXAMEN C:\Temp ===" -ForegroundColor Cyan
if (Test-Path "C:\Temp") {
    $items = Get-ChildItem -Path "C:\Temp" -Force -ErrorAction SilentlyContinue
    $count = $items.Count
    $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
    Write-Host "Total : $count éléments, $('{0:N2}' -f ($size/1GB)) Go ($('{0:N0}' -f ($size/1MB)) Mo)"

    # Top 20 par taille
    $top = $items | Sort-Object Length -Descending | Select-Object -First 20 Name, Length, LastWriteTime, @{Name="Size(MB)";Expression={"{0:N2}" -f ($_.Length/1MB)}}, @{Name="Size(GB)";Expression={"{0:N2}" -f ($_.Length/1GB)}}
    $top | Format-Table -AutoSize

    # Par extension
    $byExt = $items | Group-Object Extension | ForEach-Object {
        $sum = ($_.Group | Measure-Object -Property Length -Sum).Sum
        [PSCustomObject]@{Name=$_.Name; Count=$_.Count; "TotalSize(GB)"="{0:N2}" -f ($sum/1GB)}
    } | Sort-Object {[double]($_.TotalSize(GB))} -Descending
    Write-Host "`nPar extension :"
    $byExt | Format-Table -AutoSize

    # Fichiers verrouillés (test accès écriture)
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
    Write-Host "Total : $count éléments, $('{0:N2}' -f ($size/1GB)) Go ($('{0:N0}' -f ($size/1MB)) Mo)"

    # Top 20
    $top = $items | Sort-Object Length -Descending | Select-Object -First 20 Name, Length, LastWriteTime, @{Name="Size(MB)";Expression={"{0:N2}" -f ($_.Length/1MB)}}
    $top | Format-Table -AutoSize

    # Par extension
    $byExt = $items | Group-Object Extension | ForEach-Object {
        $sum = ($_.Group | Measure-Object -Property Length -Sum).Sum
        [PSCustomObject]@{Name=$_.Name; Count=$_.Count; "TotalSize(GB)"="{0:N2}" -f ($sum/1GB)}
    } | Sort-Object {[double]($_.TotalSize(GB))} -Descending | Select-Object -First 15
    Write-Host "`nPar extension (Top 15) :"
    $byExt | Format-Table -AutoSize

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
    Write-Host "Total : $count éléments, $('{0:N2}' -f ($size/1GB)) Go"
    if ($count -gt 0) {
        $items | Sort-Object Length -Descending | Select-Object -First 10 Name, Length, @{Name="Size(MB)";Expression={"{0:N2}" -f ($_.Length/1MB)}} | Format-Table -AutoSize
    }
}