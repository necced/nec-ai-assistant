$appDataLocal = "C:\Users\cedri\AppData\Local"
$results = @()

if (Test-Path $appDataLocal) {
    $items = Get-ChildItem $appDataLocal -ErrorAction SilentlyContinue -Force

    foreach ($item in $items) {
        try {
            $files = Get-ChildItem $item.FullName -Recurse -ErrorAction SilentlyContinue -Force -File
            $size = ($files | Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum
            $results += [PSCustomObject]@{
                Name = $item.Name
                Path = $item.FullName
                SizeGB = '{0:N2}' -f ($size/1GB)
                SizeBytes = $size
            }
        } catch {
            $results += [PSCustomObject]@{
                Name = $item.Name
                Path = $item.FullName
                SizeGB = "Error"
                SizeBytes = 0
            }
        }
    }

    $results | Sort-Object SizeBytes -Descending | Select-Object -First 30 | ConvertTo-Json
} else {
    "AppData\Local not found" | ConvertTo-Json
}