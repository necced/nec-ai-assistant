# Find large archives on C:
$archiveExts = @("*.zip", "*.rar", "*.7z", "*.tar", "*.gz", "*.iso", "*.msi", "*.exe")
$archiveResults = @()

foreach ($ext in $archiveExts) {
    $files = Get-ChildItem -Path "C:\Users\cedri" -Recurse -ErrorAction SilentlyContinue -Force -Filter $ext -File
    foreach ($file in $files) {
        $archiveResults += [PSCustomObject]@{
            Name = $file.Name
            Path = $file.FullName
            SizeGB = '{0:N2}' -f ($file.Length/1GB)
            SizeBytes = $file.Length
            Extension = $file.Extension
        }
    }
}

$archiveResults | Sort-Object SizeBytes -Descending | Select-Object -First 30 | ConvertTo-Json