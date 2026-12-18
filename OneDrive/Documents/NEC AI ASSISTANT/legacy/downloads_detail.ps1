$downloadsPath = "C:\Users\cedri\Downloads"
if (Test-Path $downloadsPath) {
    $dirs = Get-ChildItem -Path $downloadsPath -Directory -ErrorAction SilentlyContinue
    $results = @()
    foreach ($dir in $dirs) {
        try {
            $size = Get-ChildItem -Path $dir.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            if ($sizeGB -gt 0) {
                $results += [PSCustomObject]@{Name=$dir.Name; Path=$dir.FullName; SizeGB=$sizeGB}
            }
        } catch {}
    }
    $results | Sort-Object SizeGB -Descending | Select-Object -First 30 | Format-Table -AutoSize

    Write-Output "=== Files in Downloads root ==="
    $files = Get-ChildItem -Path $downloadsPath -File -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 30
    $files | ForEach-Object {
        $sizeMB = [math]::Round($_.Length / 1MB, 2)
        Write-Output "$($_.Name) : $sizeMB MB"
    }
}