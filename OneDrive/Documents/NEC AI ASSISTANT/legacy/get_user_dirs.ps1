$items = Get-ChildItem C:\Users -ErrorAction SilentlyContinue
$results = @()

foreach ($item in $items) {
    $size = (Get-ChildItem $item.FullName -Recurse -ErrorAction SilentlyContinue -Force | Measure-Object Length -Sum).Sum
    $results += [PSCustomObject]@{
        Name = $item.Name
        Path = $item.FullName
        SizeGB = '{0:N2}' -f ($size/1GB)
        SizeBytes = $size
    }
}

$results | Sort-Object SizeBytes -Descending | Select-Object -First 15 | ConvertTo-Json