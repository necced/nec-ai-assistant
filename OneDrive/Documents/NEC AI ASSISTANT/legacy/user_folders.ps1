$userPath = "C:\Users\cedri"
$subFolders = @(
    "Documents", "Downloads", "Desktop", "Pictures", "Videos", "Music",
    "OneDrive", "AppData", "Contacts", "Favorites", "Links", "Saved Games",
    "Searches", "3D Objects", "Videos", "Pictures"
)

$results = @()
foreach ($folder in $subFolders) {
    $fullPath = Join-Path $userPath $folder
    if (Test-Path $fullPath) {
        try {
            $size = Get-ChildItem -Path $fullPath -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
            $sizeGB = [math]::Round($size.Sum / 1GB, 2)
            $results += [PSCustomObject]@{Folder=$folder; Path=$fullPath; SizeGB=$sizeGB}
        } catch {
            $results += [PSCustomObject]@{Folder=$folder; Path=$fullPath; SizeGB="Error: $_"}
        }
    } else {
        $results += [PSCustomObject]@{Folder=$folder; Path=$fullPath; SizeGB="Not found"}
    }
}

$results | Sort-Object {[double]($_.SizeGB -replace '[^\d.]','')} -Descending | Format-Table -AutoSize