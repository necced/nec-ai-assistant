$onedrivePath = "C:\Users\cedri\OneDrive"
if (Test-Path $onedrivePath) {
    $dirs = Get-ChildItem -Path $onedrivePath -Directory -ErrorAction SilentlyContinue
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
}