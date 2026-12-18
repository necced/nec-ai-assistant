$path = "C:\"
$results = Get-ChildItem -Path $path -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $size = 0
    $count = 0
    try {
        $items = Get-ChildItem -Path $_.FullName -Recurse -ErrorAction SilentlyContinue -Force
        $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $count = $items.Count
    } catch {}
    [PSCustomObject]@{
        Path = $_.FullName
        Name = $_.Name
        "Size(GB)" = '{0:N2}' -f ($size/1GB)
        "Size(MB)" = '{0:N2}' -f ($size/1MB)
        Items = $count
    }
} | Sort-Object {[double]($_.'Size(GB)')} -Descending | Select-Object -First 20

$results | Format-Table -AutoSize