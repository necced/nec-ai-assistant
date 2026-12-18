$tempPaths = @(
    $env:TEMP,
    $env:TMP,
    "C:\Windows\Temp",
    "C:\Temp",
    "C:\Users\cedri\AppData\Local\Temp"
)

Write-Output "=== Temp Folders ==="
foreach ($path in $tempPaths) {
    if (Test-Path $path) {
        try {
            $size = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            $count = (Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue).Count
            Write-Output "$path : $sizeGB GB ($count items)"
        } catch {
            Write-Output "$path : Error - $_"
        }
    } else {
        Write-Output "$path : Not found"
    }
}

Write-Output ""
Write-Output "=== ProgramData ==="
$progData = "C:\ProgramData"
if (Test-Path $progData) {
    $dirs = Get-ChildItem -Path $progData -Directory -ErrorAction SilentlyContinue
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
    $results | Sort-Object SizeGB -Descending | Select-Object -First 20 | Format-Table -AutoSize
}