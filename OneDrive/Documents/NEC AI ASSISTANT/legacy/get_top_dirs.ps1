$paths = @(
    "C:\Users",
    "C:\Program Files",
    "C:\Program Files (x86)",
    "C:\Windows",
    "C:\ProgramData",
    "C:\Temp",
    "C:\PerfLogs",
    "C:\Recovery",
    "C:\System Volume Information",
    "C:\$Recycle.Bin"
)

$results = @()

foreach ($path in $paths) {
    if (Test-Path $path) {
        try {
            $size = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue -Force |
                Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = '{0:N2}' -f ($size.Sum / 1GB)
            $results += [PSCustomObject]@{Path = $path; SizeGB = $sizeGB; SizeBytes = $size.Sum}
        } catch {
            $results += [PSCustomObject]@{Path = $path; SizeGB = "Error"; SizeBytes = 0}
        }
    }
}

# Also check user profile directories specifically
$userProfile = $env:USERPROFILE
$userDirs = @("Documents", "Downloads", "Desktop", "Pictures", "Videos", "Music", "OneDrive", "AppData")
foreach ($dir in $userDirs) {
    $fullPath = Join-Path $userProfile $dir
    if (Test-Path $fullPath) {
        try {
            $size = Get-ChildItem -Path $fullPath -Recurse -ErrorAction SilentlyContinue -Force |
                Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = '{0:N2}' -f ($size.Sum / 1GB)
            $results += [PSCustomObject]@{Path = $fullPath; SizeGB = $sizeGB; SizeBytes = $size.Sum}
        } catch {
            $results += [PSCustomObject]@{Path = $fullPath; SizeGB = "Error"; SizeBytes = 0}
        }
    }
}

# Sort by size descending and take top 20
$results | Sort-Object SizeBytes -Descending | Select-Object -First 20 | ConvertTo-Json -Depth 3