# Analyze user directories and key folders
$targetDirs = @(
    "C:\Users\cedri"
    "C:\Users\Public"
    "C:\ProgramData"
    "C:\Windows\Temp"
    "C:\Temp"
    "D:\"
)

function Get-DirSize {
    param($path)
    $size = 0
    $count = 0
    try {
        $items = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue -Force
        $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $count = $items.Count
    } catch {}
    return @{Size=$size; Count=$count}
}

$results = @()
foreach ($dir in $targetDirs) {
    if (Test-Path $dir) {
        $info = Get-DirSize $dir
        $results += [PSCustomObject]@{
            Path = $dir
            "Size(GB)" = '{0:N2}' -f ($info.Size/1GB)
            "Size(MB)" = '{0:N2}' -f ($info.Size/1MB)
            Items = $info.Count
        }
    } else {
        $results += [PSCustomObject]@{
            Path = $dir
            "Size(GB)" = "N/A"
            "Size(MB)" = "N/A"
            Items = "NOT FOUND"
        }
    }
}

$results | Sort-Object {[double]($_.'Size(GB)')} -Descending | Format-Table -AutoSize

# Now analyze subdirectories of C:\Users\cedri
Write-Host "`n=== SOUS-DOSSIERS DE C:\Users\cedri ==="
$cedriSubs = Get-ChildItem -Path "C:\Users\cedri" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $info = Get-DirSize $_.FullName
    [PSCustomObject]@{
        Path = $_.FullName
        Name = $_.Name
        "Size(GB)" = '{0:N2}' -f ($info.Size/1GB)
        "Size(MB)" = '{0:N2}' -f ($info.Size/1MB)
        Items = $info.Count
    }
} | Sort-Object {[double]($_.'Size(GB)')} -Descending

$cedriSubs | Format-Table -AutoSize

# Analyze D:\ subdirectories
Write-Host "`n=== SOUS-DOSSIERS DE D:\ ==="
if (Test-Path "D:\") {
    $dSubs = Get-ChildItem -Path "D:\" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $info = Get-DirSize $_.FullName
        [PSCustomObject]@{
            Path = $_.FullName
            Name = $_.Name
            "Size(GB)" = '{0:N2}' -f ($info.Size/1GB)
            "Size(MB)" = '{0:N2}' -f ($info.Size/1MB)
            Items = $info.Count
        }
    } | Sort-Object {[double]($_.'Size(GB)')} -Descending
    $dSubs | Format-Table -AutoSize
}