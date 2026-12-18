$paths = @()
if (Test-Path "D:\") {
    $dirs = Get-ChildItem -Path "D:\" -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    $paths += $dirs
    $paths += "D:\Temp"
    $paths += "D:\Windows\Temp"
}

$results = @()
foreach ($path in $paths) {
    if (Test-Path $path) {
        try {
            $size = Get-ChildItem -Path $path -Recurse -Depth 1 -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            $results += [PSCustomObject]@{Path=$path; SizeGB=$sizeGB}
        } catch {
            $results += [PSCustomObject]@{Path=$path; SizeGB="Error: $_"}
        }
    }
}

$results | Sort-Object {[double]($_.SizeGB -replace '[^\d.]','')} -Descending | Select-Object -First 20 | Format-Table -AutoSize