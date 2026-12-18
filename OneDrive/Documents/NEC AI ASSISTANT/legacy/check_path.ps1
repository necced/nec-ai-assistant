$files = Get-ChildItem "C:\Users\cedri\Downloads\07_Fichiers-Techniques" -Recurse -File
foreach ($f in $files) {
    if ($f.Name -like "*sage*") {
        Write-Host "Name: '$($f.Name)'"
        Write-Host "FullName: '$($f.FullName)'"
        Write-Host "Length: $($f.Length)"
        Write-Host "Test-Path FullName: $(Test-Path $f.FullName)"
        Write-Host "Test-Path literal: $(Test-Path -LiteralPath $f.FullName)"
        Write-Host "---"
    }
}