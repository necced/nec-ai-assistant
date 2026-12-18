$src = Get-FileHash -Path "C:\Users\cedri\Downloads\07_Fichiers-Techniques\sage100-8.01.iso" -Algorithm SHA256
$dst = Get-FileHash -Path "D:\Archives\Techniques\sage100-8.01.iso" -Algorithm SHA256
Write-Host "Source: $($src.Hash)"
Write-Host "Dest:   $($dst.Hash)"
Write-Host "Match: $($src.Hash -eq $dst.Hash)"