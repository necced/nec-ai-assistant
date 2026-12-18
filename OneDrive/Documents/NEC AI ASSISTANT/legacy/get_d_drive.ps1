# Get D: drive structure
$dRoot = "D:\"
if (Test-Path $dRoot) {
    $items = Get-ChildItem $dRoot -ErrorAction SilentlyContinue -Force
    $results = @()

    foreach ($item in $items) {
        $size = (Get-ChildItem $item.FullName -Recurse -ErrorAction SilentlyContinue -Force | Measure-Object Length -Sum).Sum
        $results += [PSCustomObject]@{
            Name = $item.Name
            Path = $item.FullName
            SizeGB = '{0:N2}' -f ($size/1GB)
            SizeBytes = $size
            Type = if ($item.PSIsContainer) { "Directory" } else { "File" }
        }
    }

    $results | Sort-Object SizeBytes -Descending | ConvertTo-Json
} else {
    "D: drive not accessible" | ConvertTo-Json
}