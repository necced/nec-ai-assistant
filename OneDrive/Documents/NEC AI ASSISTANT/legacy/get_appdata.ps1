$appData = "C:\Users\cedri\AppData"
if (Test-Path $appData) {
    $items = Get-ChildItem $appData -ErrorAction SilentlyContinue -Force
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

    $results | Sort-Object SizeBytes -Descending | ConvertTo-Json
} else {
    "AppData not found" | ConvertTo-Json
}