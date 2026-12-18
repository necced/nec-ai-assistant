$srcPath = "C:\Users\cedri\Downloads\07_Fichiers-Techniques\ISO\sage100-8.01.iso"
$dstPath = "D:\Archives\Techniques\sage100-8.01.iso"

$src = Get-FileHash -Path $srcPath -Algorithm SHA256
$dst = Get-FileHash -Path $dstPath -Algorithm SHA256

Write-Host "Source: $($src.Hash)"
Write-Host "Dest:   $($dst.Hash)"
Write-Host "Match: $($src.Hash -eq $dst.Hash)"