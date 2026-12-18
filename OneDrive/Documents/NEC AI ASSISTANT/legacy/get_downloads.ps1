$downloads = "C:\Users\cedri\Downloads"
$results = @()

if (Test-Path $downloads) {
    $items = Get-ChildItem $downloads -ErrorAction SilentlyContinue -Force

    foreach ($item in $items) {
        try {
            if ($item.PSIsContainer) {
                $files = Get-ChildItem $item.FullName -Recurse -ErrorAction SilentlyContinue -Force -File
                $size = ($files | Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum
            } else {
                $size = $item.Length
            }
            $results += [PSCustomObject]@{
                Name = $item.Name
                Path = $item.FullName
                SizeGB = '{0:N2}' -f ($size/1GB)
                SizeBytes = $size
                Type = if ($item.PSIsContainer) { "Directory" } else { "File" }
            }
        } catch {
            $results += [PSCustomObject]@{
                Name = $item.Name
                Path = $item.FullName
                SizeGB = "Error"
                SizeBytes = 0
                Type = "Error"
            }
        }
    }

    $results | Sort-Object SizeBytes -Descending | Select-Object -First 30 | ConvertTo-Json
} else {
    "Downloads not found" | ConvertTo-Json
}