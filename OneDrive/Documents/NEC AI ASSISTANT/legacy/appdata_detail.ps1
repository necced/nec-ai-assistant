$appDataPath = "C:\Users\cedri\AppData"
$subFolders = @("Local", "Roaming", "LocalLow")

$results = @()
foreach ($folder in $subFolders) {
    $fullPath = Join-Path $appDataPath $folder
    if (Test-Path $fullPath) {
        try {
            $size = Get-ChildItem -Path $fullPath -Recurse -Depth 1 -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            $results += [PSCustomObject]@{Folder=$folder; Path=$fullPath; SizeGB=$sizeGB}
        } catch {
            $results += [PSCustomObject]@{Folder=$folder; Path=$fullPath; SizeGB="Error: $_"}
        }
    }
}

$results | Sort-Object {[double]($_.SizeGB -replace '[^\d.]','')} -Descending | Format-Table -AutoSize

Write-Output "=== AppData\Local Top 20 ==="
$localPath = "C:\Users\cedri\AppData\Local"
if (Test-Path $localPath) {
    $dirs = Get-ChildItem -Path $localPath -Directory -ErrorAction SilentlyContinue
    $localResults = @()
    foreach ($dir in $dirs) {
        try {
            $size = Get-ChildItem -Path $dir.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            if ($sizeGB -gt 0) {
                $localResults += [PSCustomObject]@{Name=$dir.Name; Path=$dir.FullName; SizeGB=$sizeGB}
            }
        } catch {}
    }
    $localResults | Sort-Object SizeGB -Descending | Select-Object -First 20 | Format-Table -AutoSize
}

Write-Output "=== AppData\Roaming Top 20 ==="
$roamingPath = "C:\Users\cedri\AppData\Roaming"
if (Test-Path $roamingPath) {
    $dirs = Get-ChildItem -Path $roamingPath -Directory -ErrorAction SilentlyContinue
    $roamingResults = @()
    foreach ($dir in $dirs) {
        try {
            $size = Get-ChildItem -Path $dir.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            if ($sizeGB -gt 0) {
                $roamingResults += [PSCustomObject]@{Name=$dir.Name; Path=$dir.FullName; SizeGB=$sizeGB}
            }
        } catch {}
    }
    $roamingResults | Sort-Object SizeGB -Descending | Select-Object -First 20 | Format-Table -AutoSize
}