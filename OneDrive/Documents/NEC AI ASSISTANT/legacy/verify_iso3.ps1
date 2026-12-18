$srcPath = "C:\Users\cedri\Downloads\07_Fichiers-Techniques\sage100-8.01.iso"
$dstPath = "D:\Archives\Techniques\sage100-8.01.iso"

Write-Host "Source exists: $(Test-Path $srcPath)"
Write-Host "Dest exists: $(Test-Path $dstPath)"

$srcItem = Get-Item $srcPath
Write-Host "Source item: $($srcItem.FullName) - $($srcItem.Length) bytes"

$src = Get-FileHash -Path $srcItem.FullName -Algorithm SHA256
$dst = Get-FileHash -Path $dstPath -Algorithm SHA256

Write-Host "Source: $($src.Hash)"
Write-Host "Dest:   $($dst.Hash)"
Write-Host "Match: $($src.Hash -eq $dst.Hash)"