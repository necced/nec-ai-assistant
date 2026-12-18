# Find project directories on C:
$projectDirs = @("node_modules", ".git", "venv", ".venv", "env", ".env", "target", "bin", "obj", "packages", "dist", "build", ".next", ".nuxt", "coverage", ".pytest_cache", "__pycache__", ".mypy_cache", ".ruff_cache")
$results = @()

foreach ($dirName in $projectDirs) {
    $dirs = Get-ChildItem -Path "C:\Users\cedri" -Recurse -ErrorAction SilentlyContinue -Force -Directory -Filter $dirName
    foreach ($dir in $dirs) {
        try {
            $files = Get-ChildItem $dir.FullName -Recurse -ErrorAction SilentlyContinue -Force -File
            $size = ($files | Measure-Object Length -Sum -ErrorAction SilentlyContinue).Sum
            $count = ($files | Measure-Object).Count
            if ($size -gt 10MB) {
                $results += [PSCustomObject]@{
                    Name = $dir.Name
                    Path = $dir.FullName
                    SizeGB = '{0:N2}' -f ($size/1GB)
                    SizeBytes = $size
                    FileCount = $count
                }
            }
        } catch {
        }
    }
}

$results | Sort-Object SizeBytes -Descending | Select-Object -First 30 | ConvertTo-Json