$paths = @(
    "C:\Windows",
    "C:\Program Files",
    "C:\Program Files (x86)",
    "C:\Users",
    "C:\ProgramData",
    "C:\Temp",
    "C:\Windows\Temp",
    "C:\PerfLogs",
    "C:\Recovery",
    "C:\System Volume Information"
)

$results = @()
foreach ($path in $paths) {
    if (Test-Path $path) {
        try {
            $size = Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            $results += [PSCustomObject]@{Path=$path; SizeGB=$sizeGB}
        } catch {
            $results += [PSCustomObject]@{Path=$path; SizeGB="Error: $_"}
        }
    } else {
        $results += [PSCustomObject]@{Path=$path; SizeGB="Not found"}
    }
}

$results | Sort-Object {[double]($_.SizeGB -replace '[^\d.]','')} -Descending | Select-Object -First 20 | Format-Table -AutoSize