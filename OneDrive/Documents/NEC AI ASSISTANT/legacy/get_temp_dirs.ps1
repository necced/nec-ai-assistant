$tempDirs = @(
    "C:\Temp",
    "C:\Windows\Temp",
    $env:TEMP,
    "C:\Users\cedri\AppData\Local\Temp"
)

$results = @()

foreach ($dir in $tempDirs) {
    if (Test-Path $dir) {
        try {
            $files = Get-ChildItem $dir -Recurse -ErrorAction SilentlyContinue -Force -File
            $size = ($files | Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum
            $count = ($files | Measure-Object).Count
            $results += [PSCustomObject]@{
                Path = $dir
                SizeGB = '{0:N2}' -f ($size/1GB)
                SizeBytes = $size
                FileCount = $count
            }
        } catch {
            $results += [PSCustomObject]@{
                Path = $dir
                SizeGB = "Error"
                SizeBytes = 0
                FileCount = 0
            }
        }
    } else {
        $results += [PSCustomObject]@{
            Path = $dir
            SizeGB = "Not Found"
            SizeBytes = 0
            FileCount = 0
        }
    }
}

$results | Sort-Object SizeBytes -Descending | ConvertTo-Json