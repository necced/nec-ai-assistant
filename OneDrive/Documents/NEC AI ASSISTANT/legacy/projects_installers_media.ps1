Write-Output "=== Project Folders (.git, node_modules, venv, target, build, dist) ==="
$searchPaths = @(
    "C:\Users\cedri\OneDrive\Documents",
    "C:\Users\cedri\Documents",
    "C:\Users\cedri\Downloads",
    "D:\"
)

$projectFolders = @(".git", "node_modules", "venv", "target", "build", "dist", "__pycache__", ".venv", "env", ".env")
$results = @()

foreach ($basePath in $searchPaths) {
    if (Test-Path $basePath) {
        foreach ($folder in $projectFolders) {
            $found = Get-ChildItem -Path $basePath -Recurse -Directory -Filter $folder -ErrorAction SilentlyContinue
            foreach ($item in $found) {
                try {
                    $size = Get-ChildItem -Path $item.FullName -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
                    $sizeGB = [math]::Round($size.Sum / 1GB, 2)
                    $sizeMB = [math]::Round($size.Sum / 1MB, 2)
                    if ($sizeGB -gt 0 -or $sizeMB -gt 10) {
                        $results += [PSCustomObject]@{Type=$folder; Path=$item.FullName; SizeGB=$sizeGB; SizeMB=$sizeMB}
                    }
                } catch {}
            }
        }
    }
}

$results | Sort-Object SizeGB -Descending | Format-Table -AutoSize

Write-Output ""
Write-Output "=== Large Installers (.exe, .msi, .iso) in Downloads ==="
$downloadsPath = "C:\Users\cedri\Downloads"
if (Test-Path $downloadsPath) {
    $extensions = @("*.exe", "*.msi", "*.iso")
    foreach ($ext in $extensions) {
        $files = Get-ChildItem -Path $downloadsPath -Recurse -Filter $ext -File -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 20
        foreach ($file in $files) {
            $sizeMB = [math]::Round($file.Length / 1MB, 2)
            if ($sizeMB -gt 10) {
                Write-Output "$($file.FullName) : $sizeMB MB"
            }
        }
    }
}

Write-Output ""
Write-Output "=== Large Media Files (video, ISO) > 100MB in user folders ==="
$userPaths = @("C:\Users\cedri", "D:\")
$mediaExts = @("*.mp4", "*.mkv", "*.avi", "*.mov", "*.wmv", "*.flv", "*.webm", "*.m4v", "*.mpg", "*.mpeg", "*.iso", "*.img", "*.vhd", "*.vhdx")
foreach ($basePath in $userPaths) {
    if (Test-Path $basePath) {
        foreach ($ext in $mediaExts) {
            $files = Get-ChildItem -Path $basePath -Recurse -Filter $ext -File -ErrorAction SilentlyContinue | Sort-Object Length -Descending | Select-Object -First 15
            foreach ($file in $files) {
                $sizeMB = [math]::Round($file.Length / 1MB, 2)
                if ($sizeMB -gt 100) {
                    Write-Output "$($file.FullName) : $sizeMB MB"
                }
            }
        }
    }
}